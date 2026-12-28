-- PawnDynamic (MIT License)
-- LoadOnDemand BiS & Gear Planner with Named Profiles, Cap Suggestions, and Recipe Checklist (Interface 16001).

local _, ns = ...

local BiS = ns:NewModule("BiSPlanner")
local L = ns.L

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local GetItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
local GetItemCount = (C_Item and C_Item.GetItemCount) or _G.GetItemCount
local RequestLoadItemDataByID = C_Item and C_Item.RequestLoadItemDataByID
local LoadAddOnFn = (C_AddOns and C_AddOns.LoadAddOn) or _G.LoadAddOn

local MAX_HYDRATE_PER_PASS = 45
local MAX_UNCACHED_DISPLAY = 60

------------------------------------------------------------------------
-- Paperdoll Slot Definitions (17 Equipment Slots, 1..18 excl. Shirt)
------------------------------------------------------------------------

BiS.SLOTS = {
    { invSlot = 1,  key = "HEAD",     labelKey = "Head",           icon = 136516, locs = { INVTYPE_HEAD = true } },
    { invSlot = 2,  key = "NECK",     labelKey = "Neck",           icon = 136519, locs = { INVTYPE_NECK = true } },
    { invSlot = 3,  key = "SHOULDER", labelKey = "Shoulder",       icon = 136526, locs = { INVTYPE_SHOULDER = true } },
    { invSlot = 15, key = "BACK",     labelKey = "Back",           icon = 136521, locs = { INVTYPE_CLOAK = true } },
    { invSlot = 5,  key = "CHEST",    labelKey = "Chest",          icon = 136512, locs = { INVTYPE_CHEST = true, INVTYPE_ROBE = true } },
    { invSlot = 9,  key = "WRIST",    labelKey = "Wrist",          icon = 136530, locs = { INVTYPE_WRIST = true } },
    { invSlot = 10, key = "HANDS",    labelKey = "Hands",          icon = 136515, locs = { INVTYPE_HAND = true } },
    { invSlot = 6,  key = "WAIST",    labelKey = "Waist",          icon = 136529, locs = { INVTYPE_WAIST = true } },
    { invSlot = 7,  key = "LEGS",     labelKey = "Legs",           icon = 136517, locs = { INVTYPE_LEGS = true } },
    { invSlot = 8,  key = "FEET",     labelKey = "Feet",           icon = 136513, locs = { INVTYPE_FEET = true } },
    { invSlot = 11, key = "FINGER1",  labelKey = "Finger 1",       icon = 136514, locs = { INVTYPE_FINGER = true } },
    { invSlot = 12, key = "FINGER2",  labelKey = "Finger 2",       icon = 136514, locs = { INVTYPE_FINGER = true } },
    { invSlot = 13, key = "TRINKET1", labelKey = "Trinket 1",      icon = 136528, locs = { INVTYPE_TRINKET = true } },
    { invSlot = 14, key = "TRINKET2", labelKey = "Trinket 2",      icon = 136528, locs = { INVTYPE_TRINKET = true } },
    { invSlot = 16, key = "MAINHAND", labelKey = "Main Hand",      icon = 136518, locs = { INVTYPE_WEAPON = true, INVTYPE_WEAPONMAINHAND = true, INVTYPE_2HWEAPON = true } },
    { invSlot = 17, key = "OFFHAND",  labelKey = "Off Hand",       icon = 136524, locs = { INVTYPE_WEAPON = true, INVTYPE_WEAPONOFFHAND = true, INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true } },
    { invSlot = 18, key = "RANGED",   labelKey = "Ranged / Relic", icon = 136520, locs = { INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true, INVTYPE_RELIC = true } },
}

local SLOT_BY_INV = {}
for _, def in ipairs(BiS.SLOTS) do
    SLOT_BY_INV[def.invSlot] = def
end

function BiS:GetSlotDef(invSlot)
    return SLOT_BY_INV[invSlot]
end

BiS.CATEGORIES = {
    { key = "ALL",         labelKey = "All" },
    { key = "DUNGEON",     labelKey = "Dungeon" },
    { key = "RAID",        labelKey = "Raid" },
    { key = "QUEST_WORLD", labelKey = "Quest/World" },
    { key = "VENDOR_PVP",  labelKey = "Vendor/PvP" },
    { key = "CRAFT",       labelKey = "Crafting" },
}

BiS.PICKER_CATEGORIES = {
    { key = "ALL",         labelKey = "All" },
    { key = "INSTANCES",   labelKey = "Instances" },
    { key = "QUEST_WORLD", labelKey = "World/Quest" },
    { key = "CRAFT",       labelKey = "Professions" },
    { key = "VENDOR",      labelKey = "Vendor" },
    { key = "FACTIONS",    labelKey = "Factions" },
    { key = "PVP",         labelKey = "PvP" },
}

BiS.PROFESSIONS = {
    { id = 0,   labelKey = "All",            spellID = nil },
    { id = 164, labelKey = "Blacksmithing",  spellID = 2018 },
    { id = 165, labelKey = "Leatherworking", spellID = 2108 },
    { id = 197, labelKey = "Tailoring",      spellID = 3908 },
    { id = 202, labelKey = "Engineering",    spellID = 4036 },
    { id = 171, labelKey = "Alchemy",        spellID = 2259 },
    { id = 333, labelKey = "Enchanting",     spellID = 7411 },
    { id = 185, labelKey = "Cooking",        spellID = 2550 },
    { id = 129, labelKey = "First Aid",      spellID = 3273 },
    { id = 356, labelKey = "Fishing",        spellID = 7620 },
    { id = 186, labelKey = "Mining",         spellID = 2575 },
    { id = 393, labelKey = "Skinning",       spellID = 8613 },
    { id = 13,  labelKey = "Poisons",        spellID = 2842 },
}

local PROF_BY_ID = {}
for _, p in ipairs(BiS.PROFESSIONS) do
    PROF_BY_ID[p.id] = p
end

local ARMOR_SUBCLASS_MAP = {
    [1] = "IsCloth",
    [2] = "IsLeather",
    [3] = "IsMail",
    [4] = "IsPlate",
    [6] = "IsShield",
}

local WEAPON_SUBCLASS_MAP = {
    [0] = "IsAxe",
    [1] = "Is2HAxe",
    [2] = "IsBow",
    [3] = "IsGun",
    [4] = "IsMace",
    [5] = "Is2HMace",
    [6] = "IsPolearm",
    [7] = "IsSword",
    [8] = "Is2HSword",
    [10] = "IsStaff",
    [13] = "IsFist",
    [15] = "IsDagger",
    [16] = "IsThrown",
    [18] = "IsCrossbow",
    [19] = "IsWand",
}

local function ResolveQuickItemTypeKey(equipLoc, classID, subclassID)
    if equipLoc == "INVTYPE_CLOAK" then
        return nil
    end
    if classID == 4 and subclassID then
        return ARMOR_SUBCLASS_MAP[subclassID]
    end
    if classID == 2 and subclassID then
        return WEAPON_SUBCLASS_MAP[subclassID]
    end
    if equipLoc == "INVTYPE_HOLDABLE" then
        return "IsFrill"
    elseif equipLoc == "INVTYPE_RELIC" then
        return "IsRelic"
    end
    return nil
end

local DUAL_WIELD_CLASSES = {
    WARRIOR = true,
    ROGUE = true,
    HUNTER = true,
    SHAMAN = true,
}

------------------------------------------------------------------------
-- SavedVariables BiS Profile Management
------------------------------------------------------------------------

local function EnsureCharTables()
    if not ns.char then
        return nil
    end
    if type(ns.char.bisProfiles) ~= "table" then
        ns.char.bisProfiles = {}
    end
    return ns.char.bisProfiles
end

local function NextProfileID(profiles, baseName)
    local slug = ns.Trim(baseName or "bis"):lower():gsub("[^%w]+", "_")
    if slug == "" then
        slug = "bis"
    end
    local id = "bis_" .. slug
    local n = 1
    while profiles[id] do
        n = n + 1
        id = "bis_" .. slug .. "_" .. tostring(n)
    end
    return id
end

local function EnsureProfileStructure(p, id)
    if type(p) ~= "table" then
        p = {}
    end
    p.id = p.id or id
    p.name = ns.PlainText(p.name) or L["Default BiS"]
    if type(p.slots) ~= "table" then
        p.slots = {}
    end
    if type(p.enchants) ~= "table" then
        p.enchants = {}
    end
    if type(p.recipes) ~= "table" then
        p.recipes = {}
    end
    p.targetLevel = (p.targetLevel == 60) and 60 or nil
    p.createdAt = tonumber(p.createdAt) or (time and time() or 0)
    return p
end

local function EnsureAtLeastOneProfile()
    local profiles = EnsureCharTables()
    if not profiles then
        return nil
    end
    local count = 0
    local firstID = nil
    for id, prof in pairs(profiles) do
        profiles[id] = EnsureProfileStructure(prof, id)
        count = count + 1
        if not firstID then
            firstID = id
        end
    end
    if count == 0 then
        local defID = "bis_default"
        profiles[defID] = EnsureProfileStructure({ id = defID, name = L["Default BiS"] }, defID)
        ns.char.activeBisProfile = defID
        return profiles[defID]
    end
    if not ns.char.activeBisProfile or not profiles[ns.char.activeBisProfile] then
        ns.char.activeBisProfile = firstID
    end
    return profiles[ns.char.activeBisProfile]
end

