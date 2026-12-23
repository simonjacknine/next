local _, NS = ...
local Core, UI = NS.Core, NS.UI
local COMPASS_UP = "Interface\\AddOns\\QuestTargets\\Textures\\QuestCompassUp"
local COMPASS_DOWN = "Interface\\AddOns\\QuestTargets\\Textures\\QuestCompassDown"
-- ScrollUtil converts distances to percentages and back. Ignore subpixel
-- rounding at the clip edges and when rechecking an already placed button.
local POSITION_EPSILON = 0.001
local Integration = {buttons = {}}
NS.QuestieTracker = Integration

-- Questie's lines belong to the scroll child, which can be much taller than
-- the visible tracker. IsVisible() alone also accepts fully clipped lines.
local function viewport(line)
    local child = line.GetParent and line:GetParent()
    if not child or child == UIParent then return end
    local view = child.GetParent and child:GetParent()
    if not (view and view.GetScrollChild) then view = _G.TrackedQuestsScrollFrame end
    if view and view.GetScrollChild and view:GetScrollChild() == child then return view end
end

local observed = setmetatable({}, {__mode = "k"})
local currentView, queuedView, currentBase
local dragFrame

-- A missing outer frame is valid on older layouts. A frame we cannot
-- measure during a rebuild must not broaden the clickable area.
local function trackerBase()
    local base = _G.Questie_BaseFrame
    if base == nil then return end
    if type(base) == "table" and base ~= UIParent and type(base.IsVisible) == "function"
        and type(base.GetBottom) == "function" and type(base.GetTop) == "function"
        and type(base.GetEffectiveScale) == "function" then return base end
    NS.app.trackerError = "questie"
    return false
end

local function samplingDrag()
    return dragFrame and dragFrame:GetScript("OnUpdate")
end

local function stopDrag()
    if samplingDrag() then dragFrame:SetScript("OnUpdate", nil) end
end

function Integration.Suspend()
    stopDrag()
    queuedView = nil
end

local function syncView(view, offset)
    if view == currentView then Integration.Sync(NS.app, false, offset, view) end
end

local function layoutChanged(view)
    if view ~= currentView or InCombatLockdown() then return end
    -- The clickable overlays belong to UIParent. Apply every layout change
    -- now, even when a final check for unfinished Questie rows is pending.
    syncView(view)
    if view ~= currentView or queuedView == view then return end
    queuedView = view
    C_Timer.After(0, function()
        if queuedView ~= view then return end
        queuedView = nil
        syncView(view)
    end)
end

-- Questie's header, quest rows and resize handle all move the same outer
-- frame. During a resize Questie only updates the inner list every 120 ms.
local function dragging(base)
    return (base.isMoving == true or base.isSizing == true)
        and (type(IsMouseButtonDown) ~= "function" or IsMouseButtonDown())
end

local function followDrag()
    if InCombatLockdown() or not currentView or not currentBase then
        Integration.Suspend()
    elseif currentBase ~= _G.Questie_BaseFrame or not dragging(currentBase) then
        stopDrag()
        layoutChanged(currentView)
    else
        syncView(currentView)
    end
end

local function motionChanged(base)
    if base ~= currentBase or base ~= _G.Questie_BaseFrame or InCombatLockdown() then return end
    if dragging(base) and base:IsVisible() and currentView:IsVisible() then
        if not dragFrame then dragFrame = CreateFrame("Frame", nil, UIParent) end
        if not samplingDrag() then dragFrame:SetScript("OnUpdate", followDrag) end
    elseif samplingDrag() then
        -- Questie also calls StopMovingOrSizing between resize ticks. Only
        -- finish once the drag flag clears or the mouse has been released.
        stopDrag()
        layoutChanged(currentView)
    end
end

local function observe(view, base)
    if not view then base = nil end
    if currentView ~= view or currentBase ~= base then
        Integration.Suspend()
        currentView, currentBase = view, base
        if base and not observed[base] and type(hooksecurefunc) == "function" then
            observed[base] = true
            for _, method in ipairs({"StartMoving", "StartSizing", "StopMovingOrSizing"}) do
                if type(base[method]) == "function" then hooksecurefunc(base, method, motionChanged) end
            end
        end
    end
    if (view and not view:IsVisible()) or (base and not base:IsVisible()) then
        stopDrag()
    elseif base and not samplingDrag() then
        -- Combat can suspend a held drag without replacing either frame.
        -- Questie won't send another drag start when combat ends.
        motionChanged(base)
    end
    if not view or observed[view] or not view.HookScript then return end
    observed[view] = true
    view:HookScript("OnVerticalScroll", syncView)
    view:HookScript("OnSizeChanged", layoutChanged)
    view:HookScript("OnHide", layoutChanged)
    view:HookScript("OnShow", layoutChanged)
end

