local _, NS = ...
local Contract, readable = NS.SourceContract, NS.Core.Readable
local launcher, navigation = "launcher:bartender4", "navigation:shortestpathforever"
local active, directions = {}, {vertical="qtVerticalDirection", horizontal="qtHorizontalDirection"}

-- Accept names and orientation only. Core finds the real frame, reads the
-- active slot and owns all secure handlers and macro identity checks.
local fields = {name=true, direction=true}
local function resolve(rows)
    local count = Contract.Length(rows,240)
    if not count then return end
    local owners, names = {}, {}
    for i=1,count do
        local row = rows[i]
        if not Contract.Fields(row, fields) or type(row.name)~="string" or #row.name>64
            or not row.name:match("^%a[%w_]*Button%d+$")
            or (row.direction~=nil and not directions[row.direction]) then return end
        local button = _G[row.name]
        if readable(button) and type(button)=="table" and not owners[button]
            and not (button.IsForbidden and button:IsForbidden())
            and type(button.GetName)=="function" and button:GetName()==row.name
            and type(button.GetAttribute)=="function" and type(button.GetFrameLevel)=="function"
            and not button.GetPagedID then
            names[row.name] = button
            owners[button] = directions[row.direction] or true
        end
    end
    return owners,names
end

local function read()
    local hooks = active[launcher]
    if hooks then return resolve(hooks.GetLaunchers()) end
end

-- A quest or slot change needs fresh action values, not another host layout
-- pass. Only reuse the last axes while the same global buttons still exist.
local cached, identities
NS.LauncherSource = {}
function NS.LauncherSource.Read(_, _, slotsOnly)
    if slotsOnly and cached then
        local valid = true
        for name, owner in pairs(identities) do
            if not rawequal(_G[name],owner) then valid = false; break end
        end
        if valid then return cached end
    end
    local ok, owners, names = pcall(read)
    cached, identities = ok and owners or nil, names
    return cached or {}
end

NS.RouteProvider = {}
function NS.RouteProvider.Available()
    local hooks = active[navigation]
    if not hooks or InCombatLockdown() or not NS.Gamepad.Forever() then return end
    local ok, ready = pcall(hooks.Available)
    if ok and readable(ready) and ready == true then return true end
end

function NS.RouteProvider.Send(request)
    local hooks = active[navigation]
    if not hooks or InCombatLockdown() then return end
    local ok, accepted, reason = pcall(hooks.Navigate, request)
    if ok and readable(accepted) and accepted == true then return true end
    if ok and readable(reason) and reason == "busy" then return false,"busy" end
end

local function refresh(key,motion)
    if key == launcher and not motion then cached, identities = nil,nil end
    local app = NS.app
    if not app or not app.loggedIn or InCombatLockdown() then return end
    if key == launcher and motion then NS.PickerLaunchers.MoveExternal()
    elseif key == launcher then NS.PickerLaunchers.Sync(app)
    else app:RefreshPickerNavigation() end
end

NS.ConnectPicker = {}
function NS.ConnectPicker.Open(key,id,hooks)
    if (key ~= launcher and key ~= navigation) or NS.pilotOwners[key] ~= id or active[key] then return end
    active[key] = hooks
    return {
        Refresh = function(motion)
            if active[key] == hooks then refresh(key,motion) end
        end,
        Close = function()
            if active[key] ~= hooks then return end
            active[key] = nil
            refresh(key)
        end,
    }
end
