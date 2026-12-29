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

    def test_distribution_includes_core_license_and_library_notices(self):
        with ZipFile(self.archive) as z:
            self.assertEqual(z.read('QuestTargets/LICENSE'), (addon.ROOT / 'LICENSE').read_bytes())
            self.assertTrue(z.read('QuestTargets/Libs/NOTICE.txt').strip())

    def test_one_way_dependency_only_in_alpha(self):
        with ZipFile(self.archive) as z:
            toc = z.read('QuestTargets/QuestTargets.toc').decode()
            self.assertIn('## OptionalDeps: NextConnect, QuestieDB\n', toc)
            self.assertNotIn('## Dependencies:', toc)
            self.assertIn('## Version: 2.0.0-alpha.13\n', toc)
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
            self.assertEqual(["NextConnect", "QuestieDB"], deps)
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

    def warm_start(self):
        lua = client()
        lua.execute((addon.ROOT / 'tests/next_connect_mock.lua').read_text())
        load_core(lua, self.archive)
        lua.execute("""
            version="2.0.0-alpha.13"
            GetAddOnMetadata=function(_, key) if key=="Version" then return version end end
            QuestTargetsDB={language="deDE"}
            QuestTargetsNewsDB={onboarding="done",showAutomatic=false,seenVersion="1.9.20"}
            function visible() return QuestTargetsConnectWelcome and QuestTargetsConnectWelcome:IsVisible() end
        """)
        return lua

    def test_welcome_reaches_direct_upgrades_and_players_who_read_the_preview(self):
        for preview in (None, 'pre2-connect-v1'):
            for auto in (False, True):
                with self.subTest(preview=preview, auto=auto):
                    self.warm_start().execute("""
                        local news=QuestTargetsNewsDB
                        local before,automatic=...
                        news.connectNoticeSeen,news.showAutomatic=before,automatic
                        boot(); flush()
                        assert(visible() and not QuestTargetsPatchNotes)
                        local w=QuestTargetsConnectWelcome
                        assert(not news.connectWelcomeSeen and w.ok.template=="UIPanelButtonTemplate")
                        assert(w.ready:GetText():find("Next! Connect",1,true))
                        assert(w.hint:GetText():find("/qt 2.0",1,true))
                        w.ok.scripts.OnClick()
                        assert(not visible() and news.connectWelcomeSeen==version)
                        assert(news.connectNoticeSeen==before and news.showAutomatic==automatic)
                        assert(news.seenVersion=="1.9.20")
                        event("PLAYER_ENTERING_WORLD"); tick(); flush()
                        assert(not visible() and not QuestTargetsPatchNotes)
                        SlashCmdList.QUESTTARGETS("2.0")
                        assert(visible())
                        w.scripts.OnKeyDown(w,"ESCAPE")
                        assert(not visible())
                    """, preview, auto)

    def test_welcome_account_acknowledgment_does_not_disable_future_patch_notes(self):
        for update in (False, True):
            self.warm_start().execute("""
                QuestTargetsNewsDB.connectWelcomeSeen=version
                QuestTargetsNewsDB.showAutomatic=true
                local update=...
                if update then version="2.0.1" end
                boot(); flush(); tick()
                assert(not visible())
                assert((QuestTargetsPatchNotes and QuestTargetsPatchNotes:IsShown() or false)==update)
            """,update)

    def test_welcome_waits_for_world_input_popups_and_combat_without_early_ack(self):
        self.warm_start().execute("""
            event("ADDON_LOADED","QuestTargets"); event("PLAYER_LOGIN"); flush()
            assert(not visible())
            event("PLAYER_ENTERING_WORLD"); tick(); assert(not visible())
            local editing,popup=true,true
            GetCurrentKeyBoardFocus=function() if editing then return UIParent end end
            StaticPopup_IsAnyDialogShown=function() return popup end
            event("VARIABLES_LOADED"); tick(); assert(not visible())
            popup=false; tick(); assert(not visible())
            editing=false; combat=true; tick(); assert(not visible())
            combat=false; event("PLAYER_REGEN_ENABLED"); tick(); assert(visible())
            combat=true; event("PLAYER_REGEN_DISABLED")
            assert(not visible() and not QuestTargetsNewsDB.connectWelcomeSeen)
            event("PLAYER_LEAVING_WORLD")
            combat=false; event("PLAYER_REGEN_ENABLED"); tick(); assert(not visible())
            event("PLAYER_ENTERING_WORLD"); tick()
            assert(visible() and not QuestTargetsNewsDB.connectWelcomeSeen)
            QuestTargetsConnectWelcome.close.scripts.OnClick()
            assert(QuestTargetsNewsDB.connectWelcomeSeen==version)
        """)

    def test_forever_welcome_waits_for_database_notice_including_manual_open(self):
        for manual in (False, True):
            with self.subTest(manual=manual):
                self.warm_start().execute("""
                    GetBuildInfo=function() return "1.60.1", "", "", 16001 end
                    QuestTargetsSettingsDB={preferences={language="deDE"}}
                    NS.Database.HasProvider=function() return false end
                    NS.Core.IsRetail=function() return false end
                    prepareBindingPopups()
                    InputUtil={IsGamepadUIEnabled=function() return true end}
                    boot();flush()
                    if ... then SlashCmdList.QUESTTARGETS("2.0") end
                    local db=assert(NS.UI.databaseNotice, "missing Forever notice")
                    assert(db:IsVisible() and not bindingPopup and not visible())
                    event("PLAYER_STARTED_MOVING");tick()
                    assert(not db:IsVisible() and visible())
                    assert(not QuestTargetsNewsDB.connectWelcomeSeen)
                """, manual)

    def test_forever_legacy_preferences_wait_for_database_before_welcome(self):
        self.warm_start().execute("""
            GetBuildInfo=function() return "1.60.1", "", "", 16001 end
            NS.Database.HasProvider=function() return false end
            prepareBindingPopups()
            StaticPopup_IsAnyDialogShown=function() return bindingPopup and bindingPopup.shown end
            boot();flush()
            local notice=assert(NS.UI.databaseNotice)
            assert(notice:IsVisible() and not bindingPopup and not visible())
            notice.ok.scripts.OnClick();tick()
            assert(bindingPopup.which=="QUESTTARGETS_SHARE_SETTINGS" and not visible())
            StaticPopup_Hide(bindingPopup.which);tick()
            assert(visible())
        """)

    def test_forever_connect_recovery_is_separate_from_gamepad_popups(self):
        for state in ("missing", "incompatible", "disabled"):
            with self.subTest(state=state):
                lua = client()
                lua.execute("""
                    mode=...
                    GetBuildInfo=function() return "1.60.1", "", "", 16001 end
                    InputUtil={IsGamepadUIEnabled=function() return true end}
                    if mode=="incompatible" then NextConnectAPI={apiMajor=2} end
                    UnitGUID=function() return "Player-123" end
                    C_AddOns={DoesAddOnExist=function() return mode~="missing" end,
                        GetAddOnEnableState=function() return enabled and 2 or 0 end,
                        EnableAddOn=function() enabled=true end}
                """,state)
                load_core(lua,self.archive)
                lua.execute("""
                    prepareBindingPopups()
                    combat=true;boot()
                    assert(not bindingPopup and not NS.UI.connectNotice)
                    combat=false;event("PLAYER_REGEN_ENABLED")
                    assert(not bindingPopup and not NS.app and not enabled)
                    local notice=assert(NS.UI.connectNotice)
                    assert(notice:IsVisible() and notice.action:IsShown()==(mode=="disabled"))
                    event("PLAYER_STARTED_MOVING")
                    assert(not notice:IsVisible() and not enabled)
                    SlashCmdList.QUESTTARGETS("")
                    assert(notice:IsVisible())
                    if mode=="disabled" then
                        combat=true;notice.action.scripts.OnClick()
                        assert(not enabled and not reloaded)
                        combat=false;notice.action.scripts.OnClick()
                        assert(enabled and reloaded)
                    end
                """)

    def test_welcome_follows_tutorial_and_database_prompt(self):
        self.warm_start().execute("""
            QuestTargetsDB=nil; QuestTargetsNewsDB=nil
            prepareBindingPopups()
            StaticPopup_IsAnyDialogShown=function() return bindingPopup and bindingPopup.shown end
            NS.Database.HasProvider=function() return false end
            NS.Core.IsRetail=function() return false end
            boot()
            assert(bindingPopup.which=="NEXT_INTRO_INVITATION" and not visible())
            StaticPopup_Hide(bindingPopup.which); tick()
            assert(bindingPopup.which=="QUESTTARGETS_MISSING_QUESTIEDB" and not visible())
            StaticPopup_Hide(bindingPopup.which); tick()
            assert(visible())
        """)

    def test_announcement_returns_to_the_same_inventory_page_without_acknowledging(self):
        self.warm_start().execute("""
            local reads=0
            NextConnectAPI.GetIntegrationInventory=function()
                reads=reads+1
                local rows={}
                for i=1,8 do rows[i]={title="Addon"..i,status="installed"} end
                return rows
            end
            QuestTargetsDB.language="enUS"
            boot()
            local w=assert(QuestTargetsConnectWelcome)
            assert(w.more and w.more.template=="UIPanelButtonTemplate")
            assert(w.more:GetText()=="Missed the 2.0 announcement?")
            assert(w.more:GetHeight()==w.ok:GetHeight() and not w.archive)
            w.nextPage.scripts.OnClick()
            local news=QuestTargetsNewsDB
            for _,how in ipairs({"ok","close","escape"}) do
                w.more.scripts.OnClick()
                local a=assert(w.archive)
                assert(a:IsVisible() and not w.more:IsVisible() and not w.rows[1].host:IsVisible())
                assert(not w.nextPage:IsVisible() and not w.mouseWheel)
                assert(w.TitleContainer.TitleText:GetText():find("1.9.23",1,true))
                assert(a.heading:GetText()==NS.L("noticeTitle") and w.ok:GetText()==NS.L("tutorialBack"))
                assert(a.diagram.plugin:GetText()=="Next! for Addon1")
                w.scripts.OnMouseWheel(w,1)
                if how=="escape" then w.scripts.OnKeyDown(w,"ESCAPE")
                else w[how].scripts.OnClick() end
                assert(not a:IsVisible() and w.more:IsVisible() and w.mouseWheel)
                assert(w.page==2 and w.rows[1].host:GetText()=="Addon7" and reads==1)
                assert(not news.connectWelcomeSeen and not news.connectNoticeSeen)
                assert(not a.diagram:GetScript("OnUpdate"))
            end
            w.ok.scripts.OnClick()
            assert(not visible() and news.connectWelcomeSeen==version and not news.connectNoticeSeen)
        """)

    def test_hotfix_history_and_announcement_version_in_all_locales(self):
        self.warm_start().execute("""
            boot()
            for _,lang in ipairs(NS.LANGUAGES) do
                NS.app.db.language=lang
                local versions={}
                for _,note in ipairs(NS.PatchNotesData[lang]) do versions[note.version]=true end
                assert(versions["1.9.21"] and versions["1.9.22"],lang)
                assert(NS.L("welcomeArchive"):find("1.9.23",1,true),lang)
            end
        """)

    def test_archive_survives_suspension_without_replaying_the_login_campaign(self):
        self.warm_start().execute("""
            QuestTargetsNewsDB.connectNoticeSeen="pre2-connect-v1"
            boot()
            local w=QuestTargetsConnectWelcome
            w.more.scripts.OnClick()
            local a=assert(w.archive)
            for _,lang in ipairs(NS.LANGUAGES) do
                NS.app.db.language=lang
                NS.PatchNotes.RefreshLanguage()
                assert(a.heading:GetText()==NS.L("noticeTitle"))
                assert(a.lines[1]:GetText()==NS.L("noticeHello"))
                assert(a.lines[2]:GetText():find("RareScanner",1,true))
                assert(a.today:GetText()==NS.L("noticeToday"))
            end
            combat=true; event("PLAYER_REGEN_DISABLED")
            assert(not visible() and not a.diagram:GetScript("OnUpdate"))
            combat=false; event("PLAYER_REGEN_ENABLED"); tick()
            assert(a:IsVisible() and not w.more:IsVisible())
            NS.PatchNotes.Open(); tick()
            assert(not a:IsVisible() and QuestTargetsPatchNotes:IsShown())
            QuestTargetsPatchNotes.close.scripts.OnClick(); tick()
            assert(a:IsVisible() and not QuestTargetsNewsDB.connectWelcomeSeen)
            w.ok.scripts.OnClick()
            assert(w.more:IsVisible() and w.more:GetText()==NS.L("welcomeMissed"))
            assert(QuestTargetsNewsDB.connectNoticeSeen=="pre2-connect-v1")
            w.ok.scripts.OnClick()
            SlashCmdList.QUESTTARGETS("2.0")
            assert(w.more:IsVisible() and not a:IsVisible())
        """)

    def test_welcome_read_only_inventory_and_live_language(self):
        self.warm_start().execute("""
            local reads=0
            NextConnectAPI.GetIntegrationInventory=function()
                reads=reads+1
                return {{title="Questie",status="missing"}, {title="RestedXP",status="active"},
                    {title="RareScanner",status="disabled"}, {title="QuestieDB",status="builtin"},
                    {title="WoW-Pro Guides",status="installed"}, {title="ItemTree",status="unknown"}}
            end
            boot()
            local w=assert(QuestTargetsConnectWelcome)
            assert(w.rows and #w.items==6 and not w.nextPage:IsShown())
            assert(w.rows[1].host:GetText()=="Questie")
            assert(w.rows[1].plugin:GetText()=="NEXT! for Questie")
            assert(w.rows[4].plugin:GetText()=="—")
            assert(w.rows[5].plugin:GetText()=="NEXT! for WoW-Pro Guides")
            event("ZONE_CHANGED"); tick(); flush()
            for _,language in ipairs(NS.LANGUAGES) do
                NS.app.db.language=language
                NS.PatchNotes.RefreshLanguage()
                assert(w.heading:GetText()==NS.L("welcomeTitle"))
                assert(w.heading:GetText():find("2.0",1,true))
                for i,key in ipairs({"Missing","Active","Disabled","Builtin","Installed","Unknown"}) do
                    local row=w.rows[i]
                    assert(row.status:GetText()==NS.L("welcome"..key))
                    assert(not row.host.scripts.OnClick and not row.plugin.scripts.OnClick)
                end
            end
            assert(reads==1)
        """)

    def test_welcome_unknown_old_companion_or_empty_inventory(self):
        self.warm_start().execute("""
            boot()
            local w=assert(QuestTargetsConnectWelcome)
            for _,api in ipairs({function() error("unavailable") end,
                function() return {{title="|Hfake",status="missing"}} end, false}) do
                w.ok.scripts.OnClick()
                NextConnectAPI.GetIntegrationInventory=api
                SlashCmdList.QUESTTARGETS("2.0")
                assert(visible() and not w.rows[1].host:IsShown())
                assert(w.explain:GetText()==NS.L("welcomeNoData"))
            end
            w.ok.scripts.OnClick()
            NextConnectAPI.GetIntegrationInventory=function() return {} end
            SlashCmdList.QUESTTARGETS("2.0")
            assert(w.explain:GetText()==NS.L("welcomeEmpty"))
        """)

    def test_welcome_full_catalog_paging_and_single_entry_after_manual_notes(self):
        self.warm_start().execute("""
            local reads=0
            NextConnectAPI.GetIntegrationInventory=function()
                reads=reads+1
                local rows={}
                for i=1,20 do rows[i]={title="Title"..i,status="installed"} end
                return rows
            end
            boot()
            local w=assert(QuestTargetsConnectWelcome)
            assert(w.nextPage:IsShown() and not w.prevPage.enabled and w.pageNumber:GetText()=="1 / 4")
            local height=w:GetHeight()
            w.nextPage.scripts.OnClick(); assert(w.rows[1].host:GetText()=="Title7")
            w.scripts.OnMouseWheel(w,-1); w.scripts.OnMouseWheel(w,-1)
            assert(w.rows[2].host:GetText()=="Title20" and not w.rows[3].plugin:IsShown())
            assert(not w.nextPage.enabled and w:GetHeight()==height and reads==1)
            w.prevPage.scripts.OnClick(); assert(w.rows[1].host:GetText()=="Title13")
            NS.PatchNotes.Open(); tick()
            assert(not visible() and not QuestTargetsNewsDB.connectWelcomeSeen)
            NextConnectAPI.GetIntegrationInventory=function() return {{title="Questie",status="unavailable"}} end
            QuestTargetsPatchNotes.close.scripts.OnClick()
            tick()
            assert(visible() and w.rows[1].plugin:GetText()=="NEXT! for Questie")
            assert(w.rows[1].status:GetText()==NS.L("welcomeUnavailable"))
            assert(not w.rows[2].host:IsShown() and not w.nextPage:IsShown())
            w.scripts.OnKeyDown(w,"ESCAPE")
            assert(not visible() and QuestTargetsNewsDB.connectWelcomeSeen==version)
        """)

    def test_missing_connect_shows_help_once_and_leaves_existing_profile_intact(self):
        lua = client()
        load_core(lua, self.archive)
        lua.execute("""
            prepareBindingPopups()
            QuestTargetsDB={focusQuestID=12,language="deDE"}
            QuestTargetsNewsDB={connectNoticeSeen="pre2-connect-v1"}
            combat=true; boot()
            assert(not NS.app and not NextAPI and not bindingPopup)
            assert(not QuestTargetsConnectWelcome and not QuestTargetsNewsDB.connectWelcomeSeen)
            combat=false; event("PLAYER_REGEN_ENABLED")
            assert(bindingPopup and bindingPopup.text:find("Next! Connect") and bindingPopup.text:find("/reload"))
            assert(not StaticPopupDialogs[bindingPopup.which].OnAccept and #messages==1)
            StaticPopup_Hide(bindingPopup.which)
            event("PLAYER_ENTERING_WORLD"); event("PLAYER_REGEN_ENABLED")
            assert(#messages==1 and not bindingPopup.shown)
            SlashCmdList.QUESTTARGETS("")
            assert(bindingPopup.shown and not NS.UI.master and not reloaded)
            assert(QuestTargetsDB.focusQuestID==12 and not QuestTargetsDB.autoTargets)
            assert(QuestTargetsNewsDB.connectNoticeSeen=="pre2-connect-v1")
        """)

    def test_disabled_connect_enable_requires_click_and_verified_success(self):
        for result in ('success', 'failure', 'combat', 'unchanged'):
            with self.subTest(result=result):
                lua = client()
                load_core(lua, self.archive)
                lua.execute("""
                    prepareBindingPopups()
                    local mode,enabled,clicks=...,false,0
                    UnitGUID=function(u) if u=="player" then return "Player-123" end end
                    C_AddOns={DoesAddOnExist=function(n) return n=="NextConnect" end,
                        GetAddOnEnableState=function(n,who) if who~="Player-123" then return 1 end return enabled and 2 or 0 end,
                        EnableAddOn=function(n,who)
                            assert(n=="NextConnect" and who=="Player-123")
                            clicks=clicks+1
                            if mode=="failure" then error("denied") end
                            enabled=mode=="success"
                        end}
                    boot()
                    assert(bindingPopup and clicks==0 and not reloaded)
                    assert(StaticPopupDialogs[bindingPopup.which].button1:find("Next! Connect"))
                    combat=mode=="combat"
                    acceptBindingPopup()
                    assert(clicks==(combat and 0 or 1))
                    assert((not not reloaded)==(mode=="success"))
                """, result)

    def test_incompatible_connect_offers_update_instead_of_enable(self):
        lua = client()
        lua.execute("NextConnectAPI={apiMajor=2}")
        load_core(lua, self.archive)
        lua.execute("""
            prepareBindingPopups()
            boot()
            assert(bindingPopup.text:find("aktualisiere") and not StaticPopupDialogs[bindingPopup.which].OnAccept)
            assert(not NextAPI and not NS.app)
        """)
