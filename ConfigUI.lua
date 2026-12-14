local _, ns = ...
local L = ns.L

-- ============================================================================
-- PALETA E PRIMITIVAS FLAT DARK (INDEPENDENTE DOS TEMPLATES DA BLIZZARD)
-- ============================================================================
local WHITE = "Interface\\Buttons\\WHITE8x8"

local C = {
    bgMain       = { 0.07, 0.08, 0.10, 0.96 },
    bgSurface    = { 0.10, 0.11, 0.14, 0.96 },
    bgElevated   = { 0.13, 0.15, 0.19, 1.00 },
    bgInput      = { 0.05, 0.06, 0.08, 1.00 },
    hover        = { 0.16, 0.19, 0.24, 1.00 },
    border       = { 0.22, 0.25, 0.30, 0.95 },
    borderSubtle = { 0.16, 0.18, 0.23, 0.90 },
    accent       = { 0.95, 0.76, 0.25, 1.00 },
    accentBg     = { 0.28, 0.22, 0.07, 0.95 },
    accentHover  = { 0.38, 0.30, 0.09, 1.00 },
    danger       = { 0.90, 0.34, 0.34, 1.00 },
    dangerBg     = { 0.26, 0.09, 0.10, 0.95 },
    dangerHover  = { 0.38, 0.12, 0.13, 1.00 },
    textPrimary  = { 0.93, 0.94, 0.96, 1.00 },
    textSecond   = { 0.62, 0.66, 0.72, 1.00 },
    textMuted    = { 0.43, 0.47, 0.54, 1.00 },
    toggleOff    = { 0.20, 0.22, 0.27, 1.00 },
    knobOff      = { 0.60, 0.64, 0.70, 1.00 },
    success      = { 0.32, 0.82, 0.48, 1.00 },
}

local BACKDROP_1PX = {
    bgFile = WHITE,
    edgeFile = WHITE,
    edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

local function ApplyBackdrop(frame, bg, border)
    frame:SetBackdrop(BACKDROP_1PX)
    frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
    frame:SetBackdropBorderColor(border[1], border[2], border[3], border[4] or 1)
end

local function SetColorText(fs, color, text)
    fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    if text ~= nil then fs:SetText(text) end
end

local function CreateButton(parent, w, h, text, onClick, variant)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(w, h)
    btn.variant = variant or "default"

    local bg = C.bgElevated
    local bgHover = C.hover
    local border = C.border
    local txtColor = C.textPrimary

    if btn.variant == "accent" then
        bg = C.accentBg
        bgHover = C.accentHover
        border = C.accent
        txtColor = C.accent
    elseif btn.variant == "danger" then
        bg = C.dangerBg
        bgHover = C.dangerHover
        border = C.danger
        txtColor = C.danger
    end

    btn.bgColor = bg
    btn.bgHover = bgHover
    btn.borderColor = border
    ApplyBackdrop(btn, bg, border)

    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.label:SetPoint("CENTER")
    SetColorText(btn.label, txtColor, text)

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(self.bgHover[1], self.bgHover[2], self.bgHover[3], self.bgHover[4])
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(self.bgColor[1], self.bgColor[2], self.bgColor[3], self.bgColor[4])
    end)
    if onClick then
        btn:SetScript("OnClick", onClick)
    end
    return btn
end

local function CreateMiniCheckbox(parent, size)
    size = size or 14
    local cb = CreateFrame("Button", nil, parent, "BackdropTemplate")
    cb:SetSize(size, size)
    cb.checked = false
    ApplyBackdrop(cb, C.bgInput, C.border)

    cb.fill = cb:CreateTexture(nil, "OVERLAY")
    cb.fill:SetTexture(WHITE)
    cb.fill:SetPoint("TOPLEFT", 3, -3)
    cb.fill:SetPoint("BOTTOMRIGHT", -3, 3)
    cb.fill:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 1)
    cb.fill:Hide()

    function cb:SetChecked(state)
        self.checked = state and true or false
        if self.checked then
            self.fill:Show()
            self:SetBackdropBorderColor(C.accent[1], C.accent[2], C.accent[3], 1)
        else
            self.fill:Hide()
            self:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], C.border[4])
        end
    end

    function cb:GetChecked()
        return self.checked
    end

    return cb
end

local function CreateToggle(parent, width, labelText, getter, setter)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(width, 28)

    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.label:SetPoint("LEFT", 0, 0)
    row.label:SetPoint("RIGHT", -46, 0)
    row.label:SetJustifyH("LEFT")
    SetColorText(row.label, C.textPrimary, labelText)

    row.pill = CreateFrame("Frame", nil, row, "BackdropTemplate")
    row.pill:SetSize(36, 18)
    row.pill:SetPoint("RIGHT", 0, 0)
    ApplyBackdrop(row.pill, C.toggleOff, C.border)

    row.knob = row.pill:CreateTexture(nil, "OVERLAY")
    row.knob:SetTexture(WHITE)
    row.knob:SetSize(12, 12)
    row.knob:SetPoint("LEFT", 3, 0)
    row.knob:SetVertexColor(C.knobOff[1], C.knobOff[2], C.knobOff[3], 1)

    function row:Refresh()
        local on = getter and getter() and true or false
        self.knob:ClearAllPoints()
        if on then
            self.pill:SetBackdropColor(C.accent[1], C.accent[2], C.accent[3], 1)
            self.pill:SetBackdropBorderColor(C.accent[1], C.accent[2], C.accent[3], 1)
            self.knob:SetPoint("RIGHT", -3, 0)
            self.knob:SetVertexColor(C.bgMain[1], C.bgMain[2], C.bgMain[3], 1)
        else
            self.pill:SetBackdropColor(C.toggleOff[1], C.toggleOff[2], C.toggleOff[3], 1)
            self.pill:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], C.border[4])
            self.knob:SetPoint("LEFT", 3, 0)
            self.knob:SetVertexColor(C.knobOff[1], C.knobOff[2], C.knobOff[3], 1)
        end
    end

    row:SetScript("OnEnter", function(self)
        SetColorText(self.label, C.accent)
    end)
    row:SetScript("OnLeave", function(self)
        SetColorText(self.label, C.textPrimary)
    end)
    row:SetScript("OnClick", function(self)
        local nextState = not (getter and getter())
        if setter then setter(nextState) end
        self:Refresh()
    end)

    row:Refresh()
    return row
end

local function CreateEditBox(parent, width, height, placeholder, numeric)
    local wrap = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    wrap:SetSize(width, height)
    ApplyBackdrop(wrap, C.bgInput, C.border)

    local edit = CreateFrame("EditBox", nil, wrap)
    edit:SetPoint("TOPLEFT", 6, -2)
    edit:SetPoint("BOTTOMRIGHT", -6, 2)
    edit:SetAutoFocus(false)
    edit:SetFontObject("GameFontHighlightSmall")
    edit:SetTextColor(C.textPrimary[1], C.textPrimary[2], C.textPrimary[3], 1)
    if numeric then edit:SetNumeric(true) end

    local ph = wrap:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ph:SetPoint("LEFT", 7, 0)
    ph:SetPoint("RIGHT", -7, 0)
    ph:SetJustifyH("LEFT")
    SetColorText(ph, C.textMuted, placeholder or "")

    local function UpdatePlaceholder()
        if (edit:GetText() or "") == "" and not edit:HasFocus() then
            ph:Show()
        else
            ph:Hide()
        end
    end

    edit:SetScript("OnEditFocusGained", function()
        wrap:SetBackdropBorderColor(C.accent[1], C.accent[2], C.accent[3], 1)
        ph:Hide()
    end)
    edit:SetScript("OnEditFocusLost", function()
        wrap:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], C.border[4])
        UpdatePlaceholder()
    end)
    edit:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    wrap.edit = edit
    wrap.placeholder = ph
    wrap.UpdatePlaceholder = UpdatePlaceholder
    return wrap
end

