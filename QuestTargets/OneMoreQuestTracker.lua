local addonName, NS = ...
local Core, UI = NS.Core, NS.UI
local Tracker = {buttons = {}, byID = {}}
NS.OneMoreQuestTracker = Tracker

local function interface()
    local build = GetBuildInfo and select(4, GetBuildInfo())
    local public = OneMoreQuestAPI
    if type(build) ~= "number" or build < 16000 or build >= 17000
        or type(RegisterStateDriver) ~= "function" or type(public) ~= "table"
        or type(public.GetInterface) ~= "function" then return end
    if Tracker.public == public then return Tracker.interface end
    local ok, api = pcall(public.GetInterface, 1, addonName)
    if not ok or type(api) ~= "table" or type(api.RegisterIntegration) ~= "function"
        or type(api.GetKinds) ~= "function" or type(api.NotifyChanged) ~= "function" then return end
    local kindsOK, kinds = pcall(api.GetKinds)
    if not kindsOK or type(kinds) ~= "table" then return end
    for _, kind in ipairs(kinds) do
        if kind == "trackerButtons" then
            Tracker.public, Tracker.interface = public, api
            return api
        end
    end
end

function Tracker.Available()
    return interface() ~= nil
end

local function clear(button)
    if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
    button.entry, button.slot = nil, nil
    button.fallbackIndex, button.fallbackFinisherIndex = nil, nil
    button:SetAttribute("macrotext1", nil)
    button.focusMark:Hide()
    button:Hide()
end

local function validSlot(slot)
    local number = NS.TrackerOverlay.Number
    return type(slot) == "table" and slot.frame and number(slot.x) and number(slot.y)
        and number(slot.width) and slot.width > 0 and number(slot.height) and slot.height > 0
        and number(slot.scale) and slot.scale > 0 and number(slot.frame:GetFrameLevel())
end

local function valid(button)
    local slot = button.slot
    if not Tracker.enabled or Tracker.awaitingPlacement or not validSlot(slot) or not slot.frame:IsVisible() then return false end
    local x, y = slot.frame:GetLeft(), slot.frame:GetTop()
    local scale = NS.TrackerOverlay.Scale(slot.frame)
    return scale and NS.TrackerOverlay.Number(x) and NS.TrackerOverlay.Number(y)
        and math.abs(x - slot.x) < 0.12 and math.abs(y - slot.y) < 0.12
        and math.abs(scale - slot.scale) < 0.001
end

