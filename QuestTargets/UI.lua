local _, NS = ...
local UI = {}
NS.UI = UI
local L = NS.L
local FEEDBACK_URL = "https://feedback.jacknine.org/"
UI.PAGE_SIZE = 6
UI.TRACKER_ROW_HEIGHT = 24

function UI.OptionsTitle()
    local get = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    local version = get and get("QuestTargets", "Version")
    return L("title") .. (type(version) == "string" and version ~= "" and (" " .. version) or "")
end

local function addonLoaded(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        return C_AddOns.IsAddOnLoaded(name) == true
    end
    return true -- Older clients without the query API retain their existing settings behavior.
end

local MASTER_BINDING = "CLICK QuestTargetsMaster:LeftButton"
local FOCUS_BINDING = "CLICK QuestTargetsFocused:LeftButton"
local RESTEDXP_BINDING = "CLICK QuestTargetsRestedXPTarget:LeftButton"
local ITEMTREE_BINDING = "CLICK QuestTargetsItemTree:LeftButton"
local RARESCANNER_BINDING = "CLICK QuestTargetsRareScannerMark:LeftButton"
local TRACKER_BINDING = "QUESTTARGETS_TOGGLE_TRACKER"
local PICKER_BINDING = "CLICK QuestTargetsOpenPicker:LeftButton"
local ADD_MOB_BINDING = "QUESTTARGETS_ADD_CURRENT_TARGET"
-- Both settings layouts and the intro dispatch the same binding commands.
-- Forever's controller slots live on the character, separate from keyboard keys.
local actions = {
    [false] = {command=MASTER_BINDING, field="padMaster"},
    [true] = {command=FOCUS_BINDING, field="padFocus"},
    restedXP = {command=RESTEDXP_BINDING, field="padRestedXP"},
    itemTree = {command=ITEMTREE_BINDING, field="padItemTree"},
    rareScanner = {command=RARESCANNER_BINDING, field="padRareScanner"},
    targetTracker = {command=TRACKER_BINDING, field="padTracker"},
    picker = {command=PICKER_BINDING, field="padPicker"},
    addCurrentMob = {command=ADD_MOB_BINDING, field="padAddCurrent"},
}
UI.padActions = {}
for _, action in pairs(actions) do
    action.target = action.command:match("^CLICK (%w+):LeftButton$")
    action.second = action.field .. "2"
    UI.padActions[action.field] = action
    UI.padActions[action.second] = action
end

local function bindingAction(focused, slot)
    local action = actions[focused or false]
    return action.command, action.target, slot == 2 and action.second or action.field
end

local function bindingAvailable(action)
    if action == "restedXP" then return addonLoaded("RXPGuides") end
    if action == "itemTree" then return addonLoaded("ItemTree") end
    if action == "rareScanner" then return NS.RareScanner.MarkingAvailable() end
    return true
end

local targetingOptions = {
    {key="showMyTargetsButton", field="myTargetsButton", control="myTargetsButtonToggle", action="myTargets",
        tip="myTargetsButtonTip", visibility=true, default=false},
    {key="restedXPIntegration", field="restedXPIntegration", control="restedXPToggle", action="restedXP", tip="restedXPMasterTip"},
    {key="itemTreeIntegration", field="itemTreeIntegration", control="itemTreeIntegrationToggle", action="itemTree", tip="moduleTargetingTip"},
    {key="showItemTreeButton", field="itemTreeButton", control="itemTreeToggle", action="itemTree", tip="targetButtonVisibilityTip", visibility=true},
    {key="rareScannerIntegration", field="rareScannerIntegration", control="rareScannerIntegrationToggle", action="rareScanner", tip="rareScannerButtonTip"},
    {key="showRareScannerButton", field="rareScannerButton", control="rareScannerToggle", action="rareScanner", tip="targetButtonVisibilityTip", visibility=true},
}

local function setDividerStyle(app, index)
    app.db.masterDividerStyle = UI.dividerStyles[index] and index or 1
    UI.LayoutTargetButtons(app)
    UI.UpdateMasterSettings(app)
end

local pickerOptions = {"showPickerArrow", "showPickerMacroArrow", "pickerCloseOutside",
    "pickerOpenDown", "pickerOpenLeft", "pickerOpenRight"}
local oppositePickerSide = {pickerOpenLeft="pickerOpenRight", pickerOpenRight="pickerOpenLeft"}

function UI.TargetBarEnabled(app)
    return not app.tutorialBarHidden and not app.db.hotkeysOnly
end

local function setPickerOption(app, key, value)
    app.db[key] = value
    if key == "showPickerArrow" then
        NS.PickerLaunchers.SyncMaster(app, UI.TargetBarEnabled(app) and not app.db.masterHidden)
    elseif key == "showPickerMacroArrow" then
        NS.PickerLaunchers.Sync(app)
    elseif key == "pickerOpenDown" or oppositePickerSide[key] then
        local other = oppositePickerSide[key]
        local switched = value and other and app.db[other]
        if switched then app.db[other] = false end
        NS.TargetPicker.SyncDirection(app)
        if switched then return other end
    end
end

function UI.SetTargetBarButtons(db, enabled)
    db.masterHidden = not enabled
    for _, option in ipairs(targetingOptions) do
        if option.visibility then db[option.field] = enabled and option.default ~= false end
    end
end

local function useIndividualButtonVisibility(db)
    if not db.hotkeysOnly then return end
    db.hotkeysOnly = nil
    UI.SetTargetBarButtons(db, false)
end

local function targetingOptionEnabled(app, option)
    if option.visibility and app.db.hotkeysOnly then return false end
    local value = app.db[option.field]
    if value == nil then return option.default ~= false end
    return value == true
end

local function setTargetingOption(app, option, value)
    if InCombatLockdown() or not bindingAvailable(option.action) then return end
    if value and option.visibility then useIndividualButtonVisibility(app.db) end
    app.db[option.field] = value
    if option.action == "itemTree" then NS.ItemTree.Sync(app) end
    if option.action == "myTargets" then NS.MyTargets.SyncButton(app) end
    local rareEntry
    if option.action == "rareScanner" then rareEntry = NS.RareScanner.SyncMark(app) end
    NS.RestedXP.Sync(app, rareEntry)
end

local function bindingText(key)
    if not key then return L("unbound") end
    if key:find("|A:", 1, true) then return key end
    return GetBindingText and GetBindingText(key) or key
end
local function bindingLabels(focused)
    local action = actions[focused or false]
    local first, second = GetBindingKey(action.command)
    local db = NS.app.db
    if db and NS.Gamepad.Enabled() then
        if type(db[action.field]) == "string" then first = NS.Gamepad.Icon(db[action.field]) end
        if type(db[action.second]) == "string" then second = NS.Gamepad.Icon(db[action.second]) end
    end
    return first, second
end
local function setGamePadCapture(button, enabled)
    -- Older clients do not expose gamepad frame input. Keep their keyboard path.
    if not button.EnableGamePadButton then return end
    button:EnableGamePadButton(enabled)
    button:SetScript("OnGamePadButtonDown", enabled and button:GetScript("OnKeyDown") or nil)
    if not enabled then
        button:SetScript("OnGamePadButtonUp", nil)
        button.qtHeld, button.tap = nil, nil
    end
end

local function gamePadKey(key)
    -- Accept modified PAD keys without treating NUMPAD0 as a controller.
    return key and (key:match("^PAD") or key:match("%-PAD"))
end

local function warnInactive(key)
    print("|cffffd100" .. L("title") .. ":|r " .. L("bindingInactive"):format(bindingText(key)))
end

local function replaceBindingPair(command, target, first, second, requiredKey)
    local function assign(key)
        if target then return SetBindingClick(key, target, "LeftButton") end
        return SetBinding(key, command)
    end
    local oldFirst, oldSecond = GetBindingKey(command)
    local displaced = {}
    for _, key in pairs({first, second}) do
        local owner = GetBindingAction and GetBindingAction(key)
        if owner and owner ~= "" and owner ~= command then
            displaced[owner] = {GetBindingKey(owner)}
        end
    end
    if oldFirst then SetBinding(oldFirst) end
    if oldSecond and oldSecond ~= oldFirst then SetBinding(oldSecond) end
    local keys = {first, second}
    for slot = 1, 2 do
        local key = keys[slot]
        if key and (not assign(key) or (gamePadKey(key) and GetBindingAction and GetBindingAction(key) ~= command)
            or (key == requiredKey and GetBindingAction(key, true) ~= command)) then
            if first then SetBinding(first) end
            if second then SetBinding(second) end
            if oldFirst then assign(oldFirst) end
            if oldSecond then assign(oldSecond) end
            for owner, original in pairs(displaced) do
                local currentFirst, currentSecond = GetBindingKey(owner)
                if currentFirst then SetBinding(currentFirst) end
                if currentSecond then SetBinding(currentSecond) end
                for index = 1, 2 do
                    if original[index] then SetBinding(original[index], owner) end
                end
            end
            return false
        end
    end
    return true
end

local function setBindingSlot(app, focused, binding, slot, requireActive)
    if InCombatLockdown() then return false end
    local command, target = bindingAction(focused)
    local first, second = GetBindingKey(command)
    if slot == 2 then
        second = binding
        if binding and first == binding then first = nil end
    else
        first = binding
        if binding and second == binding then second = nil end
    end
    if not replaceBindingPair(command, target, first, second, requireActive and binding) then
        if gamePadKey(binding) then warnInactive(binding) end
        return false
    end
    -- A master binding can take a key from Focus. Keep its saved pair in sync
    -- so the next refresh does not steal that key back.
    app.db.focusHotkeyKey, app.db.focusHotkeyKey2 = GetBindingKey(FOCUS_BINDING)
    SaveBindings(GetCurrentBindingSet())
    -- A temporary gamepad override can mask a valid assignment. Leave both intact.
    if gamePadKey(binding) and GetBindingAction and GetBindingAction(binding, true) ~= command then
        warnInactive(binding)
    end
    return true
end

function UI.SyncFocusBinding(app)
    if InCombatLockdown() then return end
    local first, second = GetBindingKey(FOCUS_BINDING)
    -- WoW owns the selected binding set, including intentionally empty slots.
    app.focusBindingsInitialized = true
    app.db.focusBindingsNative = true
    app.db.focusHotkeyKey, app.db.focusHotkeyKey2 = first, second
end

local BINDING_CONFIRMATION = "QUESTTARGETS_BINDING_CONFLICT"

local function cancelBindingConfirmation()
    if not UI.bindingConfirmation then return end
    UI.bindingConfirmation = nil
    if StaticPopup_Hide then StaticPopup_Hide(BINDING_CONFIRMATION) end
end

local function stopBindingCapture()
    cancelBindingConfirmation()
    local capture = UI.bindingCapture
    if not capture then return end
    UI.bindingCapture = nil
    if UI.padConfirmation then UI.padConfirmation:Hide() end
    if capture.overlay then
        capture.overlay:Hide()
        capture.overlay:SetScript("OnClick", nil)
        capture.overlay:SetScript("OnMouseWheel", nil)
    end
    capture.button.listening = false
    capture.button:EnableKeyboard(false)
    setGamePadCapture(capture.button, false)
    capture.button:SetScript("OnKeyDown", nil)
    capture.button:SetScript("OnClick", capture.onClick)
    capture.button:RegisterForClicks("LeftButtonUp")
    capture.button:SetScript("OnMouseWheel", capture.onMouseWheel)
    capture.button:EnableMouseWheel(capture.mouseWheelEnabled)
    if capture.pad then NS.Gamepad.SyncShortcuts() end
    capture.refresh()
end

UI.CancelBindingAssignment = stopBindingCapture

local function bindingActionName(command)
    if command == MASTER_BINDING then return L("masterDefault") end
    if command == FOCUS_BINDING then return L("focusHotkey") end
    if command == RESTEDXP_BINDING then return L("restedXPBinding") end
    if command == ITEMTREE_BINDING then return L("itemTreeBinding") end
    if command == RARESCANNER_BINDING then return L("rareScannerBinding") end
    if command == PICKER_BINDING then return L("pickerBinding") end
    if command == TRACKER_BINDING then return L("targetTrackerBinding") end
    if command == ADD_MOB_BINDING then return L("myTargetsAddCurrent") end
    return GetBindingName and GetBindingName(command) or command
end

-- Confirm controller shortcuts inside Mrrml's bubble. Use the normal binding
-- pair and rollback only for inputs outside the native gamepad context.
function UI.PlanPadBinding(key, focused, settingsSlot)
    local command, target, field = bindingAction(focused, settingsSlot)
    local picker = focused == "picker"
    local nativeAction = NS.Gamepad.NativeAction(key, settingsSlot)
    if nativeAction then
        local db = NS.app.db
        local displaced, owner = NS.Gamepad.BindingOwner(db, key)
        local alias = type(db.padMacro) == "table" and key == db.padMacro.key and db.padMacro.slot
        if picker and not settingsSlot and (owner == MASTER_BINDING or alias) then
            return nil, "padPickerBind"
        end
        if not SetOverrideBindingClick or not ClearOverrideBindings or (not target and not SetOverrideBinding)
            or not SecureHandlerWrapScript or not RegisterStateDriver then return nil, "bindingInactive" end
        local message = L("padReplace"):format(NS.Gamepad.Icon(key), bindingActionName(command))
        if owner and owner ~= command or alias then
            message = L("bindingConflict"):format(NS.Gamepad.Icon(key),
                alias and "Next!" or bindingActionName(owner), bindingActionName(command))
        end
        return {key=key, focused=focused, command=command, field=field, previous=db[field],
            settingsSlot=settingsSlot, owner=nativeAction, displaced=displaced, alias=alias, message=message}
    end
    local owner, active = GetBindingAction(key), GetBindingAction(key, true)
    if not NS.Core.Readable(owner) or not NS.Core.Readable(active)
        or (active and active ~= "" and active ~= owner) then return nil, "bindingInactive" end
    if picker and owner == MASTER_BINDING then return nil, "padPickerBind" end
    local first, second = GetBindingKey(command)
    -- Keep both bindings when a free slot is available. If full, prefer
    -- replacing a controller key and show the pending change before saving.
    local slot = 2
    if not first or key == first or (second and key ~= second and gamePadKey(first)) then slot = 1 end
    local plan = {key=key, focused=focused, command=command, owner=owner, slot=slot, first=first, second=second}
    local previous = ({first, second})[slot]
    if owner and owner ~= "" and owner ~= command then
        plan.message = L("bindingConflict"):format(NS.Gamepad.Icon(key), bindingActionName(owner), bindingActionName(command))
    end
    if previous and previous ~= key then
        local change = NS.Gamepad.Icon(previous) .. "  →  " .. NS.Gamepad.Icon(key)
        plan.message = (plan.message or bindingActionName(command)) .. "\n" .. change
    end
    return plan
end

function UI.ApplyPadBinding(app, plan)
    if InCombatLockdown() then return false, "commandCombat" end
    local current = UI.PlanPadBinding(plan.key, plan.focused, plan.settingsSlot)
    if not current or current.field ~= plan.field or current.previous ~= plan.previous
        or current.displaced ~= plan.displaced or current.alias ~= plan.alias
        or current.owner ~= plan.owner or current.first ~= plan.first or current.second ~= plan.second then
        return false, "bindingConflictChanged"
    end
    if plan.field then
        if not NS.Gamepad.Enabled() then return false, "bindingInactive" end
        if plan.displaced then app.db[plan.displaced] = nil end
        if plan.alias then app.db.padMacro = nil end
        app.db[plan.field] = plan.key
        NS.Gamepad.SyncShortcuts()
        return true
    end
    if plan.owner ~= plan.command and not setBindingSlot(app, plan.focused, plan.key, plan.slot, true) then
        return false, "bindingInactive"
    end
    if GetBindingAction(plan.key, true) ~= plan.command then return false, "bindingInactive" end
    return true
end

local function requestBindingSlot(button, app, focused, binding, slot, refresh)
    local command = bindingAction(focused)
    local oldAction = binding and GetBindingAction and GetBindingAction(binding)
    if not oldAction or oldAction == "" or oldAction == command then
        setBindingSlot(app, focused, binding, slot)
        refresh()
        return
    end
    -- Fail closed if a client cannot display its native confirmation dialog.
    if not StaticPopupDialogs or not StaticPopup_Show then return end
    local first, second = GetBindingKey(command)
    local pending = {button=button, app=app, focused=focused, slot=slot,
        binding=binding, oldAction=oldAction, command=command,
        first=first, second=second, refresh=refresh}
    UI.bindingConfirmation = pending
    local message = string.format(L("bindingConflict"), bindingText(binding),
        bindingActionName(oldAction), bindingActionName(command))
    StaticPopupDialogs[BINDING_CONFIRMATION] = {
        text="%s",
        button1=L("bindingReplace"), button2=CANCEL or L("masterMoveCancel"),
        timeout=0, whileDead=true, hideOnEscape=true,
        OnAccept=function(self, data)
            data = data or self.data
            if not data or UI.bindingConfirmation ~= data then return end
            UI.bindingConfirmation = nil
            local currentFirst, currentSecond = GetBindingKey(data.command)
            if InCombatLockdown() or GetBindingAction(data.binding) ~= data.oldAction
                or currentFirst ~= data.first or currentSecond ~= data.second then
                print("|cffffd100" .. L("title") .. ":|r " .. L("bindingConflictChanged"))
            else
                setBindingSlot(data.app, data.focused, data.binding, data.slot)
            end
            data.refresh()
        end,
        OnCancel=function()
            if UI.bindingConfirmation == pending then UI.bindingConfirmation = nil end
        end,
        OnHide=function()
            if UI.bindingConfirmation == pending then UI.bindingConfirmation = nil end
        end,
    }
    if not StaticPopup_Show(BINDING_CONFIRMATION, message, nil, pending) then
        UI.bindingConfirmation = nil
    end
end

-- The native settings screen temporarily owns the controller keys. Keep the
-- confirmation on our capture overlay so it never changes Blizzard's UI stack.
local function showPadConfirmation(capture, plan)
    local pad = NS.Gamepad
    local box = UI.padConfirmation
    if not box then
        box = CreateFrame("Frame", nil, capture.overlay, "BackdropTemplate")
        box:SetPoint("CENTER")
        box:SetSize(464, 138)
        box:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", tile=true, tileSize=16, edgeSize=16,
            insets={left=4, right=4, top=4, bottom=4}})
        box:SetBackdropColor(0.06, 0.06, 0.06, 1)
        box.text = box:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        box.text:SetPoint("CENTER", 0, 20)
        box.text:SetWidth(430)
        box.buttons = {}
        for i, key in ipairs({"PAD1", "PAD2", "PAD3"}) do
            local choice = key
            local button = CreateFrame("Button", nil, box, "UIMenuButtonStretchTemplate")
            button:SetSize(142, 25)
            button:SetScript("OnClick", function()
                local current = UI.bindingCapture
                if current and current.plan then current.choose(choice) end
            end)
            box.buttons[i] = button
        end
        UI.padConfirmation = box
    end
    capture.plan = plan
    box.text:SetText(plan.message)
    local count = plan.previous and 3 or 2
    for i, label in ipairs({L("bindingReplace"), CANCEL or L("masterMoveCancel"), L("padClear")}) do
        local button = box.buttons[i]
        button:ClearAllPoints()
        button:SetPoint("BOTTOM", box, "BOTTOM", (i-(count+1)/2)*146, 14)
        button:SetText(pad.Label("PAD"..i, label))
        button:SetShown(i <= count)
    end
    box:Show()
end

local function capturePadBinding(capture, app, focused, slot)
    local pad, button = NS.Gamepad, capture.button
    local _, _, field = bindingAction(focused, slot)
    capture.pad = field
    pad.SyncShortcuts()
    capture.choose = function(key)
        if capture ~= UI.bindingCapture then return end
        local plan = capture.plan
        if InCombatLockdown() or not pad.UseControllerBindings() or key == "PADBACK" or key == "PADFORWARD" then
            stopBindingCapture()
        elseif plan then
            if key == "PAD1" then
                local ok, err = UI.ApplyPadBinding(app, plan)
                if not ok then print("|cffffd100"..L("title")..":|r "..L(err):format(pad.Icon(plan.key))) end
            elseif key == "PAD3" and plan.previous then
                if app.db[field] == plan.previous then app.db[field] = nil end
            elseif key ~= "PAD2" then return end
            stopBindingCapture()
        else
            local chord = pad.Chord(key, button)
            local pending, err = UI.PlanPadBinding(chord, focused, slot)
            if pending and pending.field then
                showPadConfirmation(capture, pending)
            else
                print("|cffffd100"..L("title")..":|r "..L(err or "bindingInactive"):format(pad.Icon(chord)))
                stopBindingCapture()
            end
        end
    end
    pad.Capture(button, function(_, key)
        if not pad.Modifier(key) then capture.choose(key) end
        return false
    end, capture.choose)
