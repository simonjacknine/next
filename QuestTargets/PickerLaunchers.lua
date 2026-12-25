local _, NS = ...
local Launchers = {}
NS.PickerLaunchers = Launchers

local prefixes = {"ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
    "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button"}
local slotNames = {}
for _, prefix in ipairs(prefixes) do
    for number = 1, 12 do slotNames[#slotNames + 1] = prefix .. number end
end
local arrows, bartenderButtons = {}, {}
local slotBounds = {}
local bartenderLibrary
local events, pending, lastPickerIndex
local expanded = false
local tabGap = 3
local lastScreenWidth, lastScreenHeight, lastScale
local sides = {
    up    = {edge="TOP",    opposite="down",  x=0,  y=1,  uv={0,1,0,1}},
    down  = {edge="BOTTOM", opposite="up",    x=0,  y=-1, uv={0,1,1,0}},
    left  = {edge="LEFT",   opposite="right", x=-1, y=0,  uv={1,0,0,0,1,1,0,1}},
    right = {edge="RIGHT",  opposite="left",  x=1,  y=0,  uv={0,1,1,1,0,0,1,0}},
}

-- Return the opening side and the room left for the tab after the panel.
-- The restricted click handler in TargetPicker mirrors this edge decision.
function Launchers.OpenSide(direction, x, y, w, h, sw, sh, pw, ph, gap)
    if direction == "left" or direction == "right" or direction == "auto" then
        local right = sw - x - w
        local left = direction == "left"
        if direction == "auto" or ((left and x or right) < pw + gap and x ~= right) then left = x > right end
        return left and "left" or "right", (left and x or right) - pw - gap
    end
    local above = sh - y - h
    local below = direction == "down" and (y >= ph + gap or y >= above)
        or (not direction and above < ph + gap)
    return below and "down" or "up", (below and y or above) - ph - gap
end

local function orientArrow(arrow)
    local side = sides[arrow.pickerSide or "up"]
    local uv = (expanded and sides[side.opposite] or side).uv
    arrow:GetNormalTexture():SetTexCoord(unpack(uv))
    arrow:GetPushedTexture():SetTexCoord(unpack(uv))
    arrow:GetHighlightTexture():SetTexCoord(unpack(uv))
end

function Launchers.SetExpanded(shown)
    expanded = shown
    for _, arrow in pairs(arrows) do
        orientArrow(arrow)
        if GameTooltip:IsOwned(arrow) then GameTooltip:SetText(NS.L(shown and "pickerClose" or "pickerBinding")) end
    end
end

local function macroArrowEnabled(app)
    return not NS.Gamepad.Enabled() and (app.db.showPickerMacroArrow or app.tutorialPickerRoute == "macro")
end

local function pickerIndex(app)
    if macroArrowEnabled(app) and app.db.masterMacroEnabled then return NS.MasterMacro.OwnedIndex(app) end
end

local function matches(owner, index, bartender, mainBar)
    if not index then return false end
    local slot
    if bartender then
        local kind = owner:GetAttribute("type")
        if not NS.Core.Readable(kind) or kind ~= "action" then return false end
        slot = owner:GetAttribute("action")
    else
        -- A skinned override can display a different owner over the main bar.
        if mainBar and OverrideActionBar and OverrideActionBar:IsVisible() then return false end
        slot = owner:GetPagedID()
    end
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
        local function visibleArrow(owner, bartender, mainBar)
            local arrow = arrows[owner]
            if arrow and not (owner.IsForbidden and owner:IsForbidden()) and arrow:IsVisible()
                and arrow:GetAttribute("qtMacroIndex") == index and matches(owner, index, bartender, mainBar) then return arrow end
        end
        for position, name in ipairs(slotNames) do
            local arrow = visibleArrow(_G[name], false, position <= 12)
            if arrow then return arrow end
        end
        for owner in pairs(bartenderButtons) do
            local arrow = visibleArrow(owner, true)
            if arrow then return arrow end
        end
    end
end

-- LibActionButton's UpdateState writes the active slot and button type. An
-- empty or custom button can still have an action attribute from its old page.
local secureBartenderMatch = [[
    local index = self:GetAttribute("qtMacroIndex")
    local owner = self:GetParent()
    if not index or owner:GetAttribute("type") ~= "action" then return false end
    local slot = owner:GetAttribute("action")
    if not slot or slot < 1 then return false end
]]

local secureActionMatch = [[
    local kind, id, subType = GetActionInfo(slot)
    return kind == "macro" and id == index and subType ~= "spell" and subType ~= "item"
]]

-- Bartender updates only the visibility of our child.
local secureUpdate = [[
    if control:RunAttribute("qtMatchesSlot") then control:Show() else control:Hide() end
]]

-- Bartender4 4.19.3 keeps the frame at 1x1 when locked. Bar:GetSize()
-- reports the visible layout, including row changes and profile switches.
local observedBars = {}
local function bartenderDirectionKey(bar)
    local width, height = bar:GetSize()
    if not NS.Core.Readable(width) or not NS.Core.Readable(height)
        or type(width) ~= "number" or type(height) ~= "number"
        or width <= 0 or height <= 0 or width == height then return end
    return height > width and "qtVerticalDirection" or "qtHorizontalDirection"
end

local function setDirectionKey(arrow, key)
    if arrow:GetAttribute("qtDirectionKey") == key then return false end
    arrow:SetAttribute("qtDirectionKey", key)
    return true
end

local measureSlot
local function bartenderLayoutChanged(bar)
    if not lastPickerIndex or InCombatLockdown() or (bar.IsForbidden and bar:IsForbidden()) then return end
    local key = bartenderDirectionKey(bar)
    local changed = false
    for owner in pairs(bartenderButtons) do
        local arrow = arrows[owner]
        if arrow and not (owner.IsForbidden and owner:IsForbidden()) and owner:GetParent() == bar then
            if setDirectionKey(arrow, key) then changed = true end
            if measureSlot(owner) then changed = true end
        end
    end
    if changed then Launchers.RefreshLayout() end
end

local function syncBartenderLayout(owner, arrow)
    local bar = owner:GetParent()
    if not bar or bar == UIParent or (bar.IsForbidden and bar:IsForbidden())
        or type(bar.GetSize) ~= "function" or type(bar.UpdateButtonLayout) ~= "function" then
        return setDirectionKey(arrow, nil)
    end
    if not observedBars[bar] and type(hooksecurefunc) == "function" then
        hooksecurefunc(bar, "UpdateButtonLayout", bartenderLayoutChanged)
        -- Dragging or restoring a bar can change the available side without
        -- changing its row count (Bartender4 4.19.3, Bar.lua).
        if type(bar.SavePosition) == "function" then hooksecurefunc(bar, "SavePosition", bartenderLayoutChanged) end
        if type(bar.LoadPosition) == "function" then hooksecurefunc(bar, "LoadPosition", bartenderLayoutChanged) end
        observedBars[bar] = true
    end
    return setDirectionKey(arrow, bartenderDirectionKey(bar))
end

local function createArrow(app, owner, actionBar, mainBar)
    local bartender = actionBar == "bartender"
    local arrow = CreateFrame("Button", nil, owner, "SecureActionButtonTemplate")
    arrow:Hide()
    arrow:EnableMouse(true)
    arrow:RegisterForClicks("LeftButtonUp")
    arrow:SetAttribute("useOnKeyDown", false)
    if arrow.SetPassThroughButtons then
        arrow:SetPassThroughButtons("RightButton", "MiddleButton", "Button4", "Button5")
    end
    if not actionBar then arrow:SetClampedToScreen(true) end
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
    arrow:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(NS.L(expanded and "pickerClose" or "pickerBinding"))
        GameTooltip:Show()
    end)
    arrow:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    if actionBar then
        arrow.isPickerSlotCurrent = function(self)
            if not bartender and InCombatLockdown() then return false end
            local current = pickerIndex(app)
            -- UPDATE_MACROS can still be queued when the player clicks.
            if self:GetAttribute("qtMacroIndex") ~= current then self:SetAttribute("qtMacroIndex", current) end
            return matches(owner, current, bartender, mainBar)
        end
    end
    -- GetPagedID reads the native button's displayed slot. Restricted click
    -- handlers cannot read it during lockdown, especially on override bars.
    local native = actionBar == "blizzard"
    NS.TargetPicker.BindLauncher(app, arrow, arrow, native)
    if bartender and SecureHandlerWrapScript and SecureHandlerSetFrameRef then
        arrow:SetAttribute("qtMatchesSlot", secureBartenderMatch .. secureActionMatch)
        local attributeChanged = [[if name == "action" or name == "type"
            or name == "pressAndHoldAction" or name == "pressandholdaction" then return nil, true end]]
        SecureHandlerWrapScript(owner, "OnAttributeChanged", arrow, attributeChanged, secureUpdate)
        SecureHandlerWrapScript(arrow, "OnClick", arrow,
            [[if not self:RunAttribute("qtMatchesSlot") then return false end]])
    end
    arrows[owner] = arrow
    return arrow
