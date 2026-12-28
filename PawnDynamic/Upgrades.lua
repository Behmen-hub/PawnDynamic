-- PawnDynamic (MIT License)
-- Slot comparison, weapon-pair bag partner matching, and dynamic Cap-Delta upgrade advisor.

local _, ns = ...

local Upgrades = ns:NewModule("Upgrades")
local L = ns.L

local MAIN_SLOT, OFF_SLOT = 16, 17
local MIN_GAIN_PCT = 2.0
local MIN_GAIN_POINTS = 0.1
local ARMOR_CLASS = 4
local WEAPON_CLASS = 2
local DAGGER_SUBCLASS = 15

local FIXED_SLOTS = {
    INVTYPE_HEAD = { 1 },
    INVTYPE_NECK = { 2 },
    INVTYPE_SHOULDER = { 3 },
    INVTYPE_CHEST = { 5 },
    INVTYPE_ROBE = { 5 },
    INVTYPE_WAIST = { 6 },
    INVTYPE_LEGS = { 7 },
    INVTYPE_FEET = { 8 },
    INVTYPE_WRIST = { 9 },
    INVTYPE_HAND = { 10 },
    INVTYPE_FINGER = { 11, 12 },
    INVTYPE_TRINKET = { 13, 14 },
    INVTYPE_CLOAK = { 15 },
    INVTYPE_RANGED = { 18 },
    INVTYPE_RANGEDRIGHT = { 18 },
    INVTYPE_THROWN = { 18 },
    INVTYPE_RELIC = { 18 },
}

local MAIN_HAND_LOCS = { INVTYPE_WEAPON = true, INVTYPE_WEAPONMAINHAND = true }
local OFF_HAND_LOCS = { INVTYPE_WEAPONOFFHAND = true, INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true }

local ARMOR_PROFICIENCY = {
    WARRIOR = { [1] = 1, [2] = 1, [3] = 1, [4] = 40, [6] = 1 },
    PALADIN = { [1] = 1, [2] = 1, [3] = 1, [4] = 40, [6] = 1 },
    HUNTER  = { [1] = 1, [2] = 1, [3] = 40 },
    SHAMAN  = { [1] = 1, [2] = 1, [3] = 40, [6] = 1 },
    ROGUE   = { [1] = 1, [2] = 1 },
    DRUID   = { [1] = 1, [2] = 1 },
    MAGE    = { [1] = 1 },
    PRIEST  = { [1] = 1 },
    WARLOCK = { [1] = 1 },
}

local function PlayerLevel()
    return ns.PlainNumber(UnitLevel and UnitLevel("player"), 1)
end

local function CanDualWield(scale)
    if scale and scale.disableDualWield then
        return false
    end
    local cls = (scale and scale.class) or ns.class
    if scale and scale.unusableTypes and scale.unusableTypes.IsOffHand then
        return false
    end
    if cls == ns.class then
        if type(_G.IsSpellKnown) == "function" then
            local ok, known = pcall(_G.IsSpellKnown, 674)
            if ok and ns.Plain(known) then
                return true
            end
        end
        if type(_G.IsPlayerSpell) == "function" then
            local ok, known = pcall(_G.IsPlayerSpell, 674)
            if ok and ns.Plain(known) then
                return true
            end
        end
        if type(_G.CanDualWield) == "function" then
            local ok, res = pcall(_G.CanDualWield)
            if ok and res ~= nil then
                return ns.Plain(res) and true or false
            end
        end
    end
    local lvl = PlayerLevel()
    if cls == "ROGUE" then
        return lvl >= 10
    elseif cls == "WARRIOR" or cls == "HUNTER" then
        return lvl >= 20
    elseif cls == "SHAMAN" then
        return (scale and (scale.isDualWield or (scale.weights and (scale.weights.OFFHAND_DPS or 0) > 0))) or lvl >= 40
    end
    return false
end

local function EquippedLinkForScale(slot, scale)
    if scale and ns.Caps and ns.Caps.GetEffectiveContextForScale then
        local ctx = ns.Caps:GetEffectiveContextForScale(scale)
        if ctx and ctx.isFrozen and type(ctx.slotLinks) == "table" then
            return ctx.slotLinks[slot]
        end
    end
    return ns.PlainText(GetInventoryItemLink and GetInventoryItemLink("player", slot))
end

local function EquippedInfo(slot, scale)
    local link = EquippedLinkForScale(slot, scale)
    if not link then
        return nil, false
    end
    local info = ns.Parser:Get(link)
    if info == nil then
        return nil, true
    end
    return info or nil, false
end

local function IsWeapon(info)
    return info and info.classID == WEAPON_CLASS
end

local function MainHandAllowed(info)
    if ns.class == "ROGUE" and ns.char and ns.char.daggers then
        return IsWeapon(info) and info.subclassID == DAGGER_SUBCLASS
    end
    return true
end

function Upgrades:IsUsable(info, scale)
    if not info or info.unusable or info.isProfessionTool then
        return false
    end
    local loc = info.equipLoc
    local cls = (scale and scale.class) or ns.class
    if loc ~= "INVTYPE_CLOAK" and not info.colored and info.classID == ARMOR_CLASS then
        local sub = info.subclassID
        if sub and ((sub >= 1 and sub <= 4) or sub == 6) then
            local req = ARMOR_PROFICIENCY[cls] and ARMOR_PROFICIENCY[cls][sub]
            if not req then
                return false
            end
        end
    end
    if scale then
        if loc ~= "INVTYPE_CLOAK" then
            if ns.Scales and ns.Scales.IsItemTypeUnusable then
                if ns.Scales:IsItemTypeUnusable(info, scale) then
                    return false
                end
            elseif scale.unusableTypes then
                if info.itemTypeKey and scale.unusableTypes[info.itemTypeKey] then
                    return false
                end
                if scale.unusableTypes.IsOffHand and loc == "INVTYPE_WEAPONOFFHAND" then
                    return false
                end
                if scale.unusableTypes.IsFrill and loc == "INVTYPE_HOLDABLE" then
                    return false
                end
                if scale.unusableTypes.IsRelic and loc == "INVTYPE_RELIC" then
                    return false
                end
            end
        end
        if scale.hide2H and loc == "INVTYPE_2HWEAPON" then
            return false
        end
        if scale.hide1H and (MAIN_HAND_LOCS[loc] or OFF_HAND_LOCS[loc]) then
            return false
        end
    end
    return true
