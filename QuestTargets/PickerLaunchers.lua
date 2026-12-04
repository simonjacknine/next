local _, NS = ...
local Launchers = {}
NS.PickerLaunchers = Launchers

local prefixes = {"ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
    "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button"}
local slotNames = {}
for _, prefix in ipairs(prefixes) do
    for number = 1, 12 do slotNames[#slotNames + 1] = prefix .. number end
end
local arrows = {}
local events, pending, lastPickerIndex
local expanded = false
local tabGap = 3
local lastScreenHeight

local function orientArrow(arrow)
    local top, bottom = 0, 1
    if expanded then top, bottom = 1, 0 end
    arrow:GetNormalTexture():SetTexCoord(0, 1, top, bottom)
    arrow:GetPushedTexture():SetTexCoord(0, 1, top, bottom)
    arrow:GetHighlightTexture():SetTexCoord(0, 1, top, bottom)
end

function Launchers.SetExpanded(shown)
    expanded = shown
    for _, arrow in pairs(arrows) do
        orientArrow(arrow)
        if GameTooltip:IsOwned(arrow) then GameTooltip:SetText(NS.L(shown and "pickerClose" or "pickerBinding")) end
    end
end

local function macroArrowEnabled(app)
    return app.db.showPickerMacroArrow or app.tutorialPickerRoute == "macro"
end

local function pickerIndex(app)
    if macroArrowEnabled(app) and app.db.masterMacroEnabled then return NS.MasterMacro.PickerIndex(app) end
end

local function matches(owner, index)
    if not index then return false end
    local slot = owner:GetPagedID()
    if not NS.Core.Readable(slot) or type(slot) ~= "number" or slot < 1 then return false end
    local kind, id, subType = GetActionInfo(slot)
    return NS.Core.Readable(kind) and kind == "macro" and NS.Core.Readable(id) and id == index
        and NS.Core.Readable(subType) and subType ~= "spell" and subType ~= "item"
end

function Launchers.TutorialArrow(app, route)
    if route == "master" then
        local arrow = arrows[NS.UI.master]
        if arrow and arrow:IsVisible() then return arrow end
    elseif route == "macro" then
        local index = pickerIndex(app)
        if not index then return end
        for _, name in ipairs(slotNames) do
            local owner = _G[name]
            local arrow = arrows[owner]
            if arrow and not (owner.IsForbidden and owner:IsForbidden()) and arrow:IsVisible()
                and arrow:GetAttribute("qtMacroIndex") == index and matches(owner, index) then return arrow end
        end
    end
end

-- Blizzard's CalculateAction uses the button ID and its bar's actionpage.
-- The restricted environment exposes GetActionInfo and GetActionBarPage.
local secureMatch = [[
    local index = self:GetAttribute("qtMacroIndex")
    if not index then return false end
    local owner = self:GetParent()
    local slot = owner:GetID()
    if slot > 0 then
        local bar = self:GetFrameRef("qtBar")
        local page = owner:GetAttribute("actionpage") or bar:GetAttribute("actionpage") or GetActionBarPage()
        slot = slot + (page - 1) * 12
    else
        slot = owner:GetAttribute("action") or 1
    end
    local kind, id, subType = GetActionInfo(slot)
    return kind == "macro" and id == index and subType ~= "spell" and subType ~= "item"
]]

-- All supported clients set pressAndHoldAction in ActionButton:Update(), also
-- on page changes and ACTIONBAR_SLOT_CHANGED. Only change our own child.
local secureUpdate = [[
    if control:RunAttribute("qtMatchesSlot") then control:Show() else control:Hide() end
]]

local function createArrow(app, owner, native)
    local arrow = CreateFrame("Button", nil, owner, "SecureActionButtonTemplate")
    arrows[owner] = arrow
    arrow:Hide()
    arrow:EnableMouse(true)
    arrow:RegisterForClicks("LeftButtonUp")
    arrow:SetAttribute("useOnKeyDown", false)
    if arrow.SetPassThroughButtons then
        arrow:SetPassThroughButtons("RightButton", "MiddleButton", "Button4", "Button5")
    end
    if native then
        -- A slot without screen coordinates starts with the tab inside its own rim.
        arrow:SetPoint("TOP", owner, "TOP", 0, -tabGap)
    else
        arrow:SetPoint("BOTTOM", owner, "TOP", 0, tabGap)
        arrow:SetClampedToScreen(true)
    end
    arrow:SetFrameLevel(owner:GetFrameLevel() + 2)
    local texture = "Interface\\AddOns\\QuestTargets\\Textures\\PickerMasterChevron"
    arrow:SetNormalTexture(texture)
    arrow:SetPushedTexture(texture)
    arrow:SetHighlightTexture(texture, "ADD")
    for _, region in ipairs({arrow:GetNormalTexture(), arrow:GetPushedTexture(), arrow:GetHighlightTexture()}) do
        region:SetAllPoints(arrow)
    end
    arrow:GetPushedTexture():SetVertexColor(0.72, 0.72, 0.72)
    arrow:GetHighlightTexture():SetAlpha(0.3)
    orientArrow(arrow)
    arrow:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(NS.L(expanded and "pickerClose" or "pickerBinding"))
        GameTooltip:Show()
    end)
    arrow:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    if native then
        arrow.isPickerSlotCurrent = function(self)
            local current = pickerIndex(app)
            -- UPDATE_MACROS can still be queued when the player clicks.
            if self:GetAttribute("qtMacroIndex") ~= current then self:SetAttribute("qtMacroIndex", current) end
            return matches(owner, current)
        end
    end
    NS.TargetPicker.BindLauncher(app, arrow, arrow)
    if native and owner.bar and SecureHandlerWrapScript and SecureHandlerSetFrameRef then
        SecureHandlerSetFrameRef(arrow, "qtBar", owner.bar)
        arrow:SetAttribute("qtMatchesSlot", secureMatch)
        SecureHandlerWrapScript(owner, "OnAttributeChanged", arrow,
            [[if name == "pressandholdaction" then return nil, true end]], secureUpdate)
        SecureHandlerWrapScript(arrow, "OnClick", arrow,
            [[if not self:RunAttribute("qtMatchesSlot") then return false end]])
    end
    return arrow