end

local function beginBindingCapture(button, app, focused, slot, refresh, keepMasterKeys)
    if InCombatLockdown() then return end
    stopBindingCapture()
    UI.bindingCapture = {button=button, refresh=refresh,
        onClick=button:GetScript("OnClick"), onMouseWheel=button:GetScript("OnMouseWheel"),
        mouseWheelEnabled=button.IsMouseWheelEnabled and button:IsMouseWheelEnabled() or false}
    button.listening = true
    button:SetText(L("pressKey"))
    button:EnableKeyboard(true)
    button:SetPropagateKeyboardInput(false)
    button:SetScript("OnKeyDown", function(self, key)
        local capture = UI.bindingCapture
        if capture and capture.pad then
            -- Physical controller input is handled by OnGamePadButtonDown/Up.
            if gamePadKey(key) then return end
            if key == "ESCAPE" then stopBindingCapture(); return end
            if capture.plan then
                if key == "ENTER" then capture.choose("PAD1") end
                return
            end
            if (key == "DELETE" or key == "BACKSPACE") and app.db[capture.pad] then
                if not InCombatLockdown() then app.db[capture.pad] = nil end
                stopBindingCapture()
                return
            end
        end
        if key == "LSHIFT" or key == "RSHIFT" or key == "SHIFT"
            or key == "LCTRL" or key == "RCTRL" or key == "CTRL"
            or key == "LALT" or key == "RALT" or key == "ALT" then return end
        local assign = not InCombatLockdown() and key ~= "ESCAPE" and key ~= "UNKNOWN"
        local binding
        if assign then
            if gamePadKey(key) and type(CreateKeyChordStringUsingMetaKeyState) == "function" then
                binding = CreateKeyChordStringUsingMetaKeyState(key)
            elseif key ~= "DELETE" and key ~= "BACKSPACE" then
                binding = (IsControlKeyDown() and "CTRL-" or "")
                    .. (IsAltKeyDown() and "ALT-" or "")
                    .. (IsShiftKeyDown() and "SHIFT-" or "") .. key
            end
        end
        stopBindingCapture()
        if assign and binding and keepMasterKeys then
            local first, second = GetBindingKey(MASTER_BINDING)
            if binding == first or binding == second then
                if UIErrorsFrame then UIErrorsFrame:AddMessage(L("tutorialPickerBind"), 1, 0.35, 0.2) end
                return
            end
        end
        if assign then requestBindingSlot(self, app, focused, binding, slot, refresh) end
    end)
    -- As in Blizzard's custom binding controls, mouse input needs explicit
    -- click registration and conversion to BUTTONn. Keep LMB/RMB for cancel.
    -- Capture on release so the opening click cannot bind itself or reopen
    -- capture after a mouse assignment has restored the original handler.
    button:RegisterForClicks("AnyUp")
    button:SetScript("OnClick", function(self, mouseButton)
        local key
        if mouseButton == "LeftButton" or mouseButton == "RightButton" then
            key = "ESCAPE"
        elseif mouseButton == "MiddleButton" then
            key = "BUTTON3"
        else
            local index = type(mouseButton) == "string" and mouseButton:match("^Button(%d+)$")
            index = tonumber(index)
            if index and index >= 4 and index <= 31 then key = "BUTTON" .. index end
        end
        if key then self:GetScript("OnKeyDown")(self, key) end
    end)
    button:EnableMouseWheel(true)
    button:SetScript("OnMouseWheel", function(self, delta)
        if delta ~= 0 then
            self:GetScript("OnKeyDown")(self, delta > 0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN")
        end
    end)
    -- Mouse events only reach the frame under the cursor. A temporary ordinary
    -- overlay receives them anywhere without modifying Blizzard input handlers.
    if not UI.bindingOverlay then
        local overlay = CreateFrame("Button", nil, UIParent)
        overlay:SetAllPoints(UIParent)
        overlay:SetFrameStrata("TOOLTIP")
        overlay:SetFrameLevel(1000)
        overlay:EnableMouse(true)
        overlay:EnableMouseWheel(true)
        overlay:RegisterForClicks("AnyUp")
        overlay:SetScript("OnHide", function()
            if UI.bindingCapture and UI.bindingCapture.overlay == overlay then stopBindingCapture() end
        end)
        UI.bindingOverlay = overlay
    end
    local overlay = UI.bindingOverlay
    UI.bindingCapture.overlay = overlay
    local mouseClick, mouseWheel = button:GetScript("OnClick"), button:GetScript("OnMouseWheel")
    overlay:SetScript("OnClick", function(_, mouseButton) mouseClick(button, mouseButton) end)
    overlay:SetScript("OnMouseWheel", function(_, delta) mouseWheel(button, delta) end)
    overlay:Show()
    if button.EnableGamePadButton and NS.Gamepad.UseControllerBindings() then
        capturePadBinding(UI.bindingCapture, app, focused, slot)
    else
        setGamePadCapture(button, true)
    end
    if not button.questTargetsHideHook then
        button.questTargetsHideHook = true
        button:HookScript("OnHide", function(self)
            if UI.bindingCapture and UI.bindingCapture.button == self then stopBindingCapture() end
            if UI.bindingConfirmation and UI.bindingConfirmation.button == self then cancelBindingConfirmation() end
        end)
    end
end

function UI.BeginTutorialBinding(button, app, action, refresh)
    beginBindingCapture(button, app, action, 1, refresh, action == "picker")
end

function UI.TutorialBindingText(action)
    local command = bindingAction(action)
    local first, second = GetBindingKey(command)
    local binding = first or second
    return binding and bindingText(binding) or L("tutorialAssign"), binding ~= nil
end

function UI.MasterBindingLabels()
    local first, second = GetBindingKey(MASTER_BINDING)
    local db = NS.app.db
    if db and NS.Gamepad.Enabled() then
        local a = type(db.padMaster) == "string" and NS.Gamepad.Icon(db.padMaster)
        local b = type(db.padMaster2) == "string" and NS.Gamepad.Icon(db.padMaster2)
        if a or b then return a or b, (a and b) or (first and bindingText(first)) end
    end
    return first and bindingText(first), second and bindingText(second)
end

function UI.RefreshControllerBindings(app)
    stopBindingCapture()
    if UI.settings then UI.UpdateSettings(app) end
    for _, entry in ipairs(UI.nativeButtons or {}) do
        local row = entry.initializer.row
        if row then row:RefreshBindings() end
    end
end

function UI.ToggleFocus(app, entry)
    if InCombatLockdown() or not entry or not entry.questID then return end
    if app.db.focusQuestID == entry.questID then
        app.db.focusQuestID = nil
    else
        app.db.focusQuestID = entry.questID
    end
    UI.RenderRows(app)
    UI.RenderFocus(app)
    if NS.EllesmereTracker then NS.EllesmereTracker.UpdateFocusMarks(app) end
    NS.FlareUITracker.UpdateFocusMarks(app)
    NS.OneMoreQuestTracker.UpdateFocusMarks(app)
    NS.DaylightUITracker.UpdateFocusMarks(app)
    NS.QuestonTracker.UpdateFocusMarks(app)
    if NS.QuestieTracker and NS.QuestieTracker.UpdateFocusMarks then
        NS.QuestieTracker.UpdateFocusMarks(app)
    end
end

function UI.CreateFocusMark(parent, anchor, size)
    local mark = parent:CreateTexture(nil, "OVERLAY")
    local atlas = "UI-QuestPoi-InnerGlow"
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then
        mark:SetAtlas(atlas)
    else
        -- Same highlight sprite as Blizzard's POIButtonTemplate on older clients.
        mark:SetTexture("Interface\\WorldMap\\UI-QuestPoi-NumberIcons")
        mark:SetTexCoord(0.625, 0.75, 0.375, 0.5)
    end
    mark:SetBlendMode("ADD")
    mark:SetPoint("CENTER", anchor, "CENTER", 0, 0)
    mark:SetSize(size, size)
    mark:Hide()
    return mark
end

local function setChromeAlpha(alpha)
    for _, region in ipairs(UI.chrome or {}) do region:SetAlpha(alpha) end
    UI.chromeAlpha = alpha
end

local function setTransparencyControlsShown(shown)
    UI.transparencyControlsShown = shown
    UI.trackerToolbar:SetAlpha(shown and 1 or 0)
    UI.search:EnableMouse(shown)
    UI.nearbyFilter:EnableMouse(shown)
    UI.addCurrentMob:EnableMouse(shown)
    UI.addMobByName:EnableMouse(shown)
    UI.transparencyButton:SetAlpha(shown and 1 or 0)
    UI.settingsButton:SetAlpha(shown and 1 or 0)
end

local function overTransparencyControls()
    if UI.transparencyControlsShown and UI.search:HasFocus() then return true end
    local frame = UI.frame
    local left, top = frame:GetLeft(), frame:GetTop()
    if not left or not top then return false end
    local scale = frame:GetEffectiveScale()
    local x, y = GetCursorPosition()
    x, y = x / scale, y / scale
    -- Cover the title and search rows even when their controls are invisible.
    return x >= left and x <= left + frame:GetWidth() and y <= top and y >= top - 56
end

local function scheduleTransparencyHide(app)
    UI.transparencyTimer = (UI.transparencyTimer or 0) + 1
    local timer = UI.transparencyTimer
    if not app.db.transparencyMode then return end
    C_Timer.After(2, function()
        if timer == UI.transparencyTimer and app.db.transparencyMode
            and UI.transparencyButton and not overTransparencyControls() then
            setTransparencyControlsShown(false)
        end
    end)
end

local function pollTransparency()
    local dragAlpha = UI.drag:IsMouseOver() and 0.1 or 0
    if UI.dragHint:GetAlpha() ~= dragAlpha then UI.dragHint:SetAlpha(dragAlpha) end
    local resizeAlpha = UI.resizeGrip and UI.resizeGrip:IsMouseOver() and 1 or 0
    if UI.resizeGrip and UI.resizeGrip:GetAlpha() ~= resizeAlpha then UI.resizeGrip:SetAlpha(resizeAlpha) end
    local over = overTransparencyControls()
    if over == UI.transparencyOver then return end
    UI.transparencyOver = over
    if over then
        UI.transparencyTimer = (UI.transparencyTimer or 0) + 1
        setTransparencyControlsShown(true)
    else
        scheduleTransparencyHide(NS.app)
    end
end

function UI.UpdateTransparency(app)
    if not UI.frame then return end
    local alpha = app.db.transparencyMode and 0 or 1
    if UI.chromeAlpha ~= alpha then setChromeAlpha(alpha) end
    local visible = UI.frame:IsVisible()
    UI.frame:SetScript("OnUpdate", visible and app.db.transparencyMode and pollTransparency or nil)
    local over = visible and overTransparencyControls()
    UI.transparencyTimer = (UI.transparencyTimer or 0) + 1
    setTransparencyControlsShown(not app.db.transparencyMode or over)
    if UI.dragHint then
        UI.dragHint:SetAlpha(app.db.transparencyMode and UI.drag:IsMouseOver() and 0.1 or 0)
    end
    if UI.resizeGrip then UI.resizeGrip:SetAlpha((not app.db.transparencyMode or UI.resizeGrip:IsMouseOver()) and 1 or 0) end
    if UI.transparencyButton then
        UI.transparencyButton:GetNormalTexture():SetDesaturated(not app.db.transparencyMode)
        UI.transparencyOver = app.db.transparencyMode and over
    end
end

local function label(parent, x, y, width, font)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
    text:SetPoint("TOPLEFT", x, y)
    text:SetWidth(width)
    text:SetJustifyH("LEFT")
    return text
end

local function button(parent, text, width, callback)
    local frame = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    frame:SetSize(width, 22)
    frame:SetText(text)
    frame:SetScript("OnClick", callback)
    return frame
end

function UI.ShowDatabaseNotice(url)
    if UI.databaseNotice then return end
    local notice = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    UI.databaseNotice = notice
    notice:Hide()
    notice:SetFrameStrata("DIALOG")
    notice:SetPoint("TOP", UIParent, "TOP", 0, -96)
    notice:SetSize(460, 180)
    notice:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", tile=true, tileSize=16, edgeSize=16,
        insets={left=4, right=4, top=4, bottom=4}})
    notice:SetBackdropColor(0.06, 0.06, 0.06, 1)
    notice.title = label(notice, 20, -18, 420, "GameFontNormalLarge")
    notice.title:SetText(L("dbInstallForeverTitle"))
    local detailTop = 28 + math.max(18, notice.title:GetStringHeight() or 0)
    notice.detail = label(notice, 20, -detailTop, 420, "GameFontHighlight")
    notice.detail:SetText(L("dbInstallForeverText"))
    notice:SetHeight(detailTop + math.max(48, notice.detail:GetStringHeight() or 0) + 92)

    local edit = CreateFrame("EditBox", nil, notice, "InputBoxTemplate")
    notice.editBox = edit
    edit:SetAutoFocus(false)
    edit:SetSize(410, 24)
    edit:SetPoint("BOTTOM", 0, 54)
    edit:SetText(url)
    local function dismiss()
        notice:UnregisterEvent("PLAYER_STARTED_MOVING")
        if edit:HasFocus() then edit:ClearFocus() end
        notice:Hide()
    end
    edit:SetScript("OnEscapePressed", dismiss)
    edit:SetScript("OnEnterPressed", dismiss)
    notice.selectLink = button(notice, L("selectLink"), 174, function()
        edit:SetText(url)
        edit:SetFocus()
        edit:HighlightText()
    end)
    notice.selectLink:SetPoint("BOTTOM", -92, 18)
    notice.ok = button(notice, OKAY or "OK", 174, dismiss)
    notice.ok:SetPoint("BOTTOM", 92, 18)
    -- Let controller users continue without binding a button to this notice.
    notice:RegisterEvent("PLAYER_STARTED_MOVING")
    notice:SetScript("OnEvent", function()
        if NS.Gamepad.Enabled() then dismiss() end
    end)
    notice:Show()
end

local function setTrackerIconTextures(control, atlas, pressedAtlas, fallback, pressedFallback)
    local getAtlas = C_Texture and C_Texture.GetAtlasInfo or GetAtlasInfo
    if atlas and getAtlas and getAtlas(atlas) then
        control:SetNormalAtlas(atlas)
        control:SetPushedAtlas(pressedAtlas and getAtlas(pressedAtlas) and pressedAtlas or atlas)
    else
        control:SetNormalTexture(fallback)
        control:SetPushedTexture(pressedFallback or fallback)
    end
end

local function trackerIcon(parent, key, atlas, fallback, callback, pressedAtlas)
    local control = CreateFrame("Button", nil, parent)
    control:SetSize(24, 24)
    control.tooltipKey = key
    if not NS.MyTargets.StyleActionGlyph(control, fallback) then
        setTrackerIconTextures(control, atlas, pressedAtlas, fallback)
        control:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    end
    control:SetScript("OnClick", callback)
    control:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L(self.tooltipKey))
        if self.hintKey then GameTooltip:AddLine(L(self.hintKey), 1, 1, 1, true) end
        if self.statusHint then GameTooltip:AddLine(self.statusHint, 1, 0.82, 0, true) end
        GameTooltip:Show()
    end)
    control:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return control
end

local function questSearchText(text)
    return NS.Core.NameKey(NS.Core.Clean(text))
end

local function questNamesMatch(names, query)
    if not names then return false end
    for _, name in ipairs(names) do
        if questSearchText(name):find(query, 1, true) then return true end
    end
    return false
end

local function questZoneState(app)
    return app.searchCollapsedQuestZones or app.db.collapsedQuestZones
end

local function setQuestScrollOffset(app, offset)
    if InCombatLockdown() then return end
    local row = math.floor(offset + 0.5)
    if row ~= (app.scrollOffset or 0) then
        app.scrollOffset = row
        UI.RenderRows(app)
    end
end

local function questContrastBackground(parent)
    local background = parent:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(parent)
    background:SetColorTexture(0.018, 0.018, 0.018, 1)
    background:Hide()
    return background
end

local function personalTargetsCollapsed(app)
    if app.searchCollapsedQuestZones then return app.searchCollapsedPersonal end
    return app.db.myTargetsCollapsed
end

local function setPersonalTargetsCollapsed(app, collapsed)
    if app.searchCollapsedQuestZones then app.searchCollapsedPersonal = collapsed
    else app.db.myTargetsCollapsed = collapsed end
end

local function setAllQuestZones(app, collapsed)
    if InCombatLockdown() then return end
    local zones = questZoneState(app)
    for _, zone in ipairs(app.questZoneKeys or {}) do
        zones[zone] = collapsed
    end
    if app.hasPersonalRows then setPersonalTargetsCollapsed(app, collapsed) end
    app.scrollOffset = 0
    UI.Render(app)
end

local function checkbox(parent, caption, callback)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetSize(26, 26)
    check:SetScript("OnClick", callback)
    local title = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    title:SetPoint("LEFT", check, "RIGHT", 8, 0)
    title:SetText(caption)
    check.caption = title
    return check
end

local feedbackButtons = {
    {"master", "feedbackMaster"}, {"restedXP", "feedbackRestedXP"},
    {"itemTree", "feedbackItemTree"}, {"rare", "feedbackRareScanner"},
    {"focus", "feedbackFocus"}, {"questList", "window"},
    {"myTargets", "myTargetsTitle"},
    {"questie", "feedbackQuestie"}, {"ellesmere", "feedbackEllesmere"},
}

local function feedbackChoices()
    local choices = {L("feedbackNone"), L("feedbackRaidMarker")}
    if NS.Core.PingAvailable() then choices[3] = L("feedbackPing") end
    return choices
end

local function feedbackDescription()
    local text = L("targetFeedbackLimitTip")
    if NS.Core.PingAvailable() then text = text .. "\n\n" .. L("targetFeedbackChatTip") end
    return text
end

