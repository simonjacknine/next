local _, NS = ...
local Core, Contract = NS.Core, NS.SourceContract
local Resources, Rare, Farm = {}, {}, {}
NS.ConnectResources, NS.RareScanner, NS.ItemTree = Resources, Rare, Farm

local scanner, dragon, farm = "rare:rarescanner", "rare:silverdragon", "farm:itemtree"
local slots = {}
local function plain(t)
    return Core.Readable(t) and type(t) == "table" and getmetatable(t) == nil
end

-- Farm metadata is private to the explicit import. It is never projected
-- into generic source snapshots or persisted by reference.
local rowKeys = Contract.Keys("name ids zones points")
local positionKeys = Contract.Keys("map x y zone")
local importKeys = Contract.Keys("status revision candidates imports")
local function checkedSet(input, ids)
    if not plain(input) then return end
    local output, count = {}, 0
    for key, value in next, input do
        count = count + 1
        if count > 64 or not Core.Readable(value) or value ~= true then return end
        if ids then
            if not Contract.Integer(key,1) then return end
            output[key] = true
        else
            if not Contract.Text(key,180) then return end
            output[Core.NameKey(key)] = true
        end
    end
    return output
end

local function coordinate(n)
    return type(n) == "number" and n >= 0 and n <= 1
end

function Resources.ValidateImport(value)
    if not Contract.Fields(value,importKeys) then return end
    if value.status ~= "ready" then return value end
    local count = Contract.Length(value.imports,256)
    if not count or Contract.Length(value.candidates,0) ~= 0 then return end
    local rows, seen, points = {}, {}, 0
    for i = 1, count do
        local src = value.imports[i]
        if not Contract.Fields(src,rowKeys) or not Contract.Text(src.name,180)
            or Core.SafeName(src.name) ~= src.name then return end
        local key = Core.NameKey(src.name)
        if seen[key] then return end
        seen[key] = true
        local row = {name=src.name, ids=checkedSet(src.ids,true), zones=checkedSet(src.zones)}
        if not row.ids or not row.zones then return end
        if src.points ~= nil then
            local size = Contract.Length(src.points,256)
            if not size or points + size > 4096 then return end
            points = points + size
            row.points = {}
            for j=1,size do
                local point = src.points[j]
                if not Contract.Fields(point,positionKeys) or not Contract.Integer(point.map,1)
                    or not coordinate(point.x) or not coordinate(point.y)
                    or (point.zone ~= nil and not Contract.Text(point.zone,180)) then return end
                row.points[j] = {map=point.map,x=point.x,y=point.y,zone=point.zone and Core.NameKey(point.zone)}
            end
        end
        rows[i] = row
    end
    return {status="ready",revision=value.revision,candidates={}}, rows
end

function Farm.Available() return NS.PilotAvailable(farm) end
function Farm.Enabled(app)
    return app.db.itemTreeIntegration ~= false and slots[farm] ~= nil
end

function Farm.SyncImport(app)
    local slot = slots[farm]
    if not slot or not Farm.Enabled(app) then return end
    local entry = Farm.SearchEntry(app)
    if slot.lastEntry ~= entry then
        NS.SourceRegistry.ObserveFarm(slot.handle,entry)
        slot.lastEntry = entry
    end
    if slot.hooks.SyncImport then
        local ok = pcall(slot.hooks.SyncImport)
        slot.failed = not ok
    end
end

function Farm.AdapterProblem()
    return slots[farm] and slots[farm].failed
end

