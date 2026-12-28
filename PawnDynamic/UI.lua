-- PawnDynamic (MIT License)
-- Modern ElvUI-inspired Two-Column Window (pure Lua, no XML) with 8 tabs.

local _, ns = ...

local UI = ns:NewModule("UI")
local L = ns.L

local FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local WIN_W, WIN_H = 1180, 740
local LEFT_W = 215
local RIGHT_W = WIN_W - LEFT_W - 28
local ACCENT = { 0.00, 0.82, 1.00 }
local EMERALD = { 0.20, 1.00, 0.60 }
local CUSTOM_COLOR = { 1.00, 0.82, 0.10 }
local BORDER_IDLE = { 0.20, 0.22, 0.27 }
local BG_DARK = { 0.055, 0.058, 0.075, 0.96 }
local BG_PANEL = { 0.09, 0.095, 0.12, 0.95 }
local BG_WIDGET = { 0.13, 0.14, 0.175, 1.0 }

local ITEM_QUALITY_COLORS = _G.ITEM_QUALITY_COLORS

local function ReadableQualityRGB(q)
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

local function ReadableQualityHex(q)
    local r, g, b = ReadableQualityRGB(q)
    return ("|cff%02x%02x%02x"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

------------------------------------------------------------------------
-- Pure-Lua Flat UI Primitives (Zero XML Templates)
------------------------------------------------------------------------

local function CreateLabel(parent, size, r, g, b, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(FONT, size or 12, "")
    fs:SetTextColor(r or 0.90, g or 0.92, b or 0.95)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetJustifyV("MIDDLE")
    return fs
end

local function FitText(fs, maxWidth, baseSize)
    local sz = baseSize or 12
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
    frame._bg:SetColorTexture(r or BG_PANEL[1], g or BG_PANEL[2], b or BG_PANEL[3], a or 1)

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
    btn:SetSize(width, height or 24)
    StylePanel(btn, BG_WIDGET[1], BG_WIDGET[2], BG_WIDGET[3], 1)
    btn.text = CreateLabel(btn, 11, 0.92, 0.94, 0.98, "CENTER")
    btn.text:SetPoint("CENTER")
    btn.text:SetText(text or "")
    if text and text ~= "" then
        FitText(btn.text, width - 10, 11)
    end

    btn:SetScript("OnEnter", function(self)
        if not self._disabled then
            self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        end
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
        if not self._disabled and onClick then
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
            self.text:SetTextColor(self._disabled and 0.42 or 0.92, self._disabled and 0.44 or 0.94, self._disabled and 0.48 or 0.98)
        end
    end

    function btn:SetDisabledState(disabled)
        self._disabled = disabled and true or false
        if self._disabled then
            self.text:SetTextColor(0.42, 0.44, 0.48)
        elseif not self._selected then
            self.text:SetTextColor(0.92, 0.94, 0.98)
        end
    end

    return btn
end

local function CreateCheckButton(parent, width, labelText, onToggle)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width or 220, 20)

    local box = CreateFrame("Frame", nil, btn)
    box:SetSize(14, 14)
    box:SetPoint("LEFT", 0, 0)
    StylePanel(box, 0.08, 0.08, 0.11, 1)
    btn.box = box

    btn.mark = box:CreateTexture(nil, "OVERLAY")
    btn.mark:SetPoint("TOPLEFT", 3, -3)
    btn.mark:SetPoint("BOTTOMRIGHT", -3, 3)
    btn.mark:SetColorTexture(EMERALD[1], EMERALD[2], EMERALD[3], 1)

    btn.text = CreateLabel(btn, 11, 0.88, 0.90, 0.94)
    btn.text:SetPoint("LEFT", box, "RIGHT", 7, 0)
    btn.text:SetText(labelText or "")
    FitText(btn.text, (width or 220) - 24, 11)

    btn:SetScript("OnEnter", function(self)
        self.box:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
    end)
    btn:SetScript("OnLeave", function(self)
        self.box:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
    end)
    btn:SetScript("OnClick", function(self)
        if onToggle then
            ns.Call(onToggle, self)
        end
    end)

    function btn:SetCheckedState(checked)
        self.mark:SetShown(checked and true or false)
    end

    return btn
end

local function CreateEditBox(parent, width, height, justify, onCommit)
    local eb = CreateFrame("EditBox", nil, parent)
    eb:SetSize(width, height or 20)
    eb:SetFont(FONT, 11, "")
    eb:SetJustifyH(justify or "LEFT")
    eb:SetTextInsets(5, 5, 0, 0)
    eb:SetAutoFocus(false)
    eb:SetTextColor(0.95, 0.96, 0.98)
    StylePanel(eb, 0.07, 0.075, 0.095, 1)

    eb:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)
    eb:SetScript("OnEscapePressed", function(self)
        self._cancelled = true
        self:ClearFocus()
    end)
    eb:SetScript("OnEditFocusGained", function(self)
        self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        self:HighlightText()
    end)
    eb:SetScript("OnEditFocusLost", function(self)
        self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
        self:HighlightText(0, 0)
        if self._cancelled then
            self._cancelled = nil
            if self._onCancel then
                ns.Call(self._onCancel, self)
            end
        elseif onCommit then
            ns.Call(onCommit, self, self:GetText())
        end
    end)
    return eb
end

local function CreateScrollArea(parent, width, height)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(width, height)

    local sf = CreateFrame("ScrollFrame", nil, container)
    sf:SetPoint("TOPLEFT", 0, 0)
    sf:SetPoint("BOTTOMRIGHT", -10, 0)
    sf:EnableMouseWheel(true)
    if sf.SetClipsChildren then
        sf:SetClipsChildren(true)
    end

    local child = CreateFrame("Frame", nil, sf)
    child:SetWidth(width - 12)
    child:SetHeight(1)
    sf:SetScrollChild(child)

    local track = CreateFrame("Slider", nil, container)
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

    container.scrollFrame = sf
    container.content = child
    container.track = track
    container.UpdateBounds = UpdateBounds
    return container
end

------------------------------------------------------------------------
-- Modal Dialogs (Text Prompt, Import/Export Multi-Line, Color Picker, Template Picker)
------------------------------------------------------------------------

local modalBackdrop

local function EnsureModalHost()
    if modalBackdrop then
        return modalBackdrop
    end
    local f = CreateFrame("Frame", nil, UI.frame)
    f:SetAllPoints()
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetFrameLevel((UI.frame:GetFrameLevel() or 1) + 50)
    f:EnableMouse(true)
    local dim = f:CreateTexture(nil, "BACKGROUND")
    dim:SetAllPoints()
    dim:SetColorTexture(0, 0, 0, 0.65)

    local box = CreateFrame("Frame", nil, f)
    box:SetPoint("CENTER")
    box:SetSize(460, 180)
    StylePanel(box, 0.08, 0.085, 0.11, 0.99)
    box:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)

    f.box = box
    f.title = CreateLabel(box, 13, ACCENT[1], ACCENT[2], ACCENT[3])
    f.title:SetPoint("TOPLEFT", 14, -12)

    f.prompt = CreateLabel(box, 11, 0.88, 0.90, 0.94)
    f.prompt:SetPoint("TOPLEFT", 14, -36)
    f.prompt:SetWidth(432)
    f.prompt:SetWordWrap(true)

    f.singleInput = CreateEditBox(box, 432, 24, "LEFT")
    f.singleInput:SetPoint("TOPLEFT", 14, -68)

    f.multiScroll = CreateFrame("ScrollFrame", nil, box)
    f.multiScroll:SetPoint("TOPLEFT", 14, -60)
    f.multiScroll:SetSize(432, 130)
    StylePanel(f.multiScroll, 0.05, 0.055, 0.07, 1)

    f.multiInput = CreateFrame("EditBox", nil, f.multiScroll)
    f.multiInput:SetMultiLine(true)
    f.multiInput:SetAutoFocus(false)
    f.multiInput:SetFont(FONT, 11, "")
    f.multiInput:SetWidth(420)
    f.multiInput:SetTextColor(0.95, 0.96, 0.98)
    f.multiInput:SetScript("OnEscapePressed", function() f:Hide() end)
    f.multiScroll:SetScrollChild(f.multiInput)

    f.errorText = CreateLabel(box, 11, 1.0, 0.35, 0.35)
    f.errorText:SetPoint("BOTTOMLEFT", 14, 42)
    f.errorText:SetWidth(432)

    f.okBtn = CreateFlatButton(box, 95, 24, L["OK"], function()
        if f._onConfirm then
            local keep = f._onConfirm()
            if not keep then
                f:Hide()
            end
        else
            f:Hide()
        end
    end)
    f.okBtn:SetPoint("BOTTOMRIGHT", -116, 12)

    f.cancelBtn = CreateFlatButton(box, 95, 24, L["Cancel"], function()
        f:Hide()
    end)
    f.cancelBtn:SetPoint("BOTTOMRIGHT", -14, 12)

    f.dynamicWidgets = {}
    f:Hide()
    modalBackdrop = f
    return f
end

local function ClearModalExtras(m)
    for _, w in ipairs(m.dynamicWidgets) do
        w:Hide()
    end
    wipe(m.dynamicWidgets)
    m.errorText:SetText("")
    m.singleInput:SetScript("OnTextChanged", nil)
    m.okBtn:SetDisabledState(false)
end

function UI:ShowPrompt(titleText, promptText, initialValue, onConfirm, requiredWord)
    local m = EnsureModalHost()
    ClearModalExtras(m)
    m.box:SetSize(460, 155)
    m.title:SetText(titleText)
    m.prompt:SetText(promptText)
    m.multiScroll:Hide()
    m.singleInput:ClearAllPoints()
    m.singleInput:SetPoint("TOPLEFT", 14, -68)
    m.singleInput:SetWidth(432)
    m.singleInput:Show()
    m.singleInput:SetText(initialValue or "")
    m.okBtn:Show()
    m.okBtn.text:SetText(L["OK"])
    m.cancelBtn.text:SetText(L["Cancel"])
    if requiredWord and requiredWord ~= "" then
        local targetWord = ns.Lower(ns.Trim(requiredWord))
        local function UpdateConfirmState()
            local current = ns.Lower(ns.Trim(m.singleInput:GetText() or ""))
            m.okBtn:SetDisabledState(current ~= targetWord)
        end
        m.singleInput:SetScript("OnTextChanged", UpdateConfirmState)
        UpdateConfirmState()
    end
    m._onConfirm = function()
        if m.okBtn._disabled then
            return true
        end
        local ok, err = onConfirm(m.singleInput:GetText())
        if ok == false then
            m.errorText:SetText(err or "Invalid input")
            return true
        end
        return false
    end
    m.singleInput:SetScript("OnEnterPressed", function()
        if not m.okBtn._disabled then
            m.okBtn:Click()
        end
    end)
    m:Show()
    m.singleInput:SetFocus()
end

local EQUIP_LOC_FALLBACK = {
    INVTYPE_HEAD = "Head",
    INVTYPE_NECK = "Neck",
    INVTYPE_SHOULDER = "Shoulder",
    INVTYPE_CLOAK = "Back",
    INVTYPE_CHEST = "Chest",
    INVTYPE_ROBE = "Chest",
    INVTYPE_WRIST = "Wrist",
    INVTYPE_HAND = "Hands",
    INVTYPE_WAIST = "Waist",
    INVTYPE_LEGS = "Legs",
    INVTYPE_FEET = "Feet",
    INVTYPE_FINGER = "Finger 1",
    INVTYPE_TRINKET = "Trinket 1",
    INVTYPE_WEAPON = "Main Hand",
    INVTYPE_WEAPONMAINHAND = "Main Hand",
    INVTYPE_2HWEAPON = "Weapon (2H)",
    INVTYPE_WEAPONOFFHAND = "Off Hand",
    INVTYPE_HOLDABLE = "Off Hand",
    INVTYPE_SHIELD = "Shield",
    INVTYPE_RANGED = "Ranged / Relic",
    INVTYPE_RANGEDRIGHT = "Ranged / Relic",
    INVTYPE_THROWN = "Ranged / Relic",
    INVTYPE_RELIC = "Ranged / Relic",
}

local function GetLocalizedEquipLoc(equipLoc)
    if not equipLoc or equipLoc == "" then
        return ""
    end
    local gStr = ns.PlainText(_G[equipLoc])
    if gStr and gStr ~= "" then
        return gStr
    end
    local key = EQUIP_LOC_FALLBACK[equipLoc]
    if key and L[key] then
        return L[key]
    end
    return tostring(equipLoc)
end

