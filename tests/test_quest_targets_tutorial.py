import unittest

import test_quest_targets as addon


class TutorialTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_empty_log_practice_uses_secure_self_target_and_restores_list(self):
        self.lua.execute("""
            quests = {}
            prepareBindingPopups()
            boot()
            assert(bindingPopup and bindingPopup.which == 'NEXT_INTRO_INVITATION')
            assert(bindingPopup.text:find('Next!', 1, true))
            assert(not QuestTargetsTutorial)
            acceptBindingPopup()
            local intro = QuestTargetsTutorial
            assert(intro and intro:IsShown())
            assert(intro.title:IsShown() and intro.title:GetText() == 'Next! Intro')
            assert(intro.bubble:GetWidth() == 414 and intro.bubble:GetHeight() == 244)
            assert(intro.bubble:GetTexture()=='Interface\\\\AddOns\\\\QuestTargets\\\\Textures\\\\TutorialBubble')
            local mascotAnchor = intro.mrrml.point
            assert(mascotAnchor[2] == intro.bubble and mascotAnchor[3] == 'BOTTOMLEFT')
            assert(intro.primary.point[2] == intro.bubble and intro.primary.point[4] == 0)
            assert(intro.primary:GetText() == 'Next!' and not intro.secondary:IsShown() and not intro.close:IsShown())
            intro.primary.scripts.OnClick()
            assert(not intro.title:IsShown())
            assert(not intro.tertiary:IsShown())
            intro.primary.scripts.OnClick()
            assert(intro.pointer:IsShown() and NS.UI.master:IsShown())
            intro.pointer.scripts.OnUpdate(intro.pointer, 0.1)
            local firstX = intro.pointer.point[4]
            NS.UI.master.centerX = 1000
            intro.pointer.scripts.OnUpdate(intro.pointer, 0.1)
            assert(intro.pointer.point[4] > firstX)
            intro.secondary.scripts.OnClick()
            local row = NS.UI.rows[1]
            assert(intro.pointer:IsShown() and intro.pointer.target == row.icon)
            assert(intro.mrrml.point == mascotAnchor and intro.bubble:GetWidth() == 414)
            assert(intro.secondary.point[2] == intro.bubble and intro.secondary.point[4] == 0)
            assert(NS.UI.frame:IsShown() and NS.app.db.hidden)
            assert(row.entry.tutorial and row:IsShown() and row.focusMark:IsShown())
            assert(row:GetAttribute('type1') == 'target' and row:GetAttribute('unit') == 'player')
            assert(#NS.app.quests == 0 and #NS.app.entries == 0)
            local selfTargeted = false
            UnitIsUnit = function(a, b) return selfTargeted and a == 'target' and b == 'player' end
            row.scripts.PostClick(row, 'LeftButton', false)
            assert(row.entry and row.entry.tutorial)
            selfTargeted = true
            row.scripts.PostClick(row, 'LeftButton', false)
            assert(intro.text:GetText() == NS.L('tutorialMarkChoiceOnly'))
            assert(intro.primary:GetText() == NS.L('feedbackRaidMarker') and not intro.secondary:IsShown())
            assert(NS.UI.frame:IsShown() and row.entry.tutorial and not NS.app.db.targetFeedback.questList)
            local playerMarker, markerReadable = 8, true
            GetRaidTargetIndex=function(unit) if unit=='player' and markerReadable then return playerMarker end end
            local secureFinish
            RegisterStateDriver=function(frame) secureFinish=frame end
            intro.primary.scripts.OnClick()
            local macro = row:GetAttribute('macrotext1')
            assert(row:GetAttribute('type1') == 'macro')
            assert(macro:find('/target [nocombat] player', 1, true))
            assert(macro:find('/tm [nocombat,exists,nodead] !8', 1, true))
            playerMarker=8
            row.scripts.PostClick(row, 'LeftButton', false)
            assert(NS.app.db.targetFeedback.master == 2 and NS.app.db.targetFeedback.questList == 2)
            assert(intro.text:GetText() == NS.L('tutorialCelebrate'))
            assert(not intro.pointer:IsShown() and intro.pointer.target == nil)
            assert(NS.UI.frame:IsShown() and NS.app.db.hidden and row:GetAttribute('type1') == 'macro')
            assert(row:GetAttribute('unit') == nil and not row.entry)
            intro.primary.scripts.OnClick()
            assert(intro:IsShown() and intro.text:GetText() == NS.L('tutorialFarewell'))
            assert(secureFinish:IsShown() and secureFinish:GetText()=='Next!')
            assert(not intro.primary:IsShown() and not intro.secondary:IsShown() and not intro.close:IsShown())
            assert(NS.UI.frame:IsShown() and not NS.app.db.hidden)
            secureFinish.scripts.PreClick(secureFinish)
            assert(secureFinish:GetAttribute('macrotext1')=='/tm [@player,nocombat] 0')
            markerReadable=false
            secureFinish.scripts.PreClick(secureFinish)
            assert(secureFinish:GetAttribute('macrotext1')=='/tm [@player,nocombat] 0')
            markerReadable=true
            playerMarker=3
            secureFinish.scripts.PreClick(secureFinish)
            assert(not secureFinish:GetAttribute('macrotext1'), 'Do not remove a marker changed outside the tutorial')
            secureFinish.scripts.PostClick(secureFinish)
            assert(not secureFinish:IsShown())
            assert(not intro:IsShown() and QuestTargetsNewsDB.onboarding == 'done')
            assert(NS.UI.frame:IsShown() and not NS.app.db.hidden)
        """)

    def test_existing_player_can_replay_and_bind_before_hiding_master(self):
        self.lua.execute("""
            QuestTargetsDB = {masterHidden=false}
            ItemTree = {UI={}}
            C_Ping={SendMacroPing=function() error('must use the secure macro') end}
            prepareBindingPopups()
            boot()
            assert(not QuestTargetsTutorial)
            NS.UI.Settings(NS.app)
            local settings = NS.UI.settings
            assert(settings.introButton.parent == settings.pages[1].content)
            assert(settings.introButton.point[3] < settings.patchNotesButton.point[3])
            settings.introButton.scripts.OnClick()
            assert(not QuestTargetsTutorial and not settings:IsShown())
            acceptBindingPopup()
            local intro = QuestTargetsTutorial
            assert(intro:IsShown() and not settings:IsShown())
            intro.primary.scripts.OnClick()
            intro.secondary.scripts.OnClick()
            assert(not NS.app.db.masterHidden and not intro.primary.enabled)
            assert(intro.keyGlow:IsShown() and intro.keyGlow.borderColor[4] < 1)
            intro.key.scripts.OnClick(intro.key)
            assert(intro.keyGlow.borderColor[4] == 1)
            intro.key.scripts.OnKeyDown(intro.key, 'G')
            assert(intro.primary.enabled and GetBindingKey('CLICK QuestTargetsMaster:LeftButton') == 'G')
            intro.primary.scripts.OnClick()
            assert(NS.app.db.masterHidden and NS.UI.rows[1].entry.tutorial)
            assert(NS.app.db.hotkeysOnly and NS.UI.master.barWidth == 0)
            assert(NS.UI.master:IsShown() and NS.UI.master:GetAlpha() == 0)
            assert(NS.ItemTree.target:IsShown() and NS.ItemTree.target:GetAlpha() == 0)
            assert(NS.app.db.itemTreeButton ~= false)
            assert(not intro.keyGlow:IsShown())
            combat = true
            event('PLAYER_REGEN_DISABLED')
            assert(not intro:IsShown())
            combat = false
            event('PLAYER_REGEN_ENABLED')
            assert(intro:IsShown() and NS.UI.rows[1].entry.tutorial)
            local selfTargeted = true
            UnitIsUnit = function(a, b) return selfTargeted and a == 'target' and b == 'player' end
            local row = NS.UI.rows[1]
            row.scripts.PostClick(row, 'LeftButton', false)
            assert(intro.text:GetText() == NS.L('tutorialMarkChoice'))
            assert(intro.secondary:GetText() == NS.L('feedbackPing'))
            intro.secondary.scripts.OnClick()
            assert(intro.text:GetText():find(NS.L('tutorialMarkWithKey'), 1, true))
            local master=NS.UI.master
            local practiceMacro=row:GetAttribute('macrotext1')
            assert(practiceMacro:find('/ping [@target,nocombat,exists,nodead]', 1, true))
            selfTargeted = false
            master.scripts.PreClick(master, 'LeftButton', false)
            assert(master:GetAttribute('macrotext1') == practiceMacro)
            master.scripts.PostClick(master, 'LeftButton', false)
            assert(row.entry.tutorial and not NS.app.db.targetFeedback.master)
            assert(master:GetAttribute('macrotext1') ~= practiceMacro)
            selfTargeted = true
            master.scripts.PreClick(master, 'LeftButton', false)
            master.scripts.PostClick(master, 'LeftButton', false)
            assert(NS.app.db.targetFeedback.master == 3 and NS.app.db.targetFeedback.questList == 3)
            assert(NS.UI.frame:IsShown() and (not row.entry or not row.entry.tutorial))
            intro.secondary.scripts.OnClick()
            assert(NS.app.db.hidden and not NS.UI.frame:IsShown())
            assert(intro:IsShown() and intro.text:GetText() == NS.L('tutorialFarewell'))
            intro.primary.scripts.OnClick()
            assert(not intro:IsShown())
            assert(NS.UI.master.entry.names.Waldwolf)
            NS.UI.Settings(NS.app)
            NS.UI.settings.masterToggle.scripts.OnClick()
            flush()
            assert(not NS.app.db.hotkeysOnly and NS.UI.master:GetAlpha() == 1)
            assert(not NS.ItemTree.target.inBar and NS.ItemTree.Enabled(NS.app))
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
            assert(bindingPopup ~= welcome and bindingPopup.shown)
            combat = true
            acceptBindingPopup()
            assert(not QuestTargetsTutorial)
            combat = false
            event('PLAYER_REGEN_ENABLED')
            assert(QuestTargetsTutorial:IsShown() and QuestTargetsTutorial.text:GetText() == NS.L('tutorialWelcome'))
        """)
