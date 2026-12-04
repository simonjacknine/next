import unittest
import xml.etree.ElementTree as ET
import test_quest_targets as addon


class NativeBindingsTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_native_bindings_are_registered_and_packaged(self):
        actions = ET.parse(addon.ROOT / 'QuestTargets/Bindings.xml').getroot().findall('Binding')
        self.assertEqual([item.attrib['name'] for item in actions],
                         ['CLICK QuestTargetsMaster:LeftButton', 'CLICK QuestTargetsFocused:LeftButton',
                          'CLICK QuestTargetsItemTree:LeftButton', 'CLICK QuestTargetsRareScannerMark:LeftButton',
                          'CLICK QuestTargetsRestedXPTarget:LeftButton',
                          'CLICK QuestTargetsOpenPicker:LeftButton',
                          'QUESTTARGETS_TOGGLE_TRACKER', 'QUESTTARGETS_ADD_CURRENT_TARGET'])
        self.assertEqual(actions[-2].text.strip(), 'QuestTargets_ToggleTargetTracker();')
        self.assertEqual(actions[-1].text.strip(), 'QuestTargets_AddCurrentTarget();')
        self.assertTrue(all(item.attrib['category'] == 'Next' for item in actions))
        self.assertIn('Bindings.xml', (addon.ROOT/'tools/package_quest_targets.ps1').read_text())
        self.lua.execute('''boot()
            assert(BINDING_HEADER_QUESTTARGETS=='Next')
            assert(_G['BINDING_NAME_CLICK QuestTargetsOpenPicker:LeftButton']==NS.L('pickerBinding'))
            assert(_G['BINDING_NAME_CLICK QuestTargetsMaster:LeftButton']==NS.L('masterDefault'))
            assert(_G['BINDING_NAME_CLICK QuestTargetsFocused:LeftButton']==NS.L('focusHotkey'))
            assert(_G['BINDING_NAME_CLICK QuestTargetsRareScannerMark:LeftButton']==NS.L('rareScannerBinding'))
            assert(_G['BINDING_NAME_CLICK QuestTargetsRestedXPTarget:LeftButton']==NS.L('restedXPBinding'))
            assert(BINDING_NAME_QUESTTARGETS_TOGGLE_TRACKER==NS.L('targetTrackerBinding'))
            assert(BINDING_NAME_QUESTTARGETS_ADD_CURRENT_TARGET==NS.L('myTargetsAddCurrent'))
        ''')

    def test_native_assign_clear_and_reload_do_not_restore_stale_focus_keys(self):
        for interface in (11509, 20506, 50504, 16001, 120105):
            with self.subTest(interface=interface):
                self.setUp()
                self.lua.execute('''
                    GetBuildInfo=function() return '', '', '', ... end
                '''.replace('...', str(interface)))
                self.lua.execute('''
                    QuestTargetsDB={focusHotkeyKey='H'}; boot()
                    SetBindingClick('G','QuestTargetsFocused','LeftButton')
                    SetBinding('H')
                    event('UPDATE_BINDINGS'); NS.app:Refresh()
                    assert(GetBindingKey('CLICK QuestTargetsFocused:LeftButton')=='G')
                    assert(NS.app.db.focusHotkeyKey=='G')
                    SetBinding('G'); event('UPDATE_BINDINGS'); NS.app:Refresh()
                    assert(not NS.app.db.focusHotkeyKey)
                    NS.app.db.focusHotkeyKey='STALE'
                    NS.app.focusBindingsInitialized=nil
                    NS.UI.SyncFocusBinding(NS.app)
                    assert(not GetBindingKey('CLICK QuestTargetsFocused:LeftButton'))
                ''')

    def test_native_labels_use_saved_language(self):
        self.lua.execute('''
            QuestTargetsDB={language='deDE'}; boot()
            assert(_G['BINDING_NAME_CLICK QuestTargetsMaster:LeftButton']=='Next!-Ziel anvisieren')
            assert(_G['BINDING_NAME_CLICK QuestTargetsFocused:LeftButton']==NS.L('focusHotkey'))
            NS.UI.Settings(NS.app)
            local panel=NS.UI.settings
            for _,locale in ipairs(NS.LANGUAGES) do
                NS.app.db.language=locale
                NS.UI.ApplyLanguage(NS.app)
                local list, action=NS.L('myTargetsTitle'), NS.L('myTargetsAddCurrent')
                assert(action:find(list,1,true) and NS.L('myTargetsAddByName'):find(list,1,true), locale)
                assert(BINDING_NAME_QUESTTARGETS_ADD_CURRENT_TARGET==action and panel.addCurrentMobHotkeyAction:GetText()==action)
                for _,button in ipairs({panel.addCurrentMobHotkey,panel.addCurrentMobHotkey2}) do
                    button:GetScript('OnEnter')(button)
                    assert(GameTooltip:GetText()==action and GameTooltip.lines[#GameTooltip.lines]==NS.L('myTargetsAddCurrentTip'))
                    button:GetScript('OnLeave')(button)
                end
            end
        ''')