end

measureSlot = function(owner, bounds)
    if not bounds then
        bounds = slotBounds[owner] or {}
        slotBounds[owner] = bounds
    end
    local left, bottom, right, top, scale
    if owner:IsVisible() then
        local x, y, width, height = owner:GetRect()
        local factor = owner:GetEffectiveScale()
        if x and y and width and height and width > 0 and height > 0 and factor and factor > 0 then
            scale = factor
            left, bottom = x * scale, y * scale
            right, top = (x + width) * scale, (y + height) * scale
        end
    end
    if bounds.slotLeft == left and bounds.slotBottom == bottom and bounds.slotRight == right
        and bounds.slotTop == top and bounds.slotScale == scale then return false end
    bounds.slotLeft, bounds.slotBottom, bounds.slotRight, bounds.slotTop, bounds.slotScale = left, bottom, right, top, scale
    return true
end

-- Edit Mode can rotate each native bar independently. A square layout or a
-- single visible slot has no clear axis and inherits the Next! bar settings.
local function nativeDirectionKey(start)
    local left, bottom, right, top
    for i = start, start + 11 do
        local b = slotBounds[_G[slotNames[i]]]
        if b and b.slotTop then
            local x, y = (b.slotLeft + b.slotRight) / 2, (b.slotBottom + b.slotTop) / 2
            left, right = math.min(left or x, x), math.max(right or x, x)
            bottom, top = math.min(bottom or y, y), math.max(top or y, y)
        end
    end
    if left and math.abs((right - left) - (top - bottom)) > 1 then
        return top - bottom > right - left and "qtVerticalDirection" or "qtHorizontalDirection"
    end
