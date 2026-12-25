local _, NS = ...
local ShortestPath = {}
NS.RouteProvider = ShortestPath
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

function ShortestPath.Send(request)
    local api = ShortestPath.Available()
    if not api then return end
    local ok, state = pcall(api.JourneyState)
    if not ok or type(state) ~= "table" or type(state.busy) ~= "boolean" then
        return
    end
    if state.blocked or state.pending or state.settling
        or ((state.busy or state.owner ~= nil) and state.owner ~= OWNER) then
        return false, "busy"
    end

    local sent, accepted = pcall(api.Navigate, OWNER, request.mapID, request.x, request.y, request.targetName, "objective")
    if sent and accepted == true then return true end
end
