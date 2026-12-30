local _, NS = ...
local Contract, Core = NS.SourceContract, NS.Core
local Registry = {}
NS.SourceRegistry = Registry

-- Only this module owns the mapping. A handle has no readable identity fields.
local handles, ids, logical, ordered = {}, {}, {}, {}
local listeners, removed = {}, {}
local generation, revision = 0, 0
local running, dispatching = false, nil
local descriptorFields = Contract.Keys("apiMajor minApiMinor logicalSourceId scope capabilities GetSnapshot IsAvailable")
local actionFields = Contract.Keys("id scope slot")
local uiFields = Contract.Keys("id slot label")
local events = Contract.Keys("SOURCE_CHANGED SOURCE_REMOVED CONTRIBUTIONS_CHANGED")
local reserved = Contract.Keys([[
    guide:restedxp guide:polestar guide:followthearrow guide:guidelime guide:adventureguide
    guide:adventureguideforever guide:wowpro guide:openxp rare:rarescanner rare:silverdragon
    farm:itemtree personal:mytargets quest:native focus:native tracker:questie tracker:ellesmere
    tracker:flareui tracker:onemorequest tracker:daylightui tracker:queston navigation:shortestpathforever
]])

function Registry.Reserved(logicalID, ownerID)
    if ownerID and NS.pilotOwners and NS.pilotOwners[logicalID] == ownerID then return false end
    return reserved[logicalID] == true
end

local function identifier(value)
    return Contract.Text(value, 96) and value:match("^[a-z][a-z0-9._%-]*$")
end

-- Only validated, bounded data is passed to copy, never the source or its handle.
local function copy(t)
    local result = {}
    for key, value in pairs(t) do
        if type(value) == "table" then result[key] = copy(value) else result[key] = value end
    end
    return result
end

local function owner(handle)
    if Core.Readable(handle) and type(handle) == "table" then return handles[handle] end
end

local function schedule()
    Registry.pending = true
    if NS.app.loggedIn and not running and not InCombatLockdown() then
        NS.app:Schedule(false, true)
    end
end

local function mark(source, reason, requested)
    if not source.pending then source.ticket = revision end
    source.pending, source.reason = true, reason
    if requested then source.requested = requested end
    revision = revision + 1
    schedule()
end

local function summary(source)
    return {sourceId=source.id, logicalSourceId=source.logical, generation=source.generation,
        scope=source.scope, revision=source.revision, status=source.pending and "waiting" or source.status,
        pending=source.pending, error=source.error}
end

local function notify(event, info)
    for _, listener in ipairs(listeners) do
        if listener.event == event and listener.callback then
            local ok = pcall(listener.callback, copy(info))
            if not ok then listener.callback = nil end
        end
    end
end

local function pruneListeners()
    for i = #listeners, 1, -1 do
        if not listeners[i].callback then table.remove(listeners, i) end
    end
end

