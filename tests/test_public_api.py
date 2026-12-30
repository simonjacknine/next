"""E02 contract against a test-only NextConnect peer and the real Lua addon."""
import unittest

import test_quest_targets as addon


CONNECT = (addon.ROOT / 'tests/next_connect_mock.lua').read_text(encoding='utf-8')


class ContractTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def connect(self, setup=''):
        self.lua.execute(CONNECT)
        self.lua.execute(setup)
        self.lua.execute('event("ADDON_LOADED", "NextConnect")')

    def test_waiting_peer_and_duplicate_handshake(self):
        self.lua.execute(CONNECT)
        self.lua.execute("""
            assert(not NextAPI and NextConnectAPI.GetEngineStatus()=="WAITING_CORE")
            assert(not NextConnectAPI.GetCapabilities().targetSource)
            event("ADDON_LOADED","QuestTargets")
            assert(NextConnectAPI.GetEngineStatus()=="READY")
            assert(NextAPI.apiMajor==1 and NextAPI.apiMinor==0)
            local major,minor=NextAPI.GetAPIVersion()
            assert(major==1 and minor==0)
            local caps=NextAPI.GetCapabilities()
            caps.targetSource=false
            assert(NextAPI.GetCapabilities().targetSource and not NextAPI.GetCapabilities().trackerOverlay)
            local original=NextAPI
            event("ADDON_LOADED","NextConnect")
            local ok,reason=NextConnectAPI.RegisterEngine({})
            assert(not ok and reason=="DUPLICATE_ENGINE" and NextAPI==original)
            assert(NextAPI.GetIntegrationStatus().state=="READY" and not NS.app.loggedIn)
        """)

    def test_no_connect_and_late_connect(self):
        self.lua.execute('boot(); assert(not NextAPI and NS.UI.master.entry.names.Waldwolf)')
        self.connect('NextConnectAPI.apiMinor=10')
        self.lua.execute('assert(NextAPI and NextAPI.GetIntegrationStatus().state=="READY")')

    def test_incompatible_peers_and_global_collision_never_activate(self):
        for setup in (
            'NextConnectAPI.apiMajor=2', 'NextConnectAPI.apiMinor="10"',
            'NextConnectAPI.GetCapabilities=function() return {} end',
            'NextConnectAPI.GetAPIVersion=function() error("bad version") end',
            'NextConnectAPI.RegisterEngine=function() return true end',
            'NextConnectAPI.RegisterEngine=function() error("rejected") end',
            'NextAPI={existing=true}',
        ):
            with self.subTest(setup=setup):
                self.setUp()
                self.connect(setup)
                self.lua.execute("""
                    assert(NS.EngineAPI.state=="INCOMPATIBLE")
                    assert(not NextAPI or NextAPI.existing)
                    boot()
                    assert(NS.UI.master.entry.names.Waldwolf)
                """)

    def test_candidate_schema_and_deep_copy(self):
        self.lua.execute("""
            local contract=NS.SourceContract
            local location={mapID=1412,x=0,y=1}
            local candidate={entityKind="npc",targetName="Händler",intent="turnin",scope="guide",
                npcID=17,questID=25,priorityHint="primary",knownSpawns={location}}
            local input={status="ready",revision=1,candidates={candidate}}
            local copy=assert(contract.Snapshot(input,"guide"))
            location.x=1
            candidate.targetName="Fake"
            assert(copy.candidates[1].targetName=="Händler" and copy.candidates[1].knownSpawns[1].x==0)
            local secret={}
            issecretvalue=function(x) return rawequal(x,secret) end
            for _,bad in ipairs({"Wolf\\n/run x","/target Wolf","[combat] X","a;b","a|b",
                                 string.rep("a",181),secret, false}) do
                candidate.targetName=bad
                assert(not contract.Snapshot(input,"guide"))
            end
            candidate.targetName="Wolf"
            for key,bad in pairs({intent="macro",entityKind="item",questID=-1,npcID=1.5,
                    knownSpawns={{mapID=1,x=0/0,y=0}},mapID=math.huge,detail=secret,
                    script=function() end,scope="rare",sourceId="spoof",priorityHint=1}) do
                local previous=candidate[key]
                candidate[key]=bad
                assert(not contract.Snapshot(input,"guide"),key)
                candidate[key]=previous
            end
            local function invalid(list)
                assert(not contract.Snapshot({status="ready",candidates=list,revision=1},"guide"))
            end
            invalid({[2]=candidate})
            invalid(setmetatable({candidate},{__index=function() error("must not run") end}))
            invalid({candidate,secret})
            local tooMany={}
            for i=1,65 do tooMany[i]=candidate end
            invalid(tooMany)
            assert(contract.Snapshot({status="ready",candidates={},revision=0},"guide"))
            assert(not contract.Snapshot({status="ready",revision=0},"guide"))
            assert(not contract.Snapshot({status="ready",revision=math.huge,candidates={}},"guide"))
            assert(contract.Snapshot({status="waiting",revision=0},"guide").candidates==nil)
            assert(not contract.Snapshot({status="error",revision=2,candidates={candidate}},"guide"))
        """)

    def test_navigation_contract_is_data_only(self):
        self.lua.execute("""
            local route=NS.SourceContract.Navigation
            local request=assert(route(1412,0.5,0.25,"Fährte"))
            assert(request.mapID==1412 and request.x==0.5 and request.y==0.25 and request.targetName=="Fährte")
            assert(not route(0,0,1,"Wolf") and not route(12,1.1,0,"Wolf"))
            assert(not route(14,0/0,0,"Wolf") and not route(14,1,1,"/run test"))
            assert(not route(14,0,0,"Wolf\\n"))
        """)

    def provider(self):
        self.connect()
        self.lua.execute("""
            api=NextAPI
            reads,revision=0,1
            function mob(name)
                return {scope="guide",intent="kill",entityKind="mob",targetName=name}
            end
            function snapshot(name,rev)
                return {status="ready",revision=rev,candidates={mob(name)}}
            end
            function descriptor(id,reader)
                return {apiMajor=1,minApiMinor=0,logicalSourceId="guide:"..id,scope="guide",
                    capabilities={"targetSource"},GetSnapshot=reader or function(context)
                        assert(NS.app.loggedIn and not combat and context.sourceId=="test."..id)
                        reads=reads+1
                        return snapshot("Falke",revision)
                    end}
            end
            function register(id,reader)
                return assert(api.RegisterTargetSource("test."..id,descriptor(id,reader)))
            end
            function view() return NS.SourceRegistry.GetTargetSnapshot("guide") end
        """)

    def test_public_readers_are_source_scoped(self):
        self.provider()
        self.lua.execute("""
            local a=register("one")
            local b=register("two",function() return snapshot("Other",1) end)
            boot()
            local denied,why=api.GetTargetSnapshot("guide")
            assert(not denied and why=="INVALID_HANDLE")
            assert(not api.GetTargetSnapshot("guide",{}))
            assert(not api.GetTargetSnapshot("quest",a))
            assert(#api.GetIntegrationStatus().sources==0)
            local mine=api.GetTargetSnapshot("guide",a)
            assert(#mine.candidates==1 and mine.candidates[1].targetName=="Falke")
            assert(#mine.sources==1 and #mine.candidates[1].provenance==1)
            assert(api.GetTargetSnapshot(nil,b).candidates[1].targetName=="Other")
            assert(api.UnregisterTargetSource(a) and not api.GetTargetSnapshot(nil,a))
            assert(not api.GetIntegrationStatus(a))
        """)

    def test_registration_contract_and_lifetime(self):
        self.provider()
        self.lua.execute("""
            local d=descriptor("first")
            local handle=assert(api.RegisterTargetSource("test.first",d))
            d.GetSnapshot=function() error("changed after registration") end
            local function rejected(id,source,why)
                local h,reason=api.RegisterTargetSource(id,source)
                assert(not h and reason==why,tostring(reason))
            end
            rejected("test.first",descriptor("x"),"DUPLICATE_ID")
            rejected("test.other",descriptor("first"),"DUPLICATE_SOURCE")
            rejected("test.other",descriptor("restedxp"),"DUPLICATE_SOURCE")
            for key,v in pairs({apiMajor=2,minApiMinor=1,capabilities={"trackerOverlay"},
                GetSnapshot=false,scope="invalid",logicalSourceId="",macrotext="/target Wolf"}) do
                local invalid=descriptor("other")
                invalid[key]=v
                assert(not api.RegisterTargetSource("test.other",invalid),key)
            end
            assert(reads==0 and not api.UnregisterTargetSource({}))
            assert(not api.InvalidateSource({}, "guide_step"))
            boot()
            assert(reads==1 and NS.UI.master.entry.names.Falke)
            local generation=view().sources[1].generation
            assert(api.UnregisterTargetSource(handle))
            assert(#view().candidates==0)
            register("first")
            assert(not api.InvalidateSource(handle,"late",3) and not api.UnregisterTargetSource(handle))
            flush()
            assert(reads==2 and view().sources[1].generation>generation)
        """)

    def test_coalescing_cache_and_combat(self):
        self.provider()
        self.lua.execute("""
            boot()
            local logReads=0
            local original=NS.Core.ReadQuests
            NS.Core.ReadQuests=function(...) logReads=logReads+1; return original(...) end
            local h=register("wolf")
            flush()
            assert(reads==1 and logReads==0 and NS.UI.PrepareMaster(NS.app):find("Falke",1,true))
            NS.app:Poll()
            NS.UI.PrepareMaster(NS.app)
            assert(reads==1)
            revision=100
            for i=2,100 do assert(api.InvalidateSource(h,"step",i)) end
            assert(reads==1 and #view().candidates==0 and view().sources[1].pending)
            flush()
            assert(reads==2 and view().sources[1].revision==100 and logReads==0)
            assert(not api.InvalidateSource(h,"late",99))
            combat=true
            event("PLAYER_REGEN_DISABLED")
            revision=101
            assert(api.InvalidateSource(h,"step",101))
            flush()
            assert(reads==2 and view().sources[1].pending)
            assert(api.UnregisterTargetSource(h))
            assert(not api.InvalidateSource(h,"late",102))
            combat=false
            event("PLAYER_REGEN_ENABLED")
            flush()
            assert(reads==2 and not NS.UI.master.entry.names.Falke)
        """)

    def test_status_and_errors_never_reuse_stale_candidates(self):
        self.provider()
        self.lua.execute("""
            local result=snapshot("Fuchs",1)
            local good=register("healthy")
            local host=true
            local d=descriptor("unsteady",function()
                if not result then error("host failed") end
                return result
            end)
            d.IsAvailable=function() return host end
            local h=assert(api.RegisterTargetSource("test.unsteady",d))
            local function change(value,rev)
                result=value
                assert(api.InvalidateSource(h,"update",rev))
                flush()
                assert(reads==1 and NS.UI.master.entry.names.Falke and NS.UI.master.entry.names.Waldwolf)
                return view().sources[2]
            end
            boot()
            assert(NS.UI.master.entry.names.Fuchs)
            host=false
            assert(change(nil,2).status=="unavailable" and not NS.UI.master.entry.names.Fuchs)
            host=true
            assert(change({status="ready",revision=3,candidates={}},3).status=="ready")
            assert(change(snapshot("Stale",2),4).error=="STALE_REVISION")
            assert(change(snapshot("Fuchs",5),5).status=="ready")
            assert(change(nil,6).error=="PROVIDER_ERROR" and not NS.UI.master.entry.names.Fuchs)
            assert(change(snapshot("/run",7),7).error=="INVALID_SNAPSHOT")
            assert(change(nil,8).status=="quarantined")
            assert(not api.InvalidateSource(h,"update",9) and api.UnregisterTargetSource(h))
        """)

    def test_snapshots_and_subscriptions_are_defensive(self):
        self.provider()
        self.lua.execute("""
            local data=snapshot("Fuchs",1)
            data.candidates[1].knownSpawns={{mapID=1412,x=.2,y=.3}}
            local h=register("one",function() return data end)
            register("two",function() return snapshot("fuchs",1) end)
            local calls=0
            api.Subscribe("SOURCE_CHANGED",function() error("listener") end)
            local cancel=assert(api.Subscribe("SOURCE_CHANGED",function(info)
                calls=calls+1
                info.sourceId="fake"
            end,h))
            assert(not api.Subscribe("INVALID",function() end))
            boot()
            data.candidates[1].knownSpawns[1].x=0
            local copy=view()
            assert(calls==2 and #copy.candidates==1 and #copy.candidates[1].provenance==2)
            assert(copy.candidates[1].knownSpawns[1].x==.2)
            copy.candidates[1].knownSpawns[1].x=1
            copy.sources[1].status="forged"
            assert(view().candidates[1].knownSpawns[1].x==.2 and view().sources[1].status=="ready")
            assert(#NS.SourceRegistry.GetTargetSnapshot("rare").candidates==0 and not api.GetTargetSnapshot("bogus",h))
            assert(NS.UI.master.entry.names.Fuchs and not NS.UI.master.entry.names.fuchs)
            assert(api.UnregisterTargetSource(h))
            register("three")
            flush()
            assert(calls==2)
            cancel()
            cancel()
        """)

    def test_descriptor_slots_are_declarative_and_handle_scoped(self):
        self.provider()
        self.lua.execute("""
            local h=register("actions")
            local framesBefore=#frames
            local action={id="jump",scope="guide",slot="master"}
            local ui={id="step",slot="status",label="Step 2"}
            assert(api.RegisterActionContribution(h,action))
            assert(not api.RegisterActionContribution(h,action))
            assert(api.RegisterUIContribution(h,ui))
            assert(not api.RegisterUIContribution({},ui))
            assert(not api.RegisterActionContribution(h,{id="run",scope="rare",slot="master"}))
            assert(not api.RegisterActionContribution(h,{id="cmd",scope="guide",slot="master",macrotext="/run bad"}))
            assert(not api.RegisterUIContribution(h,{id="bad",slot="status",label="A",script=function() end}))
            ui.label="changed"
            assert(reads==0 and #frames==framesBefore)
            boot()
            local record=api.GetIntegrationStatus(h).sources[1]
            assert(record.ui[1].label=="Step 2" and record.actions[1].id=="jump")
            record.ui[1].label="mutated"
            assert(api.GetIntegrationStatus(h).sources[1].ui[1].label=="Step 2")
            assert(api.UnregisterTargetSource(h))
            assert(#api.GetIntegrationStatus().sources==0 and not api.RegisterUIContribution(h,ui))
        """)

    def test_stale_callback_and_work_budget(self):
        self.provider()
        self.lua.execute("""
            local old
            old=register("again",function()
                assert(api.UnregisterTargetSource(old))
                return snapshot("Ghost",1)
            end)
            for i=1,9 do register("n"..i) end
            boot()
            assert(reads==3 and not NS.UI.master.entry.names.Ghost)
            flush()
            flush()
            assert(reads==9 and #view().sources==9)
            local fresh=register("again")
            assert(fresh~=old and not api.InvalidateSource(old,"change",2))
            flush()
            assert(reads==10 and not NS.UI.master.entry.names.Ghost)
        """)

    def test_only_changed_sources_resolve_maps_and_clicks_use_cached_positions(self):
        self.provider()
        self.lua.execute("""
            local projections=0
            NS.Proximity.MapPoint=function(id,x,y)
                if id==777 then projections=projections+1 end
                return {continent=1,x=x,y=y,mapID=id}
            end
            local function mapped()
                local s=snapshot("Biber",1)
                s.candidates[1].knownSpawns={{mapID=777,x=.55,y=.66}}
                return s
            end
            register("mapped",mapped)
            local other=register("other")
            boot()
            assert(projections==1)
            assert(api.InvalidateSource(other,"step",2))
            NS.UI.PrepareMaster(NS.app)
            assert(projections==1 and not NS.UI.master.entry.names.Falke)
            revision=2
            flush()
            assert(projections==1 and NS.UI.master.entry.names.Falke)
            NS.app.db.masterAllModules=false
            NS.TargetActions.Sync(NS.app)
            assert(not NS.UI.master.entry.names.Biber and NS.UI.master.entry.names.Waldwolf)
        """)

    def test_pending_revision_survives_combat_and_unchanged_sources_do_not_starve(self):
        self.provider()
        self.lua.execute("""
            local h=register("combat")
            boot()
            event("PLAYER_REGEN_DISABLED")
            combat=true
            assert(api.InvalidateSource(h,"step",3))
            assert(not api.InvalidateSource(h,"late",2))
            flush()
            assert(reads==1 and view().sources[1].pending)
            revision=3
            combat=false
            event("PLAYER_REGEN_ENABLED")
            flush()
            assert(reads==2 and view().sources[1].revision==3)
            assert(api.InvalidateSource(h,"same"))
            flush()
            assert(reads==3 and view().sources[1].status=="ready" and NS.UI.master.entry.names.Falke)
        """)

    def test_secret_peer_has_no_handshake_and_no_provider_call_before_ready(self):
        self.connect("""
            issecretvalue=function(x) return rawequal(x,NextConnectAPI) end
        """)
        self.lua.execute('assert(not NextAPI and NS.EngineAPI.state=="INCOMPATIBLE")')
        self.setUp()
        self.connect("""
            local register=NextConnectAPI.RegisterEngine
            NextConnectAPI.RegisterEngine=function(d)
                local h,reason=d.api.RegisterTargetSource("test.early",{})
                assert(not h and reason=="NOT_READY")
                return register(d)
            end
        """)
        self.lua.execute('assert(NextAPI and NextAPI.GetIntegrationStatus().state=="READY")')

    def test_fifo_backlog_and_changed_data_requires_new_revision(self):
        self.provider()
        self.lua.execute("""
            local handles={}
            local name="Kranich"
            for i=1,4 do handles[i]=register("first"..i) end
            local tail=register("tail",function() return snapshot(name,1) end)
            boot()
            revision=2
            for _,h in ipairs(handles) do assert(api.InvalidateSource(h,"step",revision)) end
            flush()
            assert(NS.UI.master.entry.names.Kranich)
            flush()
            name="Bad"
            assert(api.InvalidateSource(tail,"check"))
            flush()
            assert(view().sources[5].error=="STALE_REVISION" and not NS.UI.master.entry.names.Bad)
        """)

    def test_connect_alone_then_real_toc_on_five_interfaces(self):
        for interface in (11509, 16001, 20506, 50504, 120107):
            with self.subTest(interface=interface):
                lua = addon.LuaRuntime(unpack_returned_tuples=True)
                lua.execute((addon.ROOT / 'tests/quest_targets_mock.lua').read_text(encoding='utf-8'))
                lua.execute('local pin=...; function GetBuildInfo() return "", "", "", pin end', interface)
                lua.execute(CONNECT)
                lua.execute("""
                    assert(NextConnectAPI.GetEngineStatus()=="WAITING_CORE" and not NextAPI)
                    assert(#timers==0 and not NS.app)
                """)
                folder = addon.ROOT / 'QuestTargets'
                for name in (folder / 'QuestTargets.toc').read_text(encoding='utf-8').splitlines():
                    if name.endswith('.lua') and not name.startswith('Libs/'):
                        lua.execute('assert(loadstring(...))("QuestTargets", NS)',
                                    (folder / name).read_text(encoding='utf-8'))
                lua.execute("""
                    event("ADDON_LOADED","QuestTargets")
                    local calls=0
                    local owner=assert(NextAPI.RegisterTargetSource("demo.provider",{
                        apiMajor=1,minApiMinor=0,logicalSourceId="guide:demo",scope="guide",
                        capabilities={"targetSource"},GetSnapshot=function()
                            calls=calls+1
                            return {status="ready",revision=1,candidates={}}
                        end}))
                    flush()
                    assert(calls==0)
                    event("VARIABLES_LOADED")
                    event("PLAYER_LOGIN")
                    event("PLAYER_ENTERING_WORLD")
                    flush()
                    assert(calls==1 and NS.UI.master.entry.names.Waldwolf)
                """)

    def test_slots_and_owned_subscriptions_do_not_invoke_provider_or_rescan(self):
        self.provider()
        self.lua.execute("""
            local h=register("slots")
            local changed,removed=0,0
            local function onSlot() changed=changed+1 end
            api.Subscribe("CONTRIBUTIONS_CHANGED",onSlot,h)
            api.Subscribe("SOURCE_REMOVED",function(data) removed=data.generation end)
            boot()
            local generation=view().sources[1].generation
            assert(api.RegisterUIContribution(h,{id="step",slot="status",label="Heading"}))
            assert(api.RegisterActionContribution(h,{id="find",scope="guide",slot="master"}))
            flush()
            assert(changed==1 and reads==1)
            assert(api.UnregisterTargetSource(h))
            flush()
            assert(removed==generation and not NS.UI.master.entry.names.Falke)
        """)

    def test_native_quest_snapshot_without_third_party_sources(self):
        self.connect()
        self.lua.execute("""
            local function quests() return NS.SourceRegistry.GetTargetSnapshot("quest") end
            assert(quests().sources[1].status=="waiting")
            boot()
            local snapshot=quests()
            assert(snapshot.sources[1].logicalSourceId=="quest:native")
            assert(snapshot.sources[1].status=="ready")
            local found=false
            for _,target in ipairs(snapshot.candidates) do
                if target.targetName=="Waldwolf" then
                    found=true
                    assert(target.scope=="quest" and target.provenance[1].sourceId=="next.quests")
                    target.targetName="corrupted"
                end
            end
            assert(found and #NextAPI.GetIntegrationStatus().sources==0)
            NS.app:Refresh(false)
            assert(quests().revision==snapshot.revision)
            assert(NS.UI.master.entry.names.Waldwolf)
            assert(not NextAPI.RegisterTargetSource("next.quests",{
                apiMajor=1,minApiMinor=0,logicalSourceId="quest:another",scope="quest",
                capabilities={"targetSource"},GetSnapshot=function() end}))
            combat=true
            event("PLAYER_REGEN_DISABLED")
            assert(quests().sources[1].pending and #quests().candidates==0)
            combat=false
            event("PLAYER_REGEN_ENABLED")
            assert(quests().sources[1].status=="ready")
        """)

    def test_removal_between_target_event_and_macro_callback(self):
        import test_quest_targets_master_macro as harness
        harness.MasterMacroTests.mock_macros(self)
        self.provider()
        self.lua.execute("""
            local h=register("wolf")
            boot()
            flush()
            assert(macroBody:find("Falke",1,true))
            local original=EditMacro
            local staleWrites=0
            EditMacro=function(index,name,icon,body)
                if body:find("Falke",1,true) then staleWrites=staleWrites+1 end
                original(index,name,icon,body)
            end
            event("PLAYER_TARGET_CHANGED")
            assert(api.UnregisterTargetSource(h))
            local first=table.remove(timers,1)
            first()
            assert(staleWrites==0 and not macroBody:find("Falke",1,true))
            flush()
        """)

    def test_provider_error_advances_the_revision_floor(self):
        self.provider()
        self.lua.execute("""
            local result=snapshot("First",1)
            local h=register("provider",function() return result end)
            boot()
            result={status="error",revision=5}
            assert(api.InvalidateSource(h,"step"))
            flush()
            assert(view().sources[1].revision==5 and view().sources[1].status=="error")
            result=snapshot("Stale",3)
            assert(not api.InvalidateSource(h,"late",3))
            assert(api.InvalidateSource(h,"probe"))
            flush()
            assert(not NS.UI.master.entry.names.Stale and view().sources[1].error=="STALE_REVISION")
        """)

    def test_unavailable_can_reconfirm_its_last_snapshot(self):
        self.provider()
        self.lua.execute("""
            local host=true
            local d=descriptor("host")
            d.IsAvailable=function() return host end
            local h=assert(api.RegisterTargetSource("test.host",d))
            boot()
            for i=1,3 do
                host=false
                assert(api.InvalidateSource(h,"probe"))
                flush()
                assert(view().sources[1].status=="unavailable" and not NS.UI.master.entry.names.Falke)
                host=true
                assert(api.InvalidateSource(h,"probe"))
                flush()
                assert(view().sources[1].status=="ready" and NS.UI.master.entry.names.Falke)
            end
        """)

    def test_temporary_projection_failure_recovers_on_same_revision_or_area(self):
        self.provider()
        self.lua.execute("""
            local usable=false
            local count=0
            NS.Proximity.MapPoint=function(id,x,y)
                if id==777 then
                    count=count+1
                    if usable then return {continent=1,x=x,y=y,mapID=id} end
                end
            end
            local function mapped()
                local s=snapshot("Biber",revision)
                s.candidates[1].knownSpawns={{mapID=777,x=.55,y=.66}}
                return s
            end
            local h=register("mapped",mapped)
            boot()
            usable=true
            assert(api.InvalidateSource(h,"map_ready"))
            flush()
            assert(count==2 and NS.UI.master.entry.mapPoints.Biber)
            usable=false
            revision=2
            assert(api.InvalidateSource(h,"step",revision))
            flush()
            assert(not NS.UI.master.entry.mapPoints.Biber)
            usable=true
            event("ZONE_CHANGED_NEW_AREA")
            flush()
            assert(count==4 and NS.UI.master.entry.mapPoints.Biber)
        """)

    def test_cross_source_event_is_queued_and_cycle_is_bounded(self):
        self.provider()
        self.lua.execute("""
            local b=register("b")
            local a=register("a")
            boot()
            local triggered,loop=false,false
            api.Subscribe("SOURCE_CHANGED",function(info)
                if info.sourceId=="test.a" then
                    triggered=api.InvalidateSource(b,"dependent")
                elseif info.sourceId=="test.b" then
                    loop=api.InvalidateSource(a,"feedback")
                end
            end)
            revision=2
            assert(api.InvalidateSource(a,"update",2))
            flush()
            flush()
            flush()
            assert(triggered and not loop and reads==4 and view().sources[1].revision==2)
        """)

    def test_tooltip_only_lists_live_external_sources(self):
        self.provider()
        self.lua.execute("""
            local h=register("guide")
            assert(api.RegisterUIContribution(h,{id="title",slot="status",label="Demo Guide"}))
            boot()
            local function shown()
                return table.concat(NS.TargetSources.MasterModules(NS.app),"|"):find("Demo Guide",1,true)
            end
            assert(shown())
            assert(api.UnregisterTargetSource(h))
            assert(not shown())
        """)

    def test_partial_map_retries_skip_subzones_and_share_the_batch_budget(self):
        self.provider()
        self.lua.execute("""
            local ok,miss=0,0
            NS.Proximity.MapPoint=function(id,x,y)
                if id==777 then
                    if x==0.5 then miss=miss+1; return end
                    ok=ok+1
                    return {continent=1,x=x,y=y,mapID=id}
                end
            end
            local function mapped()
                local s=snapshot("Biber",1)
                s.candidates[1].knownSpawns={{mapID=777,x=.55,y=.66},{mapID=777,x=.5,y=.7}}
                return s
            end
            for i=1,8 do register("n"..i,mapped) end
            boot()
            flush()
            assert(ok==8 and miss==8)
            for i=1,100 do event("ZONE_CHANGED"); flush() end
            assert(ok==8 and miss==8)
            event("ZONE_CHANGED_NEW_AREA")
            flush()
            assert(ok==8 and miss==12)
            flush()
            assert(ok==8 and miss==16)
            event("ZONE_CHANGED_NEW_AREA")
            flush()
            assert(ok==8 and miss==16)
            mockTime=100
            event("ZONE_CHANGED_NEW_AREA")
            flush()
            flush()
            assert(ok==8 and miss==24)
        """)
