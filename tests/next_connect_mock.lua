-- Contract peer only. E03 owns the separately packaged NextConnect addon.
local api = {apiMajor=1, apiMinor=0}
NextConnectAPI = api
local engine, state = nil, "WAITING_CORE"

function api.GetAPIVersion()
    return api.apiMajor, api.apiMinor
end

function api.GetCapabilities()
    return {engineRegistration=true, targetSource=engine ~= nil}
end

function api.GetEngineStatus()
    return state
end

function api.RegisterEngine(descriptor)
    if engine then return nil, "DUPLICATE_ENGINE" end
    if type(descriptor) ~= "table" or descriptor.apiMajor ~= 1
        or type(descriptor.apiMinor) ~= "number" or descriptor.apiMinor < 0
        or type(descriptor.api) ~= "table" or not descriptor.capabilities.targetSource then
        state = "INCOMPATIBLE"
        return nil, state
    end
    engine, state = descriptor.api, "READY"
    return true
end
