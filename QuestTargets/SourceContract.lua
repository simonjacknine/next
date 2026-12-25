local _, NS = ...
local Core = NS.Core
local Contract = {}
NS.SourceContract = Contract

local function keys(list)
    local result = {}
    for key in list:gmatch("%S+") do result[key] = true end
    return result
end
Contract.Keys = keys
Contract.scopes = keys("quest guide farm rare personal")
local intents = keys("kill interact turnin farm rare route-pull")
local priorities = keys("primary normal secondary")
local states = keys("ready waiting unavailable unsupported degraded error")
local snapshotKeys = keys("status revision candidates")
local candidateKeys = keys("targetName entityKind intent scope npcID questID priorityHint mapID knownSpawns detail explicitFriendly")
local pointKeys = keys("mapID x y")

local function plain(t)
    return Core.Readable(t) and type(t) == "table" and getmetatable(t) == nil
end

-- Reject extra fields, proxies and unreadable values before indexing the data.
function Contract.Fields(t, fields)
    if not plain(t) then return false end
    for key, value in next, t do
        if not Core.Readable(key) or type(key) ~= "string" or not fields[key]
            or not Core.Readable(value) then return false end
    end
    return true
end

function Contract.Integer(value, minimum)
    return Core.Readable(value) and type(value) == "number" and value >= minimum
        and value <= 2147483647 and value % 1 == 0
end

function Contract.Length(t, limit)
    if not plain(t) then return end
    local count, last = 0, 0
    for index, value in next, t do
        if not Contract.Integer(index, 1) or index > limit or not Core.Readable(value) then return end
        count = count + 1
        if index > last then last = index end
    end
    if count == last then return count end
end

function Contract.Text(value, limit)
    return Core.Readable(value) and type(value) == "string" and #value > 0
        and #value <= limit and not value:find("[%c|]")
end

local function name(value)
    if Contract.Text(value, 180) and Core.SafeName(value) == value then return value end
end

local function coordinate(n)
    return Core.Readable(n) and type(n) == "number" and n >= 0 and n <= 1
end

local function point(map, x, y)
    if Contract.Integer(map, 1) and coordinate(x) and coordinate(y) then
        return {mapID=map, x=x, y=y}
    end
end

-- A request is built at the point of an explicit picker action. It cannot be
-- submitted by a source, retained in a snapshot or replayed by the scheduler.
function Contract.Navigation(map, x, y, targetName)
    local request = point(map, x, y)
    if request and name(targetName) then
        request.targetName = targetName
        return request
    end
end

local function candidate(c, scope)
    if not Contract.Fields(c, candidateKeys) or c.scope ~= scope or not name(c.targetName)
        or (c.entityKind ~= "npc" and c.entityKind ~= "mob") or not intents[c.intent]
        or (c.explicitFriendly ~= nil and (scope ~= "guide" or type(c.explicitFriendly) ~= "boolean"))
        or (c.priorityHint ~= nil and not priorities[c.priorityHint])
        or (c.npcID ~= nil and not Contract.Integer(c.npcID, 1))
        or (c.questID ~= nil and not Contract.Integer(c.questID, 1))
        or (c.mapID ~= nil and not Contract.Integer(c.mapID, 1))
        or (c.detail ~= nil and not Contract.Text(c.detail, 180)) then return end
    local spawns
    if c.knownSpawns ~= nil then
        local n = Contract.Length(c.knownSpawns, 8)
        if not n then return end
        spawns = {}
        for i = 1, n do
            local location = c.knownSpawns[i]
            if not Contract.Fields(location, pointKeys) then return end
            spawns[i] = point(location.mapID, location.x, location.y)
            if not spawns[i] then return end
        end
    end
    return {targetName=c.targetName, entityKind=c.entityKind, intent=c.intent, scope=scope,
        npcID=c.npcID, questID=c.questID, priorityHint=c.priorityHint, mapID=c.mapID,
        knownSpawns=spawns, detail=c.detail, explicitFriendly=c.explicitFriendly}
end

function Contract.Snapshot(value, scope)
    if not Contract.Fields(value, snapshotKeys) or not states[value.status] or not Contract.scopes[scope]
        or not Contract.Integer(value.revision, 0) then return end
    local result = {status=value.status, revision=value.revision}
    if value.status ~= "ready" then
        if value.candidates == nil then return result end
        return
    end
    local n = Contract.Length(value.candidates, 64)
    if not n then return end
    result.candidates = {}
    for i = 1, n do
        local copy = candidate(value.candidates[i], scope)
        if not copy then return end
        result.candidates[i] = copy
    end
    return result
end
