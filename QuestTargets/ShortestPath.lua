local _, NS = ...
local ShortestPath = {}
NS.ShortestPath = ShortestPath
local OWNER = "QuestTargets"

-- Shortest Path Forever v1.59.5, API v2. Active() alone misses paused routes.
-- Older builds without JourneyState cannot safely tell us who owns a route.
function ShortestPath.Available()
    local addon = ShortestPathForever
    local api = type(addon) == "table" and addon.API
    if type(api) == "table" and NS.Gamepad.Forever() and api.version == 2
        and type(api.Navigate) == "function" and type(api.JourneyState) == "function" then
        return api
    end
end

local function unavailable(key)
    print(NS.L("title") .. ": " .. NS.L(key))
end

-- Only a deliberate click may replace a Next! route. Never cancel guidance,
-- queue a request through combat, or infer a destination from a target name.
function ShortestPath.Navigate(app, quest, name)
    if InCombatLockdown() then return end
    local api = ShortestPath.Available()
    if not api then return unavailable("pickerRouteFailed") end
    local snapshot = app.resolutionCache and app.resolutionCache[quest.questID]
    local id = snapshot and snapshot.npcIDs and snapshot.npcIDs[name]
    if not id or app.zoneDirty or app.dirty or snapshot.title ~= quest.title then
        return unavailable("pickerRouteUnknown")
    end

    local ok, state = pcall(api.JourneyState)
    if not ok or type(state) ~= "table" or type(state.busy) ~= "boolean" then
        return unavailable("pickerRouteFailed")
    end
    if state.blocked or state.pending or state.settling
        or ((state.busy or state.owner ~= nil) and state.owner ~= OWNER) then
        return unavailable("pickerRouteBusy")
    end

    local map, x, y = NS.Proximity.NearestSpawn(app.resolutionProvider, id,
        quest.spawnAreas and quest.spawnAreas[name])
    local request = NS.SourceContract.Navigation(map, x, y, name)
    if not request then return unavailable("pickerRouteUnknown") end
    local sent, accepted = pcall(api.Navigate, OWNER, request.mapID, request.x, request.y, request.targetName, "objective")
    if sent and accepted == true then return true end
    return unavailable("pickerRouteFailed")
end