end

local function fitsOutside(bounds, side, width, height, sw, sh)
    local scale = bounds.slotScale
    local halfWidth, halfHeight = width * scale / 2, height * scale / 2
    local x = (bounds.slotLeft + bounds.slotRight) / 2
        + side.x * ((bounds.slotRight - bounds.slotLeft) / 2 + tabGap * scale + halfWidth)
    local y = (bounds.slotBottom + bounds.slotTop) / 2
        + side.y * ((bounds.slotTop - bounds.slotBottom) / 2 + tabGap * scale + halfHeight)
    local left, right, bottom, top = x - halfWidth, x + halfWidth, y - halfHeight, y + halfHeight
    if left < 0 or bottom < 0 or right > sw or top > sh then return false end
    for _, other in pairs(slotBounds) do
        if other ~= bounds and other.slotTop and other.slotTop > bottom and other.slotBottom < top
            and other.slotLeft < right and other.slotRight > left then return false end
    end
    return true
end

local masterBounds = {}
local function layoutArrow(owner, arrow, bounds, sw, sh, scale)
    local ow, oh = owner:GetWidth(), owner:GetHeight()
    if not ow or not oh or ow <= 0 or oh <= 0 then return end
    local master = bounds == masterBounds
    local length = master and math.min(24, ow * 0.8) or math.min(18, ow * 0.65, oh * 0.6)
    local panel = NS.TargetPicker.frame
    local key = arrow:GetAttribute("qtDirectionKey") or (panel and panel:GetAttribute("qtLauncherKey"))
    local direction = panel and panel:GetAttribute(key or "qtDirection")
    local name = direction == "auto" and "right" or direction or "up"
    local measured = bounds and bounds.slotTop and sw and sh and scale and scale > 0
    local pw, ph = panel and panel:GetWidth(), panel and panel:GetHeight()
    local remaining
    if measured and pw and ph and pw > 0 and ph > 0 then
        name, remaining = Launchers.OpenSide(direction, bounds.slotLeft, bounds.slotBottom,
            bounds.slotRight - bounds.slotLeft, bounds.slotTop - bounds.slotBottom,
            sw, sh, pw * scale, ph * scale, 3 * scale)
    end
    local side = sides[name]
    local width, height = length, length / 2
    if side.x ~= 0 then width, height = height, width end
    -- If only the panel fits, keep the tab inside so screen clamping
    -- cannot push the menu back over the click target.
    local room = not remaining or remaining >= (tabGap + length / 2) * bounds.slotScale
    local outside = room and (master or (measured and fitsOutside(bounds, side, width, height, sw, sh))) or false
    local space = outside and (tabGap + length / 2) or 0
    if arrow:GetWidth() ~= width or arrow:GetHeight() ~= height then arrow:SetSize(width, height) end
    if arrow.pickerSide ~= name or arrow.outside ~= outside then
        arrow:ClearAllPoints()
        local offset = outside and tabGap or -tabGap
        arrow:SetPoint(outside and sides[side.opposite].edge or side.edge, owner, side.edge,
            side.x * offset, side.y * offset)
        arrow.pickerSide, arrow.outside = name, outside
        orientArrow(arrow)
    end
    if arrow:GetAttribute("qtTabSpace") ~= space then arrow:SetAttribute("qtTabSpace", space) end
    if master then
        local inset = arrow:IsShown() and space or 0
        if owner.pickerInset ~= inset or owner.pickerEdge ~= name then
            owner:SetClampRectInsets(math.min(0, side.x * inset), math.max(0, side.x * inset),
                math.max(0, side.y * inset), math.min(0, side.y * inset))
            owner.pickerInset, owner.pickerEdge = inset, name
        end
    end
