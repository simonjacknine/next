local _, NS = ...
local P = {revision = 0, mapContinents = {}}
NS.Proximity = P

local function number(value)
    return NS.Core.Readable(value) and type(value) == "number"
        and value == value and math.abs(value) < math.huge
end

local function reset(db)
    local flavor = db.flavor and db.flavor.name
    if P.provider == db and P.flavor == flavor and P.support == db.Support
        and P.converter == db.EraToForever then return end
    P.provider, P.flavor, P.support, P.converter = db, flavor, db.Support, db.EraToForever
    P.spawns, P.names, P.points, P.distances, P.maps, P.lookedUpNames = {}, {}, {}, {}, nil, nil
    P.failedSpawns, P.retryAt, P.retryDelay, P.mapsPending, P.fullRetry = {}, nil, nil, nil, nil
    P.incompletePoints = {}
    P.revision = P.revision + 1
end

-- Failed lookups are not empty results. Suppress duplicate requests from
-- zoning, ranking and the picker until the next retry or manual refresh.
local function scheduleRetry()
    if not P.retryAt then
        P.retryDelay = math.min(60, (P.retryDelay or 1) * 2)
        P.retryAt = (GetTime and GetTime() or 0) + P.retryDelay
    end
end

-- Provider and mapping failures still require a fresh resolution.
function P.RetryLater()
    P.fullRetry = true
    scheduleRetry()
end

function P.RetryDue()
    return P.retryAt and GetTime and GetTime() >= P.retryAt
end

function P.BeginRefresh()
    if not P.retryAt then P.retryDelay = nil; return end
    P.retryAt, P.fullRetry = nil, nil
    if P.mapsPending then P.points, P.mapsPending = {}, nil end
    for id in pairs(P.failedSpawns or {}) do P.points[id] = nil end
    P.failedSpawns, P.distances = {}, {}
    P.revision = P.revision + 1
end

local function readSpawns(db, npcID)
    local ok, value = pcall(db.Npc.Get, npcID, "spawns")
    if ok and type(value) == "table" then
        P.spawns[npcID] = value
        return value
    end
end

function P.Spawns(db, npcID, questID)
    reset(db)
    if P.spawns[npcID] then return P.spawns[npcID] end
    local waiting = P.failedSpawns[npcID]
    if not waiting then
        local value = readSpawns(db, npcID)
        if value then return value end
        waiting = {}
        P.failedSpawns[npcID] = waiting
        scheduleRetry()
    end
    if questID then waiting[questID] = true end
end

-- Some valid NPCs have no spawn record. Recheck just those IDs on backoff.
-- Until a read succeeds, neither the quest log nor its cached results changed.
function P.RetrySpawns(resolutionCache, db)
    if P.fullRetry or not db or db ~= P.provider or not resolutionCache then return "full" end
    P.retryAt = nil
    local recovered
    for npcID, quests in pairs(P.failedSpawns) do
        if readSpawns(db, npcID) then
            P.failedSpawns[npcID], P.points[npcID] = nil, nil
            for id in pairs(quests) do resolutionCache[id] = nil end
            recovered = true
        end
    end
    if next(P.failedSpawns) then scheduleRetry() else P.retryDelay = nil end
    if recovered then
        P.distances = {}
        P.revision = P.revision + 1
        return "recovered"
    end
end

function P.Register(db, npcID, name, npcIDsByName)
    reset(db)
    -- The ranking index pools names from all quests and guides. Keep the
    -- quest-local identity even when another quest registered this NPC first.
    if npcIDsByName then
        local previous = npcIDsByName[name]
        if previous == nil then npcIDsByName[name] = npcID
        elseif previous ~= npcID then npcIDsByName[name] = false end
    end
    if not P.names[name] then P.names[name] = {} end
    if P.names[name][npcID] then return end
    P.names[name][npcID] = true
    P.Spawns(db, npcID)
    P.distances[name] = nil
    P.revision = P.revision + 1
end

local function mapTable(value)
    if type(value) == "table" then return value end
    -- QuestieDB publishes numeric maps as "return { [area] = map, -- comment }".
    -- Read only that data grammar; never compile or execute provider text.
    if type(value) ~= "string" then return {} end
    local text = value:gsub("%-%-[^\r\n]*", "")
    local body = text:match("^%s*return%s*{(.-)}%s*$")
    if not body then return {} end
    -- Advance in place instead of copying the remaining table twice per row.
    local result, cursor = {}, 1
    while cursor <= #body and not body:match("^%s*$", cursor) do
        local area, uiMap, nextIndex = body:match("^%s*%[%s*(%d+)%s*%]%s*=%s*(%d+)%s*()", cursor)
        area, uiMap = tonumber(area), tonumber(uiMap)
        -- Zero entries are intentional QuestieDB sentinels, including overrides.
        if not area or not uiMap
            or not number(area) or not number(uiMap) then return {} end
        result[area] = uiMap
        if nextIndex <= #body and not body:match("^[,;]", nextIndex) then return {} end
        cursor = nextIndex + 1
    end
    return result