local function CreateSlider(parent, width, labelText, minVal, maxVal, step, getter, setter)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(width, 44)

    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.label:SetPoint("TOPLEFT", 0, 0)
    SetColorText(row.label, C.textPrimary, labelText)

    local btnPlus = CreateButton(row, 18, 18, "+", nil)
    btnPlus:SetPoint("TOPRIGHT", 0, 1)

    local inputWrap = CreateEditBox(row, 40, 18, "", true)
    inputWrap:SetPoint("RIGHT", btnPlus, "LEFT", -4, 0)

    local btnMinus = CreateButton(row, 18, 18, "-", nil)
    btnMinus:SetPoint("RIGHT", inputWrap, "LEFT", -4, 0)

    local trackHit = CreateFrame("Frame", nil, row)
    trackHit:SetPoint("TOPLEFT", 0, -24)
    trackHit:SetPoint("TOPRIGHT", 0, -24)
    trackHit:SetHeight(16)
    trackHit:EnableMouse(true)

    local trackBg = trackHit:CreateTexture(nil, "BACKGROUND")
    trackBg:SetTexture(WHITE)
    trackBg:SetHeight(4)
    trackBg:SetPoint("LEFT", 0, 0)
    trackBg:SetPoint("RIGHT", 0, 0)
    trackBg:SetVertexColor(C.bgInput[1], C.bgInput[2], C.bgInput[3], 1)

    local trackBorder = trackHit:CreateTexture(nil, "BORDER")
    trackBorder:SetTexture(WHITE)
    trackBorder:SetHeight(6)
    trackBorder:SetPoint("LEFT", -1, 0)
    trackBorder:SetPoint("RIGHT", 1, 0)
    trackBorder:SetVertexColor(C.borderSubtle[1], C.borderSubtle[2], C.borderSubtle[3], 0.6)

    local fill = trackHit:CreateTexture(nil, "ARTWORK")
    fill:SetTexture(WHITE)
    fill:SetHeight(4)
    fill:SetPoint("LEFT", trackBg, "LEFT", 0, 0)
    fill:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 1)

    local thumb = CreateFrame("Frame", nil, trackHit, "BackdropTemplate")
    thumb:SetSize(12, 12)
    ApplyBackdrop(thumb, C.accent, C.bgMain)

    local function Normalize(val)
        val = tonumber(val) or minVal
        val = minVal + math.floor(((val - minVal) / step) + 0.5) * step
        if val < minVal then val = minVal elseif val > maxVal then val = maxVal end
        return math.floor(val + 0.5)
    end

    local function SyncVisual(val)
        val = Normalize(val)
        local span = maxVal - minVal
        local ratio = span > 0 and ((val - minVal) / span) or 0
        local w = trackHit:GetWidth()
        if not w or w <= 0 then w = width end
        local thumbX = ratio * math.max(1, w - 12)
        thumb:ClearAllPoints()
        thumb:SetPoint("LEFT", trackHit, "LEFT", thumbX, 0)
        fill:SetWidth(math.max(1, thumbX + 6))
        if not inputWrap.edit:HasFocus() then
            inputWrap.edit:SetText(tostring(val))
            inputWrap.UpdatePlaceholder()
        end
    end

    local function CommitValue(val)
        val = Normalize(val)
        if setter then setter(val) end
        SyncVisual(val)
    end

    local function ValueFromCursor()
        local left = trackHit:GetLeft()
        local w = trackHit:GetWidth()
        if not left or not w or w <= 0 then return getter() end
        local scale = trackHit:GetEffectiveScale()
        local cx = (GetCursorPosition() / scale) - left
        local ratio = math.max(0, math.min(1, cx / w))
        return minVal + ratio * (maxVal - minVal)
    end

    trackHit:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        CommitValue(ValueFromCursor())
        self:SetScript("OnUpdate", function()
            CommitValue(ValueFromCursor())
        end)
    end)
    trackHit:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    trackHit:SetScript("OnSizeChanged", function()
        SyncVisual(getter and getter() or minVal)
    end)

    btnMinus:SetScript("OnClick", function()
        CommitValue((getter and getter() or minVal) - step)
    end)
    btnPlus:SetScript("OnClick", function()
        CommitValue((getter and getter() or minVal) + step)
    end)

    inputWrap.edit:SetScript("OnEnterPressed", function(self)
        CommitValue(self:GetText())
        self:ClearFocus()
    end)
    inputWrap.edit:SetScript("OnEditFocusLost", function(self)
        inputWrap:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], C.border[4])
        SyncVisual(getter and getter() or minVal)
    end)

    function row:Refresh()
        SyncVisual(getter and getter() or minVal)
    end

    row:Refresh()
    return row
end

local function CreateScrollArea(parent)
    local container = CreateFrame("Frame", nil, parent)

    local sf = CreateFrame("ScrollFrame", nil, container)
    sf:SetPoint("TOPLEFT", 0, 0)
    sf:SetPoint("BOTTOMRIGHT", -12, 0)
    sf:EnableMouseWheel(true)

    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(400, 100)
    sf:SetScrollChild(content)

    local track = CreateFrame("Frame", nil, container)
    track:SetPoint("TOPRIGHT", 0, 0)
    track:SetPoint("BOTTOMRIGHT", 0, 0)
    track:SetWidth(6)
    track:EnableMouse(true)

    local trackTex = track:CreateTexture(nil, "BACKGROUND")
    trackTex:SetTexture(WHITE)
    trackTex:SetAllPoints(true)
    trackTex:SetVertexColor(C.bgInput[1], C.bgInput[2], C.bgInput[3], 0.9)

    local thumb = CreateFrame("Frame", nil, track)
    thumb:SetWidth(6)
    thumb:SetHeight(40)
    thumb:EnableMouse(true)

    local thumbTex = thumb:CreateTexture(nil, "OVERLAY")
    thumbTex:SetTexture(WHITE)
    thumbTex:SetAllPoints(true)
    thumbTex:SetVertexColor(C.border[1], C.border[2], C.border[3], 1)

    local function UpdateThumb()
        local maxScroll = sf:GetVerticalScrollRange() or 0
        if maxScroll <= 1 then
            track:Hide()
            sf:SetPoint("BOTTOMRIGHT", 0, 0)
            return
        end
        track:Show()
        sf:SetPoint("BOTTOMRIGHT", -12, 0)

        local viewH = sf:GetHeight() or 1
        local contentH = math.max(viewH + maxScroll, 1)
        local trackH = math.max(track:GetHeight() or viewH, 1)
        local thumbH = math.max(24, math.min(trackH, (viewH / contentH) * trackH))
        thumb:SetHeight(thumbH)

        local cur = sf:GetVerticalScroll() or 0
        local ratio = math.max(0, math.min(1, cur / maxScroll))
        local offset = ratio * math.max(0, trackH - thumbH)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", track, "TOP", 0, -offset)
    end

    sf:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = self:GetVerticalScrollRange() or 0
        local cur = self:GetVerticalScroll() or 0
        local nextVal = math.max(0, math.min(maxScroll, cur - delta * 36))
        self:SetVerticalScroll(nextVal)
    end)
    sf:SetScript("OnVerticalScroll", UpdateThumb)
    sf:SetScript("OnScrollRangeChanged", UpdateThumb)
    sf:SetScript("OnSizeChanged", function(self, w)
        if w and w > 0 then content:SetWidth(w) end
        UpdateThumb()
    end)

    thumb:SetScript("OnEnter", function()
        thumbTex:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 1)
    end)
    thumb:SetScript("OnLeave", function()
        thumbTex:SetVertexColor(C.border[1], C.border[2], C.border[3], 1)
    end)
    thumb:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local scale = track:GetEffectiveScale()
        local startY = select(2, GetCursorPosition()) / scale
        local startScroll = sf:GetVerticalScroll() or 0
        self:SetScript("OnUpdate", function()
            local maxScroll = sf:GetVerticalScrollRange() or 0
            local trackH = math.max(1, (track:GetHeight() or 1) - (thumb:GetHeight() or 24))
            if maxScroll <= 0 then return end
            local curY = select(2, GetCursorPosition()) / scale
            local deltaY = startY - curY
            local newScroll = math.max(0, math.min(maxScroll, startScroll + (deltaY / trackH) * maxScroll))
            sf:SetVerticalScroll(newScroll)
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    track:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local maxScroll = sf:GetVerticalScrollRange() or 0
        if maxScroll <= 0 then return end
        local top = self:GetTop()
        local h = self:GetHeight()
        if not top or not h or h <= 0 then return end
        local cy = select(2, GetCursorPosition()) / self:GetEffectiveScale()
        local ratio = math.max(0, math.min(1, (top - cy) / h))
        sf:SetVerticalScroll(ratio * maxScroll)
    end)

    container.scrollFrame = sf
    container.content = content
    container.UpdateThumb = UpdateThumb
    return container
end

-- ============================================================================
-- POPUP COMPARTILHADO PARA DROPDOWNS FLAT
-- ============================================================================
local dropdownDismiss
local dropdownPopup
local dropdownButtons = {}

local function CloseDropdownPopup()
    if dropdownPopup then dropdownPopup:Hide() end
    if dropdownDismiss then dropdownDismiss:Hide() end
