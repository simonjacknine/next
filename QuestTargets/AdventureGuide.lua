local _, NS = ...
local Core = NS.Core
local Guide = {}
NS.AdventureGuide = Guide

local subscribedAPI, unsubscribe

function Guide.Available()
    local interface = GetBuildInfo and select(4, GetBuildInfo())
    if type(interface) ~= "number" or interface < 16000 or interface >= 17000 then return end
    local addon = _G.AdventureGuideForever
    local api = addon and addon.API
    if type(api) == "table" and api.version == 1
        and type(api.Status) == "function" and type(api.CurrentStop) == "function" then return api end
end

function Guide.Subscribe(app)
    local api = app.db.masterAllModules ~= false and app.db.adventureGuideIntegration ~= false and Guide.Available()
    if not api then api = nil end
    if api == subscribedAPI then return end
    if unsubscribe then pcall(unsubscribe) end
    subscribedAPI, unsubscribe = api, nil
    if not api or type(api.Subscribe) ~= "function" then return end
    local ok, cancel = pcall(api.Subscribe, function(changes)
        if subscribedAPI == api and app.db.masterAllModules ~= false and app.db.adventureGuideIntegration ~= false
            and (changes.stop or changes.journey or changes.status) then app:Schedule() end
    end)
    if ok and type(cancel) == "function" then unsubscribe = cancel end
end

local function includeIDs(list)
    local ids = {}
    if type(list) == "table" then
        for _, id in ipairs(list) do
            if type(id) == "number" and id > 0 and id % 1 == 0 then ids[id] = true end
        end
    end
    return ids
end

function Guide.Targets(app)
    local api = Guide.Available()
    if not api then return end
    local ok, status = pcall(api.Status)
    if not ok or (status ~= "running" and status ~= "arrived") then return end
    local read, stop = pcall(api.CurrentStop)
    if not read or type(stop) ~= "table" then return end

    local targets, friendly = {}, {}
    local objectives = includeIDs(stop.objectiveQuests)
    if next(objectives) then
        for _, quest in ipairs(Core.QuestEntriesFor(app, true)) do
            if objectives[quest.questID] then
                for name in pairs(quest.names) do targets[name] = true end
            end
        end
    end

    local pickups, turnins = includeIDs(stop.pickupQuests), includeIDs(stop.turninQuests)
    if next(pickups) or next(turnins) then
        local function addNPCs(names)
            for name in pairs(names) do
                if not targets[name] then targets[name], friendly[name] = true, true end
            end
        end
        for _, quest in ipairs(app.allQuests or {}) do
            pickups[quest.id] = nil
            if turnins[quest.id] then addNPCs(NS.Database.ResolveTurnIns(quest)) end
        end
        for id in pairs(pickups) do addNPCs(NS.Database.ResolvePickups(id)) end
    end
    local names = {}
    for name in pairs(targets) do names[#names + 1] = name end
    table.sort(names)
    return names, friendly
end
