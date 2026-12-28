-- PawnDynamic (MIT License)
-- Standalone, Movable & Resizable BiS Checklist Floating Window (Interface 16001).

local _, ns = ...

local Checklist = ns:NewModule("Checklist")
local L = ns.L

local FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local ACCENT = { 0.00, 0.82, 1.00 }
local EMERALD = { 0.20, 1.00, 0.60 }
local BORDER_IDLE = { 0.20, 0.22, 0.27 }
local BG_DARK = { 0.055, 0.058, 0.075, 0.96 }
local BG_WIDGET = { 0.13, 0.14, 0.175, 1.0 }

local DEFAULT_W, DEFAULT_H = 440, 520
local MIN_W, MIN_H = 320, 260
local MAX_W, MAX_H = 820, 760

local ITEM_QUALITY_COLORS = _G.ITEM_QUALITY_COLORS

------------------------------------------------------------------------
-- Local Pure-Lua UI Primitives
------------------------------------------------------------------------

local function CreateLabel(parent, size, r, g, b, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(FONT, size or 11, "")
    fs:SetTextColor(r or 0.90, g or 0.92, b or 0.95)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetJustifyV("MIDDLE")
    return fs
end

local function FitText(fs, maxWidth, baseSize)
    local sz = baseSize or 11
    fs:SetFont(FONT, sz, "")
    while sz > 8 and (ns.PlainNumber(fs:GetStringWidth(), 0)) > maxWidth do
        sz = sz - 1
        fs:SetFont(FONT, sz, "")
    end
end

local function StylePanel(frame, r, g, b, a)
    if not frame._bg then
        frame._bg = frame:CreateTexture(nil, "BACKGROUND")
        frame._bg:SetAllPoints()
    end
    frame._bg:SetColorTexture(r or 0.09, g or 0.095, b or 0.12, a or 1)

    if not frame._edges then
        frame._edges = {}
        for i = 1, 4 do
            frame._edges[i] = frame:CreateTexture(nil, "BORDER")
        end
        frame._edges[1]:SetPoint("TOPLEFT")
        frame._edges[1]:SetPoint("TOPRIGHT")
        frame._edges[1]:SetHeight(1)
        frame._edges[2]:SetPoint("BOTTOMLEFT")
        frame._edges[2]:SetPoint("BOTTOMRIGHT")
        frame._edges[2]:SetHeight(1)
        frame._edges[3]:SetPoint("TOPLEFT")
        frame._edges[3]:SetPoint("BOTTOMLEFT")
        frame._edges[3]:SetWidth(1)
        frame._edges[4]:SetPoint("TOPRIGHT")
        frame._edges[4]:SetPoint("BOTTOMRIGHT")
        frame._edges[4]:SetWidth(1)
    end

    function frame:SetBorderColor(br, bg, bb, ba)
        for i = 1, 4 do
            self._edges[i]:SetColorTexture(br, bg, bb, ba or 1)
        end
    end
    frame:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
end

local function CreateFlatButton(parent, width, height, text, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width, height or 22)
    StylePanel(btn, BG_WIDGET[1], BG_WIDGET[2], BG_WIDGET[3], 1)
    btn.text = CreateLabel(btn, 11, 0.92, 0.94, 0.98, "CENTER")
    btn.text:SetPoint("CENTER")
    btn.text:SetText(text or "")
    if text and text ~= "" then
        FitText(btn.text, width - 8, 11)
    end

    btn:SetScript("OnEnter", function(self)
        self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
    end)
    btn:SetScript("OnLeave", function(self)
        if self._selected then
            local c = self._accent or ACCENT
            self:SetBorderColor(c[1], c[2], c[3], 1)
        else
            self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
        end
    end)
    btn:SetScript("OnClick", function(self, mouseBtn)
        if onClick then
            ns.Call(onClick, self, mouseBtn)
        end
    end)

    function btn:SetSelected(selected, color)
        self._selected = selected
        local c = color or ACCENT
        self._accent = c
        if selected then
            self:SetBorderColor(c[1], c[2], c[3], 1)
            self._bg:SetColorTexture(0.10, 0.17, 0.22, 1)
            self.text:SetTextColor(c[1], c[2], c[3])
        else
            self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
            self._bg:SetColorTexture(BG_WIDGET[1], BG_WIDGET[2], BG_WIDGET[3], 1)
            self.text:SetTextColor(0.92, 0.94, 0.98)
        end
    end

    return btn
end

local function QualityRGB(q)
    q = tonumber(q) or 1
    if q == 3 then
        return 0.30, 0.65, 1.00
    end
    local qc = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if qc then
        return qc.r or 1, qc.g or 1, qc.b or 1
    end
    return 1, 1, 1
end

------------------------------------------------------------------------
-- SavedVariables Geometry Persistence
------------------------------------------------------------------------

Checklist.filterMode = "ALL"  -- "ALL" | "OPEN" | "EQUIP" | "RECIPES"
Checklist.groupMode  = "SOURCE" -- "SOURCE" | "SLOT"

local function GetSortMode()
    return (ns.options and ns.options.checklistSortMode == "OPEN") and "OPEN" or "ALPHA"
end

local function SetSortMode(mode)
    if ns.options then
        ns.options.checklistSortMode = (mode == "OPEN") and "OPEN" or "ALPHA"
    end
end

local function SaveGeometry(f)
    if not f or not ns.char then
        return
    end
    local w = math.max(MIN_W, math.min(MAX_W, math.floor((ns.PlainNumber(f:GetWidth(), DEFAULT_W)) + 0.5)))
    local h = math.max(MIN_H, math.min(MAX_H, math.floor((ns.PlainNumber(f:GetHeight(), DEFAULT_H)) + 0.5)))
    local point, _, relPoint, x, y = f:GetPoint(1)
    ns.char.checklistFrame = {
        width = w,
        height = h,
        point = ns.PlainText(point) or "CENTER",
        relPoint = ns.PlainText(relPoint) or "CENTER",
        x = math.floor((ns.PlainNumber(x, 0)) + 0.5),
        y = math.floor((ns.PlainNumber(y, 0)) + 0.5),
    }
end

local function RestoreGeometry(f)
    local cfg = ns.char and type(ns.char.checklistFrame) == "table" and ns.char.checklistFrame
    local w = cfg and math.max(MIN_W, math.min(MAX_W, tonumber(cfg.width) or DEFAULT_W)) or DEFAULT_W
    local h = cfg and math.max(MIN_H, math.min(MAX_H, tonumber(cfg.height) or DEFAULT_H)) or DEFAULT_H
    f:SetSize(w, h)
    f:ClearAllPoints()
    if cfg and cfg.point and cfg.relPoint then
        local ok = pcall(f.SetPoint, f, cfg.point, UIParent, cfg.relPoint, tonumber(cfg.x) or 0, tonumber(cfg.y) or 0)
        if not ok then
            f:SetPoint("CENTER")
        end
    else
        f:SetPoint("CENTER")
    end
end

------------------------------------------------------------------------
-- Window Construction & Dynamic Resize Layout
------------------------------------------------------------------------

function Checklist:BuildFrame()
    if self.frame then
        return self.frame
    end

    local f = CreateFrame("Frame", "PawnDynamicChecklistFrame", UIParent)
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(100)
    if f.SetToplevel then
        f:SetToplevel(true)
    end
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:SetResizable(true)
    f:EnableMouse(true)
    if f.SetResizeBounds then
        f:SetResizeBounds(MIN_W, MIN_H, MAX_W, MAX_H)
    else
        if f.SetMinResize then f:SetMinResize(MIN_W, MIN_H) end
        if f.SetMaxResize then f:SetMaxResize(MAX_W, MAX_H) end
    end
    StylePanel(f, BG_DARK[1], BG_DARK[2], BG_DARK[3], BG_DARK[4])
    RestoreGeometry(f)
    tinsert(_G.UISpecialFrames, "PawnDynamicChecklistFrame")
    self.frame = f

    -- Draggable Title Bar
    local titleBar = CreateFrame("Frame", nil, f)
    titleBar:SetPoint("TOPLEFT", 1, -1)
    titleBar:SetPoint("TOPRIGHT", -1, -1)
    titleBar:SetHeight(28)
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function()
        f:StartMoving()
    end)
    titleBar:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        SaveGeometry(f)
    end)
    StylePanel(titleBar, 0.08, 0.085, 0.11, 1)

    local titleText = CreateLabel(titleBar, 13, 1, 1, 1)
    titleText:SetPoint("LEFT", 10, 0)
    titleText:SetPoint("RIGHT", -32, 0)
    titleText:SetText("|cff00d1ffPawn|r|cffffffffDynamic|r  |cff9aa4b2" .. L["BiS Checklist"] .. "|r")

    local closeBtn = CreateFlatButton(titleBar, 22, 20, "X", function()
        f:Hide()
    end)
    closeBtn:SetPoint("RIGHT", -5, 0)

    -- Header: Active BiS Profile + Progress Counters
    local profLabel = CreateLabel(f, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    profLabel:SetPoint("TOPLEFT", 10, -34)
    if profLabel.SetWordWrap then profLabel:SetWordWrap(false) end
    f.profLabel = profLabel

    local progressLabel = CreateLabel(f, 10, 0.80, 0.85, 0.92, "RIGHT")
    progressLabel:SetPoint("TOPRIGHT", -10, -35)
    f.progressLabel = progressLabel

    -- Toolbar Row 1: Filter Buttons (4)
    local filterDefs = {
        { key = "ALL",     label = L["All"] },
        { key = "OPEN",    label = L["Open"] },
        { key = "EQUIP",   label = L["Equipment"] },
        { key = "RECIPES", label = L["Recipes"] },
    }
    local filterBtns = {}
    for _, fd in ipairs(filterDefs) do
        local b = CreateFlatButton(f, 70, 20, fd.label, function()
            Checklist.filterMode = fd.key
            Checklist:Refresh()
        end)
        b._mode = fd.key
        filterBtns[#filterBtns + 1] = b
    end
    f.filterBtns = filterBtns

    -- Toolbar Row 2: Grouping Buttons (2) + Sort Toggle (1)
    local groupDefs = {
        { key = "SOURCE", label = L["Group: Source"] },
        { key = "SLOT",   label = L["Group: Slot"] },
    }
    local groupBtns = {}
    for _, gd in ipairs(groupDefs) do
        local b = CreateFlatButton(f, 120, 19, gd.label, function()
            Checklist.groupMode = gd.key
            Checklist:Refresh()
        end)
        b._mode = gd.key
        groupBtns[#groupBtns + 1] = b
    end
    f.groupBtns = groupBtns

    local sortBtn = CreateFlatButton(f, 110, 19, L["Sort: A-Z"], function()
        local cur = GetSortMode()
        SetSortMode(cur == "OPEN" and "ALPHA" or "OPEN")
        Checklist:Refresh()
    end)
    sortBtn:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(L["Toggle group sorting: Alphabetical (A-Z) vs. Most open items first (completed groups at bottom)."], 0.85, 0.90, 0.96, true)
        GameTooltip:Show()
    end)
    sortBtn:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    f.sortBtn = sortBtn

    -- Missing PawnDynamic_Data Fallback Panel
    local missingBox = CreateFrame("Frame", nil, f)
    missingBox:SetPoint("TOPLEFT", 10, -104)
    missingBox:SetPoint("BOTTOMRIGHT", -10, 24)
    StylePanel(missingBox, 0.08, 0.085, 0.11, 1)
    missingBox:SetBorderColor(1.0, 0.65, 0.25, 0.9)
    missingBox:Hide()
    f.missingBox = missingBox

    local missTitle = CreateLabel(missingBox, 13, 1.0, 0.78, 0.30, "CENTER")
    missTitle:SetPoint("TOP", 0, -28)
    missTitle:SetPoint("LEFT", 14, 0)
    missTitle:SetPoint("RIGHT", -14, 0)
    missTitle:SetText(L["BIS_DATA_MISSING_TITLE"])

    local missDesc = CreateLabel(missingBox, 11, 0.82, 0.86, 0.92, "CENTER")
    missDesc:SetPoint("TOP", missTitle, "BOTTOM", 0, -12)
    missDesc:SetPoint("LEFT", 14, 0)
    missDesc:SetPoint("RIGHT", -14, 0)
    if missDesc.SetWordWrap then missDesc:SetWordWrap(true) end
    missDesc:SetText(L["BIS_DATA_MISSING_DESC"])

    local retryBtn = CreateFlatButton(missingBox, 130, 24, L["Retry"], function()
        if ns.BiSPlanner then
            ns.BiSPlanner.loadError = nil
        end
        Checklist:Refresh()
    end)
    retryBtn:SetPoint("TOP", missDesc, "BOTTOM", 0, -18)

    -- ScrollArea Container (anchored TOPLEFT / BOTTOMRIGHT so resize stretches cleanly)
    local scrollBox = CreateFrame("Frame", nil, f)
    scrollBox:SetPoint("TOPLEFT", 8, -102)
    scrollBox:SetPoint("BOTTOMRIGHT", -8, 22)
    StylePanel(scrollBox, 0.045, 0.05, 0.07, 1)
    f.scrollBox = scrollBox

    local sf = CreateFrame("ScrollFrame", nil, scrollBox)
    sf:SetPoint("TOPLEFT", 0, 0)
    sf:SetPoint("BOTTOMRIGHT", -10, 0)
    sf:EnableMouseWheel(true)
    if sf.SetClipsChildren then
        sf:SetClipsChildren(true)
    end

    local child = CreateFrame("Frame", nil, sf)
    child:SetWidth(DEFAULT_W - 28)
    child:SetHeight(1)
    sf:SetScrollChild(child)

    local track = CreateFrame("Slider", nil, scrollBox)
    track:SetOrientation("VERTICAL")
    track:SetPoint("TOPRIGHT", 0, 0)
    track:SetPoint("BOTTOMRIGHT", 0, 0)
    track:SetWidth(6)
    track:SetMinMaxValues(0, 0)
    track:SetValueStep(20)
    track:SetValue(0)
    StylePanel(track, 0.07, 0.075, 0.095, 0.9)

    local thumb = track:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(6, 28)
    thumb:SetColorTexture(0.28, 0.34, 0.42, 1)
    track:SetThumbTexture(thumb)

    local function UpdateBounds()
        local maxScroll = math.max(0, child:GetHeight() - sf:GetHeight())
        track:SetMinMaxValues(0, maxScroll)
        track:SetShown(maxScroll > 1)
        local cur = sf:GetVerticalScroll()
        if cur > maxScroll then
            sf:SetVerticalScroll(maxScroll)
            track:SetValue(maxScroll)
        end
    end

    track:SetScript("OnValueChanged", function(_, val)
        sf:SetVerticalScroll(val)
    end)
    sf:SetScript("OnMouseWheel", function(_, delta)
        local _, maxVal = track:GetMinMaxValues()
        local nextVal = math.min(maxVal, math.max(0, sf:GetVerticalScroll() - delta * 28))
        sf:SetVerticalScroll(nextVal)
        track:SetValue(nextVal)
    end)

    f.scrollFrame = sf
    f.scrollContent = child
    f.UpdateBounds = UpdateBounds

    -- Bottom-Right Resize Grip (Guidelime-style diagonal handle)
    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:EnableMouse(true)

    local gripBars = {}
    for b = 1, 3 do
        local line = grip:CreateTexture(nil, "OVERLAY")
        line:SetColorTexture(0.45, 0.52, 0.62, 0.85)
        line:SetSize(b * 4 + 1, 2)
        line:SetPoint("BOTTOMRIGHT", -2, (3 - b) * 4 + 1)
        gripBars[b] = line
    end

    grip:SetScript("OnEnter", function(self)
        for _, line in ipairs(gripBars) do
            line:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(L["Drag to resize"], 0.90, 0.94, 0.98)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function()
        for _, line in ipairs(gripBars) do
            line:SetColorTexture(0.45, 0.52, 0.62, 0.85)
        end
        GameTooltip:Hide()
    end)
    grip:SetScript("OnMouseDown", function(_, mouseBtn)
        if mouseBtn == "LeftButton" then
            f._isResizing = true
            f:StartSizing("BOTTOMRIGHT")
        end
    end)
    grip:SetScript("OnMouseUp", function()
        if f._isResizing then
            f._isResizing = nil
            f:StopMovingOrSizing()
            SaveGeometry(f)
            Checklist:LayoutStaticWidgets()
            Checklist:Refresh()
        end
    end)

    -- Empty state message inside scrollContent
    local emptyText = CreateLabel(child, 11, 0.68, 0.72, 0.80, "CENTER")
    emptyText:SetPoint("TOP", 0, -24)
    if emptyText.SetWordWrap then emptyText:SetWordWrap(true) end
    emptyText:Hide()
    f.emptyText = emptyText

    f.groupPool = {}
    f.rowPool = {}

    local resizeTimer = false
    f:SetScript("OnSizeChanged", function()
        Checklist:LayoutStaticWidgets()
        if f:IsShown() and not resizeTimer then
            resizeTimer = true
            ns.After(0.06, function()
                resizeTimer = false
                if f:IsShown() then
                    Checklist:Refresh()
                end
            end)
        end
    end)

    f:SetScript("OnShow", function()
        RestoreGeometry(f)
        Checklist:LayoutStaticWidgets()
        Checklist:Refresh()
    end)

    self:LayoutStaticWidgets()
    f:Hide()
    return f
end

function Checklist:LayoutStaticWidgets()
    local f = self.frame
    if not f then
        return
    end
    local w = math.max(MIN_W, ns.PlainNumber(f:GetWidth(), DEFAULT_W))
    local usableW = w - 16

    local profW = math.max(110, math.floor(usableW * 0.48))
    local progW = math.max(120, usableW - profW - 8)
    f.profLabel:SetWidth(profW)
    f.progressLabel:SetWidth(progW)

    -- 4 filter buttons
    local fGap = 4
    local fW = math.floor((usableW - 3 * fGap) / 4)
    for i, b in ipairs(f.filterBtns) do
        b:ClearAllPoints()
        b:SetSize(fW, 20)
        b:SetPoint("TOPLEFT", 8 + (i - 1) * (fW + fGap), -54)
        FitText(b.text, fW - 6, 11)
    end

    -- 2 group buttons + 1 sort toggle
    local gGap = 4
    local gW = math.floor((usableW - 2 * gGap) / 3)
    for i, b in ipairs(f.groupBtns) do
        b:ClearAllPoints()
        b:SetSize(gW, 19)
        b:SetPoint("TOPLEFT", 8 + (i - 1) * (gW + gGap), -78)
        FitText(b.text, gW - 8, 10)
    end
    if f.sortBtn then
        f.sortBtn:ClearAllPoints()
        f.sortBtn:SetSize(usableW - 2 * (gW + gGap), 19)
        f.sortBtn:SetPoint("TOPLEFT", 8 + 2 * (gW + gGap), -78)
        FitText(f.sortBtn.text, (usableW - 2 * (gW + gGap)) - 8, 10)
    end

    if f.scrollContent then
        local contentW = math.max(200, w - 28)
        f.scrollContent:SetWidth(contentW)
        if f.emptyText then
            f.emptyText:SetWidth(contentW - 24)
        end
    end
end

local function GetGroupHeader(f, idx)
    if f.groupPool[idx] then
        return f.groupPool[idx]
    end
    local h = CreateFrame("Frame", nil, f.scrollContent)
    h:SetSize(300, 22)
    h.bg = h:CreateTexture(nil, "BACKGROUND")
    h.bg:SetAllPoints()
    h.bg:SetColorTexture(0.10, 0.14, 0.20, 0.90)

    h.left = CreateLabel(h, 11, ACCENT[1], ACCENT[2], ACCENT[3])
    h.left:SetPoint("LEFT", 6, 0)
    if h.left.SetWordWrap then h.left:SetWordWrap(false) end

    h.right = CreateLabel(h, 10, 0.72, 0.78, 0.85, "RIGHT")
    h.right:SetPoint("RIGHT", -6, 0)
    h.right:SetWidth(54)

    f.groupPool[idx] = h
    return h
end

local function StyleChecklistBadge(badge, badgeText, ownership)
    if ownership == "EQUIPPED" then
        badge._bg:SetColorTexture(0.06, 0.22, 0.14, 0.95)
        badge:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 0.9)
        badgeText:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
        badgeText:SetText(L["Equipped"])
    elseif ownership == "KNOWN" then
        badge._bg:SetColorTexture(0.06, 0.22, 0.14, 0.95)
        badge:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 0.9)
        badgeText:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
        badgeText:SetText(L["Known"])
    elseif ownership == "BAGS" then
        badge._bg:SetColorTexture(0.05, 0.17, 0.24, 0.95)
        badge:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 0.9)
        badgeText:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])
        badgeText:SetText(L["Bag"])
    else
        badge._bg:SetColorTexture(0.11, 0.12, 0.16, 0.95)
        badge:SetBorderColor(0.32, 0.36, 0.44, 0.9)
        badgeText:SetTextColor(0.78, 0.82, 0.88)
        badgeText:SetText(L["Open"])
    end
    FitText(badgeText, 54, 9)
    badge:Show()
