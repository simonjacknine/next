local _, NS = ...
local Integration = {}
NS.RareScanner = Integration

local hooked = setmetatable({}, {__mode = "k"})
local installed, button, activePin, activePOI
local feedback
local PULSE_DURATION, PULSE_ALPHA = 0.42, 0.62
local markHooked, pinHooked
local observedMarks = {}
local zoneCache
local spawnCache, spawnCacheExpires = {}, 0
local questPoints = {}
local areaProvider
local SPAWN_BATCH_SIZE = 8

local RETRY_DELAY, CATALOG_REFRESH = 3, 15
local zoneFailure, markedProblem, markedBatch
local spawnRetries = {}

local function ignoreMenuItem() end

local function nativeMap(mapID)
    return type(mapID) == "number" and mapID > 0 and mapID < 100000
end

-- SetInside arrived with the area-based overlay in Forever 1.60.1.24.
-- Its Explorer draws contours synchronously, even on a hidden map.
local function areaOverlays()
    return type(RSOverlayMixin) == "table" and type(RSOverlayMixin.SetInside) == "function"
end

local function cachedSpawns(mapID)
    local now = GetTime()
    if now >= spawnCacheExpires then
        spawnCache, spawnRetries, questPoints, spawnCacheExpires = {}, {}, {}, now + 60
    end
    return spawnCache[mapID]
end

-- RareScanner's private Explorer handler draws the icons before touching its
-- loot collection. Stop at that boundary, before GetItemGroups can create a
-- default group. Only this local token is a successful early exit.
local iconsComplete = {}
local function stopBeforeLoot() error(iconsComplete, 0) end

