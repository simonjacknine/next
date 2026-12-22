local _, NS = ...
local Pad = {}
NS.Gamepad = Pad
local L, readable = NS.L, NS.Core.Readable
local forever

function Pad.Forever()
    if forever ~= nil then return forever end
    local interface = GetBuildInfo and select(4, GetBuildInfo())
    if type(interface) ~= "number" then return false end
    forever = interface >= 16000 and interface < 17000
    return forever
end

function Pad.Enabled()
    if not Pad.Forever() then return false end
    -- A connected controller alone does not mean the native gamepad UI is active.
    if InputUtil and InputUtil.IsGamepadUIEnabled then return InputUtil.IsGamepadUIEnabled() == true end
    if C_InputInterfaceStyle and C_InputInterfaceStyle.GetCurrentStyle and Enum and Enum.InputDeviceInterfaceType then
        return C_InputInterfaceStyle.GetCurrentStyle() == Enum.InputDeviceInterfaceType.Gamepad
    end
    return C_GamePad and C_GamePad.IsEnabled and C_GamePad.IsEnabled() == true or false
end

function Pad.Icon(key)
    if key:find("+", 1, true) then
        local parts = {}
        for token in key:gmatch("[^+]+") do parts[#parts + 1] = Pad.Icon(token) end
        return table.concat(parts, " + ")
    end
    local prefix, button = key:match("^(.-)(PAD[%w]+)$")
    if not button or (prefix ~= "" and prefix:sub(-1) ~= "-") then return key end
    local icons = InputIconTextureSetUtility
    if icons and icons.GetNormalActiveInputIconButtonTexture then
        -- The active texture set can be absent while the device is changing.
        local ok, atlas = pcall(icons.GetNormalActiveInputIconButtonTexture, button)
        if ok and readable(atlas) and type(atlas) == "string" and atlas ~= "" then
            return prefix .. "|A:" .. atlas .. ":18:18|a"
        end
    end
    return prefix .. (_G["KEY_" .. button] or (GetBindingText and GetBindingText(button)) or button)
end

function Pad.Label(button, text)
    return Pad.Icon(button) .. " " .. text
end

local function context()
    return Enum and Enum.BindingContext and Enum.BindingContext.GamepadModeInGameCore
end

function Pad.UseControllerBindings()
    return Pad.Enabled() and context() ~= nil
end

local modifiers = {"PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER"}

local function barKeys()
    return GetBindingKey("GAMEPADLEFTMOD", 1), GetBindingKey("GAMEPADRIGHTMOD", 1)
end

function Pad.BarModifier(key)
    local left, right = barKeys()
    return key == left or key == right
end

function Pad.Modifier(key)
    if Pad.BarModifier(key) then return true end
    if context() then
        for _, name in ipairs(modifiers) do
            if name == key then return not Pad.ActionIndex(key) end
        end
    end
    return false
end

-- A controller layer isn't necessarily an emulated keyboard modifier. Keep
-- physical names for display and never pass e.g. PADLSHOULDER+PAD1 to SetBinding.
function Pad.Chord(key, input)
    input = input or Pad.input
    local held = input and input.qtHeld
    if not held or not next(held) then return key end
    -- While placing a macro, triggers go to the native bar. WoW only sends
    -- ButtonUp to the frame that consumed ButtonDown, so prune released
    -- triggers before a retry. Never infer extra keys from binding state.
    if input == Pad.input and input.step == "padMacro" and type(IsKeyDown) == "function" then
        for name in pairs(held) do
            if Pad.BarModifier(name) and not IsKeyDown(name, true) then held[name] = nil end
        end
    end
    local parts = {}
    local left, right = barKeys()
    if left and left ~= key and held[left] then parts[#parts + 1] = left end
    if right and right ~= key and right ~= left and held[right] then parts[#parts + 1] = right end
    for _, name in ipairs(modifiers) do
        if name ~= key and name ~= left and name ~= right and held[name] then
            parts[#parts + 1] = name
        end
    end
    parts[#parts + 1] = key
    return table.concat(parts, "+")
end

function Pad.SlotHint()
    local left, right = barKeys()
    local direction = GetBindingKey("GAMEPADACTIONBUTTON1", 1) or "PADDLEFT"
    local face = GetBindingKey("GAMEPADACTIONBUTTON8", 1) or "PAD1"
    local examples = {Pad.Icon(direction)}
    if left then examples[#examples + 1] = Pad.Icon(left .. "+" .. direction) end
    if right then examples[#examples + 1] = Pad.Icon(right .. "+" .. face) end
    if left and right then examples[#examples + 1] = Pad.Icon(left .. "+" .. right .. "+" .. face) end
    return table.concat(examples, "   ·   ")
end

function Pad.MenuOpen()
    return (GameMenuFrame and GameMenuFrame.IsShown and GameMenuFrame:IsShown())
        or (SettingsPanel and SettingsPanel.IsShown and SettingsPanel:IsShown())
end

-- A/B in the game menu must never confirm or cancel a pending assignment.
local function yieldToMenu(input)
    if input ~= Pad.input or not Pad.MenuOpen() then return false end
    input.qtHeld, input.tap = {}, nil
    if not InCombatLockdown() then input:SetPropagateKeyboardInput(true) end
    return true
end

-- Both Next! settings and the intro wait for a modifier's release before
-- treating it as a standalone key. Each new capture starts with no keys held.
function Pad.Capture(input, handler, onTap, keepHeld)
    input.qtHeld, input.tap = handler and (keepHeld and input.qtHeld or {}) or nil, nil
    input:SetScript("OnGamePadButtonDown", handler and function(self, key)
        if yieldToMenu(self) then return true end
        self.tap = nil
        if Pad.Modifier(key) then
            if onTap and not next(self.qtHeld) then self.tap = key end
            self.qtHeld[key] = true
        end
        local capture = self.qtHeld
        local propagate = handler(self, key) == true
        -- Handling the key may have closed capture or started another step.
        if self.qtHeld == capture and not InCombatLockdown() and self:IsShown() then
            self:SetPropagateKeyboardInput(propagate)
        end
        return propagate
    end or nil)
    input:SetScript("OnGamePadButtonUp", handler and function(self, key)
        if yieldToMenu(self) then return true end
        self.qtHeld[key] = nil
        local tap = self.tap == key
        self.tap = nil
        if tap and onTap and not InCombatLockdown() then
            onTap(key)
            return false
        end
        local propagate = not onTap and Pad.BarModifier(key)
        if not InCombatLockdown() then self:SetPropagateKeyboardInput(propagate) end
        return propagate
    end or nil)
    input:EnableGamePadButton(handler ~= nil)
end

-- Capture only choices and key assignments. For practice we remove the
-- scripts entirely and let WoW dispatch the requested action itself.
function Pad.Listen(handler, step, onTap, practiceKey)
    local input = Pad.input
    if not input then
        if not handler or InCombatLockdown() then return end
        input = CreateFrame("Frame", nil, UIParent)
        input:SetFrameStrata("FULLSCREEN_DIALOG")
        if not input.EnableGamePadButton then input:Hide(); return end
        Pad.input = input
    end
    -- Drawing an error on the same step must not lose a still-held trigger.
    Pad.Capture(input, handler, onTap, step and input.step == step)
    input.step, input.practiceKey = step, practiceKey
    if not InCombatLockdown() then input:SetPropagateKeyboardInput(not handler) end
    input:SetShown(handler ~= nil)
    Pad.SyncShortcuts()
end

-- Match the native ActionBarEditFrame. The current layer and page unit
-- determine the storage slot. Never guess a slot from a button number.
function Pad.ActionIndex(key)
    -- This is the mapping used by ActionBarEditFrame:AttemptBindDown.
    -- A context lookup can instead return a special action such as JUMP.
    for i = 1, 8 do
        local first, second = GetBindingKey("GAMEPADACTIONBUTTON" .. i, 1)
        if first == key or second == key then return i end
    end
    if context() and GetBindingAction then
        local binding = GetBindingAction(key, nil, context())
        if not readable(binding) then return end
        if binding and binding ~= "" then
            local index = binding:match("^GAMEPADACTIONBUTTON([1-8])$")
            return index and tonumber(index)
        end
    end
end

local function activeSlot(chord, replay)
    local pages = GamepadMainActionBarFrame and GamepadMainActionBarFrame.PageUnit
    if not pages or not pages.GetActiveBar or not C_GamepadUI or not C_GamepadUI.IsValidGamepadActionStorageSlotIndex then return end
    if pages.IsForbidden and pages:IsForbidden() then return end
    if pages.IsPossessBarActiveBarForPageUnit and pages:IsPossessBarActiveBarForPageUnit() then return end
    local key = chord:match("([^+]+)$")
    local index = Pad.ActionIndex(key)
    if not index then return end
    local bar = pages:GetActiveBar()
    local left, right = barKeys()
    local slotKey
    local first = chord:match("^([^+]+)%+")
    if replay and pages.actionBars and not first then bar = pages.actionBars.topBar or bar end
    if first and pages.actionBars then
        if first == left or first == right then
            local both = left and right and chord == left .. "+" .. right .. "+" .. key
            local layer = both and "bottomBar" or first == left and "leftBar" or "rightBar"
            local expected = pages.actionBars[layer]
            -- Replaying a saved shortcut does not require holding the trigger.
            if replay then bar = expected end
            if bar ~= expected or (not both and chord ~= first .. "+" .. key) then return end
        else
            -- LB/RB normally select a targeting mode. Offer its corresponding
            -- real crossbar slot explicitly, never write to the unmodified bar.
            if chord ~= first .. "+" .. key or not SetOverrideBindingMacro or not SecureHandlerWrapScript
                or not RegisterStateDriver or not ClearOverrideBindings or not SetOverrideBindingClick then return end
            if first == "PADLSHOULDER" and left then
                bar, slotKey = pages.actionBars.leftBar, left .. "+" .. key
            elseif first == "PADRSHOULDER" and right then
                bar, slotKey = pages.actionBars.rightBar, right .. "+" .. key
            else return end
        end
    end
    if not bar or not bar.GetActionButtonByIndex or (bar.IsForbidden and bar:IsForbidden()) then return end
    local button = bar:GetActionButtonByIndex(index)
    if not button or not button.GetID or (button.IsForbidden and button:IsForbidden()) then return end
    local slot = button:GetID()
    if readable(slot) and type(slot) == "number" and slot > 0 and C_GamepadUI.IsValidGamepadActionStorageSlotIndex(slot) then
        return slot, slotKey
    end
end

local function isMacro(kind, id, subtype, index)
    return readable(kind) and readable(id) and readable(subtype)
        and kind == "macro" and id == index and subtype ~= "spell" and subtype ~= "item"
end

-- A replay can reuse an owned slot, but never trust a remembered page blindly.
function Pad.SavedMacroAvailable(app, saved)
    if type(saved.key) ~= "string" or type(saved.slot) ~= "number" or not GetActionInfo
        or not app.db.masterMacroEnabled or not C_GamepadUI or not C_GamepadUI.IsValidGamepadActionStorageSlotIndex
        or not C_GamepadUI.IsValidGamepadActionStorageSlotIndex(saved.slot) then return false end
    local slot, alias = activeSlot(saved.key, true)
    if slot ~= saved.slot or alias ~= saved.slotKey or Pad.BindingOwner(app.db, saved.key) then return false end
    local shortcut = app.db.padMacro
    if alias and (type(shortcut) ~= "table" or shortcut.key ~= saved.key or shortcut.slot ~= slot) then return false end
    local index = NS.MasterMacro.OwnedIndex(app)
    if not index then return false end
    local kind, id, subtype = GetActionInfo(saved.slot)
    return isMacro(kind,id,subtype,index)
end

function Pad.PlanMacro(app, key, confirming)
    if InCombatLockdown() or not Pad.Enabled() then return end
    if not GetCursorInfo or not GetActionInfo or not PickupMacro or not GetBindingKey then return end
    local cursor = GetCursorInfo()
    if not readable(cursor) or cursor then return nil, "padCursor" end
    local slot, slotKey = activeSlot(key, confirming)
    if not slot then return end
    local native = NS.MasterMacro
    if native.EditorOpen() then return false, "macroEditorOpen" end
    if not native.DataReady(app) then return false, "masterMacroPending" end
    local index = native.OwnedIndex(app)
    if not index or not app.db.masterMacroEnabled then return false, "masterMacroPending" end
    local kind, id, subtype = GetActionInfo(slot)
    if not readable(kind) then return false end
    local present = isMacro(kind, id, subtype, index)
    if kind and not present then return nil, "padOccupied" end
    -- Some slots are populated even when the action itself cannot be inspected.
    if not present and C_ActionBar and C_ActionBar.HasAction then
        local occupied = C_ActionBar.HasAction(slot)
        if not readable(occupied) or occupied ~= false then return nil, "padOccupied" end
    end
    -- Capture every affected shortcut. Two slots or an alias can change
    -- independently while the replacement question is open.
    local changes = {}
    for field in pairs(NS.UI.padActions) do
        local old = app.db[field]
        if old and (old == key or old == slotKey) then changes[#changes+1] = field .. "=" .. old end
    end
    local alias = app.db.padMacro
    if type(alias) == "table" and (slotKey or alias.key == key)
        and (alias.key ~= key or alias.slot ~= slot or not slotKey) then
        changes[#changes+1] = tostring(alias.key) .. "=" .. tostring(alias.slot)
    end
    table.sort(changes)
    return {key=key, slot=slot, slotKey=slotKey, index=index, present=present,
        conflict=#changes > 0 and table.concat(changes,",") or nil}
end

function Pad.PlaceMacro(app, plan)
    local current, err = Pad.PlanMacro(app, plan.key, true)
    if not current or current.slot ~= plan.slot or current.slotKey ~= plan.slotKey
        or current.index ~= plan.index or current.conflict ~= plan.conflict then return false, err end
    local assign = GamepadActionBarBindingUtil and GamepadActionBarBindingUtil.AssignActionToGamepadStandardSlot
    if not current.present then
        if not assign or not assign(plan.slot, PickupMacro, plan.index) then return false end
        local kind, id, subtype = GetActionInfo(plan.slot)
        if not isMacro(kind, id, subtype, plan.index) then return false end
    end
    for field in pairs(NS.UI.padActions) do
        local existing = app.db[field]
        if existing and (existing == plan.key or existing == plan.slotKey) then app.db[field] = nil end
    end
    if plan.slotKey then
        app.db.padMacro = {key=plan.key, slot=plan.slot}
    elseif type(app.db.padMacro) == "table" and app.db.padMacro.key == plan.key then
        app.db.padMacro = nil
    end
    Pad.SyncShortcuts()
    return true
end

-- Forever's core context is separate from the keyboard binding set. Editing
-- that set does not displace a crossbar action, and changing the crossbar key
-- itself would also change every other layer. Scope these clicks to our HUD.
function Pad.NativeAction(chord, settingsSlot)
    local key = chord:match("([^+]+)$")
    local core = context()
    local action = core and GetBindingAction(key, nil, core)
    if not readable(action) then return end
    -- The core layer also handles keys outside the action bars (e.g. sticks).
    -- A temporary click on those keys isn't a keyboard binding conflict.
    local active = core and C_KeyBindings and type(C_KeyBindings.IsBindingContextActive) == "function"
        and C_KeyBindings.IsBindingContextActive(core)
    if chord ~= key or (core and (settingsSlot or active or Pad.Modifier(key) or Pad.ActionIndex(key)
        or (type(action) == "string" and action:match("^GAMEPAD")))) then
        -- Releasing the shoulder to confirm a chord changes the temporary
        -- action. Only compare the underlying context across those two steps.
        return action or ""
    end
end

function Pad.BindingOwner(db, key)
    for field, action in pairs(NS.UI.padActions) do
        if db[field] == key then return field, action.command end
    end
end

local function hasShortcuts(db, only)
    if type(db.padMacro) == "table" and (not only or db.padMacro.key == only) then return true end
    for field in pairs(NS.UI.padActions) do
        if type(db[field]) == "string" and (not only or db[field] == only) then return true end
    end
    return false
end

local function shortcutButton(chord, prefix)
    if type(chord) ~= "string" or #chord > 85 then return end
    local base = chord:match("(PAD[A-Z0-9]+)$")
    if not base or base == "PADBACK" or base == "PADFORWARD" then return end
    -- Keep a standalone trigger bound through its own release. Other plain
    -- buttons must still yield to the native layer while it is held.
    if prefix .. base == chord or (chord == base and prefix == base .. "+") then return base end
end

local function hudAvailable()
    if Pad.MenuOpen() or not Pad.Enabled() then return false end
    local manager = GamepadSharedUtility and GamepadSharedUtility.InputBindingManager
    return not manager or not manager.IsOnlyCoreBindingSetActive or manager:IsOnlyCoreBindingSetActive()
end

function Pad.CanSkip(chord)
    -- A remapped Back button can itself be the requested action.
    return not chord:match("PADBACK$") and not Pad.BarModifier("PADBACK")
end

local function bindLayer(frame, prefix)
    local db = NS.app.db
    if frame.layer then ClearOverrideBindings(frame) end
    frame.layer = prefix
    if not prefix then return end
    if frame.skip then
        SetOverrideBindingClick(frame, true, "PADBACK", "QuestTargetsTutorialSkip", "LeftButton")
    end
    if not frame.modifiers then return end
    local function bind(chord, action)
        if frame.only and frame.only ~= chord then return end
        local key = shortcutButton(chord, prefix)
        if not key then return end
        local function assign(binding)
            if not action then SetOverrideBindingMacro(frame, true, binding, "Next!")
            elseif action.target then SetOverrideBindingClick(frame, true, binding, action.target, "LeftButton")
            elseif SetOverrideBinding then SetOverrideBinding(frame, true, binding, action.command) end
        end
        assign(key)
        local meta = CreateKeyChordStringUsingMetaKeyState and CreateKeyChordStringUsingMetaKeyState(key)
        if prefix ~= "" and meta and meta ~= key then assign(meta) end
    end
    for field, action in pairs(NS.UI.padActions) do
        if db[field] then bind(db[field], action) end
    end
    local alias = db.padMacro
    local key = type(alias) == "table" and (not frame.only or frame.only == alias.key) and shortcutButton(alias.key, prefix)
    if key and SetOverrideBindingMacro and db.masterMacroEnabled and GetActionInfo and C_GamepadUI
        and C_GamepadUI.IsValidGamepadActionStorageSlotIndex and type(alias.slot) == "number"
        and C_GamepadUI.IsValidGamepadActionStorageSlotIndex(alias.slot) and activeSlot(alias.key) == alias.slot then
        local index = NS.MasterMacro.OwnedIndex(NS.app)
        local kind, id, subtype = GetActionInfo(alias.slot)
        if index and isMacro(kind, id, subtype, index) then
            bind(alias.key)
        end
    end
end

local function watchedModifiers()
    local keys = {}
    local function add(name)
        if not name then return end
        for i = 1, #keys do if keys[i] == name then return end end
        keys[#keys + 1] = name
    end
    local left, right = barKeys()
    add(left)
    add(right)
    for _, name in ipairs(modifiers) do
        if Pad.Modifier(name) then add(name) end
    end
    return keys
end

-- Like Blizzard_GamepadActionBars/ClassActionFlyout, observe physical state
-- without registering a button receiver. Only rebuild a layer on change.
local function updateLayer(frame)
    if InCombatLockdown() then return end
    if not hudAvailable() then
        if frame.layer then bindLayer(frame, nil) end
        return
    end
    local changed = not frame.layer
    if frame.watch then
        if changed then
            -- The user may have remapped a trigger while the menu was open.
            frame.modifiers, frame.qtHeld = watchedModifiers(), {}
        end
        for i = 1, #frame.modifiers do
            local key = frame.modifiers[i]
            local down = IsKeyDown(key, true) or nil
            if frame.qtHeld[key] ~= down then
                frame.qtHeld[key] = down
                changed = true
            end
        end
    end
    if changed then bindLayer(frame, Pad.Chord("", frame)) end
end

function Pad.SyncShortcuts()
    if InCombatLockdown() then return end
    local db, frame = NS.app.db, Pad.shortcuts
    local input, panel = Pad.input, NS.TargetPicker.frame
    local only = input and input.practiceKey
    local active = db and Pad.Enabled() and not NS.UI.bindingCapture and not (panel and panel:IsShown())
        and (only or not (input and input.step))
    local skip = active and only and Pad.CanSkip(only)
    local watch = active and type(IsKeyDown) == "function" and hasShortcuts(db, only)
    active = skip or watch
    if not active and not frame then return end
    if not frame then
        if not (SetOverrideBindingClick and ClearOverrideBindings and RegisterStateDriver and SecureHandlerWrapScript) then return end
        frame = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
        Pad.shortcuts = frame
        -- Releasing a shoulder in combat must never leave the bare A/B button
        -- captured. The secure owner drops its bindings before lockdown.
        SecureHandlerWrapScript(frame, "OnHide", frame, [[self:ClearBindings()]])
        RegisterStateDriver(frame, "visibility", "[combat] hide; show")
    end
    frame:SetScript("OnUpdate", active and updateLayer or nil)
    frame.only, frame.skip, frame.watch = only, skip, watch
    frame.modifiers, frame.qtHeld = nil, nil
    bindLayer(frame, nil)
    if active then updateLayer(frame) end
end

-- The override owner is the secure picker. Its OnHide clears every shortcut.
-- Bind the confirm button directly to the same protected row as a mouse click.
Pad.OnShow = [[
    if self:GetAttribute("qtPad") then
        local row = self:GetAttribute("qtPadRow")
        self:SetBindingClick(true, "PAD1", row and "QuestTargetsPickerRow"..row or "QuestTargetsPickerExpand", "LeftButton")
        self:SetBindingClick(true, "PAD2", "QuestTargetsClosePicker", "LeftButton")
        self:SetBindingClick(true, "PADDUP", "QuestTargetsPickerUp", "LeftButton")
        self:SetBindingClick(true, "PADDDOWN", "QuestTargetsPickerDown", "LeftButton")
        self:SetBindingClick(true, "PADDLEFT", "QuestTargetsPickerQuests", "LeftButton")
        self:SetBindingClick(true, "PADDRIGHT", "QuestTargetsPickerPersonal", "LeftButton")
        self:SetBindingClick(true, "PAD3", "QuestTargetsPickerExpand", "LeftButton")
    end
]]

local move = [[
    if down then return end
    local row = control:GetAttribute("qtPadRow")
    if not row then return false end
    local delta = self:GetAttribute("qtDelta")
    row = row + delta
    if row < 1 or row > control:GetAttribute("qtPadCount") then
        control:CallMethod("PadPage", delta)
    else
        control:SetAttribute("qtPadRow", row)
        control:SetBindingClick(true, "PAD1", "QuestTargetsPickerRow"..row, "LeftButton")
        control:CallMethod("PadPaint", row)
    end
    return false
]]

function Pad.Attach(panel, changePage, tab, expand)
    if InCombatLockdown() or not Pad.Forever() or not SecureHandlerWrapScript then return end
    for _, row in ipairs(panel.rows) do
        row.padFocus = row:CreateTexture(nil, "BACKGROUND")
        row.padFocus:SetAllPoints(row)
        row.padFocus:SetColorTexture(1, 0.78, 0.15, 0.32)
        row.padFocus:Hide()
    end
    panel.padStrip = panel:CreateTexture(nil, "BACKGROUND")
    panel.padStrip:SetPoint("BOTTOMLEFT")
    panel.padStrip:SetPoint("BOTTOMRIGHT")
    panel.padStrip:SetColorTexture(0.03, 0.02, 0.01, 0.84)
    panel.padStrip:Hide()
    panel.padHint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    panel.padHint:SetPoint("BOTTOM", 0, 7)
    panel.padHint:SetWidth(math.max(1, (panel:GetWidth() or 0) - 10))
    panel.padHint:Hide()
    function panel:PadPaint(index)
        for i, row in ipairs(self.rows) do row.padFocus:SetShown(i == index) end
    end
    function panel:PadPage(delta)
        if InCombatLockdown() or self.tutorial or self.page + delta < 1 or self.page + delta > self.padPages then return end
        self:SetAttribute("qtPadRow", delta > 0 and 1 or #self.rows)
        changePage(delta)
    end
    local function nav(name, delta, action)
        local button = CreateFrame("Button", "QuestTargetsPicker" .. name, panel, "SecureActionButtonTemplate")
        button:RegisterForClicks("LeftButtonUp")
        button:SetAttribute("useOnKeyDown", false)
        if delta then
            button:SetAttribute("qtDelta", delta)
            SecureHandlerWrapScript(button, "OnClick", panel, move)
        else
            button:SetScript("PostClick", function(_, _, down)
                if down or InCombatLockdown() or panel.tutorial then return end
                action()
            end)
        end
    end
    nav("Up", -1)
    nav("Down", 1)
    nav("Quests", nil, function() tab(false) end)
    nav("Personal", nil, function() tab(true) end)
    nav("Expand", nil, function()
        local row = panel.rows[panel:GetAttribute("qtPadRow")]
        if row and row.entry and row.entry.questID then expand(row.entry) end
    end)
end

function Pad.Hints(panel, locked)
    if not panel.padHint or not panel:GetAttribute("qtPad") then return end
    local hint = Pad.Icon("PADDUP") .. Pad.Icon("PADDDOWN") .. "   " .. Pad.Label("PAD1", L("padTarget"))
        .. "   " .. Pad.Label("PAD2", CLOSE or L("tutorialBack"))
    if not locked and not panel.tutorial then
        hint = hint .. "\n" .. Pad.Icon("PADDLEFT") .. Pad.Icon("PADDRIGHT") .. " " .. L("padTabs")
        if not panel.personal then hint = hint .. "   " .. Pad.Label("PAD3", L("padExpand")) end
    end
    panel.padHint:SetText(hint)
end

function Pad.Refresh(panel, count, pages)
    if not panel.padHint or InCombatLockdown() then return 0 end
    local active = Pad.Enabled()
    if not active and not panel:GetAttribute("qtPad") then return 0 end
    panel:SetAttribute("qtPad", active)
    panel.padHint:SetShown(active)
    local height = active and (panel.tutorial and 24 or 44) or 0
    if panel.padHeight ~= height then
        panel.padHeight = height
        panel.padStrip:SetShown(active)
        panel.padStrip:SetHeight(height)
        panel.controls:ClearAllPoints()
        panel.controls:SetPoint("TOPLEFT", panel, "TOPLEFT")
        panel.controls:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, height)
    end
    panel.padPages = pages
    local index = active and count > 0 and math.min(panel:GetAttribute("qtPadRow") or 1, count) or nil
    panel:SetAttribute("qtPadCount", count)
    panel:SetAttribute("qtPadRow", index)
    panel:PadPaint(index)
    if panel:IsShown() and active then
        local confirm = index and "QuestTargetsPickerRow" .. index or "QuestTargetsPickerExpand"
        SetOverrideBindingClick(panel, true, "PAD1", confirm, "LeftButton")
    end
    Pad.Hints(panel, false)
    return height
end
