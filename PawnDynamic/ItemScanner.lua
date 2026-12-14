-- PawnDynamic (MIT License)
-- Throttled ingame metadata scanner (/pd scanitems) for resolving client item info
-- (itemLevel, quality, minLevel, equipLoc) into SavedVariables\PawnDynamic.lua.

local _, ns = ...

local Scanner = ns:NewModule("ItemScanner")

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local RequestLoadItemDataByID = (C_Item and C_Item.RequestLoadItemDataByID) or nil
local GetDetailedItemLevelInfo = (C_Item and C_Item.GetDetailedItemLevelInfo) or _G.GetDetailedItemLevelInfo

local INSTANT_PER_TICK = 120
local BATCH_SIZE = 25
local TICK_INTERVAL = 0.15
local REQUEST_TIMEOUT = 2.5
local PROGRESS_INTERVAL_SEC = 5.0
local PROGRESS_STEP_ITEMS = 500

local state = {
    running = false,
    queue = {},
    cursor = 1,
    total = 0,
    inFlight = {},
    inFlightCount = 0,
    processed = 0,
    resolved = 0,
    instantHits = 0,
    unresolvedCount = 0,
    unresolvedSample = {},
    lastProgressTime = 0,
    nextReportAt = PROGRESS_STEP_ITEMS,
    pumpScheduled = false,
    elapsed = 0,
    mode = "missing",
}

local function EnsureCache()
    if type(_G.PawnDynamicScanCache) ~= "table" then
        _G.PawnDynamicScanCache = {}
    end
    local cache = _G.PawnDynamicScanCache
    cache.version = 1
    if type(cache.items) ~= "table" then
        cache.items = {}
    end
    if type(cache.unresolved) ~= "table" then
        cache.unresolved = {}
    end
    return cache
end

local function NowSec()
    if type(_G.GetTime) == "function" then
        local ok, t = pcall(_G.GetTime)
        if ok then
            return ns.PlainNumber(t, 0)
        end
    end
    return 0
end

local function RecordClientBuild(cache)
    if type(_G.GetBuildInfo) == "function" then
        local ok, ver, build = pcall(_G.GetBuildInfo)
        if ok then
            cache.clientVersion = ns.PlainText(ver) or cache.clientVersion
            cache.clientBuild = ns.PlainText(build) or cache.clientBuild
        end
    end
    if type(_G.date) == "function" then
        local ok, ts = pcall(_G.date, "%Y-%m-%d %H:%M:%S")
        if ok and ts then
            cache.lastScan = ts
        end
    end
end

local function ExtractItemMetadata(itemID)
    if type(GetItemInfo) ~= "function" then
        return nil
    end
    local ok, name, link, quality, iLvl, minLvl, _, _, _, equipLoc = pcall(GetItemInfo, itemID)
    if not ok then
        return nil
    end
    name = ns.PlainText(name)
    if not name or name == "" then
        return nil
    end
    local q = ns.PlainNumber(quality, 0)
    local itemLevel = ns.PlainNumber(iLvl, 0)
    local reqLvl = ns.PlainNumber(minLvl, 0)
    local slot = ns.PlainText(equipLoc)
    if itemLevel <= 0 and link and type(GetDetailedItemLevelInfo) == "function" then
        local ok2, dLvl = pcall(GetDetailedItemLevelInfo, link)
        if ok2 then
            itemLevel = ns.PlainNumber(dLvl, 0)
        end
    end
    return {
        iLvl = itemLevel,
        q = q,
        lvl = reqLvl,
        slot = (slot and slot ~= "") and slot or nil,
    }
end

local function SaveItemMetadata(itemID, meta)
    local cache = EnsureCache()
    cache.items[itemID] = meta
    cache.unresolved[itemID] = nil
end