end

local function maps()
    if P.maps then return P.maps end
    local support = P.support
    if P.mapsPending or not support or type(support.Get) ~= "function" then return {} end
    local ok, zone = pcall(support.Get, "ZoneDB")
    local data = ok and type(zone) == "table" and zone.private
    if type(data) ~= "table" or data.areaIdToUiMapId == nil then
        P.mapsPending = true
        P.RetryLater()
        return {}
    end
    P.maps = {}
    for area, uiMap in pairs(mapTable(data.areaIdToUiMapId)) do P.maps[area] = uiMap end
    for area, uiMap in pairs(mapTable(data.areaIdToUiMapIdOverride)) do P.maps[area] = uiMap end
    return P.maps
end

-- The resolver already registers objective NPC IDs and caches their raw spawns.
-- A zone match can be established even when world-coordinate projection fails.
function P.SpawnLocality(db, name, currentMap, zones)
    if not db or db ~= P.provider or not P.names[name] then return end
    local mapping = currentMap and maps()
    local localAreas, knownOther, incomplete
    for npcID in pairs(P.names[name]) do
        for areaID, coords in pairs(P.Spawns(db, npcID) or {}) do
            if number(areaID) and type(coords) == "table" and next(coords) then
                local mapID = mapping and mapping[areaID]
                local area = NS.Core.Clean(NS.Database.AreaName(areaID))
                if (number(mapID) and mapID > 0 and mapID == currentMap)
                    or zones[NS.Core.NameKey(area)] then
                    localAreas = localAreas or {}
                    localAreas[areaID] = true
                elseif (area ~= "" and next(zones)) or (number(mapID) and mapID > 0) then
                    knownOther = true
                elseif area == "" then
                    incomplete = true
                end
            end
        end
    end
    if localAreas then return localAreas end
    if knownOther and not incomplete then return false end
end

local function world(mapID, position)
    if not C_Map or type(C_Map.GetWorldPosFromMapPos) ~= "function" then return end
    local continent, point = C_Map.GetWorldPosFromMapPos(mapID, position)
    if number(continent) and point and number(point.x) and number(point.y) then
        return {continent = continent, x = point.x, y = point.y, mapID = mapID}
    end
end

function P.MapPoint(mapID, x, y)
    if not number(mapID) or mapID <= 0 or not number(x) or not number(y)
        or x < 0 or x > 1 or y < 0 or y > 1 or not CreateVector2D then return end
    local ok, point = pcall(function() return world(mapID, CreateVector2D(x, y)) end)
    if ok then return point end
end

local function playerPosition()
    if not C_Map or type(C_Map.GetBestMapForUnit) ~= "function"
        or type(C_Map.GetPlayerMapPosition) ~= "function" then return end
    local mapID = C_Map.GetBestMapForUnit("player")
    if not number(mapID) then return end
    local pos = C_Map.GetPlayerMapPosition(mapID, "player")
    if pos and number(pos.x) and number(pos.y) then return world(mapID, pos) end
end

local function moved(a, b)
    if not a or not b then return a ~= b end
    return a.mapID ~= b.mapID or a.continent ~= b.continent or a.x ~= b.x or a.y ~= b.y
end

function P.MovedFrom(position, tolerance)
    local current = P.position
    if tolerance and position and current and position.mapID == current.mapID
        and position.continent == current.continent then
        return (position.x-current.x)^2 + (position.y-current.y)^2 >= tolerance^2
    end
    return moved(position, current)
end

-- Without registered spawn data, movement cannot reorder the quest views.
-- Guide and rare targets still use the full position revision.
function P.QuestRevision()
    if P.names and next(P.names) then return P.revision end
    return P.mapRevision or 0
end

-- Sample from targeting clicks and opt-in action bar macro updates.
function P.Sample()
    local ok, position = pcall(playerPosition)
    if not ok then position = nil end
    local previous = P.position
    if not moved(previous, position) then return false end
    if position and (not previous or position.mapID ~= previous.mapID
        or position.continent ~= previous.continent) then
        -- Spawn coordinates are in world yards. A different UI map on the
        -- same continent only needs to retry incomplete projections.
        if P.pointsContinent ~= position.continent then
            P.points, P.pointsContinent = {}, position.continent
        else
            for id in pairs(P.incompletePoints) do P.points[id] = nil end
        end
        P.incompletePoints = {}
        P.mapContinents = {[position.mapID] = position.continent}
    end
    if not previous or not position or position.mapID ~= previous.mapID
        or position.continent ~= previous.continent then P.mapRevision = P.revision + 1 end
    P.position, P.distances = position, {}
    P.revision = P.revision + 1
    return true
