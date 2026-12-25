"""E01 contracts for the native target engine and bundled sources."""
import unittest

import test_quest_targets as addon
import test_quest_targets_master_macro as harness


class EngineTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_native_fallback_and_personal_duplicates(self):
        self.lua.execute("""
            local base={nameList={"Wolf","Scout"},names={Wolf=true,Scout=true},
                finisherNames={Scout=true},mobCount=1}
            local rank=NS.TargetEngine.Rank
            assert(rank(base,nil,"Quests")==base)
            local personal={"Wolf","Bear","Scout"}
            local entry=rank(base,nil,"Quests",personal)
            assert(entry.mobCount==2 and entry.finisherNames.Scout)
            assert(entry.hostileOnlyNames.Bear and not entry.hostileOnlyNames.Wolf)
            assert(table.concat(entry.nameList,"|")=="Wolf|Bear|Scout")
            assert(rank(base,entry,"Quests",personal)==entry)
            assert(not base.names.Bear and not base.hostileOnlyNames)
        """)

    def test_first_source_preference_and_snapshot_reuse(self):
        self.lua.execute("""
            local rank=NS.TargetEngine.Rank
            local function collect(add,db,x)
                add({"One","Two"},nil,nil,nil,"Two")
                add({"One","Three"},{One=true},nil,{One={{x=x,y=42,continent=0}}},"Three")
            end
            local entry=rank(nil,nil,"Test",nil,collect,10)
            assert(entry.preferredName=="Two" and entry.finisherNames.One)
            assert(table.concat(entry.nameList,"|")=="Two|One|Three")
            assert(rank(nil,entry,"Test",nil,collect,10)==entry)
            assert(rank(nil,entry,"Test",nil,collect,11)~=entry)
            assert(rank(nil,entry,"Test",nil)==nil)
        """)

    def test_order_and_source_switches(self):
        self.lua.execute("""
            local sources=NS.TargetSources
            local base={nameList={"Quest"}, names={Quest=true},finisherNames={}}
            local app={db={}}
            local function first() return {"Guide", "Quest"} end
            local function second() return {"Scout"},{Scout=true} end
            local source={read=first,setting="sampleEnabled"}
            assert(sources.Register("sample",source))
            assert(not sources.Register("sample",{read=second}))
            assert(sources.Get("sample")==source)
            assert(sources.Register("other",{read=second}))
            local function rank()
                return NS.TargetEngine.Rank(base,nil,"Test",nil,sources.Collect,app,base,nil,false)
            end
            local entry=rank()
            assert(table.concat(entry.nameList,"|")=="Guide|Quest|Scout")
            assert(entry.finisherNames.Scout)
            app.db.sampleEnabled=false
            assert(table.concat(rank().nameList,"|")=="Scout|Quest")
            app.db.masterAllModules=false
            assert(rank()==base)
        """)

    def test_empty_rare_result_skips_a_second_lookup(self):
        self.lua.execute("""
            boot()
            local count=0
            NS.RareScanner.SearchEntry=function() count=count+1 end
            local base=NS.UI.master.defaultEntry
            local function collect(result)
                NS.TargetSources.Collect(function() end,nil,NS.app,base,nil,result)
            end
            collect(false)
            collect({nameList={"Rare"}})
            assert(count==0)
            collect(nil)
            assert(count==1)
        """)

    def test_disabled_master_keeps_bound_source_separate(self):
        self.lua.execute("""
            local reads=0
            local rxp={RXPFrame={activeSteps={}}, GetCreatureName=function(id) return id end,
                targeting={GetCurrentTargets=function()
                    reads=reads+1
                    return {},{"GuideWolf"},{}
                end}}
            local lib=LibStub
            LibStub=function(name,...)
                if name=="AceAddon-3.0" then return {GetAddon=function() return rxp end} end
                return lib(name,...)
            end
            QuestTargetsDB={masterAllModules=false}
            boot()
            reads=0
            NS.TargetActions.Sync(NS.app)
            assert(reads==1 and not NS.UI.master.entry.names.GuideWolf)
            local button=NS.TargetSources.Get("restedXP").button
            assert(button.entry.names.GuideWolf and not button.entry.names.Waldwolf)
            NS.app.db.masterAllModules=true
            reads=0
            NS.TargetActions.Sync(NS.app)
            assert(reads==1 and NS.UI.master.entry.names.GuideWolf)
            assert(button==NS.TargetSources.Get("restedXP").button)
        """)

    def test_prepare_probes_late_sources_and_warms_before_reading(self):
        self.lua.execute("""
            local sources=NS.TargetSources
            local trace={}
            local function mark(name) trace[#trace+1]=name end
            assert(sources.Register("late",{
                setting="lateGuide",
                subscribe=function() mark("subscribe") end,
                warm=function() mark("probe"); return true end,
            }))
            local guide=sources.boundSource
            local loaded=false
            guide.available=function() return loaded end
            guide.snapshot=function() mark("read"); return {names={}} end
            NS.Proximity.PrepareNameIndex=function() mark("index") end
            boot()
            trace={}
            NS.TargetActions.Sync(NS.app)
            assert(table.concat(trace,",")=="subscribe,probe,index")
            NS.app.db.lateGuide=false
            loaded=true
            trace={}
            NS.TargetActions.Sync(NS.app)
            assert(table.concat(trace,",")=="subscribe,index,read")
            loaded=false
            trace={}
            NS.TargetActions.Sync(NS.app)
            assert(table.concat(trace,",")=="subscribe")
        """)

    def test_registered_tracker_lifecycle_and_aliases(self):
        self.lua.execute("""
            boot()
            local sources=NS.TargetSources
            for _,name in ipairs({"WoWPro","WoWPro_Leveling","DaylightUI","DaylightUI_Quests",
                "QuestonForever","RXPGuides","RareScanner","SilverDragon","OpenXP","ItemTree"}) do
                assert(sources.Watches(name),name)
            end
            assert(not sources.Watches("unrelated"))
            local trace={}
            local tracker={
                Sync=function(app,idle) assert(app==NS.app and idle); trace[#trace+1]="sync" end,
                UpdateFocusMarks=function(app) assert(app==NS.app); trace[#trace+1]="focus" end,
                Suspend=function() trace[#trace+1]="hide" end,
            }
            assert(sources.RegisterTracker("TestTracker",tracker,"testEnabled"))
            assert(not sources.RegisterTracker("TestTracker",tracker,"testEnabled"))
            NS.TargetActions.Refresh(NS.app,true)
            NS.UI.ToggleFocus(NS.app,{questID=1})
            combat=true
            event("PLAYER_REGEN_DISABLED")
            assert(table.concat(trace,",")=="sync,focus,hide")
        """)

    def test_registered_macro_routes_and_hidden_bar_gaps(self):
        self.lua.execute("""
            boot()
            local actions=NS.TargetActions
            local seen={}
            local function mark(owner)
                return function(app,generation)
                    assert(app==NS.app)
                    seen[#seen+1]=owner..generation
                end
            end
            NS.ItemTree.CompleteMacro=mark("item")
            NS.RareScanner.CompleteMacro=mark("rare")
            NS.MyTargets.CompleteMacro=mark("personal")
            for _,input in ipairs({"i 11","r 22","p 33","x 44","i -3"}) do
                SlashCmdList.QUESTTARGETSMASTER(input)
            end
            assert(table.concat(seen,",")=="item11,rare22,personal33")
            NS.ItemTree.target=nil
            NS.RareScanner.markButton={inBar=true}
            NS.MyTargets.button={inBar=true}
            local placed={}
            actions.PlaceButtons(function(button) placed[#placed+1]=button end)
            assert(#placed==2 and placed[1]==NS.RareScanner.markButton and placed[2]==NS.MyTargets.button)
        """)