function UI.Create(app)
    local frame = CreateFrame("Frame", "QuestTargetsFrame", UIParent, "DefaultPanelFlatTemplate")
    UI.frame = frame
    frame:SetSize(UI.WindowDimension(app.db.menuWidth, 282, 282, 700),
        UI.WindowDimension(app.db.menuHeight, 354, 198, 900))
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame.TitleContainer.TitleText:SetText(L("window"))
    NineSliceUtil.ApplyLayoutByName(frame.NineSlice, "ButtonFrameTemplateNoPortrait")
    frame:SetScale(math.min(1, UIParent:GetHeight() / 410) * app.db.menuScale)
    UI.RestorePosition(app.db)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButtonNoScripts")
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", -6, -1)
    UI.closeButton = close
    close:SetScript("OnClick", function() app:Toggle() end)
    -- A guarded drag region: the panel becomes protected through its secure children.
    local drag = CreateFrame("Frame", nil, frame)
    UI.drag = drag
    drag:SetPoint("TOPLEFT", 8, 0)
    drag:SetPoint("TOPRIGHT", -30, 0)
    drag:SetHeight(23)
    drag:SetFrameLevel(511)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    UI.dragHint = drag:CreateTexture(nil, "BACKGROUND")
    UI.dragHint:SetAllPoints()
    UI.dragHint:SetColorTexture(0.9, 0.75, 0.3, 1)
    UI.dragHint:SetAlpha(0)
    drag:SetScript("OnDragStart", function()
        if not InCombatLockdown() then frame:StartMoving(); UI.moving = true end
    end)
    drag:SetScript("OnDragStop", function()
        UI.StopMoving(app.db)
        if app.dirty then app:Schedule() end
    end)
    frame:HookScript("OnShow", function()
        UI.UpdateTransparency(app)
        if app.renderedProximityRevision and app.db.trackerNearbyOnly and not InCombatLockdown() then
            NS.Proximity.Sample()
            local revision = NS.Proximity.QuestRevision()
            if app.renderedProximityRevision ~= revision then
                UI.Render(app)
                app.renderedProximityRevision = revision
            end
        end
    end)
    frame:HookScript("OnHide", function()
        frame:SetScript("OnUpdate", nil)
        UI.transparencyTimer = (UI.transparencyTimer or 0) + 1
        UI.transparencyOver = nil
        if app.db.transparencyMode then
            UI.search:ClearFocus()
            setTransparencyControlsShown(false)
        end
    end)

    UI.transparencyButton = CreateFrame("Button", nil, frame)
    UI.transparencyButton:SetSize(20, 20)
    UI.transparencyButton:SetPoint("TOPLEFT", 10, -1)
    UI.transparencyButton:SetFrameLevel(512) -- above the title drag region
    UI.transparencyButton:SetNormalTexture("Interface\\AddOns\\QuestTargets\\Textures\\TransparencyEye")
    UI.transparencyButton:SetPushedTexture("Interface\\AddOns\\QuestTargets\\Textures\\TransparencyEye")
    UI.transparencyButton:SetScript("OnClick", function()
        app.db.transparencyMode = not app.db.transparencyMode
        UI.UpdateTransparency(app)
        UI.UpdateSettings(app)
    end)
    UI.transparencyButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L("transparencyMode"))
        GameTooltip:AddLine(L("transparencyIconTip"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    UI.transparencyButton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local toolbar = CreateFrame("Frame", nil, frame)
    toolbar:SetAllPoints(frame)
    UI.trackerToolbar = toolbar
    UI.collapseZones = trackerIcon(toolbar, "collapseQuestZones", nil, 130821, function()
        setAllQuestZones(app, not UI.collapseZones.allCollapsed or nil)
    end)
    UI.collapseZones:SetPoint("TOPLEFT", 10, -29)
    UI.filter = trackerIcon(toolbar, "all", "ui-questtrackerbutton-filter",
        "Interface\\Icons\\INV_Misc_Spyglass_03", function() app:ToggleFilter() end, "ui-questtrackerbutton-filter-pressed")
    UI.filter:SetPoint("TOPRIGHT", -12, -29)
    UI.filter.hintKey = "questFilterIconTip"
    UI.nearbyFilter = trackerIcon(toolbar, "trackerShowNearby", "ui-hud-minimap-tracking-up", 136460, function()
        if InCombatLockdown() then return end
        app.db.trackerNearbyOnly = not app.db.trackerNearbyOnly
        if app.db.trackerNearbyOnly then NS.Proximity.Sample() end
        app.scrollOffset = 0
        UI.Render(app)
        if GameTooltip:IsOwned(UI.nearbyFilter) then UI.nearbyFilter:GetScript("OnEnter")(UI.nearbyFilter) end
    end, "ui-hud-minimap-tracking-down")
    UI.nearbyFilter:SetPoint("RIGHT", UI.filter, "LEFT", -3, 0)
    UI.collapseZones:Hide()
    local getTemplate = C_XMLUtil and C_XMLUtil.GetTemplateInfo
    local searchTemplate = not getTemplate or getTemplate("SearchBoxTemplate") ~= nil
    UI.search = CreateFrame("EditBox", "QuestTargetsQuestSearch", toolbar,
        searchTemplate and "SearchBoxTemplate" or "InputBoxTemplate")
    UI.search:SetAutoFocus(false)
    UI.search:SetHeight(20)
    UI.search:SetMaxLetters(120)
    UI.addCurrentMob = trackerIcon(toolbar, "myTargetsAddCurrent", nil, NS.MyTargets.addIcon, QuestTargets_AddCurrentTarget)
    UI.addCurrentMob:SetPoint("RIGHT", UI.nearbyFilter, "LEFT", -3, 0)
    UI.addCurrentMob.hintKey = "myTargetsAddCurrentTip"
    UI.addMobByName = trackerIcon(toolbar, "myTargetsAddByName", nil, "Interface\\Buttons\\UI-GuildButton-PublicNote-Up",
        function() NS.MyTargets.Prompt(app) end)
    UI.addMobByName:SetPoint("RIGHT", UI.addCurrentMob, "LEFT", -3, 0)
    UI.addMobByName.hintKey = "myTargetsNamePrompt"
    if not searchTemplate then
        UI.search:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
        UI.search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    end
    UI.search:HookScript("OnTextChanged", function(self)
        local query = questSearchText(self:GetText())
        if query == (app.questSearch or "") then return end
        app.questSearch = query
        app.searchCollapsedQuestZones = query ~= "" and {} or nil
        app.searchCollapsedPersonal = nil
        app.scrollOffset = 0
        if not InCombatLockdown() then UI.Render(app) end
    end)
    UI.rows, UI.zoneHeaders = {}, {}
    local rowHeight = UI.TRACKER_ROW_HEIGHT
    for index = 1, 20 do
        local row = CreateFrame("Button", "QuestTargetsTarget" .. index, frame, "SecureActionButtonTemplate")
        row:SetPoint("TOPLEFT", 10, -62 - (index - 1) * rowHeight)
        row:SetSize(238, rowHeight - 2)
        row.contrastBackground = questContrastBackground(row)
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta) UI.ScrollQuests(app, -delta) end)
        row:RegisterForClicks("AnyUp")
        row:SetAttribute("useOnKeyDown", false)
        row:SetAttribute("type1", "macro")
        row:SetScript("PreClick", function(self, mouseButton, down)
            if InCombatLockdown() and mouseButton == "LeftButton" and not down then
                NS.Core.PrepareDeadTargetSound(self:GetAttribute("macrotext1"), app.db)
            end
            if mouseButton ~= "LeftButton" or down or InCombatLockdown() then return end
            NS.Core.PrepareQuestRowClick(self, app, self.feedback)
        end)
        row:SetScript("PostClick", function(self, mouseButton, down)
            if down then return end
            if mouseButton == "RightButton" then
                if self.entry and self.entry.personal then return end
                if self.icon:IsMouseOver() then
                    UI.ToggleFocus(app, self.entry)
                else
                    UI.OpenQuest(self.entry)
                end
                return
            end
            if mouseButton and mouseButton ~= "LeftButton" then return end
            if InCombatLockdown() then return end
            NS.Core.RecordClickResult()
            self:SetAttribute("macrotext1", (NS.Core.EntryMacro(self.entry, NS.Core.TargetFeedbackSettings(app.db, self.feedback))))
        end)
        -- The button owns both compass textures, so
        -- its pushed state also works for a secure click during combat.
        UI.SetTargetButtonTextures(row)
        row.icon = row:GetNormalTexture()
        row.icon:ClearAllPoints()
        row.icon:SetSize(18, 18)
        row.icon:SetPoint("LEFT", 1, 0)
        row.pushedIcon = row:GetPushedTexture()
        row.pushedIcon:ClearAllPoints()
        row.pushedIcon:SetSize(17, 17)
        row.pushedIcon:SetPoint("LEFT", 2, -1)
        row.focusMark = UI.CreateFocusMark(row, row.icon, 23)
        row:SetHighlightAtlas("UI-QuestPoi-InnerGlow")
        local highlight = row:GetHighlightTexture()
        highlight:ClearAllPoints()
        highlight:SetPoint("CENTER", row.icon, "CENTER", 0, 0)
        highlight:SetSize(23, 23)
        row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        row.nameText:SetPoint("LEFT", row.icon, "RIGHT", 5, 0)
        row.nameText:SetHeight(16)
        row.nameText:SetJustifyH("LEFT")
        if row.nameText.SetWordWrap then row.nameText:SetWordWrap(false) end
        row.detail = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.detail:SetPoint("RIGHT", row, "RIGHT", -3, 0)
        row.detail:SetJustifyH("RIGHT")
        row.removePersonal = trackerIcon(row, "myTargetsRemove", nil, NS.MyTargets.removeIcon, function()
            if row.entry and row.entry.personal then NS.MyTargets.Remove(app, row.entry.name) end
        end)
        row.removePersonal:SetSize(20, 20)
        row.removePersonal:SetPoint("RIGHT", -2, 0)
        row.removePersonal:Hide()
        row:SetScript("OnEnter", function(self) UI.Tooltip(self) end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row:Hide()
        UI.rows[index] = row

        local header = CreateFrame("Button", nil, frame)
        header:SetPoint("TOPLEFT", 10, -62 - (index - 1) * rowHeight)
        header:SetSize(238, rowHeight - 2)
        header.contrastBackground = questContrastBackground(header)
        header.caption = label(header, 3, -4, 235, "GameFontNormal")
        header:EnableMouseWheel(true)
        header:SetScript("OnMouseWheel", function(_, delta) UI.ScrollQuests(app, -delta) end)
        header:SetScript("OnClick", function(self)
            if InCombatLockdown() then return end
            if self.personalHeader then
                setPersonalTargetsCollapsed(app, not personalTargetsCollapsed(app) or nil)
            elseif self.zoneKey ~= nil then
                local collapsed = questZoneState(app)
                collapsed[self.zoneKey] = not collapsed[self.zoneKey] or nil
            end
            UI.Render(app)
        end)
        header:Hide()
        UI.zoneHeaders[index] = header
    end
    UI.empty = label(frame, 14, -112, 234, "GameFontHighlight")
    UI.empty:SetJustifyH("CENTER")
    UI.empty:SetHeight(100)
    UI.minimalQuestScroll = getTemplate and getTemplate("MinimalScrollBar") ~= nil
    if UI.minimalQuestScroll then
        UI.scrollbar = CreateFrame("EventFrame", "QuestTargetsQuestScrollBar", frame, "MinimalScrollBar")
        UI.scrollbar:SetPoint("TOPRIGHT", -18, -59)
        UI.scrollbar:RegisterCallback("OnScroll", function(_, position)
            if not UI.updatingQuestScroll then setQuestScrollOffset(app, position * (app.questScrollRange or 0)) end
        end, frame)
    else
        UI.scrollbar = CreateFrame("Slider", "QuestTargetsQuestScrollBar", frame, "UIPanelScrollBarTemplate")
        -- The inherited handler needs a ScrollFrame. This window scrolls by rows.
        UI.scrollbar:SetScript("OnValueChanged", function(_, value) setQuestScrollOffset(app, value) end)
        UI.scrollbar:SetPoint("TOPRIGHT", -10, -82)
        UI.scrollbar:SetMinMaxValues(0, 0)
        UI.scrollbar:SetValueStep(1)
    end
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta) UI.ScrollQuests(app, -delta) end)
    UI.settingsButton = trackerIcon(frame, "settings", "questlog-icon-setting", 851903, function() UI.Settings(app) end)
    UI.settingsButton:SetSize(20, 20)
    UI.settingsButton:SetPoint("LEFT", UI.transparencyButton, "RIGHT", 8, 0)
    UI.settingsButton:SetFrameLevel(512)
    UI.CreateResizeGrip(app)
    UI.chrome = {}
    for _, region in ipairs({frame:GetRegions()}) do UI.chrome[#UI.chrome + 1] = region end
    local function addChrome(region)
        if region then UI.chrome[#UI.chrome + 1] = region end
    end
    addChrome(frame.Bg)
    addChrome(frame.NineSlice)
    addChrome(frame.TitleContainer)
    addChrome(frame.FrameGlow)
    addChrome(frame.FocusJumpHint)
    addChrome(frame.LeftJumpHint)
    addChrome(frame.RightJumpHint)
    addChrome(close)
    addChrome(UI.scrollbar)
    addChrome(UI.resizeGrip)
    UI.chromeAlpha = 1
    frame:SetShown(not app.db.hidden)
    UI.UpdateTransparency(app)
end

function UI.FeedbackLink()
    if not StaticPopupDialogs or not StaticPopup_Show then return end
    if not UI.feedbackQR then
        local frame = CreateFrame("Frame", nil, UIParent)
        frame:SetSize(280, 328)
        frame.code = frame:CreateTexture(nil, "ARTWORK")
        frame.code:SetTexture("Interface\\AddOns\\QuestTargets\\Textures\\FeedbackQR")
        frame.code:SetSize(256, 256)
        frame.code:SetPoint("TOP", frame, "TOP", 0, -4)
        frame.hint = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        frame.hint:SetPoint("TOP", frame.code, "BOTTOM", 0, -8)
        frame.hint:SetSize(280, 56)
        frame.hint:SetJustifyH("CENTER")
        frame:Hide()
        UI.feedbackQR = frame
    end
    UI.feedbackQR.hint:SetText(L("feedbackLink"))
    local key = "QUESTTARGETS_FEEDBACK_LINK"
    local function selectText(self, text)
        local box = self.GetEditBox and self:GetEditBox() or self.editBox or self.EditBox
        if box then
            box:SetText(text)
            box:SetFocus()
            box:HighlightText()
        end
        return true
    end
    local function selectLink(self) return selectText(self, FEEDBACK_URL) end
    StaticPopupDialogs[key] = {
        text = L("feedbackQRHint"),
        button1 = L("selectLink"),
        button2 = OKAY or "OK",
        hasEditBox = true,
        editBoxWidth = 320,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
        OnShow = selectLink,
        OnAccept = selectLink,
        button3 = L("copyDiagnostics"),
        OnAlt = function(linkDialog)
            -- Capture only once the popup has a slot. Blizzard keeps these
            -- callbacks in a global table even after the popup has closed.
            local snapshot, form, closed
            local function selectForm(dialog)
                if form then return selectText(dialog, form) end
            end
            local function showReport(dialog)
                if closed then return end
                snapshot = snapshot or NS.Diagnostics.FeedbackSnapshot(NS.app)
                form = form or NS.Diagnostics.FeedbackFormText(snapshot)
                return selectForm(dialog)
            end
            local function clearReport(dialog)
                closed, form, snapshot = true, nil, nil
                local box = dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox or dialog.EditBox
                if box then box:SetText("") end
            end
            local copyKey = "QUESTTARGETS_COPY_DIAGNOSTICS"
            StaticPopupDialogs[copyKey] = {
                text = L("diagnosticsPreview"):format(L("diagnosticsForm"), L("diagnosticsFull")),
                hasEditBox = true,
                button1 = L("diagnosticsForm"), button2 = OKAY or "OK", button3 = L("diagnosticsFull"),
                editBoxWidth = 320, maxLetters = 16384, timeout = 0, whileDead = true, hideOnEscape = true,
                OnShow = showReport, OnAccept = selectForm, OnHide = clearReport,
                noCloseOnAlt = true,
                OnAlt = function(dialog) if snapshot then return selectText(dialog, snapshot) end end,
            }
            -- OnAlt runs before Blizzard closes the URL popup. Free its slot
            -- first so the next dialog can acquire focus even if all slots are in use.
            if linkDialog then linkDialog:Hide() end
            StaticPopup_Show(copyKey)
        end,
    }
    -- The native popup lays out the edit box and inserted frame together on
    -- all supported clients, and releases/hides the inserted frame on close.
    StaticPopup_Show(key, nil, nil, nil, UI.feedbackQR)
end

-- Settings controls use ordinary frames; protected targeting stays in Master.lua.
local function settingsSlider(parent, name, key, minimum, maximum, step, app)
    local control = CreateFrame("Frame", nil, parent)
    control:SetSize(330, 82)
    control.caption = label(control, 0, 0, 330, "GameFontNormal")
    control.caption:ClearAllPoints()
    control.caption:SetPoint("BOTTOMLEFT", control, "TOPLEFT", 0, -18)
    control.caption:SetPoint("BOTTOMRIGHT", control, "TOPRIGHT", 0, -18)
    control.caption:SetJustifyH("CENTER")
    local slider = CreateFrame("Slider", name, control, "OptionsSliderTemplate")
    control.slider = slider
    slider:SetPoint("TOPLEFT", 4, -26)
    slider:SetPoint("TOPRIGHT", -4, -26)
    slider:SetHeight(18)
    slider:SetMinMaxValues(minimum, maximum)
    slider:SetValueStep(step)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    local low, high, title = slider.Low or _G[name .. "Low"], slider.High or _G[name .. "High"], slider.Text or _G[name .. "Text"]
    if low then low:SetText(tostring(minimum)) end
    if high then high:SetText(tostring(maximum)) end
    if title then title:Hide() end
    local edit = CreateFrame("EditBox", nil, control, "InputBoxTemplate")
    control.edit = edit
    edit:SetSize(76, 22)
    edit:SetPoint("TOP", 0, -53)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(8)
    edit:SetJustifyH("CENTER")
    local function display(value)
        if not edit:HasFocus() then edit:SetText(string.format("%.2f", value):gsub("0+$", ""):gsub("%.$", "")) end
    end
    slider:SetScript("OnValueChanged", function(_, value)
        local rounded = math.max(minimum, math.min(maximum, math.floor(value / step + 0.5) * step))
        display(rounded)
        if control.updating or math.abs(rounded - app.db[key]) < 0.0001 then return end
        app.db[key] = rounded
        app:Schedule()
    end)
    function control:Refresh()
        self.updating = true
        self.slider:SetValue(app.db[key])
        display(app.db[key])
        self.updating = false
    end
    local function save(self)
        if control.saving then return end
        control.saving = true
        local value = tonumber(((self:GetText() or ""):gsub(",", ".")))
        self:ClearFocus()
        if value and value == value and value ~= math.huge and value ~= -math.huge then
            slider:SetValue(math.max(minimum, math.min(maximum, value)))
        end
        control:Refresh()
        control.saving = false
    end
    edit:SetScript("OnEnterPressed", save)
    edit:SetScript("OnEditFocusLost", save)
    edit:SetScript("OnEscapePressed", function(self)
        self:SetText(tostring(app.db[key]))
        self:ClearFocus()
        control:Refresh()
    end)
    return control
end

local function settingsBox(parent, key, y, height)
    local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    box:SetPoint("TOPLEFT", 8, y)
    box:SetPoint("TOPRIGHT", -8, y)
    box:SetHeight(height)
    box:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", tile=true, tileSize=16, edgeSize=16,
        insets={left=4, right=4, top=4, bottom=4}})
    box:SetBackdropColor(0.08, 0.08, 0.08, 0.65)
    box.heading = label(box, 16, -12, 400, "GameFontNormal")
    box.heading:ClearAllPoints()
    box.heading:SetPoint("BOTTOMLEFT", box, "TOPLEFT", 12, 6)
    box.heading:SetText(L(key))
    box.localeKey = key
    return box
end

local function place(control, parent, x, y)
    control:SetParent(parent)
    control:ClearAllPoints()
    control:SetPoint("TOPLEFT", x, y)
end

local function openIntroFromSettings(app)
    if InCombatLockdown() then return end
    UI.CloseSettings()
    NS.Tutorial.Open(app)
end

local function confirmMacroReset(app)
    if NS.MasterMacro.EditorOpen() then print(L("macroEditorOpen")); return end
    if InCombatLockdown() or not NS.MasterMacro.Available() or not StaticPopupDialogs or not StaticPopup_Show then return end
    if not NS.MasterMacro.CheckResetSlots(app) then return end
    local dialog = "NEXT_RESET_MACROS"
    StaticPopupDialogs[dialog] = {
        text=L("resetMacrosConfirm"), button1=L("resetMacros"), button2=CANCEL,
        timeout=0, whileDead=true, hideOnEscape=true,
        OnAccept=function()
            local failures, reason, created, waiting = NS.MasterMacro.ResetAll(app)
            if reason then print(L(reason)); return end
            if not failures then return end
            if #created > 0 then print(L("resetMacrosCreated"):format(table.concat(created, ", "))) end
            if #waiting > 0 then print(L("resetMacrosPending"):format(table.concat(waiting, ", "))) end
            if #failures > 0 then
                print(L("resetMacrosFailed"):format(table.concat(failures, ", ")))
            elseif #created == 0 and #waiting == 0 then
                print(L("resetMacrosDone"))
            end
        end,
    }
    StaticPopup_Show(dialog)
end