end

local function GetEntryRow(f, idx)
    if f.rowPool[idx] then
        return f.rowPool[idx]
    end
    local r = CreateFrame("Button", nil, f.scrollContent)
    r:SetSize(300, 34)
    StylePanel(r, 0.065, 0.07, 0.09, 0.85)

    r.statusBox = CreateFrame("Frame", nil, r)
    r.statusBox:SetSize(16, 16)
    r.statusBox:SetPoint("TOPLEFT", 6, -8)
    StylePanel(r.statusBox, 0.04, 0.045, 0.065, 1)

    r.checkTex = r.statusBox:CreateTexture(nil, "OVERLAY")
    r.checkTex:SetPoint("TOPLEFT", -1, 1)
    r.checkTex:SetPoint("BOTTOMRIGHT", 1, -1)
    r.checkTex:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    r.checkTex:Hide()

    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(22, 22)
    r.icon:SetPoint("TOPLEFT", 28, -5)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    r.badge = CreateFrame("Frame", nil, r)
    r.badge:SetSize(58, 15)
    r.badge:SetPoint("TOPRIGHT", -6, -5)
    StylePanel(r.badge, 0.11, 0.12, 0.16, 0.95)
    r.badgeText = CreateLabel(r.badge, 9, 0.80, 0.84, 0.90, "CENTER")
    r.badgeText:SetPoint("CENTER", 0, 0)

    r.tag = CreateLabel(r, 9, 0.62, 0.68, 0.76, "RIGHT")
    r.tag:SetPoint("TOPRIGHT", r.badge, "TOPLEFT", -6, -2)
    r.tag:SetWidth(92)
    if r.tag.SetWordWrap then r.tag:SetWordWrap(false) end

    r.title = CreateLabel(r, 11, 1, 1, 1)
    r.title:SetPoint("TOPLEFT", 56, -4)
    if r.title.SetJustifyV then r.title:SetJustifyV("TOP") end
    if r.title.SetWordWrap then r.title:SetWordWrap(true) end

    r.origin = CreateLabel(r, 10, 0.56, 0.64, 0.74)
    r.origin:SetPoint("TOPLEFT", r.title, "BOTTOMLEFT", 0, -2)
    if r.origin.SetJustifyV then r.origin:SetJustifyV("TOP") end
    if r.origin.SetWordWrap then r.origin:SetWordWrap(true) end

    r:SetScript("OnEnter", function(self)
        self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        if self._itemID and self._itemID > 0 then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(self._itemID))
            if self._statusLine then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(self._statusLine, 0.72, 0.88, 0.96)
            end
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self)
        if self._owned then
            self:SetBorderColor(0.18, 0.45, 0.34, 0.9)
        else
            self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
        end
        GameTooltip:Hide()
    end)

    f.rowPool[idx] = r
    return r
