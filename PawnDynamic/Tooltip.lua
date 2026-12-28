-- PawnDynamic (MIT License)
-- Item tooltip integration via TooltipDataProcessor with OnTooltipSetItem fallback.

local _, ns = ...

local Tooltip = ns:NewModule("Tooltip")
local L = ns.L

local WATCHED = {
    GameTooltip = true,
    ItemRefTooltip = true,
    ShoppingTooltip1 = true,
    ShoppingTooltip2 = true,
}

local addedTooltips = setmetatable({}, { __mode = "k" })
local addedBiSItemTooltips = setmetatable({}, { __mode = "k" })
local addedUnitTooltips = setmetatable({}, { __mode = "k" })
local trainerTries = {}
local recipeTries = {}
local RETRY_DELAY, MAX_TRIES = 0.5, 4

local GetItemInfo_Safe = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local GetItemInfoInstant_Safe = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
local GetItemSpell_Safe = (C_Item and C_Item.GetItemSpell) or _G.GetItemSpell

local function DisplayedLink(tooltip, data)
    local link = type(data) == "table" and ns.PlainText(data.hyperlink)
    if not link and TooltipUtil and TooltipUtil.GetDisplayedItem then
        local ok, _, itemLink = pcall(TooltipUtil.GetDisplayedItem, tooltip)
        if ok then
            link = ns.PlainText(itemLink)
        end
    end
    if not link and tooltip.GetItem then
        local ok, _, itemLink = pcall(tooltip.GetItem, tooltip)
        if ok then
            link = ns.PlainText(itemLink)
        end
    end
    return link
end

local function ShowsWornItem(tooltip, link)
    local name = tooltip.GetName and tooltip:GetName()
    if name == "ShoppingTooltip1" or name == "ShoppingTooltip2" then
        return true, nil
    end
    if tooltip.GetPrimaryTooltipInfo then
        local ok, source = pcall(tooltip.GetPrimaryTooltipInfo, tooltip)
        if ok and type(source) == "table" then
            if source.getterName == "GetInventoryItem" then
                local unit = type(source.getterArgs) == "table" and ns.Plain(source.getterArgs[1])
                local slotID = type(source.getterArgs) == "table" and ns.PlainNumber(source.getterArgs[2])
                return unit == "player", slotID
            elseif source.getterName then
                return false, nil
            end
        end
    end
    return ns.Upgrades:IsWorn(link), nil
end

local function SetTooltipBorderGreen(tooltip, isUpgrade)
    if not ns.options.colorTooltipBorder or not isUpgrade then
        return
    end
    if tooltip.NineSlice and tooltip.NineSlice.SetBorderColor then
        pcall(tooltip.NineSlice.SetBorderColor, tooltip.NineSlice, 0.2, 1.0, 0.6, 1.0)
    elseif tooltip.SetBackdropBorderColor then
        pcall(tooltip.SetBackdropBorderColor, tooltip, 0.2, 1.0, 0.6, 1.0)
    end
end

local function ResetTooltipBorder(tooltip)
    if not ns.options or not ns.options.colorTooltipBorder then
        return
    end
    if tooltip.NineSlice and tooltip.NineSlice.SetBorderColor then
        pcall(tooltip.NineSlice.SetBorderColor, tooltip.NineSlice, 1, 1, 1, 1)
    elseif tooltip.SetBackdropBorderColor then
        pcall(tooltip.SetBackdropBorderColor, tooltip, 1, 1, 1, 1)
    end
end

