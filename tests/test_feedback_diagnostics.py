import json
import shutil
import subprocess
import unittest

import test_quest_targets as addon


class FeedbackDiagnosticsTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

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
            function copy()
                NS.UI.FeedbackLink()
                currentPopup.OnAlt()
                local box={SetText=function(self,text) self.value=text end,
                    SetFocus=function(self) self.focus=true end,
                    HighlightText=function(self) self.selected=true end}
                currentPopup.OnShow({EditBox=box})
                assert(box.focus and box.selected)
                return box.value
            end
        """)
        if not shutil.which('node'):
            self.skipTest('Node.js required for the feedback portal decoder')
        for guided in (False, True):
            with self.subTest(guided=guided):
                if guided:
                    self.lua.execute("guide={RXPFrame={activeSteps={}}, GetCreatureName=function() end}")
                snapshot = self.lua.eval('copy()')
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

    @unittest.skipUnless(shutil.which('node'), 'Node.js required for the feedback portal decoder')
    def test_optional_and_invalid_input(self):
        subprocess.run(['node', '--input-type=module', '-e', """
            import assert from 'node:assert/strict';
            import {decodeNextDiagnostics as decode} from './tools/feedback-diagnostics.mjs';
            assert.equal(decode(''), null);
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