end

local function EnsureDropdownPopup()
    if dropdownPopup then return end

    dropdownDismiss = CreateFrame("Button", "MC_FlatDropdownDismiss", UIParent)
    dropdownDismiss:SetAllPoints(UIParent)
    dropdownDismiss:SetFrameStrata("FULLSCREEN_DIALOG")
    dropdownDismiss:SetFrameLevel(90)
    dropdownDismiss:Hide()
    dropdownDismiss:SetScript("OnClick", CloseDropdownPopup)

    dropdownPopup = CreateFrame("Frame", "MC_FlatDropdownPopup", UIParent, "BackdropTemplate")
    dropdownPopup:SetFrameStrata("FULLSCREEN_DIALOG")
    dropdownPopup:SetFrameLevel(100)
    ApplyBackdrop(dropdownPopup, C.bgSurface, C.border)
    dropdownPopup:Hide()

    dropdownPopup.scroll = CreateScrollArea(dropdownPopup)
    dropdownPopup.scroll:SetPoint("TOPLEFT", 4, -4)
    dropdownPopup.scroll:SetPoint("BOTTOMRIGHT", -4, 4)
end

local function CreateDropdown(parent, width, getOptions, getValue, getDisplayText, onSelect)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(width, 26)
    ApplyBackdrop(btn, C.bgInput, C.border)

    btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.text:SetPoint("LEFT", 8, 0)
    btn.text:SetPoint("RIGHT", -22, 0)
    btn.text:SetJustifyH("LEFT")
    btn.text:SetWordWrap(false)
    SetColorText(btn.text, C.textPrimary, "")

    btn.arrow = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.arrow:SetPoint("RIGHT", -7, 0)
    SetColorText(btn.arrow, C.accent, "v")

    function btn:Refresh()
        local txt = getDisplayText and getDisplayText() or ""
        SetColorText(self.text, C.textPrimary, txt)
    end

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(C.accent[1], C.accent[2], C.accent[3], 1)
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], C.border[4])
    end)

    btn:SetScript("OnClick", function(self)
        EnsureDropdownPopup()
        if dropdownPopup:IsShown() and dropdownPopup.owner == self then
            CloseDropdownPopup()
            return
        end

        local options = getOptions and getOptions() or {}
        local curVal = getValue and getValue()
        local visibleRows = math.min(#options, 10)
        local popupH = math.max(30, visibleRows * 24 + 8)

        dropdownPopup.owner = self
        dropdownPopup:ClearAllPoints()
        dropdownPopup:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -2)
        dropdownPopup:SetSize(math.max(self:GetWidth(), 160), popupH)

        local content = dropdownPopup.scroll.content
        for _, b in ipairs(dropdownButtons) do b:Hide() end

        for idx, opt in ipairs(options) do
            local optBtn = dropdownButtons[idx]
            if not optBtn then
                optBtn = CreateFrame("Button", nil, content, "BackdropTemplate")
                optBtn:SetHeight(24)
                optBtn.label = optBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                optBtn.label:SetPoint("LEFT", 8, 0)
                optBtn.label:SetPoint("RIGHT", -8, 0)
                optBtn.label:SetJustifyH("LEFT")
                optBtn.label:SetWordWrap(false)
                optBtn:SetScript("OnEnter", function(b)
                    b:SetBackdropColor(C.hover[1], C.hover[2], C.hover[3], 1)
                end)
                optBtn:SetScript("OnLeave", function(b)
                    if b.isSelected then
                        b:SetBackdropColor(C.accentBg[1], C.accentBg[2], C.accentBg[3], 1)
                    else
                        b:SetBackdropColor(0, 0, 0, 0)
                    end
                end)
                optBtn:SetScript("OnClick", function(b)
                    CloseDropdownPopup()
                    if b.onPick then b.onPick(b.optValue, b.optText) end
                end)
                dropdownButtons[idx] = optBtn
            end

            local optVal = type(opt) == "table" and opt.value or opt
            local optTxt = type(opt) == "table" and opt.label or tostring(opt)
            optBtn.optValue = optVal
            optBtn.optText = optTxt
            optBtn.isSelected = (optVal == curVal)
            optBtn.onPick = function(val, txt)
                if onSelect then onSelect(val, txt) end
                self:Refresh()
            end

            optBtn:ClearAllPoints()
            optBtn:SetPoint("TOPLEFT", 0, -((idx - 1) * 24))
            optBtn:SetPoint("TOPRIGHT", 0, -((idx - 1) * 24))
            optBtn:SetBackdrop(BACKDROP_1PX)
            optBtn:SetBackdropBorderColor(0, 0, 0, 0)
            if optBtn.isSelected then
                optBtn:SetBackdropColor(C.accentBg[1], C.accentBg[2], C.accentBg[3], 1)
                SetColorText(optBtn.label, C.accent, optTxt)
            else
                optBtn:SetBackdropColor(0, 0, 0, 0)
                SetColorText(optBtn.label, C.textPrimary, optTxt)
            end
            optBtn:Show()
        end

        content:SetHeight(math.max(24, #options * 24))
        content:SetWidth(dropdownPopup:GetWidth() - 20)
        dropdownPopup.scroll.scrollFrame:SetVerticalScroll(0)
        dropdownPopup.scroll.UpdateThumb()

        dropdownDismiss:Show()
        dropdownPopup:Show()
    end)

    btn:Refresh()
    return btn
end

local function CreateCard(parent, titleText)
    local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    ApplyBackdrop(card, C.bgSurface, C.borderSubtle)

    if titleText then
        card.title = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        card.title:SetPoint("TOPLEFT", 14, -12)
        SetColorText(card.title, C.accent, titleText)
    end
    return card
end

-- ============================================================================
-- JANELA PRINCIPAL STANDALONE
-- ============================================================================
local mainWindow
local activeTab = "currencies"
local tabButtons = {}
local tabPanels = {}
local refreshCallbacks = {}

-- Cache de ícones por chave "type:id" durante a sessão
local iconCache = {}
local function GetEntryIcon(data)
    local key = data.key or ((data.type or "item") .. ":" .. data.id)
    if iconCache[key] then return iconCache[key] end

    local icon
    if data.type == "currency" then
        local info = C_CurrencyInfo.GetBasicCurrencyInfo(data.id)
        icon = info and info.icon
    else
        icon = C_Item.GetItemIconByID(data.id)
    end
    icon = icon or "Interface\\Icons\\INV_Misc_QuestionMark"
    iconCache[key] = icon
    return icon
end

local function IsItemVisible(data)
    if not MyCurrenciesDB or not MyCurrenciesDB.visibility then return true end
    local dataKey = data.key or ((data.type or "item") .. ":" .. data.id)
    local val = MyCurrenciesDB.visibility[dataKey]
    if val == nil then val = MyCurrenciesDB.visibility[data.id] end
    if val == nil then return true end
    return val and true or false
end

local function SwitchTab(tabKey)
    activeTab = tabKey
    for key, btn in pairs(tabButtons) do
        local selected = (key == tabKey)
        if selected then
            btn:SetBackdropColor(C.bgElevated[1], C.bgElevated[2], C.bgElevated[3], 1)
            btn.indicator:Show()
            SetColorText(btn.label, C.accent)
        else
            btn:SetBackdropColor(0, 0, 0, 0)
            btn.indicator:Hide()
            SetColorText(btn.label, C.textSecond)
        end
    end
    for key, panel in pairs(tabPanels) do
        if key == tabKey then panel:Show() else panel:Hide() end
    end
    if refreshCallbacks[tabKey] then
        refreshCallbacks[tabKey]()
    end
end

-- ============================================================================
-- ABA 1: MOEDAS (BUSCA + ACORDEÃO DE CATEGORIAS + GRID 2 COLUNAS)
-- ============================================================================
local collapsedCategories = {}
local catRowPool = {}
local itemCellPool = {}
local activeItemCellsByIndex = {}
local currenciesScroll
local currenciesSearch
local currenciesCountLabel
local currentSearchFilter = ""
local RebuildCurrenciesList

local function OnCategoryCheckClick(self)
    local cat = self.catName
    if not cat then return end
    local newState = not self:GetChecked()
    local tracked = ns.GetTrackedData()
    for _, v in ipairs(tracked) do
        if v.cat == cat then
            local kKey = v.key or ((v.type or "item") .. ":" .. v.id)
            MyCurrenciesDB.visibility[kKey] = newState
        end
    end
    ns.RequestUpdateDisplay()
    if RebuildCurrenciesList then RebuildCurrenciesList() end
end

local function OnCategoryHeaderClick(self)
    local cat = self.catName
    if not cat then return end
    collapsedCategories[cat] = not collapsedCategories[cat]
    if RebuildCurrenciesList then RebuildCurrenciesList() end
end

local function ToggleItemVisibility(data)
    if not data then return end
    local dataKey = data.key or ((data.type or "item") .. ":" .. data.id)
    MyCurrenciesDB.visibility[dataKey] = not IsItemVisible(data)
    ns.RequestUpdateDisplay()
    if RebuildCurrenciesList then RebuildCurrenciesList() end
end

local function OnItemCellClick(self)
    ToggleItemVisibility(self.data)
end

local function OnItemCellCheckClick(self)
    ToggleItemVisibility(self:GetParent().data)
end

local function OnItemCellEnter(self)
    self:SetBackdropColor(C.hover[1], C.hover[2], C.hover[3], 1)
    if not self.data then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if self.data.type == "item" then
        GameTooltip:SetItemByID(self.data.id)
    else
        GameTooltip:SetCurrencyByID(self.data.id)
    end
    GameTooltip:Show()
end

local function OnItemCellLeave(self)
    self:SetBackdropColor(C.bgSurface[1], C.bgSurface[2], C.bgSurface[3], 1)
    GameTooltip:Hide()
end

local function GetCategoryRow(idx, content)
    local row = catRowPool[idx]
    if not row then
        row = CreateFrame("Button", nil, content, "BackdropTemplate")
        row:SetHeight(26)
        ApplyBackdrop(row, C.bgElevated, C.borderSubtle)
        row:SetScript("OnClick", OnCategoryHeaderClick)

        row.cb = CreateMiniCheckbox(row, 14)
        row.cb:SetPoint("LEFT", 8, 0)
        row.cb:SetScript("OnClick", OnCategoryCheckClick)

        row.chevron = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.chevron:SetPoint("LEFT", row.cb, "RIGHT", 8, 0)
        SetColorText(row.chevron, C.textSecond, "-")

        row.title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.title:SetPoint("LEFT", row.chevron, "RIGHT", 6, 0)
        row.title:SetPoint("RIGHT", -60, 0)
        row.title:SetJustifyH("LEFT")
        row.title:SetWordWrap(false)

        row.count = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.count:SetPoint("RIGHT", -10, 0)

        row:SetScript("OnEnter", function(self)
            self:SetBackdropColor(C.hover[1], C.hover[2], C.hover[3], 1)
        end)
        row:SetScript("OnLeave", function(self)
            self:SetBackdropColor(C.bgElevated[1], C.bgElevated[2], C.bgElevated[3], 1)
        end)
        catRowPool[idx] = row
    end
    return row
end

local function GetItemCell(idx, content)
    local cell = itemCellPool[idx]
    if not cell then
        cell = CreateFrame("Button", nil, content, "BackdropTemplate")
        cell:SetHeight(28)
        ApplyBackdrop(cell, C.bgSurface, C.borderSubtle)
        cell:SetScript("OnClick", OnItemCellClick)
        cell:SetScript("OnEnter", OnItemCellEnter)
        cell:SetScript("OnLeave", OnItemCellLeave)

        cell.cb = CreateMiniCheckbox(cell, 14)
        cell.cb:SetPoint("LEFT", 8, 0)
        cell.cb:SetScript("OnClick", OnItemCellCheckClick)

        cell.icon = cell:CreateTexture(nil, "ARTWORK")
        cell.icon:SetSize(18, 18)
        cell.icon:SetPoint("LEFT", cell.cb, "RIGHT", 7, 0)
        cell.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        cell.nameText = cell:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        cell.nameText:SetPoint("LEFT", cell.icon, "RIGHT", 7, 0)
        cell.nameText:SetPoint("RIGHT", -6, 0)
        cell.nameText:SetJustifyH("LEFT")
        cell.nameText:SetWordWrap(false)

        itemCellPool[idx] = cell
    end
    return cell
end

RebuildCurrenciesList = function()
    if not currenciesScroll then return end
    local content = currenciesScroll.content
    local tracked = ns.GetTrackedData()
    local filter = string.lower(currentSearchFilter or "")

    for _, row in ipairs(catRowPool) do row:Hide() end
    for _, cell in ipairs(itemCellPool) do cell:Hide() end
    wipe(activeItemCellsByIndex)

    local orderedCats = {}
    local catItems = {}
    local totalMatching = 0
    local totalChecked = 0

    for i, data in ipairs(tracked) do
        local nameL = string.lower(data.name or "")
        local catL = string.lower(data.cat or "")
        if filter == "" or string.find(nameL, filter, 1, true) or string.find(catL, filter, 1, true) then
            local cat = data.cat or "Other"
            if not catItems[cat] then
                catItems[cat] = {}
                table.insert(orderedCats, cat)
            end
            table.insert(catItems[cat], { index = i, data = data })
            totalMatching = totalMatching + 1
            if IsItemVisible(data) then totalChecked = totalChecked + 1 end
        end
    end

    if currenciesCountLabel then
        SetColorText(currenciesCountLabel, C.textSecond, totalChecked .. " / " .. totalMatching)
    end

    local contentW = content:GetWidth()
    if not contentW or contentW < 200 then contentW = 504 end
    local colGap = 8
    local cellW = math.floor((contentW - colGap) / 2)

    local y = 0
    local catPoolIdx = 0
    local cellPoolIdx = 0

    for _, cat in ipairs(orderedCats) do
        local items = catItems[cat]
        local activeInCat = 0
        for _, entry in ipairs(items) do
            if IsItemVisible(entry.data) then activeInCat = activeInCat + 1 end
        end
        local isCollapsed = (filter == "") and collapsedCategories[cat] or false

        catPoolIdx = catPoolIdx + 1
        local catRow = GetCategoryRow(catPoolIdx, content)
        catRow.catName = cat
        catRow.cb.catName = cat
        catRow.cb:SetChecked(activeInCat == #items and #items > 0)
        catRow.chevron:SetText(isCollapsed and "+" or "-")
        SetColorText(catRow.title, C.accent, cat)
        SetColorText(catRow.count, C.textSecond, activeInCat .. "/" .. #items)
        catRow:ClearAllPoints()
        catRow:SetPoint("TOPLEFT", 0, -y)
        catRow:SetPoint("TOPRIGHT", 0, -y)
        catRow:Show()
        y = y + 30

        if not isCollapsed then
            for idxInCat, entry in ipairs(items) do
                cellPoolIdx = cellPoolIdx + 1
                local cell = GetItemCell(cellPoolIdx, content)
                local col = (idxInCat - 1) % 2
                local rowInCat = math.floor((idxInCat - 1) / 2)
                local cellY = y + rowInCat * 32

                cell.data = entry.data
                cell.cb:SetChecked(IsItemVisible(entry.data))
                cell.icon:SetTexture(GetEntryIcon(entry.data))
                local txtColor = cell.cb:GetChecked() and C.textPrimary or C.textMuted
                SetColorText(cell.nameText, txtColor, entry.data.name or "")
                activeItemCellsByIndex[entry.index] = cell

                cell:ClearAllPoints()
                cell:SetWidth(cellW)
                cell:SetPoint("TOPLEFT", col * (cellW + colGap), -cellY)
                cell:Show()
            end
            local rowsCount = math.ceil(#items / 2)
            y = y + rowsCount * 32 + 6
        end
    end

    content:SetHeight(math.max(100, y + 10))
    currenciesScroll.scrollFrame:SetVerticalScroll(math.min(currenciesScroll.scrollFrame:GetVerticalScroll() or 0, currenciesScroll.scrollFrame:GetVerticalScrollRange() or 0))
    currenciesScroll.UpdateThumb()
end

local function SetFilteredVisibility(state)
    local tracked = ns.GetTrackedData()
    local filter = string.lower(currentSearchFilter or "")
    for _, data in ipairs(tracked) do
        local nameL = string.lower(data.name or "")
        local catL = string.lower(data.cat or "")
        if filter == "" or string.find(nameL, filter, 1, true) or string.find(catL, filter, 1, true) then
            local kKey = data.key or ((data.type or "item") .. ":" .. data.id)
            MyCurrenciesDB.visibility[kKey] = state
        end
    end
    ns.RequestUpdateDisplay()
    RebuildCurrenciesList()
end

local function BuildCurrenciesTab(parent)
    local searchWrap = CreateEditBox(parent, 220, 26, L:S("SEARCH") or "Search...", false)
    searchWrap:SetPoint("TOPLEFT", 0, 0)
    currenciesSearch = searchWrap.edit

    local clearBtn = CreateButton(parent, 24, 26, "X", function()
        currenciesSearch:SetText("")
        currenciesSearch:ClearFocus()
        currentSearchFilter = ""
        searchWrap.UpdatePlaceholder()
        RebuildCurrenciesList()
    end)
    clearBtn:SetPoint("LEFT", searchWrap, "RIGHT", 4, 0)

    currenciesSearch:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            currentSearchFilter = self:GetText() or ""
            searchWrap.UpdatePlaceholder()
            RebuildCurrenciesList()
        end
    end)

    local btnSelectAll = CreateButton(parent, 102, 26, L:S("BTN_SELECT_ALL") or "Select All", function()
        SetFilteredVisibility(true)
    end, "accent")
    btnSelectAll:SetPoint("LEFT", clearBtn, "RIGHT", 8, 0)

    local btnDeselectAll = CreateButton(parent, 94, 26, L:S("BTN_DESELECT_ALL") or "Deselect All", function()
        SetFilteredVisibility(false)
    end)
    btnDeselectAll:SetPoint("LEFT", btnSelectAll, "RIGHT", 6, 0)

    currenciesCountLabel = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    currenciesCountLabel:SetPoint("RIGHT", 0, 0)
    currenciesCountLabel:SetPoint("TOP", 0, -7)
    SetColorText(currenciesCountLabel, C.textSecond, "0 / 0")

    currenciesScroll = CreateScrollArea(parent)
    currenciesScroll:SetPoint("TOPLEFT", 0, -34)
    currenciesScroll:SetPoint("BOTTOMRIGHT", 0, 0)

    refreshCallbacks["currencies"] = RebuildCurrenciesList
end

-- ============================================================================
-- ABA 2: APARÊNCIA & FILTROS
-- ============================================================================
local function BuildGeneralTab(parent)
    local layoutCard = CreateCard(parent, L:S("SECTION_LAYOUT") or "HUD Layout")
    layoutCard:SetPoint("TOPLEFT", 0, 0)
    layoutCard:SetPoint("TOPRIGHT", 0, 0)
    layoutCard:SetHeight(148)

    local sliderIcon = CreateSlider(layoutCard, 232, L:S("ICON_SIZE") or "Icon Size", 16, 64, 2,
        function() return MyCurrenciesDB.iconSize end,
        function(val) MyCurrenciesDB.iconSize = val ns.UpdateDisplay() end
    )
    sliderIcon:SetPoint("TOPLEFT", 14, -38)

    local sliderText = CreateSlider(layoutCard, 232, L:S("TEXT_SIZE") or "Text Size", 8, 24, 1,
        function() return MyCurrenciesDB.textSize end,
        function(val) MyCurrenciesDB.textSize = val ns.UpdateDisplay() end
    )
    sliderText:SetPoint("TOPRIGHT", -14, -38)

    local sliderCols = CreateSlider(layoutCard, 232, L:S("COLUMNS") or "Columns per Row", 1, 20, 1,
        function() return MyCurrenciesDB.columns end,
        function(val) MyCurrenciesDB.columns = val ns.UpdateDisplay() end
    )
    sliderCols:SetPoint("TOPLEFT", 14, -92)

    local filtersCard = CreateCard(parent, L:S("SECTION_FILTERS") or "Display Filters")
    filtersCard:SetPoint("TOPLEFT", layoutCard, "BOTTOMLEFT", 0, -10)
    filtersCard:SetPoint("TOPRIGHT", layoutCard, "BOTTOMRIGHT", 0, -10)
    filtersCard:SetHeight(164)

    local tgMapExp, tgCurrentExp

    tgMapExp = CreateToggle(filtersCard, 488, L:S("SHOW_ONLY_MAP_EXPANSION") or "Show only current map expansion",
        function() return MyCurrenciesDB.showOnlyMapExpansion end,
        function(state)
            MyCurrenciesDB.showOnlyMapExpansion = state
            if state then
                MyCurrenciesDB.showOnlyCurrentExpansion = false
                MyCurrenciesDB.autoFilterRegion = false
                if tgCurrentExp then tgCurrentExp:Refresh() end
            end
            ns.UpdateDisplay()
        end
    )
    tgMapExp:SetPoint("TOPLEFT", 14, -36)
    tgMapExp:SetPoint("TOPRIGHT", -14, -36)

    tgCurrentExp = CreateToggle(filtersCard, 488, L:S("SHOW_ONLY_EXPANSION") or "Show only current expansion",
        function() return MyCurrenciesDB.showOnlyCurrentExpansion or MyCurrenciesDB.autoFilterRegion end,
        function(state)
            MyCurrenciesDB.showOnlyCurrentExpansion = state
            MyCurrenciesDB.autoFilterRegion = state
            if state then
                MyCurrenciesDB.showOnlyMapExpansion = false
                if tgMapExp then tgMapExp:Refresh() end
            end
            ns.UpdateDisplay()
        end
    )
    tgCurrentExp:SetPoint("TOPLEFT", 14, -66)
    tgCurrentExp:SetPoint("TOPRIGHT", -14, -66)

    local tgRest = CreateToggle(filtersCard, 488, L:S("SHOW_ONLY_RESTING") or "Show only in Resting Areas",
        function() return MyCurrenciesDB.showOnlyResting end,
        function(state) MyCurrenciesDB.showOnlyResting = state ns.UpdateDisplay() end
    )
    tgRest:SetPoint("TOPLEFT", 14, -96)
    tgRest:SetPoint("TOPRIGHT", -14, -96)

    local tgCombat = CreateToggle(filtersCard, 488, L:S("HIDE_IN_COMBAT") or "Hide in Combat",
        function() return MyCurrenciesDB.hideInCombat end,
        function(state) MyCurrenciesDB.hideInCombat = state ns.UpdateDisplay() end
    )
    tgCombat:SetPoint("TOPLEFT", 14, -126)
    tgCombat:SetPoint("TOPRIGHT", -14, -126)

    local langCard = CreateCard(parent, L:S("LANGUAGE") or "Language")
    langCard:SetPoint("TOPLEFT", filtersCard, "BOTTOMLEFT", 0, -10)
    langCard:SetPoint("TOPRIGHT", filtersCard, "BOTTOMRIGHT", 0, -10)
    langCard:SetHeight(84)

    local langOptions = L:GetAvailableLanguages()
    local langDropdown = CreateDropdown(langCard, 190,
        function()
            local opts = {}
            for _, opt in ipairs(langOptions) do
                table.insert(opts, { value = opt.code, label = opt.name })
            end
            return opts
        end,
        function() return MyCurrenciesDB.language or L:GetDefaultLanguageCode() end,
        function()
            local cur = MyCurrenciesDB.language or L:GetDefaultLanguageCode()
            for _, opt in ipairs(langOptions) do
                if opt.code == cur then return opt.name end
            end
            return cur
        end,
        function(code)
            MyCurrenciesDB.language = code
            print("|cFFFFD100My Currencies:|r |cFF00FF00" .. (L:S("RELOAD_REQUIRED") or "Reload UI (/reload) to apply language changes.") .. "|r")
        end
    )
    langDropdown:SetPoint("TOPLEFT", 14, -40)

    local reloadNote = langCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    reloadNote:SetPoint("LEFT", langDropdown, "RIGHT", 12, 0)
    reloadNote:SetPoint("RIGHT", -14, 0)
    reloadNote:SetJustifyH("LEFT")
    SetColorText(reloadNote, C.textSecond, L:S("RELOAD_REQUIRED") or "Reload UI (/reload) to apply language changes.")

    refreshCallbacks["general"] = function()
        sliderIcon:Refresh()
        sliderText:Refresh()
        sliderCols:Refresh()
        tgMapExp:Refresh()
        tgCurrentExp:Refresh()
        tgRest:Refresh()
        tgCombat:Refresh()
        langDropdown:Refresh()
    end
end

-- ============================================================================
-- ABA 3: CUSTOMIZADOS (ADICIONAR + AUTOCOMPLETAR + LISTA GERENCIÁVEL)
-- ============================================================================
local customRowsPool = {}

local function BuildCustomTab(parent)
    local addCard = CreateCard(parent, L:S("ADD_CUSTOM_TITLE") or "Add Custom Currency/Item")
    addCard:SetPoint("TOPLEFT", 0, 0)
    addCard:SetPoint("TOPRIGHT", 0, 0)
    addCard:SetHeight(148)

    local selectedType = "item"
    local selectedCategory = nil

    local idLabel = addCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    idLabel:SetPoint("TOPLEFT", 14, -40)
    SetColorText(idLabel, C.textSecond, (L:S("ID") or "ID") .. ":")

    local idWrap = CreateEditBox(addCard, 230, 26, L:S("CUSTOM_ID_HINT") or "ID or bag item name...", false)
    idWrap:SetPoint("TOPLEFT", 14, -56)
    idWrap.edit:SetMaxLetters(50)

    local typeLabel = addCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    typeLabel:SetPoint("TOPLEFT", 262, -40)
    SetColorText(typeLabel, C.textSecond, (L:S("TYPE") or "Type") .. ":")

    local btnItemType, btnCurrencyType
    local function UpdateTypeButtons()
        local isItem = (selectedType == "item")
        btnItemType.bgColor = isItem and C.accentBg or C.bgInput
        btnItemType.borderColor = isItem and C.accent or C.border
        ApplyBackdrop(btnItemType, btnItemType.bgColor, btnItemType.borderColor)
        SetColorText(btnItemType.label, isItem and C.accent or C.textSecond)

        btnCurrencyType.bgColor = (not isItem) and C.accentBg or C.bgInput
        btnCurrencyType.borderColor = (not isItem) and C.accent or C.border
        ApplyBackdrop(btnCurrencyType, btnCurrencyType.bgColor, btnCurrencyType.borderColor)
        SetColorText(btnCurrencyType.label, (not isItem) and C.accent or C.textSecond)
    end

    btnItemType = CreateButton(addCard, 114, 26, L:S("TYPE_ITEM") or "Item", function()
        selectedType = "item"
        UpdateTypeButtons()
    end)
    btnItemType:SetPoint("TOPLEFT", 262, -56)

    btnCurrencyType = CreateButton(addCard, 114, 26, L:S("TYPE_CURRENCY") or "Currency", function()
        selectedType = "currency"
        UpdateTypeButtons()
    end)
    btnCurrencyType:SetPoint("LEFT", btnItemType, "RIGHT", 6, 0)
    UpdateTypeButtons()

    local catLabel = addCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    catLabel:SetPoint("TOPLEFT", 14, -90)
    SetColorText(catLabel, C.textSecond, (L:S("CATEGORY") or "Category") .. ":")

    local catDropdown = CreateDropdown(addCard, 230,
        function() return ns.GetCategoryList() end,
        function() return selectedCategory end,
        function()
            if not selectedCategory then
                local cats = ns.GetCategoryList()
                selectedCategory = cats[1]
            end
            return selectedCategory or (L:S("CATEGORY") or "Category")
        end,
        function(val) selectedCategory = val end
    )
    catDropdown:SetPoint("TOPLEFT", 14, -106)

    local statusText = addCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusText:SetPoint("LEFT", catDropdown, "RIGHT", 14, 0)
    statusText:SetPoint("RIGHT", -114, 0)
    statusText:SetJustifyH("LEFT")
    statusText:SetWordWrap(false)
    statusText:SetText("")

    -- Popup de sugestões da mochila + Reagent Bag
    local suggestPopup = CreateFrame("Frame", nil, addCard, "BackdropTemplate")
    suggestPopup:SetPoint("TOPLEFT", idWrap, "BOTTOMLEFT", 0, -2)
    suggestPopup:SetWidth(260)
    suggestPopup:SetFrameStrata("FULLSCREEN_DIALOG")
    suggestPopup:SetFrameLevel(110)
    ApplyBackdrop(suggestPopup, C.bgSurface, C.border)
    suggestPopup:Hide()

    local suggestButtons = {}
    for i = 1, 5 do
        local sBtn = CreateFrame("Button", nil, suggestPopup, "BackdropTemplate")
        sBtn:SetHeight(24)
        sBtn:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 24)
        sBtn:SetPoint("TOPRIGHT", -4, -4 - (i - 1) * 24)
        sBtn:SetBackdrop(BACKDROP_1PX)
        sBtn:SetBackdropColor(0, 0, 0, 0)
        sBtn:SetBackdropBorderColor(0, 0, 0, 0)

        sBtn.icon = sBtn:CreateTexture(nil, "ARTWORK")
        sBtn.icon:SetSize(16, 16)
        sBtn.icon:SetPoint("LEFT", 4, 0)
        sBtn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        sBtn.label = sBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        sBtn.label:SetPoint("LEFT", sBtn.icon, "RIGHT", 6, 0)
        sBtn.label:SetPoint("RIGHT", -4, 0)
        sBtn.label:SetJustifyH("LEFT")
        sBtn.label:SetWordWrap(false)

        sBtn:SetScript("OnEnter", function(b) b:SetBackdropColor(C.hover[1], C.hover[2], C.hover[3], 1) end)
        sBtn:SetScript("OnLeave", function(b) b:SetBackdropColor(0, 0, 0, 0) end)
        sBtn:SetScript("OnClick", function(b)
            if not b.itemID then return end
            idWrap.edit:SetText(tostring(b.itemID))
            idWrap.edit:ClearFocus()
            idWrap.UpdatePlaceholder()
            suggestPopup:Hide()

            selectedType = "item"
            UpdateTypeButtons()

            local expacID = select(15, C_Item.GetItemInfo(b.itemID))
            if expacID then
                local expName = ns.EXPANSION_LEVEL_NAMES and ns.EXPANSION_LEVEL_NAMES[expacID]
                selectedCategory = expName and (expName .. " - " .. (L:S("ITEMS") or "Items")) or (L:S("ITEMS") or "Items")
                catDropdown:Refresh()
            end
        end)
        suggestButtons[i] = sBtn
    end

    local function UpdateBagSuggestions(query)
        if not query or query == "" or tonumber(query) then
            suggestPopup:Hide()
            return
        end
        local q = string.lower(query)
        local results = {}
        local seen = {}
        local maxBag = (NUM_BAG_SLOTS and (NUM_BAG_SLOTS + (NUM_REAGENTBAG_SLOTS or 1))) or 5
        for bag = 0, maxBag do
            for slot = 1, C_Container.GetContainerNumSlots(bag) do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID and not seen[info.itemID] and info.itemName then
                    if string.find(string.lower(info.itemName), q, 1, true) then
                        seen[info.itemID] = true
                        table.insert(results, { id = info.itemID, name = info.itemName, icon = info.iconFileID })
                        if #results >= 5 then break end
                    end
                end
            end
            if #results >= 5 then break end
        end

        if #results > 0 then
            for i = 1, 5 do
                local res = results[i]
                if res then
                    suggestButtons[i].itemID = res.id
                    suggestButtons[i].icon:SetTexture(res.icon)
                    SetColorText(suggestButtons[i].label, C.textPrimary, res.name .. " |cFF888888(#" .. res.id .. ")|r")
                    suggestButtons[i]:Show()
                else
                    suggestButtons[i]:Hide()
                end
            end
            suggestPopup:SetHeight(#results * 24 + 8)
            suggestPopup:Show()
        else
            suggestPopup:Hide()
        end
    end

    idWrap.edit:SetScript("OnTextChanged", function(self, userInput)
        if userInput then UpdateBagSuggestions(self:GetText()) end
    end)
    idWrap.edit:SetScript("OnEditFocusLost", function()
        idWrap:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], C.border[4])
        idWrap.UpdatePlaceholder()
        C_Timer.After(0.18, function() if suggestPopup then suggestPopup:Hide() end end)
    end)

    local listCard = CreateCard(parent, L:S("SECTION_CUSTOM_LIST") or "Added Items & Currencies")
    listCard:SetPoint("TOPLEFT", addCard, "BOTTOMLEFT", 0, -10)
    listCard:SetPoint("BOTTOMRIGHT", 0, 0)

    local emptyLabel = listCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    emptyLabel:SetPoint("CENTER", 0, -10)
    SetColorText(emptyLabel, C.textMuted, L:S("NO_CUSTOM_ITEMS") or "No custom items or currencies added.")

    local listScroll = CreateScrollArea(listCard)
    listScroll:SetPoint("TOPLEFT", 12, -36)
    listScroll:SetPoint("BOTTOMRIGHT", -12, 12)

    local RebuildCustomList

    local function OnRemoveCustomRowClick(self)
        local target = self.itemRef
        if not target or not MyCurrenciesDB or not MyCurrenciesDB.customItems then return end
        for idx, cItem in ipairs(MyCurrenciesDB.customItems) do
            if cItem.id == target.id and (cItem.type or "item") == (target.type or "item") then
                table.remove(MyCurrenciesDB.customItems, idx)
                break
            end
        end
        ns.LoadGameCurrencies()
        ns.UpdateLocalizedNames()
        ns.UpdateDisplay()
        collectgarbage("collect")
        SetColorText(statusText, C.danger, (L:S("REMOVED") or "Removed:") .. " " .. (target.name or target.id))
        RebuildCustomList()
    end

    RebuildCustomList = function()
        local items = MyCurrenciesDB and MyCurrenciesDB.customItems or {}
        local content = listScroll.content
        for _, row in ipairs(customRowsPool) do row:Hide() end

        if #items == 0 then
            emptyLabel:Show()
            content:SetHeight(60)
            listScroll.UpdateThumb()
            return
        end
        emptyLabel:Hide()

        for i, item in ipairs(items) do
            local row = customRowsPool[i]
            if not row then
                row = CreateFrame("Frame", nil, content, "BackdropTemplate")
                row:SetHeight(32)
                ApplyBackdrop(row, C.bgElevated, C.borderSubtle)

                row.icon = row:CreateTexture(nil, "ARTWORK")
                row.icon:SetSize(18, 18)
                row.icon:SetPoint("LEFT", 8, 0)
                row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

                row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                row.nameText:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
                row.nameText:SetWidth(185)
                row.nameText:SetJustifyH("LEFT")
                row.nameText:SetWordWrap(false)

                row.metaText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                row.metaText:SetPoint("LEFT", row.nameText, "RIGHT", 8, 0)
                row.metaText:SetPoint("RIGHT", -86, 0)
                row.metaText:SetJustifyH("LEFT")
                row.metaText:SetWordWrap(false)

                row.delBtn = CreateButton(row, 72, 22, L:S("BTN_REMOVE") or "Remove", OnRemoveCustomRowClick, "danger")
                row.delBtn:SetPoint("RIGHT", -6, 0)
                customRowsPool[i] = row
            end

            local itemType = item.type or "item"
            row.icon:SetTexture(GetEntryIcon({ type = itemType, id = item.id }))
            SetColorText(row.nameText, C.textPrimary, item.name or ("#" .. item.id))
            local typeLabelText = itemType == "currency" and (L:S("TYPE_CURRENCY") or "Currency") or (L:S("TYPE_ITEM") or "Item")
            SetColorText(row.metaText, C.textSecond, typeLabelText .. " #" .. item.id .. " · " .. (item.cat or ""))
            row.delBtn.itemRef = item

            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -((i - 1) * 36))
            row:SetPoint("TOPRIGHT", 0, -((i - 1) * 36))
            row:Show()
        end

        content:SetHeight(math.max(60, #items * 36))
        listScroll.UpdateThumb()
    end

    local addBtn = CreateButton(addCard, 96, 26, L:S("BTN_ADD") or "Add", function()
        local id = tonumber(idWrap.edit:GetText())
        local cat = selectedCategory
        if not id or id <= 0 then
            SetColorText(statusText, C.danger, L:S("ERROR_INVALID_ID") or "Error: Invalid ID")
            return
        end
        if not cat or cat == "" then
            SetColorText(statusText, C.danger, L:S("ERROR_CATEGORY_REQUIRED") or "Error: Category required")
            return
        end
        for _, item in ipairs(MyCurrenciesDB.customItems) do
            if item.id == id and (item.type or "item") == selectedType then
                SetColorText(statusText, C.danger, L:S("ERROR_ID_EXISTS") or "Error: This ID already exists")
                return
            end
        end

        local name = "Loading..."
        if selectedType == "currency" then
            local info = C_CurrencyInfo.GetBasicCurrencyInfo(id)
            if info and info.name then name = info.name end
        else
            name = C_Item.GetItemInfo(id) or ("Item " .. id)
        end

        table.insert(MyCurrenciesDB.customItems, {
            id = id,
            cat = cat,
            type = selectedType,
            name = name,
        })

        ns.LoadGameCurrencies()
        ns.UpdateLocalizedNames()
        ns.UpdateDisplay()
        collectgarbage("collect")

        idWrap.edit:SetText("")
        idWrap.edit:ClearFocus()
        idWrap.UpdatePlaceholder()
        SetColorText(statusText, C.success, (L:S("ADDED") or "Added:") .. " " .. name)
        RebuildCustomList()
    end, "accent")
    addBtn:SetPoint("TOPRIGHT", -14, -106)

    refreshCallbacks["custom"] = function()
        catDropdown:Refresh()
        RebuildCustomList()
    end
end

-- ============================================================================
-- ABA 4: DEBUG
-- ============================================================================
local function BuildDebugTab(parent)
    local optsCard = CreateCard(parent, L:S("DEBUG_TITLE") or "Developer / Debug")
    optsCard:SetPoint("TOPLEFT", 0, 0)
    optsCard:SetPoint("TOPRIGHT", 0, 0)
    optsCard:SetHeight(104)

    local tgDebugMode = CreateToggle(optsCard, 488, L:S("DEBUG_MODE") or "Debug Mode (show map ID & expansion)",
        function() return MyCurrenciesDB.debugMode end,
        function(state) MyCurrenciesDB.debugMode = state ns.UpdateDisplay() end
    )
    tgDebugMode:SetPoint("TOPLEFT", 14, -36)
    tgDebugMode:SetPoint("TOPRIGHT", -14, -36)

    local tgDebugLog = CreateToggle(optsCard, 488, L:S("DEBUG_LOG_UNMAPPED") or "Log unmapped maps to chat",
        function() return MyCurrenciesDB.debugLogUnmapped end,
        function(state) MyCurrenciesDB.debugLogUnmapped = state end
    )
    tgDebugLog:SetPoint("TOPLEFT", 14, -66)
    tgDebugLog:SetPoint("TOPRIGHT", -14, -66)

    local mapCard = CreateCard(parent, L:S("DEBUG_HIERARCHY_TITLE") or "Map Hierarchy:")
    mapCard:SetPoint("TOPLEFT", optsCard, "BOTTOMLEFT", 0, -10)
    mapCard:SetPoint("BOTTOMRIGHT", 0, 0)

    local mapSummary = mapCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    mapSummary:SetPoint("TOPLEFT", 14, -38)
    mapSummary:SetPoint("TOPRIGHT", -14, -38)
    mapSummary:SetJustifyH("LEFT")
    mapSummary:SetSpacing(3)

    local hierarchyText = mapCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hierarchyText:SetPoint("TOPLEFT", 14, -84)
    hierarchyText:SetPoint("BOTTOMRIGHT", -14, 48)
    hierarchyText:SetJustifyH("LEFT")
    hierarchyText:SetJustifyV("TOP")
    hierarchyText:SetSpacing(3)

    local function RefreshMapDiagnosis()
        local mapID = C_Map.GetBestMapForUnit("player")
        local info = mapID and C_Map.GetMapInfo(mapID)
        local mapName = info and info.name or (L:S("DEBUG_UNKNOWN") or "Unknown")
        local rawExp = mapID and ns.GetExpansionByMapID(mapID)
        local exp = rawExp and ns.GetLocalizedExpansion(rawExp)
        local expColor = exp and "|cFF52D17A" or "|cFFE65757"
        local expText = exp or (mapID and (L:S("DEBUG_UNMAPPED") or "UNMAPPED!") or (L:S("DEBUG_NO_MAP") or "NO MAP!"))

        mapSummary:SetText(
            (L:S("DEBUG_MAP_ID") or "Map ID:") .. " |cFF5CC8FF" .. tostring(mapID) .. "|r (|cFFCCCCCC" .. mapName .. "|r)\n" ..
            (L:S("DEBUG_EXPANSION") or "Expansion:") .. " " .. expColor .. expText .. "|r"
        )
        local hierarchy = mapID and ns.GetMapHierarchyString(mapID) or ""
        hierarchyText:SetText(hierarchy ~= "" and hierarchy or (L:S("DEBUG_NO_MAP_DATA") or "No map data"))
    end

    local btnRefresh = CreateButton(mapCard, 90, 24, L:S("BTN_REFRESH") or "Refresh", RefreshMapDiagnosis)
    btnRefresh:SetPoint("TOPRIGHT", -14, -10)

    local btnPrintMap = CreateButton(mapCard, 200, 26, L:S("DEBUG_SHOW_MAP") or "Show Current Map Info", function()
        ns.PrintMapInfo()
        RefreshMapDiagnosis()
    end)
    btnPrintMap:SetPoint("BOTTOMLEFT", 14, 14)

    local btnPrintHier = CreateButton(mapCard, 200, 26, L:S("DEBUG_SHOW_HIERARCHY") or "Show Map Hierarchy", function()
        ns.PrintMapHierarchy()
        RefreshMapDiagnosis()
    end)
    btnPrintHier:SetPoint("LEFT", btnPrintMap, "RIGHT", 10, 0)

    refreshCallbacks["debug"] = function()
        tgDebugMode:Refresh()
        tgDebugLog:Refresh()
        RefreshMapDiagnosis()
    end
end

-- ============================================================================
-- CONSTRUÇÃO DA JANELA SOB DEMANDA
-- ============================================================================
local function CreateMainWindow()
    if mainWindow then return mainWindow end

    local win = CreateFrame("Frame", "MyCurrenciesConfigFrame", UIParent, "BackdropTemplate")
    mainWindow = win
    win:SetSize(720, 520)
    win:SetPoint("CENTER")
    win:SetFrameStrata("DIALOG")
    win:SetClampedToScreen(true)
    win:SetMovable(true)
    win:EnableMouse(true)
    ApplyBackdrop(win, C.bgMain, C.border)
    win:Hide()

    table.insert(UISpecialFrames, "MyCurrenciesConfigFrame")
    win:SetScript("OnHide", CloseDropdownPopup)

    -- Cabeçalho
    local header = CreateFrame("Frame", nil, win, "BackdropTemplate")
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(44)
    ApplyBackdrop(header, C.bgSurface, C.borderSubtle)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() win:StartMoving() end)
    header:SetScript("OnDragStop", function() win:StopMovingOrSizing() end)

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(22, 22)
    logo:SetPoint("LEFT", 14, 0)
    logo:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
    logo:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", logo, "RIGHT", 10, 0)
    SetColorText(title, C.textPrimary, L:S("ADDON_TITLE") or "My Currencies Tracker")

    local verPill = CreateFrame("Frame", nil, header, "BackdropTemplate")
    verPill:SetHeight(20)
    verPill:SetPoint("LEFT", title, "RIGHT", 10, 0)
    ApplyBackdrop(verPill, C.bgElevated, C.borderSubtle)
    local verText = verPill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    verText:SetPoint("CENTER", 0, 0)
    SetColorText(verText, C.accent, "v" .. (ns.ADDON_VERSION or "dev"))
    verPill:SetWidth(math.max(64, (verText:GetStringWidth() or 64) + 14))

    local closeBtn = CreateButton(header, 26, 24, "X", function() win:Hide() end, "danger")
    closeBtn:SetPoint("RIGHT", -10, 0)

    -- Sidebar esquerda
    local sidebar = CreateFrame("Frame", nil, win, "BackdropTemplate")
    sidebar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -1)
    sidebar:SetPoint("BOTTOMLEFT", 1, 1)
    sidebar:SetWidth(168)
    ApplyBackdrop(sidebar, C.bgSurface, C.borderSubtle)

    local tabDefs = {
        { key = "currencies", label = L:S("TAB_CURRENCIES") or "Currencies" },
        { key = "general",    label = L:S("TAB_GENERAL") or "Appearance & Filters" },
        { key = "custom",     label = L:S("TAB_CUSTOM") or "Custom" },
        { key = "debug",      label = L:S("TAB_DEBUG") or "Debug" },
    }

    for idx, def in ipairs(tabDefs) do
        local btn = CreateFrame("Button", nil, sidebar, "BackdropTemplate")
        btn:SetHeight(34)
        btn:SetPoint("TOPLEFT", 8, -12 - (idx - 1) * 38)
        btn:SetPoint("TOPRIGHT", -8, -12 - (idx - 1) * 38)
        btn:SetBackdrop(BACKDROP_1PX)
        btn:SetBackdropColor(0, 0, 0, 0)
        btn:SetBackdropBorderColor(0, 0, 0, 0)

        btn.indicator = btn:CreateTexture(nil, "OVERLAY")
        btn.indicator:SetTexture(WHITE)
        btn.indicator:SetSize(3, 20)
        btn.indicator:SetPoint("LEFT", 0, 0)
        btn.indicator:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 1)
        btn.indicator:Hide()

        btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        btn.label:SetPoint("LEFT", 12, 0)
        btn.label:SetPoint("RIGHT", -6, 0)
        btn.label:SetJustifyH("LEFT")
        btn.label:SetWordWrap(false)
        SetColorText(btn.label, C.textSecond, def.label)

        btn:SetScript("OnEnter", function(self)
            if activeTab ~= def.key then
                self:SetBackdropColor(C.hover[1], C.hover[2], C.hover[3], 0.65)
            end
        end)
        btn:SetScript("OnLeave", function(self)
            if activeTab ~= def.key then
                self:SetBackdropColor(0, 0, 0, 0)
            end
        end)
        btn:SetScript("OnClick", function()
            CloseDropdownPopup()
            SwitchTab(def.key)
        end)
        tabButtons[def.key] = btn
    end

    local btnResetPos = CreateButton(sidebar, 152, 26, L:S("BTN_RESET_POS") or "Reset Position", function()
        ns.ResetPosition()
    end)
    btnResetPos:SetPoint("BOTTOMLEFT", 8, 10)
    btnResetPos:SetPoint("BOTTOMRIGHT", -8, 10)

    local btnToggleHUD = CreateButton(sidebar, 152, 26, L:S("BTN_TOGGLE_HUD") or "Show / Hide", function()
        ns.ToggleHUD()
    end)
    btnToggleHUD:SetPoint("BOTTOMLEFT", btnResetPos, "TOPLEFT", 0, 6)
    btnToggleHUD:SetPoint("BOTTOMRIGHT", btnResetPos, "TOPRIGHT", 0, 6)

    -- Área de conteúdo
    local body = CreateFrame("Frame", nil, win)
    body:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 14, -12)
    body:SetPoint("BOTTOMRIGHT", -14, 12)

    local builders = {
        currencies = BuildCurrenciesTab,
        general    = BuildGeneralTab,
        custom     = BuildCustomTab,
        debug      = BuildDebugTab,
    }

    for _, def in ipairs(tabDefs) do
        local p = CreateFrame("Frame", nil, body)
        p:SetAllPoints(true)
        p:Hide()
        tabPanels[def.key] = p
        builders[def.key](p)
    end

    SwitchTab("currencies")
    return win