-- All lines share one viewport. Measure it once per sync in UIParent units.
local function bounds(view, base, scrollOffset)
    if base == false then return end
    local overlay = NS.TrackerOverlay
    local screen = UIParent:GetHeight()
    if not overlay.Number(screen) or screen <= 0 then return end
    if not view then
        -- Keep the legacy flat layout, but never expand a detached scroll
        -- child to screen height while Questie rebuilds its tracker.
        if base or currentView or _G.TrackedQuestsScrollFrame or _G.TrackedQuestsScrollChildFrame then return end
        return {bottom = 0, top = screen, defaultSize = 22, shift = 0}
    end
    if not view:IsVisible() then return end
    local factor = overlay.Scale(view)
    local low, high = view:GetBottom(), view:GetTop()
    if not factor or not overlay.Number(low) or not overlay.Number(high) then return end
    -- Questie's scroll child starts at the top of its viewport. If the
    -- callback runs before the child geometry catches up, apply only the
    -- outstanding movement. Already positioned rows need no extra offset.
    local shift = 0
    if view.GetVerticalScroll then
        local offset = scrollOffset or view:GetVerticalScroll()
        local child = view:GetScrollChild()
        local childTop = child and child:GetTop()
        local childScale = child and overlay.Scale(child)
        if not childScale or not overlay.Number(offset) or not overlay.Number(childTop) then return end
        shift = (high + offset) * factor - childTop * childScale
    end
    local bottom, top = math.max(0, low * factor), math.min(screen, high * factor)
    -- Clip after computing the scroll adjustment. Only the inner frame
    -- determines how far the content has scrolled.
    if base then
        if not base:IsVisible() then return end
        local scale = overlay.Scale(base)
        local lower, upper = base:GetBottom(), base:GetTop()
        if not scale or not overlay.Number(lower) or not overlay.Number(upper) then return end
        bottom, top = math.max(bottom, lower * scale), math.min(top, upper * scale)
    end
    if bottom >= top then return end
    return {bottom = bottom, top = top, shift = shift}
end

local function position(line, offset, area)
    local anchor = line.expandQuest
    if not area or not anchor or not line:IsVisible() or not anchor:IsVisible() then return end
    local overlay = NS.TrackerOverlay
    local left, height, scale = anchor:GetLeft(), anchor:GetHeight(), overlay.Scale(anchor)
    local _, center = anchor:GetCenter()
    if not scale or not overlay.Number(left) or not overlay.Number(center)
        or not overlay.Number(height) or height <= 0 then return end
    -- Questie sizes its expand button with the quest font.
    local size = (area.defaultSize or height) * scale
    local x = (left - 1 - (offset or 35)) * scale
    local y = center * scale + area.shift
    local top = y + size / 2
    if top > area.top + POSITION_EPSILON then
        -- Questie anchors the expand control one unit above its title. Allow
        -- the first title flush with the top, never a scrolled-off title.
        if top - scale > area.top + POSITION_EPSILON then return end
        local title, factor = line:GetTop(), overlay.Scale(line)
        if not factor or not overlay.Number(title)
            or title * factor + area.shift > area.top + POSITION_EPSILON then return end
        y = area.top - size / 2
    end
    if y - size / 2 < area.bottom - POSITION_EPSILON then return end
    return x, y, size
end

local function samePosition(button, x, y)
    return button.positionX and button.positionY
        and math.abs(button.positionX - x) <= POSITION_EPSILON
        and math.abs(button.positionY - y) <= POSITION_EPSILON
end

local function clearButton(button)
    NS.TrackerOverlay.Clear(button)
    button.questID, button.questieLine = nil, nil
end

