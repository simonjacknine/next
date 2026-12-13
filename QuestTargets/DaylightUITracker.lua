local addonName, NS = ...
local Core = NS.Core
local Tracker = {buttons = {}}
NS.DaylightUITracker = Tracker

local SLOT_KEY, SLOT_WIDTH = "target", 16
local api, view, registered, queued
local slots, entries, byID = {}, nil, {}

local function interface()
    local build = GetBuildInfo and select(4, GetBuildInfo())
    local public = DaylightUI and DaylightUI.API
    if type(build) ~= "number" or build < 16000 or build >= 17000
        or type(RegisterStateDriver) ~= "function" or type(public) ~= "table"
        or public.major ~= 1 or type(public.minor) ~= "number" or public.minor < 22
        or type(public.For) ~= "function" or type(public.GetQuestRow) ~= "function" then return end
    if api ~= public or not view then
        local scoped = NS.TrackerOverlay.Call("daylightUI", public.For, addonName)
        if type(scoped) ~= "table" or type(scoped.AddQuestSlot) ~= "function"
            or type(scoped.RemoveQuestSlot) ~= "function" or type(scoped.RefreshQuestSlots) ~= "function" then return end
        api, view = public, scoped
    end
    return view
end

function Tracker.Available()
    return interface() ~= nil
end

local Overlay = NS.TrackerOverlay
local function position(slot, questID)
    if not registered or not slot:IsVisible() or Overlay.Call("daylightUI", api.GetQuestRow, questID) ~= slot:GetParent() then return end
    return Overlay.Position(slot, SLOT_WIDTH)
end

local function valid(button)
    local slot, entry = button.slot, button.entry
    local app = NS.app
    if not slot or not entry or not Core.TrackerButtonsEnabled(app.db, "daylightUITrackerButtons")
        or not slots[slot] or slots[slot].questID ~= entry.questID or byID[entry.questID] ~= entry then return false end
    local x, y, size = position(slot, entry.questID)
    return x and math.abs(x - button.x) < 0.12 and math.abs(y - button.y) < 0.12
        and math.abs(size - button.size) < 0.12
end

function Tracker.UpdateFocusMarks(app)
    Overlay.UpdateFocusMarks(Tracker.buttons, app)
end

local function render(app, idle)
    if InCombatLockdown() then return end
    local settings = Core.TargetFeedbackSettings(app.db, "questList")
    for slot, binding in pairs(slots) do
        local entry = byID[binding.questID]
        local button = binding.button
        local x, y, size
        if entry then x, y, size = position(slot, entry.questID) end
        if x then
            if not button then
                local index = #Tracker.buttons + 1
                button = Overlay.Create("QuestTargetsDaylightUITarget" .. index, SLOT_WIDTH, valid)
                Tracker.buttons[index] = button
                binding.button = button
            end
            Overlay.Place(button, slot, entry, x, y, size, settings, idle)
        elseif button then
            Overlay.Clear(button)
        end
    end
    Tracker.UpdateFocusMarks(app)
end

local function queueRender()
    if queued or InCombatLockdown() then return end
    queued = true
    C_Timer.After(0, function()
        queued = nil
        render(NS.app)
    end)
end

local function slotHidden(slot)
    if InCombatLockdown() then return end
    local binding = slots[slot]
    if binding and binding.button then Overlay.Clear(binding.button) end
end

local function updateEntries(source)
    if entries == source then return false end
    local nextByID, changed = {}, false
    for _, entry in ipairs(source or {}) do
        if entry.name then
            nextByID[entry.questID] = entry
            if not byID[entry.questID] then changed = true end
        end
    end
    for id in pairs(byID) do if not nextByID[id] then changed = true; break end end
    entries, byID = source, nextByID
    return changed
end

function Tracker.Sync(app, idle)
    if not app.db or InCombatLockdown() then return end
    local wanted = Core.TrackerButtonsEnabled(app.db, "daylightUITrackerButtons") and interface() or nil
    if not registered and not wanted then return end
    local changed = updateEntries(wanted and Core.QuestEntriesFor(app, true) or nil)
    if registered and registered ~= wanted then
        Overlay.Call("daylightUI", registered.RemoveQuestSlot, SLOT_KEY)
        registered = nil
    end
    if wanted and registered ~= wanted then
        registered = wanted
        if not Overlay.Call("daylightUI", wanted.AddQuestSlot, SLOT_KEY, {
            width = SLOT_WIDTH,
            show = function(quest) return registered == wanted and byID[quest.questID] ~= nil end,
            draw = function(slot, quest)
                if registered ~= wanted then return end
                if not slots[slot] then
                    slots[slot] = {}
                    slot:HookScript("OnHide", slotHidden)
                    slot:HookScript("OnShow", queueRender)
                end
                slots[slot].questID = quest.questID
                queueRender()
            end,
        }) then registered = nil end
    elseif wanted and changed then
        Overlay.Call("daylightUI", wanted.RefreshQuestSlots)
    end
    render(app, idle)
end
