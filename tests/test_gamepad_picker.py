"""Dispatch saved bindings through the mock secure clicks, without emulating WoW taint."""
import unittest

import test_quest_targets as addon
import test_quest_targets_master_macro as master
import test_target_picker_ui as picker


class GamepadPickerTests(unittest.TestCase):
    def prepare(self, interface=16001):
        addon.QuestTargetsTests.setUp(self)
        master.MasterMacroTests.mock_macros(self, interface)
        picker.TargetPickerUITests.install_secure_clicks(self)
        self.lua.execute("""
            local base=GetBindingAction
            overrides={}
            GetBindingAction=function(key,check)
                if check and overrides[key] then return overrides[key] end
                return base(key)
            end
            function bind(control,key)
                control.EnableGamePadButton=function(self,on) self.pad=on end
                control:GetScript('OnClick')(control,'LeftButton')
                assert(control.pad)
                local handler=key:find('PAD',1,true)==1 and 'OnGamePadButtonDown' or 'OnKeyDown'
                control:GetScript(handler)(control,key)
                assert(not control.pad and not control:GetScript('OnGamePadButtonDown'))
            end
            function fire(key)
                local name=GetBindingAction(key,true):match('^CLICK (%w+):LeftButton$')
                if not name then return end
                local button=assert(_G[name])
                assert(button.clicks[1]=='AnyUp' or button.clicks[1]=='LeftButtonUp')
                press(button)
                return button
            end
            local wrap=SecureHandlerWrapScript
            defaultActions=0
            SecureHandlerWrapScript=function(frame,script,...)
                if frame==QuestTargetsOpenPicker and script=='OnClick' then
                    frame.scripts.OnClick=function() defaultActions=defaultActions+1 end
                end
                return wrap(frame,script,...)
            end
            boot()
            NS.UI.Settings(NS.app)
            controls=NS.UI.settings
            panel=NS.TargetPicker.frame
        """)

    def test_native_and_emulated_bindings_open_select_and_recover(self):
        for interface in (11509, 20506, 50504, 16001, 120107):
            with self.subTest(interface=interface):
                self.prepare(interface)
                self.lua.execute("""
                    bind(controls.hotkey,'NUMPAD0')
                    bind(controls.hotkey2,'PADDLEFT')
                    bind(controls.pickerHotkey,'NUMPAD1')
                    bind(controls.pickerHotkey2,'PADDUP')
                    for phase=1,3 do
                        combat=phase==2
                        if phase>1 then event(combat and 'PLAYER_REGEN_DISABLED' or 'PLAYER_REGEN_ENABLED') end
                        for _,key in ipairs({'NUMPAD0','PADDLEFT'}) do
                            units.target=nil
                            assert(fire(key)==QuestTargetsMaster)
                            assert(not panel:IsShown())
                            assert(QuestTargetsMaster:GetAttribute('macrotext1'):find('Waldwolf',1,true))
                        end
                        for _,key in ipairs({'NUMPAD1','PADDUP'}) do
                            units.target=nil
                            assert(fire(key)==QuestTargetsOpenPicker and panel:IsShown())
                            local row=panel.rows[1]
                            assert(row:GetAttribute('macrotext1'):find('Waldwolf',1,true))
                            units.target={name='Waldwolf',guid='wolf'}
                            press(row)
                            if combat then
                                assert(panel:IsShown())
                                press(QuestTargetsClosePicker)
                            end
                            assert(not panel:IsShown())
                        end
                    end
                    assert(defaultActions==0,'picker launch fell through to a second action handler')
                """)

    def test_masked_pad_is_reported_without_replacing_the_override(self):
        self.prepare()
        self.lua.execute("""
            overrides.PADDUP='GAMEPADACTIONBUTTON2'
            local before=#messages
            bind(controls.pickerHotkey,'PADDUP')
            assert(GetBindingAction('PADDUP')=='CLICK QuestTargetsOpenPicker:LeftButton')
            assert(#messages>before and messages[#messages]:find('PADDUP',1,true),'silent override')
            assert(not fire('PADDUP') and not panel:IsShown())
            SlashCmdList.QUESTTARGETS('debug')
            local text=table.concat(messages,'|',before+2)
            assert(text:find('GAMEPADACTIONBUTTON2',1,true) and text:find('QuestTargetsOpenPicker',1,true))
            overrides.PADDUP=nil
            assert(fire('PADDUP')==QuestTargetsOpenPicker and panel:IsShown())
            GetServerTime=function() return 1800000000 end
            GetBuildInfo=function() return '1.60.1','71346','',16001 end
            event('ADDON_ACTION_BLOCKED','QuestTargets','TestAction()')
            local first=#messages+1
            SlashCmdList.QUESTTARGETS('debug')
            text=table.concat(messages,'|',first)
            assert(text:find('ADDON_ACTION_BLOCKED',1,true) and text:find('QuestTargets',1,true))
            assert(text:find('TestAction()',1,true) and text:find('PreClick=1',1,true))
            assert(not NS.Diagnostics.FeedbackSnapshot(NS.app):find('PADDUP',1,true))
        """)

    def test_unapplied_pad_binding_restores_the_original_keys(self):
        self.prepare()
        self.lua.execute("""
            bind(controls.hotkey,'NUMPAD0')
            local set=SetBindingClick
            SetBindingClick=function(key,...)
                if key=='PADDDOWN' then return true end
                return set(key,...)
            end
            bind(controls.hotkey,'PADDDOWN')
            assert(fire('NUMPAD0')==QuestTargetsMaster,'working key lost')
            assert(messages[#messages]:find('PADDDOWN',1,true))
        """)

    def test_gamepad_uses_blizzard_modifier_order_when_available(self):
        self.prepare()
        self.lua.execute("""
            ctrlDown,altDown=true,true
            CreateKeyChordStringUsingMetaKeyState=function(key) return 'ALT-CTRL-'..key end
            bind(controls.hotkey,'PADDRIGHT')
            assert(fire('ALT-CTRL-PADDRIGHT')==QuestTargetsMaster)
        """)

    def test_picker_bar_command_is_separate_from_owned_master_macro(self):
        self.prepare()
        self.lua.execute("""
            local slot,body=macroIndex,macroBody
            assert(slot==121 and body:find('Waldwolf',1,true))
            SlashCmdList.QUESTTARGETS('picker')
            assert(panel:IsShown() and panel.rows[1]:GetAttribute('macrotext1'):find('Waldwolf',1,true))
            SlashCmdList.QUESTTARGETS('picker')
            assert(not panel:IsShown())
            combat=true; event('PLAYER_REGEN_DISABLED')
            SlashCmdList.QUESTTARGETS('picker')
            assert(not panel:IsShown() and messages[#messages]:find(NS.L('commandCombat'),1,true))
            combat=false; event('PLAYER_REGEN_ENABLED')
            SlashCmdList.QUESTTARGETS('picker')
            assert(panel:IsShown() and macroIndex==slot and macroBody==body)
        """)

    def test_blizzard_slot_and_its_arrow_are_separate_actions(self):
        self.prepare()
        self.lua.execute("""
            local app=NS.app
            app.db.showPickerMacroArrow=true
            ActionButton12.GetPagedID=function() return 12 end
            GetActionInfo=function(slot) if slot==12 then return 'macro',macroIndex end end
            NS.PickerLaunchers.Sync(app)
            local arrow=assert(NS.PickerLaunchers.TutorialArrow(app,'macro'))
            assert(arrow.parent==ActionButton12 and arrow.drivers.visibility=='[combat] hide')
            for phase=1,3 do
                combat=phase==2
                if phase>1 then
                    event(combat and 'PLAYER_REGEN_DISABLED' or 'PLAYER_REGEN_ENABLED')
                    flush()
                end
                local kind,index=GetActionInfo(ActionButton12:GetPagedID())
                assert(kind=='macro' and index==NS.MasterMacro.OwnedIndex(app))
                local body=GetMacroBody(index)
                assert(body:find('/targetexact',1,true) and body:find('Waldwolf',1,true))
                assert(not body:find('/qt picker',1,true))
                press(arrow)
                if combat then
                    assert(not panel:IsShown(),'arrow opened before combat visibility driver ran')
                    arrow.shown=false
                else
                    assert(arrow:IsShown() and panel:IsShown())
                    assert(panel.rows[1]:GetAttribute('macrotext1'):find('Waldwolf',1,true))
                    press(QuestTargetsClosePicker)
                end
            end
        """)
