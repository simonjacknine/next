import unittest

import test_quest_targets as addon


class TutorialTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def open_intro(self):
        self.lua.execute("""
            prepareBindingPopups()
            boot()
            if bindingPopup and bindingPopup.which=='NEXT_INTRO_INVITATION' then
                acceptBindingPopup()
            else
                SlashCmdList.QUESTTARGETS('intro')
                local hub=QuestTargetsTutorial
                local choose=hub.secondary:IsShown() and hub.secondary or hub.primary
                choose.scripts.OnClick()
            end
            intro, picker = QuestTargetsTutorial, NS.TargetPicker.frame
            assert(intro.title:IsShown() and intro.title:GetText():find('2 / 4',1,true))
            -- Dispatch the native frame visibility scripts when the mock toggles the picker.
            local setShown = picker.SetShown
            function picker:SetShown(shown)
                if self:IsShown()==shown then return end
                setShown(self,shown)
                local handler=self:GetScript(shown and 'OnShow' or 'OnHide')
                if handler then handler(self) end
            end
            function click(button) button:GetScript('OnClick')(button) end
            function launch(button) button:GetScript('PreClick')(button,'LeftButton',false) end
            function pick(row)
                launch(row)
                row:GetScript('PostClick')(row,'LeftButton',false)
            end
            UnitIsUnit=function(a,b) return selfTargeted and a=='target' and b=='player' or false end
            function completeTrial()
                assert(NS.app.tutorialTrial)
                pick(NS.UI.master)
                units.target={name='Waldwolf',guid='w'}; currentGUID='w'
                event('PLAYER_TARGET_CHANGED')
                assert(intro.text:GetText():find('Waldwolf',1,true))
                click(intro.secondary)
            end
        """)

    def test_bar_is_hidden_until_master_choice_preserves_module_preferences(self):
        self.lua.execute("""
            QuestTargetsDB={myTargetsButton=true,itemTreeButton=false,rareScannerButton=false,
                masterBackground=true,masterBorder=true,masterSpacing=19}
            ItemTree={UI={}}
            prepareBindingPopups()
            boot()
            local app,master=NS.app,NS.UI.master
            local personal=NS.MyTargets.button
            assert(master.barWidth>0 and personal:IsVisible())
            SlashCmdList.QUESTTARGETS('intro')
            local function assertHidden()
                assert(master:GetAlpha()==0 and master.barWidth==0)
                assert(not master.barBorder:IsShown() and not NS.UI.barLockHover:IsShown())
                assert(not personal:IsVisible() and NS.ItemTree.target:GetAlpha()==0)
                assert(not NS.PickerLaunchers.TutorialArrow(app,'master'))
            end
            local intro=QuestTargetsTutorial
            intro.secondary:GetScript('OnClick')()
            app:Refresh(false); tick()
            assertHidden()
            assert(app.db.myTargetsButton and app.db.itemTreeButton==false)
            -- A provider can load while the player is still choosing a route.
            RegisterStateDriver=function() end
            RSOverlayMixin={OnAcquired=function() end}
            local lib=LibStub
            LibStub=function(name,silent)
                if name=='AceAddon-3.0' then return {GetAddon=function() return {db={char={},global={}}} end} end
                return lib(name,silent)
            end
            event('ADDON_LOADED','RareScanner'); flush()
            assert(NS.RareScanner.markButton and not NS.RareScanner.markButton.inBar)
            combat=true; event('PLAYER_REGEN_DISABLED')
            combat=false; event('PLAYER_REGEN_ENABLED')
            assertHidden()
            intro.primary:GetScript('OnClick')()
            assert(master:GetAlpha()==1 and not NS.ItemTree.target.inBar and not NS.RareScanner.markButton.inBar)
            assert(personal:IsVisible() and app.db.masterSpacing==19)
            assert(master.barWidth==2*master:GetWidth()+19 and master.barBorder:IsShown())
        """)

    def test_dismissing_intro_before_a_choice_restores_custom_bar(self):
        self.lua.execute("""
            QuestTargetsDB={masterHidden=true,myTargetsButton=true,itemTreeButton=false}
            ItemTree={UI={}}
            prepareBindingPopups(); boot()
            local app, master=NS.app,NS.UI.master
            assert(master:GetAlpha()==0 and NS.MyTargets.button:IsVisible())
            SlashCmdList.QUESTTARGETS('intro')
            QuestTargetsTutorial.close:GetScript('OnClick')()
            assert(NS.MyTargets.button:IsVisible() and master:GetAlpha()==0)
            SlashCmdList.QUESTTARGETS('intro')
            QuestTargetsTutorial.primary:GetScript('OnClick')()
            QuestTargetsTutorial.close:GetScript('OnClick')()
            assert(NS.MyTargets.button:IsVisible() and not NS.ItemTree.target.inBar and master:GetAlpha()==0)
            assert(app.db.myTargetsButton and app.db.itemTreeButton==false and app.db.masterHidden)
        """)

    def test_practice_cleanup_without_a_created_picker(self):
        self.open_intro()
        self.lua.execute("""
            local app=NS.app
            click(intro.primary)
            completeTrial()
            NS.TargetPicker.frame=nil
            NS.TargetPicker.RefreshTutorial=function() end
            NS.TargetPicker.Prepare=function() end
            click(intro.primary)
            assert(app.tutorialPicker)
            combat=true; event('PLAYER_REGEN_DISABLED')
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(intro:IsShown() and not app.tutorialPicker)
            click(intro.primary)
            assert(app.tutorialPicker)
            click(intro.close); click(intro.close)
            assert(not intro:IsShown() and not app.tutorialPicker and not app.tutorialPickerRoute)
            assert(not app.tutorialMarkMacro and QuestTargetsNewsDB.onboarding=='done')
        """)

    def test_master_arrow_demo_and_marker_keep_classic_tracker_hidden(self):
        self.lua.execute("quests={}; QuestTargetsDB={hidden=true,showPickerArrow=false}")
        self.open_intro()
        self.lua.execute("""
            click(intro.primary)
            assert(intro.primary:GetText()==NS.L('introSelf'))
            click(intro.primary)
            assert(intro.pointer.target==NS.UI.master)
            selfTargeted=true
            pick(NS.UI.master)
            selfTargeted=false
            click(intro.secondary);click(intro.primary)
            assert(intro.text:GetText()==NS.L('tutorialPickerMaster'))
            local arrow=intro.pointer.target
            assert(arrow and arrow.parent==NS.UI.master and arrow:IsVisible())
            local pointer=intro.pointer
            assert(pointer:IsVisible() and pointer.target==arrow and not pointer:GetScript('OnUpdate'))
            assert(not picker:IsShown() and not NS.UI.frame:IsShown())
            launch(arrow)
            local row=picker.rows[2]
            assert(picker:IsShown() and row.entry.tutorial and picker.rows[1].entry.tutorial)
            assert(picker.rows[1].caption:GetText()~=row.caption:GetText())
            assert(intro.text:GetText()==NS.L('tutorialPickerPractice'))
            assert(#NS.app.quests==0 and #NS.app.entries==0)
            picker:Hide()
            assert(intro.pointer.target==arrow and intro.text:GetText()==NS.L('tutorialPickerMaster'))
            launch(arrow)
            pick(row)
            assert(intro.text:GetText()==NS.L('tutorialPickerPractice'))
            selfTargeted=true
            event('PLAYER_TARGET_CHANGED')
            assert(intro.text:GetText()==NS.L('tutorialCaught'))
            click(intro.primary)
            click(intro.secondary)
            assert(intro.text:GetText()==NS.L('tutorialMarkChoiceOnly'))
            assert(not intro.secondary:IsShown())
            local secureFinish
            RegisterStateDriver=function(frame) secureFinish=frame end
            GetRaidTargetIndex=function() return testMarker end
            testMarker=3
            click(intro.primary)
            local old=NS.app.db.targetFeedback.master
            assert(NS.app.tutorialMarkMacro:find('/tm [nocombat,exists,nodead] !8',1,true))
            testMarker=8
            pick(NS.UI.master)
            assert(intro.text:GetText()==NS.L('introCleanup') and secureFinish:IsShown())
            assert(NS.app.db.targetFeedback.master==old and not picker:IsShown() and not row.entry)
            assert(NS.app.db.showPickerArrow==false and not NS.UI.frame:IsShown())
            secureFinish:GetScript('PreClick')(secureFinish)
            assert(secureFinish:GetAttribute('macrotext1')=='/tm [@player,nocombat] !3')
            testMarker=2
            secureFinish:GetScript('PreClick')(secureFinish)
            assert(not secureFinish:GetAttribute('macrotext1'))
            secureFinish:GetScript('PostClick')(secureFinish)
            click(intro.primary)
            assert(NS.app.db.targetFeedback.master==2 and NS.app.db.targetFeedback.questList==2)
            click(intro.close)
            assert(not arrow:IsShown())
            assert(not intro:IsShown() and QuestTargetsNewsDB.onboarding=='done')
        """)

    def test_hotkey_only_opens_picker_and_marks_via_master_hotkey(self):
        self.lua.execute("QuestTargetsDB={hidden=false,myTargetsButton=true}; ItemTree={UI={}}; C_Ping={SendMacroPing=function() end}")
        self.open_intro()
        self.lua.execute("""
            local trackerOptions={'questieTrackerButtons','ellesmereTrackerButtons','flareUITrackerButtons',
                'oneMoreQuestTrackerButtons','daylightUITrackerButtons','questonTrackerButtons'}
            local db=NS.app.db
            local settings={questieTrackerButtons=true, ellesmereTrackerButtons=false,
                oneMoreQuestTrackerButtons=true, daylightUITrackerButtons=false}
            for _, key in ipairs(trackerOptions) do db[key]=settings[key] end
            click(intro.secondary)
            assert(not intro.primary.enabled)
            click(intro.key)
            intro.key:GetScript('OnKeyDown')(intro.key,'G')
            click(intro.primary)
            assert(not NS.app.db.hotkeysOnly and NS.UI.master:GetAlpha()==0)
            for _, key in ipairs(trackerOptions) do
                assert(db[key]==settings[key], key)
                assert(NS.Core.TrackerButtonsEnabled(db, key)==(settings[key]~=false), key)
            end
            assert(NS.UI.master.barWidth==0 and not NS.ItemTree.target.inBar and not NS.MyTargets.button:IsVisible())
            completeTrial()
            click(intro.primary)
            assert(not intro.primary.enabled)
            click(intro.key)
            intro.key:GetScript('OnKeyDown')(intro.key,'G')
            assert(not NS.UI.bindingConfirmation and not intro.primary.enabled)
            assert(GetBindingKey('CLICK QuestTargetsMaster:LeftButton')=='G')
            click(intro.key)
            intro.key:GetScript('OnKeyDown')(intro.key,'H')
            click(intro.primary)
            assert(GetBindingKey('CLICK QuestTargetsMaster:LeftButton')=='G')
            assert(GetBindingKey('CLICK QuestTargetsOpenPicker:LeftButton')=='H')
            assert(intro.text:GetText():find('H',1,true) and not picker:IsShown())
            launch(QuestTargetsOpenPicker)
            assert(intro.text:GetText()==NS.L('tutorialPickerPractice'))
            combat=true; event('PLAYER_REGEN_DISABLED'); assert(not intro:IsShown())
            combat=false; event('PLAYER_REGEN_ENABLED'); assert(intro:IsShown())
            selfTargeted=true
            pick(picker.rows[1])
            assert(intro.text:GetText()==NS.L('tutorialCaught'))
            click(intro.primary)
            click(intro.secondary)
            assert(intro.text:GetText()==NS.L('tutorialMarkChoice'))
            click(intro.secondary)
            local master=NS.UI.master
            launch(master)
            assert(master:GetAttribute('macrotext1'):find('/ping [@target,nocombat,exists,nodead]',1,true))
            master:GetScript('PostClick')(master,'LeftButton',false)
            assert(intro.primary:GetText()==NS.L('introSave'))
            click(intro.primary)
            assert(NS.app.db.targetFeedback.master==3 and not NS.app.tutorialPicker)
            assert(NS.UI.frame:IsShown() and not NS.app.db.hidden)
            assert(NS.UI.master.barWidth==0 and not NS.ItemTree.target.inBar)
            click(intro.buttons[4]); click(intro.primary)
            assert(db.hotkeysOnly)
            assert(not intro:IsShown())
        """)

    def test_hotkey_only_can_skip_picker_without_assigning_a_key(self):
        self.lua.execute("C_Ping={SendMacroPing=function() end}")
        self.open_intro()
        self.lua.execute("""
            click(intro.secondary)
            click(intro.key)
            intro.key:GetScript('OnKeyDown')(intro.key,'G')
            click(intro.primary)
            completeTrial()
            click(intro.secondary)
            assert(intro.text:GetText()==NS.L('tutorialMarkChoice') and not picker:IsShown())
            assert(not GetBindingKey('CLICK QuestTargetsOpenPicker:LeftButton'))
            click(intro.secondary)
            assert(intro.text:GetText():find('G',1,true))
            selfTargeted=true
            pick(NS.UI.master)
            assert(intro.primary:GetText()==NS.L('introSave') and not NS.app.tutorialMarkMacro)
        """)

    def test_skip_preserves_the_prepared_master_and_tracker(self):
        self.lua.execute("QuestTargetsDB={hidden=false,showPickerArrow=false}")
        self.open_intro()
        self.lua.execute("""
            click(intro.primary)
            completeTrial();click(intro.primary)
            local master=NS.UI.master
            local entry=master.entry
            master:SetAttribute('macrotext1','/targetexact Test module target')
            launch(intro.pointer.target)
            click(intro.secondary)
            assert(master.entry==entry and master:GetAttribute('macrotext1')=='/targetexact Test module target')
            assert(NS.UI.frame:IsShown() and not NS.app.db.hidden and not picker:IsShown())
            assert(not NS.app.tutorialPicker and intro.buttons[4]:IsShown())
            click(intro.close)
            assert(not NS.app.tutorialPickerRoute)
        """)

    def test_native_intro_can_be_declined_and_reopened_by_slash_command(self):
        self.lua.execute("""
            prepareBindingPopups()
            boot()
            local welcome = bindingPopup
            assert(welcome and welcome.shown and not QuestTargetsTutorial)
            SlashCmdList.QUESTTARGETS('intro')
            assert(bindingPopup == welcome)
            StaticPopup_Hide(welcome.which)
            assert(QuestTargetsNewsDB.onboarding == 'done' and not QuestTargetsTutorial)
            SlashCmdList.QUESTTARGETS('intro')
            assert(not welcome.shown and QuestTargetsTutorial.tertiary:IsShown())
        """)

    def test_combat_delays_accepted_invitation(self):
        self.lua.execute("""
            prepareBindingPopups(); boot()
            combat = true
            acceptBindingPopup()
            assert(not QuestTargetsTutorial)
            combat = false
            event('PLAYER_REGEN_ENABLED')
            assert(QuestTargetsTutorial:IsShown() and QuestTargetsTutorial.text:GetText()==NS.L('introControlChoice'))
        """)