end

function Upgrades:CanEquipNow(info, scale)
    if not self:IsUsable(info, scale) then
        return false
    end
    if (info.minLevel or 0) > PlayerLevel() or info.hasRedLine then
        return false
    end
    local loc = info.equipLoc
    local cls = (scale and scale.class) or ns.class
    if loc ~= "INVTYPE_CLOAK" and not info.colored and info.classID == ARMOR_CLASS then
        local sub = info.subclassID
        if sub and ((sub >= 1 and sub <= 4) or sub == 6) then
            local req = ARMOR_PROFICIENCY[cls] and ARMOR_PROFICIENCY[cls][sub]
            if not req or PlayerLevel() < req then
                return false
            end
        end
    end
    return true
end

function Upgrades:IsWorn(link, scale)
    local target = ns.Parser.BaseItemString(link)
    if not target then
        return false
    end
    for slot = 1, 18 do
        local worn = EquippedLinkForScale(slot, scale)
        if worn and ns.Parser.BaseItemString(worn) == target then
            return true
        end
    end
    return false
end

------------------------------------------------------------------------
-- Bag Weapon Partner Lookup (for 1H / 2H transitions)
------------------------------------------------------------------------

local partnerCache, partnerGen, partnerBagGen = {}, 0, 0

local function ReadBagPartners(scale, replacedPair)
    if partnerGen ~= ns.generation or partnerBagGen ~= ns.bagGeneration then
        partnerCache, partnerGen, partnerBagGen = {}, ns.generation, ns.bagGeneration
    end
    local cacheKey = scale.id
    if partnerCache[cacheKey] then
        return partnerCache[cacheKey]
    end

    local partners = { main = {}, off = {} }
    partnerCache[cacheKey] = partners
    local dual = CanDualWield(scale)
    local seen = {}
    local counts = {}

    if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
        for bag = 0, NUM_BAG_SLOTS or 4 do
            local numSlots = C_Container.GetContainerNumSlots(bag) or 0
            for slot = 1, numSlots do
                local item = C_Container.GetContainerItemInfo(bag, slot)
                local link = item and ns.PlainText(item.hyperlink)
                local info = link and ns.Parser:Get(link)
                if info and Upgrades:IsUsable(info, scale) then
                    local key = info.itemString
                    counts[key] = (counts[key] or 0) + 1
                    if not seen[key] then
                        seen[key] = true
                        local loc = info.equipLoc
                        if MAIN_HAND_LOCS[loc] and MainHandAllowed(info) then
                            local score = ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = replacedPair })
                            partners.main[#partners.main + 1] = { info = info, score = score, itemString = key }
                        end
                        if loc == "INVTYPE_SHIELD" or loc == "INVTYPE_HOLDABLE"
                            or (dual and (loc == "INVTYPE_WEAPONOFFHAND" or loc == "INVTYPE_WEAPON")) then
                            local score = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = replacedPair })
                            partners.off[#partners.off + 1] = { info = info, score = score, itemString = key }
                        end
                    end
                end
            end
        end
    end

    for _, entry in ipairs(partners.main) do
        entry.count = counts[entry.itemString] or 1
    end
    for _, entry in ipairs(partners.off) do
        entry.count = counts[entry.itemString] or 1
    end
    return partners
end

local function BestPartner(hand, candidateInfo, scale, replacedPair)
    local excludeItemString = type(candidateInfo) == "table" and candidateInfo.itemString or candidateInfo
    local candID = type(candidateInfo) == "table" and candidateInfo.id or nil
    local candUnique = type(candidateInfo) == "table" and candidateInfo.isUnique or false
    local best
    local list = ReadBagPartners(scale, replacedPair)[hand]
    for _, entry in ipairs(list) do
        local uniqueConflict = candID and entry.info.id == candID and (candUnique or entry.info.isUnique)
        if not uniqueConflict
            and (entry.info.itemString ~= excludeItemString or (entry.count or 1) >= 2)
            and entry.score > 0 and (not best or entry.score > best.score) then
            best = entry
        end
    end
    return best
end

------------------------------------------------------------------------
-- Dominance & Evaluation
------------------------------------------------------------------------

local function StrictlyDominates(newInfo, oldInfo, scale)
    if not oldInfo or #oldInfo.unread > 0 or oldInfo.hasProcOrUse then
        return false
    end
    local weights = ns.Caps:GetEffectiveWeights(scale)
    local better = false

    local function Compare(a, b, w)
        if not w or w == 0 then
            return true
        end
        a, b = a or 0, b or 0
        if w < 0 then
            a, b = b, a
        end
        if a < b then
            return false
        end
        if a > b then
            better = true
        end
        return true
    end

    for statKey, w in pairs(weights) do
        if not Compare(newInfo.stats[statKey], oldInfo.stats[statKey], w) then
            return false
        end
    end

    local dpsKey = newInfo.ranged and "RANGED_DPS" or "MELEE_DPS"
    local hitKey = newInfo.ranged and "RANGED_HIT" or "MELEE_HIT"
    local spdKey = newInfo.ranged and "RANGED_SPEED" or "MELEE_SPEED"
    if not Compare(newInfo.dps, oldInfo.dps, weights[dpsKey])
        or not Compare(newInfo.hit, oldInfo.hit, weights[hitKey])
        or not Compare(newInfo.speed, oldInfo.speed, weights[spdKey]) then
        return false
    end

    for subID, val in pairs(oldInfo.skills or {}) do
        if ((newInfo.skills and newInfo.skills[subID]) or 0) < val then
            return false
        end
    end
    return better
end

local function SameItemID(a, b)
    return a and b and a.id and b.id and a.id == b.id
end

local ALL_RES_SCHOOLS = { "FIRE_RES", "FROST_RES", "NATURE_RES", "SHADOW_RES", "ARCANE_RES" }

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

local function ExpandSetBonusStats(dest, src)
    if type(src) ~= "table" then
        return false
    end
    local added = false
    for k, v in pairs(src) do
        if type(v) == "number" and v ~= 0 then
            if k == "ALL_RES" then
                for i = 1, #ALL_RES_SCHOOLS do
                    local sk = ALL_RES_SCHOOLS[i]
                    dest[sk] = (dest[sk] or 0) + v
                end
            else
                dest[k] = (dest[k] or 0) + v
            end
            added = true
        end
    end
    return added
end

local eqSetCache, eqSetGen = {}, 0

local function GetEquippedSetState(scale)
    if eqSetGen ~= ns.generation then
        eqSetCache, eqSetGen = {}, ns.generation
    end
    local cacheKey = scale and scale.id or "_default"
    local cached = eqSetCache[cacheKey]
    if cached then
        return cached
    end
    local state = { counts = {}, bonuses = {}, names = {} }
    for slotID = 1, 18 do
        local worn, loading = EquippedInfo(slotID, scale)
        if not loading and worn then
            local skey = GetSetGroupKey(worn)
            if skey then
                state.counts[skey] = (state.counts[skey] or 0) + 1
                if worn.setBonuses and next(worn.setBonuses) and not state.bonuses[skey] then
                    state.bonuses[skey] = worn.setBonuses
                end
                if worn.setName and worn.setName ~= "" and not state.names[skey] then
                    state.names[skey] = worn.setName
                end
            end
        end
    end
    eqSetCache[cacheKey] = state
    return state
end

local function ComputeSetBonusDelta(addedItems, removedItems, scale)
    local hasAny = false
    if addedItems then
        for i = 1, #addedItems do
            if GetSetGroupKey(addedItems[i]) then
                hasAny = true
                break
            end
        end
    end
    if not hasAny and removedItems then
        for i = 1, #removedItems do
            if GetSetGroupKey(removedItems[i]) then
                hasAny = true
                break
            end
        end
    end
    if not hasAny then
        return nil
    end

    local eqState = GetEquippedSetState(scale)
    local deltaCounts = {}
    local bonusesByKey = {}

    if removedItems then
        for i = 1, #removedItems do
            local it = removedItems[i]
            local skey = GetSetGroupKey(it)
            if skey then
                deltaCounts[skey] = (deltaCounts[skey] or 0) - 1
                if it.setBonuses and next(it.setBonuses) then
                    bonusesByKey[skey] = bonusesByKey[skey] or it.setBonuses
                end
            end
        end
    end
    if addedItems then
        for i = 1, #addedItems do
            local it = addedItems[i]
            local skey = GetSetGroupKey(it)
            if skey then
                deltaCounts[skey] = (deltaCounts[skey] or 0) + 1
                if it.setBonuses and next(it.setBonuses) then
                    bonusesByKey[skey] = bonusesByKey[skey] or it.setBonuses
                end
            end
        end
    end

    local gainedStats = nil
    local lostStats = nil
    local gainedTags = {}
    local lostTags = {}

    for skey, dCnt in pairs(deltaCounts) do
        if dCnt ~= 0 then
            local bonuses = bonusesByKey[skey] or eqState.bonuses[skey]
            if type(bonuses) == "table" then
                local oldCnt = eqState.counts[skey] or 0
                local newCnt = math.max(0, oldCnt + dCnt)
                local thresholds = {}
                for th in pairs(bonuses) do
                    if type(th) == "number" then
                        thresholds[#thresholds + 1] = th
                    end
                end
                table.sort(thresholds)
                for i = 1, #thresholds do
                    local th = thresholds[i]
                    local b = bonuses[th]
                    if type(b) == "table" then
                        if oldCnt < th and newCnt >= th then
                            gainedTags[#gainedTags + 1] = th
                            if b.stats then
                                gainedStats = gainedStats or {}
                                ExpandSetBonusStats(gainedStats, b.stats)
                            end
                        elseif oldCnt >= th and newCnt < th then
                            lostTags[#lostTags + 1] = th
                            if b.stats then
                                lostStats = lostStats or {}
                                ExpandSetBonusStats(lostStats, b.stats)
                            end
                        end
                    end
                end
            end
        end
    end

    if #gainedTags == 0 and #lostTags == 0 then
        return nil
    end

    if gainedStats and not next(gainedStats) then gainedStats = nil end
    if lostStats and not next(lostStats) then lostStats = nil end

    local parts = {}
    for i = 1, #gainedTags do
        parts[#parts + 1] = "|cff66e0ff[" .. (L["+%dpc Set"]):format(gainedTags[i]) .. "]|r"
    end
    for i = 1, #lostTags do
        parts[#parts + 1] = "|cffff8866[" .. (L["-%dpc Set"]):format(lostTags[i]) .. "]|r"
    end

    return {
        hasChange = true,
        gainedStats = gainedStats,
        lostStats = lostStats,
        setNote = (#parts > 0) and table.concat(parts, " ") or nil,
    }
end

local function MakeWeaponNote(chosenSlot, replacedName, movedToOffName)
    local handLabel = (chosenSlot == MAIN_SLOT) and L["Main hand"] or L["Off hand"]
    if movedToOffName and movedToOffName ~= "" then
        local replaceNote = ("(" .. L["replaces %s"] .. ")"):format(movedToOffName)
        local swapNote
        if replacedName and replacedName ~= "" then
            swapNote = ("(" .. L["%s -> replaces %s"] .. ")"):format(movedToOffName, replacedName)
        else
            swapNote = ("(" .. L["%s to off hand"] .. ")"):format(movedToOffName)
        end
        return replaceNote, swapNote
    end
    if replacedName and replacedName ~= "" then
        return ("(%s - " .. L["replaces: %s"] .. ")"):format(handLabel, replacedName), nil
    end
    return ("(%s)"):format(handLabel), nil
end

local function IsUnscoreableZero(worn, wornVal)
    return worn ~= nil and (wornVal or 0) <= 0
        and ((worn.unread and #worn.unread > 0) or worn.hasProcOrUse)
        and true or false
end

local function EvaluateParsedInfo(info, scale, slotHint)
    if not info then
        return info
    end
    if info.isProfessionTool then
        return false
    end

    local loc = info.equipLoc
    local usable = Upgrades:IsUsable(info, scale)
    local canEquipNow = Upgrades:CanEquipNow(info, scale)
    local slots = FIXED_SLOTS[loc]

    local score = 0
    local currentScore = nil
    local rawScore = 0
    local anyCapped = false
    local baselineScore = 0
    local candidateScore = 0
    local chosenSlot = nil
    local partner = nil
    local replaceNote = nil
    local swapNote = nil
    local setNote = nil
    local empty = false
    local blind = false
    local dominant = false
    local replacedItems = {}

    if slots then
        local compareSlots = slots
        if #slots > 1 and info.isUnique and info.id then
            for _, slotID in ipairs(slots) do
                local worn, loading = EquippedInfo(slotID, scale)
                if loading then
                    return nil
                end
                if SameItemID(info, worn) then
                    compareSlots = { slotID }
                    break
                end
            end
        end

        local weakestWorn, weakestVal
        local weakestBlindWorn, weakestBlindVal, weakestBlindSlot
        for _, slotID in ipairs(compareSlots) do
            local worn, loading = EquippedInfo(slotID, scale)
            if loading then
                return nil
            end
            local wornVal = 0
            if worn then
                wornVal = ns.Scales:ScoreItem(worn, scale, { replacedItems = { worn } })
            end
            if IsUnscoreableZero(worn, wornVal) then
                if not weakestBlindVal or wornVal < weakestBlindVal then
                    weakestBlindVal = wornVal
                    weakestBlindSlot = slotID
                    weakestBlindWorn = worn
                end
            elseif not weakestVal or wornVal < weakestVal or (wornVal == weakestVal and not worn) then
                weakestVal = wornVal
                chosenSlot = slotID
                weakestWorn = worn
            end
        end

        if weakestVal == nil and weakestBlindWorn then
            weakestVal = weakestBlindVal
            chosenSlot = weakestBlindSlot
            weakestWorn = weakestBlindWorn
            blind = true
        end

        baselineScore = weakestVal or 0
        replacedItems = weakestWorn and { weakestWorn } or {}
        local evalRes
        score, evalRes = ns.Scales:ScoreItem(info, scale, { replacedItems = replacedItems })
        rawScore = evalRes and evalRes.rawScore or score
        anyCapped = evalRes and evalRes.anyCapped or false

        if info.isEnchanted then
            currentScore = ns.Scales:ScoreItem(info, scale, { replacedItems = replacedItems, useCurrent = true })
        end

        candidateScore = score
        empty = not weakestWorn
        if (#slots > 1 or baselineScore <= 0) and weakestWorn and weakestWorn.name then
            replaceNote = ("(" .. L["replaces: %s"] .. ")"):format(weakestWorn.name)
        end
        dominant = StrictlyDominates(info, weakestWorn, scale)

        local setDelta = ComputeSetBonusDelta({ info }, replacedItems, scale)
        if setDelta and setDelta.hasChange then
            setNote = setDelta.setNote
            if weakestWorn and setDelta.lostStats then
                baselineScore = ns.Scales:ScoreItem(weakestWorn, scale, {
                    replacedItems = replacedItems,
                    extraStats = setDelta.lostStats,
                    extraReplacedStats = setDelta.lostStats,
                })
                dominant = false
            end
            if setDelta.gainedStats or setDelta.lostStats then
                local candAdj = ns.Scales:ScoreItem(info, scale, {
                    replacedItems = replacedItems,
                    extraStats = setDelta.gainedStats,
                    extraReplacedStats = setDelta.lostStats,
                })
                candidateScore = candAdj
            end
        end

    elseif loc == "INVTYPE_2HWEAPON" or MAIN_HAND_LOCS[loc] or OFF_HAND_LOCS[loc] then
        local main, mainLoading = EquippedInfo(MAIN_SLOT, scale)
        local off, offLoading = EquippedInfo(OFF_SLOT, scale)
        if mainLoading or offLoading then
            return nil
        end

        local pairReplaced = {}
        if main then pairReplaced[#pairReplaced + 1] = main end
        if off then pairReplaced[#pairReplaced + 1] = off end
        local mainOnlyReplaced = main and { main } or {}
        local offOnlyReplaced = off and { off } or {}
        replacedItems = pairReplaced

        local mainOnlyScore = main and ns.Scales:ScoreItem(main, scale, { hand = "main", replacedItems = mainOnlyReplaced }) or 0
        local offOnlyScore = off and ns.Scales:ScoreItem(off, scale, { hand = "off", replacedItems = offOnlyReplaced }) or 0
        local pairMainScore = main and ns.Scales:ScoreItem(main, scale, { hand = "main", replacedItems = pairReplaced }) or 0
        local pairOffScore = off and ns.Scales:ScoreItem(off, scale, { hand = "off", replacedItems = pairReplaced }) or 0

        local function ApplyWeaponSetDelta(addedArr, removedArr, baseVal, candVal, basePrimary, basePrimaryHand, baseSecondary, baseSecondaryHand, candPrimary, candPrimaryHand, candSecondary, candSecondaryHand, replArr)
            local sd = ComputeSetBonusDelta(addedArr, removedArr, scale)
            if not sd or not sd.hasChange then
                return baseVal, candVal, nil, false
            end
            local adjBase = baseVal
            local adjCand = candVal
            if sd.lostStats then
                if basePrimary then
                    adjBase = ns.Scales:ScoreItem(basePrimary, scale, {
                        hand = basePrimaryHand,
                        replacedItems = replArr,
                        extraStats = sd.lostStats,
                        extraReplacedStats = sd.lostStats,
                    }) + (baseSecondary and ns.Scales:ScoreItem(baseSecondary, scale, {
                        hand = baseSecondaryHand,
                        replacedItems = replArr,
                        extraReplacedStats = sd.lostStats,
                    }) or 0)
                end
            end
            if sd.gainedStats or sd.lostStats then
                if candPrimary then
                    adjCand = ns.Scales:ScoreItem(candPrimary, scale, {
                        hand = candPrimaryHand,
                        replacedItems = replArr,
                        extraStats = sd.gainedStats,
                        extraReplacedStats = sd.lostStats,
                    }) + (candSecondary and ns.Scales:ScoreItem(candSecondary, scale, {
                        hand = candSecondaryHand,
                        replacedItems = replArr,
                        extraReplacedStats = sd.lostStats,
                    }) or 0)
                end
            end
            return adjBase, adjCand, sd.setNote, (sd.lostStats ~= nil)
        end

        local twoHanded = main and main.equipLoc == "INVTYPE_2HWEAPON"
        local canOffHandWeapon = CanDualWield(scale)
        local sameAsMain = (info.isUnique and SameItemID(info, main)) and true or false
        local sameAsOff = (info.isUnique and SameItemID(info, off)) and true or false

        if slotHint == OFF_SLOT and loc ~= "INVTYPE_2HWEAPON" then
            if sameAsMain then
                usable = false
            end
            local evalRes
            score, evalRes = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = offOnlyReplaced })
            rawScore = evalRes and evalRes.rawScore or score
            anyCapped = evalRes and evalRes.anyCapped or false
            if info.isEnchanted then
                currentScore = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = offOnlyReplaced, useCurrent = true })
            end
            chosenSlot = OFF_SLOT
            baselineScore = offOnlyScore
            candidateScore = score
            empty = not off
            dominant = StrictlyDominates(info, off, scale)
            replaceNote = MakeWeaponNote(OFF_SLOT, off and off.name or nil)
            local brokeSet
            baselineScore, candidateScore, setNote, brokeSet = ApplyWeaponSetDelta(
                { info }, offOnlyReplaced,
                baselineScore, candidateScore,
                off, "off", nil, nil,
                info, "off", nil, nil,
                offOnlyReplaced
            )
            if brokeSet then dominant = false end

        elseif loc == "INVTYPE_2HWEAPON" then
            local evalRes
            score, evalRes = ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = pairReplaced })
            rawScore = evalRes and evalRes.rawScore or score
            anyCapped = evalRes and evalRes.anyCapped or false
            if info.isEnchanted then
                currentScore = ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = pairReplaced, useCurrent = true })
            end
            baselineScore = pairMainScore + pairOffScore
            candidateScore = score
            chosenSlot = MAIN_SLOT
            empty = not main and not off
            dominant = (not off) and StrictlyDominates(info, main, scale) or false
            usable = usable and MainHandAllowed(info)
            if main and off then
                replaceNote = ("(" .. L["replaces: %s"] .. ")"):format(main.name .. " + " .. off.name)
            elseif main and pairMainScore <= 0 and main.name then
                replaceNote = ("(" .. L["replaces: %s"] .. ")"):format(main.name)
            end
            local brokeSet
            baselineScore, candidateScore, setNote, brokeSet = ApplyWeaponSetDelta(
                { info }, pairReplaced,
                baselineScore, candidateScore,
                main or off, main and "main" or "off", (main and off) and off or nil, "off",
                info, "main", nil, nil,
                pairReplaced
            )
            if brokeSet then dominant = false end

        elseif MAIN_HAND_LOCS[loc] then
            local canMH = MainHandAllowed(info) and not sameAsOff
            local canOH = (loc == "INVTYPE_WEAPON") and canOffHandWeapon and not sameAsMain
            if sameAsOff and not canOH and loc == "INVTYPE_WEAPON" then
                canOH = true
                canMH = false
            end

            if twoHanded then
                local bestOpt
                local function ConsiderTwoHandOpt(opt)
                    if not bestOpt or opt.candidate > bestOpt.candidate then
                        bestOpt = opt
                    end
                end

                if canMH then
                    local sMH, evMH = ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = pairReplaced })
                    local pOff = BestPartner("off", info, scale, pairReplaced)
                    local curMH = info.isEnchanted and ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = pairReplaced, useCurrent = true }) or nil
                    local added = pOff and { info, pOff.info } or { info }
                    local bAdj, cAdj, sNote = ApplyWeaponSetDelta(
                        added, pairReplaced,
                        pairMainScore, sMH + (pOff and pOff.score or 0),
                        main, "main", nil, nil,
                        info, "main", pOff and pOff.info or nil, "off",
                        pairReplaced
                    )
                    ConsiderTwoHandOpt({
                        score = sMH,
                        evalRes = evMH,
                        current = curMH,
                        baseline = bAdj,
                        candidate = cAdj,
                        slot = MAIN_SLOT,
                        partner = pOff,
                        setNote = sNote,
                    })
                end

                if canOH then
                    local sOH, evOH = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = pairReplaced })
                    local pMain = BestPartner("main", info, scale, pairReplaced)
                    local curOH = info.isEnchanted and ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = pairReplaced, useCurrent = true }) or nil
                    local added = pMain and { pMain.info, info } or { info }
                    local bAdj, cAdj, sNote = ApplyWeaponSetDelta(
                        added, pairReplaced,
                        pairMainScore, (pMain and pMain.score or 0) + sOH,
                        main, "main", nil, nil,
                        info, "off", pMain and pMain.info or nil, "main",
                        pairReplaced
                    )
                    ConsiderTwoHandOpt({
                        score = sOH,
                        evalRes = evOH,
                        current = curOH,
                        baseline = bAdj,
                        candidate = cAdj,
                        slot = OFF_SLOT,
                        partner = pMain,
                        setNote = sNote,
                    })
                end

                if bestOpt then
                    score = bestOpt.score
                    rawScore = bestOpt.evalRes and bestOpt.evalRes.rawScore or score
                    anyCapped = bestOpt.evalRes and bestOpt.evalRes.anyCapped or false
                    currentScore = bestOpt.current
                    baselineScore = bestOpt.baseline
                    candidateScore = bestOpt.candidate
                    chosenSlot = bestOpt.slot
                    partner = bestOpt.partner
                    setNote = bestOpt.setNote
                    empty = false
                    replaceNote = MakeWeaponNote(chosenSlot, main and main.name or nil)
                else
                    usable = false
                    chosenSlot = MAIN_SLOT
                end
            else
                local bestOpt
                local function ConsiderDualOpt(opt)
                    if not bestOpt or opt.netGain > bestOpt.netGain + 0.001
                        or (math.abs(opt.netGain - bestOpt.netGain) <= 0.001 and opt.empty and not bestOpt.empty) then
                        bestOpt = opt
                    end
                end

                if canMH then
                    local sMH, evMH = ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = mainOnlyReplaced })
                    local curMH = info.isEnchanted and ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = mainOnlyReplaced, useCurrent = true }) or nil
                    local bAdj, cAdj, sNote, brokeSet = ApplyWeaponSetDelta(
                        { info }, mainOnlyReplaced,
                        mainOnlyScore, sMH,
                        main, "main", nil, nil,
                        info, "main", nil, nil,
                        mainOnlyReplaced
                    )
                    ConsiderDualOpt({
                        score = sMH,
                        evalRes = evMH,
                        current = curMH,
                        baseline = bAdj,
                        candidate = cAdj,
                        netGain = cAdj - bAdj,
                        slot = MAIN_SLOT,
                        empty = not main,
                        replacedName = main and main.name or nil,
                        dominant = (not brokeSet) and StrictlyDominates(info, main, scale) or false,
                        setNote = sNote,
                    })

                    if main and canOffHandWeapon and not sameAsMain and not sameAsOff and main.equipLoc == "INVTYPE_WEAPON" and sMH > mainOnlyScore + 0.01 then
                        local swappedMainInOff = ns.Scales:ScoreItem(main, scale, { hand = "off", replacedItems = pairReplaced })
                        if swappedMainInOff > offOnlyScore + 0.01 then
                            local sMHPair, evMHPair = ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = pairReplaced })
                            local curMHPair = info.isEnchanted and ns.Scales:ScoreItem(info, scale, { hand = "main", replacedItems = pairReplaced, useCurrent = true }) or nil
                            local pairBase = pairMainScore + pairOffScore
                            local pairCand = sMHPair + swappedMainInOff
                            -- MH stays equipped in OH, so net set change is +info - off
                            local bSw, cSw, sNoteSw = ApplyWeaponSetDelta(
                                { info }, offOnlyReplaced,
                                pairBase, pairCand,
                                main, "main", off, "off",
                                info, "main", main, "off",
                                pairReplaced
                            )
                            ConsiderDualOpt({
                                score = sMHPair,
                                evalRes = evMHPair,
                                current = curMHPair,
                                baseline = bSw,
                                candidate = cSw,
                                netGain = cSw - bSw,
                                slot = MAIN_SLOT,
                                empty = not off,
                                replacedName = off and off.name or nil,
                                movedToOffName = main.name,
                                dominant = false,
                                setNote = sNoteSw,
                            })
                        end
                    end
                end

                if canOH then
                    local sOH, evOH = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = offOnlyReplaced })
                    local curOH = info.isEnchanted and ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = offOnlyReplaced, useCurrent = true }) or nil
                    local bAdj, cAdj, sNote, brokeSet = ApplyWeaponSetDelta(
                        { info }, offOnlyReplaced,
                        offOnlyScore, sOH,
                        off, "off", nil, nil,
                        info, "off", nil, nil,
                        offOnlyReplaced
                    )
                    ConsiderDualOpt({
                        score = sOH,
                        evalRes = evOH,
                        current = curOH,
                        baseline = bAdj,
                        candidate = cAdj,
                        netGain = cAdj - bAdj,
                        slot = OFF_SLOT,
                        empty = not off,
                        replacedName = off and off.name or nil,
                        dominant = (not brokeSet) and StrictlyDominates(info, off, scale) or false,
                        setNote = sNote,
                    })
                end

                if bestOpt then
                    score = bestOpt.score
                    rawScore = bestOpt.evalRes and bestOpt.evalRes.rawScore or score
                    anyCapped = bestOpt.evalRes and bestOpt.evalRes.anyCapped or false
                    currentScore = bestOpt.current
                    baselineScore = bestOpt.baseline
                    candidateScore = bestOpt.candidate
                    chosenSlot = bestOpt.slot
                    empty = bestOpt.empty
                    dominant = bestOpt.dominant
                    setNote = bestOpt.setNote
                    replaceNote, swapNote = MakeWeaponNote(chosenSlot, bestOpt.replacedName, bestOpt.movedToOffName)
                else
                    local evFB
                    score, evFB = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = offOnlyReplaced })
                    rawScore = evFB and evFB.rawScore or score
                    anyCapped = evFB and evFB.anyCapped or false
                    chosenSlot = MAIN_SLOT
                    usable = false
                end
            end
        else
            if (loc == "INVTYPE_WEAPONOFFHAND" and not canOffHandWeapon) or sameAsMain then
                usable = false
            end
            chosenSlot = OFF_SLOT
            if twoHanded then
                local evalRes
                score, evalRes = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = pairReplaced })
                rawScore = evalRes and evalRes.rawScore or score
                anyCapped = evalRes and evalRes.anyCapped or false
                if info.isEnchanted then
                    currentScore = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = pairReplaced, useCurrent = true })
                end
                partner = BestPartner("main", info, scale, pairReplaced)
                local added = partner and { partner.info, info } or { info }
                baselineScore, candidateScore, setNote = ApplyWeaponSetDelta(
                    added, pairReplaced,
                    pairMainScore, (partner and partner.score or 0) + score,
                    main, "main", nil, nil,
                    info, "off", partner and partner.info or nil, "main",
                    pairReplaced
                )
                empty = false
                replaceNote = MakeWeaponNote(OFF_SLOT, main and main.name or nil)
            else
                local evalRes
                score, evalRes = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = offOnlyReplaced })
                rawScore = evalRes and evalRes.rawScore or score
                anyCapped = evalRes and evalRes.anyCapped or false
                if info.isEnchanted then
                    currentScore = ns.Scales:ScoreItem(info, scale, { hand = "off", replacedItems = offOnlyReplaced, useCurrent = true })
                end
                baselineScore = offOnlyScore
                candidateScore = score
                empty = not off
                dominant = StrictlyDominates(info, off, scale)
                replaceNote = MakeWeaponNote(OFF_SLOT, off and off.name or nil)
                local brokeSet
                baselineScore, candidateScore, setNote, brokeSet = ApplyWeaponSetDelta(
                    { info }, offOnlyReplaced,
                    baselineScore, candidateScore,
                    off, "off", nil, nil,
                    info, "off", nil, nil,
                    offOnlyReplaced
                )
                if brokeSet then dominant = false end
            end
        end
    else
        return false
    end

    local verdict = {
        score = score,
        currentScore = currentScore,
        rawScore = rawScore,
        anyCapped = anyCapped,
        baselineScore = baselineScore,
        candidateScore = candidateScore,
        slot = chosenSlot,
        usable = usable,
        canEquipNow = canEquipNow,
        upgrade = false,
        empty = empty,
        blind = blind,
        replaceNote = replaceNote,
        swapNote = swapNote,
        setNote = setNote,
    }

    if usable and not blind and (candidateScore > baselineScore + 0.01 or (dominant and candidateScore > baselineScore)) then
        local points = candidateScore - baselineScore
        if baselineScore > 0 then
            verdict.gain = (points / baselineScore) * 100
        elseif not empty and baselineScore <= 0 then
            verdict.points = points
        end
        verdict.upgrade = empty or dominant or (baselineScore <= 0 and candidateScore > 0.01)
            or ((not verdict.gain or verdict.gain >= MIN_GAIN_PCT) and points >= MIN_GAIN_POINTS)
        if verdict.upgrade and partner then
            verdict.partner = partner.info.name
        end
    end

    return verdict
