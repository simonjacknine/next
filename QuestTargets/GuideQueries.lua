local _, NS = ...
local Core, Contract = NS.Core, NS.SourceContract
local Queries = {}
NS.GuideQueries = Queries

-- Only scalar IDs, sanitized names and fresh lists cross this boundary.
local function validRole(role)
    return Core.Readable(role)
        and (role == "objective" or role == "pickup" or role == "turnin")
end

local function namesFor(app, id, role)
    if role == "objective" then
        for _, entry in ipairs(Core.QuestEntriesFor(app, true)) do
            if entry.questID == id then return entry.names end
        end
        return
    end
    for _, quest in ipairs(app.allQuests or {}) do
        if quest.id == id then
            if role == "turnin" then return NS.Database.ResolveTurnIns(quest) end
            return
        end
    end
    if role == "pickup" then return NS.Database.ResolvePickups(id) end
end

function Queries.GetQuestTargets(id, role)
    local targets = {}
    if Contract.Integer(id, 1) and validRole(role) then
        local names = namesFor(NS.app, id, role)
        if names then
            for name in pairs(names) do
                local safe = Core.SafeName(name)
                if safe then targets[#targets+1] = safe end
            end
        end
    end
    return targets
end

local function plainName(raw)
    -- Only literal NPC names, without control characters or emotes.
    -- Reject these before SafeName can strip formatting or control characters.
    if not Core.Readable(raw) or type(raw) ~= "string" or raw:find("[%c,|\\]") then return end
    return Core.SafeName(raw)
end

-- Guard only calls across the addon boundary. Failures never become targets.
local function read(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok and Core.Readable(value) then return value, true end
end

local function at(t, key)
    if type(t) == "table" then return t[key] end
end

local function list(t, key)
    local value = at(t, key)
    if type(value) == "table" then return value end
    return {}
end

-- Guides often use English even on localized clients. Check only NPCs from
-- this quest, matching the raw name before using QuestieDB's localized name.
function Queries.ResolveQuestNPC(qid, name, role)
    if not Core.Readable(qid) or (qid ~= nil and not Contract.Integer(qid, 1))
        or not validRole(role) or not plainName(name) then return end
    local db = NS.Database.Provider()
    if not db then return end
    local function match(id)
        if not Contract.Integer(id, 1) then return end
        local localized = plainName(read(db.Npc.Get, id, "name"))
        if localized and (localized == name or (db.Npc.GetRaw and read(db.Npc.GetRaw, id, "name") == name)) then
            return localized, id
        end
    end
    local function find(ids)
        if type(ids) ~= "table" then return end
        for _, id in ipairs(ids) do
            local localized = match(id)
            if localized then return localized, id end
        end
    end
    if qid then
        if role == "pickup" or role == "turnin" then
            local sources = read(db.Quest.Get, qid, role == "pickup" and "startedBy" or "finishedBy")
            local localized, id = find(at(sources, 1))
            if localized then return localized, id end
        else
            local objectives = read(db.Quest.Get, qid, "objectives") or {}
            for _, row in ipairs(list(objectives, 1)) do
                local localized, id = match(at(row, 1))
                if localized then return localized, id end
            end
            for _, row in ipairs(list(objectives, 5)) do
                local localized, id = find(at(row, 1))
                if localized then return localized, id end
            end
            for _, row in ipairs(list(objectives, 3)) do
                local localized, id = find(read(db.Item.Get, at(row, 1), "npcDrops"))
                if localized then return localized, id end
            end
        end
    end
    if NS.Proximity.PrepareNameIndex(db) then return find(read(db.Npc.IdsByName, name)) end
end