end

-- These four Era zone frames differ in Forever. Older providers cannot safely
-- rank their coordinates here without the additive conversion helper.
local changedFrames = {[215]=true, [139]=true, [44]=true, [1519]=true}
-- UI maps have a world instance, like the map origin used by HereBeDragons.
-- Unknown maps still go through individual projection when a center isn't available.
local function isOnCurrentContinent(mapID)
    local continent = P.mapContinents[mapID]
    if continent == nil then
        local center = P.MapPoint(mapID, 0.5, 0.5)
        continent = center and center.continent or false
        P.mapContinents[mapID] = continent
    end
    return not continent or continent == P.position.continent
end

local function projectSpawns(spawns, onlyMap)
    local result, incomplete = {}, nil
    local mapping = maps()
    local interface = GetBuildInfo and select(4, GetBuildInfo())
    local classicEra = type(interface) == "number" and interface >= 11500 and interface < 11600
    for areaID, coords in pairs(spawns or {}) do
        local mapID = mapping[areaID]
        if number(mapID) and mapID > 0 and type(coords) == "table" and #coords > 0
            and (onlyMap == mapID or (not onlyMap and isOnCurrentContinent(mapID))) then
            for _, coord in ipairs(coords) do
                local x, y = type(coord) == "table" and coord[1], type(coord) == "table" and coord[2]
                if number(x) and number(y) and x >= 0 and y >= 0 and x <= 100 and y <= 100 then
                    local ok, point = pcall(function()
                        if P.flavor == "Vanilla" and not classicEra then
                            if type(P.converter) == "function" then x, y = P.converter(areaID, x, y)
                            elseif changedFrames[areaID] then return end
                        end
                        if number(x) and number(y) then
                            return world(mapID, CreateVector2D(x / 100, y / 100))
                        end
                    end)
                    if ok and point then
                        point.areaID = areaID
                        result[#result + 1] = point
                    else
                        incomplete = true
                    end
                end
            end
        end
    end
    return result, incomplete
end

local function npcPoints(npcID)
    if P.points[npcID] then return P.points[npcID] end
    local result, incomplete = projectSpawns(P.Spawns(P.provider, npcID))
    if incomplete then P.incompletePoints[npcID] = true end
    if not P.failedSpawns[npcID] and not P.mapsPending then P.points[npcID] = result end
    return result
end

-- A catalogue ID belongs to one map entry. Registering its name globally
-- would change how unrelated quests with the same target name are ranked.
function P.NpcMapPoints(db, npcID, mapID)
    if not db or not db.Npc or not db.Support or not number(mapID) then return end
    reset(db)
    -- A missing optional ID must not schedule a quest refresh. Only retry
    -- transient map/projection failures on the short cooldown.
    if P.failedSpawns[npcID] then return end
    local spawns = P.spawns[npcID] or readSpawns(db, npcID)
    if not spawns then return end
    local points, incomplete = projectSpawns(spawns, mapID)
    if incomplete or P.mapsPending then return nil, "pending" end
    return points
end

-- Squared world-yard distance; no sqrt and no assumed universal targeting radius.
local function distanceToPoints(points, pos, areas)
    if not pos or not points then return end
    local best, nearest
    for _, point in ipairs(points) do
        if point.continent == pos.continent and (not areas or areas[point.areaID]) then
            local distance = (point.x - pos.x)^2 + (point.y - pos.y)^2
            if not best or distance < best then best, nearest = distance, point end
        end
    end
    return best, nearest
end

function P.Distance(name, areas)
    if not P.position or not P.names or not P.names[name] then return end
    if not areas and P.distances[name] ~= nil then return P.distances[name] or nil end
    local best, pos = nil, P.position
    for npcID in pairs(P.names[name]) do
        local distance = distanceToPoints(npcPoints(npcID), pos, areas)
        if distance and (not best or distance < best) then best = distance end
    end
    if not areas then P.distances[name] = best or false end
    return best
end

-- Route only a known quest NPC. Reuse the projected spawn cache and convert
-- just the nearest point back from world yards to normalized UI map units.
function P.NearestSpawn(db, npcID, areas)
    if not db or db ~= P.provider or not P.spawns[npcID] or not P.position
        or not C_Map or type(C_Map.GetMapPosFromWorldPos) ~= "function" then return end
    local ok, pos = pcall(playerPosition)
    if not ok or not pos or pos.mapID ~= P.position.mapID or pos.continent ~= P.position.continent then return end
    local _, nearest = distanceToPoints(npcPoints(npcID), pos, areas)
    if not nearest then return end
    local valid, map, x, y = pcall(function()
        local id, xy = C_Map.GetMapPosFromWorldPos(pos.continent, {x=nearest.x, y=nearest.y}, nearest.mapID)
        if NS.Core.Readable(xy) and xy then return id, xy.x, xy.y end
    end)
    if valid and number(map) and map == nearest.mapID and map % 1 == 0
        and number(x) and x >= 0 and x <= 1 and number(y) and y >= 0 and y <= 1
        and (x ~= 0 or y ~= 0) then return map, x, y end
end

-- The first exact-name lookup can build QuestieDB's full NPC index. Warm
-- current providers in batches so clicking a guide button does not do that work.
local indexState = setmetatable({}, {__mode = "k"})
function P.PrepareNameIndex(db)
    if not db or type(db.Npc.IdsByName) ~= "function" then return end
    local build = db.Npc.BuildNameIndexAsync
    if type(build) ~= "function" or not C_Timer or not C_Timer.After then return true end
    if not indexState[db] then
        indexState[db] = "loading"
        local worker = coroutine.create(build)
        local function advance()
            local ok = coroutine.resume(worker)
            if not ok then indexState[db] = "failed"
            elseif coroutine.status(worker) == "dead" then indexState[db] = "ready"
            else C_Timer.After(0, advance) end
        end
        C_Timer.After(0, advance)
    end
    return indexState[db] == "ready"
end

function P.RegisterName(db, name)
    if not P.PrepareNameIndex(db) then return end
    reset(db)
    if not P.lookedUpNames then P.lookedUpNames = {} end
    if P.lookedUpNames[name] then return end
    local ok, ids = pcall(db.Npc.IdsByName, name)
    if not ok then return end
    P.lookedUpNames[name] = true
    if type(ids) ~= "table" then return end
    for _, npcID in ipairs(ids) do P.Register(db, npcID, name) end
end

function P.EntryDistance(entry, name)
    return distanceToPoints(entry.mapPoints and entry.mapPoints[name], P.position)
        or P.Distance(name, entry.spawnAreas and entry.spawnAreas[name])
end

function P.Order(entry, force)
    if not entry or entry.fixedOrder or not entry.nameList or (not force and entry.proximityRevision == P.revision) then return end
    local distances, guideOrder, hasDistance = {}, {}, false
    for index, name in ipairs(entry.nameList) do
        guideOrder[name] = index
        distances[name] = P.EntryDistance(entry, name) or math.huge
        if distances[name] < math.huge then hasDistance = true end
    end
    -- A personal list alone is not evidence that the first mob is nearer
    -- than a visible quest unit. Keep finishers together for the reserved slot.
    local mixedQuests = entry.mixedPersonal and entry.mobCount
    if mixedQuests then entry.distanceOrder = hasDistance end
    table.sort(entry.nameList, function(a, b)
        if entry.distanceOrder then
            if a == entry.preferredName then return b ~= entry.preferredName end
            if b == entry.preferredName then return false end
            if distances[a] ~= distances[b] then return distances[a] < distances[b] end
            return guideOrder[a] < guideOrder[b]
        end
        local af = entry.finisherNames and entry.finisherNames[a] == true or false
        local bf = entry.finisherNames and entry.finisherNames[b] == true or false
        if af ~= bf then return not af end
        if mixedQuests then return guideOrder[a] < guideOrder[b] end
        local az = entry.localNames and entry.localNames[a] == true or false
        local bz = entry.localNames and entry.localNames[b] == true or false
        if az ~= bz then return az end
        if distances[a] ~= distances[b] then return distances[a] < distances[b] end
        return a < b
    end)
    if entry.distanceOrder or mixedQuests then entry.name = entry.nameList[1] end
    entry.proximityRevision = P.revision
    entry.proximityKey = table.concat(entry.nameList, "\n")
    if entry.mixedPersonal then
        -- A name changing role can change the macro pages without changing
        -- the ranked names. A saved cursor is only valid for the same layout.
        local roles = {}
        for i, name in ipairs(entry.nameList) do
            roles[i] = entry.hostileOnlyNames[name] and "p" or entry.finisherNames[name] and "f" or "m"
        end
        entry.proximityKey = entry.proximityKey .. "\0" .. (entry.distanceOrder and "d" or "q") .. table.concat(roles)
    end
end
