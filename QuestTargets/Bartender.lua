local _, NS = ...
local buttons, observed = {}, {}
local library
local source = {host="Bartender4"}
NS.LauncherSource = source

local function add(button)
    if button.IsForbidden and button:IsForbidden() then return end
    local name = button:GetName()
    if name and name:match("^BT4Button%d+$") then
        buttons[button] = true
        return true
    end
end

local function direction(owner, app)
    -- Locked bars have a 1x1 anchor. The bar method reports the actual layout.
    local bar = owner:GetParent()
    if not bar or bar == UIParent or (bar.IsForbidden and bar:IsForbidden())
        or type(bar.GetSize) ~= "function" or type(bar.UpdateButtonLayout) ~= "function" then return end
    if not observed[bar] and type(hooksecurefunc) == "function" then
        local function changed() NS.PickerLaunchers.Sync(app) end
        for _, name in ipairs({"UpdateButtonLayout", "SavePosition", "LoadPosition"}) do
            if type(bar[name]) == "function" then hooksecurefunc(bar, name, changed) end
        end
        observed[bar] = true
    end
    local w,h = bar:GetSize()
    if NS.Core.Readable(w) and NS.Core.Readable(h) and type(w)=="number" and type(h)=="number"
        and w>0 and h>0 and w~=h then return h>w and "qtVerticalDirection" or "qtHorizontalDirection" end
end

function source.Read(app, queueSync)
    if not library and type(LibStub) == "table" and LibStub.GetLibrary then
        local lib = LibStub:GetLibrary("LibActionButton-1.0", true)
        if lib and lib.GetAllButtons and lib.RegisterCallback then
            library = lib
            for button in pairs(lib:GetAllButtons()) do add(button) end
            lib.RegisterCallback(source, "OnButtonCreated", function(_,button)
                if add(button) then queueSync(app) end
            end)
        end
    end
    for button in pairs(buttons) do
        if not (button.IsForbidden and button:IsForbidden()) then
            buttons[button] = direction(button,app) or true
        end
    end
    return buttons
end