end

-- ============================================================================
-- API PÚBLICA DE ABERTURA E INTEGRAÇÃO COM MENU ADDONS DA BLIZZARD
-- ============================================================================
function ns.OpenConfigWindow()
    if InCombatLockdown() then return end
    local win = CreateMainWindow()
    win:Show()
    win:Raise()
    SwitchTab(activeTab)
end

function ns.ToggleConfigWindow()
    if InCombatLockdown() then return end
    local win = CreateMainWindow()
    if win:IsShown() then
        win:Hide()
    else
        win:Show()
        win:Raise()
        SwitchTab(activeTab)
    end
end

function ns.OnTrackedItemNameResolved(index, name)
    local cell = activeItemCellsByIndex[index]
    if cell and cell:IsShown() and cell.nameText then
        local txtColor = cell.cb:GetChecked() and C.textPrimary or C.textMuted
        SetColorText(cell.nameText, txtColor, name)
    end
end

local settingsLauncherRegistered = false
function ns.RegisterSettingsLauncher()
    if settingsLauncherRegistered then return end
    if not Settings or not Settings.RegisterCanvasLayoutCategory then return end
    settingsLauncherRegistered = true

    local launcher = CreateFrame("Frame", "MyCurrenciesSettingsLauncher", UIParent)
    launcher.name = "My Currencies"

    local card = CreateCard(launcher, nil)
    card:SetPoint("TOPLEFT", 16, -16)
    card:SetSize(440, 128)

    local title = card:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 18, -18)
    SetColorText(title, C.textPrimary, (L:S("ADDON_TITLE") or "My Currencies Tracker") .. "  |cFFF2C240v" .. (ns.ADDON_VERSION or "dev") .. "|r")

    local sub = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    SetColorText(sub, C.textSecond, "/mycurrencies  ·  /mc  ·  /mycur  ·  /myc")

    local openBtn = CreateButton(card, 190, 30, L:S("BTN_OPEN_CONFIG") or "Open Settings", function()
        if not InCombatLockdown() and SettingsPanel and SettingsPanel:IsShown() and HideUIPanel then
            HideUIPanel(SettingsPanel)
        end
        ns.OpenConfigWindow()
    end, "accent")
    openBtn:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -16)

    local category = Settings.RegisterCanvasLayoutCategory(launcher, "My Currencies")
    Settings.RegisterAddOnCategory(category)
end
