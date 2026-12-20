local _, NS = ...
local Overlay, UI = NS.TrackerOverlay, NS.UI
local EQ = {}
NS.EQTracker = EQ

local function customTracker(api)
    if type(api.UsesBlizzardTracker) ~= "function" then return true end
    return Overlay.Call("EQObjectiveTracker", api.UsesBlizzardTracker, api) == false
end

-- EQOT may rebuild its rows between opening the menu and choosing the action.
-- Resolve the ID on both paths. Never hold a row or change EQOT's own focus.
local function lookup(provider, id)
    local app = NS.app
    if provider ~= "quests" or not Overlay.Number(id) or id <= 0 or id % 1 ~= 0
        or InCombatLockdown() or not EQ.active or EQ.owner ~= _G.EQObjectiveTracker
        or not customTracker(EQ.api) or (app.removedQuests and app.removedQuests[id]) then return end
    local entry = UI.FocusEntry(app, id)
    if entry and entry.name and NS.Core.QuestInLog(id) then return entry end
end

local function toggle(provider, id)
    local entry = lookup(provider, id)
    if entry then UI.ToggleFocus(NS.app, entry) end
end

function EQ.Sync(app)
    local owner = _G.EQObjectiveTracker
    if type(owner) ~= "table" or type(owner.GetModule) ~= "function" then EQ.active = false; return end
    if not app.loggedIn or InCombatLockdown() then return end
    local label = NS.L("eqFocus")
    if EQ.owner == owner and EQ.label == label and EQ.active then return end
    local api = Overlay.Call("EQObjectiveTracker", owner.GetModule, owner, "API")
    EQ.active = false
    if type(api) ~= "table" or type(api.AddMenuItem) ~= "function" or not customTracker(api) then return end
    -- A stable ID replaces the label on language changes instead of appending a second item.
    if Overlay.Call("EQObjectiveTracker", api.AddMenuItem, api, {
        id = "QuestTargetsFocus", providerID = "quests", label = label,
        shouldShow = function(provider, id) return lookup(provider, id) ~= nil end, onClick = toggle,
    }) then
        EQ.owner, EQ.api, EQ.label, EQ.active = owner, api, label, true
    end
end
