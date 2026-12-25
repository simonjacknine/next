local _, NS = ...
local Sources = {}
NS.TargetSources = Sources

-- Private to this addon. Registration order is the stable tie-break order.
-- Providers read the current host on demand. Never cache an unavailable addon.
local ordered, byID, hosts = {}, {}, {}
local subscribers, warmers, readers = {}, {}, {}
local trackers = {}
Sources.trackers = {}

-- The native engine can also run without any guide adapters.
function Sources.GuideWithoutDatabase() return false end
function Sources.DatabaseHint() end

function Sources.Register(id, source)
    if byID[id] or (source.binding and Sources.boundSource) then return false end
    byID[id] = source
    ordered[#ordered + 1] = source
    -- Index capabilities once. Host availability and settings are checked on each use.
    if source.subscribe then subscribers[#subscribers + 1] = source.subscribe end
    if source.warm then warmers[#warmers + 1] = source end
    if source.read then readers[#readers + 1] = source end
    if source.binding then Sources.boundSource = source end
    if source.host then hosts[source.host] = true end
    if source.alias then hosts[source.alias] = true end
    return true
end

function Sources.Get(id)
    return byID[id]
end

function Sources.Watches(name)
    return hosts[name] == true
end

local function enabled(source, app)
    return not source.setting or app.db[source.setting] ~= false
end

function Sources.Available(id)
    local source = byID[id]
    return not not (source and source.available and source.available())
end

function Sources.RegisterTracker(host, adapter, setting, alias)
    if not adapter or hosts[host] then return false end
    trackers[#trackers + 1] = adapter
    Sources.trackers[host] = {adapter=adapter, setting=setting}
    hosts[host] = true
    if alias then hosts[alias] = true end
    return true
end

function Sources.SyncTrackers(app, idle)
    for _, tracker in ipairs(trackers) do tracker.Sync(app, idle) end
    NS.ConnectOverlays.Sync(app)
end

function Sources.SuspendTrackers()
    NS.ConnectOverlays.Suspend()
    for _, tracker in ipairs(trackers) do
        if tracker.Suspend then tracker.Suspend() end
    end
end

function Sources.UpdateFocusMarks(app)
    for _, tracker in ipairs(trackers) do tracker.UpdateFocusMarks(app) end
    NS.ConnectOverlays.Focus(app)
end

function Sources.Problem(id, app)
    local source = byID[id]
    if source and source.problem then return source.problem(app) end
end

function Sources.MasterModules(app)
    local names = {}
    if app.db.masterAllModules == false then return names end
    for _, source in ipairs(ordered) do
        if enabled(source, app) then
            local name
            if source.module then name = source.module(app)
            elseif source.label and source.available() then name = source.label end
            if name then names[#names + 1] = name end
        end
    end
    if Sources.AppendModules then Sources.AppendModules(names) end
    return names
end

local function warmNames(app)
    for i = 1, #warmers do
        local source = warmers[i]
        if enabled(source, app) and source.warm(app) then return true end
    end
end

-- Sync prepares the name index before reading. Clicks only read the current host.
-- The dedicated binding stays usable even in quests-only master mode.
function Sources.BoundTargets(app, base, prepare)
    if prepare then
        for i = 1, #subscribers do subscribers[i](app) end
    end
    local source = Sources.boundSource
    local host = source and enabled(source, app) and source.available()
    if prepare and (host or warmNames(app)) then
        NS.Proximity.PrepareNameIndex(NS.Database.Provider())
    end
    if host then return source.snapshot(host, base) end
end

function Sources.Collect(add, db, app, base, bound, rareEntry)
    local settings = app.db
    if base and settings.masterAllModules == false then return end
    if bound then add(bound.names, bound.friendly, {}) end
    if not base then return end
    for i = 1, #readers do
        local source = readers[i]
        local setting = source.setting
        if not setting or settings[setting] ~= false then
            local names, friendly, ids, points, preferred = source.read(app, base, db, rareEntry)
            if names then add(names, friendly, ids, points, preferred) end
        end
    end
    if Sources.CollectExternal then Sources.CollectExternal(add) end
end
