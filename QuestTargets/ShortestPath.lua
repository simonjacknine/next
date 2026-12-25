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

-- Only a deliberate click may replace a Next! route. Never cancel guidance
-- or queue a request through combat or a pending database lookup.
function ShortestPath.Navigate(app, entry)
    if InCombatLockdown() then return end
    local api = ShortestPath.Available()
    if not api then return unavailable("pickerRouteFailed") end
    if app.zoneDirty or app.dirty then return unavailable("pickerRouteUnknown") end
    local db, name, quest = app.resolutionProvider, entry.name, entry.routeQuest
    local id
    if not entry.personal then
        local snapshot = quest and app.resolutionCache and app.resolutionCache[quest.questID]
        id = snapshot and snapshot.npcIDs and snapshot.npcIDs[name]
        if not id or snapshot.title ~= quest.title then return unavailable("pickerRouteUnknown") end
    end

    local ok, state = pcall(api.JourneyState)
    if not ok or type(state) ~= "table" or type(state.busy) ~= "boolean" then
        return unavailable("pickerRouteFailed")
    end
    if state.blocked or state.pending or state.settling
        or ((state.busy or state.owner ~= nil) and state.owner ~= OWNER) then
        return unavailable("pickerRouteBusy")
    end

    local map, x, y
    if entry.personal then
        map, x, y = NS.Proximity.NearestNamedSpawn(db, name)
        if not map and x == "loading" then return unavailable("pickerRouteLoading") end
    else
        map, x, y = NS.Proximity.NearestSpawn(db, id, quest.spawnAreas and quest.spawnAreas[name])
    end
    local request = NS.SourceContract.Navigation(map, x, y, name)
    if not request then return unavailable("pickerRouteUnknown") end
    local sent, accepted = pcall(api.Navigate, OWNER, request.mapID, request.x, request.y, request.targetName, "objective")
    if sent and accepted == true then return true end
    return unavailable("pickerRouteFailed")
end