function UI.SelectSettingsTab(index)
    local panel = UI.settings
    if not panel or not panel.pages[index] then return end
    stopBindingCapture()
    UI.UpdateSettings(NS.app)
    panel.selectedTab = index
    for i, page in ipairs(panel.pages) do
        page.scroll:SetShown(i == index)
        panel.tabs[i]:SetEnabled(i ~= index)
        panel.tabs[i]:SetBackdropColor(i == index and 0.2 or 0.06, 0.06, 0.02, 0.9)
    end
end

function UI.LayoutSettings(app)
    local panel, master = UI.settings, UI.masterSettings
    panel.pages, panel.tabs, panel.groups = {}, {}, {}
    local keys = {"general", "targetMarkers", "buttons", "hotkeys"}
    local feedbackSpace = #feedbackButtons * 32
    local macroSpace = NS.MasterMacro.Available() and 32 or 0
    local pickerHeight = 48 + 30 * #pickerOptions
    local modulesTop = 266 + macroSpace + pickerHeight + 24
    local heights = {702, 308 + feedbackSpace, modulesTop + 1312, 460}
    panel.body = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    panel.body:SetPoint("TOPLEFT", 8, -78)
    panel.body:SetPoint("BOTTOMRIGHT", -8, 8)
    panel.body:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", tile=true, tileSize=16, edgeSize=16,
        insets={left=4, right=4, top=4, bottom=4}})
    panel.body:SetBackdropColor(0.06, 0.06, 0.06, 0.75)
    for index, key in ipairs(keys) do
        local tabIndex = index
        local tab = CreateFrame("Button", nil, panel, "BackdropTemplate")
        panel.tabs[index] = tab
        tab.localeKey = key
        tab:SetHeight(24)
        tab:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", tile=true, tileSize=16, edgeSize=12,
            insets={left=3, right=3, top=3, bottom=3}})
        tab:SetNormalFontObject("GameFontNormalSmall")
        tab:SetDisabledFontObject("GameFontHighlightSmall")
        tab:SetScript("OnEnter", function(self)
            if panel.selectedTab ~= tabIndex then self:SetBackdropColor(0.04, 0.22, 0.48, 0.95) end
        end)
        tab:SetScript("OnLeave", function(self)
            self:SetBackdropColor(panel.selectedTab == tabIndex and 0.2 or 0.06, 0.06, 0.02, 0.9)
        end)
        tab:SetText(L(key))
        tab:SetScript("OnClick", function() UI.SelectSettingsTab(tabIndex) end)
        local scroll = CreateFrame("ScrollFrame", "QuestTargetsSettingsScroll" .. index, panel, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", panel.body, "TOPLEFT", 8, -14)
        scroll:SetPoint("BOTTOMRIGHT", panel.body, "BOTTOMRIGHT", -28, 8)
        local content = index == 3 and master or CreateFrame("Frame", nil, scroll)
        content:SetParent(scroll)
        content:SetSize(540, heights[index])
        scroll:SetScrollChild(content)
        scroll:SetScript("OnSizeChanged", function(self, width)
            content:SetWidth(math.max(1, width))
        end)
        content:SetWidth(math.max(1, scroll:GetWidth()))
        panel.pages[index] = {scroll=scroll, content=content}
    end
    local general, markers, hotkeys = panel.pages[1].content, panel.pages[2].content, panel.pages[4].content
    place(panel.patchNotesButton, general, 20, -602)
    place(panel.introButton, general, 20, -631)
    place(panel.feedbackButton, general, 20, -660)
    local display = settingsBox(general, "display", -32, 125)
    local window = settingsBox(general, "questWindowSection", -191, 267)
    window.heading:SetPoint("BOTTOMRIGHT", window, "TOPRIGHT", -12, 6)
    local language = settingsBox(general, "language", -492, 102)
    local marking = settingsBox(markers, "targetMarkers", -32, 260 + feedbackSpace)
    local buttonDisplay = settingsBox(master, "display", -32, 210 + macroSpace)
    local picker = settingsBox(master, "pickerTitle", -266 - macroSpace, pickerHeight)
    local modules = settingsBox(master, "barModulesSection", -modulesTop, 390)
    local bar = settingsBox(master, "barAppearanceSection", -modulesTop - 414, 474)
    local trackers = settingsBox(master, "integrationSection", -modulesTop - 912, 369)
    local bindings = settingsBox(hotkeys, "hotkeys", -32, 418)
    panel.groups = {display, window, language, marking, buttonDisplay, picker, modules, bar, trackers, bindings}
    panel.displayText:Hide()
    panel.languageText:Hide()
    panel.hotkeysText:Hide()
    for i, control in ipairs({panel.menuToggle, panel.transparencyToggle}) do
        place(control, display, 18, -32 - (i-1)*30)
    end
    local displayControls = {panel.masterToggle}
    local moduleControls = {panel.masterModulesToggle, panel.myTargetsToggle, panel.polestarToggle,
        panel.followTheArrowToggle, panel.guidelimeToggle, panel.adventureGuideToggle, panel.wowProToggle, panel.openXPToggle}
    for _, option in ipairs(targetingOptions) do
        local controls = option.visibility and displayControls or moduleControls
        controls[#controls + 1] = panel[option.control]
    end
    displayControls[#displayControls + 1] = panel.tooltipToggle
    displayControls[#displayControls + 1] = panel.minimapToggle
    if macroSpace > 0 then
        panel.macroResetButton = button(buttonDisplay, L("resetMacros"), 224, function() confirmMacroReset(app) end)
        displayControls[#displayControls + 1] = panel.macroResetButton
    end
    moduleControls[#moduleControls + 1] = panel.rareScannerZoneToggle
    for i, control in ipairs(displayControls) do place(control, buttonDisplay, 18, -32 - (i-1)*30) end
    for i, key in ipairs(pickerOptions) do place(panel[key], picker, 18, -32 - (i-1)*30) end
    for i, control in ipairs(moduleControls) do place(control, modules, 18, -32 - (i-1)*30) end
    place(panel.questieTrackerToggle, trackers, 18, -32)
    place(panel.questieOffsetControl, trackers, 22, -62)
    place(panel.ellesmereToggle, trackers, 18, -150)
    place(panel.ellesmereOffsetControl, trackers, 22, -180)
    place(panel.flareUIToggle, trackers, 18, -238)
    place(panel.oneMoreQuestToggle, trackers, 18, -270)
    place(panel.daylightUIToggle, trackers, 18, -300)
    place(panel.questonToggle, trackers, 18, -330)
    place(master.orientationLabel, bar, 22, -38)
    place(master.orientationDropdown, bar, 176, -30)
    place(master.spacingControl, bar, 22, -152)
    master.spacingControl:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -22, -152)
    place(master.backgroundToggle, bar, 18, -236)
    place(master.borderToggle, bar, 18, -263)
    place(master.dividersToggle, bar, 18, -290)
    place(master.dividerStyleLabel, bar, 22, -326)
    place(master.dividerStyleDropdown, bar, 176, -318)
    place(master.lockToggle, bar, 18, -353)
    place(panel.scaleControl, window, 22, -31)
    place(panel.groupQuestZonesToggle, window, 18, -113)
    place(panel.questHighContrastToggle, window, 18, -143)
    place(panel.questContrastControl, window, 38, -177)
    panel.questContrastControl:SetPoint("TOPRIGHT", window, "TOPRIGHT", -22, -177)
    panel.scaleControl:SetPoint("TOPRIGHT", window, "TOPRIGHT", -22, -31)
    place(panel.languageDropdown, language, 2, -42)
    for index, control in ipairs(panel.feedbackControls) do
        place(control, marking, 18, -35 - (index - 1) * 32)
    end
    place(panel.soundToggle, marking, 18, -213 - feedbackSpace)
    place(panel.selection, marking, 18, -40 - feedbackSpace)
    for index, choice in ipairs(panel.icons) do
        place(choice, marking, 20 + ((index - 1) % 4)*85, -71 - feedbackSpace - math.floor((index-1)/4)* 60)
    end
    place(master.modernScaleControl, bar, 22, -70)
    master.modernScaleControl:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -22, -70)
    place(master.moveButton, bar, 18, -382)
    place(master.moveHelp, bar, 18, -412)
    master.moveHelp:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -18, -412)
    panel.bindingHeaders = {}
    for slot = 1, 2 do
        local header = label(bindings, 0, 0, 160, "GameFontNormalSmall")
        header:ClearAllPoints()
        panel.bindingHeaders[slot] = header
    end
    for index, row in ipairs({
        {panel.hotkey, panel.hotkey2}, {panel.focusHotkey, panel.focusHotkey2},
        {panel.itemTreeHotkey, panel.itemTreeHotkey2}, {panel.rareScannerHotkey, panel.rareScannerHotkey2},
        {panel.targetTrackerHotkey, panel.targetTrackerHotkey2},
        {panel.restedXPHotkey, panel.restedXPHotkey2},
        {panel.addCurrentMobHotkey, panel.addCurrentMobHotkey2},
        {panel.pickerHotkey, panel.pickerHotkey2},
    }) do
        local y = -58 - (index - 1) * 38
        for _, control in ipairs(row) do
            control:SetParent(bindings)
            control:ClearAllPoints()
            control:SetWidth(160)
        end
        row[2]:SetPoint("TOPRIGHT", bindings, "TOPRIGHT", -18, y)
        row[1]:SetPoint("TOPRIGHT", row[2], "TOPLEFT", 0, 0)
    end
    for slot, header in ipairs(panel.bindingHeaders) do
        header:SetPoint("BOTTOMLEFT", slot == 1 and panel.hotkey or panel.hotkey2, "TOPLEFT", 4, 5)
        header:SetText(L(slot == 1 and "bindingKey1" or "bindingKey2"))
    end
    panel.hotkeyAction = label(bindings, 18, -63, 210, "GameFontHighlight")
    panel.hotkeyAction:SetText(L("masterDefault"))
    panel.hotkeyAction:SetPoint("TOPRIGHT", panel.hotkey, "TOPLEFT", -12, -5)
    panel.focusHotkeyAction = label(bindings, 18, -101, 210, "GameFontHighlight")
    panel.focusHotkeyAction:SetText(L("focusHotkey"))
    panel.focusHotkeyAction:SetPoint("TOPRIGHT", panel.focusHotkey, "TOPLEFT", -12, -5)
    panel.itemTreeHotkeyAction = label(bindings, 18, -139, 210, "GameFontHighlight")
    panel.itemTreeHotkeyAction:SetText(L("itemTreeBinding"))
    panel.itemTreeHotkeyAction:SetPoint("TOPRIGHT", panel.itemTreeHotkey, "TOPLEFT", -12, -5)
    panel.rareScannerHotkeyAction = label(bindings, 18, -177, 210, "GameFontHighlight")
    panel.rareScannerHotkeyAction:SetText(L("rareScannerBinding"))
    panel.rareScannerHotkeyAction:SetPoint("TOPRIGHT", panel.rareScannerHotkey, "TOPLEFT", -12, -5)
    panel.targetTrackerHotkeyAction = label(bindings, 18, -215, 210, "GameFontHighlight")
    panel.targetTrackerHotkeyAction:SetText(L("targetTrackerBinding"))
    panel.targetTrackerHotkeyAction:SetPoint("TOPRIGHT", panel.targetTrackerHotkey, "TOPLEFT", -12, -5)
    panel.restedXPHotkeyAction = label(bindings, 18, -253, 210, "GameFontHighlight")
    panel.restedXPHotkeyAction:SetText(L("restedXPBinding"))
    panel.restedXPHotkeyAction:SetPoint("TOPRIGHT", panel.restedXPHotkey, "TOPLEFT", -12, -5)
    panel.addCurrentMobHotkeyAction = label(bindings, 18, -291, 210, "GameFontHighlight")
    panel.addCurrentMobHotkeyAction:SetText(L("myTargetsAddCurrent"))
    panel.addCurrentMobHotkeyAction:SetPoint("TOPRIGHT", panel.addCurrentMobHotkey, "TOPLEFT", -12, -5)
    panel.pickerHotkeyAction = label(bindings, 18, -329, 210, "GameFontHighlight")
    panel.pickerHotkeyAction:SetText(L("pickerBinding"))
    panel.pickerHotkeyAction:SetPoint("TOPRIGHT", panel.pickerHotkey, "TOPLEFT", -12, -5)
    place(panel.hotkeyNote, bindings, 18, -365)
    panel.hotkeyNote:SetWidth(450)
    panel.hotkeyNote:SetPoint("TOPRIGHT", bindings, "TOPRIGHT", -18, -365)
    panel.pages[4].scroll:SetScript("OnHide", function()
        stopBindingCapture()
        UI.UpdateSettings(app)
    end)
    local function resize(self)
        local maximum = math.max(40, (self:GetWidth() - 48) / 4)
        local x = 10
        for _, tab in ipairs(self.tabs) do
            local text = tab.GetFontString and tab:GetFontString()
            local width = math.min(maximum, math.max(72, text and text:GetStringWidth() + 28 or 112))
            tab:ClearAllPoints()
            tab:SetPoint("BOTTOMLEFT", self.body, "TOPLEFT", x, -3)
            tab:SetWidth(width)
            x = x + width + 4
        end
    end
    panel.ResizeTabs = resize
    panel:SetScript("OnSizeChanged", resize)
    resize(panel)
    UI.UpdateMasterSettings(app)
    UI.SelectSettingsTab(1)
end

QuestTargetsBindingSettingMixin = {}

function QuestTargetsBindingSettingMixin:OnLoad()
    SettingsListElementMixin.OnLoad(self)
    self.Buttons = {}
    for slot = 1, 2 do
        local index = slot
        local control = CreateFrame("Button", nil, self, "UIMenuButtonStretchTemplate")
        control:SetSize(160, 22)
        control:SetNormalFontObject("GameFontHighlightSmall")
        control:SetDisabledFontObject("GameFontDisableSmall")
        control:SetScript("OnClick", function(button)
            if self.data then self.data.callback(button, index) end
        end)
        control:HookScript("OnEnter", function(button)
            if self.data and self.data.tooltip then
                GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.data.name)
                GameTooltip:AddLine(self.data.tooltip, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        control:HookScript("OnLeave", function() GameTooltip:Hide() end)
        self.Buttons[slot] = control
    end
    self.Buttons[2]:SetPoint("RIGHT", self, "RIGHT", -12, 0)
    self.Buttons[1]:SetPoint("RIGHT", self.Buttons[2], "LEFT", 0, 0)
end

function QuestTargetsBindingSettingMixin:RefreshBindings()
    if not self.data then return end
    self.Text:SetText(self.data.name)
    local enabled = not self.data.isEnabled or self.data.isEnabled()
    local gray = enabled and 1 or 0.5
    self.Text:SetTextColor(gray, gray, gray)
    for slot, control in ipairs(self.Buttons) do
        control:SetEnabled(enabled)
        if not control.listening then control:SetText(self.data.text(slot)) end
    end
end

function QuestTargetsBindingSettingMixin:Init(initializer)
    SettingsListElementMixin.Init(self, initializer)
    self.Text:ClearAllPoints()
    self.Text:SetPoint("LEFT", self, "LEFT", 37, 0)
    self.Text:SetPoint("RIGHT", self.Buttons[1], "LEFT", -8, 0)
    self.initializer = initializer
    initializer.row = self
    self:RefreshBindings()
end

function QuestTargetsBindingSettingMixin:Release()
    local pending = UI.bindingConfirmation
    if pending and (pending.button == self.Buttons[1] or pending.button == self.Buttons[2]) then
        cancelBindingConfirmation()
    end
    local capture = UI.bindingCapture
    if capture and (capture.button == self.Buttons[1] or capture.button == self.Buttons[2]) then
        stopBindingCapture()
    end
    if self.initializer then self.initializer.row = nil end
    self.initializer = nil
    SettingsListElementMixin.Release(self)
end

-- The settings menu can use gamepad UI even on clients without Forever's
-- gamepad action bars. A connected device alone must not replace mouse menus.
local function hasChoiceMode()
    return NS.Gamepad.Forever() or (InputUtil and type(InputUtil.IsGamepadUIEnabled) == "function")
end

local function useChoiceSliders()
    if InputUtil and type(InputUtil.IsGamepadUIEnabled) == "function" then
        return InputUtil.IsGamepadUIEnabled() == true
    end
    return NS.Gamepad.Enabled()
end

local function choiceIndex(value, count)
    return math.max(1, math.min(count, math.floor(value + 0.5)))
end

-- Settings can be open before the picker exists or while its secure updates
-- are suspended. Only swap the presentation, never apply a value on transition.
local function watchChoiceMode(refresh)
    local gamepad = useChoiceSliders()
    local watcher = CreateFrame("Frame")
    for _, event in ipairs({"INPUT_DEVICE_INTERFACE_TRANSITION", "GAME_PAD_ACTIVE_CHANGED"}) do
        if NS.Gamepad.Forever() or (C_EventUtils and type(C_EventUtils.IsEventValid) == "function"
            and C_EventUtils.IsEventValid(event)) then
            watcher:RegisterEvent(event)
        end
    end
    watcher:SetScript("OnEvent", function()
        local enabled = useChoiceSliders()
        if gamepad == enabled then return end
        gamepad = enabled
        refresh()
    end)
end

local function orientationChoices()
    return {L("masterHorizontal"), L("masterVertical")}
end

local function dividerChoices()
    local choices = {}
    for index, style in ipairs(UI.dividerStyles) do choices[index] = L(style.label) end
    return choices
end

local function nativeSettings(app)
    local forever = NS.Gamepad.Forever()
    local privateList = forever and SettingsListMixin and CreateVerticalLayout
        and Settings.RegisterCanvasLayoutCategory and Settings.RegisterCanvasLayoutSubcategory
        and Settings.CreateCheckboxInitializer and Settings.CreateSliderInitializer and Settings.CreateDropdownInitializer
    if not forever and SettingsPanel and SettingsPanel.DisplayCategory and UI.versionHeaderPanel ~= SettingsPanel then
        UI.versionHeaderPanel = SettingsPanel
        hooksecurefunc(SettingsPanel, "DisplayCategory", function(panel, selected)
            if not UI.nativeCategory or selected ~= UI.nativeCategory then return end
            local list = panel:GetSettingsList()
            if list and list.Header and list.Header.Title then
                list.Header.Title:SetText(UI.OptionsTitle())
            end
        end)
    end
    if UI.nativeCategory then return end

    local resetSettings
    local function privatePage(parent, key)
        -- Use the same template as SettingsPanel. A registered canvas keeps
        -- this private list's initializers out of the shared results layout.
        local page = CreateFrame("Frame", nil, nil, "SettingsListTemplate")
        page:Hide()
        local name = L(key)
        local category
        if parent then category = Settings.RegisterCanvasLayoutSubcategory(parent, page, name)
        else category = Settings.RegisterCanvasLayoutCategory(page, name) end
        local layout = CreateVerticalLayout()
        local function updateTitle()
            page.Header.Title:SetText(parent and L(key) or UI.OptionsTitle())
        end
        page.Header.DefaultsButton.Text:SetText(SETTINGS_DEFAULTS)
        page.Header.DefaultsButton:SetScript("OnClick", function()
            if InCombatLockdown() or not StaticPopupDialogs or not StaticPopup_Show then return end
            local dialog = "NEXT_RESTORE_DEFAULTS"
            StaticPopupDialogs[dialog] = {
                text=L("restoreNextDefaults"), button1=SETTINGS_DEFAULTS, button2=CANCEL,
                timeout=0, whileDead=true, hideOnEscape=true,
                OnAccept=resetSettings,
            }
            StaticPopup_Show(dialog)
        end)
        page:SetScript("OnShow", function()
            updateTitle()
            page:Display(layout:GetInitializers())
        end)
        page:SetScript("OnHide", stopBindingCapture)
        return category, layout, page, updateTitle
    end

    local category, layout, page, updateTitle
    if privateList then category, layout, page, updateTitle = privatePage(nil, "title")
    else category, layout = Settings.RegisterVerticalLayoutCategory(L("title")) end
    local activeCategory, activeLayout = category, layout
    local buttonsPage, buttonsLayout, updateButtonsTitle
    local descriptions, actions, registered = {}, {}, {}
    local newsKeys = {}
    local automaticOptions = {
        polestarIntegration = "polestarIntegration",
        followTheArrowIntegration = "followTheArrowIntegration",
        guidelimeIntegration = "guidelimeIntegration",
        adventureGuideIntegration = "adventureGuideIntegration",
        wowProIntegration = "wowProIntegration",
        openXPIntegration = "openXPIntegration",
        questieTrackerButtons = "questieTrackerButtons",
        ellesmereTrackerButtons = "ellesmereTrackerButtons",
        flareUITrackerButtons = "flareUITrackerButtons",
        oneMoreQuestTrackerButtons = "oneMoreQuestTrackerButtons",
        daylightUITrackerButtons = "daylightUITrackerButtons",
        questonTrackerButtons = "questonTrackerButtons",
    }
    for _, option in ipairs(targetingOptions) do automaticOptions[option.key] = option.field end
    UI.nativeHeaders = {}
    UI.nativeButtons = {}
    local function section(key)
        local initializer = CreateSettingsListSectionHeaderInitializer(L(key))
        activeLayout:AddInitializer(initializer)
        UI.nativeHeaders[#UI.nativeHeaders + 1] = {initializer=initializer, key=key}
    end
    local function setting(key, kind, default, get, set)
        -- Forever validates name callbacks outside securecallfunction before
        -- inserting the setting into the registry also read by ActionBar clicks.
        -- Keep registration data plain; localize only our displayed row below.
        local value = Settings.RegisterProxySetting(activeCategory, "QUESTTARGETS_" .. key,
            Settings.VarType[kind], L(key), default, get, set)
        if not automaticOptions[key] then
            registered[#registered + 1] = {get=get, set=set, default=default}
        end
        return value
    end
    local function describe(description)
        if not description then return end
        if type(description) == "function" then return description() end
        return L(description)
    end
    local function child(initializer, parent, predicate)
        initializer:SetParentInitializer(parent)
        -- The private Forever list owns both rows, but Blizzard's shared layout lookup cannot see them.
        if privateList then initializer.IsParentInitializerInLayout = function() return true end end
        initializer:AddModifyPredicate(predicate)
    end
    local function actionRow(key, buttonKey, callback, tipKey)
        local initializer = CreateSettingsButtonInitializer(L(key), L(buttonKey), callback, L(tipKey), false)
        activeLayout:AddInitializer(initializer)
        actions[#actions + 1] = {initializer=initializer, key=key, buttonKey=buttonKey}
        descriptions[initializer] = tipKey
        newsKeys[initializer] = key
        return initializer
    end
    local function localizedRow(initializer, key, description)
        initializer.GetName = function() return L(key) end
        descriptions[initializer] = description
        newsKeys[initializer] = key
        return initializer
    end
    local function checkboxSetting(key, default, get, set, descriptionKey)
        local value = setting(key, "Boolean", default, get, set)
        local description = describe(descriptionKey)
        local initializer
        if privateList then
            initializer = Settings.CreateCheckboxInitializer(value, nil, description)
            activeLayout:AddInitializer(initializer)
        else
            initializer = Settings.CreateCheckbox(activeCategory, value, description)
        end
        return localizedRow(initializer, key, descriptionKey)
    end
    local function sliderRow(key, value, minimum, maximum, step, description, formatValue)
        local options = Settings.CreateSliderOptions(minimum, maximum, step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, formatValue)
        local initializer
        if privateList then
            initializer = Settings.CreateSliderInitializer(value, options, describe(description))
            activeLayout:AddInitializer(initializer)
        else
            initializer = Settings.CreateSlider(activeCategory, value, options, describe(description))
        end
        return localizedRow(initializer, key, description)
    end
    local function sliderSetting(key, savedKey, minimum, maximum, step, pixels, defaultValue, descriptionKey, formatValue)
        local value = setting(key, "Number", defaultValue or (pixels and 35 or 1),
            function() return app.db[savedKey] end,
            function(nextValue)
                app.db[savedKey] = nextValue
                app:Schedule()
            end)
        return sliderRow(key, value, minimum, maximum, step, descriptionKey,
            formatValue or function(number) return pixels and string.format("%d px", number)
                or string.format("%d%%", math.floor(number * 100 + 0.5)) end)
    end
    local function dropdownSetting(key, default, get, set, choices, description)
        local value = setting(key, "Number", default, get, function(index, restoring)
            if useChoiceSliders() then
                if InCombatLockdown() then return end
                index = choiceIndex(index, #choices())
            end
            set(index, restoring)
        end)
        local function menuOptions()
            local options = Settings.CreateControlTextContainer()
            for index, text in ipairs(choices()) do options:Add(index, text) end
            return options:GetData()
        end
        local initializer
        if privateList then
            initializer = Settings.CreateDropdownInitializer(value, menuOptions, describe(description))
            activeLayout:AddInitializer(initializer)
        else
            initializer = Settings.CreateDropdown(activeCategory, value, menuOptions, describe(description))
        end
        localizedRow(initializer, key, description)
        if hasChoiceMode() then
            -- Menu buttons can open on mouse-down. Mount only the native slider
            -- in gamepad UI, sharing the setting and its default with the menu.
            initializer:AddShownPredicate(function() return not useChoiceSliders() end)
            local slider = sliderRow(key, value, 1, #choices(), 1, description, function(number)
                local labels = choices()
                return labels[choiceIndex(number, #labels)]
            end)
            -- The automatic language label is translated by the new language
            -- only after the setting is applied. Ask Blizzard to format it again.
            if key == "language" then slider.reinitializeOnValueChanged = true end
            slider:AddShownPredicate(useChoiceSliders)
            slider:AddModifyPredicate(function() return not InCombatLockdown() end)
            if type(slider.AddEvaluateStateFrameEvent) == "function" then
                slider:AddEvaluateStateFrameEvent("PLAYER_REGEN_DISABLED")
                slider:AddEvaluateStateFrameEvent("PLAYER_REGEN_ENABLED")
            end
        end
        return value, initializer
    end
    local function refreshPage(settingsPage, pageLayout, rebuild)
        if not settingsPage:IsVisible() then return end
        if not rebuild then
            settingsPage:RepairDisplay(pageLayout)
            return
        end
        -- RepairDisplay updates which rows exist, but leaves mounted controls
        -- bound to their previous displayed values after direct proxy writes.
        local scroll = settingsPage.ScrollBox
        local position = scroll and scroll.GetScrollPercentage and scroll:GetScrollPercentage()
        settingsPage:Display(pageLayout:GetInitializers())
        if position and scroll.SetScrollPercentage then scroll:SetScrollPercentage(position, true) end
    end
    local function refresh(rebuild)
        for _, entry in ipairs(UI.nativeButtons) do
            local row = entry.initializer.row
            if row then row:RefreshBindings() end
        end
        if privateList then
            updateTitle()
            updateButtonsTitle()
            refreshPage(page, layout, rebuild)
            refreshPage(buttonsPage, buttonsLayout, rebuild)
        elseif SettingsInbound and SettingsInbound.RepairDisplay then
            SettingsInbound.RepairDisplay()
        end
    end

    resetSettings = function()
        if InCombatLockdown() then return end
        for _, option in ipairs(registered) do
            if option.get() ~= option.default then
                option.set(option.default, true)
            end
        end
        for _, field in pairs(automaticOptions) do app.db[field] = nil end
        app:Refresh()
        refresh(true)
    end

    section("general")
    dropdownSetting("language", #NS.LANGUAGES + 1, NS.LanguageSelection, function(value)
        if InCombatLockdown() or value == NS.LanguageSelection() then return end
        app.db.language = NS.LANGUAGES[value]
        UI.ApplyLanguage(app)
        category:SetName(L("title"))
        for initializer, description in pairs(descriptions) do
            initializer.data.tooltip = describe(description)
        end
        for _, action in ipairs(actions) do
            action.initializer.data.name = L(action.key)
            action.initializer.data.buttonText = L(action.buttonKey)
        end
        for _, header in ipairs(UI.nativeHeaders) do header.initializer.data.name = L(header.key) end
        for _, button in ipairs(UI.nativeButtons) do
            button.initializer.data.name = L(button.key)
            if button.descriptionKey then
                button.initializer.data.tooltip = L(button.descriptionKey)
            end
        end
        refresh(useChoiceSliders())
    end, NS.LanguageChoices, "languageNote")

    checkboxSetting("showMinimap", true, function() return not app.db.minimapHidden end,
        function(value)
            app.db.minimapHidden = not value
            UI.SetMinimapShown(app, value)
        end, "minimapTip")
    UI.nativePatchNotes = actionRow("patchNotes", "patchNotesOpen", NS.PatchNotes.Open, "patchNotesHelp")
    UI.nativeIntro = actionRow("introSettings", "introStart", function() openIntroFromSettings(app) end, "introHelp")
    UI.nativeFeedback = actionRow("feedback", "feedbackOpen", UI.FeedbackLink, "feedbackTip")

    section("questWindowSection")
    checkboxSetting("showMenu", false, function()
        if app.pendingVisibility ~= nil then return app.pendingVisibility end
        return not app.db.hidden
    end, function(value)
        local current = app.pendingVisibility
        if current == nil then current = not app.db.hidden end
        if current ~= value then app:Toggle() end
    end, "showMenuTip")
    checkboxSetting("transparencyMode", false,
        function() return app.db.transparencyMode end,
        function(value)
            app.db.transparencyMode = value
            UI.UpdateTransparency(app)
        end, "transparentBackgroundTip")
    checkboxSetting("groupQuestZones", true, function() return app.db.groupQuestZones end,
        function(value)
            app.db.groupQuestZones = value
            app.scrollOffset = 0
            app:Schedule()
        end, "groupQuestZonesTip")
    local highContrast = checkboxSetting("questHighContrast", false, function() return app.db.questHighContrast end,
        function(value) app.db.questHighContrast = value; app:Schedule() end, "questHighContrastTip")
    local contrastIntensity = sliderSetting("questContrastIntensity", "questContrastIntensity", 0, 100, 1, false,
        NS.DEFAULT_QUEST_CONTRAST_INTENSITY, "questContrastIntensityTip",
        function(value) return string.format("%d%%", value) end)
    child(contrastIntensity, highContrast, function() return app.db.questHighContrast end)
    sliderSetting("windowSize", "menuScale", 0.5, 1.5, 0.05, false, 1, "windowSizeTip")

    section("targetMarkers")
    for _, info in ipairs(feedbackButtons) do
        local key, labelKey = info[1], info[2]
        dropdownSetting(labelKey, key == "rare" and NS.Core.TargetFeedbackMode({}, key) or 2,
            function() return NS.Core.TargetFeedbackMode(app.db, key) end,
            function(value)
                app.db.targetFeedback[key] = value
                app:Schedule()
            end, feedbackChoices, feedbackDescription)
    end
    dropdownSetting("preferredRaidIcon", 8, function() return app.db.markerIcon end,
        function(value) app.db.markerIcon = value; app:Schedule() end,
        function() return {strsplit(",", L("markers"))} end, "preferredRaidIconTip")

    checkboxSetting("muteDeadTargetSound", true, function() return app.db.muteDeadTargetSound end,
        function(value) app.db.muteDeadTargetSound = value end, "muteDeadTargetSoundTip")

    section("hotkeys")
    local function bindingRow(key, focused, descriptionKey)
        local initializer
        local function isEnabled()
            return bindingAvailable(focused)
        end
        local function text(slot)
            local first, second = bindingLabels(focused)
            if slot == 2 then return bindingText(second) end
            return bindingText(first)
        end
        initializer = Settings.CreateElementInitializer("QuestTargetsBindingSettingTemplate", {
            name=L(key), text=text, isEnabled=isEnabled,
            tooltip=descriptionKey and L(descriptionKey) or nil,
            callback=function(control, slot)
                if not isEnabled() then return end
                beginBindingCapture(control, app, focused, slot or 1, function()
                    control:SetText(text(slot))
                    refresh()
                end)
            end,
        })
        layout:AddInitializer(initializer)
        newsKeys[initializer] = key
        UI.nativeButtons[#UI.nativeButtons + 1] = {
            initializer=initializer, key=key, descriptionKey=descriptionKey}
    end
    bindingRow("masterDefault", false, "masterTip3")
    bindingRow("focusHotkey", true, "focusHotkeyTip")
    bindingRow("itemTreeBinding", "itemTree", "itemTreeBindingTip")
    bindingRow("rareScannerBinding", "rareScanner", "rareScannerBindingTip")
    bindingRow("targetTrackerBinding", "targetTracker", "showMenuTip")
    bindingRow("restedXPBinding", "restedXP", "restedXPSourceTip")
    bindingRow("pickerBinding", "picker", "pickerBindingTip")
    bindingRow("myTargetsAddCurrent", "addCurrentMob", "myTargetsAddCurrentTip")

    if privateList then
        activeCategory, activeLayout, buttonsPage, updateButtonsTitle = privatePage(category, "buttonsBar")
        buttonsLayout = activeLayout
        UI.nativeButtonsCategory = activeCategory
    elseif Settings.RegisterVerticalLayoutSubcategory then
        activeCategory, activeLayout = Settings.RegisterVerticalLayoutSubcategory(category, L("buttonsBar"))
        UI.nativeButtonsCategory = activeCategory
    end
    local function registerTargetingOption(option)
        local function available() return bindingAvailable(option.action) end
        local toggle = checkboxSetting(option.key, option.default ~= false and not not available(),
            function() return not not available() and targetingOptionEnabled(app, option) end,
            function(value) setTargetingOption(app, option, value) end, option.tip)
        toggle:AddModifyPredicate(available)
        return toggle
    end

    section("display")
    checkboxSetting("showMaster", true, function() return not app.db.hotkeysOnly and not app.db.masterHidden end,
        function(value)
            if value then useIndividualButtonVisibility(app.db) end
            app.db.masterHidden = not value
            app:Schedule()
        end, "masterMoveTip")
    for _, option in ipairs(targetingOptions) do
        if option.visibility then registerTargetingOption(option) end
    end
    checkboxSetting("showTooltips", true, function() return app.db.showTooltips end,
        function(value) app.db.showTooltips = value end, "showTooltipsTip")
    if NS.MasterMacro.Available() then
        UI.nativeMacroReset = actionRow("actionBarMacros", "resetMacros", function()
            confirmMacroReset(app)
        end, "resetMacrosTip")
    end

    section("pickerTitle")
    for _, key in ipairs(pickerOptions) do
        local default = key ~= "pickerOpenDown" and not oppositePickerSide[key]
        checkboxSetting(key, default, function() return app.db[key] end,
            function(value)
                local cleared = setPickerOption(app, key, value)
                if not cleared then return end
                -- A direct change to the other proxy does not refresh its visible checkbox.
                if type(Settings.NotifyUpdate) == "function" then
                    Settings.NotifyUpdate("QUESTTARGETS_" .. cleared)
                else
                    refresh(true)
                end
            end, key .. "Tip")
    end

    section("barModulesSection")
    checkboxSetting("masterAllModules", true,
        function() return app.db.masterAllModules ~= false end,
        function(value) app.db.masterAllModules = value; app:Schedule() end, "masterAllModulesTip")
    checkboxSetting("myTargetsIntegration", true,
        function() return app.db.myTargetsIntegration == true end,
        function(value) app.db.myTargetsIntegration = value; app:Schedule() end, "myTargetsIntegrationTip")
    local polestarToggle = checkboxSetting("polestarIntegration", not not addonLoaded("Polestar"),
        function() return not not addonLoaded("Polestar") and app.db.polestarIntegration ~= false end,
        function(value)
            if InCombatLockdown() or not addonLoaded("Polestar") then return end
            app.db.polestarIntegration = value
            NS.RestedXP.Sync(app)
            UI.UpdateStatus(app)
        end, "polestarIntegrationTip")
    polestarToggle:AddModifyPredicate(function() return addonLoaded("Polestar") end)

    local followTheArrowToggle = checkboxSetting("followTheArrowIntegration", not not NS.RestedXP.FollowTheArrowAvailable(),
        function() return not not NS.RestedXP.FollowTheArrowAvailable() and app.db.followTheArrowIntegration ~= false end,
        function(value)
            if InCombatLockdown() or not NS.RestedXP.FollowTheArrowAvailable() then return end
            app.db.followTheArrowIntegration = value
            NS.RestedXP.Sync(app)
            UI.UpdateStatus(app)
        end, "followTheArrowIntegrationTip")
    followTheArrowToggle:AddModifyPredicate(function() return NS.RestedXP.FollowTheArrowAvailable() end)

    local guidelimeToggle = checkboxSetting("guidelimeIntegration", not not NS.RestedXP.GuidelimeAvailable(),
        function() return not not NS.RestedXP.GuidelimeAvailable() and app.db.guidelimeIntegration ~= false end,
        function(value)
            if InCombatLockdown() or not NS.RestedXP.GuidelimeAvailable() then return end
            app.db.guidelimeIntegration = value
            NS.RestedXP.Sync(app)
            UI.UpdateStatus(app)
        end, "guidelimeIntegrationTip")
    guidelimeToggle:AddModifyPredicate(function() return NS.RestedXP.GuidelimeAvailable() end)

    local function guideSetting(key, guide)
        local function available() return guide.Available() ~= nil end
        local toggle = checkboxSetting(key, available(),
            function() return available() and app.db[key] ~= false end,
            function(value)
                if InCombatLockdown() or not available() then return end
                app.db[key] = value
                NS.RestedXP.Sync(app)
            end, key .. "Tip")
        toggle:AddModifyPredicate(available)
    end
    guideSetting("adventureGuideIntegration", NS.AdventureGuide)
    guideSetting("wowProIntegration", NS.WoWPro)
    guideSetting("openXPIntegration", NS.OpenXP)

    local rareIntegrationToggle
    for _, option in ipairs(targetingOptions) do
        if not option.visibility then
            local toggle = registerTargetingOption(option)
            if option.field == "rareScannerIntegration" then rareIntegrationToggle = toggle end
        end
    end
    local rareScannerZoneToggle = checkboxSetting("rareScannerZone", true,
        function() return app.db.rareScannerZone == true end,
        function(value, restoring)
            if InCombatLockdown() or (not restoring and not NS.RareScanner.ZoneAvailable()) then return end
            app.db.rareScannerZone = value
            NS.RestedXP.Sync(app, NS.RareScanner.SyncMark(app))
        end, "rareScannerZoneTip")
    child(rareScannerZoneToggle, rareIntegrationToggle, function()
        return NS.RareScanner.EnabledProvider(app) ~= nil and NS.RareScanner.ZoneAvailable()
    end)

    section("barAppearanceSection")
    dropdownSetting("masterOrientation", 1,
        function() return app.db.masterOrientation == "vertical" and 2 or 1 end,
        function(value)
            app.db.masterOrientation = value == 2 and "vertical" or "horizontal"
            NS.TargetPicker.SyncDirection(app)
            app:Schedule()
        end,
        orientationChoices, "masterOrientationTip")
    sliderSetting("buttonSize", "masterModernScale", 0.3, 2, 0.01, false, 1, "buttonSizeTip")
    sliderSetting("masterSpacing", "masterSpacing", 0, 32, 1, true, NS.DEFAULT_MASTER_SPACING, "masterSpacingTip")
    checkboxSetting("masterBackground", true, function() return app.db.masterBackground end,
        function(value) app.db.masterBackground = value; app:Schedule() end, "masterBackgroundTip")
    checkboxSetting("masterBorder", true, function() return app.db.masterBorder end,
        function(value) app.db.masterBorder = value; app:Schedule() end, "masterBorderTip")
    checkboxSetting("masterDividers", true, function() return app.db.masterDividers end,
        function(value) app.db.masterDividers = value; app:Schedule() end, "masterDividersTip")
    dropdownSetting("masterDividerStyle", 1, function() return app.db.masterDividerStyle end,
        function(value) setDividerStyle(app, value) end,
        dividerChoices, "masterDividerStyleTip")
    checkboxSetting("masterLocked", false, function() return app.db.masterLocked end,
        function(value) UI.SetTargetBarLocked(app, value) end, "masterLockTip")

    UI.nativeMove = actionRow("masterMove", "masterMoveStart", function()
        UI.BeginMasterMove(app)
    end, "masterMoveHelp")

    section("integrationSection")
    local questieToggle = checkboxSetting("questieTrackerButtons", not not addonLoaded("Questie"),
        function() return not not addonLoaded("Questie") and NS.Core.TrackerButtonsEnabled(app.db, "questieTrackerButtons") end,
        function(value)
            if InCombatLockdown() or not addonLoaded("Questie") then return end
            app.db.questieTrackerButtons = value
            NS.QuestieTracker.Sync(app)
        end, "questieTrackerTip")
    questieToggle:AddModifyPredicate(function() return addonLoaded("Questie") end)
    local questieOffset = sliderSetting("questieTrackerOffset", "questieTrackerOffset", -240, 240, 1, true, 35, "trackerSpacingTip")
    child(questieOffset, questieToggle, function()
        return addonLoaded("Questie") and NS.Core.TrackerButtonsEnabled(app.db, "questieTrackerButtons")
    end)

    local ellesmereToggle = checkboxSetting("ellesmereTrackerButtons", not not NS.EllesmereTracker.Available(),
        function() return not not NS.EllesmereTracker.Available() and NS.Core.TrackerButtonsEnabled(app.db, "ellesmereTrackerButtons") end,
        function(value)
            if InCombatLockdown() or not NS.EllesmereTracker.Available() then return end
            app.db.ellesmereTrackerButtons = value
            NS.EllesmereTracker.Sync(app)
        end, "ellesmereTrackerTip")
    ellesmereToggle:AddModifyPredicate(NS.EllesmereTracker.Available)

    local ellesmereOffset = sliderSetting("ellesmereTrackerOffset", "ellesmereTrackerOffset", -240, 240, 1, true, 0, "trackerSpacingTip")
    child(ellesmereOffset, ellesmereToggle, function()
        return NS.EllesmereTracker.Available() and NS.Core.TrackerButtonsEnabled(app.db, "ellesmereTrackerButtons")
    end)

    local flareUIToggle = checkboxSetting("flareUITrackerButtons", not not NS.FlareUITracker.Available(),
        function() return not not NS.FlareUITracker.Available() and NS.Core.TrackerButtonsEnabled(app.db, "flareUITrackerButtons") end,
        function(value)
            if InCombatLockdown() or not NS.FlareUITracker.Available() then return end
            app.db.flareUITrackerButtons = value
            NS.FlareUITracker.Sync(app)
        end, "flareUITrackerTip")
    flareUIToggle:AddModifyPredicate(NS.FlareUITracker.Available)

    local oneMoreQuest = NS.OneMoreQuestTracker
    local oneMoreQuestToggle = checkboxSetting("oneMoreQuestTrackerButtons", oneMoreQuest.Available(),
        function() return oneMoreQuest.Available() and NS.Core.TrackerButtonsEnabled(app.db, "oneMoreQuestTrackerButtons") end,
        function(value)
            if InCombatLockdown() or not oneMoreQuest.Available() then return end
            app.db.oneMoreQuestTrackerButtons = value
            oneMoreQuest.Sync(app)
        end, "oneMoreQuestTrackerTip")
    oneMoreQuestToggle:AddModifyPredicate(oneMoreQuest.Available)

    local daylightUI = NS.DaylightUITracker
    local daylightToggle = checkboxSetting("daylightUITrackerButtons", daylightUI.Available(),
        function() return daylightUI.Available() and NS.Core.TrackerButtonsEnabled(app.db, "daylightUITrackerButtons") end,
        function(value)
            if InCombatLockdown() or not daylightUI.Available() then return end
            app.db.daylightUITrackerButtons = value
            daylightUI.Sync(app)
        end, "daylightUITrackerTip")
    daylightToggle:AddModifyPredicate(daylightUI.Available)
    local queston = NS.QuestonTracker
    local questonToggle = checkboxSetting("questonTrackerButtons", queston.Available(),
        function() return queston.Available() and NS.Core.TrackerButtonsEnabled(app.db, "questonTrackerButtons") end,
        function(value)
            if InCombatLockdown() or not queston.Available() then return end
            app.db.questonTrackerButtons = value
            app:Refresh(false)
        end, "questonTrackerTip")
    questonToggle:AddModifyPredicate(queston.Available)


    if hasChoiceMode() then
        watchChoiceMode(function()
            if privateList then
                -- Repair only visible lists. Unrelated rows keep their bindings.
                refreshPage(page, layout, false)
                refreshPage(buttonsPage, buttonsLayout, false)
            elseif SettingsInbound and SettingsInbound.RepairDisplay and SettingsPanel
                and (not SettingsPanel.IsShown or SettingsPanel:IsShown()) then
                local selected = SettingsPanel.GetCurrentCategory and SettingsPanel:GetCurrentCategory()
                if not selected or selected == category or selected == UI.nativeButtonsCategory then
                    SettingsInbound.RepairDisplay()
                end
            end
        end)
    end
    Settings.RegisterAddOnCategory(category)
    UI.nativeCategory = category
    if privateList then NS.SettingsNews.Attach(category, {page, buttonsPage}, newsKeys) end
end

-- The older canvas has only three dropdowns. Keep its menu lazy so a
-- gamepad login never initializes UIDropDownMenu or its shared list.
local function canvasChoice(parent, name, width, choices, get, set)
    local function makeMenu(owner)
        local menu = CreateFrame("Frame", name, owner, "UIDropDownMenuTemplate")
        UIDropDownMenu_SetWidth(menu, width)
        UIDropDownMenu_Initialize(menu, function()
            for index, text in ipairs(choices()) do
                local info = UIDropDownMenu_CreateInfo()
                info.text, info.value, info.checked = text, index, get() == index
                info.func = function()
                    if not useChoiceSliders() and not InCombatLockdown() then set(index) end
                end
                UIDropDownMenu_AddButton(info)
            end
        end)
        return menu
    end
    if not hasChoiceMode() then return makeMenu(parent) end

    local control = CreateFrame("Frame", nil, parent)
    control:SetSize(width + 180, 32)
    function control:RefreshChoice()
        if useChoiceSliders() then
            if self.menu then self.menu:Hide() end
            if not self.slider then
                local slider = CreateFrame("Slider", name .. "Slider", self, "OptionsSliderTemplate")
                self.slider = slider
                slider:SetPoint("LEFT", 4, 0)
                slider:SetSize(width, 18)
                slider:SetMinMaxValues(1, #choices())
                slider:SetValueStep(1)
                if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
                self.value = label(self, width + 12, -9, 168)
                slider:SetScript("OnValueChanged", function(_, number)
                    if self.updating or not useChoiceSliders() then return end
                    local index = choiceIndex(number, #choices())
                    if not InCombatLockdown() and index ~= get() then set(index) end
                    self:RefreshChoice()
                end)
            end
            self.updating = true
            self.slider:SetValue(get())
            self.updating = nil
            self.value:SetText(choices()[get()])
            self.value:Show()
            self.slider:Show()
        else
            if self.slider then
                self.slider:Hide()
                self.value:Hide()
            end
            if not self.menu then
                self.menu = makeMenu(self)
                self.menu:SetPoint("TOPLEFT")
            end
            UIDropDownMenu_SetText(self.menu, choices()[get()])
            self.menu:Show()
        end
    end
    control:SetScript("OnShow", control.RefreshChoice)
    return control
end

local function updateCanvasChoice(control, text, selected)
    if control.RefreshChoice then return control:RefreshChoice() end
    if selected then UIDropDownMenu_SetSelectedID(control, selected) end
    UIDropDownMenu_SetText(control, text)
end

-- Register at login so Blizzard can list us before our own Options shortcut is used.
-- Registration must never navigate to or show the native Options window.
function UI.RegisterSettings(app)
    if not app.db or InCombatLockdown() then return end
    if Settings and Settings.RegisterVerticalLayoutCategory then
        nativeSettings(app)
        return
    end
    if not (Settings and Settings.RegisterCanvasLayoutCategory) and not InterfaceOptions_AddCategory then return end
    if not UI.settings then
        local panel = CreateFrame("Frame", "QuestTargetsSettings")
        panel:Hide()
        UI.settings = panel
        panel:SetSize(600, 690)
        panel.titleText = label(panel, 20, -18, 540, "GameFontNormalLarge")
        panel.titleText:SetText(UI.OptionsTitle())
        panel.patchNotesButton = button(panel, L("patchNotes"), 142, NS.PatchNotes.Open)
        panel.introButton = button(panel, L("introStartSettings"), 170, function() openIntroFromSettings(app) end)
        panel.feedbackButton = button(panel, L("feedback"), 142, UI.FeedbackLink)
        panel.feedbackControls = {}
        for _, info in ipairs(feedbackButtons) do
            local key, labelKey = info[1], info[2]
            local control = CreateFrame("Frame", nil, panel)
            control:SetSize(350, 30)
            control.caption = label(control, 0, -4, 184, "GameFontNormal")
            control.selector = button(control, "", 164, function()
                local mode = NS.Core.TargetFeedbackMode(app.db, key)
                app.db.targetFeedback[key] = mode % #feedbackChoices() + 1
                UI.UpdateSettings(app)
                app:Schedule()
            end)
            control.selector:SetPoint("TOPLEFT", 186, 0)
            control.selector:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(L(labelKey))
                GameTooltip:AddLine(feedbackDescription(), 1, 1, 1, true)
                GameTooltip:Show()
            end)
            control.selector:SetScript("OnLeave", function() GameTooltip:Hide() end)
            panel.feedbackControls[#panel.feedbackControls + 1] = control
        end
        panel.soundToggle = checkbox(panel, L("muteDeadTargetSound"), function()
            app.db.muteDeadTargetSound = not app.db.muteDeadTargetSound
            UI.UpdateSettings(app)
        end)
        panel.soundToggle:SetPoint("TOPLEFT", 20, -650)
        panel.soundToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("muteDeadTargetSound"))
            GameTooltip:AddLine(L("muteDeadTargetSoundTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.soundToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        panel.selection = label(panel, 20, -84, 330, "GameFontNormal")
        panel.icons = {}
        local names = {strsplit(",", L("markers"))}
        for index, name in ipairs(names) do
            local icon = index
            local choice = button(panel, "", 72, function()
                app.db.markerIcon = icon
                UI.UpdateSettings(app)
                app:Schedule()
            end)
            choice:SetSize(72, 44)
            choice:SetPoint("TOPLEFT", 20 + ((index - 1) % 4) * 85, -108 - math.floor((index - 1) / 4) * 53)
            local texture = choice:CreateTexture(nil, "ARTWORK")
            texture:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. index)
            texture:SetSize(22, 22)
            texture:SetPoint("TOP", 0, -2)
            local caption = label(choice, 0, -28, 72)
            caption:SetJustifyH("CENTER")
            caption:SetText(name)
            choice.caption = caption
            panel.icons[index] = choice
        end
        panel.names = names
        panel.displayText = label(panel, 20, -225, 330, "GameFontNormal")
        panel.displayText:SetText(L("display"))
        panel.masterToggle = checkbox(panel, L("showMaster"), function()
            if not InCombatLockdown() then useIndividualButtonVisibility(app.db) end
            app.db.masterHidden = not app.db.masterHidden
            app:Schedule(); UI.UpdateSettings(app)
        end)
        panel.masterToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("showMaster"))
            GameTooltip:AddLine(L("masterMoveTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.masterToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        panel.masterToggle:SetPoint("TOPLEFT", 20, -248)
        for _, key in ipairs(pickerOptions) do
            local toggle = checkbox(panel, L(key), function()
                setPickerOption(app, key, not app.db[key])
                UI.UpdateSettings(app)
            end)
            toggle:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(L(key))
                GameTooltip:AddLine(L(key .. "Tip"), 1, 1, 1, true)
                GameTooltip:Show()
            end)
            toggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
            panel[key] = toggle
        end
        panel.masterModulesToggle = checkbox(panel, L("masterAllModules"), function()
            app.db.masterAllModules = app.db.masterAllModules == false
            app:Schedule()
            UI.UpdateSettings(app)
        end)
        panel.masterModulesToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("masterAllModules"))
            GameTooltip:AddLine(L("masterAllModulesTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.masterModulesToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)

        panel.myTargetsToggle = checkbox(panel, L("myTargetsIntegration"), function()
            app.db.myTargetsIntegration = app.db.myTargetsIntegration ~= true
            app:Schedule()
            UI.UpdateSettings(app)
        end)
        panel.myTargetsToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("myTargetsIntegration"))
            GameTooltip:AddLine(L("myTargetsIntegrationTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.myTargetsToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)

        panel.menuToggle = checkbox(panel, L("showMenu"), function()
            app:Toggle(); UI.UpdateSettings(app)
        end)
        panel.menuToggle:SetPoint("TOPLEFT", 20, -278)
        panel.transparencyToggle = checkbox(panel, L("transparencyMode"), function()
            app.db.transparencyMode = not app.db.transparencyMode
            UI.UpdateTransparency(app)
            UI.UpdateSettings(app)
        end)
        panel.scaleControl = settingsSlider(panel, "QuestTargetsWindowScaleSlider", "menuScale", 0.5, 1.5, 0.05, app)
        panel.groupQuestZonesToggle = checkbox(panel, L("groupQuestZones"), function()
            app.db.groupQuestZones = not app.db.groupQuestZones
            app.scrollOffset = 0
            UI.UpdateSettings(app)
            app:Schedule()
        end)
        panel.questHighContrastToggle = checkbox(panel, L("questHighContrast"), function()
            app.db.questHighContrast = not app.db.questHighContrast
            UI.UpdateSettings(app)
            app:Schedule()
        end)
        panel.questContrastControl = settingsSlider(panel, "QuestTargetsContrastSlider", "questContrastIntensity", 0, 100, 1, app)
        panel.questContrastControl.caption:SetText(L("questContrastIntensity"))
        panel.scaleSlider = panel.scaleControl.slider
        panel.scaleLabel = panel.scaleControl.caption
        panel.tooltipToggle = checkbox(panel, L("showTooltips"), function()
            app.db.showTooltips = not app.db.showTooltips
            UI.UpdateSettings(app)
        end)
        panel.tooltipToggle:SetPoint("TOPLEFT", 20, -308)
        panel.minimapToggle = checkbox(panel, L("showMinimap"), function()
            app.db.minimapHidden = not app.db.minimapHidden
            UI.SetMinimapShown(app, not app.db.minimapHidden)
            UI.UpdateSettings(app)
        end)
        panel.minimapToggle:SetPoint("TOPLEFT", 20, -338)
        panel.questieTrackerToggle = checkbox(panel, L("questieTrackerButtons"), function()
            if InCombatLockdown() or not addonLoaded("Questie") then return end
            app.db.questieTrackerButtons = not NS.Core.TrackerButtonsEnabled(app.db, "questieTrackerButtons")
            NS.QuestieTracker.Sync(app)
            UI.UpdateSettings(app)
        end)
        panel.ellesmereToggle = checkbox(panel, L("ellesmereTrackerButtons"), function()
            if InCombatLockdown() or not NS.EllesmereTracker.Available() then return end
            app.db.ellesmereTrackerButtons = not NS.Core.TrackerButtonsEnabled(app.db, "ellesmereTrackerButtons")
            NS.EllesmereTracker.Sync(app)
            UI.UpdateSettings(app)
        end)
        panel.ellesmereToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("ellesmereTrackerButtons"))
            GameTooltip:AddLine(L("ellesmereTrackerTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.ellesmereToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        panel.questieOffsetControl = settingsSlider(panel, "QuestTargetsQuestieOffsetSlider",
            "questieTrackerOffset", -240, 240, 1, app)
        panel.questieOffsetControl.caption:SetText(L("questieTrackerOffset"))
        panel.ellesmereOffsetControl = settingsSlider(panel, "QuestTargetsEllesmereOffsetSlider",
            "ellesmereTrackerOffset", -240, 240, 1, app)
        panel.ellesmereOffsetControl.caption:SetText(L("ellesmereTrackerOffset"))
        panel.flareUIToggle = checkbox(panel, L("flareUITrackerButtons"), function()
            if InCombatLockdown() or not NS.FlareUITracker.Available() then return end
            app.db.flareUITrackerButtons = not NS.Core.TrackerButtonsEnabled(app.db, "flareUITrackerButtons")
            NS.FlareUITracker.Sync(app)
            UI.UpdateSettings(app)
        end)
        panel.flareUIToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("flareUITrackerButtons"))
            GameTooltip:AddLine(L("flareUITrackerTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.flareUIToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        panel.oneMoreQuestToggle = checkbox(panel, L("oneMoreQuestTrackerButtons"), function()
            if InCombatLockdown() or not NS.OneMoreQuestTracker.Available() then return end
            app.db.oneMoreQuestTrackerButtons = not NS.Core.TrackerButtonsEnabled(app.db, "oneMoreQuestTrackerButtons")
            NS.OneMoreQuestTracker.Sync(app)
            UI.UpdateSettings(app)
        end)
        panel.oneMoreQuestToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("oneMoreQuestTrackerButtons"))
            GameTooltip:AddLine(L("oneMoreQuestTrackerTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.oneMoreQuestToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        panel.daylightUIToggle = checkbox(panel, L("daylightUITrackerButtons"), function()
            if InCombatLockdown() or not NS.DaylightUITracker.Available() then return end
            app.db.daylightUITrackerButtons = not NS.Core.TrackerButtonsEnabled(app.db, "daylightUITrackerButtons")
            NS.DaylightUITracker.Sync(app)
            UI.UpdateSettings(app)
        end)
        panel.daylightUIToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("daylightUITrackerButtons"))
            GameTooltip:AddLine(L("daylightUITrackerTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.daylightUIToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)

        panel.questonToggle = checkbox(panel, L("questonTrackerButtons"), function()
            if InCombatLockdown() or not NS.QuestonTracker.Available() then return end
            app.db.questonTrackerButtons = not NS.Core.TrackerButtonsEnabled(app.db, "questonTrackerButtons")
            app:Refresh(false)
            UI.UpdateSettings(app)
        end)
        panel.questonToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("questonTrackerButtons"))
            GameTooltip:AddLine(L("questonTrackerTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.questonToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        for _, option in ipairs(targetingOptions) do
            panel[option.control] = checkbox(panel, L(option.key), function()
                setTargetingOption(app, option, not targetingOptionEnabled(app, option))
                UI.UpdateSettings(app)
            end)
        end
        panel.polestarToggle = checkbox(panel, L("polestarIntegration"), function()
            if InCombatLockdown() or not addonLoaded("Polestar") then return end
            app.db.polestarIntegration = app.db.polestarIntegration == false
            NS.RestedXP.Sync(app)
            UI.UpdateStatus(app)
            UI.UpdateSettings(app)
        end)
        panel.followTheArrowToggle = checkbox(panel, L("followTheArrowIntegration"), function()
            if InCombatLockdown() or not NS.RestedXP.FollowTheArrowAvailable() then return end
            app.db.followTheArrowIntegration = app.db.followTheArrowIntegration == false
            NS.RestedXP.Sync(app)
            UI.UpdateStatus(app)
            UI.UpdateSettings(app)
        end)
        panel.followTheArrowToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("followTheArrowIntegrationTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.followTheArrowToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        panel.guidelimeToggle = checkbox(panel, L("guidelimeIntegration"), function()
            if InCombatLockdown() or not NS.RestedXP.GuidelimeAvailable() then return end
            app.db.guidelimeIntegration = app.db.guidelimeIntegration == false
            NS.RestedXP.Sync(app)
            UI.UpdateStatus(app)
            UI.UpdateSettings(app)
        end)
        panel.guidelimeToggle:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L("guidelimeIntegrationTip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        panel.guidelimeToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local function guideToggle(key, guide)
            local toggle = checkbox(panel, L(key), function()
                if InCombatLockdown() or not guide.Available() then return end
                app.db[key] = app.db[key] == false
                NS.RestedXP.Sync(app)
                UI.UpdateSettings(app)
            end)
            toggle:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(L(key .. "Tip"), 1, 1, 1, true)
                GameTooltip:Show()
            end)
            toggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
            return toggle
        end
        panel.adventureGuideToggle = guideToggle("adventureGuideIntegration", NS.AdventureGuide)
        panel.wowProToggle = guideToggle("wowProIntegration", NS.WoWPro)
        panel.openXPToggle = guideToggle("openXPIntegration", NS.OpenXP)
        panel.rareScannerZoneToggle = checkbox(panel, L("rareScannerZone"), function()
            if InCombatLockdown() or not NS.RareScanner.ZoneAvailable() then return end
            app.db.rareScannerZone = not app.db.rareScannerZone
            NS.RestedXP.Sync(app, NS.RareScanner.SyncMark(app))
            UI.UpdateSettings(app)
        end)
        panel.hotkeysText = label(panel, 20, -472, 330, "GameFontNormal")
        panel.hotkeysText:SetText(L("hotkeys"))
        local function bindingButton(focused, slot, titleKey, tipKey)
            local control = CreateFrame("Button", nil, panel, "UIMenuButtonStretchTemplate")
            control:SetSize(160, 22)
            control:SetNormalFontObject("GameFontHighlightSmall")
            control:SetDisabledFontObject("GameFontDisableSmall")
            control:SetScript("OnClick", function(self)
                if not bindingAvailable(focused) then return end
                beginBindingCapture(self, app, focused, slot, function() UI.UpdateSettings(app) end)
            end)
            if tipKey then
                control:HookScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(L(titleKey))
                    GameTooltip:AddLine(L(tipKey), 1, 1, 1, true)
                    GameTooltip:Show()
                end)
                control:HookScript("OnLeave", function() GameTooltip:Hide() end)
            end
            return control
        end
        panel.hotkey = bindingButton(false, 1, "masterDefault", "masterTip3")
        panel.hotkey2 = bindingButton(false, 2, "masterDefault", "masterTip3")
        panel.focusHotkey = bindingButton(true, 1, "focusHotkey", "focusHotkeyTip")
        panel.focusHotkey2 = bindingButton(true, 2, "focusHotkey", "focusHotkeyTip")
        panel.itemTreeHotkey = bindingButton("itemTree", 1)
        panel.itemTreeHotkey2 = bindingButton("itemTree", 2)
        panel.rareScannerHotkey = bindingButton("rareScanner", 1)
        panel.rareScannerHotkey2 = bindingButton("rareScanner", 2)
        panel.targetTrackerHotkey = bindingButton("targetTracker", 1)
        panel.targetTrackerHotkey2 = bindingButton("targetTracker", 2)
        panel.restedXPHotkey = bindingButton("restedXP", 1)
        panel.restedXPHotkey2 = bindingButton("restedXP", 2)
        panel.pickerHotkey = bindingButton("picker", 1)
        panel.pickerHotkey2 = bindingButton("picker", 2)
        panel.addCurrentMobHotkey = bindingButton("addCurrentMob", 1, "myTargetsAddCurrent", "myTargetsAddCurrentTip")
        panel.addCurrentMobHotkey2 = bindingButton("addCurrentMob", 2, "myTargetsAddCurrent", "myTargetsAddCurrentTip")
        panel:SetScript("OnHide", stopBindingCapture)
        panel.hotkeyNote = label(panel, 20, -532, 520)
        panel.hotkeyNote:SetText(L("hotkeyNote"))
        panel.languageText = label(panel, 20, -578, 330, "GameFontNormal")
        panel.languageText:SetText(L("language"))
        panel.languageDropdown = canvasChoice(panel, "QuestTargetsLanguageDropdown", 230,
            NS.LanguageChoices, NS.LanguageSelection, function(index)
                local language = NS.LANGUAGES[index]
                if language == app.db.language then return end
                app.db.language = language
                UI.ApplyLanguage(app)
            end)
        panel.languageDropdown:SetPoint("TOPLEFT", 0, -598)
        UI.CreateMasterSettings(app, panel)
        UI.LayoutSettings(app)
        if hasChoiceMode() then
            watchChoiceMode(function()
                panel.languageDropdown:RefreshChoice()
                UI.masterSettings.orientationDropdown:RefreshChoice()
                UI.masterSettings.dividerStyleDropdown:RefreshChoice()
            end)
        end
        if Settings and Settings.RegisterCanvasLayoutCategory then
            local category = Settings.RegisterCanvasLayoutCategory(panel, L("title"))
            Settings.RegisterAddOnCategory(category)
            UI.settingsCategoryID = category:GetID()
        elseif InterfaceOptions_AddCategory then
            panel.name = L("title")
            InterfaceOptions_AddCategory(panel)
        end
    end
end

function UI.Settings(app)
    if not app.db or InCombatLockdown() then return end
    UI.RegisterSettings(app)
    if UI.nativeCategory then
        Settings.OpenToCategory(UI.nativeCategory:GetID())
        return
    end
    UI.UpdateSettings(app)
    if Settings and Settings.OpenToCategory and UI.settingsCategoryID then Settings.OpenToCategory(UI.settingsCategoryID)
    elseif InterfaceOptionsFrame_OpenToCategory then InterfaceOptionsFrame_OpenToCategory(UI.settings) end
end

function UI.CreateMasterSettings(app, category)
    local panel = CreateFrame("Frame", "QuestTargetsMasterSettings", category)
    UI.masterSettings = panel
    panel.orientationLabel = label(panel, 0, 0, 160, "GameFontNormal")
    panel.orientationDropdown = canvasChoice(panel, "QuestTargetsOrientationDropdown", 140,
        orientationChoices,
        function() return app.db.masterOrientation == "vertical" and 2 or 1 end,
        function(index)
            app.db.masterOrientation = index == 2 and "vertical" or "horizontal"
            NS.TargetPicker.SyncDirection(app)
            UI.UpdateMasterSettings(app)
            app:Schedule()
        end)
    panel.spacingControl = settingsSlider(panel, "QuestTargetsButtonSpacingSlider", "masterSpacing", 0, 32, 1, app)
    panel.backgroundToggle = checkbox(panel, L("masterBackground"), function()
        app.db.masterBackground = not app.db.masterBackground
        UI.UpdateMasterSettings(app)
        app:Schedule()
    end)
    panel.borderToggle = checkbox(panel, L("masterBorder"), function()
        app.db.masterBorder = not app.db.masterBorder
        UI.UpdateMasterSettings(app)
        app:Schedule()
    end)
    panel.dividersToggle = checkbox(panel, L("masterDividers"), function()
        app.db.masterDividers = not app.db.masterDividers
        UI.UpdateMasterSettings(app)
        app:Schedule()
    end)

    panel.dividerStyleLabel = label(panel, 0, 0, 160, "GameFontNormal")
    panel.dividerStyleDropdown = canvasChoice(panel, "QuestTargetsDividerStyleDropdown", 140,
        dividerChoices, function() return app.db.masterDividerStyle end,
        function(index) setDividerStyle(app, index) end)

    panel.modernScaleControl = settingsSlider(panel, "QuestTargetsMasterScaleSlider", "masterModernScale", 0.3, 2, 0.01, app)
    panel.lockToggle = checkbox(panel, L("masterLocked"), function()
        UI.SetTargetBarLocked(app, not app.db.masterLocked)
    end)

    panel.moveButton = button(panel, L("masterMove"), 260, function() UI.BeginMasterMove(app) end)
    panel.moveHelp = label(panel, 20, -390, 500)
    panel.moveHelp:SetHeight(54)
    panel.moveHelp:SetText(L("masterMoveHelp"))
    UI.UpdateMasterSettings(app)
end

function UI.UpdateMasterSettings(app)
    local panel = UI.masterSettings
    if not panel then return end
    local vertical = app.db.masterOrientation == "vertical"
    panel.orientationLabel:SetText(L("masterOrientation"))
    updateCanvasChoice(panel.orientationDropdown, L(vertical and "masterVertical" or "masterHorizontal"))
    panel.spacingControl.caption:SetText(L("masterSpacing") .. " (px)")
    panel.spacingControl:Refresh()
    panel.backgroundToggle.caption:SetText(L("masterBackground"))
    panel.backgroundToggle:SetChecked(app.db.masterBackground)
    panel.borderToggle.caption:SetText(L("masterBorder"))
    panel.borderToggle:SetChecked(app.db.masterBorder)
    panel.dividersToggle.caption:SetText(L("masterDividers"))
    panel.dividersToggle:SetChecked(app.db.masterDividers)
    panel.dividerStyleLabel:SetText(L("masterDividerStyle"))
    updateCanvasChoice(panel.dividerStyleDropdown, L(UI.dividerStyles[app.db.masterDividerStyle].label))
    panel.lockToggle.caption:SetText(L("masterLocked"))
    panel.lockToggle:SetChecked(app.db.masterLocked)
    panel.modernScaleControl.caption:SetText(L("buttonSize"))
    panel.modernScaleControl:Refresh()
end

function UI.UpdateSettings(app)
    if not UI.settings then return end
    local modes = feedbackChoices()
    for index, control in ipairs(UI.settings.feedbackControls) do
        local info = feedbackButtons[index]
        control.caption:SetText(L(info[2]))
        control.selector:SetText(modes[NS.Core.TargetFeedbackMode(app.db, info[1])])
    end
    UI.settings.soundToggle:SetChecked(app.db.muteDeadTargetSound)
    UI.settings.selection:SetText(string.format(L("marker"), UI.settings.names[app.db.markerIcon]))
    UI.settings.masterToggle:SetChecked(not app.db.hotkeysOnly and not app.db.masterHidden)
    for _, key in ipairs(pickerOptions) do UI.settings[key]:SetChecked(app.db[key]) end
    UI.settings.masterModulesToggle:SetChecked(app.db.masterAllModules ~= false)
    UI.settings.myTargetsToggle:SetChecked(app.db.myTargetsIntegration == true)
    local menuShown = app.pendingVisibility
    if menuShown == nil then menuShown = not app.db.hidden end
    UI.settings.menuToggle:SetChecked(menuShown)
    UI.settings.transparencyToggle:SetChecked(app.db.transparencyMode)
    UI.settings.groupQuestZonesToggle:SetChecked(app.db.groupQuestZones)
    UI.settings.questHighContrastToggle:SetChecked(app.db.questHighContrast)
    UI.settings.questContrastControl:Refresh()
    UI.settings.scaleLabel:SetText(L("windowSize"))
    UI.settings.scaleControl:Refresh()
    UI.settings.tooltipToggle:SetChecked(app.db.showTooltips)
    UI.settings.minimapToggle:SetChecked(not app.db.minimapHidden)
    local ellesmereAvailable = NS.EllesmereTracker.Available()
    UI.settings.ellesmereToggle:SetChecked(not not ellesmereAvailable and NS.Core.TrackerButtonsEnabled(app.db, "ellesmereTrackerButtons"))
    UI.settings.ellesmereToggle:SetEnabled(ellesmereAvailable)
    local ellesmereGray = ellesmereAvailable and 1 or 0.5
    UI.settings.ellesmereToggle.caption:SetTextColor(ellesmereGray, ellesmereGray, ellesmereGray)
    UI.settings.ellesmereOffsetControl:Refresh()
    local ellesmereOffsetEnabled = ellesmereAvailable and NS.Core.TrackerButtonsEnabled(app.db, "ellesmereTrackerButtons")
    UI.settings.ellesmereOffsetControl.slider:SetEnabled(ellesmereOffsetEnabled)
    UI.settings.ellesmereOffsetControl.edit:SetEnabled(ellesmereOffsetEnabled)
    local flareUIAvailable = NS.FlareUITracker.Available()
    UI.settings.flareUIToggle:SetEnabled(flareUIAvailable)
    UI.settings.flareUIToggle:SetChecked(not not flareUIAvailable and NS.Core.TrackerButtonsEnabled(app.db, "flareUITrackerButtons"))
    local flareUIGray = flareUIAvailable and 1 or 0.5
    UI.settings.flareUIToggle.caption:SetTextColor(flareUIGray, flareUIGray, flareUIGray)
    local oneMoreQuestAvailable = NS.OneMoreQuestTracker.Available()
    UI.settings.oneMoreQuestToggle:SetEnabled(oneMoreQuestAvailable)
    UI.settings.oneMoreQuestToggle:SetChecked(oneMoreQuestAvailable and NS.Core.TrackerButtonsEnabled(app.db, "oneMoreQuestTrackerButtons"))
    local oneMoreQuestGray = oneMoreQuestAvailable and 1 or 0.5
    UI.settings.oneMoreQuestToggle.caption:SetTextColor(oneMoreQuestGray, oneMoreQuestGray, oneMoreQuestGray)
    local daylightAvailable = NS.DaylightUITracker.Available()
    UI.settings.daylightUIToggle:SetEnabled(daylightAvailable)
    UI.settings.daylightUIToggle:SetChecked(daylightAvailable and NS.Core.TrackerButtonsEnabled(app.db, "daylightUITrackerButtons"))
    local daylightGray = daylightAvailable and 1 or 0.5
    UI.settings.daylightUIToggle.caption:SetTextColor(daylightGray, daylightGray, daylightGray)

    local questonAvailable = NS.QuestonTracker.Available()
    UI.settings.questonToggle:SetEnabled(questonAvailable)
    UI.settings.questonToggle:SetChecked(questonAvailable and NS.Core.TrackerButtonsEnabled(app.db, "questonTrackerButtons"))
    local questonGray = questonAvailable and 1 or 0.5
    UI.settings.questonToggle.caption:SetTextColor(questonGray, questonGray, questonGray)
    local questieAvailable = addonLoaded("Questie")
    local questieEnabled = not not questieAvailable and NS.Core.TrackerButtonsEnabled(app.db, "questieTrackerButtons")
    UI.settings.questieTrackerToggle:SetChecked(questieEnabled)
    UI.settings.questieTrackerToggle:SetEnabled(questieAvailable)
    local gray = questieAvailable and 1 or 0.5
    UI.settings.questieTrackerToggle.caption:SetTextColor(gray, gray, gray)
    UI.settings.questieOffsetControl:Refresh()
    UI.settings.questieOffsetControl.slider:SetEnabled(questieEnabled)
    UI.settings.questieOffsetControl.edit:SetEnabled(questieEnabled)
    local restedXPAvailable = bindingAvailable("restedXP")
    UI.settings.restedXPHotkey:SetEnabled(restedXPAvailable)
    UI.settings.restedXPHotkey2:SetEnabled(restedXPAvailable)
    local restedGray = restedXPAvailable and 1 or 0.5
    UI.settings.restedXPHotkeyAction:SetTextColor(restedGray, restedGray, restedGray)
    local restedFirst, restedSecond = bindingLabels("restedXP")
    if not UI.settings.restedXPHotkey.listening then UI.settings.restedXPHotkey:SetText(bindingText(restedFirst)) end
    if not UI.settings.restedXPHotkey2.listening then UI.settings.restedXPHotkey2:SetText(bindingText(restedSecond)) end
    for _, option in ipairs(targetingOptions) do
        local available = bindingAvailable(option.action)
        local toggle = UI.settings[option.control]
        toggle:SetChecked(available and targetingOptionEnabled(app, option))
        toggle:SetEnabled(available)
        local shade = available and 1 or 0.5
        toggle.caption:SetTextColor(shade, shade, shade)
    end
    local polestarAvailable = addonLoaded("Polestar")
    UI.settings.polestarToggle:SetChecked(not not polestarAvailable and app.db.polestarIntegration ~= false)
    UI.settings.polestarToggle:SetEnabled(polestarAvailable)
    local polestarGray = polestarAvailable and 1 or 0.5
    UI.settings.polestarToggle.caption:SetTextColor(polestarGray, polestarGray, polestarGray)
    local followTheArrowAvailable = NS.RestedXP.FollowTheArrowAvailable()
    UI.settings.followTheArrowToggle:SetChecked(not not followTheArrowAvailable and app.db.followTheArrowIntegration ~= false)
    local followTheArrowEnabled = followTheArrowAvailable
    UI.settings.followTheArrowToggle:SetEnabled(followTheArrowEnabled)
    local followTheArrowGray = followTheArrowEnabled and 1 or 0.5
    UI.settings.followTheArrowToggle.caption:SetTextColor(followTheArrowGray, followTheArrowGray, followTheArrowGray)
    local guidelimeAvailable = NS.RestedXP.GuidelimeAvailable()
    UI.settings.guidelimeToggle:SetChecked(guidelimeAvailable and app.db.guidelimeIntegration ~= false)
    local guidelimeEnabled = guidelimeAvailable
    UI.settings.guidelimeToggle:SetEnabled(guidelimeEnabled)
    local guidelimeGray = guidelimeEnabled and 1 or 0.5
    UI.settings.guidelimeToggle.caption:SetTextColor(guidelimeGray, guidelimeGray, guidelimeGray)
    local function updateGuideToggle(toggle, available, enabled)
        toggle:SetChecked(available and enabled ~= false)
        toggle:SetEnabled(available)
        local gray = available and 1 or 0.5
        toggle.caption:SetTextColor(gray, gray, gray)
    end
    updateGuideToggle(UI.settings.adventureGuideToggle, NS.AdventureGuide.Available() ~= nil, app.db.adventureGuideIntegration)
    updateGuideToggle(UI.settings.wowProToggle, NS.WoWPro.Available() ~= nil, app.db.wowProIntegration)
    updateGuideToggle(UI.settings.openXPToggle, NS.OpenXP.Available() ~= nil, app.db.openXPIntegration)
    local first, second = bindingLabels(false)
    if not UI.settings.hotkey.listening then UI.settings.hotkey:SetText(bindingText(first)) end
    if not UI.settings.hotkey2.listening then UI.settings.hotkey2:SetText(bindingText(second)) end
    first, second = bindingLabels(true)
    if not UI.settings.focusHotkey.listening then UI.settings.focusHotkey:SetText(bindingText(first)) end
    if not UI.settings.focusHotkey2.listening then UI.settings.focusHotkey2:SetText(bindingText(second)) end
    local itemTreeAvailable = addonLoaded("ItemTree")
    local rareScannerAvailable = NS.RareScanner.MarkingAvailable()
    UI.settings.rareScannerZoneToggle:SetChecked(app.db.rareScannerZone == true)
    local zoneAvailable = NS.RareScanner.ZoneAvailable()
    UI.settings.rareScannerZoneToggle:SetEnabled(not not zoneAvailable)
    local rareGray = zoneAvailable and 1 or 0.5
    UI.settings.rareScannerZoneToggle.caption:SetTextColor(rareGray, rareGray, rareGray)
    UI.settings.itemTreeHotkey:SetEnabled(itemTreeAvailable)
    UI.settings.itemTreeHotkey2:SetEnabled(itemTreeAvailable)
    gray = itemTreeAvailable and 1 or 0.5
    UI.settings.itemTreeHotkeyAction:SetTextColor(gray, gray, gray)
    first, second = bindingLabels("itemTree")
    if not UI.settings.itemTreeHotkey.listening then UI.settings.itemTreeHotkey:SetText(bindingText(first)) end
    if not UI.settings.itemTreeHotkey2.listening then UI.settings.itemTreeHotkey2:SetText(bindingText(second)) end
    UI.settings.rareScannerHotkey:SetEnabled(rareScannerAvailable)
    UI.settings.rareScannerHotkey2:SetEnabled(rareScannerAvailable)
    rareGray = rareScannerAvailable and 1 or 0.5
    UI.settings.rareScannerHotkeyAction:SetTextColor(rareGray, rareGray, rareGray)
    first, second = bindingLabels("rareScanner")
    if not UI.settings.rareScannerHotkey.listening then UI.settings.rareScannerHotkey:SetText(bindingText(first)) end
    if not UI.settings.rareScannerHotkey2.listening then UI.settings.rareScannerHotkey2:SetText(bindingText(second)) end
    first, second = bindingLabels("targetTracker")
    if not UI.settings.targetTrackerHotkey.listening then UI.settings.targetTrackerHotkey:SetText(bindingText(first)) end
    if not UI.settings.targetTrackerHotkey2.listening then UI.settings.targetTrackerHotkey2:SetText(bindingText(second)) end
    first, second = bindingLabels("picker")
    if not UI.settings.pickerHotkey.listening then UI.settings.pickerHotkey:SetText(bindingText(first)) end
    if not UI.settings.pickerHotkey2.listening then UI.settings.pickerHotkey2:SetText(bindingText(second)) end
    first, second = bindingLabels("addCurrentMob")
    if not UI.settings.addCurrentMobHotkey.listening then UI.settings.addCurrentMobHotkey:SetText(bindingText(first)) end
    if not UI.settings.addCurrentMobHotkey2.listening then UI.settings.addCurrentMobHotkey2:SetText(bindingText(second)) end
    local language = NS.LanguageSelection()
    updateCanvasChoice(UI.settings.languageDropdown, NS.LanguageChoices()[language], language)
    for index, choice in ipairs(UI.settings.icons) do choice:SetEnabled(index ~= app.db.markerIcon) end
end

function UI.ApplyLanguage(app)
    NS.UpdateBindingLabels()
    if UI.nativeButtonsCategory then UI.nativeButtonsCategory:SetName(L("buttonsBar")) end
    -- Forever may not preserve newly written SavedVariables across /reload.
    -- Refresh existing native controls immediately instead of reloading the UI.
    if InCombatLockdown() then return end
    NS.Tutorial.RefreshLanguage()
    NS.PatchNotes.RefreshLanguage()
    local panel = UI.settings
    if panel then
        panel.titleText:SetText(UI.OptionsTitle())
        panel.patchNotesButton:SetText(L("patchNotes"))
        panel.introButton:SetText(L("introStartSettings"))
        panel.feedbackButton:SetText(L("feedback"))
        if panel.macroResetButton then panel.macroResetButton:SetText(L("resetMacros")) end
        if panel.tabs then
            for _, tab in ipairs(panel.tabs) do tab:SetText(L(tab.localeKey)) end
            for _, group in ipairs(panel.groups) do group.heading:SetText(L(group.localeKey)) end
            panel.hotkeyAction:SetText(L("masterDefault"))
            panel.focusHotkeyAction:SetText(L("focusHotkey"))
            panel.itemTreeHotkeyAction:SetText(L("itemTreeBinding"))
            panel.rareScannerHotkeyAction:SetText(L("rareScannerBinding"))
            panel.targetTrackerHotkeyAction:SetText(L("targetTrackerBinding"))
            panel.restedXPHotkeyAction:SetText(L("restedXPBinding"))
            panel.pickerHotkeyAction:SetText(L("pickerBinding"))
            panel.addCurrentMobHotkeyAction:SetText(L("myTargetsAddCurrent"))
            for slot, header in ipairs(panel.bindingHeaders) do
                header:SetText(L(slot == 1 and "bindingKey1" or "bindingKey2"))
            end
            panel:ResizeTabs()
        end
        panel.soundToggle.caption:SetText(L("muteDeadTargetSound"))
        panel.displayText:SetText(L("display"))
        panel.masterToggle.caption:SetText(L("showMaster"))
        for _, key in ipairs(pickerOptions) do panel[key].caption:SetText(L(key)) end
        panel.masterModulesToggle.caption:SetText(L("masterAllModules"))
        panel.myTargetsToggle.caption:SetText(L("myTargetsIntegration"))
        panel.menuToggle.caption:SetText(L("showMenu"))
        panel.transparencyToggle.caption:SetText(L("transparencyMode"))
        panel.groupQuestZonesToggle.caption:SetText(L("groupQuestZones"))
        panel.questHighContrastToggle.caption:SetText(L("questHighContrast"))
        panel.questContrastControl.caption:SetText(L("questContrastIntensity"))
        panel.tooltipToggle.caption:SetText(L("showTooltips"))
        panel.minimapToggle.caption:SetText(L("showMinimap"))
        panel.ellesmereToggle.caption:SetText(L("ellesmereTrackerButtons"))
        panel.flareUIToggle.caption:SetText(L("flareUITrackerButtons"))
        panel.oneMoreQuestToggle.caption:SetText(L("oneMoreQuestTrackerButtons"))
        panel.daylightUIToggle.caption:SetText(L("daylightUITrackerButtons"))
        panel.questonToggle.caption:SetText(L("questonTrackerButtons"))
        panel.ellesmereOffsetControl.caption:SetText(L("ellesmereTrackerOffset"))
        panel.questieTrackerToggle.caption:SetText(L("questieTrackerButtons"))
        panel.questieOffsetControl.caption:SetText(L("questieTrackerOffset"))
        for _, option in ipairs(targetingOptions) do
            panel[option.control].caption:SetText(L(option.key))
        end
        panel.polestarToggle.caption:SetText(L("polestarIntegration"))
        panel.followTheArrowToggle.caption:SetText(L("followTheArrowIntegration"))
        panel.guidelimeToggle.caption:SetText(L("guidelimeIntegration"))
        panel.adventureGuideToggle.caption:SetText(L("adventureGuideIntegration"))
        panel.wowProToggle.caption:SetText(L("wowProIntegration"))
        panel.openXPToggle.caption:SetText(L("openXPIntegration"))
        panel.rareScannerZoneToggle.caption:SetText(L("rareScannerZone"))
        panel.hotkeyNote:SetText(L("hotkeyNote"))
        panel.hotkeysText:SetText(L("hotkeys"))
        panel.languageText:SetText(L("language"))
        panel.names = {strsplit(",", L("markers"))}
        for index, choice in ipairs(panel.icons) do
            choice.caption:SetText(panel.names[index])
        end
        UI.UpdateSettings(app)
    end
    if UI.masterSettings then
        UI.masterSettings.moveButton:SetText(L("masterMove"))
        UI.masterSettings.moveHelp:SetText(L("masterMoveHelp"))
        UI.UpdateMasterSettings(app)
    end
    UI.UpdateMasterMove(app)
    if UI.frame then
        UI.frame.TitleContainer.TitleText:SetText(L("window"))
        app:Refresh()
    end
end

-- A shared position may be outside the current screen after a layout change.
-- Use the local default in that case and keep the saved coordinates for other layouts.
function UI.PositionOnScreen(pos)
    return type(pos) == "table" and type(pos.x) == "number" and type(pos.y) == "number"
        and math.abs(pos.x) <= UIParent:GetWidth() / 2 and math.abs(pos.y) <= UIParent:GetHeight() / 2
end

function UI.RestorePosition(db)
    local frame, pos = UI.frame, db.position
    frame:ClearAllPoints()
    if UI.PositionOnScreen(pos) then
        frame:SetPoint("CENTER", UIParent, "CENTER", pos.x, pos.y)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 320, 40)
    end
end

function UI.StopMoving(db)
    if not UI.moving and not UI.movingPending then return end
    -- Combat can interrupt OnDragStop. Release the refresh gate immediately,
    -- then stop the protected frame and save its position after combat.
    if InCombatLockdown() then
        UI.moving = false
        UI.movingPending = true
        return
    end
    UI.frame:StopMovingOrSizing()
    UI.moving = false
    UI.movingPending = false
    local x, y = UI.frame:GetCenter()
    local px, py = UIParent:GetCenter()
    local scale = UI.frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    db.position = {x = x * scale - px, y = y * scale - py}
end

function UI.Tooltip(row)
    if not row.entry or not NS.app.db.showTooltips then return end
    local entry = row.entry
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:SetText(entry.title or entry.name or L("tooltipUnknown"))
    if entry.personal then
        GameTooltip:AddLine(L("myTargetsDirect"), 1, 1, 1, true)
        GameTooltip:Show()
        return
    end
    for _, ref in ipairs(entry.refs) do
        GameTooltip:AddLine(ref.text, 1, 1, 1, true)
    end
    if entry.nameList and #entry.nameList > 0 then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L("tooltipNames"), 1, 0.82, 0, true)
        for _, name in ipairs(entry.nameList) do GameTooltip:AddLine(name, 1, 1, 1, true) end
    elseif not entry.name and not entry.outsideZoneNameList then
        GameTooltip:AddLine(L("questNoTarget"), 1, 0.2, 0.2, true)
    end
    if entry.outsideZoneNameList then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L("questOutsideZoneTargets"), 1, 0.82, 0, true)
        for _, name in ipairs(entry.outsideZoneNameList) do GameTooltip:AddLine(name, 0.82, 0.82, 0.82, true) end
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L("focusTip"), 0.75, 0.75, 0.75, true)
    GameTooltip:Show()
end

function UI.OpenQuest(entry)
    -- Native helpers can change quest/map UI before reaching ShowUIPanel's guard.
    if InCombatLockdown() then return end
    local questID = entry and entry.questID
    if type(questID) ~= "number" or questID <= 0 then return end
    local selectQuest = C_QuestLog and C_QuestLog["SetSelectedQuest"]
    if type(QuestMapFrame_OpenToQuestDetails) == "function" then
        QuestMapFrame_OpenToQuestDetails(questID)
    elseif QuestUtil and type(QuestUtil.OpenQuestDetails) == "function" then
        QuestUtil.OpenQuestDetails(questID)
    elseif OpenQuestLog and type(selectQuest) == "function" then
        OpenQuestLog()
        selectQuest(questID)
    elseif GetNumQuestLogEntries and GetQuestLogTitle and QuestLog_SetSelection and ShowUIPanel and QuestLogFrame then
        for index = 1, GetNumQuestLogEntries() do
            if select(8, GetQuestLogTitle(index)) == questID then
                ShowUIPanel(QuestLogFrame)
                QuestLog_SetSelection(index)
                if QuestLog_Update then QuestLog_Update() end
                return
            end
        end
    end
end

local function questListRows(quests, entries, collapsed)
    local zones, groups, headings = {}, {}, {}
    for _, quest in ipairs(quests or {}) do zones[quest.id] = quest.zone end
    for _, entry in ipairs(entries) do
        local zone = zones[entry.questID] or ""
        if not groups[zone] then
            groups[zone] = {}
            headings[#headings + 1] = zone
        end
        local group = groups[zone]
        group[#group + 1] = {entry = entry}
    end
    if #headings == 1 and headings[1] == "" then return groups[""] end
    local current = GetRealZoneText and GetRealZoneText()
    local priority = NS.Core.Readable(current) and current ~= "" and groups[current] and current or nil
    table.sort(headings, function(a, b)
        if a == priority then return b ~= priority end
        if b == priority then return false end
        if a == "" then return false end
        if b == "" then return true end
        local lowerA, lowerB = NS.Core.NameKey(a), NS.Core.NameKey(b)
        if lowerA == lowerB then return a < b end
        return lowerA < lowerB
    end)
    local rows = {}
    for _, zone in ipairs(headings) do
        local folded = collapsed and collapsed[zone] == true
        local title = zone ~= "" and zone or L("questZoneOther")
        local group = groups[zone]
        rows[#rows + 1] = {zoneKey = zone, title = (folded and "+  " or "−  ") .. title .. " (" .. #group .. ")"}
        if not folded then
            for _, item in ipairs(group) do
                rows[#rows + 1] = item
            end
        end
    end
    return rows, headings, priority
end

function UI.Render(app)
    assert(not InCombatLockdown(), "Next: protected update during combat")
    local scale = math.min(1, UIParent:GetHeight() / 410) * app.db.menuScale
    if UI.frame:GetScale() ~= scale then UI.frame:SetScale(scale) end
    local nearby = app.db.trackerNearbyOnly == true
    local entries = nearby and NS.PickerModel.Quests(app, false, true) or NS.Core.QuestEntriesFor(app, false)
    local query = app.questSearch
    if query and query ~= "" then
        local matches = {}
        for _, entry in ipairs(entries) do
            if questSearchText(entry.title):find(query, 1, true)
                or questNamesMatch(entry.nameList, query)
                or questNamesMatch(entry.outsideZoneNameList, query)
            then
                matches[#matches + 1] = entry
            end
        end
        entries = matches
    end
    local zones, priority
    if not nearby or app.db.groupQuestZones then
        app.questListRows, zones, priority = questListRows(app.quests, entries, questZoneState(app))
    else
        local rows = {}
        for index, entry in ipairs(entries) do rows[index] = {entry=entry} end
        app.questListRows = rows
    end
    local personalRows = {}
    for _, name in ipairs(app.db.myTargets) do
        if not query or questSearchText(name):find(query, 1, true) then
            personalRows[#personalRows + 1] = {entry={personal=true, title=name, name=name, refs={}}}
        end
    end
    if #personalRows > 0 then
        local folded = personalTargetsCollapsed(app)
        local title = (folded and "+  " or "−  ") .. L("myTargetsTitle") .. " (" .. #personalRows .. ")"
        local combined = {{personalHeader=true, title=title}}
        if not folded then
            for _, row in ipairs(personalRows) do combined[#combined + 1] = row end
        end
        for _, row in ipairs(app.questListRows) do combined[#combined + 1] = row end
        app.questListRows = combined
    end
    UI.nearbyFilter.tooltipKey = nearby and "trackerShowAll" or "trackerShowNearby"
    UI.nearbyFilter:GetNormalTexture():SetVertexColor(1, nearby and 0.78 or 1, nearby and 0.3 or 1)
    if app.questPriorityZone ~= priority then
        app.questPriorityZone = priority
        app.scrollOffset = 0
    end
    app.questZoneKeys = zones
    app.hasPersonalRows = #personalRows > 0
    local hasGroups = app.hasPersonalRows or (zones ~= nil and #zones > 0)
    if hasGroups then
        local collapsed = questZoneState(app)
        local allCollapsed = not app.hasPersonalRows or not not personalTargetsCollapsed(app)
        for _, zone in ipairs(zones or {}) do
            if not collapsed[zone] then
                allCollapsed = false
                break
            end
        end
        local control = UI.collapseZones
        if control.allCollapsed ~= allCollapsed then
            control.allCollapsed = allCollapsed
            control.tooltipKey = allCollapsed and "expandQuestZones" or "collapseQuestZones"
            -- Use Forever's Objective Tracker art, including the pressed state.
            local atlas = allCollapsed and "ui-questtrackerbutton-expand-all" or "ui-questtrackerbutton-collapse-all"
            setTrackerIconTextures(control, atlas .. "-c60", atlas .. "-pressed-c60",
                allCollapsed and 130838 or 130821, allCollapsed and 130836 or 130820)
            if GameTooltip:IsOwned(control) then control:GetScript("OnEnter")(control) end
        end
    end
    UI.collapseZones:SetShown(hasGroups)
    if UI.search.hasCollapseButton ~= hasGroups then
        UI.search.hasCollapseButton = hasGroups
        UI.search:ClearAllPoints()
        if hasGroups then UI.search:SetPoint("LEFT", UI.collapseZones, "RIGHT", 7, 0)
        else UI.search:SetPoint("LEFT", UI.frame, "TOPLEFT", 16, -41) end
        UI.search:SetPoint("RIGHT", UI.addMobByName, "LEFT", -7, 0)
    end
    local maxOffset = math.max(0, #app.questListRows - UI.PAGE_SIZE)
    app.questScrollRange = maxOffset
    app.scrollOffset = math.max(0, math.min(maxOffset, app.scrollOffset or 0))
    UI.filter.tooltipKey = app.db.watchedOnly and "tracked" or "all"
    UI.filter:GetNormalTexture():SetVertexColor(1, app.db.watchedOnly and 0.78 or 1, app.db.watchedOnly and 0.3 or 1)
    if UI.minimalQuestScroll then
        UI.updatingQuestScroll = true
        UI.scrollbar:SetVisibleExtentPercentage(math.min(1, UI.PAGE_SIZE / math.max(1, #app.questListRows)))
        UI.scrollbar:SetPanExtentPercentage(1 / math.max(1, maxOffset))
        UI.scrollbar:SetScrollPercentage(maxOffset > 0 and app.scrollOffset / maxOffset or 0, true)
        UI.updatingQuestScroll = nil
    else
        UI.scrollbar:SetMinMaxValues(0, maxOffset)
        UI.scrollbar:SetValue(app.scrollOffset)
    end
    UI.scrollbar:SetShown(maxOffset > 0)
    UI.empty:SetText(app.error or (query and query ~= "" and L("questSearchEmpty"))
        or (nearby and L("trackerNearbyEmpty"))
        or (app.db.watchedOnly and L("emptyTracked") or L("emptyAll")))
    UI.empty:SetShown(#entries == 0 and #personalRows == 0)
    UI.RenderRows(app)
    UI.UpdateStatus(app)
end

function UI.ScrollQuests(app, delta)
    if InCombatLockdown() or not UI.scrollbar then return end
    local maxOffset = app.questScrollRange or 0
    local nextOffset = math.max(0, math.min(maxOffset, (app.scrollOffset or 0) + delta))
    if UI.minimalQuestScroll then
        if maxOffset == 0 then return end
        setQuestScrollOffset(app, nextOffset)
        UI.updatingQuestScroll = true
        UI.scrollbar:SetScrollPercentage(app.scrollOffset / maxOffset, true)
        UI.updatingQuestScroll = nil
    else
        UI.scrollbar:SetValue(nextOffset)
    end
end

function UI.RenderRows(app)
    assert(not InCombatLockdown(), "Next: protected scroll during combat")
    local entries = app.questListRows or {}
    local contrast = app.db.questHighContrast == true
    local opacity = app.db.questContrastIntensity / 100
    for index, row in ipairs(UI.rows) do
        local item = index <= UI.PAGE_SIZE and entries[(app.scrollOffset or 0) + index] or nil
        local entry = item and item.entry
        local header = UI.zoneHeaders[index]
        header.zoneKey = item and item.zoneKey
        header.personalHeader = item and item.personalHeader
        local showHeader = header.zoneKey ~= nil or header.personalHeader
        if showHeader then
            header.caption:SetText(item.title)
            header.caption:SetTextColor(1, contrast and 0.9 or 0.82, contrast and 0.48 or 0)
            header.contrastBackground:SetShown(contrast)
            header.contrastBackground:SetAlpha(opacity)
        end
        header:SetShown(not not showHeader)
        local identity = entry and (entry.personal and entry.name or entry.questID)
        if row.fallbackQuestID ~= identity then row.fallbackIndex, row.fallbackFinisherIndex = nil, nil end
        row.fallbackQuestID = identity
        row.entry = entry
        row.feedback = entry and entry.personal and "myTargets" or "questList"
        local showRemove = entry and entry.personal or false
        row.removePersonal:SetShown(showRemove)
        local macro = entry and NS.Core.EntryMacro(entry, NS.Core.TargetFeedbackSettings(app.db, row.feedback))
        if row:GetAttribute("macrotext1") ~= macro then row:SetAttribute("macrotext1", macro) end
        if entry then
            row.nameText:SetText(entry.title)
            if entry.name then
                row.nameText:SetTextColor(1, contrast and 0.9 or 0.82, contrast and 0.48 or 0)
            else
                local grey = contrast and 0.86 or 0.7
                row.nameText:SetTextColor(grey, grey, grey)
            end
            row.contrastBackground:SetShown(contrast)
            row.contrastBackground:SetAlpha(opacity)
            row.icon:SetDesaturated(not entry.name)
            row.pushedIcon:SetDesaturated(not entry.name)
            row.focusMark:SetShown(not entry.personal and entry.questID == app.db.focusQuestID)
            local progress = not entry.personal and entry.total > 0
                and (entry.done .. "/" .. entry.total) or ""
            row.detail:SetText(progress)
            local nameEnd = showRemove and row.removePersonal or (progress ~= "" and row.detail or row)
            if row.nameEnd ~= nameEnd then
                row.nameEnd = nameEnd
                row.nameText:ClearAllPoints()
                row.nameText:SetPoint("LEFT", row.icon, "RIGHT", 5, 0)
                row.nameText:SetPoint("RIGHT", nameEnd, nameEnd == row and "RIGHT" or "LEFT", -4, 0)
            end
            row:Show()
        else
            row.focusMark:Hide()
            row:Hide()
        end
    end
end

function UI.UpdateStatus(app)
    if not UI.settingsButton then return end
    local status = NS.Database.status
    if status ~= L("dbMissing") and status ~= L("dbUpdate") and status ~= L("dbIncompatible")
        and status ~= L("dbIncomplete") and status ~= L("dbLocale") and status ~= L("dbRead")
        and status ~= L("dbClassic") then
        UI.settingsButton.statusHint = nil
        return
    end
    if status == L("dbMissing") and app.db.masterAllModules ~= false then
        if _G.Polestar and _G.Polestar.Engine and app.db.polestarIntegration == false then
            status = L("dbEnablePolestar")
        elseif NS.RestedXP.FollowTheArrowAvailable() and app.db.followTheArrowIntegration == false then
            status = L("dbEnableFollowTheArrow")
        end
    end
    UI.settingsButton.statusHint = status
end