end

local function screenSize()
    local width, height, scale = UIParent:GetWidth(), UIParent:GetHeight(), UIParent:GetEffectiveScale()
    if width and height and width > 0 and height > 0 and scale and scale > 0 then
        return width * scale, height * scale, scale
    end
end

function Launchers.LayoutMaster()
    local master = NS.UI.master
    local arrow = arrows[master]
    if not arrow or InCombatLockdown() then return end
    measureSlot(master, masterBounds)
    layoutArrow(master, arrow, masterBounds, screenSize())
end

function Launchers.RefreshLayout()
    if InCombatLockdown() then return end
    Launchers.LayoutMaster()
    if not lastPickerIndex then return end
    local sw, sh, scale = screenSize()
    for owner, arrow in pairs(arrows) do
        if arrow.isPickerSlotCurrent and not (owner.IsForbidden and owner:IsForbidden()) then
            layoutArrow(owner, arrow, slotBounds[owner], sw, sh, scale)
        end
    end
end

local function queueSync(app)
    if pending or InCombatLockdown() then return end
    pending = true
    C_Timer.After(0, function()
        pending = nil
        Launchers.Sync(app)
    end)
end

local function watchBars(app)
    if events then return end
    events = CreateFrame("Frame")
    for _, event in ipairs({"ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR",
        "UPDATE_MACROS", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "DISPLAY_SIZE_CHANGED", "UI_SCALE_CHANGED",
        "ADDON_LOADED"}) do
        events:RegisterEvent(event)
    end
    for _, event in ipairs({"UPDATE_OVERRIDE_ACTIONBAR", "UPDATE_VEHICLE_ACTIONBAR", "UPDATE_POSSESS_BAR",
        "UPDATE_SHAPESHIFT_FORM"}) do
        if C_EventUtils and C_EventUtils.IsEventValid and C_EventUtils.IsEventValid(event) then
            events:RegisterEvent(event)
        end
    end
    if C_EditMode then events:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED") end
    events:SetScript("OnEvent", function(_, event, loadedName)
        if InCombatLockdown() then return end
        if event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" or event == "PLAYER_REGEN_ENABLED" then
            Launchers.LayoutMaster()
        end
        if not macroArrowEnabled(app) and not lastPickerIndex then return end
        if event == "ADDON_LOADED" and loadedName ~= "Bartender4" then return end
        -- Lockdown can begin before the next timer runs. Revoke a changed
        -- macro identity now, even if a bar repaint is already queued.
        if event == "UPDATE_MACROS" and pickerIndex(app) ~= lastPickerIndex then
            Launchers.Sync(app)
        end
        queueSync(app)
    end)