local function createButton(index, size)
    local button = CreateFrame("Button", "QuestTargetsQuestieTarget" .. index,
        UIParent, "SecureActionButtonTemplate,SecureHandlerStateTemplate")
    button:SetSize(size, size)
    button.size = size
    button:SetFrameLevel(101) -- Questie's expand/collapse button uses level 100.
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetAttribute("type1", "macro")
    button:SetAttribute("useOnKeyDown", false)
    -- Only a fresh row sync may show the button again after combat.
    button:SetAttribute("_onstate-combat", "if newstate == 'combat' then self:Hide() end")
    RegisterStateDriver(button, "combat", "[combat] combat; peace")
    button:SetNormalTexture(COMPASS_UP)
    button:SetPushedTexture(COMPASS_DOWN)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    button.focusMark = UI.CreateFocusMark(button, button, size)
    button:SetScript("PreClick", function(self, mouseButton, down)
        if down or InCombatLockdown() or not self.entry then return end
        local line = self.questieLine
        local x, y, size
        if line and line.mode == "quest" and line.Quest and line.Quest.Id == self.questID then
            x, y, size = position(line, NS.app.db.questieTrackerOffset, bounds(viewport(line), trackerBase()))
        end
        if not x or not samePosition(self, x, y) or size ~= self.size then
            clearButton(self)
            return
        end
        if mouseButton == "LeftButton" then
            Core.PrepareQuestRowClick(self, NS.app, "questie")
        end
    end)
    button:SetScript("PostClick", function(self, mouseButton, down)
        if down or InCombatLockdown() or not self.entry then return end
        if mouseButton == "RightButton" then
            UI.ToggleFocus(NS.app, self.entry)
            return
        end
        if mouseButton ~= "LeftButton" then return end
        Core.RecordClickResult()
        self:SetAttribute("macrotext1", Core.EntryMacro(self.entry, Core.TargetFeedbackSettings(NS.app.db, "questie")))
    end)
    button:SetScript("OnEnter", function(self) UI.Tooltip(self) end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:Hide()
    return button
end

local function hideFrom(index)
    for i = index, #Integration.buttons do
        clearButton(Integration.buttons[i])
    end
end

local function detach()
    observe(nil)
    hideFrom(1)
end

local function trackerPool()
    if type(RegisterStateDriver) ~= "function" or not Questie or not Questie.db or not Questie.db.profile
        or not Questie.db.profile.trackerEnabled or not QuestieLoader then return end
    local ok, pool = pcall(QuestieLoader.ImportModule, QuestieLoader, "TrackerLinePool")
    if ok and type(pool) == "table" and type(pool.GetHighestIndex) == "function"
        and type(pool.GetLine) == "function" then return pool end
end

function Integration.UpdateFocusMarks(app)
    for _, button in ipairs(Integration.buttons) do
        button.focusMark:SetShown(button:IsShown()
            and button.questID == app.db.focusQuestID)
    end
end

function Integration.Sync(app, periodic, scrollOffset, sourceView)
    if not app.db or InCombatLockdown() then return end
    local now = GetTime and GetTime()
    if periodic and now and Integration.nextSync and now < Integration.nextSync then return end
    Integration.nextSync = now and now + 2
    if not Core.TrackerButtonsEnabled(app.db, "questieTrackerButtons") then detach(); return end
    local pool = trackerPool()
    if not pool then detach(); return end
    local byID = {}
    for _, entry in ipairs(Core.QuestEntriesFor(app, true)) do
        byID[entry.questID] = entry
    end
    local used = 0
    local settings
    local overlay = NS.TrackerOverlay
    local highest = overlay.Call("questie", pool.GetHighestIndex)
    if not overlay.Number(highest) then detach(); return end
    local base = trackerBase()
    local view, area
    for i = 1, math.min(highest, 250) do
        local line, ok = overlay.Call("questie", pool.GetLine, i)
        if not ok then detach(); return end
        local entry = type(line) == "table" and line.mode == "quest" and type(line.Quest) == "table"
            and byID[line.Quest.Id]
        if entry and entry.name and line.expandQuest then
            if not area then
                view = viewport(line)
                area = bounds(view, base, scrollOffset)
                if not area then hideFrom(1); observe(view or currentView, base); return end
            end
            local x, y, size = position(line, app.db.questieTrackerOffset, area)
            local parentLevel, childLevel = line:GetFrameLevel(), line.expandQuest:GetFrameLevel()
            if x and overlay.Number(parentLevel) and overlay.Number(childLevel) then
                used = used + 1
                local button = Integration.buttons[used]
                if not button then
                    button = createButton(used, size)
                    Integration.buttons[used] = button
                end
                -- Keep the secure button's parent and anchor independent of
                -- Questie's frames. A secure anchor can protect its relative
                -- frame and taint Questie's later action-bar updates.
                local strata = line:GetFrameStrata()
                if button:GetFrameStrata() ~= strata then button:SetFrameStrata(strata) end
                local level = math.max(parentLevel, childLevel) + 1
                if button:GetFrameLevel() ~= level then button:SetFrameLevel(level) end
                if button.size ~= size then
                    button:SetSize(size, size)
                    button.focusMark:SetSize(size, size)
                    button.size = size
                end
                if not samePosition(button, x, y) then
                    button:ClearAllPoints()
                    button:SetPoint("RIGHT", UIParent, "BOTTOMLEFT", x, y)
                    button.positionX, button.positionY = x, y
                end
                button.questieLine = line
                local reassigned = button.questID ~= entry.questID
                if reassigned then
                    button.fallbackIndex, button.fallbackFinisherIndex = nil, nil
                    button.questID = entry.questID
                end
                if not sourceView or reassigned or button.entry ~= entry then
                    settings = settings or Core.TargetFeedbackSettings(app.db, "questie")
                    local macro = Core.EntryMacro(entry, settings)
                    if button:GetAttribute("macrotext1") ~= macro then button:SetAttribute("macrotext1", macro) end
                end
                button.entry = entry
                if reassigned and GameTooltip:IsOwned(button) then
                    if button:IsMouseOver() then UI.Tooltip(button) else GameTooltip:Hide() end
                end
                if not button:IsShown() then button:Show() end
                local focused = entry.questID == app.db.focusQuestID
                if button.focusMark:IsShown() ~= focused then button.focusMark:SetShown(focused) end
            end
        end
    end
    hideFrom(used + 1)
    -- Questie may briefly empty the row pool while rebuilding the same view.
    observe(view or sourceView, base)
end
