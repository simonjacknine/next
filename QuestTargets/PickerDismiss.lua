local _, NS = ...
local Dismiss = {}
NS.PickerDismiss = Dismiss

local function inside(panel, prompt, frame, button, intro)
    while frame do
        if frame.IsForbidden and frame:IsForbidden() then return false end
        if frame == panel or frame == prompt or frame == intro then return true end
        -- The arrow toggles on release. The screen-sized keybinding button
        -- never receives a physical click, even when the cursor is over it.
        if button == "LeftButton" and frame.pickerBound and frame ~= QuestTargetsOpenPicker then return true end
        frame = frame:GetParent()
    end
    return false
end

local function clickedInside(panel, button, intro)
    local prompt = StaticPopup_FindVisible and StaticPopup_FindVisible("QUESTTARGETS_ADD_PERSONAL_MOB")
    for _, frame in ipairs(GetMouseFoci()) do
        if inside(panel, prompt, frame, button, intro) then return true end
    end
    return false
end

function Dismiss.Attach(app, panel)
    local pending = false
    panel:HookScript("OnHide", function() pending = false end)
    -- A passive event receiver leaves normal UI clicks and camera drags with
    -- their original recipients. Auxiliary buttons remain available for binds.
    local listener = CreateFrame("Frame")
    listener:RegisterEvent("GLOBAL_MOUSE_DOWN")
    listener:RegisterEvent("PLAYER_REGEN_ENABLED")
    listener:SetScript("OnEvent", function(_, event, button)
        if event == "PLAYER_REGEN_ENABLED" then
            if pending and not InCombatLockdown() then
                pending = false
                if panel:IsVisible() and app.db.pickerCloseOutside ~= false then panel:Hide() end
            end
            return
        end
        if not panel:IsVisible() or app.db.pickerCloseOutside == false then return end
        if button ~= "LeftButton" and button ~= "RightButton" then return end
        if clickedInside(panel, button, app.tutorialPicker and QuestTargetsTutorial) then return end
        -- A global mouse event cannot hide a protected frame during lockdown.
        if InCombatLockdown() then pending = true else panel:Hide() end
    end)
end
