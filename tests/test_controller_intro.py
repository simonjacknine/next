"""Forever controller setup and hardware dispatch with the native bar stubbed."""
import unittest

import test_quest_targets as addon
import test_quest_targets_master_macro as master
import test_target_picker_ui as picker


class ControllerIntroTests(unittest.TestCase):
    def prepare(self, interface=16001, enabled=True):
        addon.QuestTargetsTests.setUp(self)
        master.MasterMacroTests.mock_macros(self, interface)
        picker.TargetPickerUITests.install_secure_clicks(self)
        self.lua.globals().controller = enabled
        self.lua.execute("""
            prepareBindingPopups()
            InputUtil={IsGamepadUIEnabled=function() return controller end}
            C_GamePad={IsEnabled=function() return controller end}
            InputIconTextureSetUtility={GetNormalActiveInputIconButtonTexture=function(key) return 'Device_'..key end}
            getmetatable(UIParent).__index.EnableGamePadButton=function(self,on) self.pad=on end
            function SetOverrideBindingClick(owner, priority, key, button, mouse)
                assert(not combat)
                owner.shortcuts=owner.shortcuts or {}
                owner.shortcuts[key]=button
            end
            function ClearOverrideBindings(owner) assert(not combat); owner.shortcuts=nil end
            function pad(key)
                local input=NS.Gamepad.input
                assert(input and input.pad and input:IsShown(), 'missing controller capture for '..key)
                if physical then physical[key]=true end
                return input:GetScript('OnGamePadButtonDown')(input,key)
            end
            function release(key)
                if physical then physical[key]=nil end
                local input=NS.Gamepad.input
                local up=input:GetScript('OnGamePadButtonUp')
                if up then up(input,key) end
            end
            function nativeBar()
                physical={}
                function IsKeyDown(key, excludeBindingState)
                    assert(excludeBindingState, 'must use the physical state')
                    return physical[key] or false
                end
                Enum={BindingContext={GamepadModeInGameCore=9}}
                bindings.GAMEPADLEFTMOD={'PADLTRIGGER'}
                bindings.GAMEPADRIGHTMOD={'PADRTRIGGER'}
                bindings.GAMEPADLEFTTARGETMODIFIER={'PADLSHOULDER'}
                bindings.GAMEPADACTIONBUTTON8={'PAD1'}
                bindings.GAMEPADACTIONBUTTON7={'PAD2'}
                local old=GetBindingAction
                function GetBindingAction(key,check,context)
                    if check and overlays[key] then return overlays[key] end
                    if check or context==9 then return old(key) end
                    local action=old(key)
                    if action:match('^GAMEPAD') then return '' end
                    return action
                end
                overlays={}
                local click,clear=SetOverrideBindingClick,ClearOverrideBindings
                function SetOverrideBindingClick(owner,priority,key,name,button)
                    click(owner,priority,key,name,button)
                    if owner==NS.Gamepad.shortcuts then overlays[key]='CLICK '..name..':'..button end
                end
                function SetOverrideBindingMacro(owner,priority,key,name)
                    assert(not combat and owner==NS.Gamepad.shortcuts)
                    overlays[key]='MACRO '..name
                end
                function ClearOverrideBindings(owner)
                    if owner==NS.Gamepad.shortcuts then overlays={} end
                    clear(owner)
                end
                function layer(slot)
                    return {GetActionButtonByIndex=function(_,i)
                        assert(i==7 or i==8)
                        return {GetID=function() return slot end}
                    end}
                end
                pages=GamepadMainActionBarFrame.PageUnit
                pages.actionBars={topBar=layer(0),leftBar=layer(409),rightBar=layer(410),bottomBar=layer(411)}
                function pages:GetActiveBar() return self.actionBars[activeLayer or 'topBar'] end
                C_GamepadUI.IsValidGamepadActionStorageSlotIndex=function(slot) return slot>=409 and slot<=411 end
                function updateHUD()
                    local f=NS.Gamepad.shortcuts
                    assert(not f.pad and not f:GetScript('OnGamePadButtonDown') and not f:GetScript('OnGamePadButtonUp'))
                    local update=f:GetScript('OnUpdate')
                    if update and f:IsShown() then update(f,1/60) end
                end
                function hud(key,down)
                    physical[key]=down or nil
                    updateHUD()
                end
            end
            function openBindings()
                nativeBar()
                pad('PAD2')
                NS.UI.Settings(NS.app)
                controls=NS.UI.settings
                SettingsPanel=CreateFrame('Frame')
                SettingsPanel:Show()
                C_KeyBindings={IsBindingContextActive=function() return false end}
                function SetOverrideBinding(owner,priority,key,command)
                    assert(not combat and owner==NS.Gamepad.shortcuts)
                    overlays[key]=command
                end
                function startBind(control)
                    control:GetScript('OnClick')(control,'LeftButton')
                    assert(control.listening)
                end
                function inputButton(control,key,up)
                    local handler=control:GetScript(up and 'OnGamePadButtonUp' or 'OnGamePadButtonDown')
                    assert(handler,'capture ended before '..key)
                    handler(control,key)
                end
            end
            function nav(key) press(assert(_G[assert(panel.shortcuts[key],key)])) end
            function glyph(object,key) return object:GetText():find('Device_'..key,1,true) end
            bindings={['CLICK QuestTargetsMaster:LeftButton']={'SHIFT-SPACE'},GAMEPADACTIONBUTTON4={'PAD3'}}
            slots={}
            function GetCursorInfo() return cursor end
            function GetActionInfo(slot) if slots[slot] then return unpack(slots[slot]) end end
            function PickupMacro(index) assert(index==macroIndex and not combat); held=index end
            C_GamepadUI={IsValidGamepadActionStorageSlotIndex=function(slot) return slot==409 end}
            GamepadMainActionBarFrame={PageUnit={
                IsPossessBarActiveBarForPageUnit=function() return possess end,
                GetActiveBar=function() return {GetActionButtonByIndex=function(_,i)
                    assert(i==4)
                    return {GetID=function() return 409 end}
                end} end}}
            GamepadActionBarBindingUtil={AssignActionToGamepadStandardSlot=function(slot,fn,index)
                assert(not cursor and not slots[slot] and slot==409)
                fn(index)
                slots[slot]={'macro',held}
                return true
            end}
            boot()
            if not bindingPopup or bindingPopup.which~='NEXT_INTRO_INVITATION' then SlashCmdList.QUESTTARGETS('intro') end
            panel=NS.TargetPicker.frame
            -- The secure mock dispatches its own visibility events. Mirror WoW's
            -- normal Show/Hide events for transitions initiated outside a wrapper.
            local setShown=panel.SetShown
            function panel:SetShown(shown)
                local changed=self:IsShown()~=shown
                setShown(self,shown)
                if changed and self.protected then self:GetScript(shown and 'OnShow' or 'OnHide')(self) end
            end
            function choose()
                pad('PAD1')
                intro=QuestTargetsTutorial
                assert(glyph(intro.primary,'PAD1') and glyph(intro.secondary,'PAD2') and not intro.tertiary:IsShown())
            end
            function practiceLessons(macro)
                assert(NS.app.tutorialTrial and not NS.Gamepad.input.pad)
                if macro then
                    SlashCmdList.QUESTTARGETSMASTER('prepare')
                else
                    local master=NS.UI.master
                    master.scripts.PreClick(master,'LeftButton',false)
                end
                units.target={name='Waldwolf',guid='wolf'}
                currentGUID='wolf'
                if macro then SlashCmdList.QUESTTARGETSMASTER('c '..NS.MasterMacro.ready.generation)
                else NS.UI.master.scripts.PostClick(NS.UI.master,'LeftButton',false) end
                event('PLAYER_TARGET_CHANGED')
                assert(intro.text:GetText():find('Waldwolf',1,true),intro.text:GetText())
                pad('PAD2')
            end
        """)

    def test_invite_is_addon_owned_single_icon_and_macro_is_visible(self):
        self.prepare()
        self.lua.execute("""
            assert(not StaticPopupDialogs.NEXT_INTRO_INVITATION)
            local yes=QuestTargetsTutorial.primary:GetText()
            local no=QuestTargetsTutorial.secondary:GetText()
            assert(select(2,yes:gsub('Device_PAD1',''))==1 and select(2,no:gsub('Device_PAD2',''))==1)
            choose()
            pad('PAD2')
            assert(intro.macro:IsShown() and intro.macro:GetNormalTexture():GetTexture())
            pad('PAD4')
            assert(intro.macro:IsShown())
            pad('PADBACK')
            assert(not intro.macro:IsShown())
        """)

    def test_native_hotkey_replaces_only_the_confirmed_hud_action(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD1')
            pad('PAD1')
            assert(intro.primary:IsShown() and not next(overlays))
            pad('PAD1')
            assert(NS.app.tutorialTrial and not NS.Gamepad.input.pad)
            assert(GetBindingAction('PAD1',true)=='CLICK QuestTargetsMaster:LeftButton')
            assert(GetBindingAction('PAD1',nil,9)=='GAMEPADACTIONBUTTON8')
            assert(GetBindingAction('SHIFT-SPACE')=='CLICK QuestTargetsMaster:LeftButton')
            controller=false; event('INPUT_DEVICE_INTERFACE_TRANSITION')
            assert(not next(overlays))
        """)

    def test_native_non_bar_key_with_a_temporary_gamepad_action(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            C_KeyBindings={IsBindingContextActive=function(context) return context==9 end}
            local raw=GetBindingAction
            function GetBindingAction(key,check,context)
                if key=='PADLSTICK' and check then return 'CLICK NativeStick:LeftButton' end
                return raw(key,check,context)
            end
            choose()
            pad('PAD1')
            pad('PADLSTICK')
            assert(intro.primary:IsShown() and not next(overlays))
            pad('PAD1')
            assert(NS.app.db.padMaster=='PADLSTICK')
            assert(NS.app.tutorialTrial)
            assert(overlays.PADLSTICK=='CLICK QuestTargetsMaster:LeftButton')
            assert(GetBindingAction('SHIFT-SPACE')=='CLICK QuestTargetsMaster:LeftButton')
        """)

    def test_lb_a_and_rt_a_are_separate_from_plain_a_and_each_other(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD1')
            pad('PADLSHOULDER')
            assert(not intro.primary:IsShown())
            pad('PAD1')
            assert(glyph(intro.text,'PADLSHOULDER') and glyph(intro.text,'PAD1'))
            release('PADLSHOULDER')
            pad('PAD1')
            practiceLessons(false);pad('PAD1')
            pad('PADLSHOULDER')
            pad('PAD1')
            assert(not intro.primary:IsShown() and not NS.app.tutorialPicker)
            release('PADLSHOULDER')
            pad('PADRTRIGGER')
            pad('PAD1')
            release('PADRTRIGGER')
            pad('PAD1')
            assert(NS.app.tutorialPicker and glyph(intro.text,'PADRTRIGGER'))
            assert(GetBindingAction('PAD1',true)=='GAMEPADACTIONBUTTON8')
            hud('PADRTRIGGER',true)
            assert(GetBindingAction('PAD1',true)=='CLICK QuestTargetsOpenPicker:LeftButton')
            hud('PADRTRIGGER',false)
            hud('PADLSHOULDER',true)
            assert(not overlays.PAD1, 'only the requested picker key may override the bar')
            press(QuestTargetsTutorialSkip)
            assert(intro:IsShown() and not NS.app.tutorialPicker)
            press(intro.close)
            assert(GetBindingAction('PAD1',true)=='CLICK QuestTargetsMaster:LeftButton')
            hud('PADLSHOULDER',false)
            assert(GetBindingAction('PAD1',true)=='GAMEPADACTIONBUTTON8')
        """)

    def test_lt_dpad_left_ignores_a_stale_right_trigger_in_the_binding_state(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            bindings.GAMEPADACTIONBUTTON1={'PADDLEFT'}
            pages.actionBars.leftBar.GetActionButtonByIndex=function(_,i)
                assert(i==1)
                return {GetID=function() return 409 end}
            end
            choose()
            pad('PAD2')
            IsKeyDown=function(key,physical) return key=='PADLTRIGGER' or (not physical and key=='PADRTRIGGER') end
            GamepadMode={IsRightModifierDown=function() return true end}
            pad('PADLTRIGGER')
            activeLayer='leftBar'
            pad('PADDLEFT')
            assert(slots[409] and slots[409][2]==macroIndex, intro.text:GetText())
            assert(glyph(intro.text,'PADLTRIGGER') and glyph(intro.text,'PADDLEFT'))
            assert(not glyph(intro.text,'PADRTRIGGER'))
        """)

    def test_macro_retry_keeps_only_the_trigger_still_held(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD2')
            pad('PADRTRIGGER')
            pad('PADLTRIGGER')
            activeLayer='bottomBar'
            slots[411]={'spell',12}
            slots[409]={'spell',13}
            pad('PAD1')
            assert(glyph(intro.text,'PADLTRIGGER') and glyph(intro.text,'PADRTRIGGER'))
            physical.PADRTRIGGER=nil -- native modifier went through, no Up event for the dialog
            activeLayer='leftBar'
            pad('PAD2')
            assert(glyph(intro.text,'PADLTRIGGER') and not glyph(intro.text,'PADRTRIGGER'))
            assert(slots[409][2]==13 and slots[411][2]==12 and not held)
        """)

    def test_macro_accepts_a_remapped_action_button_without_a_trigger(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            bindings.GAMEPADLEFTTARGETMODIFIER=nil
            bindings.GAMEPADACTIONBUTTON1={'PADLSHOULDER'}
            pages.actionBars.topBar.GetActionButtonByIndex=function(_,i)
                assert(i==1)
                return {GetID=function() return 409 end}
            end
            choose()
            pad('PAD2')
            pad('PADLSHOULDER')
            assert(slots[409] and slots[409][2]==macroIndex)
            assert(glyph(intro.text,'PADLSHOULDER') and not glyph(intro.text,'PADLTRIGGER'))
        """)

    def test_all_standard_layers_use_the_real_action_id_for_every_button(self):
        for layer, keys in [('topBar', ()), ('leftBar', ('PADLTRIGGER',)),
                            ('rightBar', ('PADRTRIGGER',)), ('bottomBar', ('PADRTRIGGER', 'PADLTRIGGER'))]:
            with self.subTest(layer=layer):
                self.prepare()
                self.lua.execute("""
                    nativeBar()
                    choose()
                    pad('PAD2')
                    activeLayer=...
                    local keys={'PADDLEFT','PADDUP','PADDRIGHT','PADDDOWN','PAD3','PAD4','PAD2','PAD1'}
                    pages.actionBars[activeLayer].GetActionButtonByIndex=function(_,index)
                        -- The top face buttons are permanent WoW actions.
                        local id=activeLayer=='topBar' and index>4 and 0 or 500+index
                        return {GetID=function() return id end}
                    end
                    C_GamepadUI.IsValidGamepadActionStorageSlotIndex=function(id) return id>500 and id<=508 end
                    for i,key in ipairs(keys) do bindings['GAMEPADACTIONBUTTON'..i]={key} end
                    for i,key in ipairs(keys) do
                        local chord=table.concat({...},'+',2)
                        local plan=NS.Gamepad.PlanMacro(NS.app,chord=='' and key or chord..'+'..key)
                        if activeLayer=='topBar' and i>4 then assert(not plan)
                        else assert(plan and plan.slot==500+i,key) end
                    end
                """, layer, *sorted(keys))

    def test_options_trigger_alone_waits_for_release_and_combat_cancels(self):
        self.prepare()
        self.lua.execute("""
            openBindings()
            local control=controls.hotkey
            startBind(control); inputButton(control,'PADRTRIGGER')
            assert(control.listening and not NS.UI.padConfirmation)
            inputButton(control,'PADRTRIGGER',true)
            assert(NS.UI.padConfirmation:IsShown())
            combat=true; event('PLAYER_REGEN_DISABLED')
            assert(not NS.UI.padConfirmation:IsShown() and not control.listening and not NS.app.db.padMaster)
            combat=false; event('PLAYER_REGEN_ENABLED')
            startBind(control); inputButton(control,'PADRTRIGGER'); inputButton(control,'PADRTRIGGER',true)
            inputButton(control,'PAD1')
            assert(glyph(control,'PADRTRIGGER'))
            SettingsPanel:Hide()
            hud('PADRTRIGGER',true)
            assert(overlays.PADRTRIGGER=='CLICK QuestTargetsMaster:LeftButton')
        """)

    def test_options_capture_combo_while_native_settings_own_the_buttons(self):
        self.prepare()
        self.lua.execute("""
            openBindings()
            assert(controls.hotkey.width==160 and controls.hotkey2.width==160)
            local control=controls.hotkey
            startBind(control)
            inputButton(control,'PADLTRIGGER')
            assert(control.listening, 'a held trigger is not the final key')
            inputButton(control,'PADDLEFT')
            inputButton(control,'PADLTRIGGER',true)
            assert(control.listening and not NS.app.db.padMaster)
            inputButton(control,'PAD1')
            assert(not control.listening and glyph(control,'PADLTRIGGER') and glyph(control,'PADDLEFT'))
            assert(not glyph(control,'PADRTRIGGER') and not next(overlays))
            assert(GetBindingAction('SHIFT-SPACE')=='CLICK QuestTargetsMaster:LeftButton')
            SettingsPanel:Hide()
            hud('PADLTRIGGER',true)
            assert(overlays.PADDLEFT=='CLICK QuestTargetsMaster:LeftButton')
            hud('PADLTRIGGER',false)
            assert(not overlays.PADDLEFT)
        """)

    def test_options_share_both_slots_with_intro_and_protect_other_bindings(self):
        self.prepare()
        self.lua.execute("""
            openBindings()
            NS.app.db.padMaster='PAD1'
            NS.UI.UpdateSettings(NS.app)
            assert(glyph(controls.hotkey,'PAD1'))
            local second=controls.hotkey2
            startBind(second); inputButton(second,'PAD2'); inputButton(second,'PAD1')
            assert(glyph(second,'PAD2') and glyph(controls.hotkey,'PAD1'))
            local focus=controls.focusHotkey
            startBind(focus); inputButton(focus,'PAD1'); inputButton(focus,'PAD2')
            assert(glyph(controls.hotkey,'PAD1') and not glyph(focus,'PAD1'))
            startBind(focus); inputButton(focus,'PAD1'); inputButton(focus,'PAD1')
            assert(not glyph(controls.hotkey,'PAD1') and glyph(focus,'PAD1'))
            assert(GetBindingAction('PAD1',nil,9)=='GAMEPADACTIONBUTTON8')
            SettingsPanel:Hide()
            hud('PAD1',true)
            assert(overlays.PAD1=='CLICK QuestTargetsFocused:LeftButton')
            assert(overlays.PAD2=='CLICK QuestTargetsMaster:LeftButton')
            SettingsPanel:Show()
            startBind(focus); focus:GetScript('OnKeyDown')(focus,'DELETE')
            assert(not glyph(focus,'PAD1') and glyph(second,'PAD2'))
            SettingsPanel:Hide()
            hud('PAD1',true)
            assert(not overlays.PAD1)
        """)

    def test_pending_options_bindings_close_when_switching_to_keyboard(self):
        self.prepare()
        self.lua.execute("""
            openBindings()
            NS.app.db.padMaster='PAD1'
            NS.UI.UpdateSettings(NS.app)
            local control=controls.hotkey
            startBind(control); inputButton(control,'PAD2')
            assert(NS.UI.padConfirmation:IsShown())
            controller=false
            event('INPUT_DEVICE_INTERFACE_TRANSITION')
            assert(not NS.UI.padConfirmation:IsShown() and not control.listening)
            assert(control:GetText()=='SHIFT-SPACE' and NS.app.db.padMaster=='PAD1')
            controller=true
            event('INPUT_DEVICE_INTERFACE_TRANSITION')
            assert(glyph(control,'PAD1'))
            startBind(control); inputButton(control,'PAD2'); inputButton(control,'PAD3')
            assert(not NS.app.db.padMaster and not control.listening)
            assert(GetBindingAction('SHIFT-SPACE')=='CLICK QuestTargetsMaster:LeftButton')
        """)

    def test_native_options_row_saves_gamepad_chord_and_cancels_on_release(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.globals().settingsTestInterface = 16001
        addon.QuestTargetsTests._check_native_compact_settings(self)
        picker.TargetPickerUITests.install_secure_clicks(self)
        self.lua.execute("""
            InputUtil={IsGamepadUIEnabled=function() return true end}
            Enum.BindingContext={GamepadModeInGameCore=9}
            SettingsPanel.IsShown=function() return true end
            SetOverrideBindingClick=function() end
            ClearOverrideBindings=function() end
            getmetatable(UIParent).__index.EnableGamePadButton=function(self,on) self.pad=on end
            InputIconTextureSetUtility={GetNormalActiveInputIconButtonTexture=function(key) return 'Device_'..key end}
            local initializer
            for _,item in ipairs(NS.UI.nativeButtons) do
                if item.key=='masterDefault' then initializer=item.initializer end
            end
            local row=CreateFrame('Frame',nil,UIParent)
            row.Text=row:CreateFontString()
            for name,value in pairs(QuestTargetsBindingSettingMixin) do row[name]=value end
            row:OnLoad(); row:Init(assert(initializer))
            local second=row.Buttons[2]
            assert(#row.Buttons==2 and row.Buttons[1].width==160 and second.width==160)
            local function down(key) second:GetScript('OnGamePadButtonDown')(second,key) end
            second:GetScript('OnClick')(second)
            down('PADLSHOULDER'); down('PAD1')
            second:GetScript('OnGamePadButtonUp')(second,'PADLSHOULDER')
            down('PAD1')
            assert(second:GetText():find('Device_PADLSHOULDER',1,true) and second:GetText():find('Device_PAD1',1,true))
            second:GetScript('OnClick')(second)
            down('PAD2')
            row:Release()
            assert(not NS.UI.padConfirmation:IsShown() and not second.pad)
            row:Init(initializer)
            assert(second:GetText():find('Device_PADLSHOULDER',1,true))
        """)

    def test_options_bind_all_available_actions_with_native_gamepad_context(self):
        self.prepare()
        self.lua.execute("""
            openBindings()
            C_AddOns={IsAddOnLoaded=function() return true end}
            NS.RareScanner.MarkingAvailable=function() return true end
            local cases={
                {controls.focusHotkey,'CLICK QuestTargetsFocused:LeftButton'},
                {controls.pickerHotkey,'CLICK QuestTargetsOpenPicker:LeftButton'},
                {controls.targetTrackerHotkey,'QUESTTARGETS_TOGGLE_TRACKER'},
                {controls.addCurrentMobHotkey,'QUESTTARGETS_ADD_CURRENT_TARGET'},
                {controls.itemTreeHotkey,'CLICK QuestTargetsItemTree:LeftButton'},
                {controls.restedXPHotkey,'CLICK QuestTargetsRestedXPTarget:LeftButton'},
                {controls.rareScannerHotkey,'CLICK QuestTargetsRareScannerMark:LeftButton'},
            }
            for i,case in ipairs(cases) do
                local control,key=case[1],'PAD'..i
                startBind(control)
                inputButton(control,'PADLSHOULDER')
                assert(control.listening)
                inputButton(control,key)
                inputButton(control,'PADLSHOULDER',true)
                inputButton(control,'PAD1')
                assert(glyph(control,key) and glyph(control,'PADLSHOULDER'))
            end
            SettingsPanel:Hide()
            hud('PADLSHOULDER',true)
            for i,case in ipairs(cases) do assert(overlays['PAD'..i]==case[2],case[2]) end
            hud('PADLSHOULDER',false)
            assert(not next(overlays))
        """)

    def test_slot_uses_correct_layer_and_reserved_button_does_not_write(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD2')
            pad('PAD2')
            assert(not held and glyph(intro.text,'PAD2') and intro.macro:IsShown())
            assert(not glyph(intro.text,'PADLTRIGGER') and not glyph(intro.text,'PADRTRIGGER'))
            pad('PADLTRIGGER')
            activeLayer='leftBar'
            pad('PAD1')
            assert(slots[409][2]==macroIndex and glyph(intro.text,'PADLTRIGGER'))
            assert(not intro.macro:IsShown())
        """)

    def test_shoulder_macro_shortcut_confirms_real_trigger_slot(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD2')
            pad('PADLSHOULDER')
            pad('PAD1')
            release('PADLSHOULDER')
            assert(not held and intro.macro:IsShown() and intro.primary:IsShown())
            assert(glyph(intro.text,'PADLSHOULDER') and glyph(intro.text,'PADLTRIGGER'))
            pad('PAD1')
            assert(slots[409][2]==macroIndex)
            assert(NS.app.tutorialTrial)
            hud('PADLSHOULDER',true)
            assert(overlays.PAD1=='MACRO Next!')
            hud('PADLSHOULDER',false)
            assert(not overlays.PAD1)
            slots[409]={'spell',1}
            hud('PADLSHOULDER',true)
            assert(not overlays.PAD1)
        """)

    def test_game_menu_does_not_confirm_a_pending_intro_assignment(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD2')
            pad('PADLSHOULDER')
            pad('PAD1')
            release('PADLSHOULDER')
            local prompt=intro.text:GetText()
            GameMenuFrame=CreateFrame('Frame')
            SettingsPanel=CreateFrame('Frame')
            GameMenuFrame:Hide()
            SettingsPanel:Hide()
            for _,menu in ipairs({GameMenuFrame, SettingsPanel}) do
                menu:Show()
                pad('PAD1')
                release('PAD1')
                pad('PAD2')
                release('PAD2')
                assert(not held and not next(slots) and intro.text:GetText()==prompt)
                menu:Hide()
            end
            pad('PAD1')
            assert(slots[409][2]==macroIndex)
        """)

    def test_native_shortcuts_suspend_in_menus_and_resume_after_combat(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            pad('PAD2')
            NS.app.db.padMaster='PAD1'
            NS.app.db.padPicker='PADLSHOULDER+PAD1'
            NS.Gamepad.SyncShortcuts()
            local f=NS.Gamepad.shortcuts
            assert(f.drivers.visibility=='[combat] hide; show')
            assert(overlays.PAD1=='CLICK QuestTargetsMaster:LeftButton')
            GameMenuFrame=CreateFrame('Frame')
            GameMenuFrame:Show()
            hud('PAD1',true)
            assert(not next(overlays))
            GameMenuFrame:Hide()
            SettingsPanel=CreateFrame('Frame')
            SettingsPanel:Show()
            hud('PAD1',false)
            assert(not next(overlays))
            SettingsPanel:Hide()
            hud('PADLSHOULDER',true)
            assert(overlays.PAD1=='CLICK QuestTargetsOpenPicker:LeftButton')
            combat=true; event('PLAYER_REGEN_DISABLED')
            f:GetScript('OnHide')(f)
            assert(not f.shortcuts)
            physical.PADLSHOULDER=nil
            flush()
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(overlays.PAD1=='CLICK QuestTargetsMaster:LeftButton')
            press(QuestTargetsOpenPicker)
            assert(not next(overlays) and panel.shortcuts.PAD1)
            nav('PAD2')
            assert(overlays.PAD1=='CLICK QuestTargetsMaster:LeftButton')
        """)

    def test_gamepad_shortcut_rechecks_physical_modifier_and_context(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD1')
            local raw=GetBindingAction
            local targeting=false
            function GetBindingAction(key,check,context)
                if key=='PAD1' and check and targeting then return 'CLICK NativeSelf:LeftButton' end
                return raw(key,check,context)
            end
            targeting=true
            pad('PADLSHOULDER')
            pad('PAD1')
            release('PADLSHOULDER')
            targeting=false
            pad('PAD1')
            assert(NS.app.db.padMaster=='PADLSHOULDER+PAD1')
            assert(NS.app.tutorialTrial)
            hud('PADLSHOULDER',true)
            assert(overlays.PAD1=='CLICK QuestTargetsMaster:LeftButton')
            -- The release event was swallowed by another frame.
            physical.PADLSHOULDER=nil
            updateHUD()
            assert(not overlays.PAD1)
        """)

    def test_macro_alias_revalidates_occupied_slot_cancel_and_new_page(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD2')
            local function offer()
                pad('PADLSHOULDER'); pad('PAD1'); release('PADLSHOULDER')
                assert(intro.primary:IsShown() and intro.macro:IsShown())
            end
            offer()
            pad('PAD2')
            assert(not held and not intro.primary:IsShown())
            offer()
            slots[409]={'spell',543}
            pad('PAD1')
            assert(not held and slots[409][2]==543 and not NS.app.db.padMacro)
            slots[409]=nil
            offer()
            pages.actionBars.leftBar=layer(410)
            pad('PAD1')
            assert(not held and not NS.app.db.padMacro)
        """)

    def test_native_macro_uses_active_real_slot_even_with_generic_binding_result(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            local original=GetBindingAction
            GetBindingAction=function(key,override,context)
                if key=='PAD1' and context then return 'JUMP' end
                return original(key,override,context)
            end
            choose()
            pad('PAD2')
            pad('PADLTRIGGER')
            activeLayer='leftBar'
            pad('PAD1')
            assert(slots[409] and slots[409][2]==macroIndex)
        """)

    def test_single_shoulder_tap_waits_for_release(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD1')
            pad('PADLSHOULDER')
            assert(not intro.primary:IsShown())
            release('PADLSHOULDER')
            assert(intro.primary:IsShown() and glyph(intro.text,'PADLSHOULDER'))
            pad('PAD1')
            assert(NS.app.db.padMaster=='PADLSHOULDER')
        """)

    def test_only_forever_with_controller_enabled(self):
        for interface, enabled in ((11509, True), (20506, True), (50504, True), (120107, True), (16001, False)):
            with self.subTest(interface=interface):
                self.prepare(interface, enabled)
                self.lua.execute("""
                    acceptBindingPopup()
                    assert(QuestTargetsTutorial.tertiary:IsShown() and not panel:GetAttribute('qtPad'))
                    assert(not NS.Gamepad.input or not NS.Gamepad.input.pad)
                """)

    def test_controller_binding_and_independent_picker_practice(self):
        self.prepare()
        self.lua.execute("""
            choose()
            pad('PAD1')
            pad('PAD4')
            assert(not select(2,GetBindingKey('CLICK QuestTargetsMaster:LeftButton')))
            pad('PAD1')
            local first,second=GetBindingKey('CLICK QuestTargetsMaster:LeftButton')
            assert(first=='SHIFT-SPACE' and second=='PAD4')
            practiceLessons(false);pad('PAD1')
            pad('PAD4')
            assert(GetBindingAction('PAD4')=='CLICK QuestTargetsMaster:LeftButton')
            pad('PADLSHOULDER');pad('PAD1')
            assert(GetBindingAction('PADLSHOULDER')=='CLICK QuestTargetsOpenPicker:LeftButton')
            assert(glyph(intro.text,'PADLSHOULDER') and not NS.Gamepad.input.pad)
            press(QuestTargetsOpenPicker)
            assert(panel.point[1]=='CENTER' and panel.point[3]=='CENTER')
            assert(panel.rows[1].padFocus:IsShown() and glyph(panel.padHint,'PAD1'))
            nav('PADDDOWN')
            assert(panel.rows[2].padFocus:IsShown() and not panel.rows[1].padFocus:IsShown())
            UnitIsUnit=function() return true end
            nav('PAD1')
            assert(not panel:IsShown() and intro.text:GetText()==NS.L('tutorialCaught'))
            pad('PAD1')
            pad('PAD2');pad('PAD1')
            assert(glyph(intro.text,'PAD4') and not NS.Gamepad.input.pad)
            press(NS.UI.master)
            assert(QuestTargetsTutorialFinish.shortcuts.PAD1=='QuestTargetsTutorialFinish')
            press(QuestTargetsTutorialFinish)
            assert(intro:IsShown())
            pad('PAD2');pad('PAD4');pad('PAD1')
            assert(not intro:IsShown() and not NS.Gamepad.input.pad)
        """)

    def test_native_menu_pauses_capture_and_revalidates_held_choices(self):
        self.prepare()
        self.lua.execute("""
            nativeBar(); choose(); pad('PAD1');pad('PAD1')
            local watcher=intro.menuWatch
            assert(glyph(intro.primary,'PAD1'))
            GameMenuFrame=CreateFrame('Frame')
            GameMenuFrame:Show()
            watcher.scripts.OnUpdate(watcher,0.1)
            assert(not intro:IsShown() and not NS.Gamepad.input.pad and not NS.app.db.padMaster)
            GameMenuFrame:Hide()
            watcher.scripts.OnUpdate(watcher,0.1)
            assert(intro:IsShown() and not intro.primary:IsShown() and NS.Gamepad.input.pad)
            pad('PAD1');pad('PAD1')
            practiceLessons(false);pad('PAD2');pad('PAD1')
            assert(NS.app.tutorialMarkMacro)
            GameMenuFrame:Show()
            watcher.scripts.OnUpdate(watcher,0.1)
            assert(not NS.app.tutorialMarkMacro and not NS.Gamepad.input.pad)
            GameMenuFrame:Hide()
            watcher.scripts.OnUpdate(watcher,0.1)
            assert(intro:IsShown() and intro.text:GetText()==NS.L('tutorialMarkChoiceOnly'))
            pad('PAD1')
            UnitIsUnit=function() return true end
            press(NS.UI.master)
            assert(QuestTargetsTutorialFinish.shortcuts.PAD1)
            GameMenuFrame:Show()
            watcher.scripts.OnUpdate(watcher,0.1)
            assert(not QuestTargetsTutorialFinish.shortcuts and not QuestTargetsTutorialFinish:IsShown())
            GameMenuFrame:Hide()
            watcher.scripts.OnUpdate(watcher,0.1)
            assert(QuestTargetsTutorialFinish.shortcuts.PAD1)
            press(QuestTargetsTutorialFinish)
            intro.close.scripts.OnClick()
            assert(not watcher.scripts.OnUpdate)
        """)

    def test_controller_replay_checks_macro_layer_and_slot_before_reuse(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose(); pad('PAD2');pad('PADLTRIGGER');activeLayer='leftBar';pad('PAD1')
            physical.PADLTRIGGER=nil;activeLayer='topBar'
            practiceLessons(true);pad('PAD4');pad('PAD1')
            SlashCmdList.QUESTTARGETS('intro')
            assert(glyph(intro.text,'PADLTRIGGER') and glyph(intro.text,'PAD1'))
            intro.close.scripts.OnClick()
            pages.actionBars.leftBar=layer(410)
            SlashCmdList.QUESTTARGETS('intro')
            assert(not glyph(intro.text,'PADLTRIGGER') and not intro.secondary:IsShown())
        """)

    def test_second_pad_slot_survives_replay_and_combat_in_the_right_order(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            NS.app.db.padMaster='PAD3'
            choose();pad('PAD1');pad('PAD1')
            assert(not glyph(intro.text,'PAD3'))
            pad('PAD1')
            assert(NS.app.db.padMaster=='PAD3' and NS.app.db.padMaster2=='PAD1')
            combat=true;event('PLAYER_REGEN_DISABLED')
            combat=false;event('PLAYER_REGEN_ENABLED')
            assert(glyph(intro.text,'PAD1') and NS.app.tutorialTrial)
            practiceLessons(false);pad('PAD4');pad('PAD1')
            SlashCmdList.QUESTTARGETS('intro')
            assert(glyph(intro.text,'PAD1') and not glyph(intro.text,'PAD3'))
        """)

    def test_all_controller_languages_fit_main_flow_and_relinquish_input(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            pad('PAD2')
            for _,code in ipairs(NS.LANGUAGES) do
                NS.app.db.language=code
                UIParent:SetSize(680,390)
                SlashCmdList.QUESTTARGETS('intro')
                intro=QuestTargetsTutorial
                if intro.secondary:IsShown() then pad('PAD2') else pad('PAD1') end
                pad('PAD1');pad('PADLSHOULDER');pad('PAD1')
                assert(glyph(intro.text,'PADLSHOULDER') and glyph(intro.text,'PAD1'))
                assert(intro:GetHeight()*intro:GetScale()<390 and intro:GetWidth()*intro:GetScale()<680)
                pad('PAD1')
                assert(not NS.Gamepad.input.pad and NS.app.tutorialTrial)
                practiceLessons(false)
                pad('PAD4'); pad('PAD1')
                assert(not intro:IsShown() and not NS.Gamepad.input.pad and not intro.menuWatch.scripts.OnUpdate)
                units.target=nil;currentGUID=nil
            end
        """)

    def test_macro_confirmation_allows_trigger_release_but_requires_the_same_slot(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            NS.app.db.padPicker='PADLTRIGGER+PAD1'
            choose();pad('PAD2');pad('PADLTRIGGER');activeLayer='leftBar';pad('PAD1')
            assert(not held and intro.text:GetText():find(NS.L('introReplace'),1,true))
            release('PADLTRIGGER');activeLayer='topBar';pad('PAD1')
            assert(held and slots[409][2]==macroIndex and not NS.app.db.padPicker)
            practiceLessons(true);pad('PAD2');pad('PAD1')
            assert(NS.app.tutorialMarkMacro)
            UnitIsUnit=function() return true end
            local regular=NS.UI.PrepareMaster(NS.app)
            assert(not (regular or ''):find('/target [nocombat] player',1,true))
            assert(NS.app.tutorialMarkMacro)
        """)

    def test_controller_rehearsal_preserves_shortcuts_and_checks_changed_confirmations(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            NS.app.db.padMaster='PAD3'
            NS.app.db.padMaster2='PAD4'
            choose();pad('PAD1');pad('PAD1')
            assert(glyph(intro.text,'PAD3') and glyph(intro.text,'PAD1'))
            pad('PAD2');pad('PADBACK');pad('PAD2')
            NS.app.db.padPicker='PADLTRIGGER+PAD1'
            pad('PADLTRIGGER');activeLayer='leftBar';pad('PAD1')
            assert(not held and intro.text:GetText():find(NS.L('introReplace'),1,true))
            NS.app.db.padMaster='PADLTRIGGER+PAD1'
            pad('PAD1')
            assert(not held and not next(slots) and NS.app.db.padPicker=='PADLTRIGGER+PAD1')
        """)

    def test_macro_only_targets_verified_empty_active_slot(self):
        self.prepare()
        self.lua.execute("""
            choose()
            pad('PAD2')
            pad('PAD4')
            assert(not next(slots))
            slots[409]={'spell',88}
            pad('PAD3')
            assert(slots[409][1]=='spell' and not held)
            slots[409],cursor=nil,'item'
            pad('PAD3')
            assert(not held)
            cursor,possess=nil,true
            pad('PAD3')
            assert(not held)
            possess=false
            pad('PAD3')
            assert(slots[409][2]==macroIndex and GetBindingAction('PAD3')=='GAMEPADACTIONBUTTON4')
            assert(glyph(intro.text,'PAD3') and not intro.pointer:IsShown())
            assert(NS.app.tutorialTrial and not NS.Gamepad.input.pad)
            assert(glyph(intro.text,'PAD3') and not NS.app.tutorialPicker)
        """)

    def test_conflict_cancel_revalidation_and_combat(self):
        self.prepare()
        self.lua.execute("""
            bindings.JUMP={'PAD4'}
            choose()
            pad('PAD1')
            pad('PAD4')
            assert(GetBindingAction('PAD4')=='JUMP')
            pad('PAD2')
            pad('PAD4')
            bindings.JUMP=nil
            bindings.INTERACT={'PAD4'}
            pad('PAD1')
            assert(GetBindingAction('PAD4')=='INTERACT')
            combat=true; event('PLAYER_REGEN_DISABLED')
            assert(not NS.Gamepad.input.pad)
            combat=false; event('PLAYER_REGEN_ENABLED')
            pad('PAD4')
            pad('PAD1')
            assert(GetBindingAction('PAD4')=='CLICK QuestTargetsMaster:LeftButton')
        """)

    def test_picker_navigation_pages_and_prepared_combat_rows(self):
        self.prepare()
        self.lua.execute("""
            pad('PAD2')
            for i=1,10 do NS.app.db.myTargets[i]='Wolf '..i end
            press(QuestTargetsOpenPicker)
            nav('PADDRIGHT')
            for i=1,8 do nav('PADDDOWN') end
            assert(panel.personal and panel.page==2 and panel.rows[1].padFocus:IsShown())
            nav('PADDUP')
            assert(panel.page==1 and panel.rows[8].padFocus:IsShown())
            combat=true; event('PLAYER_REGEN_DISABLED')
            nav('PADDUP')
            assert(panel.shortcuts.PAD1=='QuestTargetsPickerRow7')
            nav('PAD1')
            nav('PAD2')
            assert(not panel:IsShown() and not panel.shortcuts)
            combat=false; event('PLAYER_REGEN_ENABLED')
            controller=false
            event('INPUT_DEVICE_INTERFACE_TRANSITION')
            press(QuestTargetsOpenPicker)
            assert(not panel.shortcuts.PAD1 and not panel.padHint:IsShown() and panel.point[1]~='CENTER')
        """)

    def test_lt_left_macro_practice_releases_the_bar_and_restores_only_assigned_shortcuts(self):
        for feedback in ("PAD2", "PAD1"):
            with self.subTest(feedback=feedback):
                self.prepare()
                self.lua.execute("""
                    nativeBar()
                    C_Ping={SendMacroPing=function() end}
                    bindings.GAMEPADACTIONBUTTON1={'PADDLEFT'}
                    pages.actionBars.leftBar.GetActionButtonByIndex=function(_,i)
                        assert(i==1)
                        return {GetID=function() return 409 end}
                    end
                    NS.app.db.padMaster='PADLTRIGGER+PADDUP'
                    NS.app.db.padPicker='PADLTRIGGER+PADDRIGHT'
                    choose()
                    pad('PAD2')
                    assert(pad('PADLTRIGGER'), 'let WoW select the left bar')
                    activeLayer='leftBar'
                    pad('PADDLEFT')
                    assert(slots[409][2]==macroIndex)
                    physical.PADLTRIGGER=nil
                    activeLayer='topBar'
                    practiceLessons(true);pad('PAD2')
                    local choice=...
                    pad(choice)
                    local input=NS.Gamepad.input
                    assert(not input.pad and not input:IsShown() and not input:GetScript('OnGamePadButtonDown'))
                    assert(not input:GetScript('OnGamePadButtonUp'))
                    hud('PADLTRIGGER',true)
                    activeLayer='leftBar'
                    assert(overlays.PADBACK=='CLICK QuestTargetsTutorialSkip:LeftButton')
                    assert(not overlays.PADDUP and not overlays.PADDRIGHT and not overlays.PADLTRIGGER)
                    assert(GetBindingAction('PADDLEFT',true)=='GAMEPADACTIONBUTTON1')
                    local slot=pages:GetActiveBar():GetActionButtonByIndex(1):GetID()
                    assert(slots[slot][1]=='macro' and slots[slot][2]==macroIndex)
                    -- Simulate WoW dispatching the unmodified action button.
                    UnitIsUnit=function(a,b) return a=='target' and b=='player' end
                    SlashCmdList.QUESTTARGETSMASTER('prepare')
                    assert(macroBody:find('/target [nocombat] player',1,true))
                    assert(macroBody:find(choice=='PAD2' and '/ping ' or '/tm ',1,true))
                    SlashCmdList.QUESTTARGETSMASTER('c '..NS.MasterMacro.ready.generation)
                    assert(not NS.app.tutorialMarkMacro and not next(overlays))
                    physical.PADLTRIGGER=nil
                    if choice=='PAD1' then press(QuestTargetsTutorialFinish) end
                    assert(intro:IsShown())
                    pad('PAD1'); pad('PAD4'); pad('PAD1')
                    flush()
                    assert(not intro:IsShown() and not input.pad)
                    updateHUD()
                    assert(not next(overlays))
                    hud('PADLTRIGGER',true)
                    assert(not overlays.PADDLEFT and not overlays.PADBACK)
                    assert(overlays.PADDUP=='CLICK QuestTargetsMaster:LeftButton')
                    assert(overlays.PADDRIGHT=='CLICK QuestTargetsOpenPicker:LeftButton')
                    physical.PADLTRIGGER=nil
                    updateHUD()
                    assert(not next(overlays), 'release without any new input must restore the whole bar')
                """, feedback)

    def test_practice_skip_and_exit_leave_no_controller_capture_or_idle_polling(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            choose()
            pad('PAD2')
            pad('PADLTRIGGER')
            activeLayer='leftBar'
            pad('PAD1')
            physical.PADLTRIGGER=nil
            assert(NS.app.tutorialTrial)
            assert(not NS.Gamepad.input.pad and overlays.PADBACK)
            combat=true; event('PLAYER_REGEN_DISABLED')
            local f=NS.Gamepad.shortcuts
            f:GetScript('OnHide')(f)
            assert(not f.shortcuts and not intro:IsShown())
            updateHUD()
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(intro:IsShown() and not NS.Gamepad.input.pad and overlays.PADBACK)
            GameMenuFrame=CreateFrame('Frame')
            GameMenuFrame:Show()
            updateHUD()
            assert(not next(overlays))
            GameMenuFrame:Hide()
            updateHUD()
            assert(overlays.PADBACK)
            press(QuestTargetsTutorialSkip)
            assert(intro:IsShown() and not NS.app.tutorialTrial)
            pad('PAD3')
            assert(not intro:IsShown() and not NS.Gamepad.input.pad)
            assert(not next(overlays) and not NS.Gamepad.shortcuts:GetScript('OnUpdate'))
        """)

    def test_remapped_back_action_is_not_overridden_by_skip(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            bindings.GAMEPADACTIONBUTTON8={'PADBACK'}
            choose()
            pad('PAD2')
            pad('PADLTRIGGER')
            activeLayer='leftBar'
            pad('PADBACK')
            assert(slots[409][2]==macroIndex)
            assert(NS.app.tutorialTrial)
            assert(not NS.Gamepad.input.pad and not next(overlays))
            assert(not glyph(intro.secondary,'PADBACK') and glyph(intro.text,'PADBACK'))
            assert(GetBindingAction('PADBACK',true)=='GAMEPADACTIONBUTTON8')
            press(intro.close)
            assert(not intro:IsShown() and not next(overlays))
        """)

    def test_plain_trigger_shortcut_does_not_leak_plain_buttons_to_its_layer(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            pad('PAD2')
            NS.app.db.padMaster='PADLTRIGGER'
            NS.app.db.padPicker='PAD1'
            NS.Gamepad.SyncShortcuts()
            assert(overlays.PAD1=='CLICK QuestTargetsOpenPicker:LeftButton')
            hud('PADLTRIGGER',true)
            assert(overlays.PADLTRIGGER=='CLICK QuestTargetsMaster:LeftButton')
            assert(not overlays.PAD1)
            hud('PADLTRIGGER',false)
            assert(overlays.PAD1=='CLICK QuestTargetsOpenPicker:LeftButton')
        """)

    def test_shortcut_polling_ignores_binding_state_and_never_churns_or_traps_the_menu(self):
        self.prepare()
        self.lua.execute("""
            nativeBar()
            pad('PAD2')
            NS.app.db.padMaster='PADLTRIGGER+PADDUP'
            NS.app.db.padPicker='PADLTRIGGER+PADRTRIGGER+PADDUP'
            local clear,writes=ClearOverrideBindings,0
            function ClearOverrideBindings(owner) writes=writes+1; clear(owner) end
            NS.Gamepad.SyncShortcuts()
            hud('PADLTRIGGER',true)
            assert(overlays.PADDUP=='CLICK QuestTargetsMaster:LeftButton')
            local before=writes
            for i=1,60 do updateHUD() end
            assert(writes==before)
            hud('PADRTRIGGER',true)
            assert(overlays.PADDUP=='CLICK QuestTargetsOpenPicker:LeftButton')
            physical.PADRTRIGGER=nil
            updateHUD()
            assert(overlays.PADDUP=='CLICK QuestTargetsMaster:LeftButton')
            local core=false
            GamepadSharedUtility={InputBindingManager={IsOnlyCoreBindingSetActive=function() return core end}}
            updateHUD()
            assert(not next(overlays))
            physical.PADLTRIGGER=nil
            core=true
            updateHUD()
            assert(not next(overlays))
            hud('PADLTRIGGER',true)
            controller=false; event('INPUT_DEVICE_INTERFACE_TRANSITION')
            assert(not next(overlays) and not NS.Gamepad.shortcuts:GetScript('OnUpdate'))
        """)

    def test_native_layer_and_live_macro_finish_marking_without_picker(self):
        self.prepare()
        self.lua.execute("""
            bindings.GAMEPADLEFTMOD={'PADLTRIGGER'}
            GamepadMode={IsLeftModifierDown=function() return true end}
            choose()
            pad('PAD2')
            pad('PADLTRIGGER')
            assert(not held)
            pad('PAD3')
            assert(glyph(intro.text,'PADLTRIGGER') and glyph(intro.text,'PAD3'))
            practiceLessons(true);pad('PAD2')
            pad('PAD1')
            assert(NS.app.tutorialMarkMacro and not NS.app.tutorialPicker)
            UnitIsUnit=function() return true end
            SlashCmdList.QUESTTARGETSMASTER('prepare')
            assert(macroBody:find(NS.app.tutorialMarkMacro,1,true))
            SlashCmdList.QUESTTARGETSMASTER('c '..NS.MasterMacro.ready.generation)
            assert(QuestTargetsTutorialFinish:IsShown() and not NS.app.tutorialMarkMacro)
            press(QuestTargetsTutorialFinish)
            pad('PAD2'); pad('PAD4'); pad('PAD1')
            flush()
            assert(not intro:IsShown() and not macroBody:find('/target [nocombat] player',1,true))
        """)

    def test_native_bar_does_not_replace_unreadable_or_hidden_actions(self):
        self.prepare()
        self.lua.execute("""
            choose()
            pad('PAD2')
            C_ActionBar={HasAction=function() return true end}
            pad('PAD3')
            assert(not held)
            C_ActionBar.HasAction=function() return false end
            local old=GetBindingKey
            GetBindingKey=function(key, ...)
                if key=='GAMEPADACTIONBUTTON4' then return end
                return old(key,...)
            end
            Enum={BindingContext={GamepadModeInGameCore=9}}
            local action=GetBindingAction
            GetBindingAction=function(key,overrides,context)
                if key=='PAD3' then return context==9 and 'GAMEPADACTIONBUTTON4' or '' end
                return action(key,overrides)
            end
            pad('PAD3')
            assert(slots[409][2]==macroIndex)
            practiceLessons(true);pad('PAD1')
            pad('PAD3')
            assert(GetBindingAction('PAD3',nil,9)=='GAMEPADACTIONBUTTON4')
            pad('PAD4');pad('PAD1')
            assert(GetBindingAction('PAD4')=='CLICK QuestTargetsOpenPicker:LeftButton')
        """)

    def test_invite_combat_resume_and_style_changes_clear_capture(self):
        self.prepare()
        self.lua.execute("""
            combat=true; event('PLAYER_REGEN_DISABLED')
            assert(not NS.Gamepad.input.pad)
            combat=false; event('PLAYER_REGEN_ENABLED')
            choose()
            pad('PAD1')
            controller=false; event('INPUT_DEVICE_INTERFACE_TRANSITION')
            assert(not NS.Gamepad.input.pad and intro.tertiary:IsShown())
            controller=true; event('INPUT_DEVICE_INTERFACE_TRANSITION')
            assert(NS.Gamepad.input.pad and intro.tertiary:IsShown())
            pad('PADBACK')
            assert(not intro:IsShown() and not NS.Gamepad.input.pad)
            press(QuestTargetsOpenPicker)
            assert(panel.shortcuts.PAD1 and panel.padHint:IsShown())
            controller=false; event('INPUT_DEVICE_INTERFACE_TRANSITION')
            assert(not panel.shortcuts.PAD1 and not panel.padHint:IsShown())
        """)

    def test_quest_expansion_and_device_icon_fallback(self):
        self.prepare()
        self.lua.execute("""
            pad('PAD2')
            press(QuestTargetsOpenPicker)
            local entry=panel.rows[1].entry
            assert(entry and entry.questID)
            nav('PAD3')
            assert(panel.rows[2].entry.name and panel.rows[1].padFocus:IsShown())
            nav('PAD3')
            assert(not panel.rows[2].entry or not panel.rows[2].entry.name)
            InputIconTextureSetUtility.GetNormalActiveInputIconButtonTexture=function() error('device absent') end
            KEY_PAD1='native fallback'
            event('GAME_PAD_ACTIVE_CHANGED')
            assert(panel.padHint:GetText():find('native fallback',1,true))
            nav('PAD2')
            assert(not panel:IsShown() and not panel.shortcuts)
        """)

    def test_masked_gamepad_assignment_rolls_back_before_save(self):
        self.prepare()
        self.lua.execute("""
            choose()
            pad('PAD1')
            local original=GetBindingAction
            local saves=0
            SaveBindings=function() saves=saves+1; return true end
            GetBindingAction=function(key,active)
                local command=original(key)
                if key=='PAD4' and active and command~='' then return 'OVERRIDE' end
                return command
            end
            pad('PAD4');pad('PAD1')
            assert(GetBindingAction('PAD4')=='' and saves==0)
            assert(GetBindingAction('SHIFT-SPACE')=='CLICK QuestTargetsMaster:LeftButton')
            pad('PAD5');pad('PAD1')
            assert(GetBindingAction('PAD5')=='CLICK QuestTargetsMaster:LeftButton' and saves==1)
        """)

    def test_disabled_native_style_and_fallback_for_clients_without_input_util(self):
        self.prepare()
        self.lua.execute("""
            InputUtil=nil
            Enum={InputDeviceInterfaceType={Gamepad=7}}
            C_InputInterfaceStyle={GetCurrentStyle=function() return 7 end}
            assert(NS.Gamepad.Enabled())
            C_InputInterfaceStyle.GetCurrentStyle=function() return 2 end
            assert(not NS.Gamepad.Enabled())
            C_InputInterfaceStyle=nil
            assert(NS.Gamepad.Enabled())
            assert(NS.Gamepad.Icon('NUMPAD0')=='NUMPAD0')
        """)

    def test_gamepad_combat_open_and_release_outside_intro(self):
        self.prepare()
        self.lua.execute("""
            pad('PAD2')
            NS.app.db.myTargets={'Wolf','Scorpion'}
            panel.preferPersonal=true
            NS.TargetPicker.RefreshTutorial(NS.app)
            combat=true; event('PLAYER_REGEN_DISABLED')
            press(QuestTargetsOpenPicker)
            assert(panel.point[1]=='CENTER' and panel.rows[1].padFocus:IsShown())
            nav('PADDDOWN')
            assert(panel.rows[2].padFocus:IsShown() and panel.shortcuts.PAD1=='QuestTargetsPickerRow2')
            nav('PAD2')
            assert(not panel.shortcuts)
            press(QuestTargetsOpenPicker)
            assert(panel.rows[panel:GetAttribute('qtPadRow')].padFocus:IsShown())
            nav('PAD2')
        """)