function Registry.Subscribe(event, callback, handle)
    if running then return nil, "BUSY" end
    if not Core.Readable(event) or not events[event] or not Core.Readable(callback)
        or type(callback) ~= "function" then return nil, "INVALID_SUBSCRIPTION" end
    if not Core.Readable(handle) or (handle ~= nil and not owner(handle)) then return nil, "INVALID_HANDLE" end
    pruneListeners()
    if #listeners >= 128 then return nil, "LIMIT" end
    local entry = {event=event, callback=callback, owner=handle}
    listeners[#listeners + 1] = entry
    return function() entry.callback = nil end
end

local function register(id, descriptor, fromConnect)
    if running then return nil, "BUSY" end
    if not identifier(id) or not id:find("%.") or not Contract.Fields(descriptor, descriptorFields)
        or type(descriptor.GetSnapshot) ~= "function"
        or (descriptor.IsAvailable ~= nil and type(descriptor.IsAvailable) ~= "function")
        or not Contract.scopes[descriptor.scope] then return nil, "INVALID_DESCRIPTOR" end
    local logicalID = descriptor.logicalSourceId
    if not Contract.Text(logicalID, 96) or not logicalID:match("^"..descriptor.scope..":[a-z][a-z0-9._%-]*$") then
        return nil, "INVALID_DESCRIPTOR"
    end
    if descriptor.apiMajor ~= 1 or descriptor.minApiMinor ~= 0 then return nil, "INCOMPATIBLE" end
    if Contract.Length(descriptor.capabilities, 1) ~= 1 or descriptor.capabilities[1] ~= "targetSource" then
        return nil, "UNSUPPORTED_CAPABILITY"
    end
    if id == "next.quests" or ids[id] then return nil, "DUPLICATE_ID" end
    if logical[logicalID] or Registry.Reserved(logicalID, fromConnect and id) then return nil, "DUPLICATE_SOURCE" end
    if #ordered + #removed >= 32 then return nil, "LIMIT" end
    generation = generation + 1
    local handle = {}
    local source = {id=id, logical=logicalID, generation=generation, scope=descriptor.scope,
        read=descriptor.GetSnapshot, available=descriptor.IsAvailable, failures=0,
        status="waiting", actions={}, ui={}}
    source.managed = fromConnect and NS.pilotOwners and NS.pilotOwners[logicalID] == id
    source.guideSlot = source.managed and source.scope == "guide"
    handles[handle], ids[id], logical[logicalID] = source, source, source
    ordered[#ordered + 1] = source
    mark(source, "registered")
    return handle
end

function Registry.RegisterTargetSource(id, descriptor)
    return register(id, descriptor, false)
end

function Registry.RegisterFromConnect(id, descriptor)
    return register(id, descriptor, true)
end

function Registry.UnregisterTargetSource(handle)
    local source = owner(handle)
    if not source then return nil, "INVALID_HANDLE" end
    handles[handle], ids[source.id], logical[source.logical] = nil, nil, nil
    for i, current in ipairs(ordered) do
        if source == current then table.remove(ordered, i); break end
    end
    for _, listener in ipairs(listeners) do
        if listener.owner == handle then listener.callback = nil end
    end
    removed[#removed + 1] = {sourceId=source.id, generation=source.generation, scope=source.scope}
    revision = revision + 1
    schedule()
    return true
end

function Registry.InvalidateSource(handle, reason, requested)
    local source = owner(handle)
    if not source then return nil, "INVALID_HANDLE" end
    if dispatching and (dispatching == source or
        (dispatching.parents and dispatching.parents[source.generation])) then return nil, "CYCLE" end
    if source.status == "quarantined" then return nil, "QUARANTINED" end
    if not identifier(reason) or not Core.Readable(requested) then return nil, "INVALID_REQUEST" end
    if requested ~= nil then
        if not Contract.Integer(requested, 0) then return nil, "INVALID_REVISION" end
        if (source.revision and requested <= source.revision)
            or (source.requested and requested < source.requested) then return nil, "STALE_REVISION" end
        if source.pending and requested == source.requested then return true end
    end
    -- An observer may dirty another source. Keep a bounded dependency path
    -- across scheduled passes to reject A -> B -> A and self-invalidation.
    if dispatching then
        local parents = source.parents or {}
        parents[dispatching.generation] = true
        if dispatching.parents then
            for key in pairs(dispatching.parents) do parents[key] = true end
        end
        source.parents = parents
    else
        source.parents = nil
    end
    mark(source, reason, requested)
    return true
end

-- v1 accepts only existing master participation and a read-only status label.
-- These descriptors cannot create a frame, execute a script or select a unit.
local function contribute(handle, descriptor, action)
    local source = owner(handle)
    if not source then return nil, "INVALID_HANDLE" end
    if running then return nil, "BUSY" end
    if not Contract.Fields(descriptor, action and actionFields or uiFields)
        or not identifier(descriptor.id) then return nil, "INVALID_DESCRIPTOR" end
    if action then
        if descriptor.scope ~= source.scope or descriptor.slot ~= "master" then return nil, "INVALID_ACTION" end
    elseif descriptor.slot ~= "status" or not Contract.Text(descriptor.label, 120) then
        return nil, "INVALID_UI"
    end
    local slots = action and source.actions or source.ui
    for _, slot in ipairs(slots) do
        if slot.id == descriptor.id then return nil, "DUPLICATE_ID" end
    end
    if #slots >= 8 then return nil, "LIMIT" end
    slots[#slots + 1] = copy(descriptor)
    source.slotsChanged = true
    schedule()
    return true
end

function Registry.RegisterActionContribution(handle, descriptor)
    return contribute(handle, descriptor, true)
end

function Registry.RegisterUIContribution(handle, descriptor)
    return contribute(handle, descriptor, false)
end

-- Compare only sanitized data. An unversioned probe can confirm the current
-- revision, but cannot silently change its contents.
local function sameData(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for key, value in pairs(a) do
        if not sameData(value, b[key]) then return false end
    end
    for key in pairs(b) do
        if a[key] == nil then return false end
    end
    return true
end

-- Build distance hints once per accepted snapshot. Never insert an external
-- NPC hint into the persistent quest ID index, which outlives the source.
local function project(source, retry)
    local candidates = source.candidates
    if not candidates then return end
    local points = source.points or {}
    local incomplete = false
    for i, c in ipairs(candidates) do
        if c.knownSpawns then
            local locations = points[i] or {}
            for j, spawn in ipairs(c.knownSpawns) do
                if not locations[j] then
                    locations[j] = NS.Proximity.MapPoint(spawn.mapID, spawn.x, spawn.y) or false
                    if not locations[j] then incomplete = true end
                end
            end
            points[i] = locations
        end
    end
    source.points, source.incomplete = points, incomplete
    source.retryAt = retry and incomplete and GetTime() + 5 or nil
end

-- Map transforms can be unavailable during loading. Queue only missing hints
-- on a real area transition. A click and a subzone change never retry them.
function Registry.RetryPoints()
    for _, source in ipairs(ordered) do
        if not source.pending and source.incomplete and not source.retryPoints
            and (not source.retryAt or GetTime() >= source.retryAt) then
            source.retryPoints, source.ticket = true, revision
            Registry.pending = true
        end
    end
end

local function normalize(value, source, importing)
    local rows
    if importing and NS.ConnectResources then
        value, rows = NS.ConnectResources.ValidateImport(value)
    end
    local result = Contract.Snapshot(value, source.scope)
    if not result then return nil, "INVALID_SNAPSHOT" end
    if result.revision == source.revision and not source.requested and result.status ~= "error"
        and sameData(result, source.confirmed) then return result, nil, source.status == result.status end
    if (source.revision and result.revision <= source.revision)
        or (source.requested and result.revision < source.requested) then return nil, "STALE_REVISION" end
    if result.status == "error" then return result, "PROVIDER_ERROR" end
    return result, nil, nil, rows
end

local function read(source, importing)
    local context = {sourceId=source.id, generation=source.generation, scope=source.scope,
        reason=source.reason, revision=source.revision, requestedRevision=source.requested}
    if importing then context.import = true end
    if source.available then
        local ok, available = pcall(source.available, context)
        if ids[source.id] ~= source then return end
        if not ok or not Core.Readable(available) or type(available) ~= "boolean" then return nil, "PROVIDER_ERROR" end
        if not available then return {status="unavailable"} end
    end
    local ok, value = pcall(source.read, context)
    if not ok then return nil, "PROVIDER_ERROR" end
    local valid, result, problem, unchanged, rows = pcall(normalize, value, source, importing)
    if not valid then return nil, "INVALID_SNAPSHOT" end
    return result, problem, unchanged, rows
end

local function refresh(source, importing)
    if source.guideSlot and source.logical ~= NS.boundGuide and NS.app.db.masterAllModules == false then
        -- Quests-only mode is a Core policy, not an upstream failure.
        source.pending, source.status, source.candidates = false, "waiting", nil
        revision = revision + 1
        return
    end
    local result, problem, unchanged, rows = read(source, importing)
    if ids[source.id] ~= source then return end
    if unchanged and not source.pending then return end
    source.pending, source.error = false, problem
    revision = revision + 1
    if unchanged then
        if source.incomplete then project(source, true) end
        return
    end
    source.candidates, source.points, source.incomplete = nil, nil, nil
    -- Even an explicit error orders subsequent data. A failed availability
    -- probe has no revision, so the last confirmed data may be revalidated.
    if result and result.revision then
        source.confirmed = result
        source.revision, source.requested = result.revision, nil
    end
    if problem then
        source.failures = source.failures + 1
        source.status = source.failures >= 3 and "quarantined" or "error"
    else
        source.failures, source.status = 0, result.status
        source.candidates = result.candidates
        project(source, false)
    end
    notify("SOURCE_CHANGED", summary(source))
    return rows
end

function Registry.OwnsResource(handle, id, key)
    local s = owner(handle)
    return s and s.managed and s.id == id and s.logical == key and (s.scope=="rare" or s.scope=="farm")
end

-- Dedicated actions must work even when masterAllModules is off. Import rows
-- are consumed by the requesting click only, never retained as a snapshot.
function Registry.ReadResource(handle, importing, sampled)
    local s = owner(handle)
    if not s or not s.managed or s.scope ~= (importing and "farm" or "rare")
        or running or InCombatLockdown() or not NS.app.loggedIn or s.status == "quarantined" then return end
    local rows
    if importing or not sampled or sampled[s.logical] ~= s.generation then
        running, dispatching = true, s
        rows = refresh(s, importing)
        if not s.pending then s.parents = nil end
        running, dispatching = false, nil
        if Registry.pending then schedule() end
    end
    if owner(handle) ~= s or s.pending or s.status ~= "ready" then return end
    if importing then return rows end
    return s.candidates, s.points
end

-- Some guides change without step notifications. Sample on the existing
-- refresh cadence and before a click. Other providers stay in the scheduled flush.
function Registry.SampleGuide(logicalID, onlyPending)
    local source = logical[logicalID]
    if not source or not source.guideSlot or running or InCombatLockdown()
        or not NS.app.loggedIn then return end
    if onlyPending and not source.pending then return end
    if logicalID ~= NS.boundGuide and NS.app.db.masterAllModules == false and not source.pending and not source.candidates then return end
    running, dispatching = true, source
    refresh(source)
    if not source.pending then source.parents = nil end
    running, dispatching = false, nil
    if Registry.pending then schedule() end
end

-- Apply quest roles at collection time. A guide may stay unchanged while
-- the same NPC enters or leaves the active quest list.
function Registry.GuideTargets(logicalID, base, guide)
    local source = logical[logicalID]
    if not source or not source.guideSlot or source.pending or not source.candidates
        or not source.candidates[1] then return end
    local names, friendly, points, preferred = {}, {}, {}
    local npcIDs
    if not guide.skipLookup then npcIDs = {} end
    for i, c in ipairs(source.candidates) do
        local name = c.targetName
        names[i] = name
        if npcIDs then npcIDs[name] = c.npcID end
        if c.priorityHint == "primary" then preferred = name end
        if (guide.bound and base.finisherNames[name]) or
            ((c.intent == "interact" or c.intent == "turnin")
            and (c.explicitFriendly or not guide.implicit or not base.names[name])) then
            friendly[name] = true
        end
        local locations = source.points and source.points[i]
        if locations then
            for _, point in ipairs(locations) do
                if point then
                    local list = points[name] or {}
                    list[#list+1] = point
                    points[name] = list
                end
            end
        end
    end
    return names, friendly, npcIDs, points, guide.first and names[1] or preferred
end

-- Cache one merged contribution. Invalidating or removing a source immediately
-- excludes its old candidates, even before a fresh master click in the same frame.
local merged
local function current()
    if merged and merged.revision == revision then return merged end
    local batch = {revision=revision, names={}, friendly={}, points={}}
    local seen = {}
    for _, source in ipairs(ordered) do
        if not source.managed and not source.pending and source.candidates then
            for i, c in ipairs(source.candidates) do
                local key = Core.NameKey(c.targetName)
                local name = seen[key]
                if not name then
                    name = c.targetName
                    seen[key] = name
                    batch.names[#batch.names + 1] = name
                end
                if c.intent == "interact" or c.intent == "turnin" then batch.friendly[name] = true end
                local locations = source.points[i]
                if locations and #locations > 0 then
                    local points = batch.points[name]
                    for _, point in ipairs(locations) do
                        if point then
                            points = points or {}
                            points[#points + 1] = point
                        end
                    end
                    batch.points[name] = points
                end
            end
        end
    end
    merged = batch
    return batch
end

function Registry.AppendModules(names)
    for _, source in ipairs(ordered) do
        if not source.managed and not source.pending and source.candidates and #source.candidates > 0 then
            names[#names + 1] = source.ui[1] and source.ui[1].label or source.id
        end
    end
end

function Registry.Collect(add)
    if #ordered == 0 then return end
    local batch = current()
    add(batch.names, batch.friendly, nil, batch.points)
end

function Registry.Flush()
    if running or not Registry.pending or not NS.app.loggedIn or InCombatLockdown() then return end
    running, Registry.pending = true, false
    local retired, batch = removed, {}
    removed = {}
    for _, source in ipairs(ordered) do
        if source.pending or source.retryPoints or source.slotsChanged then batch[#batch + 1] = source end
    end
    -- Work order is independent of ranking. Repeated host events cannot
    -- push an older outstanding request past the per-pass budget.
    table.sort(batch, function(a, b) return a.ticket < b.ticket end)
    for _, entry in ipairs(retired) do notify("SOURCE_REMOVED", entry) end
    -- Pass this flush's samples to both consumers. Never reuse them on the
    -- next click, after a generation change or on a later frame.
    local sampled
    local changed, budget = #retired > 0, 4
    for _, source in ipairs(batch) do
        dispatching = source
        if ids[source.id] == source and (source.pending or source.retryPoints) then
            if budget > 0 then
                budget, changed = budget - 1, true
                source.retryPoints = nil
                if source.managed and source.scope == "rare" then
                    sampled = sampled or {}
                    sampled[source.logical] = source.generation
                end
                if source.pending then
                    refresh(source)
                else
                    project(source, true)
                    revision = revision + 1
                end
            else
                Registry.pending = true
            end
        end
        if ids[source.id] == source and source.slotsChanged then
            source.slotsChanged = nil
            notify("CONTRIBUTIONS_CHANGED", summary(source))
        end
        if not source.pending then source.parents = nil end
        dispatching = nil
    end
    pruneListeners()
    running = false
    if Registry.pending then schedule() end
    return changed, sampled
end

-- Expose the native quest/turn-in pool separately from the mixed master.
-- Only sanitized data crosses the boundary, never the default entry or frame.
local native = {id="next.quests", logical="quest:native", generation=0, scope="quest",
    status="waiting", revision=0, pending=true}

function Registry.ObserveNative(entry)
    if not entry then return end
    local candidates = {}
    local truncated = #entry.nameList > 64
    for i = 1, math.min(64, #entry.nameList) do
        local name = Core.SafeName(entry.nameList[i])
        if name then
            local turnIn = entry.finisherNames[name]
            candidates[#candidates + 1] = {targetName=name, scope="quest",
                entityKind=turnIn and "npc" or "mob", intent=turnIn and "turnin" or "kill"}
        end
    end
    if sameData(native.candidates, candidates) and native.truncated == truncated then return end
    native.candidates, native.truncated = candidates, truncated
    native.status, native.pending = "ready", false
    native.revision, revision = native.revision + 1, revision + 1
end

-- Imports belong to the character. Expose only the active localized zone
-- slice, even when the host window has closed or a later import failed.
function Registry.ObserveFarm(handle, entry)
    local source = owner(handle)
    if not source or not source.managed or source.scope ~= "farm" then return end
    local names = entry and entry.nameList
    local size = names and #names or 0
    local targets = {}
    for i = 1, math.min(size,64) do
        local name = Core.SafeName(names[i])
        if name then
            targets[#targets+1] = {targetName=name, scope="farm", entityKind="mob", intent="farm"}
        end
    end
    source.truncated = size > 64
    if not sameData(source.farmTargets,targets) then
        source.farmTargets = targets
        revision = revision + 1
    end
end

local function append(result, seen, source, pending)
    local info = summary(source)
    if pending then info.status, info.pending = "waiting", true end
    info.truncated = source.truncated
    result.sources[#result.sources + 1] = info
    local candidates = source.farmTargets or source.candidates
    if info.pending or not candidates then return end
    for _, c in ipairs(candidates) do
        local key = Core.NameKey(c.targetName)
        local target = seen[key]
        if not target then
            target = copy(c)
            target.provenance = {}
            seen[key] = target
            result.candidates[#result.candidates + 1] = target
        end
        local reason = copy(c)
        reason.sourceId, reason.generation, reason.revision = source.id, source.generation, source.revision
        target.provenance[#target.provenance + 1] = reason
    end
end

-- Source handles are session-local and revoked on unregister. Build a view
-- directly from its owner so even shared names cannot leak other provenance.
function Registry.ReadOwnTargets(scope, handle)
    local source = owner(handle)
    if not source then return nil, "INVALID_HANDLE" end
    if not Core.Readable(scope) or (scope ~= nil and scope ~= source.scope) then return nil, "INVALID_SCOPE" end
    local result = {revision=source.revision, sources={}, candidates={}}
    append(result, {}, source)
    return result
end

function Registry.ReadOwnStatus(handle)
    if not Core.Readable(handle) then return nil, "INVALID_HANDLE" end
    if handle == nil then return {} end
    local source = owner(handle)
    if not source then return nil, "INVALID_HANDLE" end
    local info = summary(source)
    info.actions, info.ui = copy(source.actions), copy(source.ui)
    return {info}
end

function Registry.GetTargetSnapshot(scope)
    if not Core.Readable(scope) or (scope ~= nil and not Contract.scopes[scope]) then return nil, "INVALID_SCOPE" end
    local result = {revision=revision, sources={}, candidates={}}
    local seen = {}
    if not scope or scope == "quest" then
        local app = NS.app
        append(result, seen, native, not app.loggedIn or app.dirty or app.zoneDirty or app.pendingData)
    end
    for _, source in ipairs(ordered) do
        if not scope or scope == source.scope then append(result, seen, source) end
    end
    return result
end

function Registry.Status()
    local sources = {}
    for _, source in ipairs(ordered) do
        local info = summary(source)
        info.actions, info.ui = copy(source.actions), copy(source.ui)
        sources[#sources + 1] = info
    end
    return sources
end
