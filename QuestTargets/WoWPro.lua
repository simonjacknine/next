local _, NS = ...
local Core = NS.Core
local Guide = {}
NS.WoWPro = Guide

-- WoW-Pro v2026.12.10.A exposes step tables, not a stable target API.
function Guide.Available()
    local addon = _G.WoWPro
    if NS.Gamepad.Forever() and type(addon) == "table" and type(addon.ActiveStepIndex) == "function"
        and type(addon.target) == "table" and type(addon.action) == "table" then return addon end
end

local actions = {A=true, T=true, K=true, C=true, l=true}
local function plainName(raw)
    -- WoW-Pro also accepts macro text, escaped newlines and "name,emote".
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

-- Keep only a fixed operation name from the latest guide read. A successful
-- nil is normal when no step is active or a quest has not been skipped.
local problem
local function readGuide(operation, fn, ...)
    local value, ok = read(fn, ...)
    if not ok then problem = operation end
    return value
end

function Guide.AdapterProblem(app)
    if problem and app.db and app.db.masterAllModules ~= false
        and app.db.wowProIntegration ~= false and Guide.Available() then return problem end
end

local function at(t, key)
    if type(t) == "table" then return t[key] end
end

local function list(t, key)
    local value = at(t, key)
    if type(value) == "table" then return value end
    return {}
end

local lastTargets, lastGuide
local function activeStep(addon)
    if addon.GuideLoaded ~= true then return end
    if addon.IsEnabled and not readGuide("IsEnabled", addon.IsEnabled, addon) then return end
    if addon.Leveling and not readGuide("Leveling.IsEnabled", at(addon.Leveling, "IsEnabled"), addon.Leveling) then return end
    local config, character = _G.WoWProDB, _G.WoWProCharDB
    local id = at(at(config, "char"), "currentguide")
    if type(id) ~= "string" or id == "" then return end
    local guide = at(addon.Guides, id)
    local state = at(at(character, "Guide"), id)
    if at(guide, "guidetype") ~= "Leveling" or type(at(state, "completion")) ~= "table" then return end
    -- The parser replaces the tag tables on guide load. During a switch the
    -- saved guide ID can already point at the next guide while the rows lag.
    if addon.target == lastTargets and id ~= lastGuide then return end
    lastTargets, lastGuide = addon.target, id
    local i = readGuide("ActiveStepIndex", addon.ActiveStepIndex)
    if i == nil then return end
    if not NS.TrackerOverlay.Number(i) or i < 1 or i % 1 ~= 0 then
        problem = "ActiveStepIndex"
        return
    end
    if at(addon.sticky, i) or state.completion[i] or at(state.skipped, i) then return end
    local action = addon.action[i]
    if not actions[action] then return end
    local name = plainName(addon.target[i])
    if not name then return end
    local qid = at(addon.QID, i)
    if qid and character.skippedQIDs and addon.QIDsInTable then
        local skipped = readGuide("QIDsInTable", addon.QIDsInTable, addon, qid, character.skippedQIDs)
        if problem or skipped then return end
    end
    return name, action, tonumber(qid)
end

-- Guides often use English even on localized clients. Check only NPCs from
-- this quest, matching the raw name before using QuestieDB's localized name.
local function resolve(db, name, action, qid)
    local function match(id)
        if type(id) ~= "number" or id <= 0 or id % 1 ~= 0 then return end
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
    if qid and qid > 0 then
        if action == "A" or action == "T" then
            local sources = read(db.Quest.Get, qid, action == "A" and "startedBy" or "finishedBy")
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

function Guide.Target(db)
    problem = nil
    if not db then return end
    local addon = Guide.Available()
    if not addon then return end
    local name, action, qid = activeStep(addon)
    if not name then return end
    local localized, id = resolve(db, name, action, qid)
    if localized then return localized, action == "A" or action == "T", id end
end