function BiS:GetProfiles()
    local profiles = EnsureCharTables()
    if not profiles then
        return {}
    end
    EnsureAtLeastOneProfile()
    local list = {}
    for _, prof in pairs(profiles) do
        list[#list + 1] = prof
    end
    table.sort(list, function(a, b)
        if a.createdAt ~= b.createdAt then
            return (a.createdAt or 0) < (b.createdAt or 0)
        end
        return (a.name or "") < (b.name or "")
    end)
    return list
end

function BiS:GetActiveProfile()
    return EnsureAtLeastOneProfile()
end

function BiS:SetActiveProfile(id)
    local profiles = EnsureCharTables()
    if profiles and id and profiles[id] then
        ns.char.activeBisProfile = id
        ns:Fire("BIS_PROFILE_CHANGED")
        return true
    end
    return false
end

function BiS:CreateProfile(name)
    name = ns.Trim(name)
    if name == "" then
        return false, L["Name required"]
    end
    local profiles = EnsureCharTables()
    if not profiles then
        return false, "DB not ready"
    end
    for _, prof in pairs(profiles) do
        if ns.Lower(prof.name or "") == ns.Lower(name) then
            return false, L["Name already exists"]
        end
    end
    local id = NextProfileID(profiles, name)
    profiles[id] = EnsureProfileStructure({
        id = id,
        name = name,
        slots = {},
        enchants = {},
        recipes = {},
        createdAt = time and time() or 0,
    }, id)
    ns.char.activeBisProfile = id
    self:RebuildTooltipIndex()
    ns:Fire("BIS_PROFILE_CHANGED")
    return true, profiles[id]
end

function BiS:DuplicateProfile(sourceID, newName)
    newName = ns.Trim(newName)
    if newName == "" then
        return false, L["Name required"]
    end
    local profiles = EnsureCharTables()
    if not profiles or not profiles[sourceID] then
        return false, "Source not found"
    end
    for _, prof in pairs(profiles) do
        if ns.Lower(prof.name or "") == ns.Lower(newName) then
            return false, L["Name already exists"]
        end
    end
    local src = profiles[sourceID]
    local id = NextProfileID(profiles, newName)
    local copy = {
        id = id,
        name = newName,
        slots = {},
        enchants = {},
        recipes = {},
        targetLevel = (src.targetLevel == 60) and 60 or nil,
        createdAt = time and time() or 0,
    }
    for s, itemID in pairs(src.slots or {}) do
        copy.slots[s] = itemID
    end
    for s, enchID in pairs(src.enchants or {}) do
        copy.enchants[s] = enchID
    end
    for rID, flag in pairs(src.recipes or {}) do
        if flag then
            copy.recipes[rID] = true
        end
    end
    profiles[id] = copy
    ns.char.activeBisProfile = id
    self:RebuildTooltipIndex()
    ns:Fire("BIS_PROFILE_CHANGED")
    return true, copy
end

function BiS:RenameProfile(id, newName)
    newName = ns.Trim(newName)
    if newName == "" then
        return false, L["Name required"]
    end
    local profiles = EnsureCharTables()
    if not profiles or not profiles[id] then
        return false, "Profile not found"
    end
    for pid, prof in pairs(profiles) do
        if pid ~= id and ns.Lower(prof.name or "") == ns.Lower(newName) then
            return false, L["Name already exists"]
        end
    end
    local oldName = profiles[id].name
    profiles[id].name = newName
    self:RebuildTooltipIndex(oldName, newName)
    ns:Fire("BIS_PROFILE_CHANGED")
    return true
end

function BiS:DeleteProfile(id)
    local profiles = EnsureCharTables()
    if not profiles or not profiles[id] then
        return false
    end
    profiles[id] = nil
    if ns.char.activeBisProfile == id then
        ns.char.activeBisProfile = nil
    end
    EnsureAtLeastOneProfile()
    self:RebuildTooltipIndex()
    ns:Fire("BIS_PROFILE_CHANGED")
    return true
end

local function IsTwoHandItemID(itemID)
    local numID = tonumber(itemID)
    if not numID or numID <= 0 then
        return false
    end
    if BiS.itemByID and BiS.itemByID[numID] and BiS.itemByID[numID].equipLoc == "INVTYPE_2HWEAPON" then
        return true
    end
    if type(GetItemInfoInstant) == "function" then
        local ok, _, _, _, loc = pcall(GetItemInfoInstant, numID)
        if ok and ns.PlainText(loc) == "INVTYPE_2HWEAPON" then
            return true
        end
    end
    return false
end

local PARTNER_SLOT = {
    [11] = 12,
    [12] = 11,
    [13] = 14,
    [14] = 13,
    [16] = 17,
    [17] = 16,
}

local function ResolveCandidateEquipLoc(itemID, info)
    if info and info.equipLoc then
        return info.equipLoc
    end
    local numID = tonumber(itemID)
    if numID and BiS.itemByID and BiS.itemByID[numID] and BiS.itemByID[numID].equipLoc then
        return BiS.itemByID[numID].equipLoc
    end
    if numID and type(GetItemInfoInstant) == "function" then
        local ok, _, _, _, loc = pcall(GetItemInfoInstant, numID)
        if ok then
            return ns.PlainText(loc)
        end
    end
    return nil
end

local function IsItemUniqueFlag(itemID, info)
    if info and info.isUnique ~= nil then
        return info.isUnique and true or false
    end
    if itemID and ns.Parser and ns.Parser.Get then
        local parsed = ns.Parser:Get("item:" .. tostring(itemID))
        if parsed and parsed ~= false then
            return parsed.isUnique and true or false
        end
    end
    return false
end

local function IsSlotTypeAllowed(invSlot, equipLoc, scale)
    local cls = (scale and scale.class) or ns.class
    local ut = (scale and scale.unusableTypes) or {}
    local canDWOffhand = DUAL_WIELD_CLASSES[cls] and not ut.IsOffHand

    if invSlot == 16 then
        if equipLoc == "INVTYPE_WEAPONOFFHAND" or equipLoc == "INVTYPE_SHIELD" or equipLoc == "INVTYPE_HOLDABLE" then
            return false
        end
    elseif invSlot == 17 then
        if equipLoc == "INVTYPE_WEAPONMAINHAND" or equipLoc == "INVTYPE_2HWEAPON" then
            return false
        end
        if (equipLoc == "INVTYPE_WEAPON" or equipLoc == "INVTYPE_WEAPONOFFHAND") and not canDWOffhand then
            return false
        end
    end
    return true
end

local function IsBlockedByPartnerSlot(profile, invSlot, itemID, info, scale)
    local numID = tonumber(itemID)
    if not numID or numID <= 0 then
        return false
    end
    local partner = PARTNER_SLOT[invSlot]
    local partnerID = partner and profile and profile.slots and profile.slots[partner]
    if partnerID and partnerID == numID then
        if invSlot == 11 or invSlot == 12 or invSlot == 13 or invSlot == 14 then
            if IsItemUniqueFlag(numID, info) then
                return true
            end
        elseif invSlot == 16 or invSlot == 17 then
            local equipLoc = ResolveCandidateEquipLoc(numID, info)
            local cls = (scale and scale.class) or ns.class
            local ut = (scale and scale.unusableTypes) or {}
            local canDWOffhand = DUAL_WIELD_CLASSES[cls] and not ut.IsOffHand
            if IsItemUniqueFlag(numID, info) or not canDWOffhand or equipLoc ~= "INVTYPE_WEAPON" then
                return true
            end
        end
    end
    return false
end

local function CanEquipInSlotWithPartner(profile, invSlot, itemID, info, scale)
    local numID = tonumber(itemID)
    if not numID or numID <= 0 then
        return true
    end
    local equipLoc = ResolveCandidateEquipLoc(numID, info)
    if not IsSlotTypeAllowed(invSlot, equipLoc, scale) then
        return false
    end
    return not IsBlockedByPartnerSlot(profile, invSlot, numID, info, scale)
end

function BiS:SetSlotItem(invSlot, itemID)
    local prof = self:GetActiveProfile()
    if not prof or not SLOT_BY_INV[invSlot] then
        return false
    end
    local numID = itemID and tonumber(itemID) or nil
    if numID then
        local scale = (ns.Scales and ns.Scales.GetSelected and ns.Scales:GetSelected()) or nil
        if not CanEquipInSlotWithPartner(prof, invSlot, numID, nil, scale) then
            return false
        end
        prof.slots[invSlot] = numID
        if invSlot == 16 and IsTwoHandItemID(numID) then
            prof.slots[17] = nil
            prof.enchants[17] = nil
        elseif invSlot == 17 and prof.slots[16] and IsTwoHandItemID(prof.slots[16]) then
            prof.slots[16] = nil
            prof.enchants[16] = nil
        end
    else
        prof.slots[invSlot] = nil
    end
    self:RebuildTooltipIndex()
    ns:Fire("BIS_PROFILE_CHANGED")
    return true
end

function BiS:SetSlotEnchant(invSlot, enchantID)
    local prof = self:GetActiveProfile()
    if not prof or not SLOT_BY_INV[invSlot] then
        return
    end
    prof.enchants[invSlot] = enchantID or nil
    ns:Fire("BIS_PROFILE_CHANGED")
end

function BiS:ClearSlot(invSlot)
    local prof = self:GetActiveProfile()
    if not prof or not SLOT_BY_INV[invSlot] then
        return
    end
    prof.slots[invSlot] = nil
    prof.enchants[invSlot] = nil
    self:RebuildTooltipIndex()
    ns:Fire("BIS_PROFILE_CHANGED")
end

function BiS:SetProfileTargetLevel(level)
    local prof = self:GetActiveProfile()
    if not prof then
        return
    end
    prof.targetLevel = (level == 60) and 60 or nil
    ns:Fire("BIS_PROFILE_CHANGED")
end

------------------------------------------------------------------------
-- Compact Tooltip Index (Items, Derived Recipes & Boss NPCs)
------------------------------------------------------------------------

local function CollectOriginNpcIDs(origin)
    local ids = {}
    if type(origin) ~= "table" then
        return ids
    end
    local seen = {}
    local single = tonumber(origin.npc)
    if single and single > 0 then
        seen[single] = true
        ids[#ids + 1] = single
    end
    if type(origin.npcs) == "table" then
        for _, v in ipairs(origin.npcs) do
            local nid = tonumber(v)
            if nid and nid > 0 and not seen[nid] then
                seen[nid] = true
                ids[#ids + 1] = nid
            end
        end
    end
    return ids
end

local function ResolveCachedItemName(itemID, fallbackName, oldNameCache)
    if itemID and itemID > 0 then
        local gfn = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
        if type(gfn) == "function" then
            local ok, n = pcall(gfn, itemID)
            local plain = ok and ns.PlainText(n) or nil
            if plain and plain ~= "" then
                return plain
            end
        end
        if oldNameCache and oldNameCache[itemID] and oldNameCache[itemID] ~= "" then
            return oldNameCache[itemID]
        end
    end
    return fallbackName
end

function BiS:RebuildTooltipIndex(renamedFrom, renamedTo)
    if not ns.char then
        return
    end
    local oldIdx = type(ns.char.bisTooltipIndex) == "table" and ns.char.bisTooltipIndex or nil
    local oldNameCache = {}
    if oldIdx and type(oldIdx.npcs) == "table" then
        for _, list in pairs(oldIdx.npcs) do
            if type(list) == "table" then
                for _, e in ipairs(list) do
                    if type(e) == "table" and e.itemID and e.itemName and e.itemName ~= "" then
                        oldNameCache[e.itemID] = e.itemName
                    end
                end
            end
        end
    end

    local newItems = {}
    local newNpcs = {}
    local itemProfSeen = {}
    local npcPairSeen = {}
    local validProfNames = {}
    local plannedByProf = {}

    local function AddItemEntry(itemID, profName, isRecipe)
        if not itemID or itemID <= 0 or not profName or profName == "" then
            return
        end
        local rec = newItems[itemID]
        if not rec then
            rec = { profiles = {}, isRecipe = isRecipe and true or false }
            newItems[itemID] = rec
            itemProfSeen[itemID] = {}
        elseif not isRecipe then
            rec.isRecipe = false
        end
        if not itemProfSeen[itemID][profName] then
            itemProfSeen[itemID][profName] = true
            rec.profiles[#rec.profiles + 1] = profName
        end
    end

    local function AddNpcEntry(npcID, profName, itemID, itemName, isRecipe)
        if not npcID or npcID <= 0 or not profName or profName == "" or not itemID or itemID <= 0 then
            return
        end
        if not newNpcs[npcID] then
            newNpcs[npcID] = {}
            npcPairSeen[npcID] = {}
        end
        local dedupKey = profName .. ":" .. tostring(itemID)
        if not npcPairSeen[npcID][dedupKey] then
            npcPairSeen[npcID][dedupKey] = true
            newNpcs[npcID][#newNpcs[npcID] + 1] = {
                profile = profName,
                itemID = itemID,
                itemName = itemName or ("Item #" .. tostring(itemID)),
                isRecipe = isRecipe and true or false,
            }
        end
    end

    for _, prof in ipairs(self:GetProfiles()) do
        local pName = prof.name
        if pName and pName ~= "" then
            validProfNames[pName] = true
            plannedByProf[pName] = {}
            if type(prof.slots) == "table" then
                for _, slotDef in ipairs(self.SLOTS) do
                    local plannedID = prof.slots[slotDef.invSlot]
                    if plannedID and plannedID > 0 then
                        plannedByProf[pName][plannedID] = true
                        AddItemEntry(plannedID, pName, false)
                        if self.indexBuilt then
                            local dbEntry = self.itemByID and self.itemByID[plannedID]
                            local origin = dbEntry and dbEntry.rec and dbEntry.rec.origin
                            local itemName = ResolveCachedItemName(plannedID, ("Item #%d"):format(plannedID), oldNameCache)
                            for _, npcID in ipairs(CollectOriginNpcIDs(origin)) do
                                AddNpcEntry(npcID, pName, plannedID, itemName, false)
                            end
                        end
                    end
                end
            end
            if self.indexBuilt then
                local req = self:GetRequiredRecipes(prof)
                for _, r in ipairs((req and req.items) or {}) do
                    if r.itemID and r.itemID > 0 then
                        AddItemEntry(r.itemID, pName, true)
                        local origin = r.rec and r.rec.origin
                        local recName = ResolveCachedItemName(r.itemID, r.name or ("Recipe #%d"):format(r.itemID), oldNameCache)
                        for _, npcID in ipairs(CollectOriginNpcIDs(origin)) do
                            AddNpcEntry(npcID, pName, r.itemID, recName, true)
                        end
                    end
                end
            end
        end
    end

    -- Preserve cached recipe & NPC links across sessions while PawnDynamic_Data is unloaded
    if not self.indexBuilt and oldIdx then
        if type(oldIdx.items) == "table" then
            for itemID, oldEntry in pairs(oldIdx.items) do
                if type(oldEntry) == "table" and oldEntry.isRecipe and type(oldEntry.profiles) == "table" then
                    for _, rawName in ipairs(oldEntry.profiles) do
                        local pName = (renamedFrom and rawName == renamedFrom) and renamedTo or rawName
                        if pName and validProfNames[pName] then
                            AddItemEntry(itemID, pName, true)
                        end
                    end
                end
            end
        end
        if type(oldIdx.npcs) == "table" then
            for npcID, list in pairs(oldIdx.npcs) do
                if type(list) == "table" then
                    for _, e in ipairs(list) do
                        if type(e) == "table" and e.itemID then
                            local pName = (renamedFrom and e.profile == renamedFrom) and renamedTo or e.profile
                            if pName and validProfNames[pName] then
                                local keep = e.isRecipe or (plannedByProf[pName] and plannedByProf[pName][e.itemID])
                                if keep then
                                    local itemName = ResolveCachedItemName(e.itemID, e.itemName, oldNameCache)
                                    AddNpcEntry(npcID, pName, e.itemID, itemName, e.isRecipe)
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    ns.char.bisTooltipIndex = {
        items = newItems,
        npcs = newNpcs,
    }
end

function BiS:ToggleRecipe(recipeItemID)
    local prof = self:GetActiveProfile()
    if not prof or not recipeItemID then
        return false
    end
    local added = false
    if prof.recipes[recipeItemID] then
        prof.recipes[recipeItemID] = nil
    else
        prof.recipes[recipeItemID] = true
        added = true
    end
    ns:Fire("BIS_PROFILE_CHANGED")
    return added
end

function BiS:IsRecipeTracked(recipeItemID)
    local prof = self:GetActiveProfile()
    return prof and prof.recipes and prof.recipes[recipeItemID] and true or false
end

function BiS:GetTrackedRecipeCount(profile)
    local req = self:GetRequiredRecipes(profile)
    return req.total or 0, req.owned or 0
end

function BiS:GetOpenProfilesForItem(itemID)
    itemID = ns.PlainNumber(itemID)
    if not itemID or itemID <= 0 then
        return nil
    end
    local idx = ns.char and ns.char.bisTooltipIndex
    local items = idx and idx.items
    local entry = items and items[itemID]
    if type(entry) ~= "table" or type(entry.profiles) ~= "table" or #entry.profiles == 0 then
        return nil
    end
    if self:GetOwnershipStatus(itemID) ~= nil then
        return nil
    end
    return entry.profiles, entry.isRecipe and true or false
end

------------------------------------------------------------------------
-- Ownership & Client Localization Helpers
------------------------------------------------------------------------

function BiS:GetOwnershipStatus(itemID)
    if not itemID or itemID <= 0 then
        return nil
    end
    if type(_G.GetInventoryItemID) == "function" then
        for s = 1, 18 do
            local ok, eqID = pcall(_G.GetInventoryItemID, "player", s)
            if ok and ns.PlainNumber(eqID) == itemID then
                return "EQUIPPED"
            end
        end
    end
    if type(GetItemCount) == "function" then
        local ok, count = pcall(GetItemCount, itemID, true)
        if ok and (ns.PlainNumber(count, 0) or 0) > 0 then
            return "BAGS"
        end
    end
    return nil
end

function BiS:ParseItemIDFromInput(text)
    if type(text) ~= "string" then
        return nil
    end
    local idStr = text:match("item:(%d+)") or text:match("^%s*(%d+)%s*$")
    local id = idStr and tonumber(idStr) or nil
    if id and id > 0 then
        return id
    end
    return nil
end

function BiS:GetEquippedItemID(invSlot, scale)
    if not invSlot then
        return nil
    end
    if scale and ns.Caps and ns.Caps.GetEffectiveContextForScale then
        local ctx = ns.Caps:GetEffectiveContextForScale(scale)
        if ctx and ctx.isFrozen and type(ctx.slotLinks) == "table" and ctx.slotLinks[invSlot] then
            local snapID = self:ParseItemIDFromInput(ns.PlainText(ctx.slotLinks[invSlot]))
            if snapID then
                return snapID
            end
        end
    end
    if type(_G.GetInventoryItemID) == "function" then
        local ok, eqID = pcall(_G.GetInventoryItemID, "player", invSlot)
        local n = ok and ns.PlainNumber(eqID) or nil
        if n and n > 0 then
            return n
        end
    end
    return nil
end

function BiS:GetItemOriginText(itemID)
    if not itemID or not self.itemByID then
        return ""
    end
    local dbEntry = self.itemByID[itemID]
    if not dbEntry or not dbEntry.rec then
        return ""
    end
    return self:FormatOrigin(dbEntry.rec, itemID) or ""
end

function BiS:GetSlotEnchantName(enchantID)
    if not enchantID or not ns.Enchants or not ns.Enchants.GetByID then
        return nil
    end
    local entry = ns.Enchants:GetByID(enchantID)
    if not entry then
        return nil
    end
    return ns.Enchants:GetLocalizedName(entry)
end

function BiS:GetSlotEnchantShortLabel(enchantID)
    if not enchantID or not ns.Enchants or not ns.Enchants.GetByID then
        return nil
    end
    local entry = ns.Enchants:GetByID(enchantID)
    if not entry then
        return nil
    end
    local statsStr = ns.Enchants.FormatStats and ns.Enchants:FormatStats(entry) or ""
    if statsStr and statsStr ~= "" then
        return statsStr
    end
    return ns.Enchants:GetLocalizedName(entry)
end

function BiS:GetEnchantIcon(entry)
    if not entry then
        return 136244
    end
    if entry.itemID then
        if C_Item and type(C_Item.GetItemIconByID) == "function" then
            local ok, tex = pcall(C_Item.GetItemIconByID, entry.itemID)
            tex = ok and ns.Plain(tex) or nil
            if tex then return tex end
        elseif type(_G.GetItemIcon) == "function" then
            local ok, tex = pcall(_G.GetItemIcon, entry.itemID)
            tex = ok and ns.Plain(tex) or nil
            if tex then return tex end
        end
        local ifn = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
        if type(ifn) == "function" then
            local ok, _, _, _, _, tex = pcall(ifn, entry.itemID)
            tex = ok and ns.Plain(tex) or nil
            if tex then return tex end
        end
    end
    if entry.spellID then
        if C_Spell and type(C_Spell.GetSpellTexture) == "function" then
            local ok, tex = pcall(C_Spell.GetSpellTexture, entry.spellID)
            tex = ok and ns.Plain(tex) or nil
            if tex then return tex end
        elseif type(_G.GetSpellTexture) == "function" then
            local ok, tex = pcall(_G.GetSpellTexture, entry.spellID)
            tex = ok and ns.Plain(tex) or nil
            if tex then return tex end
        end
    end
    return 136244 -- Interface\Icons\Trade_Engraving
end

local FIXED_ENCHANT_SLOTS = {
    [1]  = { "HEAD" },
    [2]  = { "NECK" },
    [3]  = { "SHOULDER" },
    [15] = { "BACK" },
    [5]  = { "CHEST" },
    [9]  = { "WRIST" },
    [10] = { "HANDS" },
    [7]  = { "LEGS" },
    [8]  = { "FEET" },
}

local function ResolvePlannedItemEquipMeta(self, itemID)
    if not itemID or itemID <= 0 then
        return nil, nil
    end
    local equipLoc, subclassID = nil, nil
    local dbEntry = self.itemByID and self.itemByID[itemID]
    if dbEntry then
        equipLoc = dbEntry.equipLoc
        subclassID = dbEntry.subclassID
    end
    if not equipLoc or not subclassID then
        local ifn = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
        if type(ifn) == "function" then
            local ok, _, _, _, eLoc, _, _, subID = pcall(ifn, itemID)
            if ok then
                equipLoc = equipLoc or ns.PlainText(eLoc)
                subclassID = subclassID or ns.PlainNumber(subID)
            end
        end
    end
    return equipLoc, subclassID
end

function BiS:GetEnchantSlotKeys(invSlot, scale, profile)
    if FIXED_ENCHANT_SLOTS[invSlot] then
        return FIXED_ENCHANT_SLOTS[invSlot]
    end
    if invSlot ~= 16 and invSlot ~= 17 and invSlot ~= 18 then
        return {}
    end

    profile = profile or self:GetActiveProfile()
    local plannedID = profile and profile.slots and profile.slots[invSlot]
    local classToken = (scale and scale.class) or ns.class
    local ut = (scale and scale.unusableTypes) or {}

    if invSlot == 16 then
        if plannedID and plannedID > 0 then
            local equipLoc = ResolvePlannedItemEquipMeta(self, plannedID)
            if equipLoc == "INVTYPE_2HWEAPON" then
                return { "WEAPON_2H" }
            end
            return { "WEAPON_1H" }
        end
        local keys = {}
        if not (scale and scale.hide1H) then
            keys[#keys + 1] = "WEAPON_1H"
        end
        if not (scale and scale.hide2H) then
            keys[#keys + 1] = "WEAPON_2H"
        end
        if #keys == 0 then
            return { "WEAPON_1H", "WEAPON_2H" }
        end
        return keys
    end

    if invSlot == 17 then
        if plannedID and plannedID > 0 then
            local equipLoc = ResolvePlannedItemEquipMeta(self, plannedID)
            if equipLoc == "INVTYPE_SHIELD" then
                return { "SHIELD" }
            elseif equipLoc == "INVTYPE_HOLDABLE" then
                return { "OFFHAND" }
            elseif equipLoc == "INVTYPE_WEAPON" or equipLoc == "INVTYPE_WEAPONOFFHAND" then
                return { "WEAPON_1H" }
            end
            return {}
        end
        local keys = {}
        if (classToken == "WARRIOR" or classToken == "PALADIN" or classToken == "SHAMAN") and not ut.IsShield then
            keys[#keys + 1] = "SHIELD"
        end
        if not ut.IsFrill then
            keys[#keys + 1] = "OFFHAND"
        end
        if DUAL_WIELD_CLASSES[classToken] and not ut.IsOffHand then
            keys[#keys + 1] = "WEAPON_1H"
        end
        return keys
    end

    -- invSlot == 18 (Ranged / Relic)
    if plannedID and plannedID > 0 then
        local equipLoc, subclassID = ResolvePlannedItemEquipMeta(self, plannedID)
        if equipLoc == "INVTYPE_RANGED" or (equipLoc == "INVTYPE_RANGEDRIGHT" and subclassID ~= 19) then
            return { "RANGED" }
        end
        return {}
    end
    if (classToken == "HUNTER" or classToken == "WARRIOR" or classToken == "ROGUE")
        and not (ut.IsBow and ut.IsGun and ut.IsCrossbow)
    then
        return { "RANGED" }
    end
    return {}
end

function BiS:IsSlotEnchantable(invSlot, scale, profile)
    if not ns.Enchants or not ns.Enchants.GetForSlot then
        return false
    end
    local slotKeys = self:GetEnchantSlotKeys(invSlot, scale, profile)
    if #slotKeys == 0 then
        return false
    end
    local classToken = (scale and scale.class) or ns.class
    for _, sk in ipairs(slotKeys) do
        local entries = ns.Enchants:GetForSlot(sk, classToken)
        if entries and #entries > 0 then
            return true
        end
    end
    return false
end

function BiS:GetSlotEnchantCandidates(invSlot, scale, opts)
    opts = opts or {}
    local profile = self:GetActiveProfile()
    local slotKeys = self:GetEnchantSlotKeys(invSlot, scale, profile)
    if #slotKeys == 0 or not ns.Enchants or not ns.Enchants.GetForSlot then
        return { items = {}, slotEnchantable = false }
    end

    local classToken = (scale and scale.class) or ns.class
    local search = ns.Lower(ns.Trim(opts.search or ""))
    local plannedEnchantID = profile and profile.enchants and profile.enchants[invSlot]

    local seen = {}
    local results = {}
    for _, sk in ipairs(slotKeys) do
        local entries = ns.Enchants:GetForSlot(sk, classToken) or {}
        for _, entry in ipairs(entries) do
            if entry and entry.id and not seen[entry.id] then
                seen[entry.id] = true
                local name = ns.Enchants:GetLocalizedName(entry) or entry.id
                local statsText = ns.Enchants:FormatStats(entry) or ""
                local originText = ns.Enchants:GetLocalizedOrigin(entry) or ""

                local matchSearch = true
                if search ~= "" then
                    local nl = ns.Lower(name)
                    local sl = ns.Lower(statsText)
                    local ol = ns.Lower(originText)
                    matchSearch = (nl:find(search, 1, true) ~= nil)
                        or (sl:find(search, 1, true) ~= nil)
                        or (ol:find(search, 1, true) ~= nil)
                end

                if matchSearch then
                    local effEP, rawEP, anyCapped = 0, 0, false
                    if scale and ns.Enchants.ScoreEnchant then
                        effEP, rawEP, anyCapped = ns.Enchants:ScoreEnchant(entry, scale)
                    end
                    results[#results + 1] = {
                        id = entry.id,
                        entry = entry,
                        name = name,
                        statsText = statsText,
                        originText = originText,
                        icon = self:GetEnchantIcon(entry),
                        effectiveEP = effEP or 0,
                        rawEP = rawEP or 0,
                        anyCapped = anyCapped and true or false,
                        isPlanned = (plannedEnchantID == entry.id),
                    }
                end
            end
        end
    end

    table.sort(results, function(a, b)
        local diff = (a.effectiveEP or 0) - (b.effectiveEP or 0)
        if math.abs(diff) > 0.001 then
            return diff > 0
        end
        local rDiff = (a.rawEP or 0) - (b.rawEP or 0)
        if math.abs(rDiff) > 0.001 then
            return rDiff > 0
        end
        return (a.name or "") < (b.name or "")
    end)

    return { items = results, slotEnchantable = true }
end

local profNameCache = {}
function BiS:GetProfessionName(profID)
    profID = tonumber(profID) or 0
    if profID == 0 then
        return L["Recipe"]
    end
    if profNameCache[profID] then
        return profNameCache[profID]
    end
    local pDef = PROF_BY_ID[profID]
    local resolved = nil
    if pDef and pDef.spellID then
        if C_Spell and C_Spell.GetSpellName then
            local ok, n = pcall(C_Spell.GetSpellName, pDef.spellID)
            if ok then
                resolved = ns.PlainText(n)
            end
        elseif type(_G.GetSpellInfo) == "function" then
            local ok, n = pcall(_G.GetSpellInfo, pDef.spellID)
            if ok then
                resolved = ns.PlainText(n)
            end
        end
    end
    if not resolved and pDef then
        resolved = L[pDef.labelKey] or pDef.labelKey
    end
    resolved = resolved or ("Prof #" .. tostring(profID))
    profNameCache[profID] = resolved
    return resolved
end

local mapNameCache = {}
local function GetMapName(mapID)
    if not mapID then
        return nil
    end
    if mapNameCache[mapID] ~= nil then
        return mapNameCache[mapID] or nil
    end
    local name = nil
    if C_Map and C_Map.GetMapInfo then
        local ok, info = pcall(C_Map.GetMapInfo, mapID)
        if ok and type(info) == "table" then
            name = ns.PlainText(info.name)
        end
    end
    mapNameCache[mapID] = name or false
    return name
end

local factionNameCache = {}
local function GetFactionName(factionID)
    if not factionID then
        return nil
    end
    if factionNameCache[factionID] ~= nil then
        return factionNameCache[factionID] or nil
    end
    local name = nil
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local ok, data = pcall(C_Reputation.GetFactionDataByID, factionID)
        if ok and type(data) == "table" then
            name = ns.PlainText(data.name)
        end
    elseif type(_G.GetFactionInfoByID) == "function" then
        local ok, fname = pcall(_G.GetFactionInfoByID, factionID)
        if ok then
            name = ns.PlainText(fname)
        end
    end
    factionNameCache[factionID] = name or false
    return name
end

function BiS:FormatOrigin(rec, itemID)
    if type(rec) ~= "table" then
        return ""
    end
    local origin = rec.origin or {}
    local cat = rec.cat or ""
    local zone = ns.PlainText(origin.zone) or GetMapName(origin.map)

    if cat == "CRAFT" then
        local pName = self:GetProfessionName(origin.prof or 0)
        if (origin.skill or 0) > 0 then
            return ("%s (%d)"):format(pName, origin.skill)
        end
        return pName
    end

    if cat == "RECIPE" then
        local pName = self:GetProfessionName(rec.prof or origin.prof or 0)
        local head = ((rec.skill or 0) > 0) and ("%s (%d)"):format(pName, rec.skill) or pName
        local kind = origin.kind or "RECIPE"
        local whereParts = {}
        if kind == "FACTION" then
            local fName = GetFactionName(origin.faction) or zone
            if fName then
                whereParts[#whereParts + 1] = L["Rep"] .. ": " .. fName
            end
            if origin.rep and origin.rep ~= "" then
                whereParts[#whereParts + 1] = origin.rep
            end
        elseif kind == "DROP" then
            if zone then
                whereParts[#whereParts + 1] = zone
            end
            if origin.boss and origin.boss ~= "" then
                whereParts[#whereParts + 1] = origin.boss
            end
        elseif kind == "QUEST" then
            if zone then
                whereParts[#whereParts + 1] = zone
            end
            if origin.quest then
                whereParts[#whereParts + 1] = (L["Quest #%d"]):format(origin.quest)
            end
        elseif kind == "VENDOR" then
            whereParts[#whereParts + 1] = zone and (L["Vendor"] .. ": " .. zone) or L["Vendor"]
        elseif kind == "WORLD" then
            whereParts[#whereParts + 1] = zone and (L["World Drop"] .. ": " .. zone) or L["World Drop"]
        else
            if zone then
                whereParts[#whereParts + 1] = zone
            end
        end
        if #whereParts > 0 then
            return head .. " — " .. table.concat(whereParts, ", ")
        end
        return head
    end

    if cat == "DUNGEON" or cat == "RAID" then
        local parts = {}
        if zone then
            parts[#parts + 1] = zone
        end
        if origin.boss and origin.boss ~= "" then
            parts[#parts + 1] = origin.boss
        elseif origin.quest then
            parts[#parts + 1] = (L["Quest #%d"]):format(origin.quest)
        end
        return #parts > 0 and table.concat(parts, " — ") or L[cat == "RAID" and "Raid" or "Dungeon"]
    end

    if cat == "FACTION" then
        local fName = GetFactionName(origin.faction) or zone
        local txt = fName and (L["Rep"] .. ": " .. fName) or L["Rep"]
        if origin.rep and origin.rep ~= "" then
            txt = txt .. " (" .. origin.rep .. ")"
        end
        return txt
    end

    if cat == "PVP" then
        local txt = zone and ("PvP: " .. zone) or "PvP"
        if origin.sub and origin.sub ~= "" then
            txt = txt .. " — " .. origin.sub
        end
        return txt
    end

    if cat == "QUEST" or origin.quest then
        local qStr = origin.quest and (L["Quest #%d"]):format(origin.quest) or L["Quest"]
        return zone and (qStr .. " — " .. zone) or qStr
    end

    if cat == "RARE" then
        return zone and (L["Rare"] .. " — " .. zone) or L["Rare"]
    end

    if cat == "VENDOR" then
        return zone and (L["Vendor"] .. " — " .. zone) or L["Vendor"]
    end

    if cat == "EVENT" then
        local ev = zone or L["Event"]
        if origin.sub and origin.sub ~= "" then
            ev = ev .. " — " .. origin.sub
        end
        return ev
    end

    if zone then
        return L["World Drop"] .. " — " .. zone
    end
    return L["World Drop"]
end

------------------------------------------------------------------------
-- LoadOnDemand Data Loading & In-Memory Indexing
------------------------------------------------------------------------

BiS.dataLoaded = false
BiS.indexBuilt = false
BiS.loadError = nil
BiS.byEquipLoc = {}
BiS.itemByID = {}
BiS.recipesList = {}
BiS.recipeByID = {}
BiS.pendingItems = {}
BiS.hydrateTimerPending = false
BiS.pendingSetItems = {}
BiS.setRetryCounts = {}
BiS.setRetryTimerPending = false
local SET_RETRY_DELAYS = { 0.5, 1.5, 3.0 }
local MAX_SET_RETRIES = #SET_RETRY_DELAYS
local sessionHydratedItems = {}

local function GetActiveSources()
    if ns.Enchants and type(ns.Enchants.ACTIVE_SOURCES) == "table" then
        return ns.Enchants.ACTIVE_SOURCES
    end
    return { CORE = true, ONY = true, FOREVER_NEW = true }
end

function BiS:EnsureDataLoaded()
    if self.indexBuilt and ns.Data then
        return true
    end
    if not ns.Data or not ns.Data.Dungeons then
        if type(LoadAddOnFn) ~= "function" then
            self.loadError = "MISSING_API"
            return false, self.loadError
        end
        local ok, loaded, reason = pcall(LoadAddOnFn, "PawnDynamic_Data")
        if not ok or not loaded or not ns.Data or not ns.Data.Dungeons then
            self.loadError = ns.PlainText(reason) or "NOT_LOADED"
            return false, self.loadError
        end
    end
    self.dataLoaded = true
    self.loadError = nil
    if not self.indexBuilt then
        self:BuildIndex()
    end
    return true
end

function BiS:BuildIndex()
    if not ns.Data then
        return
    end
    local activeSources = GetActiveSources()
    local byLoc = {}
    local byID = {}

    local function IngestGearTable(tbl, filterCat)
        if type(tbl) ~= "table" then
            return
        end
        for itemID, rec in pairs(tbl) do
            if type(rec) == "table" and activeSources[rec.src] == true then
                local instID, _, _, instLoc, instIcon, classID, subclassID
                if type(GetItemInfoInstant) == "function" then
                    local ok, a1, _, _, a4, a5, a6, a7 = pcall(GetItemInfoInstant, itemID)
                    if ok then
                        instID = ns.PlainNumber(a1)
                        instLoc = ns.PlainText(a4)
                        instIcon = ns.Plain(a5)
                        classID = ns.PlainNumber(a6, 0)
                        subclassID = ns.PlainNumber(a7, 0)
                    end
                end
                local equipLoc = instLoc or rec.slot
                if equipLoc and equipLoc ~= "" and equipLoc ~= "INVTYPE_NON_EQUIP_IGNORE" and equipLoc ~= "INVTYPE_BAG" and equipLoc ~= "INVTYPE_QUIVER" then
                    local typeKey = ResolveQuickItemTypeKey(equipLoc, classID, subclassID)
                    local entry = {
                        itemID = itemID,
                        rec = rec,
                        filterCat = filterCat,
                        equipLoc = equipLoc,
                        icon = instIcon,
                        classID = classID or 0,
                        subclassID = subclassID or 0,
                        itemTypeKey = typeKey,
                        lvl = rec.lvl or 0,
                        iLvl = rec.iLvl or 0,
                        q = rec.q or 0,
                    }
                    byID[itemID] = entry
                    local bucket = byLoc[equipLoc]
                    if not bucket then
                        bucket = {}
                        byLoc[equipLoc] = bucket
                    end
                    bucket[#bucket + 1] = entry
                end
            end
        end
    end

    IngestGearTable(ns.Data.Raids,       "RAID")
    IngestGearTable(ns.Data.Dungeons,    "DUNGEON")
    IngestGearTable(ns.Data.Crafting,    "CRAFT")
    IngestGearTable(ns.Data.VendorsPvP,  "VENDOR_PVP")
    IngestGearTable(ns.Data.QuestsWorld, "QUEST_WORLD")

    for _, list in pairs(byLoc) do
        table.sort(list, function(a, b)
            if (a.lvl or 0) ~= (b.lvl or 0) then
                return (a.lvl or 0) > (b.lvl or 0)
            end
            if (a.iLvl or 0) ~= (b.iLvl or 0) then
                return (a.iLvl or 0) > (b.iLvl or 0)
            end
            return a.itemID < b.itemID
        end)
    end

    local recipesList = {}
    local recipeByID = {}
    local recipeByCraftedItem = {}
    local recipesByCraftedItem = {}
    local function AddRecipeForCrafted(craftsID, rEntry)
        if not craftsID or craftsID <= 0 or not rEntry then
            return
        end
        if not recipeByCraftedItem[craftsID] then
            recipeByCraftedItem[craftsID] = rEntry
        end
        local list = recipesByCraftedItem[craftsID]
        if not list then
            list = {}
            recipesByCraftedItem[craftsID] = list
        end
        for i = 1, #list do
            if list[i].itemID == rEntry.itemID then
                return
            end
        end
        list[#list + 1] = rEntry
    end

    if type(ns.Data.Recipes) == "table" then
        for recID, rec in pairs(ns.Data.Recipes) do
            if type(rec) == "table" and activeSources[rec.src] == true then
                local instIcon = nil
                if type(GetItemInfoInstant) == "function" then
                    local ok, _, _, _, _, a5 = pcall(GetItemInfoInstant, recID)
                    if ok then
                        instIcon = ns.Plain(a5)
                    end
                end
                local spellID = rec.spell or (rec.origin and rec.origin.spell) or 0
                local craftsID = rec.crafts or 0
                local rEntry = {
                    itemID = recID,
                    rec = rec,
                    crafts = craftsID,
                    spell = spellID,
                    prof = rec.prof or (rec.origin and rec.origin.prof) or 0,
                    skill = rec.skill or (rec.origin and rec.origin.skill) or 0,
                    icon = instIcon,
                }
                recipesList[#recipesList + 1] = rEntry
                recipeByID[recID] = rEntry
                if craftsID > 0 then
                    AddRecipeForCrafted(craftsID, rEntry)
                end
            end
        end
    end

    for craftedID, entry in pairs(byID) do
        local cRec = entry and entry.rec
        if type(cRec) == "table" and type(cRec.origin) == "table" then
            local recID = tonumber(cRec.origin.recipe)
            if recID and recID > 0 then
                local existing = recipeByID[recID]
                if existing then
                    AddRecipeForCrafted(craftedID, existing)
                elseif cRec.cat == "CRAFT" then
                    local instIcon = nil
                    if type(GetItemInfoInstant) == "function" then
                        local ok, _, _, _, _, a5 = pcall(GetItemInfoInstant, recID)
                        if ok then
                            instIcon = ns.Plain(a5)
                        end
                    end
                    local profID = cRec.origin.prof or 0
                    local skillLvl = cRec.origin.skill or 0
                    local spellID = cRec.origin.spell or 0
                    local synth = {
                        itemID = recID,
                        rec = {
                            cat = "RECIPE",
                            src = cRec.src,
                            prof = profID,
                            skill = skillLvl,
                            spell = spellID,
                            crafts = craftedID,
                            origin = { kind = "RECIPE", prof = profID, skill = skillLvl, spell = spellID },
                        },
                        crafts = craftedID,
                        spell = spellID,
                        prof = profID,
                        skill = skillLvl,
                        icon = instIcon,
                    }
                    recipesList[#recipesList + 1] = synth
                    recipeByID[recID] = synth
                    AddRecipeForCrafted(craftedID, synth)
                end
            end
        end
    end

    table.sort(recipesList, function(a, b)
        if (a.skill or 0) ~= (b.skill or 0) then
            return (a.skill or 0) > (b.skill or 0)
        end
        return a.itemID < b.itemID
    end)

    self.byEquipLoc = byLoc
    self.itemByID = byID
    self.recipesList = recipesList
    self.recipeByID = recipeByID
    self.recipeByCraftedItem = recipeByCraftedItem
    self.recipesByCraftedItem = recipesByCraftedItem
    self.indexBuilt = true
    self:RebuildTooltipIndex()
end

------------------------------------------------------------------------
-- Async Item Info Cache Hydration
------------------------------------------------------------------------

function BiS:RequestItemLoad(itemID, budgetTable)
    if not itemID or not RequestLoadItemDataByID then
        return
    end
    if budgetTable then
        if budgetTable.count >= MAX_HYDRATE_PER_PASS then
            return
        end
        budgetTable.count = budgetTable.count + 1
    end
    self.pendingItems[itemID] = true
    pcall(RequestLoadItemDataByID, itemID)
end

function BiS:ScheduleSetRehydrate(itemID)
    itemID = ns.PlainNumber(itemID)
    if not itemID then
        return
    end
    local tries = self.setRetryCounts[itemID] or 0
    if tries >= MAX_SET_RETRIES then
        return
    end
    local nextTry = tries + 1
    self.setRetryCounts[itemID] = nextTry
    self.pendingSetItems[itemID] = true
    local stepDelay = SET_RETRY_DELAYS[nextTry] or 0.5
    self.setRetryTargetDelay = math.max(self.setRetryTargetDelay or 0, stepDelay)
    if RequestLoadItemDataByID then
        pcall(RequestLoadItemDataByID, itemID)
    end
    if not self.setRetryTimerPending then
        self.setRetryTimerPending = true
        local delay = self.setRetryTargetDelay or stepDelay
        self.setRetryTargetDelay = nil
        ns.After(delay, function()
            BiS.setRetryTimerPending = false
            local hadPending = false
            for id in pairs(BiS.pendingSetItems) do
                hadPending = true
                BiS.pendingSetItems[id] = nil
                if RequestLoadItemDataByID then
                    pcall(RequestLoadItemDataByID, id)
                end
                if ns.Parser and ns.Parser.InvalidateItem then
                    ns.Parser:InvalidateItem(id)
                end
            end
            if hadPending then
                ns:Fire("BIS_DATA_UPDATED")
            end
        end)
    end
end

function BiS:IsItemInActiveProfile(itemID)
    itemID = ns.PlainNumber(itemID)
    if not itemID then
        return false
    end
    local profile = self:GetActiveProfile()
    if not profile or type(profile.slots) ~= "table" then
        return false
    end
    for _, raw in pairs(profile.slots) do
        local slotItemID = type(raw) == "number" and raw or (ns.Parser and ns.Parser.ItemID and ns.Parser.ItemID(raw)) or ns.PlainNumber(raw)
        if slotItemID == itemID then
            return true
        end
    end
    return false
end

function BiS:RequestActiveProfileHydration()
    local profile = self:GetActiveProfile()
    if not profile or type(profile.slots) ~= "table" then
        return
    end
    local budget = { count = 0 }
    for _, slotDef in ipairs(self.SLOTS) do
        local raw = profile.slots[slotDef.invSlot]
        local itemID = type(raw) == "number" and raw or (ns.Parser and ns.Parser.ItemID and ns.Parser.ItemID(raw)) or ns.PlainNumber(raw)
        if itemID and itemID > 0 then
            if not sessionHydratedItems[itemID] then
                sessionHydratedItems[itemID] = true
                if ns.Parser and ns.Parser.InvalidateItem then
                    ns.Parser:InvalidateItem(itemID)
                end
                self:RequestItemLoad(itemID, budget)
            else
                local info = ns.Parser and ns.Parser:Get("item:" .. tostring(itemID)) or nil
                local hasBonuses = type(info) == "table" and info.setBonuses and next(info.setBonuses) ~= nil
                if info == nil or (type(info) == "table" and (info.setPending or (info.setID and not hasBonuses))) then
                    local retries = self.setRetryCounts[itemID] or 0
                    if retries < MAX_SET_RETRIES then
                        if not self.pendingItems[itemID] then
                            self:RequestItemLoad(itemID, budget)
                        end
                        self:ScheduleSetRehydrate(itemID)
                    end
                end
            end
        end
    end
end

local function OnBiSItemDataArrived(itemID, success)
    if not itemID then
        return
    end
    itemID = ns.PlainNumber(itemID)
    if not itemID then
        return
    end
    local isRelevant = BiS.pendingItems[itemID] or BiS.pendingSetItems[itemID] or BiS:IsItemInActiveProfile(itemID)
    if not isRelevant then
        return
    end
    BiS.pendingItems[itemID] = nil
    BiS.pendingSetItems[itemID] = nil
    if success == false then
        return
    end
    if ns.Parser and ns.Parser.InvalidateItem then
        ns.Parser:InvalidateItem(itemID)
    end
    if not BiS.hydrateTimerPending then
        BiS.hydrateTimerPending = true
        ns.After(0.15, function()
            BiS.hydrateTimerPending = false
            BiS:RebuildTooltipIndex()
            ns:Fire("BIS_DATA_UPDATED")
        end)
    end
end

ns:RegisterEvent("GET_ITEM_INFO_RECEIVED", OnBiSItemDataArrived)
ns:RegisterEvent("ITEM_DATA_LOAD_RESULT", OnBiSItemDataArrived)

------------------------------------------------------------------------
-- Cap Analysis & Non-Mandatory Cap-Closing Highlighting
------------------------------------------------------------------------

local CAP_TO_STATS = {
    HIT       = { HIT = 1.0, WEAPON_SKILL = 0.4 },
    DEFENSE   = { DEFENSE = 1.0 },
    EXPERTISE = { EXPERTISE = 1.0, WEAPON_SKILL = 0.2 },
    BLOCK     = { DEFENSE = 0.12, DODGE = 1.0, PARRY = 1.0, BLOCK = 1.0 },
    ARMOR     = { ARMOR = 1.0 },
}

local function ComputeItemCapStatGain(stats, capKey)
    if type(stats) ~= "table" then
        return 0
    end
    local weights = CAP_TO_STATS[capKey]
    if not weights then
        return 0
    end
    local sum = 0
    for statKey, factor in pairs(weights) do
        local v = stats[statKey] or 0
        if v > 0 then
            sum = sum + v * factor
        end
    end
    return sum
end

function BiS:AnalyzeProfileCaps(profile, scale)
    local out = { openCaps = {}, deficits = {}, summaryText = nil }
    if not scale or not ns.Caps or not ns.Caps.GetLiveCapStatus then
        return out
    end
    local weights = ns.Caps:GetEffectiveWeights(scale)
    local rows, _, _, ctx = ns.Caps:GetLiveCapStatus(scale)
    if type(rows) ~= "table" then
        return out
    end
    local isFrozen = (ctx and ctx.isFrozen) and true or false

    -- Compute stat delta of currently planned BiS items vs effective gear context (live or snapshot)
    local planDelta = {}
    if profile and type(profile.slots) == "table" and ns.Parser then
        for invSlot, plannedID in pairs(profile.slots) do
            if plannedID then
                local plannedInfo = ns.Parser:Get("item:" .. tostring(plannedID))
                local eqLink = nil
                if isFrozen then
                    eqLink = (type(ctx.slotLinks) == "table") and ns.PlainText(ctx.slotLinks[invSlot]) or nil
                elseif type(_G.GetInventoryItemLink) == "function" then
                    local ok, rawLink = pcall(_G.GetInventoryItemLink, "player", invSlot)
                    if ok then
                        eqLink = ns.PlainText(rawLink)
                    end
                end
                local eqInfo = eqLink and ns.Parser:Get(eqLink) or nil
                if plannedInfo and plannedInfo.stats then
                    for _, capKey in ipairs({ "HIT", "DEFENSE", "EXPERTISE", "BLOCK", "ARMOR" }) do
                        local addG = ComputeItemCapStatGain(plannedInfo.stats, capKey)
                        local subG = (eqInfo and eqInfo.stats) and ComputeItemCapStatGain(eqInfo.stats, capKey) or 0
                        planDelta[capKey] = (planDelta[capKey] or 0) + (addG - subG)
                    end
                end
            end
        end
    end

    local openLabels = {}
    for _, r in ipairs(rows) do
        local relevant = false
        if r.key == "HIT" and (weights.HIT or 0) > 0 then
            relevant = true
        elseif r.key == "DEFENSE" and (weights.DEFENSE or 0) > 0 then
            relevant = true
        elseif r.key == "EXPERTISE" and ((weights.EXPERTISE or 0) > 0 or (weights.WEAPON_SKILL or 0) > 0) then
            relevant = true
        elseif r.key == "BLOCK" and ((weights.DODGE or 0) > 0 or (weights.PARRY or 0) > 0 or (weights.BLOCK or 0) > 0 or (weights.DEFENSE or 0) > 0) then
            relevant = true
        elseif r.key == "ARMOR" and (weights.ARMOR or 0) > 0 then
            relevant = true
        end

        if relevant then
            local targetCap = r.primaryCap or r.cap or 0
            local currentEff = (r.current or 0) + (planDelta[r.key] or 0)
            if r.key == "ARMOR" then
                -- Armor DR percentage cannot safely be added linearly; evaluate directly from r.state
                if r.state == "UNDER" then
                    local deficit = math.max(1, (targetCap - (r.current or 0)) * 50)
                    out.deficits[r.key] = deficit
                    out.openCaps[#out.openCaps + 1] = { key = r.key, label = r.label, deficit = deficit, unit = r.unit }
                    openLabels[#openLabels + 1] = r.label
                end
            else
                local deficit = targetCap - currentEff
                if deficit > 0.05 then
                    out.deficits[r.key] = deficit
                    out.openCaps[#out.openCaps + 1] = { key = r.key, label = r.label, deficit = deficit, unit = r.unit }
                    local defStr = (r.key == "DEFENSE")
                        and ("%d"):format(math.ceil(deficit))
                        or (ns.Format(deficit, 1) .. (r.unit or ""))
                    openLabels[#openLabels + 1] = ("%s (-%s)"):format(r.label, defStr)
                end
            end
        end
    end

    if #openLabels > 0 then
        out.summaryText = (L["Open caps: %s"]):format(table.concat(openLabels, " | "))
    else
        out.summaryText = L["All active caps reached"]
    end
    return out
end

------------------------------------------------------------------------
-- Slot Candidate Lookup, Delta Scoring & Highlighting
------------------------------------------------------------------------

------------------------------------------------------------------------
-- Faction Filtering Helpers (Alliance vs Horde)
------------------------------------------------------------------------

local FACTION_ID_SIDE = {
    [47]  = "Alliance", -- Ironforge
    [54]  = "Alliance", -- Gnomeregan Exiles
    [69]  = "Alliance", -- Darnassus
    [72]  = "Alliance", -- Stormwind
    [471] = "Alliance", -- Wildhammer Clan
    [509] = "Alliance", -- The League of Arathor
    [730] = "Alliance", -- Stormpike Guard
    [890] = "Alliance", -- Silverwing Sentinels
    [930] = "Alliance", -- Exodar

    [68]  = "Horde",    -- Undercity
    [76]  = "Horde",    -- Orgrimmar
    [81]  = "Horde",    -- Thunder Bluff
    [510] = "Horde",    -- The Defilers
    [530] = "Horde",    -- Darkspear Trolls
    [729] = "Horde",    -- Frostwolf Clan
    [889] = "Horde",    -- Warsong Outriders
    [911] = "Horde",    -- Silvermoon City
}

local FACTION_MAP_SIDE = {
    [1453] = "Alliance", -- Stormwind City
    [1455] = "Alliance", -- Ironforge
    [1457] = "Alliance", -- Darnassus

    [1454] = "Horde",    -- Orgrimmar
    [1456] = "Horde",    -- Thunder Bluff
    [1458] = "Horde",    -- Undercity
}

local ALLIANCE_TOKENS = {
    "grand marshal", "großmarschall", "grossmarschall",
    "field marshal", "feldmarschall",
    "lieutenant commander", "feldkommandant",
    "knight-captain", "ritterhauptmann",
    "knight-lieutenant", "ritterleutnant",
    "knight-champion", "ritter der allianz",
    "sergeant major", "marshal's", "marschalls",
    "highlander's", "highlanders", "des hochlandes",
    "stormwind", "sturmwind",
    "ironforge", "eisenschmiede",
    "darnassus", "gnomeregan", "theramore",
    "stormpike", "sturmlanze",
    "silverwing", "silberschwingen",
    "league of arathor", "bund von arathor",
    "lorekeeper's", "hüters der lehren",
    "protector's band", "band des beschützers",
    "alliance", "allianz",
}

local HORDE_TOKENS = {
    "high warlord", "oberster kriegsfürst", "obersten kriegsfürsten",
    "warlord's", "warlords", "kriegsfürst", "des kriegsfürsten",
    "general's", "des generals",
    "champion's", "feldherr", "des feldherrn",
    "legionnaire", "legionär",
    "blood guard", "blutgardist",
    "first sergeant", "stabsfeldwebel",
    "stone guard", "steingardist",
    "orgrimmar", "thunder bluff", "donnerfels",
    "undercity", "unterstadt",
    "darkspear", "dunkelspeer",
    "frostwolf", "frostwolfklan",
    "warsong", "kriegshymnen",
    "defiler's", "defilers", "entweihten", "des entweihten",
    "advisor's", "des beraters",
    "horde",
}

local RACE_REQ_PREFIXES = {
    "races:", "völker:", "volker:", "razas:", "races :",
    "razze:", "raças:", "расы:", "종족:", "种族:", "種族:",
}

local ALLIANCE_RACE_TOKENS = {
    "human", "mensch", "humain", "humano", "umano", "человек", "인간", "人类", "人類",
    "dwarf", "zwerg", "nain", "enano", "nano", "anão", "дворф", "드워프", "矮人",
    "night elf", "nachtelf", "elfe de la nuit", "elfo de la noche", "elfo della notte", "ночной эльф", "나이트 엘프", "暗夜精灵", "夜精靈",
    "gnome", "gnom", "gnomo", "гном", "노움", "侏儒",
    "draenei", "дреней", "드레나이", "德莱尼", "德萊尼",
}

local HORDE_RACE_TOKENS = {
    "orc", "ork", "орк", "오크", "兽人", "獸人",
    "undead", "untoter", "untote", "mort-vivant", "no-muerto", "non morto", "morto-vivo", "нежить", "언데드", "亡灵", "不死族",
    "tauren", "таурен", "타우렌", "牛头人", "牛頭人",
    "troll", "тролль", "트롤", "巨魔", "食人妖",
    "blood elf", "blutelf", "elfe de sang", "elfo de sangre", "elfo del sangue", "эльф крови", "블러드 엘프", "血精灵", "血精靈",
}

local function MatchAnyToken(lowerText, tokens)
    if not lowerText or lowerText == "" then
        return false
    end
    for i = 1, #tokens do
        if lowerText:find(tokens[i], 1, true) then
            return true
        end
    end
    return false
end

local function StripTTFormatting(text)
    if type(text) ~= "string" then
        return ""
    end
    return text:gsub("|c%x%x%x%x%x%x%x%x", "")
        :gsub("|cn[^:]+:", "")
        :gsub("|r", "")
        :gsub("|T.-|t", "")
        :gsub("|A.-|a", "")
end

local function GetEntryFactionSide(entry)
    local rec = entry and entry.rec
    if type(rec) ~= "table" then
        return nil
    end
    local origin = rec.origin
    if type(origin) == "table" then
        if origin.faction and FACTION_ID_SIDE[origin.faction] then
            return FACTION_ID_SIDE[origin.faction]
        end
        if origin.map and FACTION_MAP_SIDE[origin.map] then
            return FACTION_MAP_SIDE[origin.map]
        end
        if rec.cat == "PVP" then
            if origin.sub == "CL_PALADIN" then
                return "Alliance"
            elseif origin.sub == "CL_SHAMAN" then
                return "Horde"
            end
        end
        if type(origin.zone) == "string" and origin.zone ~= "" then
            local zl = ns.Lower(origin.zone)
            -- Ignore shared battleground hub names like "Warsong Gulch" / "Arathi Basin"
            if zl ~= "warsong gulch" and zl ~= "arathi basin" then
                if MatchAnyToken(zl, ALLIANCE_TOKENS) then
                    return "Alliance"
                elseif MatchAnyToken(zl, HORDE_TOKENS) then
                    return "Horde"
                end
            end
        end
    end
    return nil
end

local FACTION_REQ_PREFIXES = {
    "requires", "benötigt", "requiert", "requiere", "richiede",
    "requer", "требуется", "최소 요구", "需要",
}

local function StartsWithAnyPrefix(lowerText, prefixes)
    for i = 1, #prefixes do
        local p = prefixes[i]
        if lowerText:sub(1, #p) == p then
            return true
        end
    end
    return false
end

local function IsWrongFactionItem(playerFaction, entry, info)
    if playerFaction ~= "Alliance" and playerFaction ~= "Horde" then
        return false
    end
    local entrySide = GetEntryFactionSide(entry)
    if entrySide and entrySide ~= playerFaction then
        return true
    end
    if not info then
        return false
    end

    local oppTokens = (playerFaction == "Alliance") and HORDE_TOKENS or ALLIANCE_TOKENS
    local oppRaces = (playerFaction == "Alliance") and HORDE_RACE_TOKENS or ALLIANCE_RACE_TOKENS

    if type(info.lines) == "table" then
        for i = 2, #info.lines do
            local line = info.lines[i]
            local raw = line and line.left
            if type(raw) == "string" and raw ~= "" then
                local low = ns.Lower(StripTTFormatting(raw))
                if StartsWithAnyPrefix(low, RACE_REQ_PREFIXES) and (line.red or MatchAnyToken(low, oppRaces)) then
                    return true
                end
                if StartsWithAnyPrefix(low, FACTION_REQ_PREFIXES) and MatchAnyToken(low, oppTokens) then
                    return true
                end
            end
        end
    end
    return false
end

local function MakeProfileWithoutSlot(profile, excludeSlot, extraExcludeSlot)
    if type(profile) ~= "table" then
        return { slots = {}, enchants = {}, recipes = {} }
    end
    local slotsCopy = {}
    if type(profile.slots) == "table" then
        for s, id in pairs(profile.slots) do
            if s ~= excludeSlot and (not extraExcludeSlot or s ~= extraExcludeSlot) then
                slotsCopy[s] = id
            end
        end
    end
    local enchantsCopy = {}
    if type(profile.enchants) == "table" then
        for s, id in pairs(profile.enchants) do
            if s ~= excludeSlot and (not extraExcludeSlot or s ~= extraExcludeSlot) then
                enchantsCopy[s] = id
            end
        end
    end
    return {
        id = profile.id,
        name = profile.name,
        targetLevel = profile.targetLevel,
        slots = slotsCopy,
        enchants = enchantsCopy,
        recipes = profile.recipes,
    }
end

local function ResolvePriorityRole(scale)
    if not scale then
        return "MELEE"
    end
    local r = scale.role or scale.genRole
    if scale.isTank == true or r == "TANK" or (scale.caps and scale.caps.tankExpertiseMode == true) then
        return "TANK"
    end
    local sw = scale.weights or {}
    if r == "HEALER" or ((sw.HEALING or 0) > 0 and (sw.HEALING or 0) > (sw.SPELL_DAMAGE or 0)
        and (sw.ATTACK_POWER or 0) <= 0 and (sw.MELEE_DPS or 0) <= 0 and (sw.RANGED_DPS or 0) <= 0)
    then
        return "HEALER"
    end
    local hitKind = (ns.Caps and ns.Caps.ResolveHitKind) and ns.Caps:ResolveHitKind(scale) or "melee"
    if r == "CASTER" or scale.isSpell == true or hitKind == "spell" then
        return "CASTER"
    end
    if r == "RANGED" or hitKind == "ranged" then
        return "RANGED"
    end
    return "MELEE"
end

local function ResolveActiveCapPriorityTier(scale, simWithout)
    if not scale or not simWithout or (scale.caps and scale.caps.enableCaps == false) then
        return nil
    end
    local sw = scale.weights or {}
    local role = ResolvePriorityRole(scale)

    local function CheckDefense()
        if (sw.DEFENSE or 0) > 0 then
            local def = (simWithout.defenseCap or 0) - (simWithout.defense or 0)
            if def > 0.05 then
                return { kind = "DEFENSE", deficit = def }
            end
        end
        return nil
    end

    local function CheckAvoidance()
        if (sw.BLOCK or 0) > 0 or (simWithout.classToken ~= "DRUID" and ((sw.DODGE or 0) > 0 or (sw.PARRY or 0) > 0)) then
            local def = (simWithout.avoidanceCap or 0) - (simWithout.avoidance or 0)
            if def > 0.05 then
                return { kind = "AVOIDANCE", deficit = def }
            end
        end
        return nil
    end

    local function CheckHit()
        if (sw.HIT or 0) > 0 or (simWithout.hitKind ~= "spell" and (sw.WEAPON_SKILL or 0) > 0) then
            local def = (simWithout.hitCap or 0) - (simWithout.hit or 0)
            if def > 0.05 then
                return { kind = "HIT", deficit = def }
            end
        end
        return nil
    end

    local function CheckExpertise()
        if (sw.EXPERTISE or 0) > 0 or (sw.WEAPON_SKILL or 0) > 0 then
            local def = (simWithout.expertiseCap or 6.5) - (simWithout.expertise or 0)
            if def > 0.05 then
                return { kind = "EXPERTISE", deficit = def }
            end
        end
        return nil
    end

    local function CheckTankHitExp()
        local h = CheckHit()
        local e = CheckExpertise()
        if h or e then
            return {
                kind = "TANK_HIT_EXP",
                hitDeficit = h and h.deficit or 0,
                expDeficit = e and e.deficit or 0,
            }
        end
        return nil
    end

    local function CheckOptional()
        local spDef = ((simWithout.spellDamageTarget or 0) > 0) and ((simWithout.spellDamageTarget or 0) - (simWithout.spellDamage or 0)) or 0
        local healDef = ((simWithout.healingTarget or 0) > 0) and ((simWithout.healingTarget or 0) - (simWithout.healing or 0)) or 0
        local spiDef = ((simWithout.spiritTarget or 0) > 0) and ((simWithout.spiritTarget or 0) - (simWithout.spirit or 0)) or 0
        if spDef > 0.05 or healDef > 0.05 or spiDef > 0.05 then
            return {
                kind = "OPTIONAL",
                spDeficit = (spDef > 0.05) and spDef or 0,
                healDeficit = (healDef > 0.05) and healDef or 0,
                spiDeficit = (spiDef > 0.05) and spiDef or 0,
                schoolKey = simWithout.spellSchoolKey,
            }
        end
        return nil
    end

    if role == "TANK" then
        return CheckDefense() or CheckAvoidance() or CheckTankHitExp() or CheckOptional()
    elseif role == "MELEE" then
        return CheckHit() or CheckExpertise() or CheckOptional()
    elseif role == "RANGED" or role == "CASTER" then
        return CheckHit() or CheckOptional()
    elseif role == "HEALER" then
        return CheckOptional()
    end
    return nil
end

local SanitizeStatsForSim

local function EvaluateCandidateForPriorityTier(info, invSlot, activeTier, simWithout)
    if not activeTier or not info then
        return 0, false
    end
    local stats = info.stats
    if type(stats) ~= "table" then
        if activeTier.kind == "AVOIDANCE" and invSlot == 17 and info.equipLoc == "INVTYPE_SHIELD" then
            local baseBlock = (simWithout and simWithout.nakedBlockWithShield) or 5.0
            local shieldGain = baseBlock + ((simWithout and simWithout.avoidanceOffset) or 0)
            return shieldGain, shieldGain >= activeTier.deficit - 0.01
        end
        return 0, false
    end

    local matchedSubSkill = 0
    if type(info.skills) == "table" then
        local wielded = (simWithout and simWithout.bisWieldedSubclasses) or {}
        for subID, val in pairs(info.skills) do
            if wielded[subID] or ((invSlot == 16 or invSlot == 17 or invSlot == 18) and info.classID == 2 and info.subclassID == subID) then
                matchedSubSkill = matchedSubSkill + (val or 0)
            end
        end
    end
    local wsTotal = (stats.WEAPON_SKILL or 0) + matchedSubSkill

    if activeTier.kind == "DEFENSE" then
        local g = stats.DEFENSE or 0
        return g, (g > 0.01 and g >= activeTier.deficit - 0.01)
    elseif activeTier.kind == "AVOIDANCE" then
        local g = (stats.DEFENSE or 0) * 0.12 + (stats.DODGE or 0) + (stats.PARRY or 0) + (stats.BLOCK or 0)
        if invSlot == 17 and info.equipLoc == "INVTYPE_SHIELD" then
            local baseBlock = (simWithout and simWithout.nakedBlockWithShield) or 5.0
            g = g + baseBlock + ((simWithout and simWithout.avoidanceOffset) or 0)
        end
        return g, (g > 0.01 and g >= activeTier.deficit - 0.01)
    elseif activeTier.kind == "HIT" then
        local wsHit = (simWithout and simWithout.hitKind ~= "spell") and (wsTotal * 0.4) or 0
        local g = (stats.HIT or 0) + wsHit
        return g, (g > 0.01 and g >= activeTier.deficit - 0.01)
    elseif activeTier.kind == "EXPERTISE" then
        local g = (stats.EXPERTISE or 0) + wsTotal * 0.2
        return g, (g > 0.01 and g >= activeTier.deficit - 0.01)
    elseif activeTier.kind == "TANK_HIT_EXP" then
        local hitGain = 0
        if activeTier.hitDeficit > 0.05 then
            local wsHit = (simWithout and simWithout.hitKind ~= "spell") and (wsTotal * 0.4) or 0
            hitGain = (stats.HIT or 0) + wsHit
        end
        local expGain = 0
        if activeTier.expDeficit > 0.05 then
            expGain = (stats.EXPERTISE or 0) + wsTotal * 0.2
        end
        local totalG = hitGain + expGain
        local closes = (activeTier.hitDeficit > 0.05 and hitGain >= activeTier.hitDeficit - 0.01)
            or (activeTier.expDeficit > 0.05 and expGain >= activeTier.expDeficit - 0.01)
        return totalG, closes
    elseif activeTier.kind == "OPTIONAL" then
        local simClean = SanitizeStatsForSim(info, stats)
        local g = 0
        local closes = false
        if activeTier.spDeficit > 0.05 then
            local sg = (simClean.SPELL_DAMAGE or 0) + (activeTier.schoolKey and (simClean[activeTier.schoolKey] or 0) or 0)
            if sg > 0.01 then
                g = g + sg
                if sg >= activeTier.spDeficit - 0.01 then closes = true end
            end
        end
        if activeTier.healDeficit > 0.05 then
            local hg = simClean.HEALING or 0
            if hg > 0.01 then
                g = g + hg
                if hg >= activeTier.healDeficit - 0.01 then closes = true end
            end
        end
        if activeTier.spiDeficit > 0.05 then
            local spig = simClean.SPIRIT or 0
            if spig > 0.01 then
                g = g + spig
                if spig >= activeTier.spiDeficit - 0.01 then closes = true end
            end
        end
        return g, closes
    end
    return 0, false
end

function BiS:GetSlotCandidates(invSlot, scale, opts)
    opts = opts or {}
    local category = opts.category or "ALL"
    local search = ns.Lower(ns.Trim(opts.search or ""))
    local slotDef = SLOT_BY_INV[invSlot]
    local profile = self:GetActiveProfile()
    local extraExclude = nil
    if invSlot == 17 and profile and profile.slots and profile.slots[16] and IsTwoHandItemID(profile.slots[16]) then
        extraExclude = 16
    end
    local simWithout = scale and self:SimulateProfileStats(MakeProfileWithoutSlot(profile, invSlot, extraExclude), scale, { skipRecipes = true }) or nil
    local activeTier = ResolveActiveCapPriorityTier(scale, simWithout)
    local simWithoutPair, activeTierPair = nil, nil
    if invSlot == 16 and scale and profile and ((profile.slots and profile.slots[17]) or (profile.enchants and profile.enchants[17])) then
        simWithoutPair = self:SimulateProfileStats(MakeProfileWithoutSlot(profile, 16, 17), scale, { skipRecipes = true })
        activeTierPair = ResolveActiveCapPriorityTier(scale, simWithoutPair)
    end

    local results = {}
    if not slotDef or not self.indexBuilt then
        return { items = results, totalMatched = 0, pendingCount = 0, capAnalysis = nil }
    end

    -- Baseline item(s) to replace in this slot (Live or Snapshot), pairwise for 16/17 swaps
    local ctx = (scale and ns.Caps and ns.Caps.GetEffectiveContextForScale) and ns.Caps:GetEffectiveContextForScale(scale) or nil
    local function GetEquippedSlotInfo(slotNum)
        local eqLink = nil
        if ctx and ctx.isFrozen and type(ctx.slotLinks) == "table" then
            eqLink = ns.PlainText(ctx.slotLinks[slotNum])
        elseif type(_G.GetInventoryItemLink) == "function" then
            local ok, lnk = pcall(_G.GetInventoryItemLink, "player", slotNum)
            if ok then
                eqLink = ns.PlainText(lnk)
            end
        end
        if eqLink and ns.Parser then
            return ns.Parser:Get(eqLink) or nil
        end
        return nil
    end

    local replacedItems = {}
    local eqMain, eqOff, eqMainIs2H = nil, nil, false
    local pairReplaced, mainOnlyReplaced, offOnlyReplaced = nil, nil, nil
    if invSlot == 16 or invSlot == 17 then
        eqMain = GetEquippedSlotInfo(16)
        eqOff = GetEquippedSlotInfo(17)
        eqMainIs2H = eqMain and eqMain.equipLoc == "INVTYPE_2HWEAPON" or false
        pairReplaced = {}
        if eqMain then pairReplaced[#pairReplaced + 1] = eqMain end
        if eqOff then pairReplaced[#pairReplaced + 1] = eqOff end
        mainOnlyReplaced = eqMain and { eqMain } or {}
        offOnlyReplaced = eqOff and { eqOff } or {}
    else
        local eqInfo = GetEquippedSlotInfo(invSlot)
        if eqInfo then
            replacedItems[1] = eqInfo
        end
    end
    local plannedItemID = profile and profile.slots and profile.slots[invSlot]

    local cls = (scale and scale.class) or ns.class
    local canDWOffhand = DUAL_WIELD_CLASSES[cls] and not (scale and scale.unusableTypes and scale.unusableTypes.IsOffHand)
    local playerFaction = nil
    if type(_G.UnitFactionGroup) == "function" then
        local ok, pf = pcall(_G.UnitFactionGroup, "player")
        if ok then
            playerFaction = ns.PlainText(pf)
        end
    end

    local function MatchesCategory(entry, catKey)
        if not catKey or catKey == "ALL" then
            return true
        elseif catKey == "INSTANCES" then
            return entry.filterCat == "DUNGEON" or entry.filterCat == "RAID"
        elseif catKey == "QUEST_WORLD" then
            return entry.filterCat == "QUEST_WORLD"
        elseif catKey == "CRAFT" then
            return entry.filterCat == "CRAFT"
        elseif catKey == "VENDOR" then
            return entry.rec and (entry.rec.cat == "VENDOR" or entry.rec.cat == "EVENT")
        elseif catKey == "FACTIONS" then
            return entry.rec and entry.rec.cat == "FACTION"
        elseif catKey == "PVP" then
            return entry.rec and entry.rec.cat == "PVP"
        end
        return entry.filterCat == catKey
    end

    local pool = {}
    for loc in pairs(slotDef.locs) do
        local bucket = self.byEquipLoc[loc]
        if bucket then
            for i = 1, #bucket do
                local entry = bucket[i]
                local okSlot = IsSlotTypeAllowed(invSlot, entry.equipLoc, scale)
                if okSlot and MatchesCategory(entry, category) and not IsWrongFactionItem(playerFaction, entry, nil) then
                    if not scale or not ns.Upgrades or ns.Upgrades:IsUsable(entry, scale) then
                        pool[#pool + 1] = entry
                    end
                end
            end
        end
    end

    local function PreHydrateRank(entry)
        local isRaid = (entry.filterCat == "RAID")
        local isPrioritySrc = entry.rec and (entry.rec.src == "FOREVER_NEW" or entry.rec.src == "ONY") or false
        local effLvl = (entry.lvl and entry.lvl > 0) and entry.lvl or ((isRaid or isPrioritySrc) and 60 or 0)
        local srcPrio = (isRaid and isPrioritySrc) and 4 or (isRaid and 3 or (isPrioritySrc and 2 or 0))
        return effLvl, srcPrio
    end

    table.sort(pool, function(a, b)
        local aLvl, aPrio = PreHydrateRank(a)
        local bLvl, bPrio = PreHydrateRank(b)
        if aLvl ~= bLvl then
            return aLvl > bLvl
        end
        if aPrio ~= bPrio then
            return aPrio > bPrio
        end
        if (a.iLvl or 0) ~= (b.iLvl or 0) then
            return (a.iLvl or 0) > (b.iLvl or 0)
        end
        if (a.q or 0) ~= (b.q or 0) then
            return (a.q or 0) > (b.q or 0)
        end
        return a.itemID < b.itemID
    end)

    local budget = { count = 0 }
    local pendingCount = 0
    local cachedEntries = {}
    local uncachedEntries = {}

    for i = 1, #pool do
        local entry = pool[i]
        local itemID = entry.itemID
        local itemLink = "item:" .. tostring(itemID)
        local name, fullLink = nil, nil
        if type(GetItemInfo) == "function" then
            local ok, n, lnk = pcall(GetItemInfo, itemLink)
            if ok then
                name = ns.PlainText(n)
                fullLink = ns.PlainText(lnk)
            end
        end
        local info = name and ns.Parser and ns.Parser:Get(fullLink or itemLink) or nil
        if info and (#(info.lines or {}) <= 1) then
            info = nil
        end

        if not name or not info then
            pendingCount = pendingCount + 1
            self:RequestItemLoad(itemID, budget)
            if search == "" or tostring(itemID):find(search, 1, true) then
                if #uncachedEntries < MAX_UNCACHED_DISPLAY then
                    local originText = self:FormatOrigin(entry.rec, itemID)
                    if search == "" or ns.Lower(originText):find(search, 1, true) or tostring(itemID):find(search, 1, true) then
                        uncachedEntries[#uncachedEntries + 1] = {
                            itemID = itemID,
                            name = ("Item #%d"):format(itemID),
                            icon = entry.icon or 134400,
                            quality = entry.q or 1,
                            itemLevel = entry.iLvl or 0,
                            reqLevel = entry.lvl or 0,
                            originText = originText,
                            effectiveEP = -1,
                            rawEP = -1,
                            loading = true,
                            glow = false,
                            isPlanned = (plannedItemID == itemID),
                            blockedByPartner = IsBlockedByPartnerSlot(profile, invSlot, itemID, entry, scale),
                            ownership = self:GetOwnershipStatus(itemID),
                            entry = entry,
                        }
                    end
                end
            end
        else
            if IsSlotTypeAllowed(invSlot, info.equipLoc, scale)
                and not IsWrongFactionItem(playerFaction, entry, info)
                and (not scale or not ns.Upgrades or ns.Upgrades:IsUsable(info, scale))
            then
                local originText = self:FormatOrigin(entry.rec, itemID)
                local matchSearch = (search == "")
                    or (ns.Lower(info.name):find(search, 1, true) ~= nil)
                    or (ns.Lower(originText):find(search, 1, true) ~= nil)
                    or (tostring(itemID):find(search, 1, true) ~= nil)

                if matchSearch then
                    local candReplaced = replacedItems
                    if invSlot == 16 then
                        candReplaced = (info.equipLoc == "INVTYPE_2HWEAPON" or eqMainIs2H) and pairReplaced or mainOnlyReplaced
                    elseif invSlot == 17 then
                        candReplaced = eqMainIs2H and pairReplaced or offOnlyReplaced
                    end

                    local eval = nil
                    if scale and ns.Caps and ns.Caps.EvaluateItemDelta then
                        eval = ns.Caps:EvaluateItemDelta(info, candReplaced, scale, {
                            useCurrent = false,
                            allowSelfSubtract = false,
                            hand = (invSlot == 17) and "off" or "main",
                        })
                    end
                    local effEP = eval and (eval.totalScore or eval.effectiveScore) or 0
                    if not eval and scale and ns.Scales and ns.Scales.ScoreItem then
                        effEP = ns.Scales:ScoreItem(info, scale, { replacedItems = candReplaced, allowSelfSubtract = false }) or 0
                    end
                    local rawEP = (eval and eval.rawScore) or effEP

                    local blockedByPartner = IsBlockedByPartnerSlot(profile, invSlot, itemID, info, scale)
                    local candTier, candSim = activeTier, simWithout
                    if invSlot == 16 and info.equipLoc == "INVTYPE_2HWEAPON" and simWithoutPair then
                        candTier = activeTierPair
                        candSim = simWithoutPair
                    end
                    local tierGain, closesTier = 0, false
                    if not blockedByPartner then
                        tierGain, closesTier = EvaluateCandidateForPriorityTier(info, invSlot, candTier, candSim)
                    end
                    local inPriorityGroup = (not blockedByPartner) and (candTier ~= nil) and (tierGain > 0.01)
                    local prioBucket = blockedByPartner and 4 or 3
                    if inPriorityGroup then
                        prioBucket = closesTier and 1 or 2
                    end

                    cachedEntries[#cachedEntries + 1] = {
                        itemID = itemID,
                        name = info.name,
                        link = info.link or itemLink,
                        icon = info.icon or entry.icon or 134400,
                        quality = info.quality or 1,
                        itemLevel = info.itemLevel or entry.iLvl or 0,
                        reqLevel = info.minLevel or entry.lvl or 0,
                        originText = originText,
                        effectiveEP = effEP,
                        rawEP = rawEP,
                        anyCapped = eval and eval.anyCapped or false,
                        loading = false,
                        prioBucket = prioBucket,
                        glow = inPriorityGroup,
                        blockedByPartner = blockedByPartner,
                        isPlanned = (plannedItemID == itemID),
                        ownership = self:GetOwnershipStatus(itemID),
                        entry = entry,
                    }
                end
            end
        end
    end

    local refLevel = (simWithout and simWithout.level) or ((profile and profile.targetLevel == 60) and 60) or 60
    local topEP = 0
    for i = 1, #cachedEntries do
        if not cachedEntries[i].blockedByPartner and (cachedEntries[i].effectiveEP or 0) > topEP then
            topEP = cachedEntries[i].effectiveEP
        end
    end
    local minCapLvl = math.max(1, refLevel - 15)
    for i = 1, #cachedEntries do
        local ce = cachedEntries[i]
        if ce.prioBucket < 3 then
            local effLvl = (ce.reqLevel and ce.reqLevel > 0 and ce.reqLevel)
                or (ce.itemLevel and ce.itemLevel > 0 and math.max(1, ce.itemLevel - 5))
                or refLevel
            local failsLevel = (effLvl < minCapLvl)
            local failsEP = (topEP > 0) and (ce.effectiveEP < topEP * 0.65)
            if failsLevel or failsEP then
                ce.prioBucket = 3
                ce.glow = false
            end
        end
    end

    table.sort(cachedEntries, function(a, b)
        if a.prioBucket ~= b.prioBucket then
            return a.prioBucket < b.prioBucket
        end
        if math.abs(a.effectiveEP - b.effectiveEP) > 0.01 then
            return a.effectiveEP > b.effectiveEP
        end
        if a.itemLevel ~= b.itemLevel then
            return a.itemLevel > b.itemLevel
        end
        if a.quality ~= b.quality then
            return a.quality > b.quality
        end
        return (a.name or "") < (b.name or "")
    end)

    for i = 1, #cachedEntries do
        results[#results + 1] = cachedEntries[i]
    end
    for i = 1, #uncachedEntries do
        results[#results + 1] = uncachedEntries[i]
    end

    return {
        items = results,
        totalMatched = #cachedEntries + #uncachedEntries,
        pendingCount = pendingCount,
        capAnalysis = nil,
    }
end

------------------------------------------------------------------------
-- Auto-Derived Required Recipes for Planned BiS Items
------------------------------------------------------------------------

function BiS:GetRecipeForItem(craftedItemID)
    if not craftedItemID or not self.recipeByCraftedItem then
        return nil
    end
    return self.recipeByCraftedItem[craftedItemID]
end

function BiS:GetRecipesForItem(craftedItemID)
    if not craftedItemID then
        return {}
    end
    if self.recipesByCraftedItem and self.recipesByCraftedItem[craftedItemID] then
        return self.recipesByCraftedItem[craftedItemID]
    end
    if self.recipeByCraftedItem and self.recipeByCraftedItem[craftedItemID] then
        return { self.recipeByCraftedItem[craftedItemID] }
    end
    return {}
end

function BiS:GetRequiredRecipes(profile, opts)
    profile = profile or self:GetActiveProfile()
    opts = opts or {}
    local search = ns.Lower(ns.Trim(opts.search or ""))

    local results = {}
    if not self.indexBuilt or not profile or type(profile.slots) ~= "table" then
        return { items = results, total = 0, owned = 0, pendingCount = 0 }
    end

    local budget = { count = 0 }
    local pendingCount = 0
    local totalCount, ownedCount = 0, 0
    local seenRecipeID = {}

    local function ResolveMeta(itemID, fallbackIcon, fallbackName)
        local name, quality, tex = nil, 1, nil
        if type(GetItemInfo) == "function" then
            local ok, a1, _, a3, _, _, _, _, _, _, a10 = pcall(GetItemInfo, itemID)
            if ok then
                name = ns.PlainText(a1)
                quality = ns.PlainNumber(a3, 1)
                tex = ns.Plain(a10)
            end
        end
        local loading = false
        if not name then
            loading = true
            pendingCount = pendingCount + 1
            self:RequestItemLoad(itemID, budget)
            if type(GetItemInfoInstant) == "function" then
                local ok, _, _, _, _, iTex = pcall(GetItemInfoInstant, itemID)
                if ok and not tex then
                    tex = ns.Plain(iTex)
                end
            end
        end
        return name or fallbackName, quality or 1, tex or fallbackIcon, loading
    end

    local function AddRecipeRow(rEntry, plannedID, slotDef, orderIdx)
        if not rEntry or seenRecipeID[rEntry.itemID] then
            return
        end
        seenRecipeID[rEntry.itemID] = true
        totalCount = totalCount + 1

        local rec = rEntry.rec
        local spellID = rEntry.spell or (rec and rec.spell) or (rec and rec.origin and rec.origin.spell) or 0
        local ownership = self:GetRecipeOwnershipStatus(rEntry.itemID, spellID)
        local isOwned = (ownership ~= nil)
        if isOwned then
            ownedCount = ownedCount + 1
        end

        local recName, recQual, recIcon, recLoading = ResolveMeta(rEntry.itemID, rEntry.icon or 134939, ("Recipe #%d"):format(rEntry.itemID))
        local profName = self:GetProfessionName(rEntry.prof)
        local targetID = plannedID or ((rEntry.crafts and rEntry.crafts > 0) and rEntry.crafts or nil)
        local targetName, targetQual = profName, 1
        if targetID and targetID > 0 then
            local targetDb = self.itemByID and self.itemByID[targetID]
            local fallbackSlotIcon = (slotDef and slotDef.icon) or (targetDb and targetDb.icon) or rEntry.icon or 134939
            targetName, targetQual = ResolveMeta(targetID, fallbackSlotIcon, ("Item #%d"):format(targetID))
        end
        local originText = self:FormatOrigin(rec, rEntry.itemID)
        local slotLabel = slotDef and (L[slotDef.labelKey] or slotDef.labelKey) or profName

        local matchSearch = (search == "")
            or (ns.Lower(recName):find(search, 1, true) ~= nil)
            or (ns.Lower(targetName):find(search, 1, true) ~= nil)
            or (ns.Lower(originText):find(search, 1, true) ~= nil)
            or (ns.Lower(profName):find(search, 1, true) ~= nil)
            or (ns.Lower(slotLabel):find(search, 1, true) ~= nil)
            or (tostring(rEntry.itemID):find(search, 1, true) ~= nil)

        if matchSearch then
            results[#results + 1] = {
                itemID = rEntry.itemID,
                crafts = targetID or 0,
                targetItemID = targetID or 0,
                targetName = targetName,
                targetQuality = targetQual,
                slotLabel = slotLabel,
                orderIdx = orderIdx or 999,
                rec = rec,
                prof = rEntry.prof or 0,
                profName = profName,
                skill = rEntry.skill or 0,
                name = recName,
                icon = recIcon,
                quality = recQual,
                originText = originText,
                ownership = ownership,
                owned = isOwned,
                loading = recLoading,
            }
        end
    end

    for orderIdx, slotDef in ipairs(self.SLOTS) do
        local plannedID = profile.slots[slotDef.invSlot]
        if plannedID and plannedID > 0 then
            local list = self:GetRecipesForItem(plannedID)
            for i = 1, #list do
                AddRecipeRow(list[i], plannedID, slotDef, orderIdx)
            end
        end
    end

    if type(profile.recipes) == "table" and self.recipeByID then
        for recID, flag in pairs(profile.recipes) do
            if flag and not seenRecipeID[recID] then
                local rEntry = self.recipeByID[recID]
                if rEntry then
                    AddRecipeRow(rEntry, nil, nil, 900)
                end
            end
        end
    end

    table.sort(results, function(a, b)
        if a.owned ~= b.owned then
            return not a.owned
        end
        if (a.orderIdx or 0) ~= (b.orderIdx or 0) then
            return (a.orderIdx or 0) < (b.orderIdx or 0)
        end
        return (a.name or "") < (b.name or "")
    end)

    return {
        items = results,
        total = totalCount,
        owned = ownedCount,
        pendingCount = pendingCount,
    }
end

function BiS:GetRecipes(opts)
    return self:GetRequiredRecipes(nil, opts)
end

------------------------------------------------------------------------
-- BiS Checklist Aggregation & Grouping (Source / Slot)
------------------------------------------------------------------------

function BiS:GetRecipeOwnershipStatus(recipeItemID, spellID)
    if spellID and spellID > 0 then
        if type(_G.IsSpellKnown) == "function" then
            local ok, known = pcall(_G.IsSpellKnown, spellID)
            if ok and ns.Plain(known) then
                return "KNOWN"
            end
        end
        if type(_G.IsPlayerSpell) == "function" then
            local ok, known = pcall(_G.IsPlayerSpell, spellID)
            if ok and ns.Plain(known) then
                return "KNOWN"
            end
        end
    end
    if recipeItemID and recipeItemID > 0 and type(GetItemCount) == "function" then
        local ok, count = pcall(GetItemCount, recipeItemID, true)
        if ok and (ns.PlainNumber(count, 0) or 0) > 0 then
            return "BAGS"
        end
    end
    return nil
end

function BiS:GetOriginGroupName(rec)
    if type(rec) ~= "table" then
        return L["World Drop"]
    end
    local origin = rec.origin or {}
    local cat = rec.cat or ""
    local zone = ns.PlainText(origin.zone)
    if zone then
        return zone
    end
    if cat == "FACTION" or origin.faction then
        local fName = GetFactionName(origin.faction)
        if fName then
            return L["Rep"] .. ": " .. fName
        end
    end
    if cat == "CRAFT" then
        return self:GetProfessionName(origin.prof or 0)
    end
    if origin.map then
        local mapName = GetMapName(origin.map)
        if mapName then
            return mapName
        end
    end
    if cat == "RECIPE" then
        return self:GetProfessionName(rec.prof or origin.prof or 0)
    end
    return L["World Drop"]
end

function BiS:GetChecklistData(filterMode, groupMode, sortMode)
    filterMode = filterMode or "ALL"
    groupMode = groupMode or "SOURCE"
    local profile = self:GetActiveProfile()
    local equipTotal, equipOwned = 0, 0
    local recipeTotal, recipeOwned = 0, 0
    local rawRows = {}
    local budget = { count = 0 }

    local function ResolveClientMeta(itemID, fallbackIcon, fallbackName)
        local name, q, tex = nil, 1, nil
        if type(GetItemInfo) == "function" then
            local ok, a1, _, a3, _, _, _, _, _, _, a10 = pcall(GetItemInfo, itemID)
            if ok then
                name = ns.PlainText(a1)
                q = ns.PlainNumber(a3, 1)
                tex = ns.Plain(a10)
            end
        end
        if not name then
            self:RequestItemLoad(itemID, budget)
            if type(GetItemInfoInstant) == "function" then
                local ok, _, _, _, _, iTex = pcall(GetItemInfoInstant, itemID)
                if ok and not tex then
                    tex = ns.Plain(iTex)
                end
            end
        end
        return name or fallbackName, q or 1, tex or fallbackIcon
    end

    if profile and type(profile.slots) == "table" then
        for orderIdx, slotDef in ipairs(self.SLOTS) do
            local itemID = profile.slots[slotDef.invSlot]
            if itemID and itemID > 0 then
                equipTotal = equipTotal + 1
                local ownership = self:GetOwnershipStatus(itemID)
                local isOwned = (ownership ~= nil)
                if isOwned then
                    equipOwned = equipOwned + 1
                end
                local include = (filterMode == "ALL")
                    or (filterMode == "EQUIP")
                    or (filterMode == "OPEN" and not isOwned)
                if include then
                    local dbEntry = self.itemByID and self.itemByID[itemID]
                    local rec = dbEntry and dbEntry.rec
                    local fallbackIcon = (dbEntry and dbEntry.icon) or slotDef.icon
                    local name, q, tex = ResolveClientMeta(itemID, fallbackIcon, ("Item #%d"):format(itemID))
                    local slotLabel = L[slotDef.labelKey] or slotDef.labelKey
                    local originText = rec and self:FormatOrigin(rec, itemID) or ""
                    local groupLabel = (groupMode == "SLOT")
                        and L["Equipment"]
                        or self:GetOriginGroupName(rec)
                    rawRows[#rawRows + 1] = {
                        kind = "EQUIP",
                        orderIdx = orderIdx,
                        invSlot = slotDef.invSlot,
                        tagLabel = slotLabel,
                        itemID = itemID,
                        name = name,
                        quality = q,
                        icon = tex,
                        originText = originText,
                        ownership = ownership,
                        owned = isOwned,
                        groupLabel = groupLabel,
                    }
                end
            end
        end
    end

    local reqRec = self:GetRequiredRecipes(profile)
    recipeTotal = reqRec.total or 0
    recipeOwned = reqRec.owned or 0
    for idx, rItem in ipairs(reqRec.items or {}) do
        local isOwned = rItem.owned
        local include = (filterMode == "ALL")
            or (filterMode == "RECIPES")
            or (filterMode == "OPEN" and not isOwned)
        if include then
            local skill = rItem.skill or 0
            local profName = rItem.profName or self:GetProfessionName(rItem.prof or 0)
            local tagLabel = (skill > 0) and ("%s (%d)"):format(profName, skill) or profName
            local groupLabel = (groupMode == "SLOT")
                and L["Recipes"]
                or self:GetOriginGroupName(rItem.rec)
            rawRows[#rawRows + 1] = {
                kind = "RECIPE",
                orderIdx = 1000 + idx,
                skill = skill,
                tagLabel = tagLabel,
                itemID = rItem.itemID,
                name = rItem.name,
                quality = rItem.quality,
                icon = rItem.icon,
                targetItemID = rItem.targetItemID,
                targetName = rItem.targetName,
                slotLabel = rItem.slotLabel,
                originText = rItem.originText,
                ownership = rItem.ownership,
                owned = isOwned,
                groupLabel = groupLabel,
            }
        end
    end

    local groupMap = {}
    local groups = {}
    for _, row in ipairs(rawRows) do
        local g = groupMap[row.groupLabel]
        if not g then
            g = { label = row.groupLabel, ownedCount = 0, totalCount = 0, openCount = 0, items = {} }
            groupMap[row.groupLabel] = g
            groups[#groups + 1] = g
        end
        g.totalCount = g.totalCount + 1
        if row.owned then
            g.ownedCount = g.ownedCount + 1
        end
        g.items[#g.items + 1] = row
    end
    for _, g in ipairs(groups) do
        g.openCount = math.max(0, (g.totalCount or 0) - (g.ownedCount or 0))
    end

    if groupMode == "SLOT" then
        table.sort(groups, function(a, b)
            if a.label == L["Equipment"] and b.label ~= L["Equipment"] then return true end
            if b.label == L["Equipment"] and a.label ~= L["Equipment"] then return false end
            return a.label < b.label
        end)
        for _, g in ipairs(groups) do
            table.sort(g.items, function(a, b)
                if a.kind ~= b.kind then return a.kind == "EQUIP" end
                if a.kind == "EQUIP" then return (a.orderIdx or 0) < (b.orderIdx or 0) end
                if (a.skill or 0) ~= (b.skill or 0) then return (a.skill or 0) > (b.skill or 0) end
                return (a.name or "") < (b.name or "")
            end)
        end
    else
        if sortMode == "OPEN" then
            table.sort(groups, function(a, b)
                local aOpen = a.openCount or 0
                local bOpen = b.openCount or 0
                local aDone = (aOpen <= 0)
                local bDone = (bOpen <= 0)
                if aDone ~= bDone then
                    return not aDone
                end
                if aOpen ~= bOpen then
                    return aOpen > bOpen
                end
                return (a.label or "") < (b.label or "")
            end)
        else
            table.sort(groups, function(a, b)
                return a.label < b.label
            end)
        end
        for _, g in ipairs(groups) do
            table.sort(g.items, function(a, b)
                if a.owned ~= b.owned then return not a.owned end
                if a.kind ~= b.kind then return a.kind == "EQUIP" end
                return (a.orderIdx or 0) < (b.orderIdx or 0)
            end)
        end
    end

    return {
        profile = profile,
        equipTotal = equipTotal,
        equipOwned = equipOwned,
        recipeTotal = recipeTotal,
        recipeOwned = recipeOwned,
        groups = groups,
        totalShown = #rawRows,
    }
end

------------------------------------------------------------------------
-- Planned Stats, Progress & Set-Bonus Simulation (Central Panel)
------------------------------------------------------------------------

local function ReadUnitStatSafe(statIndex, fallback)
    if type(_G.UnitStat) ~= "function" then
        return fallback or 0
    end
    local ok, _, eff = pcall(_G.UnitStat, "player", statIndex)
    if ok then
        local num = ns.PlainNumber(eff)
        if num ~= nil then
            return num
        end
    end
    return fallback or 0
end

local function BuildSetBonusSummaryText(bonus)
    if type(bonus) ~= "table" then
        return ""
    end
    local parts = {}
    if type(bonus.stats) == "table" and ns.Parser and ns.Parser.statLabels then
        local resArc = bonus.stats.ARCANE_RES or 0
        local resFire = bonus.stats.FIRE_RES or 0
        local resFrost = bonus.stats.FROST_RES or 0
        local resNature = bonus.stats.NATURE_RES or 0
        local resShadow = bonus.stats.SHADOW_RES or 0
        local sameAllRes = (resArc > 0 and resArc == resFire and resArc == resFrost and resArc == resNature and resArc == resShadow)
        if sameAllRes then
            parts[#parts + 1] = ("+%s %s"):format(ns.Format(resArc), L["All resistances"])
        end
        for statKey, val in pairs(bonus.stats) do
            if type(val) == "number" and val ~= 0 then
                if not (sameAllRes and (statKey == "ARCANE_RES" or statKey == "FIRE_RES" or statKey == "FROST_RES" or statKey == "NATURE_RES" or statKey == "SHADOW_RES")) then
                    local lbl = ns.Parser.statLabels[statKey] or statKey
                    parts[#parts + 1] = ("+%s %s"):format(ns.Format(val), lbl)
                end
            end
        end
        table.sort(parts)
    end
    if #parts > 0 then
        return table.concat(parts, ", ")
    end
    if type(bonus.texts) == "table" and bonus.texts[1] then
        local txt = bonus.texts[1]:gsub("\239\188\154", ":"):gsub("\239\188\136", "("):gsub("\239\188\137", ")")
        txt = txt:gsub("^%(%d+%)%s*[^:]+:%s*", ""):gsub("^[^:]+%s*%(%d+%)%s*:%s*", ""):gsub("^[Ss]et:%s*", "")
        return ns.Trim(txt)
    end
    return ""
end

-- Strips synthetic 1/3 Healing-to-SpellDamage fallback injected by Parser when simulating
-- actual character sheet Spell Damage vs Healing values.
local HEALTH_PER_STAMINA = 15
local MANA_PER_INTELLECT = 15

local AGI_PER_CRIT = {
    HUNTER = 53.0,
    ROGUE = 29.0,
    WARRIOR = 20.0,
    PALADIN = 20.0,
    SHAMAN = 20.0,
    DRUID = 20.0,
}

local AGI_PER_DODGE = {
    HUNTER = 26.5,
    ROGUE = 14.5,
    WARRIOR = 20.0,
    PALADIN = 20.0,
    SHAMAN = 20.0,
    DRUID = 20.0,
}

local INT_PER_SPELL_CRIT = {
    MAGE = 59.5,
    WARLOCK = 60.6,
    PRIEST = 59.2,
    SHAMAN = 59.5,
    DRUID = 60.0,
    PALADIN = 54.0,
}

SanitizeStatsForSim = function(info, rawStats)
    if type(rawStats) ~= "table" then
        return {}
    end
    local clean = {}
    for k, v in pairs(rawStats) do
        if type(v) == "number" and v ~= 0 then
            clean[k] = v
        end
    end
    if clean.HEALING and clean.HEALING > 0 and clean.SPELL_DAMAGE and clean.SPELL_DAMAGE > 0 then
        local thirdHeal = clean.HEALING / 3
        if math.abs(clean.SPELL_DAMAGE - thirdHeal) < 0.02 then
            local keepDamage = false
            if math.abs(clean.SPELL_DAMAGE - math.floor(clean.SPELL_DAMAGE + 0.5)) < 0.001
                and info and type(info.lines) == "table"
            then
                local healToken = tostring(math.floor(clean.HEALING + 0.5))
                local dmgToken = tostring(math.floor(clean.SPELL_DAMAGE + 0.5))
                for i = 1, #info.lines do
                    local txt = info.lines[i] and info.lines[i].left
                    if type(txt) == "string" and txt:find(healToken, 1, true) and txt:find(dmgToken, 1, true) then
                        keepDamage = true
                        break
                    end
                end
            end
            if not keepDamage then
                clean.SPELL_DAMAGE = nil
            end
        end
    end
    return clean
end

function BiS:SimulateProfileStats(profile, scale, opts)
    profile = profile or self:GetActiveProfile()
    opts = opts or {}
    local ctx = (scale and ns.Caps and ns.Caps.GetEffectiveContextForScale) and ns.Caps:GetEffectiveContextForScale(scale) or nil
    local liveStats = (ns.Caps and ns.Caps.GetCharacterStats and ns.Caps:GetCharacterStats()) or {}
    local st = (ctx and ctx.stats) or liveStats

    local isFrozen = (ctx and ctx.isFrozen) and true or false
    local actualLevel = math.max(1, math.min(ns.PlainNumber(st.level, 60), 60))
    local simLevel = (profile and profile.targetLevel == 60) and 60 or actualLevel

    local rc = nil
    if scale and ns.Caps and ns.Caps.GetResolvedCapsForLevel then
        if simLevel ~= actualLevel then
            local simStats = setmetatable({ level = simLevel }, { __index = st })
            local simCtx = ctx and setmetatable({ stats = simStats }, { __index = ctx }) or { stats = simStats, isFrozen = false }
            rc = ns.Caps:GetResolvedCapsForLevel(scale, simCtx)
        else
            rc = ns.Caps:GetResolvedCapsForLevel(scale, ctx)
        end
    end

    local equipSlots = #self.SLOTS
    local plannedCount, equipOwned = 0, 0
    local budget = { count = 0 }

    local function AddStats(dst, tbl, sign)
        if type(tbl) ~= "table" then
            return
        end
        for k, v in pairs(tbl) do
            if type(v) == "number" and v ~= 0 then
                dst[k] = (dst[k] or 0) + v * sign
            end
        end
    end

    local function GetSetGroupKey(info)
        if not info then
            return nil
        end
        if info.setID and info.setID > 0 then
            return "id:" .. tostring(info.setID)
        end
        if info.setName and info.setName ~= "" then
            return "name:" .. info.setName
        end
        return nil
    end

    --------------------------------------------------------------------
    -- Pass 1: Strip ALL currently equipped gear (slots 1..18) + set bonuses -> Naked Base
    --------------------------------------------------------------------
    local equippedStats = {}
    local equippedSetCounts = {}
    local equippedSetBonuses = {}
    local eqWieldedSubclasses = {}
    local eqGearSubclassSkills = {}

    for invSlot = 1, 18 do
        local eqLink = nil
        if isFrozen then
            eqLink = (type(ctx.slotLinks) == "table") and ns.PlainText(ctx.slotLinks[invSlot]) or nil
        elseif type(_G.GetInventoryItemLink) == "function" then
            local ok, lnk = pcall(_G.GetInventoryItemLink, "player", invSlot)
            if ok then
                eqLink = ns.PlainText(lnk)
            end
        end
        local eqID = eqLink and self:ParseItemIDFromInput(eqLink) or nil
        local eqInfo = (eqLink and ns.Parser) and ns.Parser:Get(eqLink) or nil
        if eqInfo == false then
            eqInfo = nil
        elseif eqID and not eqInfo then
            self:RequestItemLoad(eqID, budget)
        end
        if eqInfo then
            AddStats(equippedStats, SanitizeStatsForSim(eqInfo, eqInfo.currentStats or eqInfo.stats), 1)
            local sk = eqInfo.currentSkills or eqInfo.skills
            if type(sk) == "table" then
                for subID, val in pairs(sk) do
                    eqGearSubclassSkills[subID] = (eqGearSubclassSkills[subID] or 0) + val
                end
            end
            if (invSlot == 16 or invSlot == 17 or invSlot == 18) and eqInfo.classID == 2 and eqInfo.subclassID then
                eqWieldedSubclasses[eqInfo.subclassID] = true
            end
            if eqInfo.setPending and eqID then
                self:ScheduleSetRehydrate(eqID)
            end
            local skey = GetSetGroupKey(eqInfo)
            if skey then
                equippedSetCounts[skey] = (equippedSetCounts[skey] or 0) + 1
                if eqInfo.setBonuses and next(eqInfo.setBonuses) then
                    equippedSetBonuses[skey] = equippedSetBonuses[skey] or eqInfo.setBonuses
                end
            end
        end
    end

    for setName, cnt in pairs(equippedSetCounts) do
        local bonuses = equippedSetBonuses[setName]
        if type(bonuses) == "table" then
            for th, b in pairs(bonuses) do
                if cnt >= th and b.stats then
                    AddStats(equippedStats, SanitizeStatsForSim(nil, b.stats), 1)
                end
            end
        end
    end

    -- UnitStat(1/2/3) reads live equipped character; match against live slots when snapshot is frozen
    local livePrimaryEquipped = equippedStats
    local liveFlatHealth = equippedStats.HEALTH or 0
    local liveFlatMana = equippedStats.MANA or 0
    if isFrozen then
        livePrimaryEquipped = {}
        liveFlatHealth, liveFlatMana = 0, 0
        local liveSetCounts, liveSetBonuses = {}, {}
        for invSlot = 1, 18 do
            local lnk = nil
            if type(_G.GetInventoryItemLink) == "function" then
                local ok, raw = pcall(_G.GetInventoryItemLink, "player", invSlot)
                if ok then lnk = ns.PlainText(raw) end
            end
            local lInfo = (lnk and ns.Parser) and ns.Parser:Get(lnk) or nil
            if lInfo and lInfo ~= false then
                local stTbl = lInfo.currentStats or lInfo.stats
                if type(stTbl) == "table" then
                    for _, pk in ipairs({ "STRENGTH", "AGILITY", "STAMINA", "HEALTH", "MANA" }) do
                        if stTbl[pk] then
                            livePrimaryEquipped[pk] = (livePrimaryEquipped[pk] or 0) + stTbl[pk]
                        end
                    end
                    liveFlatHealth = liveFlatHealth + (stTbl.HEALTH or 0)
                    liveFlatMana = liveFlatMana + (stTbl.MANA or 0)
                end
                local skey = GetSetGroupKey(lInfo)
                if skey then
                    liveSetCounts[skey] = (liveSetCounts[skey] or 0) + 1
                    if lInfo.setBonuses and next(lInfo.setBonuses) then
                        liveSetBonuses[skey] = liveSetBonuses[skey] or lInfo.setBonuses
                    end
                end
            end
        end
        for setName, cnt in pairs(liveSetCounts) do
            local bonuses = liveSetBonuses[setName]
            if type(bonuses) == "table" then
                for th, b in pairs(bonuses) do
                    if cnt >= th and b.stats then
                        for _, pk in ipairs({ "STRENGTH", "AGILITY", "STAMINA", "HEALTH", "MANA" }) do
                            if b.stats[pk] then
                                livePrimaryEquipped[pk] = (livePrimaryEquipped[pk] or 0) + b.stats[pk]
                            end
                        end
                        liveFlatHealth = liveFlatHealth + (b.stats.HEALTH or 0)
                        liveFlatMana = liveFlatMana + (b.stats.MANA or 0)
                    end
                end
            end
        end
    end

    local eqSubWs = 0
    for subID in pairs(eqWieldedSubclasses) do
        eqSubWs = eqSubWs + (eqGearSubclassSkills[subID] or 0)
    end
    local eqWsTotal = (equippedStats.WEAPON_SKILL or 0) + eqSubWs

    local classToken = (scale and scale.class) or ns.class
    local agiPerDodge = AGI_PER_DODGE[classToken]
    local agiPerCrit = AGI_PER_CRIT[classToken]
    local intPerSpellCrit = INT_PER_SPELL_CRIT[classToken]
    local hasMana = (classToken ~= "WARRIOR" and classToken ~= "ROGUE")

    -- Compute Naked Baseline
    local actualSkillCap = actualLevel * 5
    local rawDef = ns.PlainNumber(st.defense, actualSkillCap)
    local nakedDefActual = math.max(actualSkillCap, rawDef - (equippedStats.DEFENSE or 0))
    local eqDefRemoved = math.max(0, rawDef - nakedDefActual)
    local simBaseSkillCap = simLevel * 5
    local nakedDef = simBaseSkillCap + math.max(0, nakedDefActual - actualSkillCap)

    local eqAgiForSheet = (livePrimaryEquipped and livePrimaryEquipped.AGILITY) or (equippedStats.AGILITY or 0)
    local eqAgiDodge = (agiPerDodge and agiPerDodge > 0) and (eqAgiForSheet / agiPerDodge) or 0
    local eqAgiCrit = (agiPerCrit and agiPerCrit > 0) and (eqAgiForSheet / agiPerCrit) or 0
    local eqIntSpellCrit = (intPerSpellCrit and intPerSpellCrit > 0) and ((equippedStats.INTELLECT or 0) / intPerSpellCrit) or 0

    local nakedDodge = math.max(0, ns.PlainNumber(st.dodge, 0) - (equippedStats.DODGE or 0) - eqDefRemoved * 0.04 - eqAgiDodge)
    local rawParry = ns.PlainNumber(st.parry, 0)
    local nakedParry = (rawParry > 0) and math.max(0, rawParry - (equippedStats.PARRY or 0) - eqDefRemoved * 0.04) or 0
    local rawBlock = ns.PlainNumber(st.block, 0)
    local nakedBlockWithShield = (rawBlock > 0) and math.max(5.0, rawBlock - (equippedStats.BLOCK or 0) - eqDefRemoved * 0.04) or 5.0
    local nakedArmor = math.max(0, ns.PlainNumber(st.armor, 0) - (equippedStats.ARMOR or 0) - eqAgiForSheet * 2)

    local hitKind = (rc and rc.hitKind) or "melee"
    local hitCap = (rc and rc.hitHard) or 8.0
    local baseHitNow
    if hitKind == "spell" then
        baseHitNow = ns.PlainNumber(st.spellHit, 0) + ((rc and rc.hitOffsets and rc.hitOffsets.spellHit) or 0)
    elseif hitKind == "ranged" then
        baseHitNow = ns.PlainNumber(st.effectiveRangedHit, 0) + ((rc and rc.hitOffsets and rc.hitOffsets.rangedHit) or 0)
    else
        baseHitNow = ns.PlainNumber(st.effectiveMeleeHit, 0) + ((rc and rc.hitOffsets and rc.hitOffsets.meleeHit) or 0)
    end
    local eqWsHit = (hitKind ~= "spell") and (math.min(eqWsTotal, 10) * 0.4) or 0
    local eqWsExp = math.min(eqWsTotal, 15) * 0.2
    local nakedHit = math.max(0, baseHitNow - (equippedStats.HIT or 0) - eqWsHit)
    local nakedExpertise = math.max(0, ns.PlainNumber(st.effectiveExpertise, 0) - (equippedStats.EXPERTISE or 0) - eqWsExp)
    local nakedCrit = math.max(0, ns.PlainNumber(st.crit, 0) - (equippedStats.CRIT or 0) - eqAgiCrit)
    local baseSpellCrit = ns.PlainNumber(st.spellCrit, 0)
    if scale and ns.Caps and ns.Caps.GetCurrentSpellCritForScale then
        baseSpellCrit = ns.PlainNumber(ns.Caps:GetCurrentSpellCritForScale(scale, st), baseSpellCrit)
    end
    local nakedSpellCrit = math.max(0, baseSpellCrit - (equippedStats.CRIT or 0) - eqIntSpellCrit)

    local baseSP, schoolKey = ns.PlainNumber(st.spellDamage, 0), nil
    if scale and ns.Caps and ns.Caps.GetCurrentSpellDamageForScale then
        local spVal, sKey = ns.Caps:GetCurrentSpellDamageForScale(scale, st)
        if spVal ~= nil then
            baseSP = spVal
            schoolKey = sKey
        end
    end
    local nakedSP = math.max(0, baseSP - (equippedStats.SPELL_DAMAGE or 0) - (schoolKey and (equippedStats[schoolKey] or 0) or 0))
    local nakedHealing = math.max(0, ns.PlainNumber(st.healing, 0) - (equippedStats.HEALING or 0))
    local nakedMP5 = math.max(0, ns.PlainNumber(st.mp5, 0) - (equippedStats.MP5 or 0))

    local nakedStr = math.max(0, ReadUnitStatSafe(1, 0) - (livePrimaryEquipped.STRENGTH or 0))
    local nakedAgi = math.max(0, ReadUnitStatSafe(2, 0) - (livePrimaryEquipped.AGILITY or 0))
    local nakedStam = math.max(0, ReadUnitStatSafe(3, 0) - (livePrimaryEquipped.STAMINA or 0))
    local curInt = isFrozen and ns.PlainNumber(st.intellect, 0) or ReadUnitStatSafe(4, ns.PlainNumber(st.intellect, 0))
    local curSpi = isFrozen and ns.PlainNumber(st.spirit, 0) or ReadUnitStatSafe(5, ns.PlainNumber(st.spirit, 0))
    local nakedInt = math.max(0, curInt - (equippedStats.INTELLECT or 0))
    local nakedSpi = math.max(0, curSpi - (equippedStats.SPIRIT or 0))

    local liveHealthMax = ns.PlainNumber(_G.UnitHealthMax and _G.UnitHealthMax("player"), 0)
    if liveHealthMax <= 0 then
        liveHealthMax = ns.PlainNumber(st.healthMax, 3000)
    end
    local eqStamForHealth = (livePrimaryEquipped and livePrimaryEquipped.STAMINA) or (equippedStats.STAMINA or 0)
    local nakedHealth = math.max(100, liveHealthMax - eqStamForHealth * HEALTH_PER_STAMINA - liveFlatHealth)

    local nakedMana = 0
    if hasMana then
        local curManaMax = isFrozen and ns.PlainNumber(st.manaMax, 0) or ns.PlainNumber(_G.UnitPowerMax and _G.UnitPowerMax("player", 0), ns.PlainNumber(st.manaMax, 0))
        local eqIntForMana = equippedStats.INTELLECT or 0
        nakedMana = math.max(0, curManaMax - eqIntForMana * MANA_PER_INTELLECT - liveFlatMana)
    end

    --------------------------------------------------------------------
    -- Pass 2: Add ONLY Planned BiS Items (profile.slots) + BiS Set Bonuses
    --------------------------------------------------------------------
    local bisStats = {}
    local bisSetCounts = {}
    local bisSetNames = {}
    local bisSetMax = {}
    local bisSetBonuses = {}
    local bisWieldedSubclasses = {}
    local bisGearSubclassSkills = {}
    local plannedDps = 0
    local hasPlannedShield = false

    for _, slotDef in ipairs(self.SLOTS) do
        local invSlot = slotDef.invSlot
        local plannedID = profile and profile.slots and profile.slots[invSlot]
        if plannedID and plannedID > 0 then
            plannedCount = plannedCount + 1
            if self:GetOwnershipStatus(plannedID) ~= nil then
                equipOwned = equipOwned + 1
            end

            local pLink = "item:" .. tostring(plannedID)
            if type(GetItemInfo) == "function" then
                local ok, n, full = pcall(GetItemInfo, pLink)
                if ok and ns.PlainText(n) and ns.PlainText(full) then
                    pLink = ns.PlainText(full)
                end
            end
            local plannedInfo = ns.Parser and ns.Parser:Get(pLink) or nil
            if plannedInfo == false then
                plannedInfo = nil
            elseif plannedInfo and (#(plannedInfo.lines or {}) <= 1) then
                plannedInfo = nil
            end

            if not plannedInfo then
                self:RequestItemLoad(plannedID, budget)
            else
                if plannedInfo.stats then
                    AddStats(bisStats, SanitizeStatsForSim(plannedInfo, plannedInfo.stats), 1)
                end
                if type(plannedInfo.skills) == "table" then
                    for subID, val in pairs(plannedInfo.skills) do
                        bisGearSubclassSkills[subID] = (bisGearSubclassSkills[subID] or 0) + val
                    end
                end
                if (invSlot == 16 or invSlot == 17 or invSlot == 18) and plannedInfo.classID == 2 and plannedInfo.subclassID then
                    bisWieldedSubclasses[plannedInfo.subclassID] = true
                end
                if invSlot == 16 then
                    plannedDps = plannedInfo.dps or 0
                elseif invSlot == 17 and plannedInfo.equipLoc == "INVTYPE_SHIELD" then
                    hasPlannedShield = true
                end
                if plannedInfo.setPending then
                    self:ScheduleSetRehydrate(plannedID)
                elseif self.setRetryCounts[plannedID] then
                    self.setRetryCounts[plannedID] = nil
                end
                local skey = GetSetGroupKey(plannedInfo)
                if skey then
                    bisSetCounts[skey] = (bisSetCounts[skey] or 0) + 1
                    if plannedInfo.setName and plannedInfo.setName ~= "" then
                        bisSetNames[skey] = bisSetNames[skey] or plannedInfo.setName
                    end
                    bisSetMax[skey] = bisSetMax[skey] or plannedInfo.setMaxPieces
                    if plannedInfo.setBonuses and next(plannedInfo.setBonuses) then
                        bisSetBonuses[skey] = bisSetBonuses[skey] or plannedInfo.setBonuses
                    end
                end
            end
        end

        local enchKey = profile and profile.enchants and profile.enchants[invSlot]
        if enchKey and ns.Enchants and ns.Enchants.GetByID then
            local eEntry = ns.Enchants:GetByID(enchKey)
            if eEntry and type(eEntry.stats) == "table" then
                if type(eEntry.stats.ALL_RES) == "number" and eEntry.stats.ALL_RES ~= 0 then
                    local v = eEntry.stats.ALL_RES
                    local expanded = {}
                    for k, statVal in pairs(eEntry.stats) do
                        if k == "ALL_RES" then
                            expanded.FIRE_RES   = (expanded.FIRE_RES or 0) + v
                            expanded.FROST_RES  = (expanded.FROST_RES or 0) + v
                            expanded.NATURE_RES = (expanded.NATURE_RES or 0) + v
                            expanded.SHADOW_RES = (expanded.SHADOW_RES or 0) + v
                            expanded.ARCANE_RES = (expanded.ARCANE_RES or 0) + v
                        else
                            expanded[k] = statVal
                        end
                    end
                    AddStats(bisStats, expanded, 1)
                else
                    AddStats(bisStats, eEntry.stats, 1)
                end
            end
        end
    end

    -- Auto-derived recipe progress for planned BiS items
    local reqRec = (not opts.skipRecipes) and self:GetRequiredRecipes(profile) or nil
    local recipeTotal = (reqRec and reqRec.total) or 0
    local recipeOwned = (reqRec and reqRec.owned) or 0

    -- Active Set Bonuses strictly from planned BiS items
    local activeSetBonuses = {}
    for skey, pCnt in pairs(bisSetCounts) do
        local bonuses = bisSetBonuses[skey]
        local maxP = bisSetMax[skey] or pCnt
        local displayName = bisSetNames[skey] or skey
        if type(bonuses) == "table" then
            for th, b in pairs(bonuses) do
                if pCnt >= th then
                    if b.stats then
                        AddStats(bisStats, SanitizeStatsForSim(nil, b.stats), 1)
                    end
                    local txt = BuildSetBonusSummaryText(b)
                    activeSetBonuses[#activeSetBonuses + 1] = {
                        name = displayName,
                        count = pCnt,
                        max = maxP,
                        threshold = th,
                        summary = txt,
                    }
                end
            end
        end
    end
    table.sort(activeSetBonuses, function(a, b)
        if a.name ~= b.name then
            return a.name < b.name
        end
        return a.threshold < b.threshold
    end)

    --------------------------------------------------------------------
    -- Pass 3: Final Simulated Stats = Naked Base + Planned BiS Gear
    --------------------------------------------------------------------
    local simStr = nakedStr + (bisStats.STRENGTH or 0)
    local simAgi = nakedAgi + (bisStats.AGILITY or 0)
    local simStam = nakedStam + (bisStats.STAMINA or 0)
    local simInt = nakedInt + (bisStats.INTELLECT or 0)
    local simSpi = nakedSpi + (bisStats.SPIRIT or 0)
    local simHealth = math.max(100, math.floor(nakedHealth + (bisStats.STAMINA or 0) * HEALTH_PER_STAMINA + (bisStats.HEALTH or 0) + 0.5))
    local simMana = hasMana and math.max(0, math.floor(nakedMana + (bisStats.INTELLECT or 0) * MANA_PER_INTELLECT + (bisStats.MANA or 0) + 0.5)) or 0

    local defense = math.max(simBaseSkillCap, nakedDef + (bisStats.DEFENSE or 0))
    local bisDefBonus = math.max(0, defense - nakedDef)
    local defCap = (rc and rc.defHard) or (simBaseSkillCap + 140)

    local bisAgiDodge = (agiPerDodge and agiPerDodge > 0) and ((bisStats.AGILITY or 0) / agiPerDodge) or 0
    local bisAgiCrit = (agiPerCrit and agiPerCrit > 0) and ((bisStats.AGILITY or 0) / agiPerCrit) or 0
    local bisIntSpellCrit = (intPerSpellCrit and intPerSpellCrit > 0) and ((bisStats.INTELLECT or 0) / intPerSpellCrit) or 0

    local dodge = math.max(0, nakedDodge + (bisStats.DODGE or 0) + bisDefBonus * 0.04 + bisAgiDodge)
    local parry = (nakedParry > 0 or (bisStats.PARRY or 0) > 0)
        and math.max(0, nakedParry + (bisStats.PARRY or 0) + bisDefBonus * 0.04)
        or 0
    local block = hasPlannedShield
        and math.max(0, nakedBlockWithShield + (bisStats.BLOCK or 0) + bisDefBonus * 0.04)
        or 0
    local blockValue = hasPlannedShield
        and math.max(0, (bisStats.BLOCK_VALUE or 0) + math.floor(simStr / 20))
        or 0
    local bossMiss = 5.0 + math.max(0, defense - simBaseSkillCap) * 0.04
    local avoidance = bossMiss + dodge + parry + block + (hasPlannedShield and ((rc and rc.avoidanceOffset) or 0) or 0)
    local avoidanceCap = (rc and rc.avoidanceCap) or 102.4

    local armor = math.max(0, nakedArmor + (bisStats.ARMOR or 0) + (bisStats.AGILITY or 0) * 2)
    local armorConst = (rc and rc.armorConst) or (ns.Caps and ns.Caps.ArmorConstantForEnemy and ns.Caps.ArmorConstantForEnemy(simLevel + ((rc and rc.targetOffset) or 3))) or 6000
    local armorDR = (armor > 0) and (armor / (armor + armorConst) * 100) or 0

    local bisSubWs = 0
    for subID in pairs(bisWieldedSubclasses) do
        bisSubWs = bisSubWs + (bisGearSubclassSkills[subID] or 0)
    end
    local bisWsTotal = (bisStats.WEAPON_SKILL or 0) + bisSubWs

    local hit = math.max(0, nakedHit + (bisStats.HIT or 0) + (hitKind ~= "spell" and (math.min(bisWsTotal, 10) * 0.4) or 0))
    local expertise = math.max(0, nakedExpertise + (bisStats.EXPERTISE or 0) + math.min(bisWsTotal, 15) * 0.2)
    local crit = math.max(0, nakedCrit + (bisStats.CRIT or 0) + bisAgiCrit)
    local spellCrit = math.max(0, nakedSpellCrit + (bisStats.CRIT or 0) + bisIntSpellCrit)

    local spellDamage = math.max(0, nakedSP + (bisStats.SPELL_DAMAGE or 0) + (schoolKey and (bisStats[schoolKey] or 0) or 0))
    local spellDamageTarget = (rc and rc.spellDamageTarget) or 0
    local healing = math.max(0, nakedHealing + (bisStats.HEALING or 0))
    local healingTarget = (rc and rc.healingTarget) or 0
    local mp5 = math.max(0, nakedMP5 + (bisStats.MP5 or 0))

    local caps = scale and scale.caps or {}
    local isTank = (caps.tankExpertiseMode == true) or (scale and scale.isTank == true) or false

    return {
        level = simLevel,
        actualLevel = actualLevel,
        targetLevel = (profile and profile.targetLevel == 60) and 60 or nil,
        isTank = isTank,
        classToken = (scale and scale.class) or ns.class,
        equipOwned = equipOwned,
        equipSlots = equipSlots,
        plannedCount = plannedCount,
        equipPct = equipSlots > 0 and (equipOwned / equipSlots * 100) or 0,
        recipeOwned = recipeOwned,
        recipeTotal = recipeTotal,
        defense = defense,
        defenseCap = defCap,
        avoidance = avoidance,
        avoidanceCap = avoidanceCap,
        avoidanceOffset = (rc and rc.avoidanceOffset) or 0,
        nakedBlockWithShield = nakedBlockWithShield,
        armor = armor,
        armorDR = armorDR,
        block = block,
        blockValue = blockValue,
        dodge = dodge,
        parry = parry,
        hitKind = hitKind,
        hit = hit,
        hitCap = hitCap,
        expertise = expertise,
        expertiseCap = (rc and rc.expDodge) or 6.5,
        crit = crit,
        meleeDps = plannedDps,
        spellDamage = spellDamage,
        spellDamageTarget = spellDamageTarget,
        spellSchoolKey = schoolKey,
        healing = healing,
        healingTarget = healingTarget,
        spellCrit = spellCrit,
        mp5 = mp5,
        spiritTarget = (rc and rc.spiritTarget) or 0,
        bisWieldedSubclasses = bisWieldedSubclasses,
        health = simHealth,
        nakedHealth = math.floor(nakedHealth + 0.5),
        healthDelta = simHealth - math.floor(nakedHealth + 0.5),
        mana = simMana,
        nakedMana = math.floor(nakedMana + 0.5),
        manaDelta = hasMana and (simMana - math.floor(nakedMana + 0.5)) or 0,
        hasMana = hasMana,
        stamina = simStam,
        staminaDelta = bisStats.STAMINA or 0,
        strength = simStr,
        strengthDelta = bisStats.STRENGTH or 0,
        agility = simAgi,
        agilityDelta = bisStats.AGILITY or 0,
        intellect = simInt,
        intellectDelta = bisStats.INTELLECT or 0,
        spirit = simSpi,
        spiritDelta = bisStats.SPIRIT or 0,
        activeSetBonuses = activeSetBonuses,
    }
end

local function MakeUniqueBiSProfileName(profiles, baseName)
    baseName = ns.Trim(baseName or "")
    if baseName == "" then
        baseName = L["Default BiS"]
    end
    local function Exists(candidate)
        local low = ns.Lower(candidate)
        for _, prof in pairs(profiles) do
            if ns.Lower(prof.name or "") == low then
                return true
            end
        end
        return false
    end
    if not Exists(baseName) then
        return baseName
    end
    local n = 2
    while Exists(baseName .. " (" .. tostring(n) .. ")") do
        n = n + 1
    end
    return baseName .. " (" .. tostring(n) .. ")"
end

local function EnchantAppliesToSlot(entry, invSlot)
    if not entry or not entry.slot or not ns.Enchants or type(ns.Enchants.SLOTS) ~= "table" then
        return false
    end
    if invSlot == 16 then
        return entry.slot == "WEAPON_1H" or entry.slot == "WEAPON_2H"
    elseif invSlot == 17 then
        return entry.slot == "WEAPON_1H" or entry.slot == "SHIELD" or entry.slot == "OFFHAND"
    end
    for _, sd in ipairs(ns.Enchants.SLOTS) do
        if sd.key == entry.slot and sd.invSlot == invSlot then
            return true
        end
    end
    return false
end

local function ValidateEnchantForSlot(invSlot, rawEnch)
    if not rawEnch or not ns.Enchants or type(ns.Enchants.CATALOG) ~= "table" then
        return nil
    end
    local entry = ns.Enchants.GetByID and ns.Enchants:GetByID(rawEnch) or nil
    if not entry then
        local num = tonumber(rawEnch)
        if num and num > 0 then
            for _, e in ipairs(ns.Enchants.CATALOG) do
                if (e.enchantID == num or e.spellID == num) and EnchantAppliesToSlot(e, invSlot) then
                    return e.id
                end
            end
        end
        return nil
    end
    if EnchantAppliesToSlot(entry, invSlot) then
        return entry.id
    end
    return nil
end

function BiS:ExportProfile(profileId)
    local profiles = EnsureCharTables()
    local prof = (profiles and profileId and profiles[profileId]) or self:GetActiveProfile()
    if not prof then
        return nil, "No active BiS profile"
    end
    if not ns.ImportExport or not ns.ImportExport.EncodeBiSProfile then
        return nil, "ImportExport module unavailable"
    end
    return ns.ImportExport:EncodeBiSProfile(prof, ns.class)
end

function BiS:ImportProfile(inputStr, allowOtherClass)
    if not ns.ImportExport or not ns.ImportExport.DecodeBiSProfile then
        return false, "ImportExport module unavailable"
    end
    local parsed, err = ns.ImportExport:DecodeBiSProfile(inputStr)
    if not parsed then
        return false, err
    end
    if parsed.class and ns.class and parsed.class ~= ns.class and not allowOtherClass then
        return false, "CLASS_MISMATCH:" .. parsed.class
    end

    local profiles = EnsureCharTables()
    if not profiles then
        return false, "DB not ready"
    end
    self:EnsureDataLoaded()

    local newSlots = {}
    local newEnchants = {}
    local newRecipes = {}
    local itemCount, enchantCount, recipeCount, skippedCount = 0, 0, 0, 0

    for invSlot, rawItem in pairs(parsed.slots or {}) do
        local slotDef = SLOT_BY_INV[invSlot]
        local itemID = tonumber(rawItem)
        local valid = false
        if slotDef and itemID and itemID > 0 and math.floor(itemID) == itemID then
            local dbEntry = self.itemByID and self.itemByID[itemID]
            if dbEntry and dbEntry.slot and slotDef.locs[dbEntry.slot] then
                valid = true
            elseif type(GetItemInfoInstant) == "function" then
                local okI, _, _, _, equipLoc = pcall(GetItemInfoInstant, itemID)
                equipLoc = okI and ns.PlainText(equipLoc)
                if equipLoc and slotDef.locs[equipLoc] then
                    valid = true
                end
            end
        end
        if valid then
            newSlots[invSlot] = math.floor(itemID)
            itemCount = itemCount + 1
        else
            skippedCount = skippedCount + 1
        end
    end

    for invSlot, rawEnch in pairs(parsed.enchants or {}) do
        local slotDef = SLOT_BY_INV[invSlot]
        local validID = slotDef and ValidateEnchantForSlot(invSlot, rawEnch) or nil
        if validID then
            newEnchants[invSlot] = validID
            enchantCount = enchantCount + 1
        else
            skippedCount = skippedCount + 1
        end
    end

    for _, rawRec in ipairs(parsed.recipes or {}) do
        local rID = tonumber(rawRec)
        local valid = false
        if rID and rID > 0 and math.floor(rID) == rID then
            rID = math.floor(rID)
            if self.recipeByID and self.recipeByID[rID] then
                valid = true
            elseif type(GetItemInfoInstant) == "function" then
                local okI, _, _, _, _, _, classID = pcall(GetItemInfoInstant, rID)
                if okI and ns.PlainNumber(classID) == 9 then
                    valid = true
                end
            end
        end
        if valid then
            if not newRecipes[rID] then
                newRecipes[rID] = true
                recipeCount = recipeCount + 1
            end
        else
            skippedCount = skippedCount + 1
        end
    end

    local finalName = MakeUniqueBiSProfileName(profiles, parsed.name)
    local id = NextProfileID(profiles, finalName)
    local newProf = EnsureProfileStructure({
        id = id,
        name = finalName,
        slots = newSlots,
        enchants = newEnchants,
        recipes = newRecipes,
        targetLevel = parsed.targetLevel,
        createdAt = time and time() or 0,
    }, id)
    profiles[id] = newProf
    ns.char.activeBisProfile = id
    self:RebuildTooltipIndex()
    if self.RequestActiveProfileHydration then
        self:RequestActiveProfileHydration()
    end
    ns:Fire("BIS_PROFILE_CHANGED")

    if ns.Print then
        ns.Print((L["Imported BiS profile \"%s\" (%d items, %d enchants)."]):format(finalName, itemCount, enchantCount))
        if skippedCount > 0 then
            ns.Print((L["Skipped %d unknown or invalid ID(s) during BiS import."]):format(skippedCount))
        end
    end

    return true, newProf, {
        itemCount = itemCount,
        enchantCount = enchantCount,
        recipeCount = recipeCount,
        skippedCount = skippedCount,
    }
end

function BiS:Init()
    EnsureAtLeastOneProfile()
    self:RebuildTooltipIndex()
end
