local _, NS = ...
local Proximity = NS.Proximity
local Engine = {}
NS.TargetEngine = Engine

local function sameRanking(entry, previous)
    if not previous or previous.proximityRevision ~= Proximity.revision
        or previous.searchKey ~= entry.searchKey
        or previous.sourceOrder ~= entry.sourceOrder or previous.preferredName ~= entry.preferredName
        or previous.title ~= entry.title or previous.mobCount ~= entry.mobCount then return false end
    for _, name in ipairs(entry.nameList) do
        if entry.finisherNames[name] ~= previous.finisherNames[name]
            or (entry.personalNames and entry.personalNames[name])
                ~= (previous.personalNames and previous.personalNames[name]) then return false end
        local points, old = entry.mapPoints[name], previous.mapPoints[name]
        if points ~= old then
            if not points or not old or #points ~= #old then return false end
            for index, point in ipairs(points) do
                local prior = old[index]
                if point.continent ~= prior.continent or point.x ~= prior.x or point.y ~= prior.y then
                    return false
                end
            end
        end
    end
    return true
end

-- Track the targets contributed by each source, independently of the order
-- in which a moving player sees them. A friendly guide NPC and a hostile
-- objective with the same name require different targeting rules.
local function masterSearchKey(base, guides, personal)
    if #guides.nameList == 0 and not personal then return base.searchKey end
    local names = {}
    for i, name in ipairs(guides.nameList) do
        names[i] = (guides.finisherNames[name] and "f" or "m") .. name
    end
    table.sort(names)
    return (base.searchKey or "") .. "\0" .. table.concat(names, "\n") .. "\0"
        .. (personal and table.concat(personal, "\n") or "")
end

-- A source emits candidates in tie-break order. Pass the collector arguments
-- through directly so a refresh doesn't allocate an intermediate list per host.
function Engine.Rank(base, previous, title, personalNames, collect, ...)
    local db = NS.Database.Provider()
    local entry = {nameList={}, names={}, finisherNames={}, refs={}, mapPoints={}, distanceOrder=true,
        title=title, questID=0}
    local hasSources = false
    local function add(names, friendly, ids, points, preferred)
        if not names or #names == 0 then return end
        if not db and not hasSources then entry.preferredName = preferred end
        hasSources = true
        for _, name in ipairs(names) do
            if db and ids then
                if ids[name] then Proximity.Register(db, ids[name], name)
                else Proximity.RegisterName(db, name) end
            end
            if not entry.names[name] then
                entry.nameList[#entry.nameList + 1] = name
                entry.names[name] = true
            end
            if friendly and friendly[name] then entry.finisherNames[name] = true end
            if points and points[name] then
                local combined = entry.mapPoints[name] or {}
                for _, point in ipairs(points[name]) do combined[#combined + 1] = point end
                entry.mapPoints[name] = combined
            end
        end
    end
    if collect then collect(add, db, ...) end
    local baseNames = base and base.names
    -- Deduplicate before looking up personal spawns. A second NPC with the
    -- same name must not change the quest's registered IDs, even after toggling.
    local personal
    if base and personalNames then
        for _, name in ipairs(personalNames) do
            if not baseNames[name] and not entry.names[name] then
                personal = personal or {}
                personal[#personal+1] = name
            end
        end
    end
    local hasModules = hasSources or personal
    if base then
        if not hasModules and (not Proximity.position or base.noDistanceRevision == Proximity.revision) then return base end
        entry.searchKey = masterSearchKey(base, entry, personal)
        if personal and not hasSources and (base.mobCount or 0) > 0 then
            -- Without distances use the usual mob / turn-in cursor pair.
            entry.mobCount = base.mobCount + #personal
        end
        add(base.nameList, base.finisherNames)
    end
    if personal then
        -- Only names contributed by My Targets inherit its friendly NPC rule.
        -- Quest and module duplicates keep their own role and spawn data.
        entry.personalNames = {}
        for _, name in ipairs(personal) do entry.personalNames[name] = true end
        entry.mixedPersonal = #entry.nameList > 0
        add(personal, nil, {})
    end
    if #entry.nameList == 0 then return base end
    entry.sourceOrder = table.concat(entry.nameList, "\n")
    if sameRanking(entry, previous) then return previous end
    Proximity.Order(entry)
    if base and not hasModules and not Proximity.EntryDistance(entry, entry.name) then
        base.noDistanceRevision = Proximity.revision
        return base
    end
    return entry
end