end

local function sizeArrow(arrow, width)
    local height = width / 2
    if arrow:GetWidth() ~= width or arrow:GetHeight() ~= height then arrow:SetSize(width, height) end
end

local function measureSlot(owner, arrow)
    local left, bottom, right, top, scale
    if owner:IsVisible() then
        local x, y, width, height = owner:GetRect()
        if x and y then
            scale = owner:GetEffectiveScale()
            left, bottom = x * scale, y * scale
            right, top = (x + width) * scale, (y + height) * scale
        end
    end
    if arrow.slotLeft == left and arrow.slotBottom == bottom and arrow.slotRight == right
        and arrow.slotTop == top and arrow.slotScale == scale then return false end
    arrow.slotLeft, arrow.slotBottom, arrow.slotRight, arrow.slotTop, arrow.slotScale = left, bottom, right, top, scale
    return true
end

local function fitsAbove(arrow, screenHeight)
    if not arrow.slotTop then return false end
    local bottom = arrow.slotTop + tabGap * arrow.slotScale
    local top = bottom + arrow:GetHeight() * arrow.slotScale
    if top > screenHeight then return false end
    local center = (arrow.slotLeft + arrow.slotRight) / 2
    local halfWidth = arrow:GetWidth() * arrow.slotScale / 2
    for _, other in pairs(arrows) do
        if other ~= arrow and other.slotTop and other.slotTop > bottom and other.slotBottom < top
            and other.slotLeft < center + halfWidth and other.slotRight > center - halfWidth then return false end
    end
    return true
end

local function watchBars(app)
    if events then return end
    events = CreateFrame("Frame")
    for _, event in ipairs({"ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR",
        "UPDATE_MACROS", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "DISPLAY_SIZE_CHANGED", "UI_SCALE_CHANGED"}) do
        events:RegisterEvent(event)
    end
    if C_EditMode then events:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED") end
    events:SetScript("OnEvent", function(_, event)
        if InCombatLockdown() or (not macroArrowEnabled(app) and not lastPickerIndex) then return end
        -- Lockdown can begin before the next timer runs. Revoke a changed
        -- macro identity now, even if a bar repaint is already queued.
        if event == "UPDATE_MACROS" and pickerIndex(app) ~= lastPickerIndex then
            Launchers.Sync(app)
        end
        if pending then return end
        pending = true
        C_Timer.After(0, function()
            pending = nil
            Launchers.Sync(app)
        end)
    end)
end

function Launchers.SyncMaster(app, visible)
    if InCombatLockdown() then return end
    local master = NS.UI.master
    if not master then return end
    local arrow = arrows[master] or createArrow(app, master)
    local width = math.min(24, master:GetWidth() * 0.8)
    sizeArrow(arrow, width)
    visible = visible and (app.db.showPickerArrow ~= false or app.tutorialPickerRoute == "master")
    local headroom = visible and (tabGap + arrow:GetHeight()) or 0
    if master.pickerHeadroom ~= headroom then
        master:SetClampRectInsets(0, 0, headroom, 0)
        master.pickerHeadroom = headroom
    end
    if arrow:IsShown() ~= visible then arrow:SetShown(visible) end
end

function Launchers.Sync(app)
    if InCombatLockdown() or not app.db or not NS.UI.master then return end
    if macroArrowEnabled(app) then watchBars(app) end
    local index = GetActionInfo and pickerIndex(app)
    if not index and not lastPickerIndex then return end
    lastPickerIndex = index
    local screenHeight = UIParent:GetHeight() * UIParent:GetEffectiveScale()
    local layoutChanged = screenHeight ~= lastScreenHeight
    lastScreenHeight = index and screenHeight
    for _, name in ipairs(slotNames) do
        local owner = _G[name]
        if owner and not (owner.IsForbidden and owner:IsForbidden()) and owner.GetPagedID then
            local native = arrows[owner]
            -- Prebuild children even on hidden pages so secure Blizzard
            -- updates can expose a newly occupied slot during lockdown.
            if not native and index then native = createArrow(app, owner, true) end
            if native then
                sizeArrow(native, math.min(18, owner:GetWidth() * 0.65, owner:GetHeight() * 0.6))
                if index and measureSlot(owner, native) then layoutChanged = true end
                if native:GetAttribute("qtMacroIndex") ~= index then native:SetAttribute("qtMacroIndex", index) end
                local shown = matches(owner, index)
                if native:IsShown() ~= shown then native:SetShown(shown) end
            end
        end
    end
    if index and layoutChanged then
        for owner, arrow in pairs(arrows) do
            if arrow.isPickerSlotCurrent then
                local above = fitsAbove(arrow, screenHeight)
                if arrow.aboveSlot ~= above then
                    arrow:ClearAllPoints()
                    arrow:SetPoint(above and "BOTTOM" or "TOP", owner, "TOP", 0, above and tabGap or -tabGap)
                    arrow.aboveSlot = above
                end
            end
        end
    end
end