local function FormatScoreValue(verdict, worn, colorHex)
    local mode = ns.options.tooltipMode or "VALUES_AND_UPGRADES"
    local baseStr = ns.Format(verdict.score)
    local capSuffix = verdict.anyCapped and (" |cffffaa40" .. L["[Cap]"] .. "|r") or ""
    local setSuffix = (not worn and verdict.setNote and verdict.setNote ~= "") and (" " .. verdict.setNote) or ""

    if ns.options.showCurrentValues and verdict.currentScore and math.abs(verdict.currentScore - verdict.score) >= 0.05 then
        baseStr = ("%s %s / %s %s"):format(L["Base:"], baseStr, L["Current:"], ns.Format(verdict.currentScore))
    end

    if mode == "VALUES_ONLY" then
        if verdict.score == 0 and (not verdict.currentScore or verdict.currentScore == 0) then
            return nil
        end
        return baseStr .. capSuffix .. setSuffix
    end

    if verdict.upgrade and not worn then
        local gain = ns.Upgrades.FormatGain(verdict, true)
        local gainMsg = (verdict.gain and L["%s upgrade"] or L["upgrade - %s"]):format(gain)
        if verdict.partner then
            gainMsg = L["%s with %s"]:format(gainMsg, verdict.partner)
        end
        if verdict.replaceNote and verdict.replaceNote ~= "" then
            gainMsg = gainMsg .. " " .. verdict.replaceNote
        end
        if mode == "UPGRADES_ONLY" then
            return ("%s%s|r%s%s"):format(colorHex, gainMsg, capSuffix, setSuffix)
        end
        return ("%s  %s%s|r%s%s"):format(baseStr, colorHex, gainMsg, capSuffix, setSuffix)
    end

    if mode == "VALUES_AND_UPGRADES" and (verdict.score ~= 0 or worn) then
        return baseStr .. capSuffix .. setSuffix
    end

    if mode == "UPGRADES_ONLY" and worn and verdict.score ~= 0 then
        return baseStr .. capSuffix
    end

    return nil
end

local function AddScoreLines(tooltip, link, worn, wornSlot)
    if addedTooltips[tooltip] then
        return false
    end
    local tracked = ns.Scales:GetTracked()
    if #tracked == 0 then
        return false
    end

    local verdicts = {}
    for i, scale in ipairs(tracked) do
        local v = ns.Upgrades:Check(link, scale, wornSlot)
        if v == nil then
            return nil
        elseif v == false then
            return false
        end
        verdicts[i] = v
    end

    local mode = ns.options.tooltipMode or "VALUES_AND_UPGRADES"
    local linesToAdd = {}
    local anyUpgrade = false
    for i, scale in ipairs(tracked) do
        local v = verdicts[i]
        local hex = ns.Scales.ColorCode(scale.colorHex)
        local valueText = FormatScoreValue(v, worn, hex)
        if valueText then
            if v.upgrade and not worn then
                anyUpgrade = true
            end
            linesToAdd[#linesToAdd + 1] = {
                left = hex .. scale.name .. "|r",
                right = valueText,
                swapNote = (v.upgrade and not worn and mode ~= "VALUES_ONLY" and v.swapNote and v.swapNote ~= "")
                    and (hex .. v.swapNote .. "|r") or nil,
            }
        end
    end

    if #linesToAdd == 0 then
        return false
    end

    if ns.options.blankLine then
        tooltip:AddLine(" ")
    end

    for _, line in ipairs(linesToAdd) do
        if ns.options.alignRight then
            tooltip:AddDoubleLine(line.left, line.right, 1, 1, 1, 1, 1, 1)
            if line.swapNote then
                tooltip:AddDoubleLine("", line.swapNote, 1, 1, 1, 1, 1, 1)
            end
        else
            tooltip:AddLine(line.left .. ":  " .. line.right, 1, 1, 1, false)
            if line.swapNote then
                tooltip:AddLine("   " .. line.swapNote, 1, 1, 1, false)
            end
        end
    end

    addedTooltips[tooltip] = true
    if not worn and anyUpgrade then
        SetTooltipBorderGreen(tooltip, true)
    end
    return true
end

local function ExtractItemID(link, data)
    if type(link) == "string" then
        local idStr = link:match("item:(%d+)")
        if idStr then
            return tonumber(idStr)
        end
    end
    if type(data) == "table" then
        local id = ns.PlainNumber(data.id)
        if id and id > 0 then
            return id
        end
    end
    return nil
end

local function AddBiSItemLine(tooltip, itemID, scoreAdded)
    if not tooltip or not itemID or itemID <= 0 or addedBiSItemTooltips[tooltip] then
        return false
    end
    local idx = ns.char and ns.char.bisTooltipIndex
    local items = idx and idx.items
    local entry = items and items[itemID]
    if type(entry) ~= "table" or type(entry.profiles) ~= "table" or #entry.profiles == 0 then
        return false
    end
    if not scoreAdded and ns.options and ns.options.blankLine then
        tooltip:AddLine(" ")
    end
    local lbl = entry.isRecipe and L["BiS Recipe:"] or L["BiS Target:"]
    tooltip:AddLine("|cff00d1ff" .. lbl .. "|r " .. table.concat(entry.profiles, ", "), 0.90, 0.94, 0.98, true)
    addedBiSItemTooltips[tooltip] = true
    return true
