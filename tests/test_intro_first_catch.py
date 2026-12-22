"""Intro contracts at the actual shared button, macro and picker boundaries."""
import unittest
import test_quest_targets as addon


class FirstCatchTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def start(self, setup=""):
        self.lua.execute(setup + """
            prepareBindingPopups()
            boot()
            function click(b)
                assert(b:IsVisible() and b.enabled~=false, "expected visible, active control")
                b.scripts.OnClick(b)
            end
            function use(b)
                b.scripts.PreClick(b,'LeftButton',false)
                local text=b:GetAttribute('macrotext1')
                b.scripts.PostClick(b,'LeftButton',false)
                return text
            end
            function target(name)
                units.target={name=name,guid='test-'..name}
                currentGUID=units.target.guid
                event('PLAYER_TARGET_CHANGED')
            end
            UnitIsUnit=function(a,b) return a=='target' and b=='player' and selfTargeted end
            if bindingPopup and bindingPopup.which=='NEXT_INTRO_INVITATION' then
                acceptBindingPopup()
            else SlashCmdList.QUESTTARGETS('intro') end
            intro,master,picker=QuestTargetsTutorial,NS.UI.master,NS.TargetPicker.frame
        """)

    def test_compass_first_delayed_match_summary_and_second_independent_click(self):
        self.start()
        self.lua.execute("""
            assert(intro.primary:GetText()==NS.L('tutorialMacroMaster'))
            click(intro.primary)
            assert(intro.pointer.target==master and master:GetAlpha()==1 and not NS.app.tutorialPicker)
            local prompt=intro.text:GetText()
            NS.Tutorial.PracticeClicked()
            assert(intro.text:GetText()==prompt)
            assert(use(master):find('Waldwolf',1,true))
            target('Waldwolf')
            assert(intro.text:GetText():find('Waldwolf',1,true))
            assert(intro.text:GetText():find(NS.L('tutorialMacroMaster'),1,true))
            click(intro.primary)
            flush()
            assert(not intro:IsShown() and not NS.app.tutorialMarkMacro)
            units.target=nil; currentGUID=nil
            assert(use(master):find('Waldwolf',1,true))
        """)

    def test_miss_unrelated_late_target_and_retry_with_retained_target(self):
        self.start()
        self.lua.execute("""
            click(intro.primary)
            use(master); target('Unrelated'); flush()
            assert(intro.primary:GetText()==NS.L('introRetry'))
            target('Waldwolf')
            assert(intro.primary:GetText()==NS.L('introRetry'))
            click(intro.primary)
            use(master)
            assert(intro.text:GetText():find(NS.L('introKept'):format('Waldwolf'),1,true))
        """)

    def test_replay_never_replaces_shared_visibility_or_tracker_preferences(self):
        self.start("""QuestTargetsSettingsDB={preferences={masterHidden=true,myTargetsButton=true,
            itemTreeButton=false,rareScannerButton=false,questieTrackerButtons=true}}
            QuestTargetsNewsDB={onboarding='done'}""")
        self.lua.execute("""
            assert(intro and intro:IsShown() and intro.tertiary:IsShown())
            click(intro.primary)
            click(intro.primary)
            local db=QuestTargetsSettingsDB.preferences
            assert(master:GetAlpha()==1 and db.masterHidden)
            click(intro.close)
            assert(master:GetAlpha()==0 and db.myTargetsButton and not db.itemTreeButton
                and not db.rareScannerButton and db.questieTrackerButtons and db.masterHidden)
        """)

    def test_keyboard_pending_choice_back_and_explicit_save(self):
        self.start()
        self.lua.execute("""
            local action='CLICK QuestTargetsMaster:LeftButton'
            click(intro.secondary);click(intro.key);intro.key.scripts.OnKeyDown(intro.key,'G')
            assert(not GetBindingKey(action))
            click(intro.secondary)
            assert(not GetBindingKey(action))
            click(intro.secondary);click(intro.key);intro.key.scripts.OnKeyDown(intro.key,'H')
            click(intro.primary)
            assert(GetBindingKey(action)=='H' and not NS.app.db.hotkeysOnly)
            assert(intro.text:GetText():find('H',1,true))
            use(master);target('Waldwolf');click(intro.primary)
            assert(NS.app.db.hotkeysOnly and not intro:IsShown())
            SlashCmdList.QUESTTARGETS('intro')
            click(intro.primary)
            assert(intro.text:GetText():find('H',1,true))
            click(intro.close)
            assert(NS.app.db.hotkeysOnly)
        """)

    def test_no_quest_self_practice_is_explicit_unmarked_and_reversible(self):
        self.start("quests={}")
        self.lua.execute("""
            click(intro.primary)
            assert(not NS.app.tutorialMarkMacro and intro.primary:GetText()==NS.L('introSelf'))
            click(intro.primary)
            assert(NS.app.tutorialMarkMacro=='/target [nocombat] player')
            selfTargeted=true
            NS.Tutorial.PracticeClicked()
            assert(NS.app.tutorialMarkMacro,'picker must not fulfill a master lesson')
            use(master)
            assert(not NS.app.tutorialMarkMacro and intro.secondary:GetText()==NS.L('introMore'))
            click(intro.primary)
            assert(not intro:IsShown() and not NS.app.tutorialPicker)
            assert(not (master:GetAttribute('macrotext1') or ''):find('player',1,true))
        """)

    def test_motion_option_and_sound_survive_reopening_without_changing_key(self):
        self.start("QuestTargetsNewsDB={onboarding='done'}; played=0; PlaySoundFile=function() played=played+1 end")
        self.lua.execute("""
            assert(intro and intro.tertiary:IsShown())
            click(intro.tertiary); click(intro.tertiary)
            click(intro.primary); click(intro.secondary)
            assert(QuestTargetsNewsDB.introStill and QuestTargetsNewsDB.introSound)
            click(intro.close)
            SlashCmdList.QUESTTARGETS('intro')
            assert(played>0 and not intro.scripts.OnUpdate)
        """)

    def test_combat_cancels_pending_search_and_stale_result_cannot_advance(self):
        self.start()
        self.lua.execute("""
            click(intro.primary)
            local prompt=intro.text:GetText()
            assert(intro.pointer.target==master)
            use(master)
            combat=true;event('PLAYER_REGEN_DISABLED')
            target('Waldwolf');flush()
            combat=false;event('PLAYER_REGEN_ENABLED')
            assert(intro:IsShown() and intro.text:GetText()==prompt)
            click(intro.close)
            assert(not NS.app.tutorialBarHidden and not NS.app.tutorialShowMaster)
        """)

    def test_second_binding_display_replay_and_preview_when_both_slots_full(self):
        self.start()
        self.lua.execute("""
            local action='CLICK QuestTargetsMaster:LeftButton'
            bindings={[action]={'G'}}
            click(intro.secondary);click(intro.key);intro.key.scripts.OnKeyDown(intro.key,'H')
            click(intro.primary)
            assert(GetBindingKey(action)=='G' and select(2,GetBindingKey(action))=='H')
            assert(intro.text:GetText()==NS.L('introPlay'):format('H'))
            use(master);target('Waldwolf');click(intro.primary)
            SlashCmdList.QUESTTARGETS('intro')
            assert(intro.text:GetText():find('H',1,true))
            click(intro.secondary);click(intro.secondary)
            click(intro.key);intro.key.scripts.OnKeyDown(intro.key,'J')
            assert(intro.text:GetText():find('G  →  J',1,true))
            bindings[action]={'K','H'}
            click(intro.primary)
            assert(GetBindingKey(action)=='K' and select(2,GetBindingKey(action))=='H')
            assert(not NS.app.tutorialTrial)
        """)

    def test_leaving_a_desktop_binding_conflict_cancels_the_pending_commit(self):
        self.start()
        self.lua.execute("""
            bindings={JUMP={'G'}}
            click(intro.secondary);click(intro.key);intro.key.scripts.OnKeyDown(intro.key,'G')
            click(intro.primary)
            assert(NS.UI.bindingConfirmation)
            click(intro.secondary)
            assert(not NS.UI.bindingConfirmation and GetBindingAction('G')=='JUMP')
            click(intro.primary)
            assert(NS.app.tutorialTrial)
        """)

    def test_real_trial_other_options_does_not_claim_missing_data_and_close_disarms(self):
        self.start()
        self.lua.execute("""
            click(intro.primary); click(intro.secondary)
            assert(intro.text:GetText()==NS.L('introSelfOption'))
            click(intro.primary)
            assert(NS.app.tutorialMarkMacro)
            combat=true;event('PLAYER_REGEN_DISABLED')
            assert(not NS.app.tutorialMarkMacro and not intro:IsShown())
            combat=false;event('PLAYER_REGEN_ENABLED')
            assert(not NS.app.tutorialMarkMacro and intro.primary:GetText()==NS.L('introSelf'))
        """)

    def test_success_effect_is_one_shot_and_reopening_cancels_the_farewell(self):
        self.start()
        self.lua.execute("""
            click(intro.primary);use(master);target('Waldwolf')
            assert(intro.spark:IsShown())
            intro.scripts.OnUpdate(intro,.75)
            assert(not intro.spark:IsShown() and not intro.scripts.OnUpdate)
            click(intro.primary)
            local bye=intro.goodbye
            assert(bye:IsShown() and not intro:IsShown())
            SlashCmdList.QUESTTARGETS('intro')
            assert(not bye:IsShown() and not bye.scripts.OnUpdate)
            click(intro.close)
            assert(not bye:IsShown())
        """)

    def test_explicit_self_test_with_missing_provider_explains_what_is_missing(self):
        self.start("quests={}; NS.Database.HasProvider=function() return false end")
        self.lua.execute("""
            click(intro.primary)
            assert(intro.text:GetText()==NS.L('introNoDB'))
            click(intro.primary)
            selfTargeted=true
            use(master)
            assert(intro.text:GetText():find('QuestieDB',1,true))
            click(intro.primary)
            assert(not NS.app.tutorialMarkMacro)
        """)

    def test_every_locale_compact_and_wide_short_path_with_static_guide(self):
        self.start()
        self.lua.execute("""
            QuestTargetsNewsDB.introStill=true
            click(intro.close)
            for _,language in ipairs(NS.LANGUAGES) do
                NS.app.db.language=language
                for _,size in ipairs({{620,370,.78},{1920,1080,1.15}}) do
                    UIParent:SetSize(size[1],size[2])
                    UIParent:SetScale(size[3])
                    SlashCmdList.QUESTTARGETS('intro')
                    click(intro.secondary)
                    assert(intro.text:GetText()~='' and intro:GetScale()*intro:GetWidth()<size[1])
                    assert(intro:GetHeight()*intro:GetScale()<size[2])
                    click(intro.primary)
                    assert(intro.pointer.target==master and intro.pointer:IsShown())
                    assert(intro.mrrml:GetWidth()==intro.mrrml:GetHeight())
                    assert(intro:GetHeight()*intro:GetScale()<size[2])
                    use(master);target('Waldwolf')
                    assert(intro.text:GetText():find('Waldwolf',1,true) and not intro.spark:IsShown())
                    click(intro.primary)
                    assert(not intro:IsShown() and not intro.goodbye:IsShown())
                    units.target=nil;currentGUID=nil
                end
            end
        """)

    def test_marker_lesson_can_be_reached_directly_and_declined_without_saving(self):
        self.start("QuestTargetsSettingsDB={preferences={}}; QuestTargetsNewsDB={onboarding='done'}; C_Ping={SendMacroPing=function() end}")
        self.lua.execute("""
            local feedback=NS.app.db.targetFeedback
            feedback.master,feedback.questList=1,2
            click(intro.tertiary);click(intro.secondary);click(intro.secondary)
            selfTargeted=true
            assert(use(master):find('/ping ',1,true))
            assert(feedback.master==1 and feedback.questList==2)
            assert(intro.text:GetText():find(NS.L('shareActive'),1,true))
            click(intro.secondary)
            assert(intro.buttons[4]:IsShown() and feedback.master==1 and feedback.questList==2)
            click(intro.buttons[4]);click(intro.close)
        """)
