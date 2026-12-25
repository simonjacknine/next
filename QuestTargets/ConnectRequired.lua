local _, NS = ...
-- Only the 2.0 development TOC includes this file. WoW enforces installation
-- order. The handshake also gates startup when the installed API is incompatible.
NS.connectAlpha = true
-- Resolve only these versioned logical sources. Public registrations never
-- inherit an alpha handoff. The normal distribution still owns both slots.
local owners = {["guide:openxp"]="jacknine.next.openxp", ["tracker:questie"]="jacknine.next.questie"}
NS.pilotOwners = owners

local fields = {
    ["guide:openxp"] = {["$enabled"]="openXPIntegration"},
    ["tracker:questie"] = {["$enabled"]="questieTrackerButtons", offset="questieTrackerOffset"},
}
local projection = {schema=1}
NS.pilotPreferences = projection
local observed = {}
for logical, keys in pairs(fields) do
    for key, field in pairs(keys) do
        observed[field] = {id=owners[logical], key=key}
    end
end

-- Preferences has already validated the active account or character draft.
-- Keep it as the single writer so a standalone rollback sees the last edit.
function projection.Read(id,logical,key)
    local db = NS.app and NS.app.db
    local field = owners[logical] == id and fields[logical] and fields[logical][key]
    if not db or not field then return end
    if key == "$enabled" then return db[field] ~= false end
    return db[field]
end

function projection.Write(id,logical,key,value)
    if projection.Read(id,logical,key) == nil then return nil,"NOT_READY" end
    local field = fields[logical][key]
    NS.app.db[field] = value
    if NS.app.loggedIn and not InCombatLockdown() then
        if logical == "guide:openxp" then NS.TargetActions.Sync(NS.app) end
        NS.UI.UpdateSettings(NS.app)
        if Settings and type(Settings.NotifyUpdate) == "function" then
            Settings.NotifyUpdate("QUESTTARGETS_" .. field)
        end
    end
    return true
end

function NS.SamplePilotGuide(onlyPending)
    NS.SourceRegistry.SampleGuide("guide:openxp",onlyPending)
end

function NS.PilotChanged(field)
    if field == "masterAllModules" then NS.SamplePilotGuide(); return end
    local change = observed[field]
    if not change or not projection.Changed then return end
    projection.Changed(change.id,change.key)
end

function NS.PilotAvailable(logical)
    local peer = _G.NextConnectAPI
    if NS.engineBlocked or not peer or type(peer.GetPluginStatus) ~= "function" then return false end
    local p = peer.GetPluginStatus(owners[logical])
    return p ~= nil and p.logicalSourceId == logical and (p.state == "ACTIVE" or p.state == "USER_DISABLED")
end

NS.EngineAPI.Connect()
NS.engineBlocked = NS.EngineAPI.state ~= "READY"