function Farm.Import(app)
    if InCombatLockdown() or not Farm.Enabled(app) then return end
    local slot = slots[farm]
    local rows = NS.SourceRegistry.ReadResource(slot.handle,true)
    if not rows or #rows == 0 then print(NS.L("itemTreeEmpty")); return end
    if slots[farm] ~= slot or InCombatLockdown() then return end
    app.db.itemTreeTargets = rows
    Farm.Sync(app,true)
    print(NS.L("itemTreeTargetsImported"):format(#rows))
    NS.TargetActions.Sync(app)
    return true
end

local function copyMarks(value)
    if not plain(value) or not Contract.Text(value.locale,8) or not plain(value.names)
        or (value.maps ~= nil and not plain(value.maps)) then return end
    local copy = {locale=value.locale,names={},maps={}}
    local count = 0
    for id, name in next, value.names do
        count = count + 1
        if count > 1024 or not Contract.Integer(id,1) or not Core.Readable(name)
            or (name ~= true and not Core.SafeName(name)) then return end
        copy.names[id] = name
        local map = value.maps and value.maps[id]
        if Contract.Integer(map,1) then copy.maps[id] = map end
    end
    return copy
end

local provider, version = nil, 0
local function providerRevision()
    local current = NS.app.resolutionProvider
    if current ~= provider then provider, version = current, version + 1 end
    return version
end

-- Retain QuestieDB's existing spawn cache. A deferred batch may outlive the
-- initial rare read, but cannot outlive this activation or enter combat.
local function queryPoints(slot,id,map)
    if not Contract.Integer(id,1) or not Contract.Integer(map,1) then return end
    if slot.budget == 0 then return nil,"pending" end
    if not slot.budget then
        slot.budget = 8
        C_Timer.After(0,function() slot.budget = nil end)
    end
    slot.budget = slot.budget - 1
    local points, why = NS.Proximity.NpcMapPoints(NS.app.resolutionProvider,id,map,true)
    if not points then return nil,why end
    for _, point in ipairs(points) do point.areaID = nil end
    return points
end

local function zoneMode() return NS.app.db.rareScannerZone == true end
local queued
local function refreshActions()
    if queued then return end
    queued = true
    C_Timer.After(0,function()
        queued = nil
        local app = NS.app
        if not app.loggedIn or InCombatLockdown() or not NS.UI.master then return end
        Farm.Sync(app)
        NS.TargetActions.Sync(app,Rare.SyncMark(app))
    end)
end

function Resources.Open(key,id,handle,hooks)
    if slots[key] or not NS.SourceRegistry.OwnsResource(handle,id,key) then return end
    local slot = {handle=handle,hooks=hooks}
    slots[key] = slot
    refreshActions()
    if key == farm then
        return {Import=function() return Farm.Import(NS.app) end, ImportLabel=function() return NS.L("itemTreeImport") end}
    end
    if key == dragon then return {ZoneMode=zoneMode} end
    return {
        ZoneMode=zoneMode, ProviderRevision=providerRevision,
        NpcMapPoints=function(npc,map) return queryPoints(slot,npc,map) end,
        GetMarks=function() return copyMarks(NS.app.db.rareScannerMarks) end,
        SaveMarks=function(value)
            local safe = copyMarks(value)
            if safe then NS.app.db.rareScannerMarks = safe; return true end
        end,
        Hover=function(pulse) NS.RareHover.Show(hooks,pulse==true) end,
    }
end

function Resources.Close(handle)
    for key,slot in pairs(slots) do
        if slot.handle == handle then
            slots[key] = nil
            if key == scanner then NS.RareHover.Clear() end
            refreshActions()
            return
        end
    end
end

function Rare.MarkingAvailable()
    return NS.PilotAvailable(scanner) or NS.PilotAvailable(dragon)
end

function Rare.EnabledProvider(app)
    if app.db.rareScannerIntegration == false or type(RegisterStateDriver) ~= "function" then return end
    if slots[scanner] then return "RareScanner" end
    if slots[dragon] then return "SilverDragon" end
end

function Rare.ZoneAvailable()
    return Rare.MarkingAvailable() and C_Map and type(C_Map.GetBestMapForUnit) == "function"
end

function Rare.AdapterProblem()
    for _,key in ipairs({scanner,dragon}) do
        local status = NS.PluginStatus(key)
        if status and (status.state=="ERROR" or status.state=="QUARANTINED") then
            return status.title .. " " .. status.state
        end
    end
end

function Rare.Prepare()
    if not slots[scanner] then NS.RareHover.Clear() end
end

local function append(entry,slot,seen,sampled)
    if not slot then return end
    local candidates, points = NS.SourceRegistry.ReadResource(slot.handle,false,sampled)
    for i,c in ipairs(candidates or {}) do
        local key = Core.NameKey(c.targetName)
        local name = seen[key]
        if not name then
            name = c.targetName
            seen[key], entry.names[name] = name, true
            entry.nameList[#entry.nameList+1] = name
        end
        for _,point in ipairs(points and points[i] or {}) do
            if point then
                local list = entry.mapPoints[name] or {}
                list[#list+1] = point
                entry.mapPoints[name] = list
            end
        end
    end
end

-- One set of bindings, one macro and one proximity sort even with both
-- sources enabled. Keep membership local so a failed source drops its hints.
function Rare.SearchEntry(app,sampled)
    if InCombatLockdown() or not Rare.EnabledProvider(app) then return end
    local entry = {nameList={}, names={}, refs={}, mapPoints={}}
    local seen = {}
    append(entry,slots[scanner],seen,sampled)
    append(entry,slots[dragon],seen,sampled)
    if #entry.nameList == 0 then return end
    table.sort(entry.nameList)
    entry.name = entry.nameList[1]
    entry.scope = zoneMode() and "rare:zone" or "rare:marks"
    return entry
end