local function readIconSpawns(npcID, mapID)
    local selectRare = RSExplorerRareList and RSExplorerRareList.OnElementSelectionChanged
    if type(selectRare) ~= "function" or type(C_Map and C_Map.GetMapArtID) ~= "function" then
        return nil, "Explorer unavailable"
    end
    local ok, art = pcall(C_Map.GetMapArtID, mapID)
    if not ok then return nil, "GetMapArtID" end
    if type(art) ~= "number" or not (art > 0) then return nil, "pending" end

    local points, failure, selected = {}, nil, false
    local function unitSize() return 1 end
    local map = {mapID=mapID, mapArtID=art, GetWidth=unitSize, GetHeight=unitSize}
    local icon = {
        Texture={SetTexture=ignoreMenuItem, SetVertexColor=ignoreMenuItem, SetDrawLayer=ignoreMenuItem},
        Show=ignoreMenuItem, GetParent=function() return map end,
        SetPoint=function(_, _, _, _, x, y)
            if type(x) ~= "number" or type(y) ~= "number" or x < 0 or x > 1 or y > 0 or y < -1 then
                failure = "Explorer SetPoint"
                return
            end
            if x == 0 and y == 0 then return end
            local point = NS.Proximity.MapPoint(map.mapID, x, -y)
            if point then points[#points+1] = point else failure = failure or "pending" end
        end,
    }
    local pool = {ReleaseAll=ignoreMenuItem, Acquire=function() return icon end}
    map.overlayIconsPool, map.iconsPool = pool, pool
    local detail = {SetAllPoints=ignoreMenuItem, SetMapAndLayer=ignoreMenuItem, Show=ignoreMenuItem}
    map.detailLayerPool = {ReleaseAll=ignoreMenuItem, Acquire=function() return detail end}
    local info = {Map=map, Name={SetText=ignoreMenuItem},
        AchievementIcon={Show=ignoreMenuItem, Hide=ignoreMenuItem}}
    local host = {RareInfo=info, lootItemsPool={ReleaseAll=stopBeforeLoot}}
    local row = {Selected={Show=function() selected = true end}}
    local explorer = {mapID=mapID, GetParent=function() return host end,
        scrollView={FindFrame=function() return row end}}
    local success, result = pcall(selectRare, explorer, {isNpc=true, entityID=npcID, name=""}, true)
    if not success and result ~= iconsComplete then return nil, "Explorer" end
    if failure then return nil, failure end
    if not nativeMap(map.mapID) or type(map.mapArtID) ~= "number" or not (map.mapArtID > 0) then
        return nil, "pending"
    end
    -- The supported handler selects the row even when the NPC has no map data.
    if not selected and #points == 0 then return nil, "Explorer shape" end
    return points
end

local function rareMapPoint(mapID, x, y)
    x, y = tonumber(x), tonumber(y)
    if not x or not y or (x == 0 and y == 0) then return end
    if x > 1 then x = x / 10000 end
    if y > 1 then y = y / 10000 end
    if not nativeMap(mapID) then return end
    return NS.Proximity.MapPoint(mapID, x, y)
end

-- Session data is independent of RareScanner's active marks. Keep only copied
-- coordinates, never a pooled pin, a POI, or a reference to the source array.
-- Ordinary map browsing must not evict the more precise spawn lists.
local pinLocations = {history={}, cursor=1, limit=1024}
local overlayLocations = {history={}, cursor=1, limit=512}
local OVERLAY_LIMIT = 512

local function invalidateLocation(id, mapID)
    if spawnCache[mapID] then spawnCache[mapID][id] = nil end
    if spawnRetries[mapID] then spawnRetries[mapID][id] = nil end
    if zoneCache and zoneCache.catalogue.maps[mapID] then zoneCache.dirty = true end
end

local function areaLocation(id, mapID)
    local overlays = overlayLocations[mapID]
    if overlays and overlays[id] and overlays[id].spots then return overlays[id] end
    local pins = pinLocations[mapID]
    return pins and pins[id]
end

local function rememberLocation(store, id, mapID)
    if store[mapID] and store[mapID][id] then return store[mapID][id] end
    local old = store.history[store.cursor]
    if old then
        local map = store[old.mapID]
        map[old.id] = nil
        if not next(map) then store[old.mapID] = nil end
        invalidateLocation(old.id, old.mapID)
    end
    local location = {id=id, mapID=mapID}
    store.history[store.cursor] = location
    store.cursor = store.cursor % store.limit + 1
    if not store[mapID] then store[mapID] = {} end
    store[mapID][id] = location
    return location
end

local function validID(id)
    return NS.TrackerOverlay.Number(id) and id > 0 and id % 1 == 0
end

local function rememberPin(poi)
    -- GetNpcPOI substitutes a last sighting for the database pin on discovery.
    if type(poi) ~= "table" or poi.isNpc ~= true or poi.custom or poi.worldmap
        or poi.isDiscovered or poi.foundTime or not validID(poi.entityID)
        or not validID(poi.mapID) or not nativeMap(poi.mapID) then return end
    local x, y = poi.x, poi.y
    local number = NS.TrackerOverlay.Number
    if not number(x) or not number(y) or x < 0 or y < 0 or x > 1 or y > 1
        or (x == 0 and y == 0) then return end
    local location = areaLocation(poi.entityID, poi.mapID)
    if location and (location.spots or (location.x == x and location.y == y)) then return end
    location = location or rememberLocation(pinLocations, poi.entityID, poi.mapID)
    location.x, location.y, location.pin = x, y, nil
    invalidateLocation(poi.entityID, poi.mapID)
end

-- Both RSEntityPinMixin and RSGroupPinMixin delegate to RSPinMixin.
-- Guide pins have no data provider. A group's display centre isn't a spawn.
local function observePin(_, poi, dataProvider)
    if not dataProvider or type(poi) ~= "table" or not NS.app or not NS.app.db
        or NS.app.db.rareScannerIntegration == false then return end
    if poi.isGroup and type(poi.POIs) == "table" then
        for _, child in pairs(poi.POIs) do rememberPin(child) end
    else
        rememberPin(poi)
    end
end

-- RareScanner can reuse an array and change its contents in place. Compare
-- against our snapshot before allocating or decoding the same spots again.
local function sameOverlay(previous, overlay)
    if not previous then return false end
    local count = 0
    for index, spot in pairs(overlay) do
        if previous[index] ~= spot then return false end
        count = count + 1
    end
    return count == #previous
end

local function rememberOverlay(poi, overlay)
    local current = areaLocation(poi.entityID, poi.mapID)
    if current and sameOverlay(current.spots, overlay) then return end
    local spots, count = {}, 0
    for index, spot in pairs(overlay) do
        count = count + 1
        if count > OVERLAY_LIMIT then return rememberPin(poi) end
        if type(index) == "number" and type(spot) == "string" and #spot == 9
            and spot ~= "0000-0000" and spot:match("^%d%d%d%d%-%d%d%d%d$") then
            spots[#spots+1] = spot
        end
    end
    if #spots == 0 then return rememberPin(poi) end
    local location = rememberLocation(overlayLocations, poi.entityID, poi.mapID)
    location.spots, location.points = spots, nil
    invalidateLocation(poi.entityID, poi.mapID)
end

-- Project only during normal out-of-combat batches. A complete overlay takes
-- precedence. A single map icon can only supplement the QuestieDB spawn set.
local function readAreaSpawns(npcID, mapID, location)
    if location and location.spots then
        local points, seen = {}, {}
        for _, spot in ipairs(location.spots) do
            if not seen[spot] then
                local x, y = tonumber(spot:sub(1, 4)), tonumber(spot:sub(6))
                local point = NS.Proximity.MapPoint(mapID, x / 10000, y / 10000)
                if not point then return nil, "pending" end
                points[#points+1], seen[spot] = point, true
            end
        end
        location.points = points
        return points
    end
    -- A new pin changes the combined result, not the existing projection of
    -- QuestieDB. Both expire together on provider change or normal cache expiry.
    local map = questPoints[mapID]
    local points = map and map[npcID]
    if not points and areaProvider then
        local reason
        points, reason = NS.Proximity.NpcMapPoints(areaProvider, npcID, mapID)
        if reason then return nil, reason end
        if points then
            if not map then map = {}; questPoints[mapID] = map end
            map[npcID] = points
        end
    end
    if not location then return points end
    local pin = location.pin or NS.Proximity.MapPoint(mapID, location.x, location.y)
    if not pin then return nil, "pending" end
    location.pin = pin
    if not points or #points == 0 then return {pin} end
    local combined = {}
    for i, point in ipairs(points) do
        if point.continent == pin.continent and point.x == pin.x and point.y == pin.y then return points end
        combined[i] = point
    end
    combined[#combined+1] = pin
    return combined
end

local function spawnPoints(npcID, mapID, batch)
    if not nativeMap(mapID) then return end
    local area = areaOverlays()
    local location = area and areaLocation(npcID, mapID)
    if location and location.points then return location.points end
    if area and not location and not areaProvider then return end
    local cached = cachedSpawns(mapID)
    if cached and cached[npcID] then return cached[npcID] end
    local retries = spawnRetries[mapID]
    local previous = retries and retries[npcID]
    if previous and GetTime() < previous.retryAt then return nil, previous.reason end
    -- Only cold spawn reads consume the marked-list budget. Rebuilding
    -- from the current overlays must still reach the next uncached NPC.
    if batch then
        if batch.remaining == 0 then
            batch.deferred = true
            return nil, "pending"
        end
        batch.remaining = batch.remaining - 1
    end

    local points, reason
    if area then
        points, reason = readAreaSpawns(npcID, mapID, location)
    else
        points, reason = readIconSpawns(npcID, mapID)
    end
    if not points then
        -- A missing optional QuestieDB record can wait for the next catalogue.
        local failure = {retryAt=GetTime()+(reason and RETRY_DELAY or CATALOG_REFRESH), reason=reason}
        if not retries then retries = {}; spawnRetries[mapID] = retries end
        retries[npcID] = failure
        return nil, reason
    end
    if retries then retries[npcID] = nil end
    if not cached then cached = {}; spawnCache[mapID] = cached end
    cached[npcID] = points
    return points
end

local function addPoint(entry, name, point)
    if not point then return end
    local list = entry.mapPoints[name]
    if not list then list = {}; entry.mapPoints[name] = list end
    list[#list+1] = point
end

-- A typical rare has one immutable array. Copy only when different IDs or
-- maps contribute to the same localized name, keeping the cache untouched.
local function mergeSpawns(entry, name, points)
    if not points or #points == 0 then return end
    local previous = entry.mapPoints[name]
    if not previous then entry.mapPoints[name] = points; return end
    local combined = {}
    for i, point in ipairs(previous) do combined[i] = point end
    for _, point in ipairs(points) do combined[#combined+1] = point end
    entry.mapPoints[name] = combined
end

local function addSpawnPoints(entry, name, id, mapID, batch)
    local points, reason = spawnPoints(id, mapID, batch)
    if reason and reason ~= "pending" then markedProblem = reason end
    mergeSpawns(entry, name, points)
end

local function sightingPoint(found)
    if type(found) == "table" then return rareMapPoint(found.mapID, found.coordX, found.coordY) end
end

local function isForever()
    local interface = GetBuildInfo and select(4, GetBuildInfo())
    return type(interface) == "number" and interface >= 16000 and interface < 17000
end

local function scannerDB()
    if not LibStub then return end
    local ace = LibStub("AceAddon-3.0", true)
    local addon = ace and ace:GetAddon("RareScanner", true)
    return addon and addon.db
end

local function rareScannerAvailable()
    return RSOverlayMixin ~= nil and type(RSOverlayMixin.OnAcquired) == "function"
        and type(RegisterStateDriver) == "function" and scannerDB() ~= nil
end

local function silverDragon()
    local addon = _G.SilverDragon
    if type(addon) == "table" and addon.db and type(RegisterStateDriver) == "function"
        and type(addon.NameForMob) == "function" and type(addon.GetData) == "function"
        and type(addon.GetXY) == "function" and type(addon.GetModule) == "function"
        and type(addon.IterateRelevantMobs) == "function" and type(addon.ShouldIgnoreMob) == "function" then
        return addon
    end
end

local function provider()
    if rareScannerAvailable() then return "RareScanner" end
    if silverDragon() then return "SilverDragon" end
end

function Integration.MarkingAvailable()
    return provider() ~= nil
end

function Integration.EnabledProvider(app)
    if app.db.rareScannerIntegration ~= false then return provider() end
end

function Integration.ZoneAvailable()
    local source = provider()
    if source == "SilverDragon" then
        return C_Map ~= nil and type(C_Map.GetBestMapForUnit) == "function"
    end
    return source == "RareScanner" and C_Map and type(C_Map.GetBestMapForUnit) == "function"
        and RSWorldMapButtonMixin and type(RSWorldMapButtonMixin.SetupMenu) == "function"
        and DropdownButtonMixin and type(DropdownButtonMixin.SetupMenu) == "function"
end

local silverZoneCache
local function addSilverDragonMob(entry, addon, id, zone, onlyZone)
    if addon:ShouldIgnoreMob(id, zone) or (onlyZone and addon.IsMobInPhase
        and not addon:IsMobInPhase(id, zone)) then return end
    local name = NS.Core.SafeName(addon:NameForMob(id))
    if not name or (UNKNOWN and name == UNKNOWN) or (UNKNOWNOBJECT and name == UNKNOWNOBJECT) then return end
    if not entry.names[name] then
        entry.names[name] = true
        entry.nameList[#entry.nameList + 1] = name
    end
    local data = addon:GetData(id)
    for mapID, coords in pairs(data and data.locations or {}) do
        if not onlyZone or mapID == zone then
            for _, coord in ipairs(coords) do
                if not addon.CoordGateMet or addon:CoordGateMet(data, mapID, coord) then
                    local x, y = addon:GetXY(coord)
                    if x ~= 0 or y ~= 0 then addPoint(entry, name, NS.Proximity.MapPoint(mapID, x, y)) end
                end
            end
        end
    end
end

local function silverDragonEntry(zoneSearch)
    local addon = silverDragon()
    if not addon then return end
    local zone = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local entry = {nameList={}, names={}, refs={}, mapPoints={}}
    if zoneSearch then
        if not zone then return end
        local now = GetTime()
        if silverZoneCache and silverZoneCache.addon == addon and silverZoneCache.zone == zone
            and now < silverZoneCache.expires then return silverZoneCache.entry end
        entry.scope = "SilverDragon:zone:" .. zone
        for id in addon:IterateRelevantMobs(zone, true) do addSilverDragonMob(entry, addon, id, zone, true) end
        table.sort(entry.nameList)
        entry.name = entry.nameList[1]
        entry = entry.name and entry or nil
        -- The catalogue can change as the provider learns names or applies filters.
        silverZoneCache = {addon=addon, zone=zone, expires=now + 10, entry=entry}
        return entry
    end

    silverZoneCache = nil
    local overlay = addon:GetModule("Overlay", true)
    local id = overlay and overlay.focus_id
    if type(id) ~= "number" or type(overlay.IsFocused) ~= "function" or not overlay:IsFocused(id, false) then return end
    entry.scope = "SilverDragon:focus:" .. id
    addSilverDragonMob(entry, addon, id, zone, false)
    entry.name = entry.nameList[1]
    if entry.name then return entry end
end

local function observeMark(_, x, y, _, _, blue, source, groupPin)
    -- Older pins pass (x, y, r, g, b, source, groupPin). The area layout
    -- replaces the first two arguments with one list of encoded coordinates.
    local overlay
    if areaOverlays() then
        if type(x) ~= "table" or (NS.app and NS.app.db and NS.app.db.rareScannerIntegration == false) then return end
        overlay, source, groupPin = x, blue, source
    end
    -- Grouped map pins pass the POI directly. Older overlay mixins omit the group flag.
    if type(source) ~= "table" then return end
    local poi = groupPin and source or source.POI or source
    if type(poi) ~= "table" or type(poi.entityID) ~= "number" then return end
    if overlay and not validID(poi.entityID) then return end
    local db = scannerDB()
    local overlays = db and db.char and db.char.overlayActive
    local id = poi.entityID
    local record = overlays and overlays[id]
    if not record then return end
    local mark = observedMarks[id]
    if overlay and mark and mark.npc and not poi.isNpc and mark.mapID == poi.mapID then
        -- A recycled mark can now refer to a chest or event with the same ID.
        local location = areaLocation(id, mark.mapID)
        if location and location.spots then
            location.spots, location.points = nil, nil
            invalidateLocation(id, mark.mapID)
        end
    end
    if not mark or mark.record ~= record then
        mark = {record = record, points = {}}
        observedMarks[id] = mark
    end
    mark.npc = poi.isNpc == true
    mark.name = mark.npc and (NS.Core.SafeName(poi.name) or mark.name) or nil
    if mark.npc and (not overlay or validID(poi.mapID)) and nativeMap(poi.mapID) then
        mark.mapID = poi.mapID
        if overlay then
            if not poi.custom then rememberOverlay(poi, overlay) end
            return
        end
        local point = rareMapPoint(mark.mapID, x, y)
        if point then mark.points[point.mapID .. ":" .. point.x .. ":" .. point.y] = point end
    end
end

local function pruneObservedMarks(active)
    for id, mark in pairs(observedMarks) do
        if not active or active[id] ~= mark.record then
            observedMarks[id] = nil
        end
    end
end

local function observeOverlays()
    if markHooked and (pinHooked or not areaOverlays()) then return end
    if provider() ~= "RareScanner" then return end
    if not markHooked then
        hooksecurefunc(RSOverlayMixin, "OnAcquired", observeMark)
        markHooked = true
    end
    if areaOverlays() and type(RSPinMixin) == "table" and type(RSPinMixin.OnAcquired) == "function" then
        hooksecurefunc(RSPinMixin, "OnAcquired", observePin)
        pinHooked = true
    end
end

local function playerMap()
    return C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
end

local function markedEntry(app)
    local db = scannerDB()
    local overlays = db and db.char and db.char.overlayActive
    local global = db and db.global
    if not global then return end
    local locale = GetLocale()
    local saved = app.db.rareScannerMarks
    if type(saved) ~= "table" or saved.locale ~= locale or type(saved.names) ~= "table" then
        saved = {locale=locale, names={}, maps={}}
        app.db.rareScannerMarks = saved
    end
    if type(saved.maps) ~= "table" then saved.maps = {} end
    local cachedNames = global.rare_names and global.rare_names[locale]
    local entry = {nameList = {}, names = {}, refs = {}, mapPoints = {}}
    local mapID = playerMap()
    local zone = app.db.rareScannerZone
    if markedBatch and (markedBatch.mapID ~= mapID or markedBatch.zone ~= zone) then markedBatch = nil end
    local batch = markedBatch or {remaining=SPAWN_BATCH_SIZE, mapID=mapID, zone=zone}
    for id in pairs(saved.names) do
        if not overlays or not overlays[id] then saved.names[id], saved.maps[id] = nil, nil end
    end
    pruneObservedMarks(overlays)
    for id, overlay in pairs(overlays or {}) do
        if type(id) == "number" and type(overlay) == "table" then
            local seen = observedMarks[id]
            if seen then
                saved.names[id] = seen.npc and (seen.name or saved.names[id] or true) or nil
                saved.maps[id] = seen.npc and (seen.mapID or saved.maps[id]) or nil
            end
            local found = global.rares_found and global.rares_found[id]
            local knownRare = saved.names[id] or found
            if knownRare and (not seen or seen.npc) then
                local candidate = NS.Core.SafeName(cachedNames and cachedNames[id])
                    or NS.Core.SafeName(saved.names[id])
                if candidate then
                    if not entry.names[candidate] then
                        entry.names[candidate] = true
                        entry.nameList[#entry.nameList + 1] = candidate
                    end
                    local knownMap = saved.maps[id] or (type(found) == "table" and found.mapID)
                    if seen and next(seen.points) then
                        local icons = {}
                        for _, point in pairs(seen.points) do icons[#icons+1] = point end
                        mergeSpawns(entry, candidate, icons)
                    end
                    addSpawnPoints(entry, candidate, id, mapID, batch)
                    if knownMap ~= mapID then addSpawnPoints(entry, candidate, id, knownMap, batch) end
                    if not entry.mapPoints[candidate] then addPoint(entry, candidate, sightingPoint(found)) end
                end
            end
        end
    end
    if batch.deferred and not markedBatch then
        -- Share one continuation across the Master, rare button and poll.
        -- Re-read live marks so an unmarked or recycled overlay is never queued.
        markedBatch = batch
        C_Timer.After(0, function()
            if markedBatch ~= batch then return end
            markedBatch = nil
            if InCombatLockdown() or app.db.rareScannerZone ~= zone
                or Integration.EnabledProvider(app) ~= "RareScanner"
                or scannerDB() ~= db or playerMap() ~= mapID then return end
            markedEntry(app)
        end)
    end
    table.sort(entry.nameList)
    entry.name = entry.nameList[1]
    if entry.name then return entry end
end

-- WoW instance map IDs to RareScanner's synthetic dungeon maps.
-- Some wings share an instance map ID and have separate RareScanner entries.
local dungeonMaps = {
    [33] = {100003}, -- Shadowfang Keep
    [36] = {100001}, -- Deadmines
    [43] = {100002}, -- Wailing Caverns
    [47] = {100004}, -- Razorfen Kraul
    [90] = {100006}, -- Gnomeregan
    [109] = {100005, 100022}, -- Temple of Atal'Hakkar / Sunken Temple
    [189] = {100007, 100033, 100034, 100035}, -- Scarlet Monastery
    [209] = {100010}, -- Zul'Farrak
    [229] = {100009, 100012}, -- Blackrock Spire
    [230] = {100008}, -- Blackrock Depths
    [329] = {100011, 100036}, -- Stratholme
    [349] = {100015}, -- Maraudon
    [429] = {100013, 100014, 100032}, -- Dire Maul
    [2970] = {100027}, -- The Drowned City
    [2974] = {100030, 100042}, -- Blackmaw Hold
    [2999] = {100023}, -- Ruins of Lordaeron
    [3039] = {100028}, -- Krol'dok Stronghold
}

local ignoredMenu = {
    SetEnabled = ignoreMenuItem, SetResponder = ignoreMenuItem, SetScrollMode = ignoreMenuItem,
    CreateDivider = ignoreMenuItem, SetTag = ignoreMenuItem, SetOnEnter = ignoreMenuItem,
}
function ignoredMenu:CreateButton() return ignoredMenu end
ignoredMenu.CreateCheckbox = ignoredMenu.CreateButton
-- RareScanner attaches hover handlers to the returned title description.
ignoredMenu.CreateTitle = ignoredMenu.CreateButton

local function addZoneSpawns(entry, name, points)
    if not points or #points == 0 then return end
    if entry.fallbackPoints[name] then
        entry.mapPoints[name] = nil
        entry.fallbackPoints[name] = nil
    end
    mergeSpawns(entry, name, points)
    entry.proximityRevision = nil
end

local menuComplete = {}
local function menuLabel(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("|T.-|t", ""):gsub("|A.-|a", ""):match("^%s*(.-)%s*$"))
end

-- Private compatibility adapter. Match RareScanner's own translated identifiers,
-- never root order. Do not initialize the map button or run menu callbacks.
local function readZoneRares(mapID)
    local map = {GetMapID = function() return mapID end}
    local dropdown = {GetParent = function() return map end, IsShown = function() return false end}
    if not pcall(RSWorldMapButtonMixin.SetupMenu, dropdown)
        or type(dropdown.menuGenerator) ~= "function" then return nil, "SetupMenu" end

    local available, ace = pcall(LibStub, "AceLocale-3.0", true)
    local labels
    if available and ace and type(ace.GetLocale) == "function" then
        local ok, locale = pcall(ace.GetLocale, ace, "RareScanner", true)
        if ok and type(locale) == "table" then labels = locale end
    end
    -- AceLocale caches missing keys on normal indexing. Read only existing keys.
    local function localeKey(key) return labels and rawget(labels, key) end
    local npcLabel = localeKey("MAP_MENU_RARE_NPCS") or "NPCs"
    local filterLabel = localeKey("MAP_MENU_FILTER_NPCS") or "Filter NPCs"
    local rows, found, filtered, hasRows, unresolved = {}
    local showTitle, showCheckbox, filterTitle, malformed
    local filter = setmetatable({}, {__index = ignoredMenu})
    function filter:CreateCheckbox(text)
        local label = menuLabel(text)
        local rawName, id = label:match("^(.-)%s+%((%d+)%)$")
        -- Unresolved NPC names are displayed as just the numeric ID.
        hasRows = true
        if not id then
            if label:match("^%d+$") then unresolved = true else malformed = true end
            return ignoredMenu
        end
        local name = NS.Core.SafeName(rawName)
        if name then rows[#rows+1] = {id=tonumber(id), name=name, mapID=mapID} end
        return ignoredMenu
    end
    local npcs = setmetatable({}, {__index = ignoredMenu})
    function npcs:CreateTitle(text)
        if text and text == localeKey("MAP_MENU_SHOW") then showTitle = true end
        if text and text == localeKey("MAP_MENU_FILTER") then filterTitle = true end
        return ignoredMenu
    end
    function npcs:CreateCheckbox(text)
        if text and text == localeKey("MAP_MENU_SHOW_RARE_NPCS") then showCheckbox = true end
        return ignoredMenu
    end
    local other = setmetatable({}, {__index = ignoredMenu})
    function other:CreateCheckbox()
        -- Route buttons have no child filters. A renamed or relocated NPC
        -- filter must not masquerade as an empty map.
        malformed = true
        return ignoredMenu
    end
    function npcs:CreateButton(text)
        if text == filterLabel or (not labels and text == "Filter") then
            if filtered then malformed = true end
            filtered = true
            return filter
        end
        return other
    end
    local root = setmetatable({}, {__index = ignoredMenu})
    function root:CreateButton(text)
        local title = menuLabel(text)
        -- Do not request unrelated container, event or map catalogues.
        if found and title == localeKey("MAP_MENU_CONTAINERS") then error(menuComplete, 0) end
        if title == npcLabel then
            if found then malformed = true end
            found = true
            return npcs
        end
        return ignoredMenu
    end
    local ok, result = pcall(dropdown.menuGenerator, dropdown, root)
    if not ok and result ~= menuComplete then return nil, "menuGenerator" end
    -- Empty maps have the NPC visibility controls but no filter section.
    local empty = showTitle and showCheckbox and not filterTitle
    if not found or malformed or not (filtered or empty) or (filterTitle and not hasRows) then
        return nil, "NPC menu"
    end
    if #rows == 0 then
        if unresolved then return nil, "pending" end
        -- RareScanner looks up native catalogues by map art. A missing art ID
        -- can look exactly like an empty zone. Synthetic dungeon IDs use art 0.
        if nativeMap(mapID) and type(C_Map.GetMapArtID) == "function" then
            local ready, art = pcall(C_Map.GetMapArtID, mapID)
            if not ready then return nil, "GetMapArtID" end
            if type(art) ~= "number" or not (art > 0) then return nil, "pending" end
        end
    end
    return rows, unresolved and "pending" or nil
end

local function addZoneRare(entry, row)
    local name, id, mapID = row.name, row.id, row.mapID
    if not entry.names[name] then
        entry.names[name] = true
        entry.nameList[#entry.nameList + 1] = name
    end
    local area = areaOverlays()
    local location = area and areaLocation(id, mapID)
    if nativeMap(mapID) and (not area or areaProvider or location) then
        local cached = cachedSpawns(mapID)
        local points = (location and location.points) or (cached and cached[id])
        if points then
            addZoneSpawns(entry, name, points)
        else
            local pending = entry.pendingSpawns
            pending[#pending + 1] = row
        end
    end
    if not entry.mapPoints[name] then
        local found = entry.sightings[id]
        if area and nativeMap(mapID) and type(found) == "table" and found.mapID ~= mapID then return end
        local point = sightingPoint(found)
        if point then
            addPoint(entry, name, point)
            entry.fallbackPoints[name] = true
        end
    end
end

local function collectZoneRares(mapID, instanceID)
    local catalogue = {rows={}, maps={}, scope=instanceID and ("dungeon:" .. instanceID) or mapID}
    local seen, failure = {}
    local function read(id)
        if failure or not id or seen[id] then return end
        seen[id] = true
        local rows, reason = readZoneRares(id)
        if reason == "pending" then
            -- A native floor may have no art while the synthetic dungeon
            -- catalogue is already usable. Retry just as for unresolved names.
            catalogue.unresolved = true
            if not rows then return end
        elseif not rows then
            failure = reason
            return
        end
        catalogue.maps[id] = true
        for _, row in ipairs(rows) do catalogue.rows[#catalogue.rows+1] = row end
    end
    local mapInfo = instanceID and mapID and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
    local dungeonType = Enum and Enum.UIMapType and Enum.UIMapType.Dungeon
    -- In an instance, some clients may report the outdoor zone at the entrance.
    if not mapInfo or not dungeonType or mapInfo.mapType >= dungeonType then
        read(mapID)
        if instanceID and mapID and C_Map.GetMapGroupID and C_Map.GetMapGroupMembersInfo then
            local groupID = C_Map.GetMapGroupID(mapID)
            if groupID and groupID > 0 then
                for _, member in ipairs(C_Map.GetMapGroupMembersInfo(groupID) or {}) do read(member.mapID) end
            end
        end
    end
    if not NS.Core.IsRetail() then
        for _, id in ipairs(instanceID and dungeonMaps[instanceID] or {}) do read(id) end
    end
    if failure then return nil, failure end
    if catalogue.unresolved and #catalogue.rows == 0 then return nil, "pending" end
    return catalogue
end

local function zoneEntry(catalogue)
    local db = scannerDB()
    local sightings = db and db.global and db.global.rares_found
    local entry = {nameList={}, names={}, refs={}, mapPoints={}, sightings=sightings or {},
        fallbackPoints={}, pendingSpawns={}, scope=catalogue.scope}
    for _, row in ipairs(catalogue.rows) do addZoneRare(entry, row) end
    entry.sightings = nil
    table.sort(entry.nameList)
    entry.name = entry.nameList[1]
    return entry
end

local function zoneLocation()
    local mapID = C_Map.GetBestMapForUnit("player")
    local instanceID
    if GetInstanceInfo then
        local _, kind, _, _, _, _, _, id = GetInstanceInfo()
        if kind == "party" and type(id) == "number" and id > 0 then instanceID = id end
    end
    return mapID, instanceID
end

local function loadZoneSpawnBatch(app, cache)
    local entry = cache.entry
    local pending = entry.pendingSpawns
    if not pending or cache.scheduled or InCombatLockdown()
        or (cache.retryAt and GetTime() < cache.retryAt) then return end
    if cache.cursor == 1 then cache.spawnProblem = nil end
    local last = math.min(cache.cursor + SPAWN_BATCH_SIZE - 1, #pending)
    for i = cache.cursor, last do
        local row = pending[i]
        local points, reason = spawnPoints(row.id, row.mapID)
        if points then
            addZoneSpawns(entry, row.name, points)
        elseif reason then
            if reason ~= "pending" then cache.spawnProblem = reason end
            cache.retry = cache.retry or {}
            cache.retry[#cache.retry+1] = row
        end
    end
    cache.cursor = last + 1
    if cache.cursor > #pending then
        -- Resume on the next out-of-combat poll or click after the cooldown.
        entry.pendingSpawns, cache.retry, cache.cursor = cache.retry, nil, 1
        if entry.pendingSpawns then
            cache.retryAt = GetTime() + RETRY_DELAY
        else
            entry.fallbackPoints = nil
        end
        return
    end
    cache.scheduled = true
    C_Timer.After(0, function()
        cache.scheduled = false
        if zoneCache ~= cache or cache.dirty or InCombatLockdown() or app.db.rareScannerZone ~= true
            or app.db.rareScannerIntegration == false or not rareScannerAvailable() or not Integration.ZoneAvailable() then return end
        local mapID, instanceID = zoneLocation()
        if mapID == cache.mapID and instanceID == cache.instanceID then loadZoneSpawnBatch(app, cache) end
    end)
end

local function searchEntry(app)
    if InCombatLockdown() then return end
    markedProblem = nil
    local source = provider()
    if source ~= "RareScanner" then
        markedBatch = nil
        zoneCache, zoneFailure = nil, nil
        if source == "SilverDragon" then
            return silverDragonEntry(app.db.rareScannerZone == true and Integration.ZoneAvailable())
        end
        return
    end
    silverZoneCache = nil
    if areaOverlays() and areaProvider ~= app.resolutionProvider then
        areaProvider, zoneCache, spawnCacheExpires = app.resolutionProvider, nil, 0
    end
    if app.db.rareScannerZone ~= true or not Integration.ZoneAvailable() then
        zoneCache, zoneFailure = nil, nil
        if app.db.rareScannerZone == true then zoneFailure = {reason="SetupMenu unavailable"} end
        return markedEntry(app)
    end
    if areaOverlays() and next(observedMarks) then
        local db = scannerDB()
        pruneObservedMarks(db and db.char and db.char.overlayActive)
    end
    local mapID, instanceID = zoneLocation()
    if not mapID and not instanceID then
        zoneCache, zoneFailure = nil, nil
        return markedEntry(app)
    end
    local now = GetTime()
    if zoneFailure and zoneFailure.mapID == mapID and zoneFailure.instanceID == instanceID
        and now < zoneFailure.retryAt then return markedEntry(app) end
    zoneFailure = nil
    local refresh = not zoneCache or zoneCache.mapID ~= mapID or zoneCache.instanceID ~= instanceID
        or now >= zoneCache.refreshAt
    if refresh or zoneCache.dirty then
        -- Coalesce every pin from one map redraw. Keep the menu refresh deadline
        -- and detach the old queue so a pending timer cannot append stale points.
        local catalogue, reason, refreshAt
        if refresh then
            catalogue, reason = collectZoneRares(mapID, instanceID)
        else
            catalogue, refreshAt = zoneCache.catalogue, zoneCache.refreshAt
        end
        if not catalogue then
            zoneCache = nil
            zoneFailure = {mapID=mapID, instanceID=instanceID, retryAt=now+RETRY_DELAY, reason=reason}
            return markedEntry(app)
        end
        zoneCache = {
            mapID = mapID, instanceID = instanceID, catalogue = catalogue,
            refreshAt = refreshAt or now + (catalogue.unresolved and RETRY_DELAY or CATALOG_REFRESH),
            entry = zoneEntry(catalogue), cursor = 1,
        }
    end
    markedBatch = nil
    loadZoneSpawnBatch(app, zoneCache)
    local entry = zoneCache.entry
    if entry.name then return entry end
end

function Integration.AdapterProblem(app)
    if Integration.EnabledProvider(app) ~= "RareScanner" then return end
    if zoneFailure and zoneFailure.reason ~= "pending" then return zoneFailure.reason end
    return zoneCache and zoneCache.spawnProblem or markedProblem
end

function Integration.SearchEntry(app)
    if Integration.EnabledProvider(app) then
        return searchEntry(app)
    end
end

local function prepareMarkMacro(target, entry, clicked, db)
    if InCombatLockdown() then return end
    local settings = NS.Core.TargetFeedbackSettings(db, "rare")
    local macro, nextIndex
    local proximity, core = NS.Proximity, NS.Core
    if entry then
        entry.distanceOrder = true
        proximity.Order(entry, clicked)
        entry.retryClosest = proximity.EntryDistance(entry, entry.name) ~= nil
    end
    local keepTarget = clicked and entry and core.ValidCurrentTarget(entry, true)
    local visible = clicked and entry and not keepTarget and core.NextUnit(entry, {})
    if visible then
        local name = core.SafeName(UnitName(visible))
        if name then
            local candidate = {name=name, nameList={name}, names={[name]=true}, refs={}}
            macro = core.ClickMacro(candidate, {}, settings, nil, nil, true)
            if macro and #entry.nameList == 1 then
                local clearDead = "\n/cleartarget [dead]"
                if #macro + #clearDead <= core.MACRO_BYTES then macro = macro .. clearDead
                else macro = core.Macro(name, settings) end
            end
            target.markIndex = nil
        end
    end
    -- The closest readable candidate takes precedence over a fallback page.
    if keepTarget then
        local feedback = NS.Core.MarkerMacro(settings, true)
        macro = feedback ~= "" and feedback or nil
    elseif not macro and entry and #entry.nameList > 1 then
        if target.markKey ~= entry.proximityKey or target.markScope ~= entry.scope
            or (target.markIndex and proximity.MovedFrom(target.markPosition)) then
            target.markIndex = nil
        end
        target.markKey, target.markScope = entry.proximityKey, entry.scope
        macro, nextIndex = NS.Core.EntryMacro(entry, settings, target.markIndex)
        if clicked then
            if not target.markIndex then target.markPosition = proximity.position end
            target.markIndex = nextIndex
        end
    elseif not macro then
        target.markKey, target.markScope, target.markIndex, target.markPosition = nil, nil, nil, nil
        if entry then
            macro = (settings.autoMark or settings.autoPing) and NS.Core.Macro(entry.name, settings)
                or "/targetexact " .. entry.name .. "\n/cleartarget [dead]"
        end
    end
    if target:GetAttribute("macrotext1") ~= macro then target:SetAttribute("macrotext1", macro) end
    target.markedNames = entry and entry.nameList or nil
    local active = entry ~= nil
    local alpha = target.inBar and (active and 1 or 0.5) or 0
    if target:GetAlpha() ~= alpha then target:SetAlpha(alpha) end
    if target.markActive ~= active then
        target.markActive = active
        for _, texture in ipairs({target:GetNormalTexture(), target:GetPushedTexture()}) do
            if active then texture:SetVertexColor(0.77, 0.52, 1)
            else texture:SetVertexColor(0.65, 0.65, 0.65) end
        end
    end
end

local function createMarkButton(app)
    local target = CreateFrame("Button", "QuestTargetsRareScannerMark", UIParent, "SecureActionButtonTemplate,SecureHandlerStateTemplate")
    target:RegisterForClicks("AnyUp")
    target:SetAttribute("useOnKeyDown", false)
    target:SetAttribute("type1", "macro")
    target:SetSize(1, 1)
    target:SetPoint("CENTER", NS.UI.master, "CENTER")
    -- Keep its place on the bar and block the action from clicks and bindings during combat.
    target:SetAttribute("_onstate-qtcombat", [[
        if newstate == "combat" then self:SetAttribute("type1", nil)
        else self:SetAttribute("type1", "macro") end
    ]])
    RegisterStateDriver(target, "qtcombat", "[combat] combat; ready")
    NS.UI.StyleTargetButton(target, 0.77, 0.52, 1)
    target:SetScript("PreClick", function(self, mouseButton, down)
        if mouseButton == "LeftButton" and not down and not InCombatLockdown() then
            NS.Proximity.Sample()
            prepareMarkMacro(self, Integration.SearchEntry(app), true, app.db)
            NS.MasterMacro.QueueSync(app, true)
        end
    end)
    target:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        local silver = provider() == "SilverDragon"
        GameTooltip:SetText(NS.L(silver and "silverDragonButton" or "rareScannerButton"))
        GameTooltip:AddLine(NS.L("rareScannerBindingTip"), 1, 1, 1, true)
        local zone = app.db.rareScannerZone == true and Integration.ZoneAvailable()
        if zone then GameTooltip:AddLine(NS.L("rareScannerZone"), 0.82, 0.82, 0.82, true) end
        for _, name in ipairs(self.markedNames or {}) do GameTooltip:AddLine(name, 1, 1, 1, true) end
        if not self.markedNames then
            local empty = zone and "rareScannerNoZoneRares" or (silver and "silverDragonNoFocus" or "rareScannerNoMarks")
            GameTooltip:AddLine(NS.L(empty), 1, 0.82, 0, true)
        end
        GameTooltip:Show()
    end)
    target:SetScript("OnLeave", function() GameTooltip:Hide() end)
    Integration.markButton = target
    return target
end

local rareMacro = {}
local rareMacroName, rareMacroIcon = "Next! Rares", "INV_Misc_Skull_01"
local rareGuard = "/stopmacro [combat]\n"
local rareCallback = "\n/nxt r "

function Integration.SyncMacro(app, entry, enabled)
    if NS.MasterMacro.EditorOpen() then return end
    if not NS.MasterMacro.Available() then return end
    local core = NS.Core
    local key = entry and table.concat(entry.nameList, "\n") or ""
    if key ~= rareMacro.key then rareMacro.key, rareMacro.start = key, nil end
    local keep = entry and core.ValidCurrentTarget(entry, true) and "/stopmacro [exists,nodead]\n" or ""
    local commands, nextIndex = core.EntryMacro(entry, core.TargetFeedbackSettings(app.db, "rare"),
        rareMacro.start, nil, core.MACRO_BYTES - #rareGuard - #keep - #rareCallback - 4)
    local macro = commands and rareGuard .. keep .. commands
    local generation = (rareMacro.generation or 0) % 9999 + 1
    if rareMacro.commands == macro and rareMacro.nextIndex == nextIndex then
        generation = rareMacro.generation or generation
    end
    local text = macro and macro .. rareCallback .. generation or "/stopmacro"
    if #text > core.MACRO_BYTES then text, macro, nextIndex = "/stopmacro", nil, nil end
    if not NS.MasterMacro.SyncModule(app, rareMacroName, rareMacroIcon, "rareMacroBody", text, enabled) then
        rareMacro.body = nil
        return
    end
    rareMacro.commands, rareMacro.body, rareMacro.generation = macro, text, generation
    rareMacro.entry, rareMacro.nextIndex = entry, nextIndex
end

function Integration.CompleteMacro(app, generation)
    if InCombatLockdown() or generation ~= rareMacro.generation or not rareMacro.commands then return end
    local attempted = rareMacro.body
    C_Timer.After(0, function()
        if InCombatLockdown() or attempted ~= rareMacro.body then return end
        if not NS.Core.ValidCurrentTarget(rareMacro.entry, true) then rareMacro.start = rareMacro.nextIndex end
        local entry = Integration.SearchEntry(app)
        Integration.SyncMacro(app, entry, Integration.EnabledProvider(app) ~= nil)
    end)
end

local function canCreateRareMacro(app)
    return Integration.EnabledProvider(app) ~= nil
end

NS.MasterMacro.RegisterResetMacro(rareMacroName, canCreateRareMacro, function(app)
    rareMacro.start, rareMacro.body, rareMacro.commands = nil, nil, nil
    return NS.MasterMacro.SyncModule(app, rareMacroName, rareMacroIcon, "rareMacroBody", "/stopmacro",
        canCreateRareMacro(app), true)
end)

function Integration.SyncMark(app)
    if InCombatLockdown() or not NS.UI.master then return false end
    observeOverlays()
    local enabled = Integration.EnabledProvider(app) ~= nil
    local target = Integration.markButton
    local created = not target and enabled
    if created then target = createMarkButton(app) end
    if not target then Integration.SyncMacro(app, nil, false); return false end
    if not enabled then zoneCache, silverZoneCache, zoneFailure, markedProblem = nil, nil, nil, nil end
    local entry = enabled and searchEntry(app) or nil
    Integration.SyncMacro(app, entry, enabled)
    local inBar = enabled and app.db.rareScannerButton ~= false and NS.UI.TargetBarEnabled(app)
    local layoutChanged = target.inBar ~= inBar
    target.inBar = inBar
    prepareMarkMacro(target, entry, false, app.db)
    if layoutChanged then target:EnableMouse(inBar) end
    if target:IsShown() ~= enabled then target:SetShown(enabled) end
    if created or layoutChanged then NS.UI.LayoutTargetButtons(app) end
    return entry or false
end

local function createFeedback()
    feedback = CreateFrame("Frame", nil, UIParent)
    Integration.feedback = feedback
    feedback:SetFrameStrata("TOOLTIP")
    feedback:EnableMouse(false)
    local ring = feedback:CreateTexture(nil, "ARTWORK")
    ring:SetAllPoints()
    ring:SetTexture("Interface\\AddOns\\QuestTargets\\Textures\\RarePulse")
    ring:SetVertexColor(0.55, 0.88, 0.86)
    feedback:Hide()
    feedback:SetScript("OnUpdate", function(self, delta)
        self.age = self.age + delta
        local progress = self.age / PULSE_DURATION
        if progress >= 1 then
            self:Hide()
            return
        end
        local size = self.startSize * (1 + progress * 0.95)
        self:SetSize(size, size)
        self:SetAlpha(PULSE_ALPHA * (1 - progress))
    end)
end

local function plainLeftClick(mouseButton)
    return mouseButton == "LeftButton" and not InCombatLockdown()
        and not IsShiftKeyDown() and not IsControlKeyDown() and not IsAltKeyDown()
end

local function pulseAt(frame)
    local x, y = frame:GetCenter()
    if not x or not y then return end
    local scale = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local size = math.max(frame:GetWidth(), frame:GetHeight()) * scale
    feedback:ClearAllPoints()
    feedback:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x * scale, y * scale)
    feedback.startSize = size * 1.2
    feedback.age = 0
    feedback:SetSize(feedback.startSize, feedback.startSize)
    feedback:SetAlpha(PULSE_ALPHA)
    feedback:Show()
end

local function clicked(self, mouseButton, down)
    if not down and plainLeftClick(mouseButton) and self:GetAttribute("macrotext1") then
        pulseAt(self)
    end
end

local function nameFor(pin)
    local poi = pin and pin.POI
    if type(poi) ~= "table" or not poi.isNpc or poi.worldmap then return end
    return NS.Core.SafeName(poi.name)
end

local function hide()
    if InCombatLockdown() or not button then return end
    button:Hide()
    button:SetAttribute("macrotext1", nil)
    activePin, activePOI = nil, nil
end

local function position(pin)
    if InCombatLockdown() then return false end
    local x, y = pin:GetCenter()
    if not x or not y then return false end
    local scale = pin:GetEffectiveScale() / UIParent:GetEffectiveScale()
    button:ClearAllPoints()
    -- No parent or anchor dependency on a pooled RareScanner frame: making
    -- those frames protected would prevent RareScanner recycling them in combat.
    button:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x * scale, y * scale)
    button:SetSize(pin:GetWidth() * scale, pin:GetHeight() * scale)
    button:SetFrameStrata(pin:GetFrameStrata())
    button:SetFrameLevel(pin:GetFrameLevel() + 5)
    return true
end

local function show(pin)
    if InCombatLockdown() then return end
    local name = nameFor(pin)
    if not name or not pin:IsVisible() then hide(); return end
    if not position(pin) then hide(); return end
    activePin, activePOI = pin, pin.POI
    button:SetAttribute("macrotext1", "/targetexact " .. name)
    button:Show()
end

local function attach(pin)
    if not pin or hooked[pin] or not RSMinimapPinMixin
        or pin.OnEnter ~= RSMinimapPinMixin.OnEnter or pin:GetParent() ~= Minimap then return end
    hooked[pin] = true
    pin:HookScript("OnEnter", show)
end

local function minimapClicked(_, mouseButton)
    if not plainLeftClick(mouseButton) then return end
    -- The native Minimap can receive the click if the hover button did not
    -- acquire mouse focus. Check visible RareScanner pins on this input path.
    local hovered
    for pin in pairs(hooked) do
        if pin:IsVisible() and pin:IsMouseOver() and nameFor(pin)
            and (not hovered or pin:GetFrameLevel() > hovered:GetFrameLevel()) then
            hovered = pin
        end
    end
    if hovered then
        pulseAt(hovered)
        show(hovered)
    end
end

function Integration.Initialize()
    if installed or InCombatLockdown() then return end
    if not isForever() or not LibStub or not RSMinimapPinMixin or not RegisterStateDriver then return end
    local pins = LibStub("HereBeDragons-Pins-2.0", true)
    if not pins or type(pins.AddMinimapIconMap) ~= "function" then return end

    local gate = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
    RegisterStateDriver(gate, "visibility", "[combat] hide; show")
    button = CreateFrame("Button", "QuestTargetsRareScannerTarget", gate, "SecureActionButtonTemplate")
    Integration.button = button
    button:Hide()
    button:RegisterForClicks("LeftButtonUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type1", "macro")
    createFeedback()
    button:SetScript("PostClick", clicked)
    for _, modifier in ipairs({"shift-", "ctrl-", "alt-", "ctrl-shift-", "alt-shift-", "alt-ctrl-", "alt-ctrl-shift-"}) do
        button:SetAttribute(modifier .. "type1", "")
    end
    button:SetScript("OnEnter", function()
        if InCombatLockdown() or not activePin then return end
        -- Preserve RareScanner's own tooltip (including deferred name resolution).
        local enter = activePin:GetScript("OnEnter")
        if enter then enter(activePin) end
    end)
    button:SetScript("OnLeave", function()
        if InCombatLockdown() then return end
        local leave = activePin and activePin:GetScript("OnLeave")
        if leave then leave(activePin) end
        hide()
    end)
    local elapsed = 0
    button:SetScript("OnUpdate", function(_, delta)
        if InCombatLockdown() then return end
        elapsed = elapsed + delta
        if elapsed < 0.05 then return end
        elapsed = 0
        if not activePin or not activePin:IsVisible() or activePin.POI ~= activePOI
            or not nameFor(activePin) then hide(); return end
        -- Pins move with the player. Refresh the hit area and any resolved name.
        show(activePin)
    end)
    hooksecurefunc(pins, "AddMinimapIconMap", function(_, _, pin) attach(pin) end)
    for _, pin in ipairs({Minimap:GetChildren()}) do attach(pin) end
    Minimap:HookScript("OnMouseUp", minimapClicked)
    installed = true
end

if NS.engineBlocked then return end
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then hide() end
    observeOverlays()
    Integration.Initialize()
end)
observeOverlays()