end

local function EvaluateItem(link, scale, slotHint)
    local info = ns.Parser:Get(link)
    if not info then
        return info
    end
    return EvaluateParsedInfo(info, scale, slotHint)
end

function Upgrades:CheckInfo(virtualInfo, scale, slotHint)
    if type(virtualInfo) ~= "table" then
        return false
    end
    scale = scale or ns.Scales:GetSelected()
    if not scale then
        return false
    end
    return EvaluateParsedInfo(virtualInfo, scale, slotHint)
end

------------------------------------------------------------------------
-- Verdict Cache & Public API
------------------------------------------------------------------------

local verdictCaches, cacheGen, cacheBagGen = {}, 0, 0

function Upgrades:Check(link, scale, slotHint)
    local key = ns.Parser.FullItemString(link)
    if not key then
        return false
    end
    if cacheGen ~= ns.generation or cacheBagGen ~= ns.bagGeneration then
        verdictCaches, cacheGen, cacheBagGen = {}, ns.generation, ns.bagGeneration
    end
    scale = scale or ns.Scales:GetSelected()
    if not scale then
        return false
    end
    local scaleCache = verdictCaches[scale.id]
    if not scaleCache then
        scaleCache = {}
        verdictCaches[scale.id] = scaleCache
    end
    local cacheKey = slotHint and (key .. "|s" .. tostring(slotHint)) or key
    local cached = scaleCache[cacheKey]
    if cached == nil then
        cached = EvaluateItem(link, scale, slotHint)
        if cached ~= nil then
            scaleCache[cacheKey] = cached
        end
    end
    return cached
