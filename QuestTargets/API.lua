local _, NS = ...
local Engine = {state="WAITING_CONNECT"}
NS.EngineAPI = Engine
local API = {apiMajor=1, apiMinor=0}
local readable = NS.Core.Readable

function API.GetAPIVersion()
    return 1, 0
end

function API.GetCapabilities()
    return {targetSource=true, masterAction=true, statusContribution=true}
end

function API.GetIntegrationStatus(handle)
    local sources, err = NS.SourceRegistry.ReadOwnStatus(handle)
    if not sources then return nil, err end
    return {state=Engine.state, sources=sources}
end

local function public(fn)
    return function(...)
        if Engine.state ~= "READY" then return nil, "NOT_READY" end
        return fn(...)
    end
end

local Registry = NS.SourceRegistry
API.RegisterTargetSource = public(Registry.RegisterTargetSource)
API.UnregisterTargetSource = public(Registry.UnregisterTargetSource)
API.InvalidateSource = public(Registry.InvalidateSource)
API.GetTargetSnapshot = public(Registry.ReadOwnTargets)
API.Subscribe = public(Registry.Subscribe)
API.RegisterActionContribution = public(Registry.RegisterActionContribution)
API.RegisterUIContribution = public(Registry.RegisterUIContribution)

-- Keep the engine private until both sides agree. No SavedVariables, host
-- probes or protected operations belong in this exchange.
local function negotiate(peer)
    local major, minor = peer.GetAPIVersion()
    if not readable(major) or not readable(minor) or major ~= 1
        or type(minor) ~= "number" or minor < 0 or minor % 1 ~= 0
        or peer.apiMajor ~= major or peer.apiMinor ~= minor then return false end
    local capabilities = peer.GetCapabilities()
    if not readable(capabilities) or type(capabilities) ~= "table"
        or capabilities.engineRegistration ~= true or peer.GetEngineStatus() ~= "WAITING_CORE" then return false end
    local service = NS.ConnectOverlays
    local readers
    local accepted = peer.RegisterEngine({
        acceptReaders=function(value)
            if not readers and readable(value) and type(value) == "table" then readers = value end
        end,
        guideQueries=NS.GuideQueries, resources=NS.ConnectResources, picker=NS.ConnectPicker,
        preferences=NS.pilotPreferences, registerSource=NS.connectAlpha and Registry.RegisterFromConnect,
        overlays=NS.connectAlpha and {Open=service.Open, Update=service.Update, Close=service.Close,
            HasTarget=service.HasTarget},
        apiMajor=1, apiMinor=0, api=API, capabilities=API.GetCapabilities(),
    })
    if accepted ~= true or peer.GetEngineStatus() ~= "READY" then return false end
    NS.connectReaders = readers
    return true
end

function Engine.Connect()
    if Engine.state ~= "WAITING_CONNECT" then return end
    local peer = _G.NextConnectAPI
    if readable(peer) and peer == nil then return end
    Engine.state = "INCOMPATIBLE"
    if not readable(_G.NextAPI) or _G.NextAPI ~= nil or not readable(peer) or type(peer) ~= "table" then return end
    local ok, ready = pcall(negotiate, peer)
    if ok and ready and readable(_G.NextAPI) and _G.NextAPI == nil
        and readable(_G.NextConnectAPI) and rawequal(_G.NextConnectAPI, peer) then
        Engine.state = "READY"
        NS.TargetSources.CollectExternal = Registry.Collect
        NS.TargetSources.AppendModules = Registry.AppendModules
        NS.TargetSources.RetryPoints = Registry.RetryPoints
        NS.TargetSources.ObserveNative = Registry.ObserveNative
        if NS.UI.master then Registry.ObserveNative(NS.UI.master.defaultEntry) end
        _G.NextAPI = API
    end
end