end

local function IsEquippableItemID(itemID)
    if not itemID or itemID <= 0 or type(GetItemInfoInstant_Safe) ~= "function" then
        return false
    end
    local ok, _, _, _, equipLoc = pcall(GetItemInfoInstant_Safe, itemID)
    equipLoc = ok and ns.PlainText(equipLoc)
    return equipLoc ~= nil and equipLoc ~= "" and equipLoc ~= "INVTYPE_NON_EQUIP_IGNORE" and equipLoc ~= "INVTYPE_BAG" and equipLoc ~= "INVTYPE_QUIVER"
end

local function ReadLiveTooltipLines(tooltip, data)
    if type(data) == "table" and type(data.lines) == "table" and #data.lines > 0 then
        local out = {}
        for i = 1, #data.lines do
            local line = data.lines[i]
            local leftText = ns.PlainText(line.leftText)
            local rightText = ns.PlainText(line.rightText)
            if leftText and leftText:find("\n", 1, true) then
                local first = true
                for sub in (leftText:gsub("\r", "") .. "\n"):gmatch("([^\n]*)\n") do
                    if sub ~= "" or first then
                        out[#out + 1] = { left = sub, right = first and rightText or nil, red = false, colored = false }
                        first = false
                    end
                end
            else
                out[#out + 1] = { left = leftText, right = rightText, red = false, colored = false }
            end
        end
        return out
    end
    local tName = tooltip and tooltip.GetName and tooltip:GetName()
    local numLines = tooltip and tooltip.NumLines and ns.PlainNumber(tooltip:NumLines(), 0) or 0
    if not tName or numLines <= 0 then
        return nil
    end
    local out = {}
    for i = 1, numLines do
        local lfs = _G[tName .. "TextLeft" .. i]
        local rfs = _G[tName .. "TextRight" .. i]
        local lt = lfs and ns.PlainText(lfs:GetText())
        local rt = rfs and rfs:IsShown() and ns.PlainText(rfs:GetText()) or nil
        out[#out + 1] = { left = lt, right = rt, red = false, colored = false }
    end
    return #out > 0 and out or nil
end

local function ResolveRecipeCraftedTarget(tooltip, recipeLink, recipeID, data)
    if not recipeLink or not recipeID or recipeID <= 0 or type(GetItemInfoInstant_Safe) ~= "function" then
        return nil
    end
    local okI, _, _, _, _, _, classID, subclassID = pcall(GetItemInfoInstant_Safe, recipeLink)
    classID = okI and ns.PlainNumber(classID)
    subclassID = okI and ns.PlainNumber(subclassID)
    if classID ~= 9 or subclassID == 8 or subclassID == 0 then
        return nil
    end

    -- Tier 1: Direct lookup if PawnDynamic_Data is already loaded (never triggers LoadAddOn)
    local craftedID = nil
    local rec = ns.Data and ns.Data.Recipes and ns.Data.Recipes[recipeID]
    if type(rec) == "table" and rec.crafts and rec.crafts > 0 then
        craftedID = rec.crafts
    elseif ns.BiSPlanner and ns.BiSPlanner.recipeByID then
        local br = ns.BiSPlanner.recipeByID[recipeID]
        if type(br) == "table" and br.crafts and br.crafts > 0 then
            craftedID = br.crafts
        end
    end
    if craftedID and IsEquippableItemID(craftedID) then
        local name = nil
        if type(GetItemInfo_Safe) == "function" then
            local okN, n = pcall(GetItemInfo_Safe, craftedID)
            if okN then name = ns.PlainText(n) end
        end
        return { link = "item:" .. tostring(craftedID), itemID = craftedID, name = name }
    end

    -- Tier 2: GetItemSpell + C_TradeSkillUI.GetRecipeOutputItemData
    if type(GetItemSpell_Safe) == "function" and C_TradeSkillUI and type(C_TradeSkillUI.GetRecipeOutputItemData) == "function" then
        local okS, _, spellID = pcall(GetItemSpell_Safe, recipeID)
        spellID = okS and ns.PlainNumber(spellID)
        if spellID and spellID > 0 then
            local okO, output = pcall(C_TradeSkillUI.GetRecipeOutputItemData, spellID)
            if okO and type(output) == "table" then
                local outID = ns.PlainNumber(output.itemID)
                if outID and IsEquippableItemID(outID) then
                    local outLink = ns.PlainText(output.hyperlink) or ("item:" .. tostring(outID))
                    local name = nil
                    if type(GetItemInfo_Safe) == "function" then
                        local okN, n = pcall(GetItemInfo_Safe, outID)
                        if okN then name = ns.PlainText(n) end
                    end
                    return { link = outLink, itemID = outID, name = name }
                end
            end
        end
    end

    -- Tier 3: Embedded crafted item block in the recipe tooltip itself
    if ns.Parser and ns.Parser.ParseRecipeEmbeddedItem then
        local lines = ReadLiveTooltipLines(tooltip, data)
        if lines then
            local vInfo = ns.Parser:ParseRecipeEmbeddedItem(lines, recipeID)
            if vInfo then
                if vInfo.name and type(GetItemInfo_Safe) == "function" then
                    local okG, realName, realLink = pcall(GetItemInfo_Safe, vInfo.name)
                    realLink = okG and ns.PlainText(realLink)
                    local realID = realLink and ExtractItemID(realLink)
                    if realID and IsEquippableItemID(realID) then
                        return { link = realLink, itemID = realID, name = ns.PlainText(realName) or vInfo.name }
                    end
                end
                return { virtualInfo = vInfo, name = vInfo.name }
            end
        end
    end

    return nil
end

local function AddRecipeScoreLines(tooltip, recipeLink, recipeID, data)
    if addedTooltips[tooltip] or not recipeID then
        return false
    end
    local tracked = ns.Scales:GetTracked()
    if #tracked == 0 then
        return false
    end
    local target = ResolveRecipeCraftedTarget(tooltip, recipeLink, recipeID, data)
    if not target then
        return false
    end

    local verdicts = {}
    for i, scale in ipairs(tracked) do
        local v
        if target.link then
            v = ns.Upgrades:Check(target.link, scale)
        elseif target.virtualInfo and ns.Upgrades.CheckInfo then
            v = ns.Upgrades:CheckInfo(target.virtualInfo, scale)
        end
        if v == nil then
            if target.link and (recipeTries[recipeID] or 0) < MAX_TRIES then
                recipeTries[recipeID] = (recipeTries[recipeID] or 0) + 1
                local owner = tooltip.GetOwner and tooltip:GetOwner()
                ns.After(RETRY_DELAY, function()
                    if tooltip:IsShown() and (not tooltip.GetOwner or tooltip:GetOwner() == owner) then
                        if tooltip.SetHyperlink and recipeLink then
                            pcall(tooltip.SetHyperlink, tooltip, recipeLink)
                        end
                    end
                end)
            end
            return nil
        elseif v == false then
            return false
        end
        verdicts[i] = v
    end
    recipeTries[recipeID] = nil

    local mode = ns.options.tooltipMode or "VALUES_AND_UPGRADES"
    local linesToAdd = {}
    local anyUpgrade = false
    for i, scale in ipairs(tracked) do
        local v = verdicts[i]
        local hex = ns.Scales.ColorCode(scale.colorHex)
        local valueText = FormatScoreValue(v, false, hex)
        if valueText then
            if v.upgrade then
                anyUpgrade = true
            end
            linesToAdd[#linesToAdd + 1] = {
                left = hex .. scale.name .. "|r",
                right = valueText,
                swapNote = (v.upgrade and mode ~= "VALUES_ONLY" and v.swapNote and v.swapNote ~= "")
                    and (hex .. v.swapNote .. "|r") or nil,
            }
        end
    end

    if #linesToAdd == 0 then
        return false
    end

    if ns.options.blankLine then
        tooltip:AddLine(" ")
    end
    local hdr = "|cff00d1ff" .. L["Crafted item:"] .. "|r"
    if target.name and target.name ~= "" then
        hdr = hdr .. " |cffffffff" .. target.name .. "|r"
    end
    tooltip:AddLine(hdr, 0.90, 0.94, 0.98, true)

    for _, line in ipairs(linesToAdd) do
        if ns.options.alignRight then
            tooltip:AddDoubleLine(line.left, line.right, 1, 1, 1, 1, 1, 1)
            if line.swapNote then
                tooltip:AddDoubleLine("", line.swapNote, 1, 1, 1, 1, 1, 1)
            end
        else
            tooltip:AddLine(line.left .. ":  " .. line.right, 1, 1, 1, false)
            if line.swapNote then
                tooltip:AddLine("   " .. line.swapNote, 1, 1, 1, false)
            end
        end
    end

    addedTooltips[tooltip] = true
    if anyUpgrade then
        SetTooltipBorderGreen(tooltip, true)
    end
    return true
end

local function OnTooltipItem(tooltip, data)
    if not ns.ready or not ns.options then
        return
    end
    local name = tooltip and tooltip.GetName and tooltip:GetName()
    if not name or not WATCHED[name] then
        return
    end
    local link = DisplayedLink(tooltip, data)
    if not link then
        return
    end
    local itemID = ExtractItemID(link, data)
    local worn, wornSlot = ShowsWornItem(tooltip, link)
    local scoreAdded = AddScoreLines(tooltip, link, worn, wornSlot)
    local recipeAdded = false
    if scoreAdded == false and itemID then
        recipeAdded = AddRecipeScoreLines(tooltip, link, itemID, data) == true
    end
    AddBiSItemLine(tooltip, itemID, scoreAdded == true or recipeAdded)
end

local function OnTooltipUnit(tooltip, data)
    if not ns.ready or not tooltip or addedUnitTooltips[tooltip] then
        return
    end
    local tName = tooltip.GetName and tooltip:GetName()
    if tName and not WATCHED[tName] then
        return
    end
    local idx = ns.char and ns.char.bisTooltipIndex
    local npcs = idx and idx.npcs
    if type(npcs) ~= "table" then
        return
    end

    local guid = type(data) == "table" and ns.PlainText(data.guid) or nil
    if not guid and tooltip.GetUnit then
        local okU, _, unit = pcall(tooltip.GetUnit, tooltip)
        if okU and unit and type(_G.UnitGUID) == "function" then
            local okG, rawGuid = pcall(_G.UnitGUID, unit)
            if okG then
                guid = ns.PlainText(rawGuid)
            end
        end
    end
    if not guid then
        return
    end

    local unitType, npcIdStr = guid:match("^([^-]+)%-[^-]+%-[^-]+%-[^-]+%-[^-]+%-(%d+)")
    if (unitType ~= "Creature" and unitType ~= "Vehicle") or not npcIdStr then
        return
    end
    local npcID = tonumber(npcIdStr)
    local entries = npcID and npcs[npcID]
    if type(entries) ~= "table" or #entries == 0 then
        return
    end

    if ns.options and ns.options.blankLine then
        tooltip:AddLine(" ")
    end
    local gfn = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
    for _, e in ipairs(entries) do
        if type(e) == "table" then
            local displayName = nil
            if e.itemID and type(gfn) == "function" then
                local ok, n = pcall(gfn, e.itemID)
                if ok then
                    displayName = ns.PlainText(n)
                end
            end
            displayName = displayName or e.itemName or ("Item #" .. tostring(e.itemID or 0))
            tooltip:AddLine(("|cff00d1ff" .. L["BiS Drop (%s):"] .. "|r %s"):format(e.profile or "", displayName), 0.90, 0.94, 0.98, true)
        end
    end
    addedUnitTooltips[tooltip] = true
end

------------------------------------------------------------------------
-- Trainer & DialogueUI Tooltips
------------------------------------------------------------------------

local function TryCall(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, res = pcall(fn, ...)
    return ok and res or nil
end

local function ExtractItemLink(val)
    val = ns.PlainText(val)
    return val and val:find("item:", 1, true) and val or nil
end

function Tooltip.TrainerItemLink(index)
    index = ns.PlainNumber(index)
    if not index or index < 1 then
        return nil
    end
    local link = ExtractItemLink(TryCall(_G.GetTrainerServiceItemLink, index))
    if link then
        return link
    end
    local data = C_TooltipInfo and TryCall(C_TooltipInfo.GetTrainerService, index)
    if type(data) ~= "table" then
        return nil
    end
    link = ExtractItemLink(data.hyperlink)
    local id = ns.PlainNumber(data.id)
    if link or not id then
        return link
    end
    if Enum and Enum.TooltipDataType and ns.Plain(data.type) == Enum.TooltipDataType.Item then
        return "item:" .. id
    end
    local output = C_TradeSkillUI and TryCall(C_TradeSkillUI.GetRecipeOutputItemData, id)
    if type(output) ~= "table" then
        return nil
    end
    link = ExtractItemLink(output.hyperlink)
    local itemID = ns.PlainNumber(output.itemID)
    if not link and itemID and itemID > 0 then
        link = "item:" .. itemID
    end
    return link
end

local function OnTrainerService(tooltip, index)
    if not ns.ready or addedTooltips[tooltip] then
        return
    end
    local link = Tooltip.TrainerItemLink(index)
    if not link then
        return
    end
    local res = AddScoreLines(tooltip, link, false)
    if res then
        trainerTries[index] = nil
        if tooltip:IsShown() then
            tooltip:Show()
        end
    elseif res == nil and (trainerTries[index] or 0) < MAX_TRIES then
        trainerTries[index] = (trainerTries[index] or 0) + 1
        local owner = tooltip.GetOwner and tooltip:GetOwner()
        ns.After(RETRY_DELAY, function()
            if tooltip:IsShown() and (not tooltip.GetOwner or tooltip:GetOwner() == owner) then
                tooltip:SetTrainerService(index)
            end
        end)
    end
end

local dialogueUIHooked = false

local function OnDialogueUIItem(tooltip, itemID, itemLink)
    if not ns.ready then
        return false
    end
    local link = ns.PlainText(itemLink)
    if not link then
        itemID = ns.PlainNumber(itemID)
        if itemID and itemID > 0 then
            link = "item:" .. itemID
        end
    end
    if not link then
        return false
    end
    local scoreAdded = AddScoreLines(tooltip, link, ns.Upgrades:IsWorn(link)) == true
    local resolvedID = ns.PlainNumber(itemID) or ExtractItemID(link)
    local bisAdded = AddBiSItemLine(tooltip, resolvedID, scoreAdded) == true
    return scoreAdded or bisAdded
end

local function HookDialogueUI()
    local api = _G.DialogueUIAPI
    if dialogueUIHooked or type(api) ~= "table" or type(api.AddItemTooltipProcessorExternal) ~= "function" then
        return
    end
    dialogueUIHooked = true
    local safeFn = ns.Safe(OnDialogueUIItem)
    api.AddItemTooltipProcessorExternal(function(...)
        return safeFn(...) == true
    end)
end

------------------------------------------------------------------------
-- Initialization & Status
------------------------------------------------------------------------

local hookMode = "unhooked"
local trainerHooked = false

function Tooltip:Status()
    return hookMode .. (trainerHooked and "+trainer" or "") .. (dialogueUIHooked and "+DialogueUI" or "")
end

function Tooltip:Init()
    local handler = ns.Safe(OnTooltipItem)
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, handler)
        if Enum.TooltipDataType.Unit then
            TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ns.Safe(OnTooltipUnit))
        elseif GameTooltip and GameTooltip.HookScript then
            GameTooltip:HookScript("OnTooltipSetUnit", ns.Safe(OnTooltipUnit))
        end
        hookMode = "TooltipDataProcessor"
    else
        for name in pairs(WATCHED) do
            local tt = _G[name]
            if tt and tt.HookScript then
                tt:HookScript("OnTooltipSetItem", handler)
                hookMode = "OnTooltipSetItem"
            end
        end
        if GameTooltip and GameTooltip.HookScript then
            GameTooltip:HookScript("OnTooltipSetUnit", ns.Safe(OnTooltipUnit))
        end
    end

    for name in pairs(WATCHED) do
        local tt = _G[name]
        if tt and tt.HookScript then
            tt:HookScript("OnTooltipCleared", function(self)
                addedTooltips[self] = nil
                addedBiSItemTooltips[self] = nil
                addedUnitTooltips[self] = nil
                ResetTooltipBorder(self)
            end)
        end
    end

    if GameTooltip and type(GameTooltip.SetTrainerService) == "function" then
        hooksecurefunc(GameTooltip, "SetTrainerService", ns.Safe(OnTrainerService))
        trainerHooked = true
    end

    HookDialogueUI()
    ns:RegisterEvent("ADDON_LOADED", function(addonName)
        if addonName == "DialogueUI" then
            HookDialogueUI()
        end
    end)
end
