local addonName, NS = ...
local Core, Overlay = NS.Core, NS.TrackerOverlay
local Tracker = {buttons = {}}
NS.QuestonTracker = Tracker

local width = 16
local registered, entries
local slots, byID, free = {}, {}, {}
local hooked = setmetatable({}, {__mode="k"})

local function interface()
    local build = GetBuildInfo and select(4, GetBuildInfo())
    local api = type(QuestonForever) == "table" and QuestonForever.API
    if type(build) == "number" and build >= 16000 and build < 17000 and type(RegisterStateDriver) == "function"
        and type(api) == "table" and type(api.version) == "number" and api.version >= 1
        and type(api.RegisterRowDecorator) == "function" and type(api.UnregisterRowDecorator) == "function" then
        return api
    end
end

function Tracker.Available()
    return interface() ~= nil
end

function Tracker.Enabled(app)
    return Core.TrackerButtonsEnabled(app.db, "questonTrackerButtons") and Tracker.Available()
end

local function target(binding)
    if not binding or not binding.inView or binding.failed then return end
    if binding.complete then return (NS.app.turnInEntries or {})[binding.id] end
    return byID[binding.id]
end

-- Until Queston reports the new viewport, a moved slot may already be clipped.
local function currentPosition(slot, binding)
    if not slot:IsVisible() or not binding.x then return end
    local x, y, size = Overlay.Position(slot, width)
    if x and math.abs(x - binding.x) < 0.12 and math.abs(y - binding.y) < 0.12
        and math.abs(size - binding.size) < 0.12 then return x, y, size end
end

local function valid(button)
    local slot = button.slot
    local binding = slots[slot]
    return binding and target(binding) == button.entry and currentPosition(slot, binding)
end

local function render(slot, binding, idle)
    if InCombatLockdown() then return end
    local entry = target(binding)
    local x, y, size
    if entry then x, y, size = currentPosition(slot, binding) end
    local button = binding.button
    if not x then
        if button then
            Overlay.Clear(button)
            free[#free + 1] = button
            binding.button = nil
        end
        if not binding.id then slots[slot] = nil end
        return
    end
    if not button then
        button = table.remove(free)
        if not button then
            local index = #Tracker.buttons + 1
            button = Overlay.Create("QuestTargetsQuestonTarget" .. index, width, valid)
            Tracker.buttons[index] = button
        end
        binding.button = button
    end
    Overlay.Place(button, slot, entry, x, y, size, Core.TargetFeedbackSettings(NS.app.db, "questList"), idle)
    local focused = entry.questID == NS.app.db.focusQuestID
    if button.focusMark:IsShown() ~= focused then button.focusMark:SetShown(focused) end
end

local function slotHidden(slot)
    local binding = slots[slot]
    if binding and binding.button and not InCombatLockdown() then Overlay.Clear(binding.button) end
end

local decorator = {width=width, height=width}
function decorator.OnAttach(slot, questID, info)
    local binding = slots[slot] or {}
    slots[slot] = binding
    if binding.id ~= questID then binding.inView = false end
    binding.id, binding.complete, binding.failed = questID, info.isComplete, info.isFailed
    if not hooked[slot] then
        slot:HookScript("OnHide", slotHidden)
        hooked[slot] = true
    end
    render(slot, binding)
end

function decorator.OnLayout(slot, questID, inView)
    local binding = slots[slot]
    if not binding or binding.id ~= questID then return end
    -- A layout reported during combat will be replayed by Queston after combat.
    binding.inView = not InCombatLockdown() and inView
    if binding.inView then binding.x, binding.y, binding.size = Overlay.Position(slot, width) end
    render(slot, binding)
end

function decorator.OnDetach(slot, questID)
    local binding = slots[slot]
    if not binding or binding.id ~= questID then return end
    binding.id, binding.inView = nil, false
    render(slot, binding)
end

function Tracker.UpdateFocusMarks(app)
    Overlay.UpdateFocusMarks(Tracker.buttons, app)
end

function Tracker.Sync(app, idle)
    if not app.db or InCombatLockdown() then return end
    local api = Core.TrackerButtonsEnabled(app.db, "questonTrackerButtons") and interface() or nil
    if registered and registered ~= api then
        Overlay.Call("queston", registered.UnregisterRowDecorator, registered, addonName)
        registered = nil
        for slot, binding in pairs(slots) do decorator.OnDetach(slot, binding.id) end
    end
    if not api then return end
    local source = Core.QuestEntriesFor(app, true)
    if entries ~= source then
        entries, byID = source, {}
        for _, entry in ipairs(source) do
            if entry.name then byID[entry.questID] = entry end
        end
    end
    if not registered and Overlay.Call("queston", api.RegisterRowDecorator, api, addonName, decorator) then registered = api end
    for slot, binding in pairs(slots) do render(slot, binding, idle) end
end