class NativeMasterTests(unittest.TestCase):
    def test_native_master_runs_without_restedxp_file(self):
        self.check_master({"RestedXP.lua"})

    def test_native_master_runs_without_any_guide_files(self):
        self.check_master({"RestedXP.lua", "WoWPro.lua", "AdventureGuide.lua", "OpenXP.lua"})

    def check_master(self, omitted):
        for interface in (11509, 20506, 50504, 16001, 120107):
            with self.subTest(interface=interface):
                self.lua = addon.LuaRuntime(unpack_returned_tuples=True)
                self.lua.execute((addon.ROOT / 'tests/quest_targets_mock.lua').read_text(encoding='utf-8'))
                folder = addon.ROOT / 'QuestTargets'
                for name in (folder / 'QuestTargets.toc').read_text(encoding='utf-8').splitlines():
                    if name.endswith('.lua') and not name.startswith('Libs/') and name not in omitted:
                        self.lua.execute('assert(loadstring(...))("QuestTargets", NS)',
                                         (folder / name).read_text(encoding='utf-8'))
                harness.MasterMacroTests.mock_macros(self, interface)
                self.lua.execute("""
                    local loaded={Polestar=true}
                    Polestar={Engine={}}
                    C_AddOns={IsAddOnLoaded=function(name) return loaded[name]==true end}
                    QuestTargetsDB={}
                    boot()
                    assert(not NS.TargetSources.GuideWithoutDatabase(NS.app))
                    loaded.RXPGuides=true
                    NS.UI.UpdateSettings(NS.app)
                    assert(not NS.UI.settings.polestarToggle.enabled)
                    assert(not NS.UI.settings.restedXPHotkey.enabled)
                    NS.app.db.polestarIntegration=false
                    assert(not NS.TargetSources.DatabaseHint(NS.app))
                    assert(not NS.RestedXP)
                    local app,master=NS.app,NS.UI.master
                    assert(master.entry.names.Waldwolf)
                    assert(NS.UI.PrepareMaster(app):find("Waldwolf",1,true))
                    assert(macroBody:find("Waldwolf",1,true))
                    app.db.myTargets={"Scout"}
                    NS.MasterMacro.QueueSync(app,true)
                    assert(not macroBody:find("Scout",1,true))
                    flush()
                    assert(macroBody:find("Scout",1,true))
                    local before,writes=macroBody,edits
                    app.db.myTargets={"Bear"}
                    NS.MasterMacro.QueueSync(app,true)
                    combat=true
                    flush()
                    NS.TargetActions.Sync(app)
                    assert(macroBody==before and writes==edits)
                    combat=false
                    event("PLAYER_REGEN_ENABLED")
                    flush()
                    assert(macroBody:find("Bear",1,true))
                    assert(NS.Diagnostics.FeedbackSnapshot(app))
                """)