end

local function addBartenderButton(button)
    if button.IsForbidden and button:IsForbidden() then return end
    local name = button:GetName()
    if name and name:match("^BT4Button%d+$") then
        bartenderButtons[button] = true
        return true
    end
end

local function watchBartender(app)
    if bartenderLibrary or type(LibStub) ~= "table" then return end
    local library = LibStub:GetLibrary("LibActionButton-1.0", true)
    if not library or not library.GetAllButtons or not library.RegisterCallback then return end
    bartenderLibrary = library
    for button in pairs(library:GetAllButtons()) do addBartenderButton(button) end
    library.RegisterCallback(Launchers, "OnButtonCreated", function(_, button)
        if addBartenderButton(button) then queueSync(app) end
    end)
end

function Launchers.SyncMaster(app, visible)
    if InCombatLockdown() then return end
    local master = NS.UI.master
    if not master then return end
    watchBars(app)
    local arrow = arrows[master] or createArrow(app, master)
    visible = visible and not NS.Gamepad.Enabled() and (app.db.showPickerArrow ~= false or app.tutorialPickerRoute == "master")
    if arrow:IsShown() ~= visible then arrow:SetShown(visible) end
    Launchers.LayoutMaster()
end

function Launchers.Sync(app)
    if InCombatLockdown() or not app.db or not NS.UI.master then return end
    if macroArrowEnabled(app) then
        watchBars(app)
        watchBartender(app)
    end
    local index = GetActionInfo and pickerIndex(app)
    if not index and not lastPickerIndex then return end
    lastPickerIndex = index
    local sw, sh, scale = screenSize()
    local layoutChanged = sw ~= lastScreenWidth or sh ~= lastScreenHeight or scale ~= lastScale
    lastScreenWidth, lastScreenHeight, lastScale = sw, sh, index and scale
    local function syncSlot(owner, bartender, mainBar)
        if not owner or (owner.IsForbidden and owner:IsForbidden()) or (not bartender and not owner.GetPagedID) then return end
        local arrow = arrows[owner]
        if index and measureSlot(owner) then layoutChanged = true end
        local shown = matches(owner, index, bartender, mainBar)
        if not arrow and index and (bartender or (shown and RegisterStateDriver and UnregisterStateDriver)) then
            arrow = createArrow(app, owner, bartender and "bartender" or "blizzard", mainBar)
            layoutChanged = true
        end
        if not arrow then return end
        if bartender and index and syncBartenderLayout(owner, arrow) then layoutChanged = true end
        if arrow:GetAttribute("qtMacroIndex") ~= index then arrow:SetAttribute("qtMacroIndex", index) end
        if not bartender and shown ~= (arrow.combatHideRegistered == true) then
            if shown then RegisterStateDriver(arrow, "visibility", "[combat] hide")
            else UnregisterStateDriver(arrow, "visibility") end
            arrow.combatHideRegistered = shown
        end
        if arrow:IsShown() ~= shown then arrow:SetShown(shown) end
    end
    for position, name in ipairs(slotNames) do syncSlot(_G[name], false, position <= 12) end
    for owner in pairs(bartenderButtons) do syncSlot(owner, true) end
    if index and layoutChanged then
        for start = 1, #slotNames, 12 do
            local key = nativeDirectionKey(start)
            for i = start, start + 11 do
                local owner = _G[slotNames[i]]
                local arrow = arrows[owner]
                if arrow and not (owner.IsForbidden and owner:IsForbidden()) then setDirectionKey(arrow, key) end
            end
        end
        Launchers.RefreshLayout()
    end
end