end

------------------------------------------------------------------------
-- Refresh & Populate Checklist
------------------------------------------------------------------------

function Checklist:Refresh()
    local f = self.frame
    if not f or not f:IsShown() or not ns.BiSPlanner then
        return
    end

    for _, b in ipairs(f.filterBtns) do
        b:SetSelected(b._mode == self.filterMode, ACCENT)
    end
    for _, b in ipairs(f.groupBtns) do
        b:SetSelected(b._mode == self.groupMode, ACCENT)
    end

    local activeProf = ns.BiSPlanner:GetActiveProfile()
    f.profLabel:SetText(activeProf and activeProf.name or L["Default BiS"])
    FitText(f.profLabel, f.profLabel:GetWidth() or 150, 12)

    local loaded = ns.BiSPlanner:EnsureDataLoaded()
    if not loaded then
        f.progressLabel:SetText("")
        f.scrollBox:Hide()
        f.missingBox:Show()
        return
    end
    f.missingBox:Hide()
    f.scrollBox:Show()

    local sortMode = GetSortMode()
    if f.sortBtn then
        local sw = ns.PlainNumber(f.sortBtn:GetWidth(), 100)
        f.sortBtn.text:SetText(sortMode == "OPEN" and L["Sort: Open"] or L["Sort: A-Z"])
        FitText(f.sortBtn.text, sw - 8, 10)
        f.sortBtn:SetSelected(sortMode == "OPEN", ACCENT)
    end

    local data = ns.BiSPlanner:GetChecklistData(self.filterMode, self.groupMode, sortMode)
    f.progressLabel:SetText((L["%d / %d Items · %d / %d Recipes"]):format(
        data.equipOwned or 0, data.equipTotal or 0,
        data.recipeOwned or 0, data.recipeTotal or 0
    ))
    FitText(f.progressLabel, f.progressLabel:GetWidth() or 180, 10)

    for _, h in ipairs(f.groupPool) do h:Hide() end
    for _, r in ipairs(f.rowPool) do r:Hide() end
    f.emptyText:Hide()

    local contentW = math.max(200, ns.PlainNumber(f.scrollContent:GetWidth(), DEFAULT_W - 28))
    local rowW = contentW - 8
    local showTag = (rowW >= 360)
    local tagW = showTag and math.min(106, math.floor(rowW * 0.25)) or 0
    local titleW = math.max(110, rowW - 128 - (showTag and (tagW + 8) or 0))
    local originW = math.max(120, rowW - 64)

    local y = -4
    if #(data.groups or {}) == 0 then
        local hasAnything = ((data.equipTotal or 0) + (data.recipeTotal or 0)) > 0
        f.emptyText:SetText((hasAnything and self.filterMode == "OPEN")
            and L["All planned items and recipes obtained!"]
            or L["No items or recipes in this BiS profile yet."])
        f.emptyText:SetWidth(math.max(160, rowW - 16))
        f.emptyText:Show()
        y = -60
    else
        local gIdx = 0
        local rIdx = 0
        for _, g in ipairs(data.groups) do
            gIdx = gIdx + 1
            local hdr = GetGroupHeader(f, gIdx)
            hdr:ClearAllPoints()
            hdr:SetPoint("TOPLEFT", 4, y)
            hdr:SetWidth(rowW)
            hdr.left:SetWidth(math.max(100, rowW - 68))
            hdr.left:SetText(g.label)
            FitText(hdr.left, math.max(100, rowW - 68), 11)
            hdr.right:SetText(("%d / %d"):format(g.ownedCount or 0, g.totalCount or 0))
            hdr:Show()
            y = y - 24

            for rowRank, it in ipairs(g.items) do
                rIdx = rIdx + 1
                local r = GetEntryRow(f, rIdx)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", 4, y)
                r:SetWidth(rowW)
                r._itemID = it.itemID
                r._owned = it.owned

                if it.ownership == "EQUIPPED" then
                    r.statusBox:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 0.9)
                    r.statusBox._bg:SetColorTexture(0.06, 0.20, 0.13, 1)
                    r.checkTex:SetVertexColor(EMERALD[1], EMERALD[2], EMERALD[3], 1)
                    r.checkTex:Show()
                    r._statusLine = L["Equipped"]
                elseif it.ownership == "KNOWN" then
                    r.statusBox:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 0.9)
                    r.statusBox._bg:SetColorTexture(0.06, 0.20, 0.13, 1)
                    r.checkTex:SetVertexColor(EMERALD[1], EMERALD[2], EMERALD[3], 1)
                    r.checkTex:Show()
                    r._statusLine = L["Known"]
                elseif it.ownership == "BAGS" then
                    r.statusBox:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 0.9)
                    r.statusBox._bg:SetColorTexture(0.05, 0.16, 0.22, 1)
                    r.checkTex:SetVertexColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
                    r.checkTex:Show()
                    r._statusLine = L["In bags"]
                else
                    r.statusBox:SetBorderColor(0.32, 0.36, 0.44, 0.9)
                    r.statusBox._bg:SetColorTexture(0.04, 0.045, 0.065, 1)
                    r.checkTex:Hide()
                    r._statusLine = L["Open"]
                end
                StyleChecklistBadge(r.badge, r.badgeText, it.ownership)

                r.icon:SetTexture(it.icon or 134400)
                r.title:SetWidth(titleW)
                r.title:SetText(it.name or ("Item #" .. tostring(it.itemID)))
                local qr, qg, qb = QualityRGB(it.quality)
                if it.owned then
                    r.title:SetTextColor(qr * 0.78, qg * 0.78, qb * 0.78)
                else
                    r.title:SetTextColor(qr, qg, qb)
                end

                if showTag then
                    r.tag:SetWidth(tagW)
                    r.tag:SetText(it.tagLabel or "")
                    FitText(r.tag, tagW, 9)
                    r.tag:Show()
                else
                    r.tag:Hide()
                end

                local subLine = ""
                if it.kind == "RECIPE" and it.targetItemID and it.targetItemID > 0 and it.targetName and it.targetName ~= "" then
                    local craftsTxt = (L["Crafts: %s"]):format(it.targetName)
                    subLine = (it.originText and it.originText ~= "")
                        and (craftsTxt .. " · " .. it.originText)
                        or craftsTxt
                elseif it.originText and it.originText ~= "" then
                    subLine = it.originText
                end
                r.origin:SetWidth(originW)
                r.origin:SetText(subLine)

                local titleH = math.max(14, math.ceil(ns.PlainNumber(r.title:GetStringHeight(), 14)))
                local originH = (subLine ~= "")
                    and math.max(12, math.ceil(ns.PlainNumber(r.origin:GetStringHeight(), 12)))
                    or 0
                local rowH = math.max(32, 4 + titleH + (originH > 0 and (2 + originH) or 0) + 5)
                r:SetHeight(rowH)

                if it.owned then
                    r._bg:SetColorTexture(0.06, 0.11, 0.09, 0.75)
                    r:SetBorderColor(0.18, 0.45, 0.34, 0.9)
                else
                    r._bg:SetColorTexture(0.065, 0.07, 0.09, (rowRank % 2 == 1) and 0.90 or 0.65)
                    r:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
                end

                r:Show()
                y = y - (rowH + 2)
            end
            y = y - 4
        end
    end

    local viewH = math.max(120, ns.PlainNumber(f.scrollFrame:GetHeight(), 360))
    f.scrollContent:SetHeight(math.max(viewH, -y + 8))
    f.UpdateBounds()