end

function Upgrades:CheckAllTracked(link, slotHint)
    local tracked = ns.Scales:GetTracked()
    local results = {}
    for i, scale in ipairs(tracked) do
        local v = self:Check(link, scale, slotHint)
        if v == nil then
            return nil
        end
        results[i] = { scale = scale, verdict = v }
    end
    return results
end

function Upgrades.FormatGain(verdict, skipPartner)
    if not verdict then
        return ""
    end
    local text
    if verdict.gain then
        text = ("+%d%%"):format(math.max(1, math.floor(verdict.gain + 0.5)))
    elseif verdict.empty then
        text = L["fills an empty slot"]
    elseif verdict.points then
        text = L["+%s points"]:format(ns.Format(verdict.points))
    else
        text = L["replaces zero-score item"]
    end
    if not skipPartner then
        if verdict.partner then
            text = L["%s with %s"]:format(text, verdict.partner)
        end
        if verdict.replaceNote and verdict.replaceNote ~= "" then
            text = text .. " " .. verdict.replaceNote
        end
        if verdict.swapNote and verdict.swapNote ~= "" then
            text = text .. " " .. verdict.swapNote
        end
    end
    return text
end

------------------------------------------------------------------------
-- Detailed Two-Item Comparison with Cap-Delta Breakdown (UI Tab 4)
------------------------------------------------------------------------

