"""Build the separate 2.0 development package and run its actual load order."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from zipfile import ZipFile

import test_quest_targets as addon


def pack(out):
    subprocess.run(["pwsh", "-NoProfile", "-File", str(addon.ROOT / "tools/package_quest_targets.ps1"),
                    "-OutputDirectory", str(out), "-ConnectAlpha"], check=True, capture_output=True)
    return next(Path(out).glob("Next-2.0.0-alpha*.zip"))


def client():
    lua = addon.LuaRuntime(unpack_returned_tuples=True)
    lua.execute((addon.ROOT / "tests/quest_targets_mock.lua").read_text())
    return lua


def load_core(lua, archive):
    with ZipFile(archive) as z:
        toc = z.read('QuestTargets/QuestTargets.toc').decode()
        for name in toc.splitlines():
            if name.endswith('.lua') and not name.startswith('Libs/'):
                lua.execute('assert(loadstring(...))("QuestTargets", NS)', z.read('QuestTargets/' + name))


@unittest.skipUnless(shutil.which('pwsh'), 'requires PowerShell')
class AlphaTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        out = tempfile.TemporaryDirectory()
        cls.addClassCleanup(out.cleanup)
        cls.archive = pack(out.name)

    def test_one_way_dependency_only_in_alpha(self):
        with ZipFile(self.archive) as z:
            toc = z.read('QuestTargets/QuestTargets.toc').decode()
            self.assertIn('## Dependencies: NextConnect\n', toc)
            self.assertIn('## Version: 2.0.0-alpha.6\n', toc)
            self.assertTrue(all(f.startswith('QuestTargets/') for f in z.namelist()))
        self.assertNotIn('## Dependencies: NextConnect', (addon.ROOT / 'QuestTargets/QuestTargets.toc').read_text())

    def test_picker_negotiates_before_boot_and_diagnostics_do_not_leak_host_data(self):
        lua = client()
        lua.execute((addon.ROOT / 'tests/next_connect_mock.lua').read_text())
        lua.execute("""
            local register=NextConnectAPI.RegisterEngine
            NextConnectAPI.RegisterEngine=function(descriptor)
                bridge=descriptor.picker
                return register(descriptor)
            end
            function NextConnectAPI.GetPluginStatus(id)
                if id=="jacknine.next.bartender4" then
                    return {state="USER_DISABLED",logicalSourceId="launcher:bartender4",hostVersion="4.19.3"}
                elseif id=="jacknine.next.shortestpathforever" then
                    return {state="ACTIVE",logicalSourceId="navigation:shortestpathforever",hostVersion="private"}
                end
            end
        """)
        load_core(lua,self.archive)
        lua.execute("""
            assert(bridge and bridge.Open and not NextAPI.Navigate)
            boot()
            local snapshot=NS.Diagnostics.FeedbackSnapshot(NS.app)
            assert(snapshot:find(";Bartender4=disabled",1,true))
            assert(snapshot:find(";Bartender4.version=4.19.3",1,true))
            assert(snapshot:find(";ShortestPathForever=active",1,true))
            assert(not snapshot:find("private",1,true))
            local form=NS.Diagnostics.FeedbackFormText(snapshot)
            assert(not form:find("Bartender4") and not form:find("ShortestPathForever"))
            local button=CreateFrame("Button","ExampleButton1",UIParent)
            function button:GetName() return "ExampleButton1" end
            local rows
            local function open()
                return bridge.Open("launcher:bartender4","jacknine.next.bartender4",{
                    GetLaunchers=function() return rows end})
            end
            local service=assert(open())
            assert(not open())
            for _,bad in ipairs({{{name="ExampleButton1",macro="/cast Example"}},
                {{name="ExampleButton1",direction="left"}},{{name="UIParent"}},
                {[2]={name="ExampleButton1"}},setmetatable({},{})}) do
                rows=bad
                assert(not next(NS.LauncherSource.Read()))
            end
            rows={{name="ExampleButton1",direction="vertical"}}
            assert(NS.LauncherSource.Read()[button]=="qtVerticalDirection")
            service.Close()
            assert(not next(NS.LauncherSource.Read()))
            assert(open())
            service.Close()
            assert(NS.LauncherSource.Read()[button]=="qtVerticalDirection")
        """)

    def test_alpha_delegates_all_host_adapters(self):
        with ZipFile(self.archive) as z:
            toc = z.read('QuestTargets/QuestTargets.toc').decode()
            deps = next(line for line in toc.splitlines() if line.startswith("## OptionalDeps:")).split(": ")[1].split(", ")
            self.assertEqual(["QuestieDB"], deps)
            for host, file in (("Bartender4", "Bartender.lua"), ("ShortestPathForever", "ShortestPath.lua"),
                               ("RareScanner", "RareScanner.lua"), ("SilverDragon", "RareScanner.lua"),
                               ("ItemTree", "ItemTree.lua"), ("Questie", "QuestieTracker.lua"),
                               ("EllesmereUIQuestTracker", "EllesmereTracker.lua"),
                               ("FlareUI", "FlareUITracker.lua"), ("OneMoreQuest", "OneMoreQuestTracker.lua"),
                               ("DaylightUI", "DaylightUITracker.lua"), ("DaylightUI_Quests", "DaylightUITracker.lua"),
                               ("QuestonForever", "QuestonTracker.lua"), ("OpenXP", "OpenXP.lua"),
                               ("RXPGuides", "RestedXP.lua"), ("Polestar", "RestedXP.lua"),
                               ("FollowTheArrow", "RestedXP.lua"), ("Guidelime", "RestedXP.lua"),
                               ("AdventureGuideForever", "AdventureGuide.lua"), ("WoWPro", "WoWPro.lua"),
                               ("WoWPro_Leveling", "WoWPro.lua")):
                self.assertNotIn(host, deps)
                self.assertNotIn(file, toc)
                self.assertNotIn("QuestTargets/" + file, z.namelist())
                self.assertIn(file, (addon.ROOT / 'QuestTargets/QuestTargets.toc').read_text())
        lua = client()
        lua.execute((addon.ROOT / 'tests/next_connect_mock.lua').read_text())
        load_core(lua, self.archive)
        lua.execute("""
            OpenXP={API={version=2,GetTargets=function() error("fallback") end}}
            boot()
            assert(not NS.TargetSources.Watches("RareScanner") and not NS.TargetSources.Watches("SilverDragon"))
            assert(not NS.TargetSources.Watches("ItemTree"))
            assert(not NS.ItemTree.Enabled(NS.app) and not NS.RareScanner.EnabledProvider(NS.app))
            assert(not NS.OpenXP and not NS.QuestieTracker)
            assert(not NS.EllesmereTracker and not NS.FlareUITracker and not NS.OneMoreQuestTracker)
            assert(not NS.DaylightUITracker and not NS.QuestonTracker)
            assert(not next(NS.TargetSources.trackers))
            assert(not NS.RestedXP and not NS.AdventureGuide and not NS.WoWPro)
            assert(not NS.TargetSources.Watches("RXPGuides") and not NS.TargetSources.Watches("WoWPro"))
            assert(not NS.TargetSources.Watches("Questie") and not NS.TargetSources.Watches("OpenXP"))
            assert(NS.UI.master.entry.names.Waldwolf)
        """)

    def test_early_tracker_placement_survives_unchanged_quest_ids(self):
        lua = client()
        lua.execute((addon.ROOT / 'tests/next_connect_mock.lua').read_text())
        load_core(lua,self.archive)
        lua.execute("""
            boot()
            local service, app = NS.ConnectOverlays, NS.app
            local handle = assert(service.Open("tracker:flareui",function() return true end,
                "jacknine.next.flareui"))
            local function draw()
                local visible=service.HasTarget(1,false)
                local row={rowId="test",questID=1,x=400,y=320,size=20}
                assert(service.Update(handle,visible and {row} or {}))
            end
            draw()
            local button=assert(QuestTargetsConnectOverlay1)
            assert(button:IsShown())
            event("QUEST_LOG_UPDATE")
            assert(app.dirty)
            draw()
            flush()
            assert(not app.dirty and button:IsShown() and button.entry.questID==1,
                "the quest update must recover without a second layout event")
            event("QUEST_REMOVED",1)
            draw()
            assert(not button:IsShown() and not button:GetAttribute("macrotext1"))
            quests[1]=nil
            flush()
            assert(not button:IsShown())
        """)

    def test_incompatible_core_never_arms(self):
        for peer in ('nil', '{apiMajor=2}'):
            with self.subTest(peer=peer):
                lua = client()
                lua.execute('NextConnectAPI=' + peer)
                load_core(lua, self.archive)
                lua.execute("""
                    boot()
                    assert(not NS.app and not NextAPI and not NS.UI.master)
                    assert(not SlashCmdList.QUESTTARGETSMASTER)
                    QuestTargets_ToggleTargetTracker()
                    QuestTargets_AddCurrentTarget()
                """)

    def test_legacy_core_never_grants_alpha_overlay_access(self):
        lua = client()
        lua.execute((addon.ROOT / 'tests/next_connect_mock.lua').read_text())
        lua.execute("""
            local register=NextConnectAPI.RegisterEngine
            NextConnectAPI.RegisterEngine=function(descriptor)
                sharedOverlay=descriptor.overlays
                return register(descriptor)
            end
        """)
        root = addon.ROOT / 'QuestTargets'
        for name in (root / 'QuestTargets.toc').read_text().splitlines():
            if name.endswith('.lua') and not name.startswith('Libs/'):
                lua.execute('assert(loadstring(...))("QuestTargets", NS)', (root / name).read_bytes())
        lua.execute('boot(); assert(NextAPI and not sharedOverlay)')

    def test_compatible_peer_enables_native_actions(self):
        lua = client()
        lua.execute((addon.ROOT / 'tests/next_connect_mock.lua').read_text())
        load_core(lua, self.archive)
        lua.execute('boot(); assert(NextAPI and NS.UI.master.entry.names.Waldwolf)')
