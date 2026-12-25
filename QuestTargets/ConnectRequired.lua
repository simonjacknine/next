local _, NS = ...
-- Only the 2.0 development TOC includes this file. WoW enforces installation
-- order. The handshake also gates startup when the installed API is incompatible.
NS.connectAlpha = true
-- Resolve only these versioned logical sources. Public registrations never
-- inherit an alpha handoff. The normal distribution still owns these slots.
-- Keep source order independent of the order in which the addons load.
local guides = {
    {id="restedXP", label="RestedXP", bound=true, implicit=true},
    {id="polestar", label="Polestar", implicit=true, warm=true},
    {id="followTheArrow", label="Follow The Arrow", implicit=true},
    {id="guidelime", label="Guidelime", implicit=true},
    {id="adventureGuide", label="Adventure Guide Forever", skipLookup=true},
    {id="wowPro", label="WoW-Pro"},
    {id="openXP", label="OpenXP", first=true},
}
local owners = {
    ["launcher:bartender4"]="jacknine.next.bartender4",
    ["navigation:shortestpathforever"]="jacknine.next.shortestpathforever",
}
NS.pilotOwners = owners

local fields = {}
local trackers = {"questie","ellesmere","flareUI","oneMoreQuest","daylightUI","queston"}
for _, id in ipairs(trackers) do
    local key = id:lower()
    local logical = "tracker:" .. key
    owners[logical] = "jacknine.next." .. key
    fields[logical] = {["$enabled"]=id .. "TrackerButtons"}
    if id == "questie" or id == "ellesmere" then fields[logical].offset = id .. "TrackerOffset" end
end
for _, guide in ipairs(guides) do
    local key = guide.id:lower()
    guide.slot = "guide:" .. key
    owners[guide.slot] = "jacknine.next." .. key
    fields[guide.slot] = {["$enabled"]=guide.id .. "Integration"}
    if guide.bound then NS.boundGuide = guide.slot end
end
local resourceFields = {
    ["farm:itemtree"]="itemTreeIntegration",
    ["rare:rarescanner"]="rareScannerSource",
    ["rare:silverdragon"]="silverDragonSource",
}
for logical, field in pairs(resourceFields) do
    owners[logical] = "jacknine.next." .. logical:match(":(.+)$")
    fields[logical] = {["$enabled"]=field}
end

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
    if key == "$enabled" then
        if logical:match("^rare:") and db.rareScannerIntegration == false then return false end
        return db[field] ~= false
    end
    return db[field]
end

function projection.Write(id,logical,key,value)
    if projection.Read(id,logical,key) == nil then return nil,"NOT_READY" end
    local field = fields[logical][key]
    NS.app.db[field] = value
    if logical:match("^rare:") and value and NS.app.db.rareScannerIntegration == false then
        NS.app.db.rareScannerIntegration = true
    end
    if NS.app.loggedIn and not InCombatLockdown() then
        if logical:match("^guide:") then NS.TargetActions.Sync(NS.app) end
        NS.UI.UpdateSettings(NS.app)
        if Settings and type(Settings.NotifyUpdate) == "function" then
            Settings.NotifyUpdate("QUESTTARGETS_" .. field)
        end
    end
    return true
end

function NS.SamplePilotGuide(onlyPending, boundOnly)
    if boundOnly then return NS.SourceRegistry.SampleGuide(NS.boundGuide, onlyPending) end
    for _, guide in ipairs(guides) do NS.SourceRegistry.SampleGuide(guide.slot, onlyPending) end
end

function NS.PilotChanged(field)
    if field == "masterAllModules" then NS.SamplePilotGuide(); return end
    if field == "rareScannerIntegration" and projection.Changed then
        projection.Changed(owners["rare:rarescanner"],"$enabled")
        projection.Changed(owners["rare:silverdragon"],"$enabled")
        return
    end
    local change = observed[field]
    if not change or not projection.Changed then return end
    projection.Changed(change.id,change.key)
end

function NS.PluginStatus(logical)
    local peer = _G.NextConnectAPI
    if NS.engineBlocked or not peer or type(peer.GetPluginStatus) ~= "function" then return end
    local p = peer.GetPluginStatus(owners[logical])
    if p and p.logicalSourceId == logical then return p end
end

function NS.PilotAvailable(logical)
    local p = NS.PluginStatus(logical)
    return p ~= nil and (p.state == "ACTIVE" or p.state == "USER_DISABLED")
end

local Sources, Registry = NS.TargetSources, NS.SourceRegistry
local function register(guide)
    local slot = guide.slot
    local source = {
        label=guide.label, setting=guide.id .. "Integration",
        available=function() return NS.PilotAvailable(slot) end,
        problem=function()
            local p = NS.PluginStatus(slot)
            if p and (p.state == "ERROR" or p.state == "QUARANTINED") then return p.state end
        end,
    }
    if guide.warm then source.warm = source.available end
    if guide.bound then
        source.binding = {name="QuestTargetsRestedXPTarget", feedback="restedXP", title="restedXPButton"}
        source.snapshot = function(_, base)
            local names, friendly = Registry.GuideTargets(slot, base, guide)
            return {names=names or {}, friendly=friendly or {}}
        end
    else
        source.read = function(_, base) return Registry.GuideTargets(slot, base, guide) end
    end
    Sources.Register(guide.id, source)
end
for _, guide in ipairs(guides) do register(guide) end

function Sources.GuideWithoutDatabase(app)
    if app.db.masterAllModules ~= false and app.db.openXPIntegration ~= false and Sources.Available("openXP") then
        return true
    end
    return not Sources.Available("restedXP") and (Sources.Available("polestar")
        or Sources.Available("followTheArrow") or Sources.Available("guidelime"))
end

function Sources.DatabaseHint(app)
    if Sources.Available("polestar") and app.db.polestarIntegration == false then return "dbEnablePolestar" end
    if Sources.Available("followTheArrow") and app.db.followTheArrowIntegration == false then
        return "dbEnableFollowTheArrow"
    end
end

NS.EngineAPI.Connect()
NS.engineBlocked = NS.EngineAPI.state ~= "READY"

-- An addon loaded after login may become ready while the options are open.
-- The alpha no longer watches the host's ADDON_LOADED event directly.
local peer = _G.NextConnectAPI
if not NS.engineBlocked and type(peer.Subscribe) == "function" then
    local watched = {}
    for logical, keys in pairs(fields) do watched[owners[logical]] = keys end
    peer.Subscribe("PLUGIN_STATUS", function(info)
        local keys = watched[info.id]
        local app = NS.app
        if not keys or not app or not app.loggedIn or InCombatLockdown() then return end
        NS.UI.UpdateSettings(app)
        if NS.UI.nativeCategory and Settings and type(Settings.NotifyUpdate) == "function" then
            for _, field in pairs(keys) do Settings.NotifyUpdate("QUESTTARGETS_" .. field) end
        end
    end)
end