function Upgrades:CompareItems(leftLink, rightLink, scale)
    scale = scale or ns.Scales:GetSelected()
    if not scale then
        return nil
    end

    local leftInfo = leftLink and ns.Parser:Get(leftLink) or nil
    local rightInfo = rightLink and ns.Parser:Get(rightLink) or nil
    if not leftInfo and not rightInfo then
        return nil
    end

    local refInfo = leftInfo or rightInfo
    local slots = FIXED_SLOTS[refInfo.equipLoc]
    local replaced = {}
    if slots then
        local weakestWorn, weakestVal
        for _, slotID in ipairs(slots) do
            local worn = EquippedInfo(slotID, scale)
            local val = worn and ns.Scales:ScoreItem(worn, scale, { replacedItems = { worn } }) or 0
            if not weakestVal or val < weakestVal then
                weakestVal = val
                weakestWorn = worn
            end
        end
        if weakestWorn then
            replaced[1] = weakestWorn
        end
    elseif refInfo.equipLoc == "INVTYPE_2HWEAPON" or MAIN_HAND_LOCS[refInfo.equipLoc] or OFF_HAND_LOCS[refInfo.equipLoc] then
        local m = EquippedInfo(MAIN_SLOT, scale)
        local o = EquippedInfo(OFF_SLOT, scale)
        if m then replaced[#replaced + 1] = m end
        if o then replaced[#replaced + 1] = o end
    end

    local useCur = ns.options and ns.options.showCurrentValues
    local leftHand = (leftInfo and leftInfo.equipLoc == "INVTYPE_WEAPONOFFHAND") and "off" or "main"
    local rightHand = (rightInfo and rightInfo.equipLoc == "INVTYPE_WEAPONOFFHAND") and "off" or "main"
    local leftEval = leftInfo and ns.Caps:EvaluateItemDelta(leftInfo, replaced, scale, { useCurrent = useCur, allowSelfSubtract = false, hand = leftHand })
        or { totalScore = 0, rawScore = 0, contributions = {} }
    local rightEval = rightInfo and ns.Caps:EvaluateItemDelta(rightInfo, replaced, scale, { useCurrent = useCur, allowSelfSubtract = false, hand = rightHand })
        or { totalScore = 0, rawScore = 0, contributions = {} }

    local statOrder = {}
    local seenStat = {}
    for _, group in ipairs(ns.Parser.statGroups) do
        for _, statKey in ipairs(group) do
            if leftEval.contributions[statKey] or rightEval.contributions[statKey] then
                statOrder[#statOrder + 1] = statKey
                seenStat[statKey] = true
            end
        end
    end
    for statKey in pairs(leftEval.contributions) do
        if not seenStat[statKey] then
            statOrder[#statOrder + 1] = statKey
            seenStat[statKey] = true
        end
    end
    for statKey in pairs(rightEval.contributions) do
        if not seenStat[statKey] then
            statOrder[#statOrder + 1] = statKey
            seenStat[statKey] = true
        end
    end

    local rows = {}
    for _, statKey in ipairs(statOrder) do
        local lc = leftEval.contributions[statKey]
        local rc = rightEval.contributions[statKey]
        rows[#rows + 1] = {
            statKey = statKey,
            label = ns.Parser.statLabels[statKey] or statKey,
            leftVal = lc and lc.rawAmount or 0,
            rightVal = rc and rc.rawAmount or 0,
            leftRawEP = lc and lc.rawEP or 0,
            rightRawEP = rc and rc.rawEP or 0,
            leftEffEP = lc and lc.effectiveEP or 0,
            rightEffEP = rc and rc.effectiveEP or 0,
            leftCapped = lc and lc.capped or false,
            rightCapped = rc and rc.capped or false,
        }
    end

    local diffEff = rightEval.totalScore - leftEval.totalScore
    local diffPct = leftEval.totalScore > 0 and (diffEff / leftEval.totalScore * 100) or nil

    return {
        leftInfo = leftInfo,
        rightInfo = rightInfo,
        leftRaw = leftEval.rawScore,
        leftEff = leftEval.totalScore,
        rightRaw = rightEval.rawScore,
        rightEff = rightEval.totalScore,
        diffEff = diffEff,
        diffPct = diffPct,
        rows = rows,
    }
end
