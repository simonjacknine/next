import json
import shutil
import subprocess
import unittest

import test_quest_targets as addon


class FeedbackDiagnosticsTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_diagnostics_can_reuse_the_last_popup_slot_and_reselect_one_capture(self):
        self.lua.execute("""
            boot()
            StaticPopupDialogs={}
            local box={}
            function box:SetText(text) self.text=text:sub(1,self.limit); self.selected=nil end
            function box:SetFocus() self.focused=true; self.selected=nil end
            function box:HighlightText() if self.focused then self.selected=self.text end end
            local dialog={GetEditBox=function() return box end}
            function dialog:Hide() self.which=nil; box.focused=false; box.selected=nil end
            function StaticPopup_Show(key)
                if dialog.which then return end -- all other native popups are occupied
                dialog.which=key
                local info=StaticPopupDialogs[key]
                box.limit=info.maxLetters or 255
                info.OnShow(dialog)
            end
            local function button3()
                local key=dialog.which
                local info=StaticPopupDialogs[key]
                info.OnAlt(dialog)
                if dialog.which==key and not info.noCloseOnAlt then dialog:Hide() end
            end
            NS.app.db.focusQuestID=12
            NS.UI.FeedbackLink()
            button3()
            assert(dialog.which=='QUESTTARGETS_COPY_DIAGNOSTICS','need a free popup before showing diagnostics')
            local form=box.selected
            assert(form and #form>255 and form:find('focusQuest=12',1,true))
            NS.app.db.focusQuestID=34
            button3()
            assert(box.selected and box.selected:find('focusQuest=12',1,true))
            assert(box.selected:find('openXPIntegration=',1,true))
            box.focused=false; box.selected=nil
            assert(StaticPopupDialogs[dialog.which].OnAccept(dialog))
            assert(box.selected==form)
            local old=StaticPopupDialogs[dialog.which]
            old.OnHide(dialog)
            assert(box.text=="" and not box.selected)
            dialog:Hide()
            old.OnShow(dialog); old.OnAlt(dialog); old.OnAccept(dialog)
            assert(box.text=="" and not box.focused)
            NS.UI.FeedbackLink()
            button3()
            assert(box.selected:find('focusQuest=34',1,true))
            old.OnAlt(dialog)
            assert(box.selected:find('focusQuest=34',1,true))
        """)

    def test_default_copy_uses_the_feedback_forms_supported_fields(self):
        self.lua.execute("""
            boot()
            StaticPopupDialogs={}
            StaticPopup_Show=function(key) currentPopup=StaticPopupDialogs[key] end
            NS.app.trackerError='questie'
            GetLocale=function() return 'jaJP' end
            GetBuildInfo=function() return '1.60.1','71309','',16001 end
            GetAddOnMetadata=function() return '1.9.17' end
            NS.WoWPro.AdapterProblem=function() return 'QIDsInTable' end
            NS.UI.FeedbackLink()
            currentPopup.OnAlt()
            local box={SetText=function(self,text) self.value=text end,
                SetFocus=function() end,HighlightText=function() end}
            currentPopup.OnShow({editBox=box})
            selected=box.value
        """)
        form = self.lua.globals().selected
        self.assertIn(';flavor=forever', form)
        self.assertIn(';Questie=', form)
        self.assertIn(';Questie.version=1.9.17', form)
        self.assertLessEqual(len(form), 4096)
        # Older strict form validators reject the entire report on an unknown field.
        unsupported = {'wowProIntegration', 'openXPIntegration', 'WoWPro', 'WoWPro.version',
                       'OpenXP', 'OpenXP.version', 'wowProError', 'trackerError', 'locale'}
        full = self.lua.eval('NS.Diagnostics.FeedbackSnapshot(NS.app)')
        fields = dict(item.split('=') for item in full.split(';')[1:])
        self.assertTrue(unsupported <= fields.keys())
        self.assertEqual(form, 'NEXT2' + ''.join(
            f';{key}={value}' for key, value in fields.items() if key not in unsupported))

    def test_selected_snapshot_decodes_with_and_without_guide(self):
        self.lua.execute("""
            StaticPopupDialogs={}
            StaticPopup_Show=function(key) currentPopup=StaticPopupDialogs[key] end
            boot()
            GetBuildInfo=function() return '1.60.1','71309','',16001 end
            GetLocale=function() return 'deDE' end
            C_AddOns={}
            C_AddOns.GetAddOnMetadata=function(name)
                if name=='QuestTargets' then return '1.9.3' end
                if name=='RXPGuides' and guide then return '4.8.2' end
            end
            C_AddOns.IsAddOnLoaded=function(name) return name=='RXPGuides' and guide~=nil end
            local prior=LibStub
            LibStub=function(name,silent)
                if name=='AceAddon-3.0' then return {GetAddon=function(_, id)
                    if id=='RXPGuides' then return guide end
                end} end
                return prior(name,silent)
            end
            NS.app.db.myTargets={'PRIVATE SAVED NAME'}
            NS.app.db.focusQuestID=1234
            NS.Core.lastClick={path='Namenssuche',name='PRIVATE UNIT',selected='true',combat=false}
            NS.app.db.private='PRIVATE SETTINGS'
            function copy(full)
                NS.UI.FeedbackLink()
                currentPopup.OnAlt()
                local box={SetText=function(self,text) self.value=text end,
                    SetFocus=function(self) self.focus=true end,
                    HighlightText=function(self) self.selected=true end}
                local dialog={EditBox=box}
                currentPopup.OnShow(dialog)
                if full then currentPopup.OnAlt(dialog) end
                assert(box.focus and box.selected)
                return box.value
            end
        """)
        if not shutil.which('node'):
            self.skipTest('Node.js required for the feedback portal decoder')
        for guided in (False, True):
            with self.subTest(guided=guided):
                if guided:
                    self.lua.execute("""
                        guide={RXPFrame={activeSteps={}}, GetCreatureName=function() end}
                        NS.app.trackerError='queston'
                    """)
                snapshot = self.lua.eval('copy(true)')
                form = self.lua.eval('copy(false)')
                self.assertIn(';locale=deDE', form)
                self.assertIn(';focusQuest=1234', form)
                self.assertNotIn('PRIVATE', form)
                self.assertNotIn('WoWPro', form)
                self.assertNotIn('PRIVATE', snapshot)
                self.assertTrue(snapshot.startswith('NEXT2;'))
                self.assertNotIn('|', snapshot)
                for key in ('restedXPIntegration', 'rareScannerZone', 'hidden', 'trackerNearbyOnly', 'RXPGuides'):
                    self.assertIn(f';{key}=', snapshot)
                run = subprocess.run(
                    ['node', '--input-type=module', '-e',
                     "import {decodeNextDiagnostics} from './tools/feedback-diagnostics.mjs';"
                     "console.log(JSON.stringify(decodeNextDiagnostics(process.argv[1])));", snapshot],
                    cwd=addon.ROOT, capture_output=True, text=True, check=True)
                values = json.loads(run.stdout)
                self.assertEqual(values['flavor'], 'forever')
                self.assertEqual(values['focusQuest'], '1234')
                self.assertEqual(values['last.result'], 'matched')
                self.assertEqual(values['RXPGuides'], 'active' if guided else 'missing')
                if guided:
                    self.assertEqual(values['RXPGuides.version'], '4.8.2')
                    self.assertEqual(values['trackerError'], 'queston')
                self.assertEqual(values['WoWPro'], 'missing')
                self.assertEqual(values['wowProIntegration'], '1')
                self.assertEqual(values['OpenXP'], 'missing')
                self.assertEqual(values['openXPIntegration'], '1')

    def test_questie_real_assignment_survives_combat_hide_but_not_row_recycling(self):
        self.lua.execute("""
            boot()
            local line=CreateFrame('Button',nil,UIParent)
            line.mode='quest'
            line.Quest={Id=1}
            line.expandQuest=CreateFrame('Button',nil,line)
            Questie={db={profile={trackerEnabled=true}}}
            QuestieLoader={ImportModule=function()
                return {GetHighestIndex=function() return 1 end,GetLine=function() return line end}
            end}
            IsAddOnLoaded=function(name) return name=='Questie' end
            local function state()
                return NS.Diagnostics.FeedbackSnapshot(NS.app):match(';Questie=(%a+)')
            end
            NS.QuestieTracker.Sync(NS.app)
            local button=NS.QuestieTracker.buttons[1]
            assert(button.entry and state()=='active')
            button:Hide() -- simulate the secure combat state driver
            combat=true; event('PLAYER_REGEN_DISABLED')
            assert(state()=='hidden')
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(state()=='active')
            line:Hide(); NS.QuestieTracker.Sync(NS.app)
            assert(state()=='enabled' and not button.entry)
            combat=true; event('PLAYER_REGEN_DISABLED')
            assert(state()=='enabled')
            NS.app.db.questieTrackerButtons=false
            assert(state()=='disabled')
        """)

    @unittest.skipUnless(shutil.which('node'), 'Node.js required for the feedback portal decoder')
    def test_tracker_states_survive_secure_combat_hiding_and_decode(self):
        self.lua.execute("""
            boot()
            local app=NS.app
            local trackers={Questie='QuestieTracker',EllesmereUIQuestTracker='EllesmereTracker',
                FlareUI='FlareUITracker',OneMoreQuest='OneMoreQuestTracker',
                DaylightUI_Quests='DaylightUITracker',QuestonForever='QuestonTracker'}
            C_AddOns={IsAddOnLoaded=function(name) return installed and trackers[name]~=nil end}
            function capture(state)
                installed=state~='missing'
                app.db.hotkeysOnly=true
                for _,key in ipairs({'questieTrackerButtons','ellesmereTrackerButtons','flareUITrackerButtons',
                    'oneMoreQuestTrackerButtons','daylightUITrackerButtons','questonTrackerButtons'}) do
                    app.db[key]=state~='disabled'
                end
                combat=state=='hidden'
                for _,key in pairs(trackers) do
                    local row={entry={name='PRIVATE NPC'}, IsShown=function() return state=='active' end}
                    NS[key].buttons=(state=='active' or combat) and {row} or {}
                end
                return NS.Diagnostics.FeedbackSnapshot(app)
            end
        """)
        for state in ('missing', 'disabled', 'enabled', 'active', 'hidden', 'active'):
            with self.subTest(state=state):
                snapshot = self.lua.globals().capture(state)
                self.assertNotIn('PRIVATE', snapshot)
                run = subprocess.run(
                    ['node', '--input-type=module', '-e',
                     "import {decodeNextDiagnostics as decode} from './tools/feedback-diagnostics.mjs';"
                     "console.log(JSON.stringify(decode(process.argv[1])));", snapshot],
                    cwd=addon.ROOT, capture_output=True, text=True, check=True)
                values = json.loads(run.stdout)
                for tracker in ('Questie', 'EllesmereUIQuestTracker', 'FlareUI', 'OneMoreQuest',
                                'DaylightUI_Quests', 'QuestonForever'):
                    self.assertEqual(values[tracker], state)
                self.assertEqual(values['combat'], '1' if state == 'hidden' else '0')

    @unittest.skipUnless(shutil.which('node'), 'Node.js required for the feedback portal decoder')
    def test_optional_and_invalid_input(self):
        subprocess.run(['node', '--input-type=module', '-e', """
            import assert from 'node:assert/strict';
            import {decodeNextDiagnostics as decode} from './tools/feedback-diagnostics.mjs';
            assert.equal(decode(''), null);
            assert.deepEqual(decode('NEXT1|Questie=available'), {Questie:'available'});
            for (const code of ['IsEnabled','Leveling.IsEnabled','ActiveStepIndex','QIDsInTable']) {
                assert.deepEqual(decode('NEXT2;WoWPro=error;wowProError=' + code),
                    {WoWPro:'error', wowProError:code});
            }
            assert.throws(() => decode('NEXT2;wowProError=PrivateText'));
            assert.throws(() => decode('NEXT2;wowProError=LevelingXIsEnabled'));
            assert.throws(() => decode('NEXT2;OpenXP=error'));
            assert.throws(() => decode('NEXT2;RXPGuides=hidden'));
            assert.throws(() => decode('NEXT2;Questie=custom'));
            assert.deepEqual(decode('NEXT1|combat=1'), {combat:'1'});
            assert.deepEqual(decode('NEXT2;combat=1;hidden=0'), {combat:'1', hidden:'0'});
            const escaped = 'FollowTheArrow\\\\.version';
            assert.deepEqual(decode('NEXT2;' + escaped + '=0.4.16;combat=0'),
                {'FollowTheArrow.version':'0.4.16', combat:'0'});
            assert.throws(() => decode('NEXT2;FollowTheArrow.version=0.4.16;' + escaped + '=0.4.17'));
            assert.throws(() => decode('NEXT2;Unknown\\\\.version=0.4.16'));
            assert.throws(() => decode('NEXT2;last\\\\.combat=0'));
            assert.throws(() => decode('NEXT2;FollowTheArrow.version=0\\\\.4.16'));
            for (const input of ['NEXT2|combat=1','NEXT1;combat=1','NEXT3;combat=1',
                'NEXT2;combat=1|hidden=0','NEXT2;combat=1;combat=0','NEXT2;','NEXT1','x'.repeat(4097),
                'NEXT1|combat=1|combat=0','NEXT1|character=someone','NEXT1|combat=oops',
                'NEXT1|RXPGuides.version=someone','NEXT1|__proto__=1']) {
                assert.throws(() => decode(input));
            }
        """], cwd=addon.ROOT, check=True)