local function MarkUnresolved(itemID)
    local cache = EnsureCache()
    cache.unresolved[itemID] = true
    state.unresolvedCount = state.unresolvedCount + 1
    if #state.unresolvedSample < 10 then
        state.unresolvedSample[#state.unresolvedSample + 1] = itemID
    end
end

local scanFrame = CreateFrame("Frame")

local function FinishScan(aborted)
    state.running = false
    state.pumpScheduled = false
    scanFrame:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
    scanFrame:SetScript("OnUpdate", nil)
    state.inFlight = {}
    state.inFlightCount = 0

    local cache = EnsureCache()
    RecordClientBuild(cache)
    local cachedTotal = 0
    for _ in pairs(cache.items) do
        cachedTotal = cachedTotal + 1
    end

    if aborted then
        ns.Print(("Item scan stopped (%d / %d processed, %d newly cached, total cached: %d)."):format(
            state.processed, state.total, state.resolved, cachedTotal
        ))
        return
    end

    ns.Print(("Item scan complete: %d / %d processed | cached: %d (instant: %d) | unresolved: %d | total stored: %d."):format(
        state.processed, state.total, state.resolved, state.instantHits, state.unresolvedCount, cachedTotal
    ))
    if #state.unresolvedSample > 0 then
        local sampleStrs = {}
        for i = 1, #state.unresolvedSample do
            sampleStrs[i] = tostring(state.unresolvedSample[i])
        end
        ns.Print(("Unresolved sample IDs (%d total): %s"):format(state.unresolvedCount, table.concat(sampleStrs, ", ")))
    end
    ns.Print("Run /reload (or log out) so WoW writes SavedVariables\\PawnDynamic.lua for tools\\build_item_db.js.")
end

local PumpQueue

local function SchedulePump()
    if not state.running or state.pumpScheduled then
        return
    end
    state.pumpScheduled = true
    if _G.C_Timer and type(_G.C_Timer.After) == "function" then
        _G.C_Timer.After(TICK_INTERVAL, function()
            state.pumpScheduled = false
            if state.running then
                ns.Call(PumpQueue)
            end
        end)
    else
        state.elapsed = 0
        scanFrame:SetScript("OnUpdate", function(_, dt)
            if not state.running then
                scanFrame:SetScript("OnUpdate", nil)
                state.pumpScheduled = false
                return
            end
            state.elapsed = state.elapsed + (dt or 0)
            if state.elapsed >= TICK_INTERVAL then
                scanFrame:SetScript("OnUpdate", nil)
                state.pumpScheduled = false
                ns.Call(PumpQueue)
            end
        end)
    end
end

local function MaybeReportProgress(now)
    if state.total <= 0 then
        return
    end
    if state.processed >= state.nextReportAt or (now - state.lastProgressTime) >= PROGRESS_INTERVAL_SEC then
        state.lastProgressTime = now
        while state.nextReportAt <= state.processed do
            state.nextReportAt = state.nextReportAt + PROGRESS_STEP_ITEMS
        end
        local pct = (state.processed / state.total) * 100
        ns.Print(("Item scan progress: %d / %d (%.1f%%) | cached: %d | unresolved: %d | in-flight: %d"):format(
            state.processed, state.total, pct, state.resolved, state.unresolvedCount, state.inFlightCount
        ))
    end
end

PumpQueue = function()
    if not state.running then
        return
    end
    local now = NowSec()

    -- 1. Check in-flight timeouts and late cache fills
    local timedOut = {}
    for itemID, req in pairs(state.inFlight) do
        local meta = ExtractItemMetadata(itemID)
        if meta then
            SaveItemMetadata(itemID, meta)
            state.inFlight[itemID] = nil
            state.inFlightCount = math.max(0, state.inFlightCount - 1)
            state.processed = state.processed + 1
            state.resolved = state.resolved + 1
        elseif (now - req.sentAt) >= REQUEST_TIMEOUT then
            timedOut[#timedOut + 1] = itemID
        end
    end

    for i = 1, #timedOut do
        local itemID = timedOut[i]
        local req = state.inFlight[itemID]
        if req then
            if req.retries < 1 and type(RequestLoadItemDataByID) == "function" then
                req.retries = req.retries + 1
                req.sentAt = now
                pcall(RequestLoadItemDataByID, itemID)
            else
                state.inFlight[itemID] = nil
                state.inFlightCount = math.max(0, state.inFlightCount - 1)
                state.processed = state.processed + 1
                MarkUnresolved(itemID)
            end
        end
    end

    -- 2. Drain cached hits & dispatch bounded async requests
    local stepsThisTick = 0
    while state.cursor <= state.total and state.inFlightCount < BATCH_SIZE and stepsThisTick < INSTANT_PER_TICK do
        local itemID = state.queue[state.cursor]
        state.cursor = state.cursor + 1
        stepsThisTick = stepsThisTick + 1

        local meta = ExtractItemMetadata(itemID)
        if meta then
            SaveItemMetadata(itemID, meta)
            state.processed = state.processed + 1
            state.resolved = state.resolved + 1
            state.instantHits = state.instantHits + 1
        elseif type(RequestLoadItemDataByID) == "function" then
            state.inFlight[itemID] = { sentAt = now, retries = 0 }
            state.inFlightCount = state.inFlightCount + 1
            pcall(RequestLoadItemDataByID, itemID)
        elseif type(GetItemInfo) == "function" then
            state.inFlight[itemID] = { sentAt = now, retries = 0 }
            state.inFlightCount = state.inFlightCount + 1
            pcall(GetItemInfo, itemID)
        else
            state.processed = state.processed + 1
            MarkUnresolved(itemID)
        end
    end

    MaybeReportProgress(now)

    if state.cursor > state.total and state.inFlightCount == 0 then
        FinishScan(false)
    else
        SchedulePump()
    end
end

scanFrame:SetScript("OnEvent", function(_, event, itemID, success)
    if event ~= "GET_ITEM_INFO_RECEIVED" or not state.running then
        return
    end
    local id = ns.PlainNumber(itemID, 0)
    if id <= 0 or not state.inFlight[id] then
        return
    end
    state.inFlight[id] = nil
    state.inFlightCount = math.max(0, state.inFlightCount - 1)
    state.processed = state.processed + 1

    if ns.Plain(success) then
        local meta = ExtractItemMetadata(id)
        if meta then
            SaveItemMetadata(id, meta)
            state.resolved = state.resolved + 1
        else
            MarkUnresolved(id)
        end
    else
        MarkUnresolved(id)
    end

    if state.cursor > state.total and state.inFlightCount == 0 then
        FinishScan(false)
    end
end)

local function BuildScanQueue(mode)
    local cache = EnsureCache()
    local seen = {}
    local queue = {}
    local dataTables = {
        ns.Data and ns.Data.Dungeons,
        ns.Data and ns.Data.Raids,
        ns.Data and ns.Data.QuestsWorld,
        ns.Data and ns.Data.VendorsPvP,
        ns.Data and ns.Data.Crafting,
        ns.Data and ns.Data.Recipes,
    }
    for _, tbl in ipairs(dataTables) do
        if type(tbl) == "table" then
            for itemID, rec in pairs(tbl) do
                if type(itemID) == "number" and itemID > 0 and type(rec) == "table" and not seen[itemID] then
                    seen[itemID] = true
                    local needScan = (mode == "all" or mode == "force")
                    if not needScan then
                        local hasStatic = (rec.iLvl or 0) > 0 and (rec.q or 0) > 0
                        local cached = cache.items[itemID]
                        local hasCached = type(cached) == "table" and (cached.iLvl or 0) > 0
                        needScan = (not hasStatic) and (not hasCached)
                    end
                    if needScan then
                        queue[#queue + 1] = itemID
                    end
                end
            end
        end
    end
    table.sort(queue)
    return queue
end

function Scanner:Init()
    EnsureCache()
end

function Scanner:Start(mode)
    if state.running then
        ns.Print(("Item scan already running (%d / %d). Use /pd scanitems status or /pd scanitems stop."):format(
            state.processed, state.total
        ))
        return
    end
    if not ns.BiSPlanner or not ns.BiSPlanner.EnsureDataLoaded then
        ns.Print("BiSPlanner module unavailable; cannot load PawnDynamic_Data.")
        return
    end
    local okLoad, err = ns.BiSPlanner:EnsureDataLoaded()
    if not okLoad or not ns.Data then
        ns.Print("Cannot scan items: PawnDynamic_Data failed to load (" .. tostring(err or "missing") .. ").")
        return
    end

    mode = (mode and mode ~= "") and mode:lower() or "missing"
    local queue = BuildScanQueue(mode)
    if #queue == 0 then
        local cache = EnsureCache()
        local cachedTotal = 0
        for _ in pairs(cache.items) do
            cachedTotal = cachedTotal + 1
        end
        ns.Print(("No items need scanning in mode '%s' (total cached: %d). Use /pd scanitems all to force a full scan."):format(
            mode, cachedTotal
        ))
        return
    end

    local cache = EnsureCache()
    RecordClientBuild(cache)

    state.running = true
    state.mode = mode
    state.queue = queue
    state.cursor = 1
    state.total = #queue
    state.inFlight = {}
    state.inFlightCount = 0
    state.processed = 0
    state.resolved = 0
    state.instantHits = 0
    state.unresolvedCount = 0
    state.unresolvedSample = {}
    state.lastProgressTime = NowSec()
    state.nextReportAt = PROGRESS_STEP_ITEMS
    state.pumpScheduled = false

    scanFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    ns.Print(("Starting item metadata scan (%s): %d items queued (batch %d)..."):format(mode, state.total, BATCH_SIZE))
    PumpQueue()
end

function Scanner:Stop()
    if not state.running then
        ns.Print("No item scan is currently running.")
        return
    end
    FinishScan(true)
end

function Scanner:Clear()
    if state.running then
        ns.Print("Stop the active scan first (/pd scanitems stop) before clearing cache.")
        return
    end
    _G.PawnDynamicScanCache = { version = 1, items = {}, unresolved = {} }
    ns.Print("PawnDynamicScanCache cleared.")
end

function Scanner:PrintStatus()
    local cache = EnsureCache()
    local cachedTotal, unresTotal = 0, 0
    for _ in pairs(cache.items) do cachedTotal = cachedTotal + 1 end
    for _ in pairs(cache.unresolved) do unresTotal = unresTotal + 1 end
    if state.running then
        ns.Print(("Item scan RUNNING (%s): %d / %d | cached this run: %d | in-flight: %d | total stored: %d"):format(
            state.mode, state.processed, state.total, state.resolved, state.inFlightCount, cachedTotal
        ))
    else
        ns.Print(("Item scan idle | stored: %d | unresolved: %d | lastScan: %s"):format(
            cachedTotal, unresTotal, tostring(cache.lastScan or "never")
        ))
    end
end

function Scanner:HandleCommand(arg)
    local sub = ns.Lower(ns.Trim(arg or ""))
    if sub == "stop" then
        self:Stop()
    elseif sub == "status" then
        self:PrintStatus()
    elseif sub == "clear" then
        self:Clear()
    elseif sub == "all" or sub == "force" then
        self:Start("all")
    else
        self:Start("missing")
    end
end
