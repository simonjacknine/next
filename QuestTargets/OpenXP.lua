local _, NS = ...
local Core = NS.Core
local Guide = {}
NS.OpenXP = Guide

-- OpenXP 2.1.3 introduced the public target list in API v2.
function Guide.Available()
    local addon = _G.OpenXP
    local api = type(addon) == "table" and addon.API
    if type(api) == "table" and NS.Gamepad.Forever() and type(api.version) == "number"
        and api.version >= 2 and type(api.GetTargets) == "function" then return api end
end

local function enabled(app)
    return app.db and app.db.masterAllModules ~= false and app.db.openXPIntegration ~= false
end

-- v2 has no unregister function. Keep one callback per API instance and
-- ignore notifications from a replaced API or a disabled source.
local subscribed = setmetatable({}, {__mode="k"})
local events = {GUIDE_LOADED=true, STEP_CHANGED=true, STEPS_UPDATED=true}
function Guide.Subscribe(app)
    local api = enabled(app) and Guide.Available()
    if not api or subscribed[api] or type(api.RegisterCallback) ~= "function" then return end
    local ok, registered = pcall(api.RegisterCallback, function(event)
        if not events[event] or not app.loggedIn or not enabled(app) or Guide.Available() ~= api
            or InCombatLockdown() then return end
        -- Queue after the current secure click. Combat ends with a full refresh.
        if app.db.masterMacroEnabled then NS.MasterMacro.QueueSync(app, true)
        else app:Schedule() end
    end)
    if ok and registered == true then subscribed[api] = true end
end

function Guide.Targets()
    local api = Guide.Available()
    if not api then return end
    local ok, targets = pcall(api.GetTargets)
    if not ok or not Core.Readable(targets) or type(targets) ~= "table" then return end
    -- The public list is nearest first and already reflects pause and progress.
    -- Never infer targets from the arrow or keep names from the previous step.
    local names, friendly, seen = {}, {}, {}
    for _, target in ipairs(targets) do
        if Core.Readable(target) and type(target) == "table" and Core.Readable(target.enemy)
            and type(target.enemy) == "boolean" then
            local name = Core.SafeName(target.name)
            if name and not seen[name] then
                names[#names + 1] = name
                seen[name] = true
                if not target.enemy then friendly[name] = true end
            end
        end
    end
    if #names > 0 then return names, friendly end
end
