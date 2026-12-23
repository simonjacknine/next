local _, NS = ...
local Core, Proximity = NS.Core, NS.Proximity
local PickerModel = {}
NS.PickerModel = PickerModel
local lower = Core.NameKey

local function currentArea()
    local zones = {}
    local function add(name)
        name = Core.Clean(name)
        if name ~= "" then zones[lower(name)] = true end
    end
    for name in pairs(NS.Database.currentZoneNames or {}) do add(name) end
    if GetRealZoneText then add(GetRealZoneText()) end
    if GetZoneText then add(GetZoneText()) end
    local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    if not Core.Readable(mapID) or type(mapID) ~= "number" or mapID <= 0 then return zones end
    if C_Map and C_Map.GetMapInfo then
        local info = C_Map.GetMapInfo(mapID)
        if info then add(info.name) end
    end
    return zones, mapID
end

local function sortIfNeeded(list, before)
    for i = 2, #list do
        if before(list[i], list[i-1]) then
            table.sort(list, before)
            return true
        end
    end
    return false
end

-- Only picker-owned lists are sorted here. The hidden combat page can
-- refresh its order without rebuilding the zone filter on every step.
function PickerModel.Order(quests, rankDistance)
    local distances = {}
    local function nameBefore(a, b)
        if distances[a] ~= distances[b] then return distances[a] < distances[b] end
        return a < b
    end
    local changed = false
    for _, quest in ipairs(quests) do
        for _, name in ipairs(quest.nameList) do
            if not distances[name] then
                distances[name] = rankDistance and Proximity.Distance(name, quest.spawnAreas[name]) or math.huge
            end
        end
        if sortIfNeeded(quest.nameList, nameBefore) then
            quest.name = quest.nameList[1]
            changed = true
        end
    end
    return sortIfNeeded(quests, function(a, b)
        if distances[a.name] ~= distances[b.name] then return distances[a.name] < distances[b.name] end
        if a.title ~= b.title then return a.title < b.title end
        return a.questID < b.questID
    end) or changed
end

-- The picker always reads the entire quest log. The advanced tracker can pass
-- its watched quest scope. Neither view changes the shared entries used by macros.
function PickerModel.Quests(app, includeOtherAreas, trackerScope)
    local all = not trackerScope
    local source = Core.QuestEntriesFor(app, all)
    local questZones = {}
    for _, quest in ipairs((all and app.allQuests or app.quests) or {}) do
        local zone = Core.Clean(quest.zone)
        if zone ~= "" then questZones[quest.id] = lower(zone) end
    end
    local zones, mapID = currentArea()
    local position = Proximity.position
    local rankDistance = position and (not mapID or mapID == position.mapID)
        and app.resolutionProvider == Proximity.provider
    local locality, result = {}, {}
    for _, quest in ipairs(source) do
        local names, nameList, spawnAreas = {}, {}, {}
        local questZone = questZones[quest.questID]
        local function add(name, outside)
            if names[name] then return end
            if not includeOtherAreas then
                if locality[name] == nil then
                    local match = Proximity.SpawnLocality(app.resolutionProvider, name, mapID, zones)
                    locality[name] = match == nil and "unknown" or match
                end
                local areas = locality[name]
                if areas == false then return end
                if areas == "unknown" then
                    -- A missing quest header or map still permits name selection.
                    if outside or (questZone and next(zones) and not zones[questZone]) then return end
                else
                    spawnAreas[name] = areas
                end
            end
            names[name] = true
            nameList[#nameList + 1] = name
        end
        for _, name in ipairs(quest.nameList) do add(name, false) end
        for _, name in ipairs(quest.outsideZoneNameList or {}) do add(name, true) end
        if #nameList > 0 then
            local entry = {questID=quest.questID, title=quest.title, refs=quest.refs,
                names=names, nameList=nameList, name=nameList[1], done=quest.done, total=quest.total,
                distanceOrder=true, spawnAreas=spawnAreas}
            result[#result + 1] = entry
        end
    end
    PickerModel.Order(result, rankDistance)
    return result
end