local function createButton(index)
    local button = CreateFrame("Button", "QuestTargetsOneMoreQuestTarget" .. index,
        UIParent, "SecureActionButtonTemplate,SecureHandlerStateTemplate")
    button:SetFrameStrata("MEDIUM")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetAttribute("type1", "macro")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("_onstate-combat", "if newstate == 'combat' then self:Hide() end")
    RegisterStateDriver(button, "combat", "[combat] combat; peace")
    UI.SetTargetButtonTextures(button)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    button.focusMark = UI.CreateFocusMark(button, button, 18)
    button:SetScript("PreClick", function(self, mouseButton, down)
        if down or InCombatLockdown() or mouseButton ~= "LeftButton" or not self.entry then return end
        if not valid(self) then self:SetAttribute("macrotext1", nil); return end
        Core.PrepareQuestRowClick(self, NS.app, "questList")
    end)
    button:SetScript("PostClick", function(self, mouseButton, down)
        if down or InCombatLockdown() or not self.entry or not valid(self) then return end
        if mouseButton == "RightButton" then
            UI.ToggleFocus(NS.app, self.entry)
        elseif mouseButton == "LeftButton" then
            Core.RecordClickResult()
            self:SetAttribute("macrotext1", Core.EntryMacro(self.entry, Core.TargetFeedbackSettings(NS.app.db, "questList")))
        end
    end)
    button:SetScript("OnEnter", function(self) if valid(self) then UI.Tooltip(self) end end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:Hide()
    Tracker.buttons[index] = button
    return button
end

function Tracker.UpdateFocusMarks(app)
    for _, button in ipairs(Tracker.buttons) do
        button.focusMark:SetShown(button:IsShown() and button.entry ~= nil and button.entry.questID == app.db.focusQuestID)
    end
end

local function render(app)
    if InCombatLockdown() then return end
    local used = 0
    if Tracker.enabled and Tracker.slots then
        local settings = Core.TargetFeedbackSettings(app.db, "questList")
        for _, slot in ipairs(Tracker.slots) do
            local entry = Tracker.byID[slot.questId]
            if entry and validSlot(slot) and slot.frame:IsVisible() then
                used = used + 1
                local button = Tracker.buttons[used] or createButton(used)
                local size = math.min(slot.width, slot.height)
                local x, y = slot.x + (slot.width - size) / 2, slot.y - (slot.height - size) / 2
                if button:GetScale() ~= slot.scale then button:SetScale(slot.scale) end
                if button:GetWidth() ~= size then button:SetSize(size, size) end
                local strata, level = slot.frame:GetFrameStrata(), slot.frame:GetFrameLevel() + 1
                if button:GetFrameStrata() ~= strata then button:SetFrameStrata(strata) end
                if button:GetFrameLevel() ~= level then button:SetFrameLevel(level) end
                if button.x ~= x or button.y ~= y then
                    button:ClearAllPoints()
                    button:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
                    button.x, button.y = x, y
                end
                if not button.entry or button.entry.questID ~= entry.questID then
                    if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
                    button.fallbackIndex, button.fallbackFinisherIndex = nil, nil
                end
                button.entry, button.slot = entry, slot
                local macro = Core.EntryMacro(entry, settings)
                if button:GetAttribute("macrotext1") ~= macro then button:SetAttribute("macrotext1", macro) end
                if not button:IsShown() then button:Show() end
            end
        end
    end
    for i = used + 1, #Tracker.buttons do
        local button = Tracker.buttons[i]
        if button.entry then clear(button) end
    end
    Tracker.UpdateFocusMarks(app)
end

local function wants(row)
    if row.kind ~= "quest" or not Tracker.enabled then return false end
    -- A reused frame can keep the same coordinates until the new slots arrive.
    -- Block clicks during that redraw, even if it turns out the slots did not change.
    Tracker.awaitingPlacement = true
    if not Tracker.redrawQueued then
        Tracker.redrawQueued = true
        C_Timer.After(0, function()
            C_Timer.After(0, function()
                Tracker.awaitingPlacement, Tracker.redrawQueued = false, false
            end)
        end)
    end
    return Tracker.byID[row.questId] ~= nil
end

local function register(app, api)
    return NS.TrackerOverlay.Call("oneMoreQuest", api.RegisterIntegration, {
        id = addonName,
        label = "Next!",
        about = NS.L("oneMoreQuestTrackerTip"),
        providers = {trackerButtons = {
            width = 16,
            wants = wants,
            place = function(slots)
                if Tracker.registered ~= api or InCombatLockdown() or not Tracker.enabled then return end
                Tracker.slots, Tracker.awaitingPlacement = slots, false
                render(app)
            end,
        }},
    }) == true
end

function Tracker.Suspend()
    Tracker.slots, Tracker.afterCombat = nil, true
end

function Tracker.Sync(app, idle)
    if not app.db or InCombatLockdown() then return end
    local api = interface()
    if not api then return end
    local enabled = Core.TrackerButtonsEnabled(app.db, "oneMoreQuestTrackerButtons")
    local entries = enabled and Core.QuestEntriesFor(app, true) or nil
    local changed = Tracker.enabled ~= enabled or Tracker.afterCombat
    Tracker.enabled, Tracker.afterCombat = enabled, nil
    if not enabled then Tracker.slots = nil end
    if Tracker.entries ~= entries then
        local byID = {}
        for _, entry in ipairs(entries or {}) do
            if entry.name then byID[entry.questID] = entry end
        end
        for id in pairs(byID) do if not Tracker.byID[id] then changed = true; break end end
        for id in pairs(Tracker.byID) do if not byID[id] then changed = true; break end end
        Tracker.entries, Tracker.byID = entries, byID
    end
    if Tracker.registered ~= api and Tracker.attempted ~= api then
        Tracker.attempted = api
        if register(app, api) then Tracker.registered = api end
    elseif Tracker.registered == api and changed then
        local _, ok = NS.TrackerOverlay.Call("oneMoreQuest", api.NotifyChanged)
        if not ok then Tracker.slots, Tracker.afterCombat = nil, true end
    end
    if not idle or changed then render(app) end
end
