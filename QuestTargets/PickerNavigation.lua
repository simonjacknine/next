local _, NS = ...
local Navigation = {}
NS.PickerNavigation = Navigation

function Navigation.Available()
    if NS.RouteProvider.Available() then return true end
end

local function unavailable(key)
    print(NS.L("title") .. ": " .. NS.L(key))
end

-- Only a deliberate click may replace a Next! route. Never cancel guidance
-- or queue a request through combat or a pending database lookup.
function Navigation.Navigate(app, entry)
    if InCombatLockdown() then return end
    if not Navigation.Available() then return unavailable("pickerRouteFailed") end
    if app.zoneDirty or app.dirty then return unavailable("pickerRouteUnknown") end
    local db, name, quest = app.resolutionProvider, entry.name, entry.routeQuest
    local id
    if not entry.personal then
        local snapshot = quest and app.resolutionCache and app.resolutionCache[quest.questID]
        id = snapshot and snapshot.npcIDs and snapshot.npcIDs[name]
        if not id or snapshot.title ~= quest.title then return unavailable("pickerRouteUnknown") end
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
    local accepted, reason = NS.RouteProvider.Send(request)
    if accepted then return true end
    return unavailable(reason == "busy" and "pickerRouteBusy" or "pickerRouteFailed")
end
