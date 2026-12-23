import unittest

from lupa.lua51 import lua_type

import test_quest_targets as addon


def snapshot(value):
    if lua_type(value) == 'table':
        return {key: snapshot(item) for key, item in value.items()}
    return value


class SharedPreferencesTests(unittest.TestCase):
    def setUp(self):
        self.account = {}
        self.characters = {}
        self.macros = {}

    def login(self, name, key=None, mode=2, setup=''):
        # A WoW relog starts a clean Lua VM with just the selected saved files.
        addon.QuestTargetsTests.setUp(self)
        self.name = name
        g = self.lua.globals()
        for store, value in {**self.account, 'QuestTargetsDB': self.characters.get(name)}.items():
            if value is not None:
                g[store] = self.lua.table_from(value, recursive=True)
        g.characterMacros = self.lua.table_from(self.macros.get(name, {}), recursive=True)
        g.focusKey, g.bindingMode = key, mode
        self.lua.execute("""
            focus = 'CLICK QuestTargetsFocused:LeftButton'
            if focusKey then SetBinding(focusKey, focus) end
            SetBinding('H', 'JUMP')
            function GetCurrentBindingSet() return bindingMode end
            local function unexpected() error('settings modified native bindings') end
            SetBinding, SetBindingClick, SaveBindings = unexpected, unexpected, unexpected
            prepareBindingPopups()
            dialog = 'QUESTTARGETS_SHARE_SETTINGS'
            MAX_ACCOUNT_MACROS=120
            local indices, bodies, nextIndex={}, {}, 121
            function GetMacroIndexByName(name) return indices[name] or 0 end
            function GetMacroBody(index) return bodies[index] end
            function CreateMacro(name, icon, body, character)
                assert(character)
                indices[name]=nextIndex
                nextIndex=nextIndex+1
                bodies[indices[name]]=body
                characterMacros[name]=body
            end
            function EditMacro(index, _, _, body)
                bodies[index]=body
                for name,slot in pairs(indices) do
                    if slot==index then characterMacros[name]=body end
                end
            end
            for name,body in pairs(characterMacros) do CreateMacro(name,nil,body,true) end
        """)
        self.lua.execute(setup)
        self.lua.execute("""
            boot()
            db=NS.app.db
            assert(GetBindingKey(focus)==focusKey and GetBindingAction('H')=='JUMP')
        """)

    def logout(self):
        self.lua.execute("event('PLAYER_LOGOUT')")
        g = self.lua.globals()
        for store in ('QuestTargetsNewsDB', 'QuestTargetsSettingsDB'):
            self.account[store] = snapshot(g[store])
        self.macros[self.name] = snapshot(g.characterMacros)
        self.characters[self.name] = snapshot(g.QuestTargetsDB)

    def test_proxy_snapshot_enumerates_effective_character_and_account_fields(self):
        self.account['QuestTargetsSettingsDB']={'preferences':{'showTooltips':False}}
        self.characters['Main']={'showTooltips':True,'masterPosition':{'x':1,'y':2},'privateKey':4}
        self.login('Main')
        self.lua.execute("""
            assert(next(db)==nil)
            local view=NS.Preferences.Snapshot()
            assert(view.showTooltips==false and view.privateKey==4 and not view.masterPosition)
            assert(view.masterSpacing==db.masterSpacing and not QuestTargetsSettingsDB.preferences.privateKey)
            view.privateKey=5
            assert(db.privateKey==4 and QuestTargetsDB.showTooltips==true)
        """)

    def test_missing_nested_default_is_a_difference_even_when_false(self):
        self.characters['Main']={'masterScaleBaseline':2}
        self.login('Main')
        self.lua.execute("""
            assert(not StaticPopupDialogs[dialog] and db.minimap.hide==false)
            db.minimap.hide=nil
            SlashCmdList.QUESTTARGETS('share')
            assert(bindingPopup and bindingPopup.which==dialog)
        """)

    def test_fresh_install_decision_survives_news_initialization(self):
        self.login('Main',setup="""
            local load=NS.Preferences.Load
            NS.Preferences.Load=function(...)
                NS.Tutorial.Initialize(false)
                return load(...)
            end
        """)
        self.lua.execute("assert(QuestTargetsSettingsDB.preferences and QuestTargetsNewsDB.onboarding=='pending')")

    def test_new_account_shares_edits_and_keeps_personal_targets_and_macros(self):
        self.login('Main', 'F')
        self.lua.execute("""
            assert(QuestTargetsSettingsDB.preferences and not StaticPopupDialogs[dialog])
            assert(QuestTargetsNewsDB.onboarding=='pending')
            QuestTargetsNewsDB.onboarding='done'
            db.masterSpacing=21
            NS.MyTargets.Add(NS.app, 'Main Wolf')
            assert(db.myTargetsMacroBody:find('Main Wolf',1,true))
        """)
        self.logout()
        self.login('Alt', 'G')
        self.lua.execute("""
            assert(db.masterSpacing==21 and not StaticPopupDialogs[dialog])
            assert(QuestTargetsNewsDB.onboarding=='done' and #db.myTargets==0)
            assert(db.myTargetsMacroBody==nil and GetMacroIndexByName('My Targets')==0)
            NS.MyTargets.Add(NS.app, 'Alt Wolf')
            db.showTooltips=false
        """)
        self.logout()
        self.login('Main', 'F')
        self.lua.execute("""
            assert(db.showTooltips==false and db.myTargets[1]=='Main Wolf' and #db.myTargets==1)
            assert(GetMacroBody(GetMacroIndexByName('My Targets')):find('Main Wolf',1,true))
        """)

    def test_vertical_picker_side_survives_reload_independently_of_horizontal_choice(self):
        self.login('Main')
        self.lua.execute("""
            db.masterOrientation='vertical'
            db.pickerOpenDown,db.pickerOpenRight=true,true
        """)
        self.logout()
        self.login('Main')
        self.lua.execute("""
            local picker=NS.TargetPicker
            assert(db.pickerOpenRight and not db.pickerOpenLeft)
            assert(picker.frame:GetAttribute('qtDirection')=='right')
            db.masterOrientation='horizontal'
            picker.SyncDirection(NS.app)
            assert(picker.frame:GetAttribute('qtDirection')=='down')
        """)

    def test_friendly_target_and_picker_preferences_survive_reload(self):
        setup = "function GetBuildInfo() return '1.60.1', '71619', '', 16001 end"
        self.login('Main', setup=setup)
        self.lua.execute("""
            db.pickerOpenDown, db.pickerOpenLeft = true, true
            NS.TargetPicker.Toggle(NS.app)
            local panel = NS.TargetPicker.frame
            units.target = {name='Innkeeper', friendly=true}
            panel.current:GetScript('OnClick')(panel.current, 'LeftButton')
            assert(QuestTargetsDB.myTargets[1]=='Innkeeper' and characterMacros['My Targets'])
        """)
        self.logout()
        self.login('Main', setup=setup)
        self.lua.execute("""
            assert(db.pickerOpenDown and db.pickerOpenLeft)
            assert(#db.myTargets==1 and db.myTargets[1]=='Innkeeper')
            NS.TargetPicker.Toggle(NS.app)
            local panel = NS.TargetPicker.frame
            assert(panel:GetAttribute('qtDirection')=='down')
            panel.personalTab:GetScript('OnClick')()
            local row = panel.rows[1]
            row.scripts.PreClick(row, 'LeftButton', false)
            local function verify(body, command)
                assert(body:find(command,1,true), body)
                assert(not body:find('[noharm]',1,true) and not body:find('attack',1,true))
            end
            verify(characterMacros['My Targets'], '/targetexact [noexists] Innkeeper')
            verify(row:GetAttribute('macrotext1'), '/targetexact Innkeeper')
            units.target = {name='Innkeeper', friendly=true}
            event('PLAYER_TARGET_CHANGED')
            row.scripts.PostClick(row, 'LeftButton', false)
            assert(not panel:IsShown())
        """)

    def test_upgrade_defer_confirm_then_other_characters_in_both_binding_modes(self):
        for mode in (1, 2):
            with self.subTest(binding_mode=mode):
                self.setUp()
                self.account['QuestTargetsNewsDB'] = {'onboarding': 'done', 'seenVersion': '1.9.2'}
                self.characters['Alt'] = {'myTargets': {1: 'Alt Wolf'}, 'focusHotkeyKey': 'H'}
                self.characters['Main'] = {
                    'language': 'deDE', 'masterScaleBaseline': 2, 'masterModernScale': 1.8,
                    'minimap': {'minimapPos': 123, 'junk': 'legacy'}, 'markerIcon': 99,
                    'autoPing': True, 'itemTreeIntegration': True, 'masterPosition': {'x': 'bad'},
                    'targetFeedback': {'master': 3, 'focus': 42, 'junk': 1}, 'focusQuestID': 1,
                    'myTargets': {1: 'Main Wolf'}, 'focusHotkeyKey': 'H', 'focusHotkeyKey2': 'K',
                }
                self.login('NewAlt', 'F' if mode == 1 else None, mode)
                self.lua.execute("assert(not QuestTargetsSettingsDB.preferences and not StaticPopupDialogs[dialog])")
                self.logout()
                alt_key = 'F' if mode == 1 else 'G'
                self.login('Alt', alt_key, mode)
                self.lua.execute("assert(not QuestTargetsSettingsDB.preferences and not StaticPopupDialogs[dialog])")
                self.logout()
                self.login('Alt', alt_key, mode)
                self.lua.execute("assert(not StaticPopupDialogs[dialog])")
                self.logout()
                self.login('Main', 'F', mode)
                self.lua.execute("""
                    assert(bindingPopup.which==dialog)
                    StaticPopupDialogs[dialog].OnCancel()
                    assert(not QuestTargetsSettingsDB.preferences)
                """)
                self.logout()
                self.login('Main', 'F', mode)
                self.lua.execute("""
                    assert(not StaticPopupDialogs[dialog])
                    SlashCmdList.QUESTTARGETS('share')
                    acceptBindingPopup()
                    local shared=QuestTargetsSettingsDB.preferences
                    assert(shared.language=='deDE' and shared.masterModernScale==1.8 and shared.markerIcon==8)
                    assert(shared.autoPing and shared.targetFeedback.master==3 and not shared.targetFeedback.focus)
                    assert(not shared.targetFeedback.junk and not shared.minimap.junk and not shared.masterPosition)
                    assert(QuestTargetsDB.minimap.junk=='legacy' and QuestTargetsDB.markerIcon==99)
                    assert(dbiconObjects.QuestTargets.db==shared.minimap)
                    for _,key in ipairs({'focusHotkeyKey','focusHotkeyKey2','focusBindingsNative','focusQuestID',
                        'autoTargets','myTargets','myTargetsMacroBody','masterMacroBody','masterMacroEnabled'}) do
                        assert(shared[key]==nil,key)
                    end
                    assert(GetBindingKey(focus)=='F' and GetBindingAction('H')=='JUMP')
                """)
                self.logout()
                self.characters['Configured'] = {'language': 'enUS', 'showTooltips': False, 'focusHotkeyKey': 'H'}
                self.login('Configured', 'F' if mode == 1 else None, mode)
                self.lua.execute("""
                    assert(not StaticPopupDialogs[dialog] and db.language=='deDE' and db.showTooltips)
                    assert(db.autoPing and NS.Core.TargetFeedbackMode(db,'master')==1)
                    assert(db.itemTreeIntegration and not ItemTree and #db.myTargets==0)
                    assert(not db.masterPosition and NS.UI.master:GetPoint()=='CENTER')
                    db.markerIcon=7
                """)
                self.logout()
                self.login('Alt', alt_key, mode, "C_Ping={SendMacroPing=function() end}")
                self.lua.execute("""
                    assert(db.language=='deDE' and db.markerIcon==7 and db.myTargets[1]=='Alt Wolf')
                    assert(NS.Core.TargetFeedbackMode(db,'master')==3 and not StaticPopupDialogs[dialog])
                    assert(db.myTargetsMacroBody:find('Alt Wolf',1,true))
                """)

    def test_smaller_screen_uses_local_fallback_without_moving_saved_anchors(self):
        self.login('Main')
        self.lua.execute("""
            db.masterPosition={x=850,y=0}
            db.position={x=-820,y=40}
        """)
        self.logout()
        self.login('Alt', setup="UIParent:SetSize(1200, 800)")
        self.lua.execute("""
            assert(NS.UI.master.point[4]==0 and NS.UI.frame.point[4]==320)
            assert(db.masterPosition.x==850 and db.position.x==-820)
        """)
        self.logout()
        self.login('Main')
        self.lua.execute("assert(NS.UI.master.point[4]==850 and NS.UI.frame.point[4]==-820)")

    def test_default_only_legacy_character_does_not_prompt(self):
        self.characters['Alt'] = {
            'hidden': True, 'masterScaleBaseline': 2, 'masterModernScale': 1, 'masterSpacing': 10,
            'minimap': {'hide': False, 'minimapPos': 225}, 'targetFeedback': {}, 'autoMark': True,
            'focusBindingsNative': True, 'masterMacroEnabled': True, 'markerIcon': 'bad',
        }
        self.login('Alt')
        self.lua.execute("""
            assert(not QuestTargetsSettingsDB.preferences and not StaticPopupDialogs[dialog])
            SlashCmdList.QUESTTARGETS('share')
            assert(not StaticPopupDialogs[dialog])
        """)