end

------------------------------------------------------------------------
-- Public Toggle / Show / Hide & Event Wiring
------------------------------------------------------------------------

function Checklist:Show()
    local f = self:BuildFrame()
    f:Show()
    if f.Raise then
        f:Raise()
    end
    self:Refresh()
end

function Checklist:Hide()
    if self.frame then
        self.frame:Hide()
    end
end

function Checklist:Toggle()
    local f = self:BuildFrame()
    if f:IsShown() then
        f:Hide()
    else
        f:Show()
        if f.Raise then
            f:Raise()
        end
    end
end

function Checklist:Init()
    local refreshPending = false
    local function ScheduleChecklistRefresh()
        if not self.frame or not self.frame:IsShown() or refreshPending then
            return
        end
        refreshPending = true
        ns.After(0.15, function()
            refreshPending = false
            if self.frame and self.frame:IsShown() then
                self:Refresh()
            end
        end)
    end

    for _, ev in ipairs({
        "BAG_UPDATE_DELAYED",
        "PLAYER_EQUIPMENT_CHANGED",
        "SKILL_LINES_CHANGED",
        "LEARNED_SPELL_IN_TAB",
        "SPELLS_CHANGED",
        "TRADE_SKILL_UPDATE",
        "CRAFT_UPDATE",
        "BANKFRAME_OPENED",
        "PLAYERBANKSLOTS_CHANGED",
    }) do
        ns:RegisterEvent(ev, ScheduleChecklistRefresh)
    end

    ns:On("BIS_DATA_UPDATED", ScheduleChecklistRefresh)
    ns:On("BIS_PROFILE_CHANGED", ScheduleChecklistRefresh)
end