function UI:ShowItemPicker(sideKey, fromBags)
    local m = EnsureModalHost()
    ClearModalExtras(m)
    local list = {}
    local seen = {}

    if fromBags then
        if C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo then
            for bag = 0, NUM_BAG_SLOTS or 4 do
                for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
                    local item = C_Container.GetContainerItemInfo(bag, slot)
                    local lnk = item and ns.PlainText(item.hyperlink)
                    local info = lnk and ns.Parser:Get(lnk)
                    if info and not seen[info.fullItemString] then
                        seen[info.fullItemString] = true
                        list[#list + 1] = info
                    end
                end
            end
        end
    else
        for slot = 1, 18 do
            local lnk = ns.PlainText(GetInventoryItemLink("player", slot))
            local info = lnk and ns.Parser:Get(lnk)
            if info then
                list[#list + 1] = info
            end
        end
    end

    m.box:SetSize(520, 360)
    m.title:SetText(fromBags and L["Pick from bags"] or L["Pick from equipped"])
    m.prompt:SetText(#list > 0 and (fromBags and L["Pick from bags"] or L["Pick from equipped"]) or L["Empty slot"])
    m.singleInput:Hide()
    m.multiScroll:Hide()
    m.okBtn:Hide()
    m.cancelBtn.text:SetText(L["Close"])
    m._onConfirm = nil

    local scroll = CreateScrollArea(m.box, 492, 245)
    scroll:SetPoint("TOPLEFT", 14, -56)
    StylePanel(scroll, 0.055, 0.06, 0.08, 1)
    m.dynamicWidgets[#m.dynamicWidgets + 1] = scroll

    local y = -4
    for _, info in ipairs(list) do
        local hex = ReadableQualityHex(info.quality)
        local btn = CreateFlatButton(scroll.content, 470, 22, hex .. info.name .. "|r  |cff8892a0(" .. GetLocalizedEquipLoc(info.equipLoc) .. ")|r", function()
            ns.char[sideKey] = info.link
            m:Hide()
            UI:Refresh()
        end)
        btn:SetPoint("TOPLEFT", 4, y)
        btn.text:SetJustifyH("LEFT")
        btn.text:ClearAllPoints()
        btn.text:SetPoint("LEFT", 8, 0)
        y = y - 24
    end
    scroll.content:SetHeight(math.max(235, -y + 6))
    scroll:UpdateBounds()
    m:Show()
end

function UI:ShowMultiLineDialog(titleText, promptText, initialText, readOnly, onConfirm)
    local m = EnsureModalHost()
    ClearModalExtras(m)
    m.box:SetSize(520, 260)
    m.title:SetText(titleText)
    m.prompt:SetText(promptText)
    m.singleInput:Hide()
    m.multiScroll:SetSize(492, 136)
    m.multiInput:SetWidth(480)
    m.multiScroll:Show()
    m.multiInput:SetText(initialText or "")
    if readOnly then
        m.okBtn:Hide()
        m.cancelBtn.text:SetText(L["Close"])
        m._onConfirm = nil
    else
        m.okBtn:Show()
        m.okBtn.text:SetText(L["Import"])
        m.cancelBtn.text:SetText(L["Cancel"])
        m._onConfirm = function()
            local ok, err = onConfirm(m.multiInput:GetText())
            if ok == false then
                m.errorText:SetText(err or "Import failed")
                return true
            end
            return false
        end
    end
    m:Show()
    m.multiInput:SetFocus()
    if readOnly then
        m.multiInput:HighlightText()
    end
end

function UI:ShowConfirm(titleText, promptText, confirmLabel, onConfirm)
    local m = EnsureModalHost()
    ClearModalExtras(m)
    m.box:SetSize(460, 145)
    m.title:SetText(titleText)
    m.prompt:SetText(promptText)
    m.singleInput:Hide()
    m.multiScroll:Hide()
    m.okBtn:Show()
    m.okBtn.text:SetText(confirmLabel or L["OK"])
    m.cancelBtn.text:SetText(L["Cancel"])
    m._onConfirm = function()
        if onConfirm then
            local ok, err = onConfirm()
            if ok == false then
                m.errorText:SetText(err or "Action failed")
                return true
            end
        end
        return false
    end
    m:Show()
end

function UI:ShowColorDialog(scale)
    local m = EnsureModalHost()
    ClearModalExtras(m)
    m.box:SetSize(340, 185)
    m.title:SetText(L["Change color"])
    m.prompt:SetText(scale.name)
    m.singleInput:Hide()
    m.multiScroll:Hide()
    m.okBtn:Hide()
    m.cancelBtn.text:SetText(L["Close"])
    m._onConfirm = nil

    for idx, c in ipairs(ns.Scales.COLOR_PALETTE) do
        local col = (idx - 1) % 6
        local row = math.floor((idx - 1) / 6)
        local sw = CreateFlatButton(m.box, 44, 30, "", function()
            ns.Scales:SetProperty(scale.id, "colorHex", c.hex)
            ns:Changed(false)
            m:Hide()
            UI:Refresh()
        end)
        sw:SetPoint("TOPLEFT", 24 + col * 50, -64 - row * 38)
        local fill = sw:CreateTexture(nil, "ARTWORK")
        fill:SetPoint("TOPLEFT", 4, -4)
        fill:SetPoint("BOTTOMRIGHT", -4, 4)
        fill:SetColorTexture(c.r, c.g, c.b, 1)
        if scale.colorHex == c.hex then
            sw:SetBorderColor(1, 1, 1, 1)
        end
        m.dynamicWidgets[#m.dynamicWidgets + 1] = sw
    end
    m:Show()
end

function UI:ShowTemplateDialog()
    local m = EnsureModalHost()
    ClearModalExtras(m)
    local catalog = ns.Scales:GetStarterCatalog()
    local chosen = catalog[1]

    m.box:SetSize(520, 360)
    m.title:SetText(L["From template"])
    m.prompt:SetText(L["Choose class & template:"])
    m.multiScroll:Hide()
    m.singleInput:Show()
    m.singleInput:SetText(chosen and (chosen.name .. " Copy") or "New Profile")
    m.singleInput:ClearAllPoints()
    m.singleInput:SetPoint("TOPLEFT", 14, -56)
    m.singleInput:SetWidth(492)

    local scroll = CreateScrollArea(m.box, 492, 200)
    scroll:SetPoint("TOPLEFT", 14, -90)
    StylePanel(scroll, 0.055, 0.06, 0.08, 1)
    m.dynamicWidgets[#m.dynamicWidgets + 1] = scroll

    local buttons = {}
    local y = -4
    for _, tpl in ipairs(catalog) do
        local btn = CreateFlatButton(scroll.content, 470, 22, ("%s - %s"):format(tpl.class, tpl.name), function(self)
            chosen = tpl
            for _, b in ipairs(buttons) do
                b:SetSelected(b == self)
            end
            m.singleInput:SetText(tpl.name .. " Custom")
        end)
        btn:SetPoint("TOPLEFT", 4, y)
        btn.text:SetJustifyH("LEFT")
        btn.text:ClearAllPoints()
        btn.text:SetPoint("LEFT", 8, 0)
        if tpl == chosen then
            btn:SetSelected(true)
        end
        buttons[#buttons + 1] = btn
        y = y - 24
    end
    scroll.content:SetHeight(math.max(190, -y + 6))
    scroll:UpdateBounds()

    m.okBtn:Show()
    m.okBtn.text:SetText(L["Create"])
    m.cancelBtn.text:SetText(L["Cancel"])
    m._onConfirm = function()
        if not chosen then
            return true
        end
        local s, err = ns.Scales:CreateFromTemplate(m.singleInput:GetText(), chosen.id)
        if not s then
            m.errorText:SetText(err or "Invalid name")
            return true
        end
        UI:Refresh()
        return false
    end
    m:Show()
end

------------------------------------------------------------------------
-- Stat-Prio-Generator Dialog
------------------------------------------------------------------------

local prioModal

function UI:ShowPrioGeneratorDialog(opts)
    if not ns.PrioGenerator then
        return
    end
    local PG = ns.PrioGenerator
    local selectedScale = (opts and opts.scale) or (ns.Scales and ns.Scales:GetSelected())
    local curClass, curRole, curPrioList = PG:ResolveInitialContext(selectedScale, opts and opts.mode)

    if not prioModal then
        local f = CreateFrame("Frame", nil, UI.frame)
        f:SetAllPoints()
        f:SetFrameLevel(UI.frame:GetFrameLevel() + 35)
        f:EnableMouse(true)

        local dim = f:CreateTexture(nil, "BACKGROUND")
        dim:SetAllPoints()
        dim:SetColorTexture(0, 0, 0, 0.68)

        local box = CreateFrame("Frame", nil, f)
        box:SetPoint("CENTER")
        box:SetSize(868, 566)
        StylePanel(box, 0.075, 0.08, 0.105, 0.99)
        box:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)

        local title = CreateLabel(box, 14, ACCENT[1], ACCENT[2], ACCENT[3])
        title:SetPoint("TOPLEFT", 16, -12)
        title:SetText(L["Stat Prio Generator"])

        local xBtn = CreateFlatButton(box, 24, 22, "X", function()
            f:Hide()
        end)
        xBtn:SetPoint("TOPRIGHT", -12, -10)

        local nameLbl = CreateLabel(box, 11, 0.88, 0.90, 0.94)
        nameLbl:SetPoint("TOPLEFT", 16, -42)
        nameLbl:SetText(L["Profile name:"])

        local nameBox = CreateEditBox(box, 230, 22, "LEFT")
        nameBox:SetPoint("LEFT", nameLbl, "RIGHT", 8, 0)

        local roleLbl = CreateLabel(box, 11, 0.88, 0.90, 0.94)
        roleLbl:SetPoint("TOPLEFT", 16, -74)
        roleLbl:SetText(L["Role:"])

        local roleBtns = {}
        for i = 1, 5 do
            local rb = CreateFlatButton(box, 110, 22, "", nil)
            rb:SetPoint("TOPLEFT", 72 + (i - 1) * 116, -70)
            rb:Hide()
            roleBtns[i] = rb
        end

        local resetBtn = CreateFlatButton(box, 185, 22, L["Load default prio"], nil)
        resetBtn:SetPoint("TOPRIGHT", -16, -70)
        FitText(resetBtn.text, 175, 11)

        -- Left Column: Available Stats
        local availHdr = CreateLabel(box, 12, ACCENT[1], ACCENT[2], ACCENT[3])
        availHdr:SetPoint("TOPLEFT", 16, -100)
        availHdr:SetText(L["Available stats"])

        local allClassStatsChk = CreateCheckButton(box, 256, L["Show all class stats"], nil)
        allClassStatsChk:SetPoint("TOPLEFT", 16, -118)

        local availScroll = CreateScrollArea(box, 256, 368)
        availScroll:SetPoint("TOPLEFT", 16, -140)
        StylePanel(availScroll, 0.055, 0.06, 0.08, 1)

        -- Middle Column: Priority List (Drag-and-Drop)
        local prioHdr = CreateLabel(box, 12, EMERALD[1], EMERALD[2], EMERALD[3])
        prioHdr:SetPoint("TOPLEFT", 284, -104)
        prioHdr:SetText(L["Your priority (1 = highest)"])

        local prioScroll = CreateScrollArea(box, 294, 384)
        prioScroll:SetPoint("TOPLEFT", 284, -124)
        StylePanel(prioScroll, 0.055, 0.06, 0.08, 1)

        local prioEmptyLbl = CreateLabel(prioScroll, 11, 0.54, 0.58, 0.66, "CENTER")
        prioEmptyLbl:SetPoint("CENTER", prioScroll, "CENTER", -4, 0)
        prioEmptyLbl:SetWidth(248)
        prioEmptyLbl:SetWordWrap(true)
        prioEmptyLbl:SetText(L["Click + on the left to add stats."])
        prioEmptyLbl:Hide()

        -- Insertion indicator bar inside prioScroll.content
        local dropIndicator = CreateFrame("Frame", nil, prioScroll.content)
        dropIndicator:SetSize(274, 6)
        dropIndicator:SetFrameLevel(prioScroll.content:GetFrameLevel() + 15)
        dropIndicator:EnableMouse(false)
        local dropLine = dropIndicator:CreateTexture(nil, "OVERLAY")
        dropLine:SetPoint("LEFT", 2, 0)
        dropLine:SetPoint("RIGHT", -2, 0)
        dropLine:SetHeight(2)
        dropLine:SetColorTexture(EMERALD[1], EMERALD[2], EMERALD[3], 1)
        local dropCapL = dropIndicator:CreateTexture(nil, "OVERLAY")
        dropCapL:SetPoint("LEFT", 0, 0)
        dropCapL:SetSize(4, 6)
        dropCapL:SetColorTexture(EMERALD[1], EMERALD[2], EMERALD[3], 1)
        local dropCapR = dropIndicator:CreateTexture(nil, "OVERLAY")
        dropCapR:SetPoint("RIGHT", 0, 0)
        dropCapR:SetSize(4, 6)
        dropCapR:SetColorTexture(EMERALD[1], EMERALD[2], EMERALD[3], 1)
        dropIndicator:Hide()

        -- Floating ghost row while dragging
        local dragGhost = CreateFrame("Frame", nil, f)
        dragGhost:SetSize(274, 24)
        dragGhost:SetFrameLevel(box:GetFrameLevel() + 25)
        dragGhost:EnableMouse(false)
        StylePanel(dragGhost, 0.11, 0.18, 0.25, 0.96)
        dragGhost:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        for g = 1, 3 do
            local bar = dragGhost:CreateTexture(nil, "OVERLAY")
            bar:SetSize(10, 1)
            bar:SetPoint("LEFT", 7, 4 - (g - 1) * 4)
            bar:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 0.95)
        end
        dragGhost.rankLbl = CreateLabel(dragGhost, 11, EMERALD[1], EMERALD[2], EMERALD[3], "RIGHT")
        dragGhost.rankLbl:SetPoint("LEFT", 20, 0)
        dragGhost.rankLbl:SetWidth(22)
        dragGhost.lbl = CreateLabel(dragGhost, 11, 1.0, 1.0, 1.0)
        dragGhost.lbl:SetPoint("LEFT", 46, 0)
        dragGhost.lbl:SetWidth(218)
        dragGhost:Hide()

        -- Right Column: Calculated Weights Preview
        local prevHdr = CreateLabel(box, 12, ACCENT[1], ACCENT[2], ACCENT[3])
        prevHdr:SetPoint("TOPLEFT", 590, -104)
        prevHdr:SetText(L["Calculated weights preview"])

        local prevScroll = CreateScrollArea(box, 262, 384)
        prevScroll:SetPoint("TOPLEFT", 590, -124)
        StylePanel(prevScroll, 0.055, 0.06, 0.08, 1)

        local errLbl = CreateLabel(box, 11, 1.0, 0.35, 0.35)
        errLbl:SetPoint("BOTTOMLEFT", 16, 44)
        errLbl:SetWidth(520)

        local createBtn = CreateFlatButton(box, 200, 26, L["Create as new profile"], nil)
        createBtn:SetPoint("BOTTOMLEFT", 16, 12)
        FitText(createBtn.text, 190, 11)

        local applyBtn = CreateFlatButton(box, 220, 26, L["Apply to current profile"], nil)
        applyBtn:SetPoint("LEFT", createBtn, "RIGHT", 10, 0)
        FitText(applyBtn.text, 210, 11)

        local cancelBtn = CreateFlatButton(box, 110, 26, L["Cancel"], function()
            f:Hide()
        end)
        cancelBtn:SetPoint("BOTTOMRIGHT", -16, 12)

        f:SetScript("OnHide", function(self)
            if self._cancelDrag then
                self._cancelDrag()
            end
            if GameTooltip and GameTooltip:IsOwned(self) then
                GameTooltip:Hide()
            end
        end)

        f.box = box
        f.nameBox = nameBox
        f.roleBtns = roleBtns
        f.resetBtn = resetBtn
        f.allClassStatsChk = allClassStatsChk
        f.availScroll = availScroll
        f.prioScroll = prioScroll
        f.prioEmptyLbl = prioEmptyLbl
        f.dropIndicator = dropIndicator
        f.dragGhost = dragGhost
        f.prevScroll = prevScroll
        f.errLbl = errLbl
        f.createBtn = createBtn
        f.applyBtn = applyBtn
        f.availPool = {}
        f.prioPool = {}
        f.prevPool = {}
        f:Hide()
        prioModal = f
    end

    local f = prioModal
    f.errLbl:SetText("")
    local showAllClassStats = false

    local function DefaultProfileName(cls, role)
        local rLbl = L[PG.ROLE_LABELS[role] or "Custom scale"]
        return rLbl .. " Prio"
    end
    local lastDefaultName = DefaultProfileName(curClass, curRole)
    f.nameBox:SetText(lastDefaultName)

    local RefreshDialog

    local function SetGripColor(row, r, g, b, a)
        if row and row.gripBars then
            for i = 1, #row.gripBars do
                row.gripBars[i]:SetColorTexture(r, g, b, a or 1)
            end
        end
    end

    local function FinishDrag(commit)
        local drag = f._drag
        f._drag = nil
        f:SetScript("OnUpdate", nil)
        f.dragGhost:Hide()
        f.dropIndicator:Hide()
        for i = 1, #f.prioPool do
            local r = f.prioPool[i]
            if r then
                r:SetAlpha(1)
                r:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
                SetGripColor(r, 0.48, 0.54, 0.62, 0.9)
            end
        end
        if commit and drag and drag.index and drag.insertPos then
            local srcIdx = drag.index
            local ins = drag.insertPos
            local count = #curPrioList
            if srcIdx >= 1 and srcIdx <= count and ins ~= srcIdx and ins ~= srcIdx + 1 then
                local moved = table.remove(curPrioList, srcIdx)
                local dest = ins > srcIdx and (ins - 1) or ins
                if dest < 1 then
                    dest = 1
                elseif dest > #curPrioList + 1 then
                    dest = #curPrioList + 1
                end
                table.insert(curPrioList, dest, moved)
                f.errLbl:SetText("")
                if RefreshDialog then
                    RefreshDialog()
                end
            end
        end
    end

    f._cancelDrag = function()
        FinishDrag(false)
    end

    local function UpdateDrag(elapsed)
        local drag = f._drag
        if not drag or not f:IsShown() then
            FinishDrag(false)
            return
        end
        if type(IsMouseButtonDown) == "function" then
            local ok, down = pcall(IsMouseButtonDown, "LeftButton")
            if ok and not ns.Plain(down) then
                FinishDrag(true)
                return
            end
        end

        local cx, cy = GetCursorPosition()
        cx = ns.PlainNumber(cx, 0)
        cy = ns.PlainNumber(cy, 0)

        local modalScale = ns.PlainNumber(f:GetEffectiveScale(), 1)
        if modalScale <= 0 then
            modalScale = 1
        end
        local fLeft = ns.PlainNumber(f:GetLeft(), 0)
        local fBottom = ns.PlainNumber(f:GetBottom(), 0)
        f.dragGhost:ClearAllPoints()
        f.dragGhost:SetPoint("CENTER", f, "BOTTOMLEFT", (cx / modalScale) - fLeft, (cy / modalScale) - fBottom)

        local sf = f.prioScroll.scrollFrame
        local sfScale = ns.PlainNumber(sf:GetEffectiveScale(), 1)
        if sfScale <= 0 then
            sfScale = 1
        end
        local cursorY = cy / sfScale
        local sfTop = ns.PlainNumber(sf:GetTop(), 0)
        local sfBottom = ns.PlainNumber(sf:GetBottom(), 0)

        local _, maxScroll = f.prioScroll.track:GetMinMaxValues()
        maxScroll = ns.PlainNumber(maxScroll, 0)
        if maxScroll > 0 and elapsed and elapsed > 0 then
            local curScroll = ns.PlainNumber(sf:GetVerticalScroll(), 0)
            local edgeZone = 26
            local speed = 220
            local nextScroll = curScroll
            if cursorY > sfTop - edgeZone then
                local factor = math.min(2.0, math.max(0.35, (cursorY - (sfTop - edgeZone)) / edgeZone))
                nextScroll = math.max(0, curScroll - elapsed * speed * factor)
            elseif cursorY < sfBottom + edgeZone then
                local factor = math.min(2.0, math.max(0.35, ((sfBottom + edgeZone) - cursorY) / edgeZone))
                nextScroll = math.min(maxScroll, curScroll + elapsed * speed * factor)
            end
            if math.abs(nextScroll - curScroll) > 0.01 then
                sf:SetVerticalScroll(nextScroll)
                f.prioScroll.track:SetValue(nextScroll)
            end
        end

        local curScroll = ns.PlainNumber(sf:GetVerticalScroll(), 0)
        local offsetY = (sfTop - cursorY) + curScroll
        local count = #curPrioList
        local insertPos = math.floor((offsetY - 4 + 13) / 26) + 1
        if insertPos < 1 then
            insertPos = 1
        elseif insertPos > count + 1 then
            insertPos = count + 1
        end
        drag.insertPos = insertPos

        local lineY = -(insertPos - 1) * 26
        f.dropIndicator:ClearAllPoints()
        f.dropIndicator:SetPoint("TOPLEFT", f.prioScroll.content, "TOPLEFT", 4, lineY)
        f.dropIndicator:Show()
    end

    local function StartDrag(idx)
        local sk = curPrioList[idx]
        if not sk or #curPrioList <= 1 then
            return
        end
        if GameTooltip then
            GameTooltip:Hide()
        end
        f._drag = {
            index = idx,
            insertPos = idx,
            statKey = sk,
        }
        local srcRow = f.prioPool[idx]
        if srcRow then
            srcRow:SetAlpha(0.35)
            srcRow:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 0.85)
        end
        f.dragGhost.rankLbl:SetText(idx .. ".")
        f.dragGhost.lbl:SetText((ns.Parser and ns.Parser.statLabels[sk]) or sk)
        FitText(f.dragGhost.lbl, 214, 11)
        f.dragGhost:Show()
        f:SetScript("OnUpdate", function(_, elapsed)
            ns.Call(UpdateDrag, elapsed)
        end)
        UpdateDrag(0)
    end

    RefreshDialog = function()
        if f._drag then
            FinishDrag(false)
        end

        -- 1. Role buttons
        local validRoles = PG:GetValidRolesForClass(curClass)
        for i, rb in ipairs(f.roleBtns) do
            local r = validRoles[i]
            if r then
                rb:Show()
                rb.text:SetText(L[PG.ROLE_LABELS[r] or r])
                FitText(rb.text, 102, 11)
                rb:SetSelected(curRole == r, EMERALD)
                rb:SetScript("OnClick", function()
                    if curRole == r then
                        return
                    end
                    local prevDefault = lastDefaultName
                    curRole = r
                    if #curPrioList > 0 then
                        curPrioList = PG:FilterPrioList(curClass, curRole, curPrioList, showAllClassStats)
                    end
                    local newDefault = DefaultProfileName(curClass, curRole)
                    local curText = ns.Trim(f.nameBox:GetText() or "")
                    if curText == "" or curText == prevDefault then
                        f.nameBox:SetText(newDefault)
                    end
                    lastDefaultName = newDefault
                    f.errLbl:SetText("")
                    RefreshDialog()
                end)
            else
                rb:Hide()
            end
        end

        -- 2. Left Column: Available Stats (exclude already chosen)
        if f.allClassStatsChk then
            f.allClassStatsChk:SetCheckedState(showAllClassStats)
        end
        local chosenSet = {}
        for _, sk in ipairs(curPrioList) do
            chosenSet[sk] = true
        end
        local availAll = PG:GetAvailableStats(curClass, curRole, showAllClassStats)
        local availFiltered = {}
        for _, sk in ipairs(availAll) do
            if not chosenSet[sk] then
                availFiltered[#availFiltered + 1] = sk
            end
        end

        local ay = -4
        for idx, sk in ipairs(availFiltered) do
            local row = f.availPool[idx]
            if not row then
                row = CreateFrame("Button", nil, f.availScroll.content)
                row:SetSize(236, 22)
                StylePanel(row, 0.085, 0.09, 0.115, 1)
                row.lbl = CreateLabel(row, 11, 0.88, 0.90, 0.95)
                row.lbl:SetPoint("LEFT", 8, 0)
                row.lbl:SetWidth(196)
                row.addSign = CreateLabel(row, 12, EMERALD[1], EMERALD[2], EMERALD[3], "CENTER")
                row.addSign:SetPoint("RIGHT", -6, 0)
                row.addSign:SetText("+")
                row:SetScript("OnEnter", function(self) self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1) end)
                row:SetScript("OnLeave", function(self) self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1) end)
                f.availPool[idx] = row
            end
            row:SetPoint("TOPLEFT", 4, ay)
            row:Show()
            row.lbl:SetText((ns.Parser and ns.Parser.statLabels[sk]) or sk)
            FitText(row.lbl, 194, 11)
            row:SetScript("OnClick", function()
                curPrioList[#curPrioList + 1] = sk
                f.errLbl:SetText("")
                RefreshDialog()
            end)
            ay = ay - 24
        end
        for i = #availFiltered + 1, #f.availPool do
            f.availPool[i]:Hide()
        end
        f.availScroll.content:SetHeight(math.max(360, -ay + 6))
        f.availScroll:UpdateBounds()

        -- 3. Middle Column: Ordered Priority List (1..N) with Drag-and-Drop
        f.prioEmptyLbl:SetShown(#curPrioList == 0)
        local py = -4
        for idx, sk in ipairs(curPrioList) do
            local row = f.prioPool[idx]
            if not row then
                row = CreateFrame("Button", nil, f.prioScroll.content)
                row:SetSize(274, 24)
                row:EnableMouse(true)
                row:RegisterForDrag("LeftButton")
                StylePanel(row, 0.085, 0.095, 0.12, 1)
                row.gripBars = {}
                for g = 1, 3 do
                    local bar = row:CreateTexture(nil, "OVERLAY")
                    bar:SetSize(10, 1)
                    bar:SetPoint("LEFT", 7, 4 - (g - 1) * 4)
                    bar:SetColorTexture(0.48, 0.54, 0.62, 0.9)
                    row.gripBars[g] = bar
                end
                row.rankLbl = CreateLabel(row, 11, EMERALD[1], EMERALD[2], EMERALD[3], "RIGHT")
                row.rankLbl:SetPoint("LEFT", 20, 0)
                row.rankLbl:SetWidth(22)
                row.lbl = CreateLabel(row, 11, 0.94, 0.95, 0.98)
                row.lbl:SetPoint("LEFT", 46, 0)
                row.lbl:SetWidth(198)
                row.rmBtn = CreateFlatButton(row, 20, 18, "x", nil)
                row.rmBtn:SetPoint("RIGHT", -3, 0)
                f.prioPool[idx] = row
            end
            row:SetPoint("TOPLEFT", 4, py)
            row:SetAlpha(1)
            row:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
            SetGripColor(row, 0.48, 0.54, 0.62, 0.9)
            row:Show()
            row.rankLbl:SetText(idx .. ".")
            row.lbl:SetText((ns.Parser and ns.Parser.statLabels[sk]) or sk)
            FitText(row.lbl, 196, 11)
            row:SetScript("OnEnter", function(self)
                if not f._drag then
                    self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
                    SetGripColor(self, ACCENT[1], ACCENT[2], ACCENT[3], 1)
                    if GameTooltip and #curPrioList > 1 then
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        GameTooltip:SetText(L["Drag to reorder"], 0.85, 0.92, 1.0)
                        GameTooltip:Show()
                    end
                end
            end)
            row:SetScript("OnLeave", function(self)
                if not f._drag then
                    self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
                    SetGripColor(self, 0.48, 0.54, 0.62, 0.9)
                end
                if GameTooltip and GameTooltip:IsOwned(self) then
                    GameTooltip:Hide()
                end
            end)
            row:SetScript("OnDragStart", function()
                StartDrag(idx)
            end)
            row:SetScript("OnDragStop", function()
                FinishDrag(true)
            end)
            row.rmBtn:SetScript("OnClick", function()
                if f._drag then
                    FinishDrag(false)
                end
                table.remove(curPrioList, idx)
                RefreshDialog()
            end)
            py = py - 26
        end
        for i = #curPrioList + 1, #f.prioPool do
            f.prioPool[i]:Hide()
        end
        f.prioScroll.content:SetHeight(math.max(376, -py + 10))
        f.prioScroll:UpdateBounds()

        -- 4. Right Column: Live Weights Preview
        local payload = PG:BuildProfilePayload(curClass, curRole, curPrioList, f.nameBox:GetText())
        local previewItems = {}
        for sk, wVal in pairs(payload.weights) do
            previewItems[#previewItems + 1] = {
                key = sk,
                weight = wVal,
                source = payload.sources[sk],
                rank = payload.rankOf[sk],
            }
        end
        table.sort(previewItems, function(a, b)
            local ar = a.rank or 999
            local br = b.rank or 999
            if ar ~= br then
                return ar < br
            end
            if a.weight ~= b.weight then
                return a.weight > b.weight
            end
            return a.key < b.key
        end)

        local vy = -4
        for idx, item in ipairs(previewItems) do
            local row = f.prevPool[idx]
            if not row then
                row = CreateFrame("Frame", nil, f.prevScroll.content)
                row:SetSize(242, 20)
                row.lbl = CreateLabel(row, 10, 0.90, 0.92, 0.95)
                row.lbl:SetPoint("LEFT", 4, 0)
                row.lbl:SetWidth(128)
                row.tag = CreateLabel(row, 9, ACCENT[1], ACCENT[2], ACCENT[3], "RIGHT")
                row.tag:SetPoint("RIGHT", -56, 0)
                row.tag:SetWidth(58)
                row.val = CreateLabel(row, 10, 1, 1, 1, "RIGHT")
                row.val:SetPoint("RIGHT", -4, 0)
                row.val:SetWidth(50)
                f.prevPool[idx] = row
            end
            row:SetPoint("TOPLEFT", 4, vy)
            row:Show()
            row.lbl:SetText((ns.Parser and ns.Parser.statLabels[item.key]) or item.key)
            FitText(row.lbl, 126, 10)
            if item.source == "synergy" then
                row.tag:SetText(L["[Synergy]"])
                row.tag:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])
            elseif item.source == "base" then
                row.tag:SetText(L["[Base]"])
                row.tag:SetTextColor(0.62, 0.66, 0.74)
            elseif item.rank then
                row.tag:SetText(("#%d"):format(item.rank))
                row.tag:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
            else
                row.tag:SetText("")
            end
            row.val:SetText((("%.3f"):format(item.weight):gsub("0+$", ""):gsub("%.$", "")))
            vy = vy - 21
        end
        for i = #previewItems + 1, #f.prevPool do
            f.prevPool[i]:Hide()
        end
        f.prevScroll.content:SetHeight(math.max(376, -vy + 6))
        f.prevScroll:UpdateBounds()

        -- 5. Apply Button state
        local sel = ns.Scales and ns.Scales:GetSelected()
        local canApply = sel and (not sel.isStarter) and true or false
        f.applyBtn:SetDisabledState(not canApply)
    end

    f.resetBtn:SetScript("OnClick", function()
        if f._drag then
            FinishDrag(false)
        end
        curPrioList = PG:GetDefaultPrioList(curClass, curRole)
        f.errLbl:SetText("")
        RefreshDialog()
    end)

    if f.allClassStatsChk then
        f.allClassStatsChk:SetScript("OnClick", function()
            if f._drag then
                FinishDrag(false)
            end
            showAllClassStats = not showAllClassStats
            f.errLbl:SetText("")
            RefreshDialog()
        end)
    end

    f.createBtn:SetScript("OnClick", function()
        if f._drag then
            FinishDrag(false)
        end
        local scale, err = PG:CreateProfile(f.nameBox:GetText(), curClass, curRole, curPrioList)
        if not scale then
            f.errLbl:SetText(err or "Failed to create profile")
            return
        end
        f:Hide()
        UI:Refresh()
    end)

    f.applyBtn:SetScript("OnClick", function()
        if f._drag then
            FinishDrag(false)
        end
        local sel = ns.Scales and ns.Scales:GetSelected()
        if not sel or sel.isStarter then
            return
        end
        local scale, err = PG:ApplyToProfile(sel.id, curClass, curRole, curPrioList)
        if not scale then
            f.errLbl:SetText(err or "Failed to apply weights")
            return
        end
        f:Hide()
        UI:Refresh()
    end)

    for _, sc in ipairs({ f.availScroll, f.prioScroll, f.prevScroll }) do
        sc.scrollFrame:SetVerticalScroll(0)
        sc.track:SetValue(0)
    end
    RefreshDialog()
    f:Show()
end

------------------------------------------------------------------------
-- Tab Builders
------------------------------------------------------------------------

local function BuildScaleTab(parent)
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    tab.header = CreateLabel(tab, 15, 1, 1, 1)
    tab.header:SetPoint("TOPLEFT", 4, -4)

    tab.typeBadge = CreateLabel(tab, 11, 0.65, 0.68, 0.75)
    tab.typeBadge:SetPoint("TOPLEFT", 4, -26)

    -- Mode Switcher (Automatic vs Manual)
    local modePanel = CreateFrame("Frame", nil, tab)
    modePanel:SetPoint("TOPLEFT", 4, -52)
    modePanel:SetSize(RIGHT_W - 8, 92)
    StylePanel(modePanel, 0.08, 0.085, 0.11, 1)

    local autoBtn = CreateFlatButton(modePanel, 180, 26, L["Automatic"], function()
        ns.Scales:SetAutoMode(true)
        UI:Refresh()
    end)
    autoBtn:SetPoint("TOPLEFT", 10, -10)
    local autoDesc = CreateLabel(modePanel, 10, 0.72, 0.75, 0.80)
    autoDesc:SetPoint("LEFT", autoBtn, "RIGHT", 12, 0)
    autoDesc:SetWidth(RIGHT_W - 220)
    autoDesc:SetText(L["Auto follows your active talent tree."])

    local manBtn = CreateFlatButton(modePanel, 180, 26, L["Manual"], function()
        ns.Scales:SetAutoMode(false)
        UI:Refresh()
    end)
    manBtn:SetPoint("TOPLEFT", 10, -48)
    local manDesc = CreateLabel(modePanel, 10, 0.72, 0.75, 0.80)
    manDesc:SetPoint("LEFT", manBtn, "RIGHT", 12, 0)
    manDesc:SetWidth(RIGHT_W - 220)
    manDesc:SetText(L["Manual lets you enable and customize multiple profiles."])

    -- Selected Profile Actions
    local actPanel = CreateFrame("Frame", nil, tab)
    actPanel:SetPoint("TOPLEFT", 4, -156)
    actPanel:SetSize(RIGHT_W - 8, 120)
    StylePanel(actPanel, 0.08, 0.085, 0.11, 1)

    local showCheck = CreateCheckButton(actPanel, 280, L["Show this scale in tooltips"], function()
        local s = ns.Scales:GetSelected()
        if s then
            ns.Scales:SetVisible(s.id, not ns.Scales:IsVisible(s.id))
            UI:Refresh()
        end
    end)
    showCheck:SetPoint("TOPLEFT", 12, -12)

    local renameBtn = CreateFlatButton(actPanel, 130, 26, L["Rename"], function()
        local s = ns.Scales:GetSelected()
        if s and not s.isStarter then
            UI:ShowPrompt(L["Rename"], (L["Enter new name for %s:"]):format(s.name), s.name, function(newName)
                if not ns.Scales:Rename(s.id, newName) then
                    return false, "Invalid or duplicate name"
                end
                UI:Refresh()
            end)
        end
    end)
    renameBtn:SetPoint("TOPLEFT", 12, -46)

    local delBtn = CreateFlatButton(actPanel, 130, 26, L["Delete"], function()
        local s = ns.Scales:GetSelected()
        if s and not s.isStarter then
            local confirmWord = L["DELETE_CONFIRM_WORD"]
            if not confirmWord or confirmWord == "DELETE_CONFIRM_WORD" then
                confirmWord = "DELETE"
            end
            local prompt = (L["Type \"%s\" to permanently delete profile \"%s\":"]):format(confirmWord, s.name)
            UI:ShowPrompt(L["Delete"], prompt, "", function(txt)
                if ns.Lower(ns.Trim(txt or "")) ~= ns.Lower(ns.Trim(confirmWord)) then
                    return false, (L["Type \"%s\" to confirm deletion:"]):format(confirmWord)
                end
                ns.Scales:Delete(s.id)
                UI:Refresh()
            end, confirmWord)
        end
    end)
    delBtn:SetPoint("LEFT", renameBtn, "RIGHT", 8, 0)

    local colorBtn = CreateFlatButton(actPanel, 130, 26, L["Change color"], function()
        local s = ns.Scales:GetSelected()
        if s then
            UI:ShowColorDialog(s)
        end
    end)
    colorBtn:SetPoint("LEFT", delBtn, "RIGHT", 8, 0)

    local resetBtn = CreateFlatButton(actPanel, 165, 26, L["Reset defaults"], function()
        local s = ns.Scales:GetSelected()
        if s and s.isStarter then
            ns.Scales:ResetStarter(s.id)
            UI:Refresh()
        end
    end)
    resetBtn:SetPoint("TOPLEFT", 12, -80)

    -- Create & Share Panel
    local sharePanel = CreateFrame("Frame", nil, tab)
    sharePanel:SetPoint("TOPLEFT", 4, -288)
    sharePanel:SetSize(RIGHT_W - 8, 128)
    StylePanel(sharePanel, 0.08, 0.085, 0.11, 1)

    local createHdr = CreateLabel(sharePanel, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    createHdr:SetPoint("TOPLEFT", 12, -10)
    createHdr:SetText(L["New"] .. " / " .. L["Copy"] .. " / " .. L["Import"] .. " / " .. L["Export"])

    local newBtn = CreateFlatButton(sharePanel, 130, 26, L["New"], function()
        UI:ShowPrompt(L["New"], L["Enter profile name:"], "", function(name)
            local s, err = ns.Scales:CreateEmpty(name)
            if not s then
                return false, err
            end
            UI:Refresh()
        end)
    end)
    newBtn:SetPoint("TOPLEFT", 12, -34)

    local tplBtn = CreateFlatButton(sharePanel, 130, 26, L["From template"], function()
        UI:ShowTemplateDialog()
    end)
    tplBtn:SetPoint("LEFT", newBtn, "RIGHT", 8, 0)

    local copyBtn = CreateFlatButton(sharePanel, 130, 26, L["Copy"], function()
        local s = ns.Scales:GetSelected()
        if s then
            UI:ShowPrompt(L["Copy"], (L["Enter name for copy of %s:"]):format(s.name), s.name .. " Copy", function(name)
                local res, err = ns.Scales:Copy(s.id, name)
                if not res then
                    return false, err
                end
                UI:Refresh()
            end)
        end
    end)
    copyBtn:SetPoint("LEFT", tplBtn, "RIGHT", 8, 0)

    local prioGenBtn = CreateFlatButton(sharePanel, 180, 26, L["Stat Prio Generator"], function()
        UI:ShowPrioGeneratorDialog()
    end)
    prioGenBtn:SetPoint("LEFT", copyBtn, "RIGHT", 8, 0)
    FitText(prioGenBtn.text, 170, 12)

    local importBtn = CreateFlatButton(sharePanel, 130, 26, L["Import"], function()
        UI:ShowMultiLineDialog(L["Import"], L["Paste Pawn v1 string:"], "", false, function(text)
            local ok, res = ns.ImportExport:Import(text, false)
            if not ok and type(res) == "string" and res:sub(1, 7) == "EXISTS:" then
                local existingName = res:sub(8)
                ns.After(0, function()
                    UI:ShowPrompt(L["Overwrite existing scale?"], (L["Type \"%s\" to confirm overwrite:"]):format(existingName), existingName, function(confirmTxt)
                        if confirmTxt ~= existingName then
                            return false, "Cancelled"
                        end
                        local ok2, res2 = ns.ImportExport:Import(text, true)
                        if not ok2 then
                            return false, res2
                        end
                        UI:Refresh()
                    end)
                end)
                return false, ""
            elseif not ok then
                return false, res
            end
            UI:Refresh()
        end)
    end)
    importBtn:SetPoint("TOPLEFT", 12, -74)

    local exportBtn = CreateFlatButton(sharePanel, 130, 26, L["Export"], function()
        local s = ns.Scales:GetSelected()
        if s then
            local tag = ns.ImportExport:Export(s.id) or ""
            UI:ShowMultiLineDialog(L["Export"], L["Copy Pawn v1 string (Ctrl+C):"], tag, true)
        end
    end)
    exportBtn:SetPoint("LEFT", importBtn, "RIGHT", 8, 0)

    local exportAllBtn = CreateFlatButton(sharePanel, 130, 26, L["Export all"], function()
        local tags = ns.ImportExport:ExportAll() or ""
        UI:ShowMultiLineDialog(L["Export all"], L["Copy Pawn v1 string (Ctrl+C):"], tags, true)
    end)
    exportAllBtn:SetPoint("LEFT", exportBtn, "RIGHT", 8, 0)

    -- Evaluation Basis & Snapshot Binding Panel (Two Separate Dropdowns + Clear Capture Feedback)
    local bindPanel = CreateFrame("Frame", nil, tab)
    bindPanel:SetPoint("TOPLEFT", 4, -428)
    bindPanel:SetSize(RIGHT_W - 8, 148)
    StylePanel(bindPanel, 0.08, 0.085, 0.11, 1)

    local bindHdr = CreateLabel(bindPanel, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    bindHdr:SetPoint("TOPLEFT", 12, -8)
    bindHdr:SetText(L["Evaluation basis (Live / Snapshot)"])

    local setLbl = CreateLabel(bindPanel, 10, 0.72, 0.76, 0.84)
    setLbl:SetPoint("TOPLEFT", 12, -28)
    setLbl:SetWidth(236)
    setLbl:SetText(L["Equipment set"])

    local specLbl = CreateLabel(bindPanel, 10, 0.72, 0.76, 0.84)
    specLbl:SetPoint("TOPLEFT", 256, -28)
    specLbl:SetWidth(186)
    specLbl:SetText(L["Talent spec"])

    local setDropBtn = CreateFlatButton(bindPanel, 236, 26, L["Live mode (current gear & spec)"], nil)
    setDropBtn:SetPoint("TOPLEFT", 12, -44)
    setDropBtn.text:ClearAllPoints()
    setDropBtn.text:SetPoint("LEFT", 8, 0)
    setDropBtn.text:SetPoint("RIGHT", -20, 0)
    setDropBtn.text:SetJustifyH("LEFT")

    local setArrow = CreateLabel(setDropBtn, 11, ACCENT[1], ACCENT[2], ACCENT[3], "RIGHT")
    setArrow:SetPoint("RIGHT", -7, 0)
    setArrow:SetText("v")

    local specDropBtn = CreateFlatButton(bindPanel, 186, 26, "-", nil)
    specDropBtn:SetPoint("TOPLEFT", 256, -44)
    specDropBtn.text:ClearAllPoints()
    specDropBtn.text:SetPoint("LEFT", 8, 0)
    specDropBtn.text:SetPoint("RIGHT", -20, 0)
    specDropBtn.text:SetJustifyH("LEFT")

    local specArrow = CreateLabel(specDropBtn, 11, ACCENT[1], ACCENT[2], ACCENT[3], "RIGHT")
    specArrow:SetPoint("RIGHT", -7, 0)
    specArrow:SetText("v")

    local lastFeedbackScaleID, lastFeedbackText

    local updateSnapBtn = CreateFlatButton(bindPanel, 178, 26, L["Update snapshot"], function()
        local s = ns.Scales:GetSelected()
        if s and ns.Caps and ns.Caps.CaptureSnapshotForScale then
            local ok = ns.Caps:CaptureSnapshotForScale(s)
            if ok then
                local stamp = (type(_G.date) == "function") and ns.PlainText(_G.date("%H:%M:%S")) or "00:00:00"
                lastFeedbackScaleID = s.id
                lastFeedbackText = (L["Snapshot updated for '%s' (%s)"]):format(s.name, stamp)
                ns:Changed(false)
                UI:Refresh()
            end
        end
    end)
    updateSnapBtn:SetPoint("TOPLEFT", 450, -44)
    FitText(updateSnapBtn.text, 166, 11)

    local bindStatus = CreateLabel(bindPanel, 10, 0.75, 0.85, 0.80)
    bindStatus:SetPoint("TOPLEFT", 12, -78)
    bindStatus:SetWidth(RIGHT_W - 32)
    bindStatus:SetWordWrap(true)

    local bindFeedback = CreateLabel(bindPanel, 10, 0.45, 0.92, 0.88)
    bindFeedback:SetPoint("TOPLEFT", bindStatus, "BOTTOMLEFT", 0, -3)
    bindFeedback:SetWidth(RIGHT_W - 32)
    bindFeedback:SetWordWrap(true)
    bindFeedback:Hide()

    local bindLevelWarn = CreateLabel(bindPanel, 10, 1.0, 0.72, 0.20)
    bindLevelWarn:SetPoint("TOPLEFT", bindFeedback, "BOTTOMLEFT", 0, -3)
    bindLevelWarn:SetWidth(RIGHT_W - 32)
    bindLevelWarn:SetWordWrap(true)
    bindLevelWarn:Hide()

    local setMenu = CreateFrame("Frame", nil, tab)
    setMenu:SetFrameLevel(tab:GetFrameLevel() + 40)
    setMenu:SetPoint("TOPLEFT", setDropBtn, "BOTTOMLEFT", 0, -2)
    setMenu:SetWidth(256)
    StylePanel(setMenu, 0.06, 0.065, 0.09, 0.99)
    setMenu:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
    setMenu:Hide()
    local setMenuBtns = {}

    local specMenu = CreateFrame("Frame", nil, tab)
    specMenu:SetFrameLevel(tab:GetFrameLevel() + 40)
    specMenu:SetPoint("TOPLEFT", specDropBtn, "BOTTOMLEFT", 0, -2)
    specMenu:SetWidth(210)
    StylePanel(specMenu, 0.06, 0.065, 0.09, 0.99)
    specMenu:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
    specMenu:Hide()
    local specMenuBtns = {}

    local function PopulateSetMenu(scale)
        for _, b in ipairs(setMenuBtns) do b:Hide() end
        if not scale then
            setMenu:Hide()
            return
        end
        local ss = (ns.Talents and ns.Talents.GetSpecAndSetInfo and ns.Talents:GetSpecAndSetInfo()) or {}
        local sets = ss.sets or {}
        local curBind = ns.Scales and ns.Scales.GetProfileBinding and ns.Scales:GetProfileBinding(scale.id)
        local preservedGroup = (curBind and curBind.talentGroup) or ss.activeTalentGroup or 1
        local preservedSpecLabel = (ns.Talents and ns.Talents.FormatSpecLabel and ns.Talents:FormatSpecLabel(preservedGroup, curBind and curBind.specLabel))
            or ss.specLabel or ("Spec " .. tostring(preservedGroup))

        local entries = {
            { label = L["Live mode (current gear & spec)"], binding = nil, active = (not curBind or curBind.mode ~= "SNAPSHOT") },
        }
        for _, eq in ipairs(sets) do
            local selected = curBind and curBind.mode == "SNAPSHOT" and curBind.setName == eq.name
            local newBind = {
                mode = "SNAPSHOT",
                setID = eq.setID,
                setName = eq.name,
                talentGroup = preservedGroup,
                specLabel = preservedSpecLabel,
            }
            if ss.activeTalentGroup == preservedGroup then
                newBind.configID = ss.activeConfigID
                newBind.primaryTreeIndex = ss.primaryTreeIndex
            elseif curBind and curBind.talentGroup == preservedGroup then
                newBind.configID = curBind.configID
                newBind.primaryTreeIndex = curBind.primaryTreeIndex
            end
            entries[#entries + 1] = {
                label = eq.name,
                active = selected,
                binding = newBind,
            }
        end
        if #sets == 0 then
            entries[#entries + 1] = { label = L["No WoW Equipment Sets found."], disabled = true }
        end

        local yOff = -4
        for idx, opt in ipairs(entries) do
            local btn = setMenuBtns[idx]
            if not btn then
                btn = CreateFlatButton(setMenu, 248, 22, "", nil)
                btn.text:ClearAllPoints()
                btn.text:SetPoint("LEFT", 8, 0)
                btn.text:SetPoint("RIGHT", -8, 0)
                btn.text:SetJustifyH("LEFT")
                setMenuBtns[idx] = btn
            end
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", 4, yOff)
            btn.text:SetText(opt.label)
            FitText(btn.text, 232, 11)
            btn:SetSelected(opt.active and true or false, EMERALD)
            btn:SetDisabledState(opt.disabled and true or false)
            btn:SetScript("OnClick", function()
                if opt.disabled then return end
                lastFeedbackScaleID = nil
                lastFeedbackText = nil
                ns.Scales:SetProfileBinding(scale.id, opt.binding)
                setMenu:Hide()
                UI:Refresh()
            end)
            btn:Show()
            yOff = yOff - 24
        end
        setMenu:SetHeight(-yOff + 4)
    end

    local function PopulateSpecMenu(scale)
        for _, b in ipairs(specMenuBtns) do b:Hide() end
        local curBind = scale and ns.Scales and ns.Scales.GetProfileBinding and ns.Scales:GetProfileBinding(scale.id)
        if not scale or not curBind or curBind.mode ~= "SNAPSHOT" then
            specMenu:Hide()
            return
        end
        local ss = (ns.Talents and ns.Talents.GetSpecAndSetInfo and ns.Talents:GetSpecAndSetInfo()) or {}
        local choices = (ns.Talents and ns.Talents.GetSpecChoices and ns.Talents:GetSpecChoices()) or {
            { group = 1, label = "Spec 1", isActive = (ss.activeTalentGroup == 1) },
            { group = 2, label = "Spec 2", isActive = (ss.activeTalentGroup == 2) },
        }

        local yOff = -4
        for idx, ch in ipairs(choices) do
            local btn = specMenuBtns[idx]
            if not btn then
                btn = CreateFlatButton(specMenu, 202, 22, "", nil)
                btn.text:ClearAllPoints()
                btn.text:SetPoint("LEFT", 8, 0)
                btn.text:SetPoint("RIGHT", -8, 0)
                btn.text:SetJustifyH("LEFT")
                specMenuBtns[idx] = btn
            end
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", 4, yOff)
            btn.text:SetText(ch.label)
            FitText(btn.text, 186, 11)
            btn:SetSelected((curBind.talentGroup or 1) == ch.group, EMERALD)
            btn:SetScript("OnClick", function()
                local newBind = {
                    mode = "SNAPSHOT",
                    setID = curBind.setID,
                    setName = curBind.setName,
                    talentGroup = ch.group,
                    specLabel = ch.label,
                }
                if ss.activeTalentGroup == ch.group then
                    newBind.configID = ss.activeConfigID
                    newBind.primaryTreeIndex = ss.primaryTreeIndex
                end
                lastFeedbackScaleID = nil
                lastFeedbackText = nil
                ns.Scales:SetProfileBinding(scale.id, newBind)
                specMenu:Hide()
                UI:Refresh()
            end)
            btn:Show()
            yOff = yOff - 24
        end
        specMenu:SetHeight(-yOff + 4)
    end

    setDropBtn:SetScript("OnClick", function()
        specMenu:Hide()
        local s = ns.Scales:GetSelected()
        if setMenu:IsShown() then
            setMenu:Hide()
        elseif s then
            PopulateSetMenu(s)
            setMenu:Show()
        end
    end)

    specDropBtn:SetScript("OnClick", function()
        setMenu:Hide()
        local s = ns.Scales:GetSelected()
        local curBind = s and ns.Scales.GetProfileBinding and ns.Scales:GetProfileBinding(s.id)
        if not curBind or curBind.mode ~= "SNAPSHOT" then
            specMenu:Hide()
            return
        end
        if specMenu:IsShown() then
            specMenu:Hide()
        else
            PopulateSpecMenu(s)
            specMenu:Show()
        end
    end)

    function tab:Refresh()
        setMenu:Hide()
        specMenu:Hide()
        local s = ns.Scales:GetSelected()
        local isAuto = ns.char and ns.char.autoMode
        autoBtn:SetSelected(isAuto, EMERALD)
        manBtn:SetSelected(not isAuto, ACCENT)

        if not s then
            self.header:SetText(L["No scale selected"])
            self.typeBadge:SetText("")
            return
        end

        local hex = ns.Scales.ColorCode(s.colorHex)
        self.header:SetText(hex .. s.name .. "|r")
        self.typeBadge:SetText(s.isStarter and L["Read-only template"] or L["Custom scale"])

        showCheck:SetCheckedState(ns.Scales:IsVisible(s.id))
        renameBtn:SetDisabledState(s.isStarter)
        delBtn:SetDisabledState(s.isStarter)
        resetBtn:SetDisabledState(not s.isStarter)

        local ctx = ns.Caps and ns.Caps.GetEffectiveContextForScale and ns.Caps:GetEffectiveContextForScale(s) or { mode = "LIVE" }
        if ctx.mode == "SNAPSHOT" and ctx.binding then
            local setLabel = ctx.binding.setName or "?"
            local specText = (ns.Talents and ns.Talents.FormatSpecLabel and ns.Talents:FormatSpecLabel(ctx.binding.talentGroup, ctx.binding.specLabel))
                or ctx.binding.specLabel or "Spec"

            setDropBtn.text:SetText(setLabel)
            FitText(setDropBtn.text, 206, 11)
            specDropBtn:SetDisabledState(false)
            specDropBtn.text:SetText(specText)
            FitText(specDropBtn.text, 156, 11)

            local snapSpecText = (ctx.snap and ctx.snap.specLabel) or specText
            if ctx.snap and ctx.isFrozen then
                bindStatus:SetText((L["Data captured: %s · %s (Lv %d) - frozen"]):format(setLabel, snapSpecText, ctx.snapshotLevel or 0))
                bindStatus:SetTextColor(1.0, 0.78, 0.25)
                updateSnapBtn:SetDisabledState(true)
            elseif ctx.snap and ctx.isActive then
                bindStatus:SetText((L["Data captured: %s · %s (Lv %d) - active"]):format(setLabel, snapSpecText, ctx.snapshotLevel or 0))
                bindStatus:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
                local inCombat = type(_G.InCombatLockdown) == "function" and ns.Plain(_G.InCombatLockdown())
                updateSnapBtn:SetDisabledState(inCombat and true or false)
            else
                bindStatus:SetText((L["No data captured yet - activate %s & %s once out of combat"]):format(setLabel, specText))
                bindStatus:SetTextColor(1.0, 0.42, 0.30)
                local inCombat = type(_G.InCombatLockdown) == "function" and ns.Plain(_G.InCombatLockdown())
                updateSnapBtn:SetDisabledState((not ctx.isActive) or (inCombat and true or false))
            end
            if ctx.snap and ctx.levelMismatch then
                bindLevelWarn:SetText((L["Snapshot Lv %d (current Lv %d) - briefly activate set & spec to update."]):format(ctx.snapshotLevel or 0, ctx.currentLevel or 0))
                bindLevelWarn:Show()
            else
                bindLevelWarn:Hide()
            end
        else
            setDropBtn.text:SetText(L["Live mode (current gear & spec)"])
            FitText(setDropBtn.text, 206, 11)
            specDropBtn:SetDisabledState(true)
            specDropBtn.text:SetText("-")
            bindStatus:SetText(L["Live mode active (compares against current gear & spec)"])
            bindStatus:SetTextColor(0.72, 0.78, 0.85)
            bindLevelWarn:Hide()
            updateSnapBtn:SetDisabledState(true)
        end

        if not s or s.id ~= lastFeedbackScaleID or ctx.mode ~= "SNAPSHOT" then
            lastFeedbackScaleID = nil
            lastFeedbackText = nil
        end

        bindLevelWarn:ClearAllPoints()
        if lastFeedbackText then
            bindFeedback:SetText(lastFeedbackText)
            bindFeedback:Show()
            bindLevelWarn:SetPoint("TOPLEFT", bindFeedback, "BOTTOMLEFT", 0, -3)
        else
            bindFeedback:Hide()
            bindLevelWarn:SetPoint("TOPLEFT", bindStatus, "BOTTOMLEFT", 0, -4)
        end
    end

    return tab
end

local function BuildWeightsTab(parent)
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    tab.header = CreateLabel(tab, 14, 1, 1, 1)
    tab.header:SetPoint("TOPLEFT", 4, -4)

    tab.hint = CreateLabel(tab, 10, 0.72, 0.75, 0.80)
    tab.hint:SetPoint("TOPLEFT", 4, -24)
    tab.hint:SetText(L["Yellow values are customized."] .. "  " .. L["Select a stat or edit values directly. Press Tab for next row."])

    local scroll = CreateScrollArea(tab, RIGHT_W - 8, (WIN_H - 92) - 104)
    scroll:SetPoint("TOPLEFT", 4, -44)
    scroll:SetPoint("BOTTOMRIGHT", -4, 58)
    StylePanel(scroll, 0.075, 0.08, 0.105, 1)

    local content = scroll.content
    local statRows = {}
    local editOrder = {}
    local y = -8

    local function FormatWeight(v)
        if not v or math.abs(v) < 0.0001 then
            return "0"
        end
        return (("%.3f"):format(v):gsub("0+$", ""):gsub("%.$", ""))
    end

    for _, group in ipairs(ns.Parser.statGroups) do
        local gHdr = CreateLabel(content, 12, ACCENT[1], ACCENT[2], ACCENT[3])
        gHdr:SetPoint("TOPLEFT", 10, y)
        gHdr:SetText(group.name)
        y = y - 20

        for idx, statKey in ipairs(group) do
            local col = (idx - 1) % 2
            local rowX = 10 + col * 290
            if col == 0 and idx > 1 then
                y = y - 24
            end

            local row = CreateFrame("Frame", nil, content)
            row:SetSize(280, 22)
            row:SetPoint("TOPLEFT", rowX, y)

            row.label = CreateLabel(row, 11, 0.88, 0.90, 0.94)
            row.label:SetPoint("LEFT", 0, 0)
            row.label:SetText(ns.Parser.statLabels[statKey] or statKey)
            FitText(row.label, 178, 11)

            local eb = CreateEditBox(row, 68, 18, "RIGHT", function(self, txt)
                local s = ns.Scales:GetSelected()
                if not s then return end
                local num = tonumber((txt:gsub(",", ".")))
                if num then
                    ns.Scales:SetWeight(s.id, statKey, num)
                end
                UI:Refresh()
            end)
            eb:SetPoint("RIGHT", -22, 0)
            eb._onCancel = function() UI:Refresh() end
            eb._tabIndex = #editOrder + 1
            eb:SetScript("OnTabPressed", function(self)
                local step = IsShiftKeyDown() and -1 or 1
                local nextBox = editOrder[(self._tabIndex - 1 + step) % #editOrder + 1]
                if nextBox then
                    nextBox:SetFocus()
                end
            end)

            local clrBtn = CreateFlatButton(row, 18, 18, "x", function()
                local s = ns.Scales:GetSelected()
                if s then
                    ns.Scales:SetWeight(s.id, statKey, 0)
                    UI:Refresh()
                end
            end)
            clrBtn:SetPoint("RIGHT", 0, 0)

            row.statKey = statKey
            row.box = eb
            statRows[#statRows + 1] = row
            editOrder[#editOrder + 1] = eb
        end
        y = y - 30
    end

    -- Weapon / Armor Unusable Types
    local typeHdr = CreateLabel(content, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    typeHdr:SetPoint("TOPLEFT", 10, y)
    typeHdr:SetText(L["Unusable armor & weapon types"])
    y = y - 22

    local typeChecks = {}
    local allTypes = {}
    for _, t in ipairs(ns.Parser.armorTypeKeys) do allTypes[#allTypes + 1] = t end
    for _, t in ipairs(ns.Parser.weaponTypeKeys) do allTypes[#allTypes + 1] = t end

    for idx, t in ipairs(allTypes) do
        local col = (idx - 1) % 3
        local tx = 10 + col * 192
        if col == 0 and idx > 1 then
            y = y - 22
        end
        local chk = CreateCheckButton(content, 185, t.label, function()
            local s = ns.Scales:GetSelected()
            if s then
                local cur = s.unusableTypes and s.unusableTypes[t.key]
                ns.Scales:SetUnusableType(s.id, t.key, not cur)
                UI:Refresh()
            end
        end)
        chk:SetPoint("TOPLEFT", tx, y)
        chk._typeKey = t.key
        typeChecks[#typeChecks + 1] = chk
    end
    y = y - 30

    content:SetHeight(math.max(466, -y + 10))
    scroll:UpdateBounds()

    -- Bottom Bar: Normalization & 1H/2H filters
    local normChk = CreateCheckButton(tab, 260, L["Normalize values (like Wowhead)"], function()
        local s = ns.Scales:GetSelected()
        if s then
            local isNorm = (type(s.normalizeFactor) == "number" and s.normalizeFactor > 0) or (s.normalizeFactor == true)
            local nextVal = nil
            if not isNorm then
                nextVal = 1
            end
            ns.Scales:SetProperty(s.id, "normalizeFactor", nextVal)
            UI:Refresh()
        end
    end)
    normChk:SetPoint("BOTTOMLEFT", 4, 30)

    local hide1HChk = CreateCheckButton(tab, 200, L["Hide 1H upgrades"], function()
        local s = ns.Scales:GetSelected()
        if s then
            ns.Scales:SetProperty(s.id, "hide1H", not s.hide1H)
            ns:Changed(false)
            UI:Refresh()
        end
    end)
    hide1HChk:SetPoint("LEFT", normChk, "RIGHT", 12, 0)

    local hide2HChk = CreateCheckButton(tab, 200, L["Hide 2H upgrades"], function()
        local s = ns.Scales:GetSelected()
        if s then
            ns.Scales:SetProperty(s.id, "hide2H", not s.hide2H)
            ns:Changed(false)
            UI:Refresh()
        end
    end)
    hide2HChk:SetPoint("BOTTOMLEFT", 4, 6)

    local disableDWChk = CreateCheckButton(tab, 220, L["Disable Dual-Wield"], function()
        local s = ns.Scales:GetSelected()
        if s then
            ns.Scales:SetProperty(s.id, "disableDualWield", not s.disableDualWield)
            ns:Changed(false)
            UI:Refresh()
        end
    end)
    disableDWChk:SetPoint("TOPLEFT", hide1HChk, "BOTTOMLEFT", 0, -4)

    function tab:Refresh()
        local s = ns.Scales:GetSelected()
        if not s then
            self.header:SetText(L["No scale selected"])
            return
        end
        self.header:SetText((L["Stat weights for %s"]):format(ns.Scales.ColorCode(s.colorHex) .. s.name .. "|r"))

        for _, row in ipairs(statRows) do
            local val = s.weights[row.statKey] or 0
            if not row.box:HasFocus() then
                row.box:SetText(FormatWeight(val))
            end
            local isCust = s.isStarter and s.overrides and s.overrides[row.statKey] ~= nil
            if isCust then
                row.box:SetTextColor(CUSTOM_COLOR[1], CUSTOM_COLOR[2], CUSTOM_COLOR[3])
            else
                row.box:SetTextColor(0.95, 0.96, 0.98)
            end
            local dim = (val ~= 0) and 0.92 or 0.45
            row.label:SetTextColor(dim, dim, dim)
        end

        for _, chk in ipairs(typeChecks) do
            chk:SetCheckedState(s.unusableTypes and s.unusableTypes[chk._typeKey])
        end

        normChk:SetCheckedState((type(s.normalizeFactor) == "number" and s.normalizeFactor > 0) or (s.normalizeFactor == true))
        hide1HChk:SetCheckedState(s.hide1H)
        hide2HChk:SetCheckedState(s.hide2H)
        disableDWChk:SetCheckedState(s.disableDualWield)
    end

    return tab
end

local function BuildCapsTab(parent)
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    local liveHdr = CreateLabel(tab, 13, ACCENT[1], ACCENT[2], ACCENT[3])
    liveHdr:SetPoint("TOPLEFT", 4, -4)
    liveHdr:SetText(L["Live Character Stats & Cap Status"])

    local targetBadge = CreateLabel(tab, 11, EMERALD[1], EMERALD[2], EMERALD[3], "RIGHT")
    targetBadge:SetPoint("TOPRIGHT", -6, -5)
    targetBadge:SetWidth(330)

    -- Live Cap Bars Box (clipped scroll area prevents bars from pushing down footers/config)
    local livePanel = CreateFrame("Frame", nil, tab)
    livePanel:SetPoint("TOPLEFT", 4, -24)
    livePanel:SetSize(RIGHT_W - 8, 276)
    StylePanel(livePanel, 0.075, 0.08, 0.105, 1)

    local barsScroll = CreateScrollArea(livePanel, RIGHT_W - 16, 224)
    barsScroll:SetPoint("TOPLEFT", 4, -6)

    local capBars = {}
    for i = 1, 16 do
        local col = (i - 1) % 2
        local row = math.floor((i - 1) / 2)
        local x = 6 + col * 320
        local y = -4 - row * 48

        local item = CreateFrame("Frame", nil, barsScroll.content)
        item:SetSize(308, 42)
        item:SetPoint("TOPLEFT", x, y)

        item.title = CreateLabel(item, 11, 0.92, 0.94, 0.98)
        item.title:SetPoint("TOPLEFT", 0, 0)
        item.title:SetWidth(160)
        if item.title.SetWordWrap then item.title:SetWordWrap(false) end

        item.valText = CreateLabel(item, 10, 0.85, 0.88, 0.92, "RIGHT")
        item.valText:SetPoint("TOPRIGHT", 0, 0)
        item.valText:SetWidth(146)
        if item.valText.SetWordWrap then item.valText:SetWordWrap(false) end

        local barBg = CreateFrame("Frame", nil, item)
        barBg:SetPoint("TOPLEFT", 0, -14)
        barBg:SetSize(308, 10)
        StylePanel(barBg, 0.04, 0.045, 0.06, 1)

        local fill = barBg:CreateTexture(nil, "ARTWORK")
        fill:SetPoint("TOPLEFT", 1, -1)
        fill:SetPoint("BOTTOMLEFT", 1, 1)
        fill:SetWidth(1)
        fill:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 0.9)

        item.detail = CreateLabel(item, 9, 0.65, 0.68, 0.75)
        item.detail:SetPoint("TOPLEFT", 0, -26)
        item.detail:SetWidth(308)
        item.detail:SetHeight(11)
        if item.detail.SetWordWrap then item.detail:SetWordWrap(false) end

        item.fill = fill
        item.barW = 306
        capBars[i] = item
    end

    local talentLine = CreateLabel(livePanel, 10, 0.72, 0.90, 0.80)
    talentLine:SetPoint("BOTTOMLEFT", 10, 6)
    talentLine:SetWidth(RIGHT_W - 28)
    talentLine:SetWordWrap(true)

    local druidBearHint = CreateLabel(livePanel, 10, 1.00, 0.80, 0.30)
    druidBearHint:SetPoint("BOTTOMLEFT", talentLine, "TOPLEFT", 0, 3)
    druidBearHint:SetWidth(RIGHT_W - 28)
    druidBearHint:SetWordWrap(true)
    druidBearHint:SetText(L["Note: Shift into Bear Form when comparing items for an accurate 75% armor cap calculation."])
    druidBearHint:Hide()

    -- Simplified Automatic Cap Configuration Box
    local cfgHdr = CreateLabel(tab, 13, ACCENT[1], ACCENT[2], ACCENT[3])
    cfgHdr:SetPoint("TOPLEFT", 4, -308)
    cfgHdr:SetText(L["Profile Cap Configuration"])

    local cfgPanel = CreateFrame("Frame", nil, tab)
    cfgPanel:SetPoint("TOPLEFT", 4, -326)
    cfgPanel:SetSize(RIGHT_W - 8, (WIN_H - 92) - 334)
    StylePanel(cfgPanel, 0.075, 0.08, 0.105, 1)

    local cfgScroll = CreateScrollArea(cfgPanel, RIGHT_W - 14, (WIN_H - 92) - 342)
    cfgScroll:SetPoint("TOPLEFT", 3, -4)
    local cfgContent = cfgScroll.content

    local capChecks = {}
    local checkSpecs = {
        { key = "enableCaps", label = L["Cap engine active"], x = 12, y = -8 },
        { key = "useTalents", label = L["Talent integration active"], x = 302, y = -8 },
        { key = "tankExpertiseMode", label = L["Tank mode"], x = 12, y = -30 },
    }
    for _, spec in ipairs(checkSpecs) do
        local chk = CreateCheckButton(cfgContent, 280, spec.label, function()
            local s = ns.Scales:GetSelected()
            if s then
                ns.Scales:SetCapOption(s.id, spec.key, not s.caps[spec.key])
                ns:Changed(false)
                UI:Refresh()
            end
        end)
        chk:SetPoint("TOPLEFT", spec.x, spec.y)
        chk._capKey = spec.key
        capChecks[#capChecks + 1] = chk
    end

    local raidResistChk = CreateCheckButton(cfgContent, 296, L["Include Raid Resistance Buff (+60)"], function()
        local s = ns.Scales:GetSelected()
        if s then
            ns.Scales:SetCapOption(s.id, "includeRaidResistBuff", not (s.caps and s.caps.includeRaidResistBuff))
            ns:Changed(false)
            UI:Refresh()
        end
    end)
    raidResistChk:SetPoint("TOPLEFT", 12, -52)
    raidResistChk:SetScript("OnEnter", function(self)
        self.box:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L["Include Raid Resistance Buff (+60)"], 1, 1, 1)
            GameTooltip:AddLine(L["Raid resistance buff tooltip"], 0.85, 0.90, 0.96, true)
            GameTooltip:Show()
        end
    end)
    raidResistChk:SetScript("OnLeave", function(self)
        self.box:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)
    raidResistChk:Hide()

    local scaleLevelChk = CreateCheckButton(cfgContent, 342, L["Scale % stats by level (< 60)"], function()
        local s = ns.Scales:GetSelected()
        if s then
            local cur = (s.caps == nil) or (s.caps.scalePercentByLevel ~= false)
            ns.Scales:SetCapOption(s.id, "scalePercentByLevel", not cur)
            ns:Changed(false)
            UI:Refresh()
        end
    end)
    scaleLevelChk:SetPoint("TOPLEFT", 302, -30)
    scaleLevelChk:SetScript("OnEnter", function(self)
        self.box:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L["Scale % stats by level (< 60)"], 1, 1, 1)
            GameTooltip:AddLine(L["Scale % stats by level tooltip"], 0.85, 0.90, 0.96, true)
            GameTooltip:Show()
        end
    end)
    scaleLevelChk:SetScript("OnLeave", function(self)
        self.box:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    local targetHdr = CreateLabel(cfgContent, 11, ACCENT[1], ACCENT[2], ACCENT[3])
    targetHdr:SetPoint("TOPLEFT", 12, -54)
    targetHdr:SetText(L["Target enemy level"])

    local targetButtons = {}
    local targetModes = {
        { mode = "auto", label = L["Automatic"] },
        { mode = 0, label = L["Even level (+0)"] },
        { mode = 2, label = L["Dungeon boss (+2)"] },
        { mode = 3, label = L["Raid boss (+3)"] },
    }
    for idx, tSpec in ipairs(targetModes) do
        local btn = CreateFlatButton(cfgContent, 140, 22, tSpec.label, function()
            local s = ns.Scales:GetSelected()
            if s then
                ns.Scales:SetCapOption(s.id, "targetMode", tSpec.mode)
                ns:Changed(false)
                UI:Refresh()
            end
        end)
        btn:SetPoint("TOPLEFT", 12 + (idx - 1) * 148, -71)
        btn._targetMode = tSpec.mode
        targetButtons[#targetButtons + 1] = btn
    end

    local hitModeHdr = CreateLabel(cfgContent, 11, ACCENT[1], ACCENT[2], ACCENT[3])
    hitModeHdr:SetPoint("TOPLEFT", 12, -104)
    hitModeHdr:SetWidth(140)
    hitModeHdr:SetText(L["Hit mode"])
    FitText(hitModeHdr, 136, 11)

    local hitModeButtons = {}
    local hitModeSpecs = {
        { mode = "auto", label = L["Automatic"] },
        { mode = "melee", label = L["Melee"] },
        { mode = "spell", label = L["Spell"] },
    }
    for idx, hSpec in ipairs(hitModeSpecs) do
        local btn = CreateFlatButton(cfgContent, 140, 22, hSpec.label, function()
            local s = ns.Scales:GetSelected()
            if s then
                ns.Scales:SetCapOption(s.id, "hitMode", hSpec.mode)
                ns:Changed(false)
                UI:Refresh()
            end
        end)
        btn:SetPoint("TOPLEFT", 12 + idx * 148, -100)
        btn._hitMode = hSpec.mode
        hitModeButtons[#hitModeButtons + 1] = btn
    end

    -- Optional Target Blocks (Spirit, Spell Damage, Healing)
    local optWidth = RIGHT_W - 44
    local function CreateOptionalTargetBlock(capKey, labelKey, tooltipKey)
        local frame = CreateFrame("Frame", nil, cfgContent)
        frame:SetSize(optWidth, 46)
        frame:EnableMouse(true)

        local function ShowTip(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L[labelKey], 1, 1, 1)
            GameTooltip:AddLine(L[tooltipKey], 0.85, 0.90, 0.96, true)
            GameTooltip:Show()
        end
        local function HideTip()
            if GameTooltip then
                GameTooltip:Hide()
            end
        end
        frame:SetScript("OnEnter", ShowTip)
        frame:SetScript("OnLeave", HideTip)

        local lbl = CreateLabel(frame, 11, 0.88, 0.90, 0.94)
        lbl:SetPoint("TOPLEFT", 0, -3)
        lbl:SetWidth(272)
        lbl:SetText(L[labelKey])
        FitText(lbl, 270, 11)

        local box = CreateEditBox(frame, 76, 20, "RIGHT", function(self, txt)
            local s = ns.Scales:GetSelected()
            if not s then return end
            local num = tonumber((txt:gsub(",", ".")))
            if num then
                ns.Scales:SetCapOption(s.id, capKey, math.max(0, num))
                ns:Changed(false)
            end
            UI:Refresh()
        end)
        box:SetPoint("TOPLEFT", 278, 0)
        box._onCancel = function() UI:Refresh() end
        box:SetScript("OnEnter", ShowTip)
        box:SetScript("OnLeave", HideTip)

        local curLbl = CreateLabel(frame, 10, EMERALD[1], EMERALD[2], EMERALD[3])
        curLbl:SetPoint("LEFT", box, "RIGHT", 10, 0)
        curLbl:SetWidth(180)
        curLbl:Hide()

        local helpLbl = CreateLabel(frame, 9, 0.65, 0.72, 0.80)
        helpLbl:SetPoint("TOPLEFT", 0, -22)
        helpLbl:SetWidth(optWidth)
        helpLbl:SetWordWrap(true)
        helpLbl:SetJustifyV("TOP")
        helpLbl:SetText(L[tooltipKey])

        frame:Hide()
        return {
            frame = frame,
            box = box,
            curLbl = curLbl,
            helpLbl = helpLbl,
            capKey = capKey,
        }
    end

    local spiritBlock = CreateOptionalTargetBlock("spiritTarget", "Optional Spirit Target (0 = no limit)", "Spirit target tooltip")
    local spellDmgBlock = CreateOptionalTargetBlock("spellDamageTarget", "Optional Spell Damage Target (0 = no limit)", "Spell damage target tooltip")
    local healingBlock = CreateOptionalTargetBlock("healingTarget", "Optional Healing Target (0 = no limit)", "Healing target tooltip")

    local mechNote = CreateLabel(cfgContent, 9, 0.70, 0.75, 0.82)
    mechNote:SetPoint("TOPLEFT", 12, -132)
    mechNote:SetWidth(optWidth)
    mechNote:SetWordWrap(true)
    mechNote:SetJustifyV("TOP")
    mechNote:SetText(L["Automatic cap mechanics note"])

    local SHIELD_CLASSES = {
        WARRIOR = true,
        PALADIN = true,
        SHAMAN = true,
    }

    local SPELL_DAMAGE_CLASSES = {
        MAGE = true,
        WARLOCK = true,
        PRIEST = true,
        DRUID = true,
        PALADIN = true,
        SHAMAN = true,
        HUNTER = true,
    }

    local HEALING_CLASSES = {
        PALADIN = true,
        PRIEST = true,
        DRUID = true,
        SHAMAN = true,
    }

    local function ShouldShowCapRow(r, s, st, rc)
        local cls = (s and s.class) or ns.class
        local playerCls = ns.class or cls
        local w = (s and s.weights) or {}
        local isTankMode = ((s and s.caps and s.caps.tankExpertiseMode == true)
            or (s and (s.isTank == true or s.role == "TANK"))) and true or false
        local isTiebreakerArmor = (w.ARMOR == 0.01) and not isTankMode
            and not (s and s.overrides and s.overrides.ARMOR ~= nil)
        local hasArmorWeight = (not isTiebreakerArmor) and ((w.ARMOR or 0) > 0)
        local hasDefenseWeight = ((w.DEFENSE or 0) > 0)

        if r.key == "BLOCK" then
            if not SHIELD_CLASSES[playerCls] or not SHIELD_CLASSES[cls] then
                return false
            end
            if s and s.unusableTypes and (s.unusableTypes.IsShield or s.unusableTypes.INVTYPE_SHIELD) then
                return false
            end
            local ohLink = GetInventoryItemLink and GetInventoryItemLink("player", 17)
            if ohLink and C_Item and C_Item.GetItemInfoInstant then
                local _, _, _, equipLoc = C_Item.GetItemInfoInstant(ohLink)
                equipLoc = ns.Plain and ns.Plain(equipLoc) or equipLoc
                if equipLoc == "INVTYPE_HOLDABLE" then
                    return false
                end
            end
            return true
        elseif r.key == "DEFENSE" then
            return isTankMode or hasDefenseWeight
        elseif r.key == "ARMOR" then
            return isTankMode or hasArmorWeight
        elseif r.key == "EXPERTISE" then
            if (w.EXPERTISE or 0) > 0 or isTankMode then
                return true
            end
            if cls == "MAGE" or cls == "PRIEST" or cls == "WARLOCK" or cls == "HUNTER"
                or rc.hitKind ~= "melee" then
                return false
            end
            return true
        elseif r.key == "HIT" then
            if s and s.caps and (s.caps.hitMode == "melee" or s.caps.hitMode == "spell") then
                return true
            end
            if rc.hitKind == "spell" then
                local hasSpellWeight = (w.HIT or 0) > 0 or (w.SPELL_DAMAGE or 0) > 0 or (w.HEALING or 0) > 0
                    or (w.ARCANE_DAMAGE or 0) > 0 or (w.FIRE_DAMAGE or 0) > 0 or (w.FROST_DAMAGE or 0) > 0
                    or (w.NATURE_DAMAGE or 0) > 0 or (w.SHADOW_DAMAGE or 0) > 0 or (w.HOLY_DAMAGE or 0) > 0
                if (cls == "WARRIOR" or cls == "ROGUE" or cls == "HUNTER") and not hasSpellWeight then
                    return false
                end
                if (s and s.role == "HEALER") and (w.HIT or 0) <= 0 and (w.SPELL_DAMAGE or 0) <= 0 then
                    return false
                end
                return true
            else
                if cls == "MAGE" or cls == "PRIEST" or cls == "WARLOCK" then
                    return (w.MELEE_HIT or 0) > 0 or (w.RANGED_HIT or 0) > 0
                        or (w.ATTACK_POWER or 0) > 0 or (w.RANGED_AP or 0) > 0
                        or (w.STRENGTH or 0) > 0 or (w.AGILITY or 0) > 0
                        or (w.EXPERTISE or 0) > 0
                end
                return true
            end
        elseif r.key == "SPIRIT" then
            return (rc.spiritTarget or 0) > 0 and ((cls ~= "WARRIOR" and cls ~= "ROGUE") or (w.SPIRIT or 0) > 0)
        elseif r.key == "SPELL_DAMAGE" then
            return (rc.spellDamageTarget or 0) > 0 and (SPELL_DAMAGE_CLASSES[cls] and true or false)
        elseif r.key == "HEALING" then
            return (rc.healingTarget or 0) > 0 and (HEALING_CLASSES[cls] and true or false)
        end

        return true
    end

    local targetNames = {
        [0] = L["Even level (+0)"],
        [2] = L["Dungeon boss (+2)"],
        [3] = L["Raid boss (+3)"],
    }

    function tab:Refresh()
        local s = ns.Scales:GetSelected()
        if not s then return end

        local rows, st, rc, ctx = ns.Caps:GetLiveCapStatus(s)
        st = st or {}
        rc = rc or {}

        local curMode = (s.caps and s.caps.targetMode ~= nil) and s.caps.targetMode or "auto"
        local tOffset = tonumber(rc.targetOffset) or 0
        local tLabel = targetNames[tOffset] or L["Even level (+0)"]
        if curMode == "auto" then
            tLabel = tLabel .. " (" .. L["Automatic"] .. ")"
        end
        local enemyLv = tonumber(rc.enemyLevel) or st.level or 60
        targetBadge:SetText((L["Target: %s (Level %d)"]):format(tLabel, enemyLv))
        FitText(targetBadge, 330, 11)

        -- Filter irrelevant cap bars & dynamically reflow remaining bars without gaps
        local visibleRows = {}
        for _, r in ipairs(rows) do
            if ShouldShowCapRow(r, s, st, rc) then
                visibleRows[#visibleRows + 1] = r
            end
        end

        local numVisible = #visibleRows
        local rowStep = 48

        for i, bar in ipairs(capBars) do
            local r = visibleRows[i]
            if r then
                local col = (i - 1) % 2
                local rowIdx = math.floor((i - 1) / 2)
                bar:SetHeight(42)
                bar:ClearAllPoints()
                bar:SetPoint("TOPLEFT", 6 + col * 320, -4 - rowIdx * rowStep)
                bar:Show()
                bar.title:SetText(r.label)
                FitText(bar.title, 160, 11)
                if r.isResistance then
                    if (r.offset or 0) > 0 then
                        bar.valText:SetText(("%d (+%d) / %d (%s)"):format(
                            math.floor(r.current + 0.5),
                            math.floor(r.offset + 0.5),
                            math.floor(r.cap + 0.5),
                            r.statusText or ""
                        ))
                    else
                        bar.valText:SetText(("%d / %d (%s)"):format(
                            math.floor(r.current + 0.5),
                            math.floor(r.cap + 0.5),
                            r.statusText or ""
                        ))
                    end
                else
                    bar.valText:SetText(("%s / %s%s (%s)"):format(
                        ns.Format(r.current, 1),
                        ns.Format(r.cap, 1),
                        r.unit or "",
                        r.statusText or ""
                    ))
                end
                FitText(bar.valText, 146, 10)
                local pct = (r.cap and r.cap > 0) and math.min(1, math.max(0.02, r.current / r.cap)) or 0.02
                bar.fill:SetWidth(math.max(2, math.floor(bar.barW * pct)))
                if r.state == "HARD" then
                    bar.fill:SetColorTexture(1.0, 0.30, 0.30, 0.95)
                    bar.valText:SetTextColor(1.0, 0.40, 0.40)
                elseif r.state == "SOFT" then
                    bar.fill:SetColorTexture(1.0, 0.72, 0.15, 0.95)
                    bar.valText:SetTextColor(1.0, 0.80, 0.25)
                else
                    bar.fill:SetColorTexture(EMERALD[1], EMERALD[2], EMERALD[3], 0.9)
                    bar.valText:SetTextColor(0.80, 0.92, 0.88)
                end
                bar.detail:SetText(r.detail or "")
                FitText(bar.detail, 306, 9)
                bar.detail:Show()
            else
                bar:Hide()
            end
        end

        local totalRows = math.max(1, math.ceil(numVisible / 2))
        barsScroll.content:SetHeight(math.max(214, totalRows * rowStep + 6))
        barsScroll:UpdateBounds()

        local talList = ns.Talents and ns.Talents:GetActiveTalentList() or {}
        local tParts = {}
        for _, t in ipairs(talList) do
            tParts[#tParts + 1] = ("%s (%d/%d)"):format(t.name, t.rank, t.maxRank)
        end
        local talStr = #tParts > 0 and table.concat(tParts, ", ") or L["Not active"]
        local line = L["Active talents:"] .. " " .. talStr .. "  |  WeaponSkill: +" .. tostring(st.weaponSkillBonus or 0)
        if st.dualWielding and rc.hitKind == "melee" then
            line = line .. "  |  " .. L["Dual-wield auto-detected"]
        end
        if rc.offsetNotes and #rc.offsetNotes > 0 then
            line = line .. "\n|cff88d8ff+ " .. table.concat(rc.offsetNotes, ", ") .. "|r"
        end
        if ctx and ctx.mode == "SNAPSHOT" and ctx.binding then
            local setLabel = ctx.binding.setName or "?"
            local specText = (ctx.snap and ctx.snap.specLabel)
                or (ns.Talents and ns.Talents.FormatSpecLabel and ns.Talents:FormatSpecLabel(ctx.binding.talentGroup, ctx.binding.specLabel))
                or ctx.binding.specLabel or "Spec"
            if ctx.snap and ctx.isFrozen then
                local snapStr = (L["Data captured: %s · %s (Lv %d) - frozen"]):format(setLabel, specText, ctx.snapshotLevel or 0)
                if ctx.levelMismatch then
                    snapStr = snapStr .. "  |cffffb040(" .. (L["Snapshot Lv %d (current Lv %d) - briefly activate set & spec to update."]):format(ctx.snapshotLevel or 0, ctx.currentLevel or 0) .. ")|r"
                end
                line = "|cffffc840" .. snapStr .. "|r\n" .. line
            elseif ctx.snap and ctx.isActive then
                local snapStr = (L["Data captured: %s · %s (Lv %d) - active"]):format(setLabel, specText, ctx.snapshotLevel or 0)
                line = "|cff33ee99" .. snapStr .. "|r\n" .. line
            else
                local snapStr = (L["No data captured yet - activate %s & %s once out of combat"]):format(setLabel, specText)
                line = "|cffff6b4a" .. snapStr .. "|r\n" .. line
            end
        end
        talentLine:SetText(line)

        -- Druid Bear / Dire Bear Form hint
        local w = s.weights or {}
        local isTankMode = ((s.caps and s.caps.tankExpertiseMode == true)
            or (s.isTank == true or s.role == "TANK")) and true or false
        local isTiebreakerArmor = (w.ARMOR == 0.01) and not isTankMode
            and not (s.overrides and s.overrides.ARMOR ~= nil)
        local hasArmorWeight = (not isTiebreakerArmor) and ((w.ARMOR or 0) > 0)
        local formID = ns.PlainNumber and ns.PlainNumber(GetShapeshiftFormID and GetShapeshiftFormID(), 0) or 0
        if ns.class == "DRUID" and (isTankMode or hasArmorWeight) and formID ~= 5 and formID ~= 8 then
            druidBearHint:Show()
        else
            druidBearHint:Hide()
        end

        for _, chk in ipairs(capChecks) do
            chk:SetCheckedState(s.caps and s.caps[chk._capKey])
        end

        local scaleLvlOn = (s.caps == nil) or (s.caps.scalePercentByLevel ~= false)
        scaleLevelChk:SetCheckedState(scaleLvlOn)
        local lvlPct = math.floor((tonumber(rc.levelScaleFactor) or 1.0) * 100 + 0.5)
        scaleLevelChk.text:SetText(("%s (%d%%)"):format(L["Scale % stats by level (< 60)"], lvlPct))
        FitText(scaleLevelChk.text, 318, 11)

        local extraY = 0
        if rc.anyResistWeighted then
            raidResistChk:SetCheckedState(s.caps and s.caps.includeRaidResistBuff)
            raidResistChk:Show()
            extraY = -20
        else
            raidResistChk:Hide()
        end

        targetHdr:ClearAllPoints()
        targetHdr:SetPoint("TOPLEFT", 12, -54 + extraY)
        for idx, btn in ipairs(targetButtons) do
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", 12 + (idx - 1) * 148, -71 + extraY)
            btn:SetSelected(curMode == btn._targetMode, EMERALD)
        end

        hitModeHdr:ClearAllPoints()
        hitModeHdr:SetPoint("TOPLEFT", 12, -104 + extraY)
        local curHitMode = (s.caps and s.caps.hitMode) or "auto"
        for idx, btn in ipairs(hitModeButtons) do
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", 12 + idx * 148, -100 + extraY)
            btn:SetSelected(curHitMode == btn._hitMode, EMERALD)
        end

        -- Class-based Optional Target blocks (Spirit, Spell Damage, Healing)
        local cls = s.class or ns.class
        local showSpirit = (cls ~= "WARRIOR" and cls ~= "ROGUE") or ((w.SPIRIT or 0) > 0)
        local showSpellDmg = SPELL_DAMAGE_CLASSES[cls] and true or false
        local showHealing = HEALING_CLASSES[cls] and true or false

        local curY = -132 + extraY
        local function LayoutTargetBlock(block, visible, liveValue)
            if visible then
                block.frame:Show()
                block.frame:ClearAllPoints()
                block.frame:SetPoint("TOPLEFT", 12, curY)
                local h = math.max(46, 24 + math.max(22, ns.PlainNumber(block.helpLbl:GetStringHeight(), 22)))
                block.frame:SetHeight(h)
                local targetVal = tonumber(s.caps and s.caps[block.capKey]) or 0
                if not block.box:HasFocus() then
                    block.box:SetText(tostring(targetVal))
                end
                if targetVal > 0 then
                    block.curLbl:SetText(("%s %d"):format(L["Current:"], math.floor((liveValue or 0) + 0.5)))
                    block.curLbl:Show()
                else
                    block.curLbl:Hide()
                end
                curY = curY - h - 6
            else
                block.frame:Hide()
            end
        end

        LayoutTargetBlock(spiritBlock, showSpirit, st.spirit or 0)
        LayoutTargetBlock(spellDmgBlock, showSpellDmg, ns.Caps:GetCurrentSpellDamageForScale(s, st))
        LayoutTargetBlock(healingBlock, showHealing, st.healing or 0)

        mechNote:ClearAllPoints()
        mechNote:SetPoint("TOPLEFT", 12, curY)
        local noteH = math.max(28, ns.PlainNumber(mechNote:GetStringHeight(), 28))
        cfgContent:SetHeight(math.max(262, math.abs(curY) + noteH + 10))
        cfgScroll:UpdateBounds()
    end

    return tab
end

local function BuildCompareTab(parent)
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    tab.header = CreateLabel(tab, 14, 1, 1, 1)
    tab.header:SetPoint("TOPLEFT", 4, -4)

    local hint = CreateLabel(tab, 10, 0.72, 0.75, 0.80)
    hint:SetPoint("TOPLEFT", 4, -22)
    hint:SetText(L["Drop an item or paste an item link / ID below, or pick from equipped / bags:"])

    local function MakeSlotBox(x, sideKey, titleText)
        local box = CreateFrame("Frame", nil, tab)
        box:SetSize(296, 106)
        box:SetPoint("TOPLEFT", x, -42)
        StylePanel(box, 0.08, 0.085, 0.11, 1)

        local title = CreateLabel(box, 11, ACCENT[1], ACCENT[2], ACCENT[3])
        title:SetPoint("TOPLEFT", 8, -6)
        title:SetText(titleText)

        local iconBtn = CreateFrame("Button", nil, box)
        iconBtn:SetSize(38, 38)
        iconBtn:SetPoint("TOPLEFT", 8, -24)
        StylePanel(iconBtn, 0.05, 0.055, 0.07, 1)
        local tex = iconBtn:CreateTexture(nil, "ARTWORK")
        tex:SetPoint("TOPLEFT", 2, -2)
        tex:SetPoint("BOTTOMRIGHT", -2, 2)
        iconBtn.tex = tex

        local function AcceptCursor()
            if GetCursorInfo then
                local kind, id, link = GetCursorInfo()
                if kind == "item" and (link or id) then
                    ns.char[sideKey] = link or ("item:" .. tostring(id))
                    ClearCursor()
                    UI:Refresh()
                end
            end
        end
        iconBtn:SetScript("OnReceiveDrag", AcceptCursor)
        iconBtn:SetScript("OnClick", AcceptCursor)
        iconBtn:SetScript("OnEnter", function(self)
            local lnk = ns.char and ns.char[sideKey]
            if lnk then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                pcall(GameTooltip.SetHyperlink, GameTooltip, lnk)
                GameTooltip:Show()
            end
        end)
        iconBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

        local itemName = CreateLabel(box, 11, 0.92, 0.94, 0.98)
        itemName:SetPoint("TOPLEFT", 52, -24)
        itemName:SetWidth(236)

        local scoreSummary = CreateLabel(box, 10, 0.80, 0.85, 0.90)
        scoreSummary:SetPoint("TOPLEFT", 52, -42)
        scoreSummary:SetWidth(236)

        local input = CreateEditBox(box, 128, 20, "LEFT", function(self, txt)
            txt = ns.Trim(txt)
            if txt ~= "" then
                local link = ns.Parser.FullItemString(txt) or (tonumber(txt) and ("item:" .. txt))
                if link then
                    ns.char[sideKey] = link
                    UI:Refresh()
                end
            end
        end)
        input:SetPoint("BOTTOMLEFT", 8, 8)

        local eqPick = CreateFlatButton(box, 72, 20, L["Pick from equipped"], function()
            UI:ShowItemPicker(sideKey, false)
        end)
        eqPick:SetPoint("LEFT", input, "RIGHT", 4, 0)

        local bagPick = CreateFlatButton(box, 72, 20, L["Pick from bags"], function()
            UI:ShowItemPicker(sideKey, true)
        end)
        bagPick:SetPoint("LEFT", eqPick, "RIGHT", 4, 0)

        box.iconBtn = iconBtn
        box.itemName = itemName
        box.scoreSummary = scoreSummary
        box.input = input
        return box
    end

    local leftBox = MakeSlotBox(4, "compareLeft", L["Left item"])
    local rightBox = MakeSlotBox(342, "compareRight", L["Right item"])

    local swapBtn = CreateFlatButton(tab, 90, 22, L["‹ Swap ›"], function()
        local tmp = ns.char.compareLeft
        ns.char.compareLeft = ns.char.compareRight
        ns.char.compareRight = tmp
        UI:Refresh()
    end)
    swapBtn:SetPoint("TOPLEFT", 148, -154)

    local clearBtn = CreateFlatButton(tab, 90, 22, L["Clear"], function()
        ns.char.compareLeft = nil
        ns.char.compareRight = nil
        UI:Refresh()
    end)
    clearBtn:SetPoint("LEFT", swapBtn, "RIGHT", 10, 0)

    local verdictBanner = CreateLabel(tab, 12, EMERALD[1], EMERALD[2], EMERALD[3], "CENTER")
    verdictBanner:SetPoint("TOPLEFT", 4, -182)
    verdictBanner:SetWidth(RIGHT_W - 8)

    local tableScroll = CreateScrollArea(tab, RIGHT_W - 8, (WIN_H - 92) - 242)
    tableScroll:SetPoint("TOPLEFT", 4, -206)
    StylePanel(tableScroll, 0.075, 0.08, 0.105, 1)

    local tableRows = {}

    local function EnsureRow(idx)
        if tableRows[idx] then
            return tableRows[idx]
        end
        local r = CreateFrame("Frame", nil, tableScroll.content)
        r:SetSize(RIGHT_W - 26, 20)
        r:SetPoint("TOPLEFT", 6, -6 - (idx - 1) * 21)

        r.stat = CreateLabel(r, 11, 0.90, 0.92, 0.95)
        r.stat:SetPoint("LEFT", 2, 0)
        r.stat:SetWidth(165)

        r.leftEP = CreateLabel(r, 11, 0.85, 0.88, 0.92, "RIGHT")
        r.leftEP:SetPoint("LEFT", 172, 0)
        r.leftEP:SetWidth(135)

        r.rightEP = CreateLabel(r, 11, 0.85, 0.88, 0.92, "RIGHT")
        r.rightEP:SetPoint("LEFT", 315, 0)
        r.rightEP:SetWidth(135)

        r.diff = CreateLabel(r, 11, 0.95, 0.95, 0.95, "RIGHT")
        r.diff:SetPoint("LEFT", 458, 0)
        r.diff:SetWidth(120)

        tableRows[idx] = r
        return r
    end

    function tab:Refresh()
        local s = ns.Scales:GetSelected()
        if not s then return end
        self.header:SetText((L["Compare items for %s"]):format(ns.Scales.ColorCode(s.colorHex) .. s.name .. "|r"))

        local lLink = ns.char.compareLeft
        local rLink = ns.char.compareRight
        local cmp = ns.Upgrades:CompareItems(lLink, rLink, s)

        local function UpdateBox(box, info, raw, eff)
            if info then
                box.iconBtn.tex:SetTexture(info.icon)
                local hex = ReadableQualityHex(info.quality)
                box.itemName:SetText(hex .. info.name .. "|r")
                box.scoreSummary:SetText(("%s %s  |  %s %s"):format(
                    L["Raw EP"], ns.Format(raw or 0),
                    L["Effective (Cap Delta)"], ns.Format(eff or 0)
                ))
            else
                box.iconBtn.tex:SetTexture(nil)
                box.itemName:SetText(L["Empty slot"])
                box.scoreSummary:SetText("")
            end
        end

        UpdateBox(leftBox, cmp and cmp.leftInfo, cmp and cmp.leftRaw, cmp and cmp.leftEff)
        UpdateBox(rightBox, cmp and cmp.rightInfo, cmp and cmp.rightRaw, cmp and cmp.rightEff)

        for _, row in ipairs(tableRows) do
            row:Hide()
        end

        if not cmp then
            verdictBanner:SetText("")
            tableScroll.content:SetHeight(290)
            tableScroll:UpdateBounds()
            return
        end

        if cmp.diffEff > 0.05 then
            local g = cmp.diffPct and ("+%d%% (+%s EP)"):format(math.floor(cmp.diffPct + 0.5), ns.Format(cmp.diffEff)) or ("+" .. ns.Format(cmp.diffEff) .. " EP")
            verdictBanner:SetText((L["Upgrade: %s"]):format(g))
            verdictBanner:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
        elseif cmp.diffEff < -0.05 then
            local g = cmp.diffPct and ("%d%% (%s EP)"):format(math.floor(cmp.diffPct + 0.5), ns.Format(cmp.diffEff)) or (ns.Format(cmp.diffEff) .. " EP")
            verdictBanner:SetText((L["Downgrade: %s"]):format(g))
            verdictBanner:SetTextColor(1.0, 0.35, 0.35)
        else
            verdictBanner:SetText(L["Equal"])
            verdictBanner:SetTextColor(0.85, 0.88, 0.92)
        end

        local hdr = EnsureRow(1)
        hdr:Show()
        hdr.stat:SetText(L["Stat"])
        hdr.stat:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])
        hdr.leftEP:SetText(L["Left item"] .. " (Eff / Roh)")
        hdr.leftEP:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])
        hdr.rightEP:SetText(L["Right item"] .. " (Eff / Roh)")
        hdr.rightEP:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])
        hdr.diff:SetText(L["Difference"])
        hdr.diff:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])

        local idx = 1
        for _, r in ipairs(cmp.rows) do
            idx = idx + 1
            local uiRow = EnsureRow(idx)
            uiRow:Show()
            uiRow.stat:SetText(r.label)
            uiRow.stat:SetTextColor(0.90, 0.92, 0.95)
            local lCap = r.leftCapped and " |cffffaa40[Cap]|r" or ""
            local rCap = r.rightCapped and " |cffffaa40[Cap]|r" or ""
            uiRow.leftEP:SetText(("%s (%s)%s"):format(ns.Format(r.leftEffEP), ns.Format(r.leftRawEP), lCap))
            uiRow.rightEP:SetText(("%s (%s)%s"):format(ns.Format(r.rightEffEP), ns.Format(r.rightRawEP), rCap))
            local d = r.rightEffEP - r.leftEffEP
            uiRow.diff:SetText((d > 0 and "+" or "") .. ns.Format(d))
            if d > 0.05 then
                uiRow.diff:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
            elseif d < -0.05 then
                uiRow.diff:SetTextColor(1.0, 0.35, 0.35)
            else
                uiRow.diff:SetTextColor(0.70, 0.72, 0.78)
            end
        end

        -- Totals row
        idx = idx + 1
        local tot = EnsureRow(idx)
        tot:Show()
        tot.stat:SetText(L["Cap-Adjusted Score"])
        tot.stat:SetTextColor(1, 1, 1)
        tot.leftEP:SetText(("%s (%s)"):format(ns.Format(cmp.leftEff), ns.Format(cmp.leftRaw)))
        tot.rightEP:SetText(("%s (%s)"):format(ns.Format(cmp.rightEff), ns.Format(cmp.rightRaw)))
        tot.diff:SetText((cmp.diffEff > 0 and "+" or "") .. ns.Format(cmp.diffEff))

        tableScroll.content:SetHeight(math.max(290, idx * 21 + 14))
        tableScroll:UpdateBounds()
    end

    return tab
end

local function BuildOptionsTab(parent)
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    local ttHdr = CreateLabel(tab, 13, ACCENT[1], ACCENT[2], ACCENT[3])
    ttHdr:SetPoint("TOPLEFT", 8, -8)
    ttHdr:SetText(L["Tooltip display"])

    local modeButtons = {}
    local modes = {
        { id = "UPGRADES_ONLY", label = L["Only show upgrades"] },
        { id = "VALUES_AND_UPGRADES", label = L["Show values and upgrades"] },
        { id = "VALUES_ONLY", label = L["Show only values"] },
    }
    for i, m in ipairs(modes) do
        local btn = CreateFlatButton(tab, 185, 24, m.label, function()
            ns.options.tooltipMode = m.id
            ns:Changed(false)
            UI:Refresh()
        end)
        btn:SetPoint("TOPLEFT", 8 + (i - 1) * 195, -30)
        btn._mode = m.id
        modeButtons[#modeButtons + 1] = btn
    end

    local checks = {}
    local optList = {
        { key = "showCurrentValues", label = L["Show current (enchanted) & base values"] },
        { key = "alignRight", label = L["Align tooltip values right"] },
        { key = "blankLine", label = L["Add blank line before values"] },
        { key = "colorTooltipBorder", label = L["Color tooltip border on upgrades"] },
        { key = "healingToDamageFallback", label = L["Healing-to-SpellDamage fallback (1/3)"], wipe = true },
        { key = "showBagArrows", label = L["Bag upgrade arrows"] },
        { key = "showQuestArrows", label = L["Quest reward arrows & gold coin"] },
        { key = "showLootAdvisor", label = L["Loot roll advisor"] },
        { key = "announceUpgrades", label = L["Announce bag upgrades in chat"] },
        { key = "bisDropAlert", label = L["Alert on open BiS drops & loot rolls"] },
        { key = "bisDropSound", label = L["Play sound on open BiS drop alert"] },
        { key = "debug", label = L["Debug mode"] },
    }
    local y = -66
    for _, o in ipairs(optList) do
        local chk = CreateCheckButton(tab, 420, o.label, function()
            ns.options[o.key] = not ns.options[o.key]
            if o.wipe and ns.Parser then
                ns.Parser:Wipe()
            end
            ns:Changed(true)
            UI:Refresh()
        end)
        chk:SetPoint("TOPLEFT", 8, y)
        chk._optKey = o.key
        checks[#checks + 1] = chk
        y = y - 22
    end

    local daggerChk
    if ns.class == "ROGUE" then
        daggerChk = CreateCheckButton(tab, 420, L["Dagger build (main hand only)"], function()
            ns.char.daggers = not ns.char.daggers
            ns:Changed(false)
            UI:Refresh()
        end)
        daggerChk:SetPoint("TOPLEFT", 8, y)
        y = y - 24
    end

    local btnPosHdr = CreateLabel(tab, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    btnPosHdr:SetPoint("TOPLEFT", 8, y - 2)
    btnPosHdr:SetText(L["Character panel button"])

    local posButtons = {}
    local posList = {
        { id = "RIGHT", label = L["Right"] },
        { id = "LEFT", label = L["Left"] },
        { id = "HIDDEN", label = L["Hidden"] },
    }
    for i, p in ipairs(posList) do
        local b = CreateFlatButton(tab, 110, 22, p.label, function()
            ns.options.buttonPosition = p.id
            UI:UpdatePaperDollButton()
            UI:Refresh()
        end)
        b:SetPoint("TOPLEFT", 8 + (i - 1) * 118, y - 22)
        b._pos = p.id
        posButtons[#posButtons + 1] = b
    end

    local backupHdr = CreateLabel(tab, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    backupHdr:SetPoint("TOPLEFT", 8, y - 54)
    backupHdr:SetText(L["Backup & Sync"])

    local exportBackupBtn = CreateFlatButton(tab, 195, 24, L["Export all profiles"], function()
        local out, err = ns.ImportExport:ExportBackup()
        if not out then
            ns.Print(err or L["No custom profiles to export."])
            return
        end
        UI:ShowMultiLineDialog(L["Export all profiles"], L["Copy PawnDynamic backup string (Ctrl+C):"], out, true)
    end)
    exportBackupBtn:SetPoint("TOPLEFT", 8, y - 74)
    FitText(exportBackupBtn.text, 183, 11)

    local importBackupBtn = CreateFlatButton(tab, 195, 24, L["Import backup"], function()
        UI:ShowMultiLineDialog(L["Import backup"], L["Paste PawnDynamic backup string:"], "", false, function(text)
            local ok, res = ns.ImportExport:ImportBackup(text, "rename")
            if not ok then
                return false, res
            end
            ns.Print((L["Imported %d profile(s)."]):format(res.importedCount or 0))
            if res.renamed and #res.renamed > 0 then
                ns.Print((L["Renamed duplicate(s): %s"]):format(table.concat(res.renamed, ", ")))
            end
            UI:Refresh()
        end)
    end)
    importBackupBtn:SetPoint("LEFT", exportBackupBtn, "RIGHT", 10, 0)
    FitText(importBackupBtn.text, 183, 11)

    -- Framed Box: Diagnostics & Tools
    local diagPanel = CreateFrame("Frame", nil, tab)
    diagPanel:SetPoint("TOPLEFT", 8, y - 108)
    diagPanel:SetSize(RIGHT_W - 16, 146)
    StylePanel(diagPanel, 0.08, 0.085, 0.11, 1)

    local diagHdr = CreateLabel(diagPanel, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    diagHdr:SetPoint("TOPLEFT", 12, -8)
    diagHdr:SetText(L["Diagnostics & Tools"])

    local dumpFeedback = CreateLabel(diagPanel, 10, 0.45, 0.92, 0.88)
    dumpFeedback:SetPoint("TOPLEFT", 12, -88)
    dumpFeedback:SetWidth(RIGHT_W - 40)
    dumpFeedback:SetWordWrap(false)
    dumpFeedback:Hide()

    local toolDefs = {
        { label = L["Status"], fn = function()
            if ns.PrintStatus then ns.PrintStatus() end
        end },
        { label = L["Bag scan"], fn = function()
            if ns.Bags and ns.Bags.PrintScanReport then ns.Bags:PrintScanReport() end
        end },
        { label = L["Spec diagnostics"], fn = function()
            if ns.PrintSpecDump then ns.PrintSpecDump() end
        end },
        { label = L["Clear caches"], fn = function()
            if ns.Parser then ns.Parser:Wipe() end
            if ns.Talents then ns.Talents:Refresh() end
            if ns.Scales then ns.Scales:OnTalentsChanged() end
            ns:Changed(true)
            ns.Print(L["Caches cleared and data refreshed."])
            UI:Refresh()
        end },
        { label = L["Create dump"], fn = function()
            local count = (ns.Parser and ns.Parser.DumpAll and ns.Parser:DumpAll(true)) or 0
            dumpFeedback:SetText((L["Dump created (%d items) - will be written to disk after /reload."]):format(count))
            dumpFeedback:Show()
        end },
        { label = L["Reload UI (/reload)"], fn = function()
            if type(_G.ReloadUI) == "function" then _G.ReloadUI() end
        end },
    }

    local tBtnW, tBtnH, tGap = 207, 24, 8
    for idx, td in ipairs(toolDefs) do
        local row = math.floor((idx - 1) / 3)
        local col = (idx - 1) % 3
        local b = CreateFlatButton(diagPanel, tBtnW, tBtnH, td.label, td.fn)
        b:SetPoint("TOPLEFT", 12 + col * (tBtnW + tGap), -28 - row * 30)
        FitText(b.text, tBtnW - 10, 11)
    end

    local SAVEDVARS_DIR = "...\\World of Warcraft\\_forever_\\WTF\\Account\\<ACCOUNT>\\SavedVariables\\"
    local pathHint = CreateLabel(diagPanel, 11, 0.78, 0.83, 0.88)
    pathHint:SetPoint("TOPLEFT", 12, -108)
    pathHint:SetWidth(RIGHT_W - 40)
    pathHint:SetWordWrap(true)
    pathHint:SetText((L["SavedVariables folder: %s"]):format(SAVEDVARS_DIR))

    function tab:Refresh()
        for _, btn in ipairs(modeButtons) do
            btn:SetSelected(ns.options.tooltipMode == btn._mode, ACCENT)
        end
        for _, chk in ipairs(checks) do
            chk:SetCheckedState(ns.options[chk._optKey])
        end
        if daggerChk then
            daggerChk:SetCheckedState(ns.char.daggers)
        end
        for _, b in ipairs(posButtons) do
            b:SetSelected(ns.options.buttonPosition == b._pos, EMERALD)
        end
    end

    return tab
end

local function BuildAboutTab(parent)
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    local hdr = CreateLabel(tab, 15, ACCENT[1], ACCENT[2], ACCENT[3])
    hdr:SetPoint("TOPLEFT", 8, -6)
    hdr:SetText("PawnDynamic  v" .. ns.version .. "  (WoW Classic Forever - Interface 16001)")

    local credits = CreateLabel(tab, 10, 0.72, 0.76, 0.82)
    credits:SetPoint("TOPLEFT", 8, -26)
    credits:SetText(L["ABOUT_CREDITS"])

    local scroll = CreateScrollArea(tab, RIGHT_W - 8, (WIN_H - 92) - 48)
    scroll:SetPoint("TOPLEFT", 4, -44)

    local BOX_W = RIGHT_W - 24

    -- Box 1: Core Features
    local featBox = CreateFrame("Frame", nil, scroll.content)
    featBox:SetWidth(BOX_W)
    StylePanel(featBox, 0.08, 0.085, 0.11, 1)

    local featHdr = CreateLabel(featBox, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    featHdr:SetPoint("TOPLEFT", 12, -10)
    featHdr:SetText(L["ABOUT_BOX_FEATURES"])

    local featBody = CreateLabel(featBox, 10, 0.86, 0.88, 0.92)
    featBody:SetPoint("TOPLEFT", 12, -30)
    featBody:SetWidth(BOX_W - 24)
    featBody:SetWordWrap(true)
    featBody:SetJustifyV("TOP")
    featBody:SetText(
        "• " .. L["ABOUT_FEAT_CAPS"] .. "\n"
        .. "• " .. L["ABOUT_FEAT_TALENTS"] .. "\n"
        .. "• " .. L["ABOUT_FEAT_SNAPSHOT"] .. "\n"
        .. "• " .. L["ABOUT_FEAT_ENCHANTS"] .. "\n"
        .. "• " .. L["ABOUT_FEAT_PAWN"]
    )

    -- Box 2: Target Enemy Level & Cap Overview Table
    local capBox = CreateFrame("Frame", nil, scroll.content)
    capBox:SetWidth(BOX_W)
    StylePanel(capBox, 0.08, 0.085, 0.11, 1)

    local capHdr = CreateLabel(capBox, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    capHdr:SetPoint("TOPLEFT", 12, -10)
    capHdr:SetText(L["ABOUT_BOX_CAPS"])

    local tblW = BOX_W - 24
    local tblCols = {
        { x = 8,   w = 248, justify = "LEFT" },
        { x = 262, w = 112, justify = "CENTER" },
        { x = 380, w = 112, justify = "CENTER" },
        { x = 498, w = 123, justify = "CENTER" },
    }
    local tblRows = {
        { isHeader = true, vals = { L["Stat"], "+0", "+2", L["ABOUT_TBL_BOSS"] } },
        { vals = { L["ABOUT_TBL_HIT"],       "5%",         "6%",         "8%" } },
        { vals = { L["ABOUT_TBL_SPELLHIT"],  "4%",         "6%",         "17%" } }, -- Matches Caps.lua HIT_CAPS_BY_OFFSET[3].spell (Classic Forever removed 1% miss floor)
        { vals = { L["ABOUT_TBL_DEFENSE"],   "Lv*5 + 125", "Lv*5 + 135", "Lv*5 + 140" } },
        { vals = { L["ABOUT_TBL_EXPERTISE"], "5% (14%)",   "5.5% (14%)", "6.5% (14%)" } },
        { vals = { L["ABOUT_TBL_AVOIDANCE"], "100.0%",     "101.6%",     "102.4%" } },
        { vals = { L["ABOUT_TBL_ARMOR"],     "75% DR",     "75% DR",     "75% DR" } },
    }

    for rIdx, rowDef in ipairs(tblRows) do
        local rowF = CreateFrame("Frame", nil, capBox)
        rowF:SetSize(tblW, 22)
        rowF:SetPoint("TOPLEFT", 12, -32 - (rIdx - 1) * 23)
        local bg = rowF:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        if rowDef.isHeader then
            bg:SetColorTexture(0.11, 0.15, 0.21, 0.90)
        else
            bg:SetColorTexture(0.06, 0.065, 0.085, (rIdx % 2 == 0) and 0.65 or 0.35)
        end
        for cIdx, col in ipairs(tblCols) do
            local txtR, txtG, txtB = 0.88, 0.90, 0.94
            if rowDef.isHeader then
                txtR, txtG, txtB = ACCENT[1], ACCENT[2], ACCENT[3]
            elseif cIdx == 4 then
                txtR, txtG, txtB = EMERALD[1], EMERALD[2], EMERALD[3]
            end
            local fs = CreateLabel(rowF, rowDef.isHeader and 11 or 10, txtR, txtG, txtB, col.justify)
            fs:SetPoint("LEFT", col.x, 0)
            fs:SetWidth(col.w)
            fs:SetText(rowDef.vals[cIdx])
            FitText(fs, col.w - 4, rowDef.isHeader and 11 or 10)
        end
    end

    local capNotes = CreateLabel(capBox, 10, 0.76, 0.80, 0.86)
    capNotes:SetPoint("TOPLEFT", 12, -198)
    capNotes:SetWidth(tblW)
    capNotes:SetWordWrap(true)
    capNotes:SetJustifyV("TOP")
    capNotes:SetText(
        "• " .. L["ABOUT_CAP_REDUCTION"] .. "\n"
        .. "• " .. L["ABOUT_CAP_AVOIDANCE"] .. "\n"
        .. "• " .. L["ABOUT_CAP_DRUID"]
    )

    -- Box 3: Slash Commands
    local cmdBox = CreateFrame("Frame", nil, scroll.content)
    cmdBox:SetWidth(BOX_W)
    StylePanel(cmdBox, 0.08, 0.085, 0.11, 1)

    local cmdHdr = CreateLabel(cmdBox, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    cmdHdr:SetPoint("TOPLEFT", 12, -10)
    cmdHdr:SetText(L["ABOUT_BOX_COMMANDS"])

    local cmdHint = CreateLabel(cmdBox, 10, 0.45, 0.92, 0.88)
    cmdHint:SetPoint("TOPLEFT", 12, -28)
    cmdHint:SetWidth(BOX_W - 24)
    cmdHint:SetWordWrap(true)
    cmdHint:SetText(L["ABOUT_CMD_OPTIONS_HINT"])

    local cmdBody = CreateLabel(cmdBox, 10, 0.86, 0.88, 0.92)
    cmdBody:SetPoint("TOPLEFT", 12, -48)
    cmdBody:SetWidth(BOX_W - 24)
    cmdBody:SetWordWrap(true)
    cmdBody:SetJustifyV("TOP")
    cmdBody:SetText(
        "• " .. L["ABOUT_CMD_PD"] .. "\n"
        .. "• " .. L["ABOUT_CMD_STATUS"] .. "\n"
        .. "• " .. L["ABOUT_CMD_SCAN"] .. "\n"
        .. "• " .. L["ABOUT_CMD_SPECDUMP"] .. "\n"
        .. "• " .. L["ABOUT_CMD_DEBUG"] .. "\n"
        .. "• " .. L["ABOUT_CMD_DUMP"] .. "\n"
        .. "• " .. L["ABOUT_CMD_REFRESH"]
    )

    local function LayoutBoxes()
        local yOff = -4
        local featTextH = math.max(90, math.ceil(ns.PlainNumber(featBody:GetStringHeight(), 90)))
        local featH = 30 + featTextH + 12
        featBox:ClearAllPoints()
        featBox:SetPoint("TOPLEFT", 4, yOff)
        featBox:SetHeight(featH)
        yOff = yOff - featH - 10

        local notesH = math.max(56, math.ceil(ns.PlainNumber(capNotes:GetStringHeight(), 56)))
        local capH = 198 + notesH + 12
        capBox:ClearAllPoints()
        capBox:SetPoint("TOPLEFT", 4, yOff)
        capBox:SetHeight(capH)
        yOff = yOff - capH - 10

        local hintH = math.max(14, math.ceil(ns.PlainNumber(cmdHint:GetStringHeight(), 14)))
        cmdBody:ClearAllPoints()
        cmdBody:SetPoint("TOPLEFT", 12, -28 - hintH - 6)
        local cmdTextH = math.max(96, math.ceil(ns.PlainNumber(cmdBody:GetStringHeight(), 96)))
        local cmdH = 28 + hintH + 6 + cmdTextH + 12
        cmdBox:ClearAllPoints()
        cmdBox:SetPoint("TOPLEFT", 4, yOff)
        cmdBox:SetHeight(cmdH)
        yOff = yOff - cmdH - 8

        scroll.content:SetHeight(math.max(548, -yOff))
        scroll:UpdateBounds()
    end

    LayoutBoxes()
    function tab:Refresh()
        LayoutBoxes()
    end
    return tab
end

------------------------------------------------------------------------
-- Tab 5: Enchants (Cap-Delta Aware Top Enchants per Slot)
------------------------------------------------------------------------

local function BuildEnchantsTab(parent)
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()
    tab.activeSlot = "ALL"

    tab.header = CreateLabel(tab, 14, 1, 1, 1)
    tab.header:SetPoint("TOPLEFT", 4, -4)

    tab.sub = CreateLabel(tab, 10, 0.72, 0.78, 0.85)
    tab.sub:SetPoint("TOPLEFT", 4, -24)
    tab.sub:SetWidth(RIGHT_W - 12)

    local slotButtons = {}
    local filterKeys = { { key = "ALL", label = L["All slots"] } }
    if ns.Enchants and ns.Enchants.GetSlots then
        for _, slotDef in ipairs(ns.Enchants:GetSlots()) do
            filterKeys[#filterKeys + 1] = { key = slotDef.key, label = L[slotDef.labelKey] or slotDef.labelKey }
        end
    end

    local btnW, btnGap = 110, 4
    for idx, sk in ipairs(filterKeys) do
        local row = math.floor((idx - 1) / 8)
        local col = (idx - 1) % 8
        local btn = CreateFlatButton(tab, btnW, 22, sk.label, function()
            tab.activeSlot = sk.key
            tab:Refresh()
        end)
        btn:SetPoint("TOPLEFT", 4 + col * (btnW + btnGap), -44 - row * 26)
        btn._slotKey = sk.key
        FitText(btn.text, btnW - 8, 10)
        slotButtons[#slotButtons + 1] = btn
    end

    local scroll = CreateScrollArea(tab, RIGHT_W - 8, (WIN_H - 92) - 106)
    scroll:SetPoint("TOPLEFT", 4, -100)
    StylePanel(scroll, 0.045, 0.05, 0.07, 1)

    local rows = {}

    local function GetRow(i)
        if rows[i] then
            return rows[i]
        end
        local r = CreateFrame("Frame", nil, scroll.content)
        r:SetSize(RIGHT_W - 26, 36)
        r.bg = r:CreateTexture(nil, "BACKGROUND")
        r.bg:SetAllPoints()
        r.left = CreateLabel(r, 12, 1.0, 1.0, 1.0)
        r.left:SetPoint("TOPLEFT", 6, -4)
        r.left:SetWidth(240)
        if r.left.SetJustifyV then r.left:SetJustifyV("TOP") end
        if r.left.SetWordWrap then r.left:SetWordWrap(false) end

        r.mid = CreateLabel(r, 11, 0.92, 0.94, 0.96)
        r.mid:SetPoint("TOPLEFT", 256, -4)
        r.mid:SetWidth(264)
        if r.mid.SetJustifyV then r.mid:SetJustifyV("TOP") end
        if r.mid.SetWordWrap then r.mid:SetWordWrap(true) end

        r.right = CreateLabel(r, 11, EMERALD[1], EMERALD[2], EMERALD[3], "RIGHT")
        r.right:SetPoint("TOPRIGHT", -6, -4)
        r.right:SetWidth(124)
        if r.right.SetJustifyV then r.right:SetJustifyV("TOP") end

        r.origin = CreateLabel(r, 10, 0.56, 0.64, 0.74)
        r.origin:SetPoint("TOPLEFT", 20, -21)
        r.origin:SetWidth(230)
        if r.origin.SetJustifyV then r.origin:SetJustifyV("TOP") end
        if r.origin.SetWordWrap then r.origin:SetWordWrap(false) end

        rows[i] = r
        return r
    end

    function tab:Refresh()
        if not ns.Enchants or not ns.Scales then
            return
        end
        local curScale = ns.Scales:GetSelected()
        if not curScale then
            return
        end
        local color = ns.Scales.ColorCode(curScale.colorHex)
        self.header:SetText((L["Enchant Advisor for %s"]):format(color .. curScale.name .. "|r"))

        local ctx = ns.Caps and ns.Caps.GetEffectiveContextForScale and ns.Caps:GetEffectiveContextForScale(curScale)
        local subText = L["Top enchants by current Cap-Delta EP:"]
        if ctx and ctx.mode == "SNAPSHOT" and ctx.binding then
            local setName = tostring(ctx.binding.setName or "?")
            local snapColor = "|cffff6b4d"
            if ctx.isFrozen then
                snapColor = "|cffffc740"
            elseif ctx.snap then
                snapColor = "|cff33ff99"
            end
            subText = subText .. "  " .. snapColor .. "[" .. (L["Snapshot: %s"]):format(setName) .. "]|r"
        end
        self.sub:SetText(subText)

        for _, b in ipairs(slotButtons) do
            b:SetSelected(b._slotKey == self.activeSlot, ACCENT)
        end
        for _, r in ipairs(rows) do
            r:Hide()
        end

        local topN = (self.activeSlot == "ALL") and 3 or 10
        local groups = ns.Enchants:GetRecommendations(curScale, topN, self.activeSlot)
        local rowIdx = 0
        local y = -6

        if #groups == 0 then
            rowIdx = 1
            local emptyRow = GetRow(1)
            emptyRow:ClearAllPoints()
            emptyRow:SetPoint("TOPLEFT", 6, -12)
            emptyRow:SetHeight(22)
            emptyRow.bg:SetColorTexture(0, 0, 0, 0)
            emptyRow.left:ClearAllPoints()
            emptyRow.left:SetPoint("LEFT", 6, 0)
            emptyRow.left:SetWidth(RIGHT_W - 44)
            emptyRow.left:SetFont(FONT, 11, "")
            emptyRow.left:SetText(L["No matching enchants for this profile."])
            emptyRow.left:SetTextColor(0.70, 0.74, 0.80)
            emptyRow.mid:SetText("")
            emptyRow.right:SetText("")
            emptyRow.origin:SetText("")
            emptyRow.origin:Hide()
            emptyRow:Show()
            y = -40
        else
            for _, g in ipairs(groups) do
                rowIdx = rowIdx + 1
                local hdr = GetRow(rowIdx)
                hdr:ClearAllPoints()
                hdr:SetPoint("TOPLEFT", 6, y)
                hdr:SetHeight(22)
                hdr.bg:SetColorTexture(0.10, 0.14, 0.20, 0.85)
                hdr.left:ClearAllPoints()
                hdr.left:SetPoint("LEFT", 6, 0)
                hdr.left:SetWidth(420)
                hdr.left:SetFont(FONT, 11, "")
                hdr.left:SetText("|cff00d1ff" .. tostring(g.slotLabel) .. "|r")
                hdr.mid:SetText("")
                hdr.right:SetText("")
                hdr.origin:SetText("")
                hdr.origin:Hide()
                hdr:Show()
                y = y - 24

                for rank, item in ipairs(g.items) do
                    rowIdx = rowIdx + 1
                    local r = GetRow(rowIdx)
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", 6, y)
                    r.bg:SetColorTexture(0.06, 0.065, 0.085, (rank % 2 == 1) and 0.65 or 0.35)
                    r.left:ClearAllPoints()
                    r.left:SetPoint("TOPLEFT", 6, -4)
                    r.left:SetWidth(240)
                    r.left:SetText(("%d. %s"):format(rank, item.name))
                    if rank == 1 then
                        r.left:SetTextColor(1.0, 0.88, 0.45)
                    else
                        r.left:SetTextColor(1.0, 1.0, 1.0)
                    end
                    FitText(r.left, 238, 12)

                    r.mid:SetFont(FONT, 11, "")
                    r.mid:SetTextColor(0.92, 0.94, 0.96)
                    r.mid:SetText(item.statsText ~= "" and item.statsText or "-")

                    local scoreStr = "+" .. ns.Format(item.effectiveEP) .. " EP"
                    if item.anyCapped and item.rawEP > item.effectiveEP + 0.05 then
                        scoreStr = ("+%s (%s) |cffffaa40[Cap]|r"):format(ns.Format(item.effectiveEP), ns.Format(item.rawEP))
                    end
                    r.right:SetText(scoreStr)
                    FitText(r.right, 122, 11)

                    local midH = math.max(15, math.ceil(ns.PlainNumber(r.mid:GetStringHeight(), 15)))
                    local originText = (item.entry and ns.Enchants and ns.Enchants.GetLocalizedOrigin and ns.Enchants:GetLocalizedOrigin(item.entry)) or ""
                    r.origin:ClearAllPoints()
                    r.origin:SetPoint("TOPLEFT", 20, -21)
                    r.origin:SetWidth(230)
                    r.origin:SetTextColor(0.56, 0.64, 0.74)
                    r.origin:SetText(originText ~= "" and ("› " .. originText) or "")
                    FitText(r.origin, 228, 10)
                    r.origin:Show()

                    local rowH = math.max(36, 4 + midH + 6)
                    r:SetHeight(rowH)
                    r:Show()
                    y = y - (rowH + 2)
                end
                y = y - 4
            end
        end

        scroll.content:SetHeight(math.max(492, -y + 10))
        scroll:UpdateBounds()
    end

    return tab
end

local function BuildBiSPlannerTab(parent)
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()
    tab.subView = "EQUIP" -- "EQUIP" or "RECIPES"
    tab.selectedSlot = 1
    tab.pickerMode = "ITEM" -- "ITEM" or "ENCHANT"
    tab.activeCategory = "ALL"
    tab.searchText = ""
    tab.recipeSearch = ""

    local QualityRGB = ReadableQualityRGB

    local function ShowItemTooltip(owner, itemID, extraLine, extraR, extraG, extraB)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        if itemID and itemID > 0 then
            pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(itemID))
        end
        if extraLine and extraLine ~= "" then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(extraLine, extraR or 0.72, extraG or 0.78, extraB or 0.85, true)
        end
        GameTooltip:Show()
    end

    -- Missing PawnDynamic_Data Fallback Panel
    local missingBox = CreateFrame("Frame", nil, tab)
    missingBox:SetSize(RIGHT_W - 24, 160)
    missingBox:SetPoint("CENTER", 0, 20)
    StylePanel(missingBox, 0.08, 0.085, 0.11, 1)
    missingBox:SetBorderColor(1.0, 0.65, 0.25, 0.9)
    missingBox:Hide()

    local missingTitle = CreateLabel(missingBox, 14, 1.0, 0.78, 0.30, "CENTER")
    missingTitle:SetPoint("TOP", 0, -24)
    missingTitle:SetWidth(RIGHT_W - 60)
    missingTitle:SetText(L["BIS_DATA_MISSING_TITLE"])

    local missingDesc = CreateLabel(missingBox, 11, 0.82, 0.86, 0.92, "CENTER")
    missingDesc:SetPoint("TOP", 0, -54)
    missingDesc:SetWidth(RIGHT_W - 64)
    if missingDesc.SetWordWrap then missingDesc:SetWordWrap(true) end
    missingDesc:SetText(L["BIS_DATA_MISSING_DESC"])

    local retryBtn = CreateFlatButton(missingBox, 130, 26, L["Retry"], function()
        if ns.BiSPlanner then
            ns.BiSPlanner.loadError = nil
        end
        tab:Refresh()
    end)
    retryBtn:SetPoint("BOTTOM", 0, 18)

    -- Main Container (visible once PawnDynamic_Data is loaded)
    local mainBox = CreateFrame("Frame", nil, tab)
    mainBox:SetAllPoints()

    -- Header Bar: Profile Switcher & CRUD
    local profLabel = CreateLabel(mainBox, 11, 0.78, 0.82, 0.88)
    profLabel:SetPoint("TOPLEFT", 6, -10)
    profLabel:SetText(L["BiS Profile:"])

    local profDropBtn = CreateFlatButton(mainBox, 210, 22, "", nil)
    profDropBtn:SetPoint("TOPLEFT", 82, -5)
    profDropBtn.text:ClearAllPoints()
    profDropBtn.text:SetPoint("LEFT", 8, 0)
    profDropBtn.text:SetPoint("RIGHT", -18, 0)
    profDropBtn.text:SetJustifyH("LEFT")
    local profArrow = CreateLabel(profDropBtn, 10, ACCENT[1], ACCENT[2], ACCENT[3], "RIGHT")
    profArrow:SetPoint("RIGHT", -6, 0)
    profArrow:SetText("v")

    local profMenu = CreateFrame("Frame", nil, mainBox)
    profMenu:SetFrameLevel(mainBox:GetFrameLevel() + 45)
    profMenu:SetPoint("TOPLEFT", profDropBtn, "BOTTOMLEFT", 0, -2)
    profMenu:SetWidth(220)
    StylePanel(profMenu, 0.06, 0.065, 0.09, 0.99)
    profMenu:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
    profMenu:Hide()
    local profMenuBtns = {}

    local function PopulateProfileMenu()
        for _, b in ipairs(profMenuBtns) do b:Hide() end
        local list = ns.BiSPlanner and ns.BiSPlanner:GetProfiles() or {}
        local active = ns.BiSPlanner and ns.BiSPlanner:GetActiveProfile()
        local yOff = -4
        for idx, p in ipairs(list) do
            local b = profMenuBtns[idx]
            if not b then
                b = CreateFlatButton(profMenu, 212, 22, "", nil)
                b.text:ClearAllPoints()
                b.text:SetPoint("LEFT", 8, 0)
                b.text:SetPoint("RIGHT", -8, 0)
                b.text:SetJustifyH("LEFT")
                profMenuBtns[idx] = b
            end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", 4, yOff)
            b.text:SetText(p.name)
            FitText(b.text, 172, 11)
            b:SetSelected(active and active.id == p.id, EMERALD)
            b:SetScript("OnClick", function()
                ns.BiSPlanner:SetActiveProfile(p.id)
                profMenu:Hide()
                tab:Refresh()
            end)
            b:Show()
            yOff = yOff - 24
        end
        profMenu:SetHeight(-yOff + 4)
    end

    profDropBtn:SetScript("OnClick", function()
        if profMenu:IsShown() then
            profMenu:Hide()
        else
            PopulateProfileMenu()
            profMenu:Show()
        end
    end)

    local newBisBtn = CreateFlatButton(mainBox, 72, 22, L["New"], function()
        profMenu:Hide()
        UI:ShowPrompt(L["New BiS Profile"], L["Enter name for the new BiS profile:"], "", function(val)
            local ok, res = ns.BiSPlanner:CreateProfile(val)
            if not ok then
                return false, res
            end
            tab:Refresh()
        end)
    end)
    newBisBtn:SetPoint("LEFT", profDropBtn, "RIGHT", 6, 0)

    local copyBisBtn = CreateFlatButton(mainBox, 76, 22, L["Copy"], function()
        profMenu:Hide()
        local active = ns.BiSPlanner:GetActiveProfile()
        if not active then return end
        UI:ShowPrompt(L["Duplicate BiS Profile"], L["Enter name for the copied BiS profile:"], active.name .. " 2", function(val)
            local ok, res = ns.BiSPlanner:DuplicateProfile(active.id, val)
            if not ok then
                return false, res
            end
            tab:Refresh()
        end)
    end)
    copyBisBtn:SetPoint("LEFT", newBisBtn, "RIGHT", 4, 0)

    local renBisBtn = CreateFlatButton(mainBox, 92, 22, L["Rename"], function()
        profMenu:Hide()
        local active = ns.BiSPlanner:GetActiveProfile()
        if not active then return end
        UI:ShowPrompt(L["Rename BiS Profile"], L["Enter new name for the BiS profile:"], active.name, function(val)
            local ok, res = ns.BiSPlanner:RenameProfile(active.id, val)
            if not ok then
                return false, res
            end
            tab:Refresh()
        end)
    end)
    renBisBtn:SetPoint("LEFT", copyBisBtn, "RIGHT", 4, 0)

    local delBisBtn = CreateFlatButton(mainBox, 76, 22, L["Delete"], function()
        profMenu:Hide()
        local active = ns.BiSPlanner:GetActiveProfile()
        if not active then return end
        local confirmWord = L["DELETE_CONFIRM_WORD"]
        if not confirmWord or confirmWord == "DELETE_CONFIRM_WORD" then
            confirmWord = "DELETE"
        end
        local prompt = (L["Type \"%s\" to permanently delete profile \"%s\":"]):format(confirmWord, active.name)
        UI:ShowPrompt(L["Delete BiS Profile"], prompt, "", function(val)
            if ns.Lower(ns.Trim(val or "")) ~= ns.Lower(ns.Trim(confirmWord)) then
                return false, (L["Type \"%s\" to confirm deletion:"]):format(confirmWord)
            end
            ns.BiSPlanner:DeleteProfile(active.id)
            tab:Refresh()
        end, confirmWord)
    end)
    delBisBtn:SetPoint("LEFT", renBisBtn, "RIGHT", 4, 0)

    local importBisBtn = CreateFlatButton(mainBox, 78, 22, L["Import"], function()
        profMenu:Hide()
        UI:ShowMultiLineDialog(L["Import BiS Profile"], L["Paste a PawnDynamicBiS string below:"], "", false, function(val)
            local ok, res = ns.BiSPlanner:ImportProfile(val, false)
            if not ok then
                if type(res) == "string" and res:sub(1, 15) == "CLASS_MISMATCH:" then
                    local importedCls = res:sub(16)
                    local maleNames = _G.LOCALIZED_CLASS_NAMES_MALE or {}
                    local locImp = maleNames[importedCls] or importedCls
                    local locPlayer = maleNames[ns.class] or (ns.class or "")
                    local msg = (L["This BiS profile is for %s, but your character is %s. Import anyway?"]):format(locImp, locPlayer)
                    ns.After(0.01, function()
                        UI:ShowConfirm(L["Class mismatch"], msg, L["Import"], function()
                            local ok2, res2 = ns.BiSPlanner:ImportProfile(val, true)
                            if not ok2 then
                                return false, res2
                            end
                            tab:Refresh()
                        end)
                    end)
                    return true
                end
                return false, res
            end
            tab:Refresh()
        end)
    end)
    importBisBtn:SetPoint("LEFT", delBisBtn, "RIGHT", 8, 0)

    local exportBisBtn = CreateFlatButton(mainBox, 78, 22, L["Export"], function()
        profMenu:Hide()
        local active = ns.BiSPlanner:GetActiveProfile()
        if not active then return end
        local str, err = ns.BiSPlanner:ExportProfile(active.id)
        if not str then
            if ns.Print then ns.Print(err or "Export failed") end
            return
        end
        UI:ShowMultiLineDialog(L["Export BiS Profile"], L["Press Ctrl+C to copy this BiS profile string:"], str, true)
    end)
    exportBisBtn:SetPoint("LEFT", importBisBtn, "RIGHT", 4, 0)

    -- Header Row 2: Sub-view toggle + active Scale badge
    local subEquipBtn = CreateFlatButton(mainBox, 132, 22, L["Equipment"], function()
        profMenu:Hide()
        tab.subView = "EQUIP"
        tab:Refresh()
    end)
    subEquipBtn:SetPoint("TOPLEFT", 6, -32)

    local subRecipesBtn = CreateFlatButton(mainBox, 132, 22, L["Recipes"], function()
        profMenu:Hide()
        tab.subView = "RECIPES"
        if UI.HideBiSPicker then UI:HideBiSPicker() end
        tab:Refresh()
    end)
    subRecipesBtn:SetPoint("LEFT", subEquipBtn, "RIGHT", 6, 0)

    local openChecklistBtn = CreateFlatButton(mainBox, 146, 22, L["Open Checklist"], function()
        profMenu:Hide()
        if ns.Checklist and ns.Checklist.Toggle then
            ns.Checklist:Toggle()
        end
    end)
    openChecklistBtn:SetPoint("LEFT", subRecipesBtn, "RIGHT", 6, 0)

    local scaleInfoLabel = CreateLabel(mainBox, 11, 0.80, 0.85, 0.92, "RIGHT")
    scaleInfoLabel:SetPoint("TOPRIGHT", -8, -36)
    scaleInfoLabel:SetWidth(380)

    --------------------------------------------------------------------
    -- Sub-View 1: True 3-Column Paperdoll + Central Planned Stats Panel
    --------------------------------------------------------------------
    local VIEW_H = WIN_H - 92 - 62
    local equipView = CreateFrame("Frame", nil, mainBox)
    equipView:SetPoint("TOPLEFT", 4, -58)
    equipView:SetPoint("BOTTOMRIGHT", -4, 4)

    -- Exact 17-slot Paperdoll placement matching 3-column layout:
    -- Left 8 slots (col LEFT), Right 7 mirrored slots (col RIGHT), Bottom Center 2 weapons (col BOTTOM)
    local PAPERDOLL_POS = {
        [1]  = { col = "LEFT",   row = 1 }, -- Head
        [2]  = { col = "LEFT",   row = 2 }, -- Neck
        [3]  = { col = "LEFT",   row = 3 }, -- Shoulder
        [15] = { col = "LEFT",   row = 4 }, -- Back
        [5]  = { col = "LEFT",   row = 5 }, -- Chest
        [9]  = { col = "LEFT",   row = 6 }, -- Wrist
        [10] = { col = "LEFT",   row = 7 }, -- Hands
        [6]  = { col = "LEFT",   row = 8 }, -- Waist
        [7]  = { col = "RIGHT",  row = 1 }, -- Legs
        [8]  = { col = "RIGHT",  row = 2 }, -- Feet
        [11] = { col = "RIGHT",  row = 3 }, -- Finger 1
        [12] = { col = "RIGHT",  row = 4 }, -- Finger 2
        [13] = { col = "RIGHT",  row = 5 }, -- Trinket 1
        [14] = { col = "RIGHT",  row = 6 }, -- Trinket 2
        [18] = { col = "RIGHT",  row = 7 }, -- Ranged / Relic
        [16] = { col = "BOTTOM", row = 1 }, -- Main Hand
        [17] = { col = "BOTTOM", row = 2 }, -- Off Hand
    }

    local slotButtons = {}
    local slotButtonsByInv = {}
    local function GetSlotButton(idx, slotDef)
        if slotButtons[idx] then
            return slotButtons[idx]
        end
        local pos = PAPERDOLL_POS[slotDef.invSlot] or { col = "LEFT", row = 1 }
        local isRight = (pos.col == "RIGHT")
        local isBottom = (pos.col == "BOTTOM")
        local btnW = isBottom and 211 or 244
        local btnH = isRight and 77 or 68

        local b = CreateFrame("Button", nil, equipView)
        b:SetSize(btnW, btnH)
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        StylePanel(b, 0.065, 0.072, 0.095, 1)

        if pos.col == "LEFT" then
            b:SetPoint("TOPLEFT", 0, -2 - (pos.row - 1) * 73)
        elseif isRight then
            b:SetPoint("TOPLEFT", 685, -2 - (pos.row - 1) * 83)
        else
            b:SetPoint("TOPLEFT", 250 + (pos.row - 1) * 218, -513)
        end

        b.iconBox = CreateFrame("Frame", nil, b)
        b.iconBox:SetSize(44, 44)
        StylePanel(b.iconBox, 0.04, 0.045, 0.06, 1)
        b.icon = b.iconBox:CreateTexture(nil, "ARTWORK")
        b.icon:SetPoint("TOPLEFT", 1, -1)
        b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        b.badge = CreateFrame("Frame", nil, b)
        b.badge:SetSize(52, 15)
        StylePanel(b.badge, 0.11, 0.12, 0.16, 0.95)
        b.badgeText = CreateLabel(b.badge, 9, 0.80, 0.84, 0.90, "CENTER")
        b.badgeText:SetPoint("CENTER", 0, 0)
        b.badge:Hide()

        if isRight then
            b.iconBox:SetPoint("RIGHT", -6, 0)
            b.badge:SetPoint("TOPLEFT", 5, -5)

            b.slotName = CreateLabel(b, 9, 0.60, 0.66, 0.75, "RIGHT")
            b.slotName:SetPoint("TOPRIGHT", -56, -6)
            b.slotName:SetWidth(btnW - 118)
            if b.slotName.SetWordWrap then b.slotName:SetWordWrap(false) end

            b.itemName = CreateLabel(b, 11, 0.88, 0.90, 0.94, "RIGHT")
            b.itemName:SetPoint("TOPRIGHT", -56, -21)
            b.itemName:SetWidth(btnW - 62)
            if b.itemName.SetWordWrap then b.itemName:SetWordWrap(false) end

            b.subText = CreateLabel(b, 9, 0.58, 0.64, 0.72, "RIGHT")
            b.subText:SetPoint("TOPRIGHT", -56, -38)
            b.subText:SetSize(btnW - 62, 32)
            if b.subText.SetJustifyV then b.subText:SetJustifyV("TOP") end
            if b.subText.SetWordWrap then b.subText:SetWordWrap(true) end
        else
            b.iconBox:SetPoint("LEFT", 6, 0)
            b.badge:SetPoint("TOPRIGHT", -5, -5)

            b.slotName = CreateLabel(b, 9, 0.60, 0.66, 0.75, "LEFT")
            b.slotName:SetPoint("TOPLEFT", 56, -6)
            b.slotName:SetWidth(btnW - 118)
            if b.slotName.SetWordWrap then b.slotName:SetWordWrap(false) end

            b.itemName = CreateLabel(b, 11, 0.88, 0.90, 0.94, "LEFT")
            b.itemName:SetPoint("TOPLEFT", 56, -21)
            b.itemName:SetWidth(btnW - 62)
            if b.itemName.SetWordWrap then b.itemName:SetWordWrap(false) end

            b.subText = CreateLabel(b, 9, 0.58, 0.64, 0.72, "LEFT")
            b.subText:SetPoint("TOPLEFT", 56, -37)
            b.subText:SetSize(btnW - 62, 26)
            if b.subText.SetJustifyV then b.subText:SetJustifyV("TOP") end
            if b.subText.SetWordWrap then b.subText:SetWordWrap(true) end
        end

        b:SetScript("OnEnter", function(self)
            self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
            local curScale = ns.Scales and ns.Scales:GetSelected()
            local canEnchant = ns.BiSPlanner and ns.BiSPlanner.IsSlotEnchantable and ns.BiSPlanner:IsSlotEnchantable(self._invSlot, curScale)
            local hint = canEnchant
                and L["Left-Click: Select / Assign | Right-Click: Enchant | Shift+Right-Click: Clear"]
                or L["Left-Click: Select / Assign | Shift+Right-Click: Clear"]
            local enchLine = nil
            if self._enchantID then
                local enchName = ns.BiSPlanner:GetSlotEnchantName(self._enchantID)
                if enchName and enchName ~= "" then
                    enchLine = "|cff55d6ff" .. L["Enchant prefix"] .. " " .. enchName .. "|r"
                end
            end
            if self._itemID then
                if self._ownership == "EQUIPPED" then
                    hint = "|cff33ff99" .. L["Equipped"] .. "|r — " .. hint
                elseif self._ownership == "BAGS" then
                    hint = "|cff00d1ff" .. L["In bags"] .. "|r — " .. hint
                else
                    hint = "|cffc0c6d0" .. L["Open"] .. "|r — " .. hint
                end
                if enchLine then
                    hint = enchLine .. "\n" .. hint
                end
                ShowItemTooltip(self, self._itemID, hint)
            else
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:ClearLines()
                GameTooltip:AddLine(self._slotLabel or "", 1, 1, 1)
                GameTooltip:AddLine(L["Empty"], 0.6, 0.65, 0.72)
                if enchLine then
                    GameTooltip:AddLine(enchLine, 0.33, 0.84, 1.0, true)
                end
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(hint, 0.72, 0.78, 0.85, true)
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave", function(self)
            if tab.selectedSlot == self._invSlot then
                self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
            else
                self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
            end
            GameTooltip:Hide()
        end)
        b:SetScript("OnClick", function(self, mouseBtn)
            profMenu:Hide()
            if mouseBtn == "RightButton" then
                if type(_G.IsShiftKeyDown) == "function" and _G.IsShiftKeyDown() then
                    ns.BiSPlanner:ClearSlot(self._invSlot)
                    tab.selectedSlot = self._invSlot
                    tab:Refresh()
                    if tab.picker and tab.picker:IsShown() then
                        tab:RefreshCandidates()
                    end
                else
                    local curScale = ns.Scales and ns.Scales:GetSelected()
                    if ns.BiSPlanner and ns.BiSPlanner.IsSlotEnchantable and ns.BiSPlanner:IsSlotEnchantable(self._invSlot, curScale) then
                        tab:OpenPicker(self._invSlot, "ENCHANT")
                    end
                end
            else
                tab:OpenPicker(self._invSlot, "ITEM")
            end
        end)

        slotButtons[idx] = b
        slotButtonsByInv[slotDef.invSlot] = b
        return b
    end

    --------------------------------------------------------------------
    -- Central Panel: PLANNED STATS & CAPS (LEVEL X)
    --------------------------------------------------------------------
    local centerPanel = CreateFrame("Frame", nil, equipView)
    centerPanel:SetPoint("TOPLEFT", 250, -2)
    centerPanel:SetSize(429, 505)
    StylePanel(centerPanel, 0.048, 0.054, 0.076, 1)

    local centerScroll = CreateScrollArea(centerPanel, 421, 497)
    centerScroll:SetPoint("TOPLEFT", 4, -4)
    local CW = 404

    local centerTitle = CreateLabel(centerScroll.content, 11, 0.90, 0.94, 1.00)
    centerTitle:SetPoint("TOPLEFT", 4, -4)
    centerTitle:SetWidth(CW - 134)

    local lvl60Btn = CreateFlatButton(centerScroll.content, 62, 18, L["Lv 60"], function()
        ns.BiSPlanner:SetProfileTargetLevel(60)
        tab:RefreshCenterPanel()
    end)
    lvl60Btn:SetPoint("TOPRIGHT", -2, -1)

    local lvlCurBtn = CreateFlatButton(centerScroll.content, 64, 18, (L["Lv %d"]):format(60), function()
        ns.BiSPlanner:SetProfileTargetLevel(nil)
        tab:RefreshCenterPanel()
    end)
    lvlCurBtn:SetPoint("RIGHT", lvl60Btn, "LEFT", -3, 0)

    local progressBox = CreateFrame("Frame", nil, centerScroll.content)
    progressBox:SetPoint("TOPLEFT", 2, -22)
    progressBox:SetSize(CW, 24)
    StylePanel(progressBox, 0.075, 0.090, 0.125, 1)
    progressBox:SetBorderColor(0.24, 0.30, 0.40, 1)

    local progressText = CreateLabel(progressBox, 10, 0.90, 0.94, 0.98, "CENTER")
    progressText:SetPoint("CENTER", 0, 0)
    progressText:SetWidth(CW - 10)

    local function CreateCenterCard(parent, width, height)
        local card = CreateFrame("Frame", nil, parent)
        card:SetSize(width, height)
        StylePanel(card, 0.062, 0.068, 0.092, 1)
        card:SetBorderColor(0.20, 0.24, 0.32, 1)
        card.title = CreateLabel(card, 11, 0.92, 0.95, 1.00)
        card.title:SetPoint("TOPLEFT", 8, -7)
        card.title:SetWidth(width - 16)
        return card
    end

    local function CreateStatBar(parent, width)
        local bar = CreateFrame("Frame", nil, parent)
        bar:SetSize(width, 7)
        StylePanel(bar, 0.035, 0.04, 0.055, 1)
        bar:SetBorderColor(0.16, 0.20, 0.28, 1)
        bar.fill = bar:CreateTexture(nil, "ARTWORK")
        bar.fill:SetPoint("TOPLEFT", 1, -1)
        bar.fill:SetPoint("BOTTOMLEFT", 1, 1)
        bar.fill:SetWidth(1)
        bar.fill:SetColorTexture(EMERALD[1], EMERALD[2], EMERALD[3], 1)
        bar._maxW = width - 2
        function bar:SetProgress(ratio, r, g, b)
            local clamped = math.max(0.02, math.min(1, ratio or 0))
            if (ratio or 0) <= 0 then
                clamped = 0.02
            end
            self.fill:SetWidth(math.max(1, math.floor(self._maxW * clamped)))
            self.fill:SetColorTexture(r, g, b, 1)
        end
        return bar
    end

    -- Card 1: Defensive & Caps
    local defCard = CreateCenterCard(centerScroll.content, CW, 128)
    defCard:SetPoint("TOPLEFT", 2, -52)

    local defLine = CreateLabel(defCard, 10, 0.88, 0.91, 0.95)
    defLine:SetPoint("TOPLEFT", 8, -25)
    defLine:SetWidth(CW - 16)

    local defBar = CreateStatBar(defCard, CW - 16)
    defBar:SetPoint("TOPLEFT", 8, -40)

    local avoidLine = CreateLabel(defCard, 10, 0.88, 0.91, 0.95)
    avoidLine:SetPoint("TOPLEFT", 8, -53)
    avoidLine:SetWidth(CW - 16)

    local avoidBar = CreateStatBar(defCard, CW - 16)
    avoidBar:SetPoint("TOPLEFT", 8, -68)

    local armorBlockLine = CreateLabel(defCard, 10, 0.80, 0.85, 0.92)
    armorBlockLine:SetPoint("TOPLEFT", 8, -84)
    armorBlockLine:SetWidth(CW - 16)

    local dodgeParryLine = CreateLabel(defCard, 10, 0.80, 0.85, 0.92)
    dodgeParryLine:SetPoint("TOPLEFT", 8, -101)
    dodgeParryLine:SetWidth(CW - 16)

    -- Card 2: Offensive & Hit Cap
    local offCard = CreateCenterCard(centerScroll.content, CW, 76)
    offCard:SetPoint("TOPLEFT", defCard, "BOTTOMLEFT", 0, -6)
    offCard.title:SetText(L["OFFENSE & HIT CAP"])

    local hitLine = CreateLabel(offCard, 10, 0.88, 0.91, 0.95)
    hitLine:SetPoint("TOPLEFT", 8, -25)
    hitLine:SetWidth(CW - 16)

    local hitBar = CreateStatBar(offCard, CW - 16)
    hitBar:SetPoint("TOPLEFT", 8, -40)

    local offDetailLine = CreateLabel(offCard, 10, 0.80, 0.85, 0.92)
    offDetailLine:SetPoint("TOPLEFT", 8, -54)
    offDetailLine:SetWidth(CW - 16)

    -- Card 3: Spells & Healing
    local spellCard = CreateCenterCard(centerScroll.content, CW, 76)
    spellCard:SetPoint("TOPLEFT", offCard, "BOTTOMLEFT", 0, -6)
    spellCard.title:SetText(L["SPELLS & HEALING"])

    local spellLine = CreateLabel(spellCard, 10, 0.88, 0.91, 0.95)
    spellLine:SetPoint("TOPLEFT", 8, -25)
    spellLine:SetWidth(CW - 16)

    local spellBar = CreateStatBar(spellCard, CW - 16)
    spellBar:SetPoint("TOPLEFT", 8, -40)

    local spellDetailLine = CreateLabel(spellCard, 10, 0.80, 0.85, 0.92)
    spellDetailLine:SetPoint("TOPLEFT", 8, -54)
    spellDetailLine:SetWidth(CW - 16)

    -- Card 4: Attributes & Set Bonuses
    local attrCard = CreateCenterCard(centerScroll.content, CW, 92)
    attrCard:SetPoint("TOPLEFT", spellCard, "BOTTOMLEFT", 0, -6)
    attrCard.title:SetText(L["ATTRIBUTES & SET BONUSES"])

    local attrLine = CreateLabel(attrCard, 10, 0.88, 0.91, 0.95)
    attrLine:SetPoint("TOPLEFT", 8, -25)
    attrLine:SetWidth(CW - 16)
    if attrLine.SetWordWrap then attrLine:SetWordWrap(false) end

    local attrLine2 = CreateLabel(attrCard, 10, 0.88, 0.91, 0.95)
    attrLine2:SetPoint("TOPLEFT", 8, -40)
    attrLine2:SetWidth(CW - 16)
    if attrLine2.SetWordWrap then attrLine2:SetWordWrap(false) end

    local setBonusLines = {}
    local function GetSetBonusLine(idx)
        if setBonusLines[idx] then
            return setBonusLines[idx]
        end
        local fs = CreateLabel(attrCard, 9, 0.78, 0.86, 0.94)
        fs:SetWidth(CW - 16)
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        setBonusLines[idx] = fs
        return fs
    end

    -- Card 5: Health & Mana (shown cleanly for all classes/roles)
    local resCard = CreateCenterCard(centerScroll.content, CW, 50)
    resCard:SetPoint("TOPLEFT", attrCard, "BOTTOMLEFT", 0, -6)
    resCard.title:SetText(L["HEALTH & MANA"])

    local hpLine = CreateLabel(resCard, 11, 0.92, 0.95, 0.98)
    hpLine:SetPoint("TOPLEFT", 8, -26)
    hpLine:SetWidth(191)
    if hpLine.SetWordWrap then hpLine:SetWordWrap(false) end

    local manaLine = CreateLabel(resCard, 11, 0.92, 0.95, 0.98, "LEFT")
    manaLine:SetPoint("TOPRIGHT", -8, -26)
    manaLine:SetWidth(191)
    if manaLine.SetWordWrap then manaLine:SetWordWrap(false) end

    --------------------------------------------------------------------
    -- Standalone Slot-Anchored Item Selection & Search Window
    -- (Never covers central PLANNED STATS & CAPS panel)
    --------------------------------------------------------------------
    local PICKER_W, PICKER_STD_H = 364, 544
    local picker = _G.PawnDynamicBiSPickerFrame
    if not picker then
        picker = CreateFrame("Frame", "PawnDynamicBiSPickerFrame", UIParent)
        picker:SetFrameStrata("DIALOG")
        if picker.SetToplevel then
            picker:SetToplevel(true)
        end
        picker:SetClampedToScreen(true)
        picker:EnableMouse(true)
        StylePanel(picker, BG_DARK[1], BG_DARK[2], BG_DARK[3], 0.98)
        picker:SetBorderColor(0.28, 0.34, 0.44, 1)
        tinsert(_G.UISpecialFrames, "PawnDynamicBiSPickerFrame")
    end
    picker:SetSize(PICKER_W, PICKER_STD_H)
    picker:SetMovable(false)
    picker:Hide()
    tab.picker = picker
    UI._bisPickerFrame = picker

    local pickerArrow = picker:CreateTexture(nil, "OVERLAY", nil, 7)
    pickerArrow:SetSize(16, 32)
    pickerArrow:SetTexture("Interface\\AddOns\\PawnDynamic\\Media\\PickerArrow")
    pickerArrow:Hide()

    function UI:HideBiSPicker()
        if self._bisPickerFrame and self._bisPickerFrame:IsShown() then
            self._bisPickerFrame:Hide()
        end
    end

    local function UpdatePickerArrow(invSlot)
        if not picker:IsShown() then
            return
        end
        if picker._dockSide == "OVER_LEFT_COL" or picker._dockSide == "OVER_RIGHT_COL" then
            pickerArrow:Hide()
            return
        end
        local curH = ns.PlainNumber(picker:GetHeight(), PICKER_STD_H)
        if picker._dockSide == "BELOW_SLOT" then
            pickerArrow:SetSize(32, 16)
            -- Rotate 90 deg clockwise so left-pointing tip faces UP cleanly
            pickerArrow:SetTexCoord(0, 1, 1, 1, 0, 0, 1, 0)
            pickerArrow:ClearAllPoints()
            pickerArrow:SetPoint("BOTTOM", picker, "TOP", 0, -1)
            pickerArrow:Show()
            return
        end

        pickerArrow:SetSize(16, 32)
        local btn = slotButtonsByInv[invSlot]
        local slotCY = nil
        if btn and btn.GetCenter then
            local ok, _, cy = pcall(btn.GetCenter, btn)
            if ok then
                slotCY = ns.PlainNumber(cy)
            end
        end
        local pickerTop = nil
        if picker.GetTop then
            local ok, top = pcall(picker.GetTop, picker)
            if ok then
                pickerTop = ns.PlainNumber(top)
            end
        end
        local yOff = (pickerTop and slotCY) and (pickerTop - slotCY) or 70
        yOff = math.max(46, math.min(curH - 22, yOff))

        pickerArrow:ClearAllPoints()
        if picker._dockSide == "LEFT_OF_SLOT" then
            pickerArrow:SetTexCoord(1, 0, 0, 1)
            pickerArrow:SetPoint("LEFT", picker, "TOPRIGHT", -1, -yOff)
        else
            pickerArrow:SetTexCoord(0, 1, 0, 1)
            pickerArrow:SetPoint("RIGHT", picker, "TOPLEFT", 1, -yOff)
        end
        pickerArrow:Show()
    end

    local function PositionPicker(invSlot)
        local mainF = UI.frame
        if not mainF or not mainF:IsShown() then
            return
        end
        invSlot = invSlot or tab.selectedSlot or 1
        local btn = slotButtonsByInv[invSlot]
        local pos = PAPERDOLL_POS[invSlot] or { col = "LEFT", row = 1 }

        local screenLeft = ns.PlainNumber(UIParent and UIParent:GetLeft(), 0)
        local screenRight = ns.PlainNumber(UIParent and UIParent:GetRight(), 1280)
        local screenTop = ns.PlainNumber(UIParent and UIParent:GetTop(), 768)
        local screenBottom = ns.PlainNumber(UIParent and UIParent:GetBottom(), 0)
        local screenWidth = math.max(800, screenRight - screenLeft)

        local mainLeft = ns.PlainNumber(mainF:GetLeft(), screenLeft + 40)
        local mainRight = ns.PlainNumber(mainF:GetRight(), mainLeft + WIN_W)
        local mainTop = ns.PlainNumber(mainF:GetTop(), screenTop - 20)
        local mainBottom = ns.PlainNumber(mainF:GetBottom(), screenBottom + 20)

        local function ShiftMainFrameHorizontal(shiftX)
            local newLeft = math.max(screenLeft + 4, math.min(screenRight - WIN_W - 4, mainLeft + shiftX))
            local delta = newLeft - mainLeft
            if math.abs(delta) >= 1 then
                mainF:ClearAllPoints()
                mainF:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", newLeft, mainTop)
                mainLeft = newLeft
                mainRight = newLeft + WIN_W
            end
            return delta
        end

        picker:ClearAllPoints()
        if pos.col == "BOTTOM" and btn then
            local slotBottom = ns.PlainNumber(btn.GetBottom and select(2, pcall(btn.GetBottom, btn)), mainBottom + 180)
            local availBelow = math.max(204, math.floor(slotBottom - 12 - screenBottom))
            local pickerH = math.min(PICKER_STD_H, availBelow)
            picker:SetSize(PICKER_W, pickerH)
            picker._dockSide = "BELOW_SLOT"
            picker:SetPoint("TOP", btn, "BOTTOM", 0, -6)
            return
        end

        picker:SetSize(PICKER_W, PICKER_STD_H)
        local slotTop = (btn and btn.GetTop) and ns.PlainNumber(select(2, pcall(btn.GetTop, btn)), mainTop - 90) or (mainTop - 90)
        local minTop = math.max(screenBottom + 8 + PICKER_STD_H, mainBottom + PICKER_STD_H)
        local maxTop = math.min(screenTop - 8, mainTop - 36)
        if minTop > maxTop then
            minTop = screenBottom + 8 + PICKER_STD_H
            maxTop = math.max(minTop, screenTop - 8)
        end
        local desiredTop = math.max(minTop, math.min(maxTop, slotTop + 24))
        local yDelta = desiredTop - slotTop
        local canFitSideBySide = (WIN_W + PICKER_W + 12 <= screenWidth)
        local centerTop = ns.PlainNumber(centerPanel and centerPanel.GetTop and select(2, pcall(centerPanel.GetTop, centerPanel)), mainTop - 94)

        if pos.col == "LEFT" and btn then
            local slotLeft = ns.PlainNumber(btn.GetLeft and select(2, pcall(btn.GetLeft, btn)), mainLeft + 237)
            local desiredPickerLeft = slotLeft - 6 - PICKER_W
            local fitsLeftOuter = canFitSideBySide or ((mainRight - desiredPickerLeft) + 8 <= screenWidth)
            if fitsLeftOuter then
                if desiredPickerLeft < screenLeft + 4 then
                    ShiftMainFrameHorizontal((screenLeft + 4) - desiredPickerLeft)
                end
                picker._dockSide = "LEFT_OF_SLOT"
                picker:SetPoint("TOPRIGHT", btn, "TOPLEFT", -6, yDelta)
            else
                ShiftMainFrameHorizontal((screenLeft + 4) - mainLeft)
                picker._dockSide = "OVER_RIGHT_COL"
                picker:SetPoint("TOPLEFT", centerPanel, "TOPRIGHT", 6, desiredTop - centerTop)
            end
        elseif btn then
            local slotRight = ns.PlainNumber(btn.GetRight and select(2, pcall(btn.GetRight, btn)), mainRight - 14)
            local desiredPickerRight = slotRight + 6 + PICKER_W
            if canFitSideBySide then
                if desiredPickerRight > screenRight - 4 then
                    ShiftMainFrameHorizontal((screenRight - 4) - desiredPickerRight)
                end
                picker._dockSide = "RIGHT_OF_SLOT"
                picker:SetPoint("TOPLEFT", btn, "TOPRIGHT", 6, yDelta)
            else
                picker._dockSide = "OVER_LEFT_COL"
                picker:SetPoint("TOPRIGHT", centerPanel, "TOPLEFT", -6, desiredTop - centerTop)
            end
        else
            picker._dockSide = "RIGHT_OF_SLOT"
            picker:SetPoint("TOPLEFT", mainF, "TOPRIGHT", 6, -42)
        end
    end

    function UI._repositionBiSPicker()
        if picker:IsShown() then
            PositionPicker(tab.selectedSlot)
            UpdatePickerArrow(tab.selectedSlot)
            if tab.candScroll and tab.candScroll.UpdateBounds then
                tab.candScroll:UpdateBounds()
            end
        end
    end

    local pickerTitleBar = CreateFrame("Frame", nil, picker)
    pickerTitleBar:SetPoint("TOPLEFT", 1, -1)
    pickerTitleBar:SetPoint("TOPRIGHT", -1, -1)
    pickerTitleBar:SetHeight(28)
    StylePanel(pickerTitleBar, 0.08, 0.09, 0.12, 1)

    local pickerTitle = CreateLabel(pickerTitleBar, 11, 0.94, 0.96, 1.00)
    pickerTitle:SetPoint("LEFT", 10, 0)
    pickerTitle:SetWidth(PICKER_W - 44)

    local pickerCloseBtn = CreateFlatButton(pickerTitleBar, 22, 20, "X", function()
        picker:Hide()
    end)
    pickerCloseBtn:SetPoint("RIGHT", -5, 0)

    local searchLbl = CreateLabel(picker, 10, 0.72, 0.78, 0.86)
    searchLbl:SetPoint("TOPLEFT", 10, -39)
    searchLbl:SetText(L["Search:"])

    local itemSearchBox = CreateEditBox(picker, PICKER_W - 88, 20, "LEFT", function(_, txt)
        tab.searchText = txt or ""
        tab:RefreshCandidates()
    end)
    itemSearchBox:SetPoint("TOPLEFT", 58, -35)

    local itemSearchPH = CreateLabel(itemSearchBox, 10, 0.50, 0.54, 0.62)
    itemSearchPH:SetPoint("LEFT", 6, 0)
    itemSearchPH:SetText(L["Search..."])

    local itemSearchTimer = nil
    itemSearchBox:SetScript("OnTextChanged", function(self, userInput)
        local txt = self:GetText() or ""
        itemSearchPH:SetShown(txt == "" and not self:HasFocus())
        if not userInput then return end
        tab.searchText = txt
        if not itemSearchTimer then
            itemSearchTimer = true
            ns.After(0.15, function()
                itemSearchTimer = false
                if picker:IsShown() and tab:IsShown() and tab.subView == "EQUIP" then
                    tab:RefreshCandidates()
                end
            end)
        end
    end)
    itemSearchBox:HookScript("OnEditFocusGained", function()
        itemSearchPH:Hide()
    end)
    itemSearchBox:HookScript("OnEditFocusLost", function(self)
        itemSearchPH:SetShown((self:GetText() or "") == "")
    end)

    local clearItemSearchBtn = CreateFlatButton(picker, 20, 20, "X", function()
        itemSearchBox:SetText("")
        itemSearchPH:Show()
        tab.searchText = ""
        tab:RefreshCandidates()
    end)
    clearItemSearchBtn:SetPoint("TOPRIGHT", -8, -35)

    -- Category Filter Buttons across 2 clean rows (includes Vendor / Händler)
    local catButtons = {}
    local catDefs = (ns.BiSPlanner and ns.BiSPlanner.PICKER_CATEGORIES) or {}
    local catGap = 3
    local catWeights = {
        ALL = 0.68,
        INSTANCES = 1.12,
        QUEST_WORLD = 1.25,
        CRAFT = 0.95,
        VENDOR = 1.15,
        FACTIONS = 1.20,
        PVP = 0.65,
    }
    local catRows = {}
    if #catDefs > 4 then
        local r1, r2 = {}, {}
        for i = 1, 4 do r1[#r1 + 1] = catDefs[i] end
        for i = 5, #catDefs do r2[#r2 + 1] = catDefs[i] end
        catRows[1] = r1
        catRows[2] = r2
    elseif #catDefs > 0 then
        catRows[1] = catDefs
    end

    for rowIdx, rowDefs in ipairs(catRows) do
        local rowY = -61 - (rowIdx - 1) * 22
        local availCatW = (PICKER_W - 16) - math.max(0, #rowDefs - 1) * catGap
        local totalCatWeight = 0
        for _, cd in ipairs(rowDefs) do
            totalCatWeight = totalCatWeight + (catWeights[cd.key] or 1.0)
        end
        local xCursor = 8
        local usedCatW = 0
        for idx, cd in ipairs(rowDefs) do
            local w
            if idx == #rowDefs then
                w = availCatW - usedCatW
            else
                w = math.floor(availCatW * (catWeights[cd.key] or 1.0) / math.max(0.1, totalCatWeight))
                usedCatW = usedCatW + w
            end
            local b = CreateFlatButton(picker, w, 19, L[cd.labelKey] or cd.labelKey, function()
                tab.activeCategory = cd.key
                tab:RefreshCandidates()
            end)
            b:SetPoint("TOPLEFT", xCursor, rowY)
            b._catKey = cd.key
            FitText(b.text, w - 6, 10)
            catButtons[#catButtons + 1] = b
            xCursor = xCursor + w + catGap
        end
    end

    local pickerCatTopY = (#catRows > 1) and -106 or -86
    local candScroll = CreateScrollArea(picker, PICKER_W - 12, PICKER_STD_H - (38 - pickerCatTopY))
    candScroll:SetPoint("TOPLEFT", 6, pickerCatTopY)
    candScroll:SetPoint("BOTTOMRIGHT", -6, 38)
    StylePanel(candScroll, 0.04, 0.045, 0.065, 1)
    tab.candScroll = candScroll

    local candRows = {}
    local function GetCandRow(i)
        if candRows[i] then
            return candRows[i]
        end
        local rowW = PICKER_W - 30
        local r = CreateFrame("Button", nil, candScroll.content)
        r:SetSize(rowW, 50)
        r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        StylePanel(r, 0.065, 0.07, 0.095, 1)

        r.iconBox = CreateFrame("Frame", nil, r)
        r.iconBox:SetSize(32, 32)
        r.iconBox:SetPoint("LEFT", 6, 0)
        StylePanel(r.iconBox, 0.04, 0.045, 0.06, 1)
        r.icon = r.iconBox:CreateTexture(nil, "ARTWORK")
        r.icon:SetPoint("TOPLEFT", 1, -1)
        r.icon:SetPoint("BOTTOMRIGHT", -1, 1)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        r.title = CreateLabel(r, 11, 1, 1, 1)
        r.title:SetPoint("TOPLEFT", 44, -5)
        r.title:SetWidth(rowW - 148)
        if r.title.SetWordWrap then r.title:SetWordWrap(false) end

        r.badge = CreateLabel(r, 9, 1.0, 0.82, 0.20, "RIGHT")
        r.badge:SetPoint("TOPRIGHT", -6, -6)
        r.badge:SetWidth(100)

        r.score = CreateLabel(r, 10, EMERALD[1], EMERALD[2], EMERALD[3])
        r.score:SetPoint("TOPLEFT", 44, -20)
        r.score:SetWidth(rowW - 54)
        if r.score.SetWordWrap then r.score:SetWordWrap(false) end

        r.origin = CreateLabel(r, 9, 0.60, 0.67, 0.77)
        r.origin:SetPoint("TOPLEFT", 44, -34)
        r.origin:SetWidth(rowW - 54)
        if r.origin.SetWordWrap then r.origin:SetWordWrap(false) end

        r:SetScript("OnEnter", function(self)
            self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
            if self._rowKind == "ENCHANT" and self._enchantEntry then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:ClearLines()
                local e = self._enchantEntry
                if e.itemID then
                    pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(e.itemID))
                elseif e.spellID and GameTooltip.SetSpellByID then
                    pcall(GameTooltip.SetSpellByID, GameTooltip, e.spellID)
                end
                if GameTooltip:NumLines() == 0 then
                    GameTooltip:AddLine(self._enchantName or "", 1, 0.88, 0.45)
                end
                if self._enchantStats and self._enchantStats ~= "" then
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine(self._enchantStats, 0.25, 0.95, 0.60, true)
                end
                if self._enchantOrigin and self._enchantOrigin ~= "" then
                    GameTooltip:AddLine(self._enchantOrigin, 0.65, 0.72, 0.82, true)
                end
                GameTooltip:AddLine(" ")
                local hint = L["Left-Click: Assign enchant | Right-Click: Remove"]
                if self._glow then
                    hint = "|cffffd133" .. L["Cap suggestion"] .. "|r — " .. hint
                end
                GameTooltip:AddLine(hint, 0.72, 0.78, 0.85, true)
                GameTooltip:Show()
                return
            end
            local extra = nil
            if self._blockedByPartner then
                extra = "|cffff6655" .. L["Already planned in partner slot (Unique)"] .. "|r"
            elseif self._glow then
                extra = "|cffffd133" .. L["Cap suggestion"] .. "|r — " .. L["Left-Click: Select / Assign | Right-Click: Clear"]
            else
                extra = L["Left-Click: Select / Assign | Right-Click: Clear"]
            end
            ShowItemTooltip(self, self._itemID, extra)
        end)
        r:SetScript("OnLeave", function(self)
            if self._isPlanned then
                self:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 1)
            elseif self._blockedByPartner then
                self:SetBorderColor(0.55, 0.24, 0.24, 0.85)
            elseif self._glow then
                self:SetBorderColor(1.0, 0.82, 0.20, 0.95)
            else
                self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
            end
            GameTooltip:Hide()
        end)
        r:SetScript("OnClick", function(self, mouseBtn)
            profMenu:Hide()
            if self._rowKind == "ENCHANT" then
                if not self._enchantID then return end
                if mouseBtn == "RightButton" then
                    if self._isPlanned then
                        ns.BiSPlanner:SetSlotEnchant(tab.selectedSlot, nil)
                    end
                else
                    ns.BiSPlanner:SetSlotEnchant(tab.selectedSlot, self._enchantID)
                end
                tab:Refresh()
                if picker:IsShown() then
                    tab:RefreshCandidates()
                end
                return
            end
            if not self._itemID or self._blockedByPartner then return end
            if mouseBtn == "RightButton" then
                if self._isPlanned then
                    ns.BiSPlanner:SetSlotItem(tab.selectedSlot, nil)
                end
            else
                ns.BiSPlanner:SetSlotItem(tab.selectedSlot, self._itemID)
            end
            tab:Refresh()
            if picker:IsShown() then
                tab:RefreshCandidates()
            end
        end)

        candRows[i] = r
        return r
    end

    -- Picker Footer Buttons (Item Mode: 3 buttons; VZ Mode: 2 buttons)
    local copyEqBtn = CreateFlatButton(picker, 164, 22, L["Use equipped item"], function()
        local curScale = ns.Scales and ns.Scales:GetSelected()
        local eqID = ns.BiSPlanner:GetEquippedItemID(tab.selectedSlot, curScale)
        if not eqID then
            ns.Print(L["No item equipped in this slot"])
            return
        end
        if not ns.BiSPlanner:SetSlotItem(tab.selectedSlot, eqID) then
            ns.Print(L["Cannot assign item to this slot (Unique / slot restriction)"])
            return
        end
        tab:Refresh()
        if picker:IsShown() then
            tab:RefreshCandidates()
        end
    end)
    copyEqBtn:SetPoint("BOTTOMLEFT", 8, 8)
    FitText(copyEqBtn.text, 156, 10)

    local clearSlotBtn = CreateFlatButton(picker, 86, 22, L["Clear slot"], function()
        ns.BiSPlanner:ClearSlot(tab.selectedSlot)
        tab:Refresh()
        if picker:IsShown() then
            tab:RefreshCandidates()
        end
    end)
    clearSlotBtn:SetPoint("LEFT", copyEqBtn, "RIGHT", 4, 0)
    FitText(clearSlotBtn.text, 78, 10)

    local pasteLinkBtn = CreateFlatButton(picker, 90, 22, L["Paste link"], function()
        UI:ShowPrompt(L["Paste link"], L["Enter item link or item ID:"], "", function(val)
            local itemID = ns.BiSPlanner:ParseItemIDFromInput(val)
            if not itemID then
                return false, L["Invalid item link or ID"]
            end
            if not ns.BiSPlanner:SetSlotItem(tab.selectedSlot, itemID) then
                return false, L["Cannot assign item to this slot (Unique / slot restriction)"]
            end
            tab:Refresh()
            if picker:IsShown() then
                tab:RefreshCandidates()
            end
        end)
    end)
    pasteLinkBtn:SetPoint("LEFT", clearSlotBtn, "RIGHT", 4, 0)
    FitText(pasteLinkBtn.text, 82, 10)

    local removeEnchBtn = CreateFlatButton(picker, 166, 22, L["Remove enchant"], function()
        ns.BiSPlanner:SetSlotEnchant(tab.selectedSlot, nil)
        tab:Refresh()
        if picker:IsShown() then
            tab:RefreshCandidates()
        end
    end)
    removeEnchBtn:SetPoint("BOTTOMLEFT", 8, 8)
    FitText(removeEnchBtn.text, 158, 10)
    removeEnchBtn:Hide()

    local backToItemsBtn = CreateFlatButton(picker, 178, 22, L["To item selection"], function()
        tab:OpenPicker(tab.selectedSlot, "ITEM")
    end)
    backToItemsBtn:SetPoint("LEFT", removeEnchBtn, "RIGHT", 4, 0)
    FitText(backToItemsBtn.text, 170, 10)
    backToItemsBtn:Hide()

    local function ApplyPickerModeLayout()
        local isEnchant = (tab.pickerMode == "ENCHANT")
        for _, b in ipairs(catButtons) do
            b:SetShown(not isEnchant)
        end
        candScroll:ClearAllPoints()
        candScroll:SetPoint("TOPLEFT", 6, isEnchant and -61 or pickerCatTopY)
        candScroll:SetPoint("BOTTOMRIGHT", -6, 38)
        copyEqBtn:SetShown(not isEnchant)
        clearSlotBtn:SetShown(not isEnchant)
        pasteLinkBtn:SetShown(not isEnchant)
        removeEnchBtn:SetShown(isEnchant)
        backToItemsBtn:SetShown(isEnchant)
    end

    function tab:OpenPicker(invSlot, mode)
        local nextMode = mode or self.pickerMode or "ITEM"
        if nextMode ~= self.pickerMode then
            self.searchText = ""
            itemSearchBox:SetText("")
            itemSearchPH:Show()
        end
        self.pickerMode = nextMode
        if invSlot then
            self.selectedSlot = invSlot
        end
        ApplyPickerModeLayout()
        PositionPicker(self.selectedSlot)
        picker:Show()
        if picker.Raise then
            picker:Raise()
        end
        UpdatePickerArrow(self.selectedSlot)
        ns.After(0, function()
            if picker:IsShown() then
                ApplyPickerModeLayout()
                PositionPicker(self.selectedSlot)
                UpdatePickerArrow(self.selectedSlot)
                if candScroll and candScroll.UpdateBounds then
                    candScroll:UpdateBounds()
                end
            end
        end)
        self:RefreshPaperdoll()
        self:RefreshCandidates()
    end

    --------------------------------------------------------------------
    -- Sub-View 2: Auto-Derived Required Recipes for Planned BiS Items
    --------------------------------------------------------------------
    local recipesView = CreateFrame("Frame", nil, mainBox)
    recipesView:SetPoint("TOPLEFT", 4, -58)
    recipesView:SetSize(RIGHT_W - 8, VIEW_H)
    StylePanel(recipesView, 0.045, 0.05, 0.07, 1)
    recipesView:Hide()

    local recipeSearchLbl = CreateLabel(recipesView, 10, 0.72, 0.78, 0.86)
    recipeSearchLbl:SetPoint("TOPLEFT", 8, -10)
    recipeSearchLbl:SetText(L["Search:"])

    local recipeSearchBox = CreateEditBox(recipesView, 240, 20, "LEFT", function(_, txt)
        tab.recipeSearch = txt or ""
        tab:RefreshRecipes()
    end)
    recipeSearchBox:SetPoint("TOPLEFT", 58, -6)

    local recipeSearchPH = CreateLabel(recipeSearchBox, 10, 0.50, 0.54, 0.62)
    recipeSearchPH:SetPoint("LEFT", 6, 0)
    recipeSearchPH:SetText(L["Search..."])

    local recipeSearchTimer = nil
    recipeSearchBox:SetScript("OnTextChanged", function(self, userInput)
        local txt = self:GetText() or ""
        recipeSearchPH:SetShown(txt == "" and not self:HasFocus())
        if not userInput then return end
        tab.recipeSearch = txt
        if not recipeSearchTimer then
            recipeSearchTimer = true
            ns.After(0.15, function()
                recipeSearchTimer = false
                if tab:IsShown() and tab.subView == "RECIPES" then
                    tab:RefreshRecipes()
                end
            end)
        end
    end)
    recipeSearchBox:HookScript("OnEditFocusGained", function()
        recipeSearchPH:Hide()
    end)
    recipeSearchBox:HookScript("OnEditFocusLost", function(self)
        recipeSearchPH:SetShown((self:GetText() or "") == "")
    end)

    local clearRecSearchBtn = CreateFlatButton(recipesView, 20, 20, "X", function()
        recipeSearchBox:SetText("")
        recipeSearchPH:Show()
        tab.recipeSearch = ""
        tab:RefreshRecipes()
    end)
    clearRecSearchBtn:SetPoint("LEFT", recipeSearchBox, "RIGHT", 4, 0)

    local recipeCountLabel = CreateLabel(recipesView, 11, 0.84, 0.90, 0.98, "RIGHT")
    recipeCountLabel:SetPoint("TOPRIGHT", -10, -10)
    recipeCountLabel:SetWidth(540)

    local recipeScroll = CreateScrollArea(recipesView, RIGHT_W - 14, VIEW_H - 38)
    recipeScroll:SetPoint("TOPLEFT", 3, -32)

    local function StyleRecipeBadge(badge, badgeText, ownership)
        if ownership == "KNOWN" then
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
        FitText(badgeText, 56, 9)
        badge:Show()
    end

    local recipeRows = {}
    local function GetRecipeRow(i)
        if recipeRows[i] then
            return recipeRows[i]
        end
        local rowW = RIGHT_W - 32
        local r = CreateFrame("Button", nil, recipeScroll.content)
        r:SetSize(rowW, 44)
        StylePanel(r, 0.065, 0.07, 0.09, 1)

        r.statusBox = CreateFrame("Frame", nil, r)
        r.statusBox:SetSize(16, 16)
        r.statusBox:SetPoint("LEFT", 8, 0)
        StylePanel(r.statusBox, 0.04, 0.045, 0.065, 1)

        r.checkTex = r.statusBox:CreateTexture(nil, "OVERLAY")
        r.checkTex:SetPoint("TOPLEFT", -1, 1)
        r.checkTex:SetPoint("BOTTOMRIGHT", 1, -1)
        r.checkTex:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
        r.checkTex:Hide()

        r.iconBox = CreateFrame("Frame", nil, r)
        r.iconBox:SetSize(28, 28)
        r.iconBox:SetPoint("LEFT", 32, 0)
        StylePanel(r.iconBox, 0.04, 0.045, 0.06, 1)
        r.icon = r.iconBox:CreateTexture(nil, "ARTWORK")
        r.icon:SetPoint("TOPLEFT", 1, -1)
        r.icon:SetPoint("BOTTOMRIGHT", -1, 1)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        r.badge = CreateFrame("Frame", nil, r)
        r.badge:SetSize(62, 16)
        r.badge:SetPoint("TOPRIGHT", -8, -6)
        StylePanel(r.badge, 0.11, 0.12, 0.16, 0.95)
        r.badgeText = CreateLabel(r.badge, 9, 0.80, 0.84, 0.90, "CENTER")
        r.badgeText:SetPoint("CENTER", 0, 0)

        r.profRight = CreateLabel(r, 10, ACCENT[1], ACCENT[2], ACCENT[3], "RIGHT")
        r.profRight:SetPoint("TOPRIGHT", r.badge, "TOPLEFT", -8, -1)
        r.profRight:SetWidth(160)

        r.title = CreateLabel(r, 11, 1, 1, 1)
        r.title:SetPoint("TOPLEFT", 68, -6)
        r.title:SetWidth(rowW - 310)
        if r.title.SetWordWrap then r.title:SetWordWrap(false) end

        r.origin = CreateLabel(r, 10, 0.62, 0.69, 0.79)
        r.origin:SetPoint("TOPLEFT", 68, -24)
        r.origin:SetWidth(rowW - 84)
        if r.origin.SetWordWrap then r.origin:SetWordWrap(false) end

        r:SetScript("OnEnter", function(self)
            self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
            local extra = self._tooltipExtra
            ShowItemTooltip(self, self._itemID, extra)
        end)
        r:SetScript("OnLeave", function(self)
            if self._owned then
                self:SetBorderColor(0.18, 0.45, 0.34, 0.9)
            else
                self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
            end
            GameTooltip:Hide()
        end)

        recipeRows[i] = r
        return r
    end

    --------------------------------------------------------------------
    -- Tab Refresh Methods
    --------------------------------------------------------------------
    local function StyleBadge(badge, badgeText, ownership)
        if ownership == "EQUIPPED" then
            badge._bg:SetColorTexture(0.06, 0.22, 0.14, 0.95)
            badge:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 0.9)
            badgeText:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
            badgeText:SetText(L["Equipped"])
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
        FitText(badgeText, 46, 9)
        badge:Show()
    end

    function tab:RefreshPaperdoll()
        local profile = ns.BiSPlanner:GetActiveProfile()
        for idx, slotDef in ipairs(ns.BiSPlanner.SLOTS) do
            local btn = GetSlotButton(idx, slotDef)
            local plannedID = profile and profile.slots and profile.slots[slotDef.invSlot]
            local enchID = profile and profile.enchants and profile.enchants[slotDef.invSlot]
            btn._invSlot = slotDef.invSlot
            btn._slotLabel = L[slotDef.labelKey] or slotDef.labelKey
            btn._itemID = plannedID
            btn._enchantID = enchID
            btn._ownership = plannedID and ns.BiSPlanner:GetOwnershipStatus(plannedID) or nil

            local enchShort = enchID and (ns.BiSPlanner.GetSlotEnchantShortLabel and ns.BiSPlanner:GetSlotEnchantShortLabel(enchID) or ns.BiSPlanner:GetSlotEnchantName(enchID)) or nil

            btn.slotName:SetText(btn._slotLabel)
            if plannedID then
                local name, _, q, _, _, _, _, _, _, tex = nil, nil, 1, nil, nil, nil, nil, nil, nil, nil
                local gfn = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
                if type(gfn) == "function" then
                    local ok, a1, _, a3, _, _, _, _, _, _, a10 = pcall(gfn, plannedID)
                    if ok then
                        name = ns.PlainText(a1)
                        q = ns.PlainNumber(a3, 1)
                        tex = ns.Plain(a10)
                    end
                end
                if not name then
                    ns.BiSPlanner:RequestItemLoad(plannedID)
                    local ifn = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
                    if type(ifn) == "function" then
                        local ok, _, _, _, _, iTex = pcall(ifn, plannedID)
                        if ok then tex = ns.Plain(iTex) end
                    end
                    name = ("Item #%d"):format(plannedID)
                end
                btn.icon:SetTexture(tex or slotDef.icon)
                local qr, qg, qb = QualityRGB(q)
                btn.iconBox:SetBorderColor(qr, qg, qb, 0.85)
                btn.itemName:SetText(name)
                btn.itemName:SetTextColor(qr, qg, qb)
                FitText(btn.itemName, btn.itemName:GetWidth(), 11)

                local subParts = {}
                if enchShort and enchShort ~= "" then
                    subParts[#subParts + 1] = "|cff55d6ff" .. L["Enchant prefix"] .. " " .. enchShort .. "|r"
                end
                local originStr = ns.BiSPlanner:GetItemOriginText(plannedID)
                if originStr and originStr ~= "" then
                    subParts[#subParts + 1] = originStr
                end
                btn.subText:SetText(table.concat(subParts, "\n"))
                StyleBadge(btn.badge, btn.badgeText, btn._ownership)
            else
                btn.icon:SetTexture(slotDef.icon)
                btn.iconBox:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
                btn.itemName:SetText(L["Empty"])
                btn.itemName:SetTextColor(0.48, 0.52, 0.60)
                btn.itemName:SetFont(FONT, 11, "")
                if enchShort and enchShort ~= "" then
                    btn.subText:SetText("|cff55d6ff" .. L["Enchant prefix"] .. " " .. enchShort .. "|r")
                else
                    btn.subText:SetText("")
                end
                btn.badge:Hide()
            end

            if self.selectedSlot == slotDef.invSlot then
                btn._bg:SetColorTexture(0.10, 0.16, 0.23, 1)
                btn:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
            else
                btn._bg:SetColorTexture(0.065, 0.072, 0.095, 1)
                btn:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
            end
            btn:Show()
        end
    end

    function tab:RefreshCenterPanel()
        local profile = ns.BiSPlanner:GetActiveProfile()
        local curScale = ns.Scales and ns.Scales:GetSelected()
        local sim = ns.BiSPlanner:SimulateProfileStats(profile, curScale)

        local isMaxLevel = (sim.actualLevel or sim.level or 60) >= 60
        lvlCurBtn:SetShown(not isMaxLevel)
        lvl60Btn:SetShown(not isMaxLevel)
        local titleW = isMaxLevel and (CW - 8) or (CW - 136)
        centerTitle:SetWidth(titleW)
        centerTitle:SetText((L["PLANNED STATS & CAPS (LEVEL %d)"]):format(sim.level))
        FitText(centerTitle, titleW, 11)

        if not isMaxLevel then
            lvlCurBtn.text:SetText((L["Lv %d"]):format(sim.actualLevel or sim.level))
            FitText(lvlCurBtn.text, 58, 9)
            lvl60Btn.text:SetText(L["Lv 60"])
            FitText(lvl60Btn.text, 56, 9)
            local isLv60 = (sim.targetLevel == 60)
            lvlCurBtn:SetSelected(not isLv60, ACCENT)
            lvl60Btn:SetSelected(isLv60, ACCENT)
        end
        progressText:SetText((L["Overall progress: %d / %d Items (%.1f%%)  |  Recipes: %d / %d"]):format(
            sim.equipOwned, sim.equipSlots, sim.equipPct, sim.recipeOwned, sim.recipeTotal
        ))
        FitText(progressText, CW - 12, 10)

        -- Card 1: Defensive & Caps
        defCard.title:SetText(sim.isTank and L["DEFENSE & CAPS (CRIT & CRUSHING IMMUNE)"] or L["DEFENSE & CAPS"])
        local defReached = (sim.defense >= sim.defenseCap - 0.001)
        local defTag = defReached
            and ("|cff33ff99(" .. L["Crit-Immune: REACHED!"] .. ")|r")
            or ("|cffffcc44(-" .. tostring(math.ceil(math.max(0, sim.defenseCap - sim.defense))) .. ")|r")
        defLine:SetText(("%s: %d / %d  %s"):format(L["Defense"], math.floor(sim.defense + 0.5), math.floor(sim.defenseCap + 0.5), defTag))
        defBar:SetProgress(sim.defenseCap > 0 and (sim.defense / sim.defenseCap) or 0,
            defReached and EMERALD[1] or ACCENT[1],
            defReached and EMERALD[2] or ACCENT[2],
            defReached and EMERALD[3] or ACCENT[3])

        local avoidReached = (sim.avoidance >= sim.avoidanceCap - 0.001)
        local avoidTag = avoidReached
            and ("|cff33ff99(" .. L["Crushing-Immune: REACHED!"] .. ")|r")
            or ("|cffffcc44(-" .. ns.Format(math.max(0, sim.avoidanceCap - sim.avoidance), 1) .. "%)|r")
        avoidLine:SetText(("%s: %s%% / %s%%  %s"):format(L["Avoidance"], ns.Format(sim.avoidance, 1), ns.Format(sim.avoidanceCap, 1), avoidTag))
        avoidBar:SetProgress(sim.avoidanceCap > 0 and (sim.avoidance / sim.avoidanceCap) or 0,
            avoidReached and EMERALD[1] or ACCENT[1],
            avoidReached and EMERALD[2] or ACCENT[2],
            avoidReached and EMERALD[3] or ACCENT[3])

        armorBlockLine:SetText(("%s: %d (%s%% %s)  |  %s: %s%% (%s: %d)"):format(
            L["Armor"], math.floor(sim.armor + 0.5), ns.Format(sim.armorDR, 1), L["DR"],
            L["Block"], ns.Format(sim.block, 1), L["Value"], math.floor(sim.blockValue + 0.5)
        ))
        FitText(armorBlockLine, CW - 16, 10)
        dodgeParryLine:SetText(("%s: %s%%  |  %s: %s%%"):format(
            L["Dodge"], ns.Format(sim.dodge, 1),
            L["Parry"], ns.Format(sim.parry, 1)
        ))

        -- Card 2: Offensive & Hit Cap
        local hitLbl = (sim.hitKind == "spell") and L["Spell Hit"] or L["Hit Chance"]
        local hitReached = (sim.hit >= sim.hitCap - 0.001)
        local hitTag = hitReached
            and ("|cff33ff99(" .. L["Hit Cap: REACHED!"] .. ")|r")
            or ("|cffffcc44(-" .. ns.Format(math.max(0, sim.hitCap - sim.hit), 1) .. "%)|r")
        hitLine:SetText(("%s: %s%% / %s%%  %s"):format(hitLbl, ns.Format(sim.hit, 1), ns.Format(sim.hitCap, 1), hitTag))
        hitBar:SetProgress(sim.hitCap > 0 and (sim.hit / sim.hitCap) or 0,
            hitReached and EMERALD[1] or ACCENT[1],
            hitReached and EMERALD[2] or ACCENT[2],
            hitReached and EMERALD[3] or ACCENT[3])

        local role = curScale and curScale.role or nil
        local isSpellRole = (not sim.isTank) and (sim.hitKind == "spell" or role == "CASTER" or role == "HEALER")
        if role == "HEALER" then
            offDetailLine:SetText(("%s: %s%%  |  %s: %d"):format(
                L["Spell Crit"], ns.Format(sim.spellCrit, 1),
                L["Healing"], math.floor(sim.healing + 0.5)
            ))
        elseif isSpellRole then
            offDetailLine:SetText(("%s: %s%%  |  %s: %d"):format(
                L["Spell Crit"], ns.Format(sim.spellCrit, 1),
                L["Spell damage"], math.floor(sim.spellDamage + 0.5)
            ))
        elseif sim.hitKind == "ranged" or role == "RANGED" then
            offDetailLine:SetText(("%s: %s%%  |  %s: %d"):format(
                L["Crit %"], ns.Format(sim.crit, 1),
                L["Agility"], math.floor((sim.agility or 0) + 0.5)
            ))
        else
            offDetailLine:SetText(("%s: %s%%  |  %s: %s%%  |  %s: %s"):format(
                L["Expertise"], ns.Format(sim.expertise, 1),
                L["Melee Crit"], ns.Format(sim.crit, 1),
                L["Melee DPS"], ns.Format(sim.meleeDps, 1)
            ))
        end
        FitText(offDetailLine, CW - 16, 10)

        -- Card 3: Spells & Healing
        if (sim.healingTarget or 0) > 0 then
            local reached = (sim.healing >= sim.healingTarget - 0.001)
            local tag = reached
                and ("|cff33ff99(" .. L["Target: REACHED!"] .. ")|r")
                or ("|cffffcc44(-" .. tostring(math.ceil(math.max(0, sim.healingTarget - sim.healing))) .. ")|r")
            spellLine:SetText(("%s: %d / %d  %s"):format(L["Healing"], math.floor(sim.healing + 0.5), math.floor(sim.healingTarget + 0.5), tag))
            spellBar:SetProgress(sim.healing / sim.healingTarget,
                reached and EMERALD[1] or ACCENT[1],
                reached and EMERALD[2] or ACCENT[2],
                reached and EMERALD[3] or ACCENT[3])
        elseif (sim.spellDamageTarget or 0) > 0 then
            local reached = (sim.spellDamage >= sim.spellDamageTarget - 0.001)
            local tag = reached
                and ("|cff33ff99(" .. L["Target: REACHED!"] .. ")|r")
                or ("|cffffcc44(-" .. tostring(math.ceil(math.max(0, sim.spellDamageTarget - sim.spellDamage))) .. ")|r")
            spellLine:SetText(("%s: %d / %d  %s"):format(L["Spell damage"], math.floor(sim.spellDamage + 0.5), math.floor(sim.spellDamageTarget + 0.5), tag))
            spellBar:SetProgress(sim.spellDamage / sim.spellDamageTarget,
                reached and EMERALD[1] or ACCENT[1],
                reached and EMERALD[2] or ACCENT[2],
                reached and EMERALD[3] or ACCENT[3])
        else
            spellLine:SetText(("%s: %d  |  %s: %d"):format(
                L["Spell damage"], math.floor(sim.spellDamage + 0.5),
                L["Healing"], math.floor(sim.healing + 0.5)
            ))
            local hasAny = (sim.spellDamage > 0 or sim.healing > 0)
            spellBar:SetProgress(hasAny and 1 or 0.04, ACCENT[1], ACCENT[2], ACCENT[3])
        end
        spellDetailLine:SetText(("%s: %s%%  |  %s: %d"):format(
            L["Spell Crit"], ns.Format(sim.spellCrit, 1),
            L["Mana Regen (MP5)"], math.floor(sim.mp5 + 0.5)
        ))
        FitText(spellDetailLine, CW - 16, 10)

        -- Card 4: Attributes & Set Bonuses
        local function FormatAttr(label, val, d)
            local baseStr = ("%s: %d"):format(label, math.floor(val + 0.5))
            local rDelta = math.floor((d or 0) + (d and d >= 0 and 0.5 or -0.5))
            if rDelta > 0 then
                return baseStr .. " |cff33ff99(+" .. tostring(rDelta) .. ")|r"
            elseif rDelta < 0 then
                return baseStr .. " |cffff6655(" .. tostring(rDelta) .. ")|r"
            end
            return baseStr
        end

        local cls = sim.classToken
        local row1Parts, row2Parts
        if cls == "MAGE" or cls == "PRIEST" or cls == "WARLOCK" or role == "CASTER" or role == "HEALER" then
            row1Parts = {
                FormatAttr(L["Stamina"], sim.stamina, sim.staminaDelta),
                FormatAttr(L["Intellect"], sim.intellect, sim.intellectDelta),
                FormatAttr(L["Spirit"], sim.spirit or 0, sim.spiritDelta or 0),
            }
            row2Parts = {
                FormatAttr(L["Agility"], sim.agility or 0, sim.agilityDelta or 0),
                FormatAttr(L["Strength"], sim.strength, sim.strengthDelta),
            }
        else
            row1Parts = {
                FormatAttr(L["Stamina"], sim.stamina, sim.staminaDelta),
                FormatAttr(L["Strength"], sim.strength, sim.strengthDelta),
                FormatAttr(L["Agility"], sim.agility or 0, sim.agilityDelta or 0),
            }
            row2Parts = {
                FormatAttr(L["Intellect"], sim.intellect, sim.intellectDelta),
                FormatAttr(L["Spirit"], sim.spirit or 0, sim.spiritDelta or 0),
            }
        end
        attrLine:SetText(table.concat(row1Parts, "  |  "))
        FitText(attrLine, CW - 16, 10)
        attrLine2:SetText(table.concat(row2Parts, "  |  "))
        FitText(attrLine2, CW - 16, 10)

        for _, fs in ipairs(setBonusLines) do
            fs:Hide()
        end
        local bonuses = sim.activeSetBonuses or {}
        local bonusY = -56
        if #bonuses == 0 then
            local fs = GetSetBonusLine(1)
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", 10, bonusY)
            fs:SetText("• " .. L["No active set bonuses"])
            fs:SetTextColor(0.56, 0.62, 0.72)
            fs:Show()
            bonusY = bonusY - 16
        else
            local showMax = math.min(6, #bonuses)
            for i = 1, showMax do
                local b = bonuses[i]
                local fs = GetSetBonusLine(i)
                fs:ClearAllPoints()
                fs:SetPoint("TOPLEFT", 10, bonusY)
                local text = ("• %s (%d/%d): %s"):format(b.name, b.threshold or b.count, b.max or b.count, b.summary or "")
                fs:SetText(text)
                fs:SetTextColor(0.84, 0.90, 0.96)
                FitText(fs, CW - 20, 9)
                fs:Show()
                bonusY = bonusY - 15
            end
        end

        local attrH = math.max(76, -bonusY + 8)
        attrCard:SetHeight(attrH)

        -- Card 5: Health & Mana
        hpLine:SetText(FormatAttr(L["Health"], sim.health or 0, sim.healthDelta or 0))
        FitText(hpLine, 191, 11)
        if sim.hasMana then
            manaLine:SetText(FormatAttr(L["Mana"], sim.mana or 0, sim.manaDelta or 0))
        else
            manaLine:SetText(L["Mana"] .. ": |cff778090—|r")
        end
        FitText(manaLine, 191, 11)

        -- Total height inside scroll content
        local totalH = 52 + 128 + 6 + 76 + 6 + 76 + 6 + attrH + 6 + 50 + 10
        centerScroll.content:SetHeight(math.max(495, totalH))
        centerScroll:UpdateBounds()
    end

    function tab:RefreshCandidates()
        local curScale = ns.Scales and ns.Scales:GetSelected()
        local slotDef = ns.BiSPlanner:GetSlotDef(self.selectedSlot)
        local slotLabel = slotDef and (L[slotDef.labelKey] or slotDef.labelKey) or ""

        if self.pickerMode == "ENCHANT" and not (ns.BiSPlanner.IsSlotEnchantable and ns.BiSPlanner:IsSlotEnchantable(self.selectedSlot, curScale)) then
            self.pickerMode = "ITEM"
        end
        ApplyPickerModeLayout()

        for _, r in ipairs(candRows) do
            r:Hide()
        end

        if self.pickerMode == "ENCHANT" then
            pickerTitle:SetText((L["SELECT ENCHANT (%s)"]):format(slotLabel))
            FitText(pickerTitle, PICKER_W - 46, 11)

            local res = ns.BiSPlanner:GetSlotEnchantCandidates(self.selectedSlot, curScale, {
                search = self.searchText,
            })

            local y = -4
            local items = res.items or {}
            if #items == 0 then
                local empty = GetCandRow(1)
                empty:ClearAllPoints()
                empty:SetPoint("TOPLEFT", 4, y)
                empty:SetHeight(30)
                empty._rowKind = nil
                empty._itemID = nil
                empty._enchantID = nil
                empty._enchantEntry = nil
                empty._enchantName = nil
                empty._enchantStats = nil
                empty._enchantOrigin = nil
                empty._glow = false
                empty._blockedByPartner = false
                empty._isPlanned = false
                empty._bg:SetColorTexture(0, 0, 0, 0)
                empty:SetBorderColor(0, 0, 0, 0)
                empty.iconBox:Hide()
                empty.title:SetText(L["No matching enchants found."])
                empty.title:SetTextColor(0.68, 0.72, 0.80)
                empty.score:SetText("")
                empty.origin:SetText("")
                empty.badge:SetText("")
                empty:Show()
                y = -42
            else
                local enchTag = (L["Enchant prefix"] or "Enc:"):gsub(":$", "")
                for i, it in ipairs(items) do
                    local r = GetCandRow(i)
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", 4, y)
                    r:SetHeight(50)
                    r._rowKind = "ENCHANT"
                    r._itemID = nil
                    r._enchantID = it.id
                    r._enchantEntry = it.entry
                    r._enchantName = it.name
                    r._enchantStats = it.statsText
                    r._enchantOrigin = it.originText
                    r._glow = it.anyCapped
                    r._blockedByPartner = false
                    r._isPlanned = it.isPlanned

                    r.iconBox:Show()
                    r.icon:SetTexture(it.icon or 136244)
                    if it.isPlanned then
                        r.iconBox:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 0.9)
                    elseif i == 1 then
                        r.iconBox:SetBorderColor(1.0, 0.82, 0.35, 0.85)
                    else
                        r.iconBox:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 0.9)
                    end

                    r.title:SetText(it.name or tostring(it.id))
                    if i == 1 then
                        r.title:SetTextColor(1.0, 0.88, 0.45)
                    else
                        r.title:SetTextColor(0.96, 0.97, 1.0)
                    end
                    FitText(r.title, PICKER_W - 166, 11)

                    local scoreStr = ns.Format(it.effectiveEP) .. " " .. L["PD-Score"]
                    if it.effectiveEP > 0.05 then
                        scoreStr = "+" .. scoreStr
                        r.score:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
                    elseif it.effectiveEP < -0.05 then
                        r.score:SetTextColor(1.0, 0.48, 0.42)
                    else
                        r.score:SetTextColor(0.68, 0.72, 0.78)
                    end
                    if it.statsText and it.statsText ~= "" then
                        scoreStr = scoreStr .. "  |cffd6dde8· " .. it.statsText .. "|r"
                    end
                    r.score:SetText(scoreStr)
                    FitText(r.score, PICKER_W - 84, 10)

                    r.origin:SetText(it.originText ~= "" and ("[" .. it.originText .. "]") or "")
                    FitText(r.origin, PICKER_W - 84, 9)

                    local badges = {}
                    if it.isPlanned then
                        badges[#badges + 1] = "|cff33ff99[" .. enchTag .. "]|r"
                    end
                    if it.anyCapped then
                        badges[#badges + 1] = "|cffffd133[Cap]|r"
                    end
                    r.badge:SetText(table.concat(badges, " "))
                    FitText(r.badge, 100, 9)

                    if it.isPlanned then
                        r._bg:SetColorTexture(0.08, 0.16, 0.13, 0.95)
                        r:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 1)
                    elseif it.anyCapped then
                        r._bg:SetColorTexture(0.14, 0.12, 0.06, 0.95)
                        r:SetBorderColor(1.0, 0.82, 0.20, 0.95)
                    else
                        r._bg:SetColorTexture(0.065, 0.07, 0.095, (i % 2 == 1) and 0.92 or 0.70)
                        r:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
                    end
                    r:Show()
                    y = y - 53
                end
            end

            candScroll.content:SetHeight(math.max(math.max(200, candScroll:GetHeight() - 6), -y + 8))
            candScroll:UpdateBounds()
            return
        end

        pickerTitle:SetText((L["ITEM SELECTION & SEARCH (%s)"]):format(slotLabel))
        FitText(pickerTitle, PICKER_W - 46, 11)

        for _, b in ipairs(catButtons) do
            b:SetSelected(b._catKey == self.activeCategory, ACCENT)
        end

        local res = ns.BiSPlanner:GetSlotCandidates(self.selectedSlot, curScale, {
            category = self.activeCategory,
            search = self.searchText,
        })

        local y = -4
        local items = res.items or {}
        if #items == 0 then
            local empty = GetCandRow(1)
            empty:ClearAllPoints()
            empty:SetPoint("TOPLEFT", 4, y)
            empty:SetHeight(30)
            empty._rowKind = nil
            empty._itemID = nil
            empty._enchantID = nil
            empty._enchantEntry = nil
            empty._glow = false
            empty._blockedByPartner = false
            empty._isPlanned = false
            empty._bg:SetColorTexture(0, 0, 0, 0)
            empty:SetBorderColor(0, 0, 0, 0)
            empty.iconBox:Hide()
            empty.title:SetText(L["No matching items found."])
            empty.title:SetTextColor(0.68, 0.72, 0.80)
            empty.score:SetText("")
            empty.origin:SetText("")
            empty.badge:SetText("")
            empty:Show()
            y = -42
        else
            local limit = math.min(180, #items)
            for i = 1, limit do
                local it = items[i]
                local r = GetCandRow(i)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", 4, y)
                r:SetHeight(50)
                r._rowKind = "ITEM"
                r._itemID = it.itemID
                r._enchantID = nil
                r._enchantEntry = nil
                r._glow = it.glow
                r._blockedByPartner = it.blockedByPartner and true or false
                r._isPlanned = it.isPlanned

                r.iconBox:Show()
                r.icon:SetTexture(it.icon or 134400)
                local qr, qg, qb = QualityRGB(it.quality)
                r.iconBox:SetBorderColor(qr, qg, qb, 0.85)
                r.title:SetText(it.name or ("Item #" .. tostring(it.itemID)))
                if it.blockedByPartner then
                    r.title:SetTextColor(qr * 0.55, qg * 0.55, qb * 0.55)
                else
                    r.title:SetTextColor(qr, qg, qb)
                end
                FitText(r.title, PICKER_W - 166, 11)

                if it.loading then
                    r.score:SetText("...")
                    r.score:SetTextColor(0.55, 0.60, 0.68)
                else
                    local scoreStr = ns.Format(it.effectiveEP) .. " " .. L["PD-Score"]
                    if it.effectiveEP > 0.05 then
                        scoreStr = "+" .. scoreStr
                        if it.blockedByPartner then
                            r.score:SetTextColor(0.52, 0.68, 0.58)
                        else
                            r.score:SetTextColor(EMERALD[1], EMERALD[2], EMERALD[3])
                        end
                    elseif it.effectiveEP < -0.05 then
                        r.score:SetTextColor(1.0, 0.48, 0.42)
                    else
                        r.score:SetTextColor(0.68, 0.72, 0.78)
                    end
                    r.score:SetText(scoreStr)
                end

                r.origin:SetText(it.originText ~= "" and ("[" .. it.originText .. "]") or "")
                FitText(r.origin, PICKER_W - 84, 9)

                local badges = {}
                if it.isPlanned then
                    badges[#badges + 1] = "|cff33ff99[BiS]|r"
                elseif it.blockedByPartner then
                    badges[#badges + 1] = "|cffff6655[" .. L["Unique"] .. "]|r"
                elseif it.ownership == "EQUIPPED" then
                    badges[#badges + 1] = "|cff33ff99[" .. L["Equipped"] .. "]|r"
                elseif it.ownership == "BAGS" then
                    badges[#badges + 1] = "|cff00d1ff[" .. L["Bag"] .. "]|r"
                end
                if it.glow and not it.blockedByPartner then
                    badges[#badges + 1] = "|cffffd133[Cap]|r"
                end
                r.badge:SetText(table.concat(badges, " "))
                FitText(r.badge, 100, 9)

                if it.isPlanned then
                    r._bg:SetColorTexture(0.08, 0.16, 0.13, 0.95)
                    r:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 1)
                elseif it.blockedByPartner then
                    r._bg:SetColorTexture(0.13, 0.06, 0.065, 0.85)
                    r:SetBorderColor(0.55, 0.24, 0.24, 0.85)
                elseif it.glow then
                    r._bg:SetColorTexture(0.14, 0.12, 0.06, 0.95)
                    r:SetBorderColor(1.0, 0.82, 0.20, 0.95)
                else
                    r._bg:SetColorTexture(0.065, 0.07, 0.095, (i % 2 == 1) and 0.92 or 0.70)
                    r:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
                end
                r:Show()
                y = y - 53
            end
        end

        candScroll.content:SetHeight(math.max(math.max(200, candScroll:GetHeight() - 6), -y + 8))
        candScroll:UpdateBounds()
    end

    function tab:RefreshRecipes()
        for _, r in ipairs(recipeRows) do
            r:Hide()
        end

        local res = ns.BiSPlanner:GetRequiredRecipes(nil, {
            search = self.recipeSearch,
        })
        local items = res.items or {}
        if (res.pendingCount or 0) > 0 then
            recipeCountLabel:SetText((L["Loading %d items..."]):format(res.pendingCount))
        else
            recipeCountLabel:SetText((L["Required recipes for planned BiS items: %d / %d"]):format(res.owned or 0, res.total or 0))
        end
        FitText(recipeCountLabel, 530, 11)

        local y = -4
        if #items == 0 then
            local empty = GetRecipeRow(1)
            empty:ClearAllPoints()
            empty:SetPoint("TOPLEFT", 4, y)
            empty:SetHeight(32)
            empty._itemID = nil
            empty._owned = false
            empty._tooltipExtra = nil
            empty._bg:SetColorTexture(0, 0, 0, 0)
            empty:SetBorderColor(0, 0, 0, 0)
            empty.statusBox:Hide()
            empty.iconBox:Hide()
            empty.badge:Hide()
            empty.title:ClearAllPoints()
            empty.title:SetPoint("TOPLEFT", 12, -8)
            empty.title:SetWidth(RIGHT_W - 60)
            local emptyMsg = (ns.Trim(self.recipeSearch or "") ~= "")
                and L["No matching recipes found."]
                or L["No recipes required for your currently planned BiS items."]
            empty.title:SetText(emptyMsg)
            empty.title:SetTextColor(0.68, 0.72, 0.80)
            empty.profRight:SetText("")
            empty.origin:SetText("")
            empty:Show()
            y = -44
        else
            local rowW = RIGHT_W - 32
            local limit = math.min(250, #items)
            for i = 1, limit do
                local it = items[i]
                local r = GetRecipeRow(i)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", 4, y)
                r:SetHeight(44)
                r._itemID = it.itemID
                r._owned = it.owned

                r.statusBox:Show()
                if it.ownership == "KNOWN" then
                    r.statusBox:SetBorderColor(EMERALD[1], EMERALD[2], EMERALD[3], 0.9)
                    r.statusBox._bg:SetColorTexture(0.06, 0.20, 0.13, 1)
                    r.checkTex:SetVertexColor(EMERALD[1], EMERALD[2], EMERALD[3], 1)
                    r.checkTex:Show()
                elseif it.ownership == "BAGS" then
                    r.statusBox:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 0.9)
                    r.statusBox._bg:SetColorTexture(0.05, 0.16, 0.22, 1)
                    r.checkTex:SetVertexColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
                    r.checkTex:Show()
                else
                    r.statusBox:SetBorderColor(0.32, 0.36, 0.44, 0.9)
                    r.statusBox._bg:SetColorTexture(0.04, 0.045, 0.065, 1)
                    r.checkTex:Hide()
                end

                r.iconBox:Show()
                r.icon:SetTexture(it.icon or 134939)
                local qr, qg, qb = QualityRGB(it.quality)
                r.iconBox:SetBorderColor(qr, qg, qb, 0.85)

                r.title:ClearAllPoints()
                r.title:SetPoint("TOPLEFT", 68, -6)
                r.title:SetWidth(rowW - 310)
                r.title:SetText(it.name)
                r.title:SetTextColor(qr, qg, qb)
                FitText(r.title, rowW - 314, 11)

                r.profRight:SetText(it.skill > 0 and ("%s (%d)"):format(it.profName, it.skill) or it.profName)
                FitText(r.profRight, 156, 10)
                StyleRecipeBadge(r.badge, r.badgeText, it.ownership)

                local hasTarget = (it.targetItemID and it.targetItemID > 0 and it.targetName and it.targetName ~= "")
                local craftsLine = hasTarget and (L["Crafts: %s"]):format(it.targetName) or ""
                if hasTarget and it.slotLabel and it.slotLabel ~= "" then
                    craftsLine = craftsLine .. " (" .. it.slotLabel .. ")"
                end
                local fullSub = ""
                if craftsLine ~= "" and it.originText and it.originText ~= "" then
                    fullSub = craftsLine .. " · " .. it.originText
                elseif craftsLine ~= "" then
                    fullSub = craftsLine
                elseif it.originText and it.originText ~= "" then
                    fullSub = it.originText
                end
                r.origin:SetText(fullSub)
                FitText(r.origin, rowW - 84, 10)

                r._tooltipExtra = (craftsLine ~= "" and craftsLine) or (it.originText ~= "" and it.originText or nil)

                if it.owned then
                    r._bg:SetColorTexture(0.06, 0.13, 0.10, 0.85)
                    r:SetBorderColor(0.18, 0.45, 0.34, 0.9)
                else
                    r._bg:SetColorTexture(0.065, 0.07, 0.09, (i % 2 == 1) and 0.90 or 0.65)
                    r:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
                end
                r:Show()
                y = y - 46
            end
        end

        recipeScroll.content:SetHeight(math.max(VIEW_H - 44, -y + 8))
        recipeScroll:UpdateBounds()
    end

    function tab:Refresh()
        if not ns.BiSPlanner then
            return
        end
        local loaded = ns.BiSPlanner:EnsureDataLoaded()
        if not loaded then
            mainBox:Hide()
            missingBox:Show()
            return
        end
        missingBox:Hide()
        mainBox:Show()

        local activeProf = ns.BiSPlanner:GetActiveProfile()
        profDropBtn.text:SetText(activeProf and activeProf.name or L["Default BiS"])
        FitText(profDropBtn.text, 184, 11)

        local recCount = ns.BiSPlanner:GetTrackedRecipeCount()
        subRecipesBtn.text:SetText(recCount > 0 and (L["Recipes (%d)"]):format(recCount) or L["Recipes"])
        FitText(subRecipesBtn.text, 122, 11)
        subEquipBtn:SetSelected(self.subView == "EQUIP", ACCENT)
        subRecipesBtn:SetSelected(self.subView == "RECIPES", ACCENT)

        local curScale = ns.Scales and ns.Scales:GetSelected()
        if curScale then
            local color = ns.Scales.ColorCode(curScale.colorHex)
            scaleInfoLabel:SetText(color .. curScale.name .. "|r")
            FitText(scaleInfoLabel, 340, 11)
        else
            scaleInfoLabel:SetText("")
        end

        if self.subView == "RECIPES" then
            equipView:Hide()
            if UI.HideBiSPicker then UI:HideBiSPicker() end
            recipesView:Show()
            self:RefreshRecipes()
        else
            recipesView:Hide()
            equipView:Show()
            if ns.BiSPlanner and ns.BiSPlanner.RequestActiveProfileHydration then
                ns.BiSPlanner:RequestActiveProfileHydration()
            end
            self:RefreshPaperdoll()
            self:RefreshCenterPanel()
            if picker and picker:IsShown() then
                self:RefreshCandidates()
            end
        end
    end

    return tab
end

------------------------------------------------------------------------
-- Main Frame & Character Sheet Button
------------------------------------------------------------------------

function UI:BuildMainFrame()
    local f = CreateFrame("Frame", "PawnDynamicFrame", UIParent)
    f:SetSize(WIN_W, WIN_H)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    if f.SetToplevel then
        f:SetToplevel(true)
    end
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if UI._repositionBiSPicker then
            UI._repositionBiSPicker()
        end
    end)
    StylePanel(f, BG_DARK[1], BG_DARK[2], BG_DARK[3], BG_DARK[4])
    tinsert(_G.UISpecialFrames, "PawnDynamicFrame")
    self.frame = f

    -- Top Title Bar
    local titleBar = CreateFrame("Frame", nil, f)
    titleBar:SetPoint("TOPLEFT", 1, -1)
    titleBar:SetPoint("TOPRIGHT", -1, -1)
    titleBar:SetHeight(32)
    StylePanel(titleBar, 0.08, 0.085, 0.11, 1)

    local titleText = CreateLabel(titleBar, 14, 1, 1, 1)
    titleText:SetPoint("LEFT", 12, 0)
    titleText:SetText("|cff00d1ffPawn|r|cffffffffDynamic|r  |cff8892a0v" .. ns.version .. "|r")

    local closeBtn = CreateFlatButton(titleBar, 24, 22, "X", function()
        f:Hide()
    end)
    closeBtn:SetPoint("RIGHT", -6, 0)

    -- Left Column (Grouped Profile List)
    local leftCol = CreateFrame("Frame", nil, f)
    leftCol:SetPoint("TOPLEFT", 10, -40)
    leftCol:SetSize(LEFT_W, WIN_H - 92)
    StylePanel(leftCol, 0.07, 0.075, 0.095, 1)

    local listHdr = CreateLabel(leftCol, 12, ACCENT[1], ACCENT[2], ACCENT[3])
    listHdr:SetPoint("TOPLEFT", 10, -8)
    listHdr:SetText(L["Scale"])

    local listScroll = CreateScrollArea(leftCol, LEFT_W - 12, WIN_H - 134)
    listScroll:SetPoint("TOPLEFT", 6, -28)
    self.leftScroll = listScroll
    self.leftPool = {}

    local shiftHint = CreateLabel(leftCol, 9, 0.60, 0.64, 0.72)
    shiftHint:SetPoint("BOTTOMLEFT", 8, 6)
    shiftHint:SetText(L["Shift+Click: Toggle Tooltip"])

    -- Right Content Area
    local rightArea = CreateFrame("Frame", nil, f)
    rightArea:SetPoint("TOPLEFT", leftCol, "TOPRIGHT", 8, 0)
    rightArea:SetSize(RIGHT_W, WIN_H - 92)
    StylePanel(rightArea, 0.07, 0.075, 0.095, 1)

    self.tabs = {
        { id = 1, label = L["Scale"], page = BuildScaleTab(rightArea) },
        { id = 2, label = L["Weights"], page = BuildWeightsTab(rightArea) },
        { id = 3, label = L["Caps & Dynamics"], page = BuildCapsTab(rightArea) },
        { id = 4, label = L["Compare"], page = BuildCompareTab(rightArea) },
        { id = 5, label = L["Enchants"], page = BuildEnchantsTab(rightArea) },
        { id = 6, label = L["BiS Planner"], page = BuildBiSPlannerTab(rightArea) },
        { id = 7, label = L["Options"], page = BuildOptionsTab(rightArea) },
        { id = 8, label = L["Getting started / About"], page = BuildAboutTab(rightArea) },
    }

    -- 8 Bottom Tabs
    self.tabButtons = {}
    local tabCount = #self.tabs
    local tabGap = 4
    local tabW = math.floor((WIN_W - 20 - (tabCount - 1) * tabGap) / tabCount)
    for i, t in ipairs(self.tabs) do
        local tb = CreateFlatButton(f, tabW, 28, t.label, function()
            UI:SelectTab(i)
        end)
        tb:SetPoint("BOTTOMLEFT", 10 + (i - 1) * (tabW + tabGap), 10)
        FitText(tb.text, tabW - 8, 11)
        self.tabButtons[i] = tb
        t.page:Hide()
    end

    f:SetScript("OnShow", function()
        UI:Refresh()
    end)
    f:SetScript("OnHide", function()
        if UI.HideBiSPicker then
            UI:HideBiSPicker()
        end
    end)

    self:SelectTab(1)
    f:Hide()
end

function UI:SelectTab(tabIdx)
    self.activeTab = tabIdx
    if tabIdx ~= 6 and self.HideBiSPicker then
        self:HideBiSPicker()
    end
    for i, t in ipairs(self.tabs) do
        local isSel = (i == tabIdx)
        t.page:SetShown(isSel)
        self.tabButtons[i]:SetSelected(isSel, ACCENT)
    end
    self:Refresh()
end

function UI:RefreshLeftList()
    if not self.leftScroll then
        return
    end
    for _, item in ipairs(self.leftPool) do
        item:Hide()
    end

    local myScales, otherScales, starterScales = ns.Scales:GetGrouped()
    local selected = ns.Scales:GetSelected()
    local entries = {}

    local function PushHeader(title)
        entries[#entries + 1] = { isHeader = true, text = title }
    end
    local function PushScale(s)
        entries[#entries + 1] = { scale = s }
    end

    PushHeader(L["My scales"])
    for _, s in ipairs(myScales) do PushScale(s) end
    if #otherScales > 0 then
        PushHeader(L["Other scales"])
        for _, s in ipairs(otherScales) do PushScale(s) end
    end
    PushHeader(L["Starter templates"])
    for _, s in ipairs(starterScales) do PushScale(s) end

    local y = -4
    for i, entry in ipairs(entries) do
        local row = self.leftPool[i]
        if not row then
            row = CreateFrame("Button", nil, self.leftScroll.content)
            row:SetSize(LEFT_W - 26, 22)
            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()
            row.dot = row:CreateTexture(nil, "ARTWORK")
            row.dot:SetSize(8, 8)
            row.dot:SetPoint("LEFT", 6, 0)
            row.label = CreateLabel(row, 11, 0.90, 0.92, 0.95)
            row.label:SetPoint("LEFT", 20, 0)
            row.label:SetPoint("RIGHT", -4, 0)
            self.leftPool[i] = row
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 2, y)
        row:Show()

        if entry.isHeader then
            row.dot:Hide()
            row.bg:SetColorTexture(0.05, 0.055, 0.075, 0.85)
            row.label:ClearAllPoints()
            row.label:SetPoint("LEFT", 6, 0)
            row.label:SetText(entry.text)
            row.label:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])
            row:SetScript("OnClick", nil)
        else
            local s = entry.scale
            local isSel = selected and selected.id == s.id
            local isVis = ns.Scales:IsVisible(s.id)
            local r, g, b = ns.Scales.HexToRGB(s.colorHex)
            row.dot:Show()
            row.dot:SetColorTexture(r, g, b, isVis and 1 or 0.35)
            row.label:ClearAllPoints()
            row.label:SetPoint("LEFT", 20, 0)
            row.label:SetPoint("RIGHT", -4, 0)
            row.label:SetText(s.name)
            if isSel then
                row.bg:SetColorTexture(0.12, 0.22, 0.28, 0.95)
                row.label:SetTextColor(1, 1, 1)
            else
                row.bg:SetColorTexture(0.09, 0.095, 0.12, 0.6)
                row.label:SetTextColor(isVis and 0.90 or 0.55, isVis and 0.92 or 0.57, isVis and 0.95 or 0.62)
            end
            row:SetScript("OnClick", function()
                if IsShiftKeyDown() then
                    ns.Scales:SetVisible(s.id, not ns.Scales:IsVisible(s.id))
                end
                ns.Scales:SelectForEdit(s.id)
                UI:Refresh()
            end)
        end
        y = y - 23
    end

    self.leftScroll.content:SetHeight(math.max(400, -y + 8))
    self.leftScroll:UpdateBounds()
end

function UI:Refresh()
    if not self.frame or not self.frame:IsShown() then
        return
    end
    self:RefreshLeftList()
    local curTab = self.tabs[self.activeTab or 1]
    if curTab and curTab.page and curTab.page.Refresh then
        curTab.page:Refresh()
    end
end

function UI:Toggle()
    if not self.frame then
        self:BuildMainFrame()
    end
    local nextShow = not self.frame:IsShown()
    self.frame:SetShown(nextShow)
    if nextShow and self.frame.Raise then
        self.frame:Raise()
    end
end

------------------------------------------------------------------------
-- Character Sheet Button (PaperDollItemsFrame / PaperDollFrame)
------------------------------------------------------------------------

function UI:UpdatePaperDollButton()
    local parent = _G.PaperDollItemsFrame or _G.PaperDollFrame
    if not parent then
        return
    end
    if not self.charButton then
        local btn = CreateFlatButton(parent, 86, 20, "PawnDynamic", function(_, mouseBtn)
            if mouseBtn == "RightButton" then
                if ns.Checklist and ns.Checklist.Toggle then
                    ns.Checklist:Toggle()
                end
            else
                UI:Toggle()
            end
        end)
        btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        btn._gearScoreCache = { generation = -1, scores = {} }
        btn:SetScript("OnEnter", function(self)
            self:SetBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
            GameTooltip:ClearLines()
            GameTooltip:AddLine("|cff00d1ffPawnDynamic|r", 1, 1, 1)
            GameTooltip:AddLine(L["Click to open PawnDynamic"], 0.85, 0.88, 0.92)
            GameTooltip:AddLine(L["Right-Click: Open BiS Checklist"], 0.72, 0.88, 0.96)
            if ns.ready then
                local tracked = ns.Scales:GetTracked()
                if #tracked > 0 then
                    local cache = self._gearScoreCache
                    local curGen = ns.generation or 0
                    if cache.generation ~= curGen then
                        cache.generation = curGen
                        cache.scores = {}
                    end
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine(L["Total gear score"] .. ":", 1, 1, 1)
                    for _, s in ipairs(tracked) do
                        local total = cache.scores[s.id]
                        if total == nil then
                            local sum = 0
                            local complete = true
                            for slot = 1, 18 do
                                if slot ~= 4 then
                                    local lnk = ns.PlainText(GetInventoryItemLink("player", slot))
                                    if lnk then
                                        local info = ns.Parser:Get(lnk)
                                        if info then
                                            sum = sum + ns.Scales:ScoreItem(info, s, { replacedItems = { info } })
                                        elseif info == nil then
                                            complete = false
                                        end
                                    end
                                end
                            end
                            total = sum
                            if complete then
                                cache.scores[s.id] = total
                            end
                        end
                        GameTooltip:AddDoubleLine(ns.Scales.ColorCode(s.colorHex) .. s.name .. "|r", ns.Format(total), 1, 1, 1, 1, 1, 1)
                    end
                end
            end
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function(self)
            self:SetBorderColor(BORDER_IDLE[1], BORDER_IDLE[2], BORDER_IDLE[3], 1)
            GameTooltip:Hide()
        end)
        self.charButton = btn
    end

    local pos = ns.options and ns.options.buttonPosition or "RIGHT"
    self.charButton:ClearAllPoints()
    if pos == "HIDDEN" then
        self.charButton:Hide()
    elseif pos == "LEFT" then
        local anchor = _G.CharacterWristSlot or parent
        self.charButton:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", -2, -10)
        self.charButton:Show()
    else
        local anchor = _G.CharacterTrinket1Slot or parent
        self.charButton:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 2, -10)
        self.charButton:Show()
    end
end

function UI:Init()
    self:UpdatePaperDollButton()
    ns:On("REFRESH", function()
        self:Refresh()
    end)
    ns:On("BIS_DATA_UPDATED", function()
        if self.frame and self.frame:IsShown() and self.activeTab == 6 then
            local curTab = self.tabs and self.tabs[6]
            if curTab and curTab.page and curTab.page.Refresh then
                curTab.page:Refresh()
            end
        end
    end)
end
