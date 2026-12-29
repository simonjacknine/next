"""Spatial ranking and fallback regressions against the real Lua modules."""
import unittest
import test_quest_targets as addon


class ProximityTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp
    database = addon.QuestTargetsTests.database

    def spatial(self):
        self.database()
        self.lua.execute('''
            LibQuestieDB.flavor.name='Forever'
            LibQuestieDB.Support={Get=function() return {private={
                areaIdToUiMapId='return {[215]=1412,[99]=999}'}} end}
            px,py,mapID=0.5,0.5,1412
            function CreateVector2D(x,y) return {x=x,y=y} end
            C_Map={GetBestMapForUnit=function() return mapID end,
                GetPlayerMapPosition=function() return {x=px,y=py} end,
                GetWorldPosFromMapPos=function(id,p)
                    return id==999 and 2 or 1,{x=p.x*1000,y=p.y*1000}
                end}
            records.Npc[10].spawns={[215]={{80,50},{51,50}}}
            records.Npc[11].spawns={[215]={{70,50}}}
            records.Npc[12].spawns={[99]={{50,50}}}
            reads=0
            local get=LibQuestieDB.Npc.Get
            LibQuestieDB.Npc.Get=function(id,key)
                if key=='spawns' then reads=reads+1 end
                return get(id,key)
            end
        ''')


    def test_zone_lookup_handles_numeric_overrides_and_rejects_malformed_maps(self):
        self.spatial()
        self.lua.execute(r"""
            local p, db = NS.Proximity, LibQuestieDB
            local function parse(source)
                db.Support={Get=function() return {private={areaIdToUiMapId=source,
                    areaIdToUiMapIdOverride="return {[99]=0; [51]=1412 }"}} end}
                p.Register(db,10,'Wolf')
                p.Sample()
                p.Distance('Wolf')
                return p.maps
            end
            local m=parse("return { [215]=1412; -- zone\n [99] = 999, [0]=0,  }")
            assert(m[215]==1412 and m[99]==0 and m[0]==0 and m[51]==1412)
            for _,bad in ipairs({"[1]=7 [2]=8","[1]=7,,","[1]=7, f()","[1]=7, [2]=8.0"}) do
                assert(not parse("return {"..bad.."}")[1])
            end
        """)

    def test_map_specific_spawns_leave_other_maps_and_quest_retries_alone(self):
        self.spatial()
        self.lua.execute("""
            local p, db = NS.Proximity, LibQuestieDB
            local world = C_Map.GetWorldPosFromMapPos
            local other, unavailable = 0, true
            C_Map.GetWorldPosFromMapPos=function(id,pos)
                if id==999 then other=other+1 end
                if unavailable and pos.x==.51 then return end
                return world(id,pos)
            end
            records.Npc[10].spawns[99]={{51,50}}
            p.Register(db,10,'Wolf')
            p.Sample()
            assert(not p.NpcMapPoints(db,10,1412), 'a partial projection must be retried')
            assert(other==0 and not p.incompletePoints[10] and not p.points[10])
            assert(not p.NpcMapPoints(db,12345,1412) and not p.retryAt)
            unavailable=false
            assert(#p.NpcMapPoints(db,10,1412)==2 and other==0)
            assert(p.Distance('Wolf')==100 and other==1, 'normal quest lookup stays independent')
            assert(reads==2, 'one lookup per ID')
        """)

    def test_spawn_projection_skips_other_continents_and_retries_after_travel(self):
        self.spatial()
        self.lua.execute('''
            local p = NS.Proximity
            local world = C_Map.GetWorldPosFromMapPos
            local foreign = 0
            C_Map.GetWorldPosFromMapPos=function(id,pos)
                if id==999 then foreign=foreign+1 end
                return world(id,pos)
            end
            records.Npc[10].spawns[99]={{51,50},{55,56},{65,52},{70,52}}
            p.Register(LibQuestieDB,10,'Waldwolf')
            p.Sample()
            assert(p.Distance('Waldwolf')==100)
            assert(foreign==1, 'only classify the other map once')
            mapID=999
            p.Sample()
            assert(p.Distance('Waldwolf')==100, 'project actual spawns after travel')
        ''')

    def test_guide_buttons_rank_stoley_ahead_of_mobs_and_resample_on_click(self):
        for provider in ('restedxp', 'polestar'):
            with self.subTest(provider=provider):
                self.setUp()
                self.spatial()
                self.lua.globals().testProvider = provider
                self.lua.execute("""
                    records.Npc[7881]={name='Stoley',spawns={[215]={{52,50}}}}
                    records.Npc[5616]={name='Dieb der Wüstenläufer',spawns={[215]={{80,50}}}}
                    LibQuestieDB.Npc.IdsByName=function(name)
                        if name=='Stoley' then return {7881} end
                        if name=='Dieb der Wüstenläufer' then return {5616} end
                    end
                    local rxp={RXPFrame={activeSteps={}},GetCreatureName=function(id) return id end,
                        targeting={GetCurrentTargets=function()
                            return {'Stoley'},{'Dieb der Wüstenläufer'},{}
                        end}}
                    local lib=LibStub
                    LibStub=function(name) if name=='AceAddon-3.0' then
                        return {GetAddon=function() return rxp end}
                    else return lib(name) end end
                    Polestar={Engine={GetStepIndex=function() return 1 end,GetStepView=function()
                        return {goals={
                            {t='kill',status='active',npc=5616,npcName='Dieb der Wüstenläufer'},
                            {t='turnin',status='pending',npc=7881,npcName='Stoley'},
                        }}
                    end}}
                    QuestTargetsDB={restedXPIntegration=testProvider=='restedxp',
                        polestarIntegration=testProvider=='polestar'}
                    quests={}
                    boot()
                    for _,button in ipairs({NS.UI.master,NS.RestedXP.button}) do
                        px=0.5
                        button.scripts.PreClick(button,'LeftButton',false)
                        local text=button.attributes.macrotext1
                        local stoley=text:find('/targetexact [noexists] Stoley',1,true)
                        local thief=text:find('/targetexact [noexists] Dieb der Wüstenläufer',1,true)
                        assert(stoley and thief and stoley < thief, 'Stoley must be tried first')
                        assert(button.entry.nameList[1]=='Stoley')
                        px=0.81
                        button.scripts.PreClick(button,'LeftButton',false)
                        assert(button.entry.nameList[1]=='Dieb der Wüstenläufer')
                        assert(#button.attributes.macrotext1 <= NS.Core.MACRO_BYTES)
                    end
                """)

    def test_master_merges_enabled_guide_item_and_rare_sources(self):
        self.spatial()
        self.lua.execute('''
            records.Npc[7881]={name='Stoley',spawns={[215]={{52,50}}}}
            LibQuestieDB.Npc.IdsByName=function(name)
                if name=='Stoley' then return {7881} end
            end
            local rxp={RXPFrame={activeSteps={}},GetCreatureName=function(id) return id end,
                targeting={GetCurrentTargets=function() return {'Stoley'},{},{} end}}
            local lib=LibStub
            LibStub=function(name) if name=='AceAddon-3.0' then
                return {GetAddon=function() return rxp end}
            else return lib(name) end end
            Polestar={Engine={GetStepIndex=function() return 1 end,GetStepView=function()
                return {goals={{t='kill',status='active',npcName='Guide Mob'}}}
            end}}
            QuestTargetsDB={restedXPIntegration=true,polestarIntegration=true}
            boot()
            NS.ItemTree.SearchEntry=function()
                return {nameList={'Item Mob','Stoley'}}
            end
            NS.RareScanner.SearchEntry=function()
                return {nameList={'Local Rare'},mapPoints={['Local Rare']={{continent=1,x=501,y=500}}}}
            end
            local master=NS.UI.master
            master.scripts.PreClick(master,'LeftButton',false)
            local entry=master.entry
            for _,name in ipairs({'Stoley','Guide Mob','Item Mob','Local Rare','Waldwolf'}) do
                assert(entry.names[name], name)
            end
            assert(entry.nameList[1]=='Local Rare' and entry.nameList[2]=='Waldwolf' and entry.nameList[3]=='Stoley')
            local stoley=0
            for _,name in ipairs(entry.nameList) do if name=='Stoley' then stoley=stoley+1 end end
            assert(stoley==1 and entry.finisherNames.Stoley)
            local blue=NS.RestedXP.button
            blue.scripts.PreClick(blue,'LeftButton',false)
            assert(#blue.entry.nameList==1 and blue.entry.name=='Stoley')
            NS.app.db.masterAllModules=false
            master.scripts.PreClick(master,'LeftButton',false)
            assert(master.entry.names.Waldwolf and not master.entry.names.Stoley)
            assert(not master.entry.names['Guide Mob'] and not master.entry.names['Local Rare'])
            assert(not master.entry.names['Item Mob'])
            blue.scripts.PreClick(blue,'LeftButton',false)
            assert(blue.entry.names.Stoley)
            NS.app.db.masterAllModules=true
            master.scripts.PreClick(master,'LeftButton',false)
            assert(master.entry.names.Stoley and master.entry.names['Local Rare'])

        ''')

    def test_mixed_master_keeps_distant_quest_names_on_the_first_page(self):
        for saved in (False, True):
            for personal in (False, True):
                for rxp in (False, True):
                    with self.subTest(saved=saved, personal=personal, rxp=rxp):
                        self.setUp()
                        self.spatial()
                        self.lua.execute(r"""
                            local saved, personal, rxp = ...
                            GetBuildInfo=function() return '1.60.1','71346','',16001 end
                            local mob,other='Junger Waldwolf','Silbermähnenpirscher'
                            records.Npc[21]={name=other,spawns={[215]={{50.2,50}}}}
                            LibQuestieDB.Npc.IdsByName=function(name)
                                if name==other then return {21} elseif name==mob then return {11} end
                            end
                            local guide={RXPFrame={activeSteps={}},GetCreatureName=function(id) return id end,
                                targeting={GetCurrentTargets=function() return {},{mob},{} end}}
                            local lib=LibStub
                            LibStub=function(name,...)
                                if name=='AceAddon-3.0' then return {GetAddon=function() return guide end} end
                                return lib(name,...)
                            end
                            C_Ping={SendMacroPing=function() error('ping must be a macro command') end}
                            QuestTargetsDB={masterAllModules=true,myTargets=saved and {other} or {},
                                myTargetsIntegration=personal,restedXPIntegration=rxp,autoPing=true}
                            boot()
                            SetBindingClick('NUMPAD0','QuestTargetsMaster','LeftButton')
                            local button=NS.UI.master
                            local function click()
                                assert(GetBindingAction('NUMPAD0')=='CLICK QuestTargetsMaster:LeftButton')
                                button.scripts.PreClick(button,'LeftButton',false)
                                local text=button.attributes.macrotext1
                                button.scripts.PostClick(button,'LeftButton',false)
                                assert(#text<=255)
                                return text
                            end
                            assert(not UnitExists('target') and #nameplates==0)
                            local first=click()
                            assert(button.entry.nameList[1]==(personal and saved and other or 'Waldwolf'))
                            assert(first:find('/targetexact [noexists] Waldwolf\n',1,true))
                            assert(first:find('/targetexact [noexists] Junger Waldwolf\n',1,true),first)
                            assert(first:find('/ping [@target,exists,harm,nodead]',1,true))
                            local second=click()
                            assert(second:find('Alter Waldwolf',1,true))
                            if personal and saved then
                                assert(second:find(other,1,true) and not second:find('[noharm]',1,true))
                            end
                            px=.501
                            assert(click()==first,'movement should restart with the objective page')
                            units.target={name=mob}
                            local keep=click()
                            assert(not keep:find('/targetexact',1,true) and NS.Core.lastClick.validCurrent)
                            units.target=nil
                            px=.69
                            plate(mob,'Warme Felle','Wolfsfell: 1/4')
                            assert(click():find(mob,1,true) and NS.Core.lastClick.unit=='nameplate1')
                        """, saved, personal, rxp)

    def test_mixed_master_continues_moving_until_next_search(self):
        for interface, flavor in ((16001,'Forever'), (11509,'Vanilla'), (20506,'TBC'), (50504,'Mists')):
            with self.subTest(interface=interface):
                self.setUp()
                self.spatial()
                self.lua.execute(r"""
                    local interface,flavor=...
                    GetBuildInfo=function() return '', '', '', interface end
                    LibQuestieDB.flavor.name=flavor
                    local other='Silbermähnenpirscher'
                    records.Npc[21]={name=other,spawns={[215]={{50.2,50}}}}
                    LibQuestieDB.Npc.IdsByName=function(name) if name==other then return {21} end end
                    C_Ping={SendMacroPing=function() end}
                    QuestTargetsDB={myTargets={other},autoPing=true}
                    boot()
                    local b=NS.UI.master
                    local function press()
                        b.scripts.PreClick(b,'LeftButton',false)
                        local body=b:GetAttribute('macrotext1')
                        b.scripts.PostClick(b,'LeftButton',false)
                        assert(#body<=255 and not NS.Core.lastClick.unit)
                        return body
                    end
                    local first=press()
                    assert(first:find('Junger Waldwolf',1,true) and not first:find(other,1,true))
                    for i=1,10 do
                        py=.5+.001*i
                        local body=press()
                        assert(b.entry.nameList[1]==other)
                        assert((body:find(other,1,true)~=nil)==(i%2==1),body)
                    end
                    py=.6
                    assert(press():find(other,1,true),'movement must not keep the next page out of reach')
                    px=.51
                    assert(press():find('Junger Waldwolf',1,true) and b.entry.name=='Waldwolf',
                        'a new nearest candidate takes priority even on a short step')
                """,interface,flavor)

    def test_retail_mixed_guide_and_personal_search_resumes_but_restarts_on_map_change(self):
        self.spatial()
        self.lua.execute("""
            GetBuildInfo=function() return '12.1.7','71423','',120107 end
            quests={}
            local rxp={RXPFrame={activeSteps={}},GetCreatureName=function(id) return id end,
                targeting={GetCurrentTargets=function() return {'Dughan'},{},{} end}}
            local lib=LibStub
            LibStub=function(name,...)
                if name=='AceAddon-3.0' then
                    return {GetAddon=function(_,k) if k=='RXPGuides' then return rxp end end}
                end
                return lib(name,...)
            end
            QuestTargetsDB={myTargets={'Bear'}}
            boot()
            local b=NS.UI.master
            local function press()
                b.scripts.PreClick(b,'LeftButton',false)
                local body=b:GetAttribute('macrotext1')
                b.scripts.PostClick(b,'LeftButton',false)
                return body
            end
            local first=press()
            assert(first:find('Dughan',1,true) and not first:find('[noharm]',1,true))
            px=px+.005
            assert(press():find('Bear',1,true))
            mapID=1413
            assert(press()==first)
        """)

    def test_mixed_master_without_distances_keeps_visible_unit_and_turn_in(self):
        for saved in ('Bär','Bergwolf'):
            with self.subTest(saved=saved):
                self.setUp()
                self.lua.execute(r"""
                    local saved=...
                    quests={}
                    for i,name in ipairs({'Bär','Dunkler Wolf','Schwarzer Eber','Waldwolf'}) do
                        quests[i]={questID=i,title='Quest'..i,watched=true, objectives={{type='monster',
                            text=name..' getötet: 2/8',numFulfilled=2,numRequired=8,finished=false}}}
                    end
                    quests[5]={questID=5,title='Rückkehr',ready=true,watched=true,objectives={}}
                    NS.Database.ResolveTurnIns=function() return {Dughan=true} end
                    C_Ping={SendMacroPing=function() end}
                    QuestTargetsDB={myTargets={saved},autoPing=true}
                    boot()
                    local b=NS.UI.master
                    local function press()
                        b.scripts.PreClick(b,'LeftButton',false)
                        local body=b:GetAttribute('macrotext1')
                        b.scripts.PostClick(b,'LeftButton',false)
                        return body
                    end
                    local body=press()
                    assert(body:find('Dughan',1,true) and body:find('Bär',1,true),body)
                    assert(not body:match('Dughan.-%[noharm%]'))
                    if saved=='Bergwolf' then
                        assert((press()..press()):find('Bergwolf',1,true))
                    else
                        assert(b.entry==b.defaultEntry)
                    end
                    plate('Waldwolf','Quest4','Waldwolf getötet: 2/8')
                    assert(press():find('Waldwolf',1,true) and NS.Core.lastClick.unit=='nameplate1')
                """,saved)

    def test_personal_duplicate_does_not_add_unrelated_spawn_ids(self):
        self.spatial()
        self.lua.execute("""
            local duplicate='Alter Waldwolf'
            records.Npc[21]={name=duplicate,spawns={[215]={{50.2,50}}}}
            LibQuestieDB.Npc.IdsByName=function(name)
                if name==duplicate then return {12,21} end
            end
            QuestTargetsDB={myTargets={duplicate}}
            boot()
            local b=NS.UI.master
            for _,enabled in ipairs({true,false,true}) do
                NS.app.db.myTargetsIntegration=enabled
                NS.TargetActions.Sync(NS.app)
                b.scripts.PreClick(b,'LeftButton',false)
                assert(b.entry.name=='Waldwolf',b.entry.name)
                b.scripts.PostClick(b,'LeftButton',false)
            end
        """)

    def test_mixed_master_preserves_distance_when_names_fit_and_respects_callback_budget(self):
        self.spatial()
        self.lua.execute(r"""
            local other='Silbermähnenpirscher'
            records.Npc[21]={name=other,spawns={[215]={{50.2,50}}}}
            LibQuestieDB.Npc.IdsByName=function(name) if name==other then return {21} end end
            quests[2]=nil
            QuestTargetsDB={myTargets={other,'Waldwolf'}}
            boot()
            local b=NS.UI.master
            b.scripts.PreClick(b,'LeftButton',false)
            local full=b.attributes.macrotext1
            assert(#b.entry.nameList==2 and full:find(other,1,true)<full:find('Waldwolf',1,true))
            -- The shorter friendly-safe cleanup now lets both names fit in 170 bytes.
            local first,nextIndex=NS.Core.EntryMacro(b.entry,{},nil,nil,150)
            assert(first:find('Waldwolf',1,true) and not first:find(other,1,true) and #first<=150)
            local second=NS.Core.EntryMacro(b.entry,{},nextIndex,nil,150)
            assert(second:find(other,1,true) and #second<=150)
            assert(NS.Core.EntryMacro(b.entry,{}):find(other,1,true)<full:find('Waldwolf',1,true))
        """)

    def test_mixed_master_does_not_send_nearby_personal_names_to_the_last_page(self):
        self.spatial()
        self.lua.execute("""
            local other='Silbermähnenpirscher'
            records.Npc[21]={name=other,spawns={[215]={{50.2,50}}}}
            LibQuestieDB.Npc.IdsByName=function(name) if name==other then return {21} end end
            QuestTargetsDB={myTargets={other}}
            boot()
            local b=NS.UI.master
            for i=1,10 do
                local name='Distant creature '..i
                b.defaultEntry.names[name]=true
                table.insert(b.defaultEntry.nameList,name)
            end
            b.scripts.PreClick(b,'LeftButton',false)
            local first=b.attributes.macrotext1
            assert(first:find('Waldwolf',1,true) and first:find('Junger Waldwolf',1,true))
            b.scripts.PostClick(b,'LeftButton',false)
            b.scripts.PreClick(b,'LeftButton',false)
            local second=b.attributes.macrotext1
            assert(second:find(other,1,true),'restore distance order once the first page is covered')
        """)

    def test_personal_cleanup_cannot_clear_a_quest_turn_in_npc(self):
        self.lua.execute("""
            quests[2]=nil
            quests[1].ready=true
            NS.Database.ResolveTurnIns=function() return {Dughan=true} end
            QuestTargetsDB={myTargets={'Bear'}}
            boot()
            local b=NS.UI.master
            b.scripts.PreClick(b,'LeftButton',false)
            local first=b.attributes.macrotext1
            assert(first:find('Dughan',1,true) and not first:find('[noharm]',1,true))
            b.scripts.PostClick(b,'LeftButton',false)
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.attributes.macrotext1:find('Bear',1,true))
        """)

    def test_saved_npc_between_two_objectives_keeps_all_three_names_on_a_short_page(self):
        self.lua.execute(r"""
            local entry={name='Dughan',nameList={'Dughan','Bear','Wolf'},names={Dughan=true,Bear=true,Wolf=true},
                fixedOrder=true,distanceOrder=true,finisherNames={Dughan=true},
                personalNames={Bear=true},mixedPersonal=true}
            local body=NS.Core.EntryMacro(entry,{})
            assert(body:find('Dughan',1,true) and body:find('Bear',1,true) and body:find('Wolf',1,true))
            assert(not body:find('[noharm]',1,true))
        """)

    def test_saved_hostile_quest_name_does_not_make_friendly_namesakes_eligible(self):
        self.lua.execute("""
            QuestTargetsDB={myTargets={'Waldwolf','Guard'}}
            boot()
            local b,core=NS.UI.master,NS.Core
            units.target={name='Waldwolf',friendly=true}
            plate('Waldwolf').friendly=true
            assert(b.entry.names.Waldwolf and not core.ValidCurrentTarget(b.entry))
            assert(not core.NextUnit(b.entry,{}))
            local guard=plate('Guard')
            guard.friendly=true
            assert(core.NextUnit(b.entry,{})=='nameplate2')
            units.target=guard
            assert(core.ValidCurrentTarget(b.entry))
            NS.MyTargets.Remove(NS.app,'Guard')
            assert(not core.ValidCurrentTarget(b.entry))
            assert(not core.NextUnit(b.entry,{}))
        """)

    def test_serialized_maps_are_parsed_without_executing_lua(self):
        self.spatial()
        self.lua.execute("""
            local p=NS.Proximity
            loadstring=function() error('Database text must never execute') end
            LibQuestieDB.Support.Get=function() return {private={
                areaIdToUiMapId='return { [215] = 1, -- native zone\\n [99]=999; }',
                areaIdToUiMapIdOverride='return {[215]=1412}'}} end
            p.Register(LibQuestieDB,10,'Waldwolf'); p.Sample()
            assert(p.Distance('Waldwolf')==100)
            assert(p.maps[215]==1412 and p.maps[99]==999)
        """)

    def test_invalid_maps_fail_closed_and_table_maps_still_work(self):
        for value in ('return {[215]=1412}; injected=true',
                      'return {[215]=1412, [99]=unknown()}',
                      'return {[215]=1412 [99]=999}',
                      'return {[215]=-1}',
                      'return {[215]=0/0}'):
            with self.subTest(value=value):
                self.setUp()
                self.spatial()
                self.lua.globals().mapSource=value
                self.lua.execute("""
                    LibQuestieDB.Support.Get=function() return {private={
                        areaIdToUiMapId=mapSource,
                        areaIdToUiMapIdOverride={[99]=999}}} end
                    NS.Proximity.Register(LibQuestieDB,10,'Waldwolf')
                    NS.Proximity.Sample(); NS.Proximity.Distance('Waldwolf')
                    assert(NS.Proximity.maps[215]==nil, 'Accepted malformed map')
                    assert(NS.Proximity.maps[99]==999 and not injected)
                """)

    def test_classic_era_keeps_native_spawn_coordinates(self):
        self.spatial()
        self.lua.execute('''
            function GetBuildInfo() return '1.15.9','69722','',11509 end
            LibQuestieDB.flavor.name='Vanilla'
            LibQuestieDB.EraToForever=function() error('Classic must not convert coordinates to Forever') end
            NS.Proximity.Register(LibQuestieDB,10,'Local mob')
            NS.Proximity.Sample()
            assert(NS.Proximity.Distance('Local mob')==100)
        ''')

    def test_nearest_spawn_roles_unknown_and_cache(self):
        self.spatial()
        self.lua.execute('''
            local p=NS.Proximity
            for _,id in ipairs({10,11,12}) do p.Register(LibQuestieDB,id,records.Npc[id].name) end
            p.Sample()
            local e={name='x',names={},nameList={'Unknown','Junger Waldwolf','Waldwolf','Alter Waldwolf'},
                mobCount=3,finisherNames={['Alter Waldwolf']=true}}
            p.Order(e)
            assert(table.concat(e.nameList,'|')=='Waldwolf|Junger Waldwolf|Unknown|Alter Waldwolf')
            assert(p.Distance('Waldwolf')==100) -- nearest of both spawn points, squared yards
            assert(p.Distance('Alter Waldwolf')==nil) -- different continent
            local rev=p.revision
            assert(not p.Sample()); assert(p.revision==rev)
            px=0.7; assert(p.Sample()); p.Order(e)
            assert(e.nameList[1]=='Junger Waldwolf')
            for i=1,20 do p.Order(e); p.Register(LibQuestieDB,10,'Waldwolf') end
            assert(reads==3)
            C_Map.GetPlayerMapPosition=function() return nil end
            assert(p.Sample()); assert(p.Distance('Waldwolf')==nil)
            p.Order(e); assert(#e.nameList==4)
        ''')

    def test_unknown_and_distant_candidates_eventually_in_short_macros(self):
        self.spatial()
        self.lua.execute('''
            NS.Proximity.Register(LibQuestieDB,10,'Waldwolf')
            NS.Proximity.Sample()
            local e={name='x',refs={},names={Waldwolf=true},nameList={'Waldwolf'},mobCount=1,finisherNames={}}
            for i=1,15 do local name='Unbekanntes Questziel '..i
                e.names[name]=true; e.nameList[#e.nameList+1]=name; e.mobCount=e.mobCount+1 end
            local seen,state={},{}
            for i=1,30 do
                local macro=NS.Core.ClickMacro(e,{}, {autoMark=true,markerIcon=8},state)
                assert(#macro<=255)
                if i==1 then assert(macro:find('Waldwolf',1,true)) end
                for _,name in ipairs(e.nameList) do if macro:find(name..'\\n',1,true) then seen[name]=true end end
            end
            for _,name in ipairs(e.nameList) do assert(seen[name],name) end
        ''')

    def test_non_master_click_restarts_name_search_after_small_move_without_waiting_for_poll(self):
        self.spatial()
        self.lua.execute('''
            local p, core = NS.Proximity, NS.Core
            p.Register(LibQuestieDB,10,'Waldwolf')
            local entry={name='Waldwolf',refs={},names={Waldwolf=true},nameList={'Waldwolf'},mobCount=8}
            for i=1,7 do
                local name='Unbekanntes Questziel '..i
                entry.names[name]=true
                entry.nameList[#entry.nameList+1]=name
            end
            local state={}
            local first=core.ClickMacro(entry,{}, {},state)
            assert(first:find('Waldwolf',1,true), 'the closest target should be on the first page')
            assert(core.ClickMacro(entry,{}, {},state)~=first, 'stationary clicks should advance the page')
            px=.505
            assert(core.ClickMacro(entry,{}, {},state)==first, 'movement should restart the first page')
            assert(p.position.x==505, 'the click should read the current position')
        ''')

    def test_visible_target_beats_spawn_estimate_and_mob_beats_finisher(self):
        self.spatial()
        self.lua.execute('''
            NS.Proximity.Register(LibQuestieDB,10,'Waldwolf'); NS.Proximity.Sample()
            local e={name='Waldwolf',refs={},names={Waldwolf=true,NPC=true},nameList={'NPC','Waldwolf'},
                mobCount=1,finisherNames={NPC=true}}
            local unit=plate('NPC','Quest',''); unit.friendly=true
            local macro=NS.Core.ClickMacro(e,{}, {},{})
            assert(macro:find('/targetexact [nocombat] NPC',1,true))
            nameplates={}; units={}; currentGUID=nil
            macro=NS.Core.ClickMacro(e,{}, {},{})
            assert(macro:find('Waldwolf',1,true)<macro:find('NPC',1,true))
        ''')

    def test_forever_conversion_not_applied_twice_and_missing_mapping_safe(self):
        self.spatial()
        self.lua.execute('''
            local p=NS.Proximity
            LibQuestieDB.EraToForever=function() error('Forever data already converted') end
            p.Register(LibQuestieDB,10,'Waldwolf'); p.Sample()
            assert(p.Distance('Waldwolf')==100)
            LibQuestieDB.flavor={name='Vanilla'}
            LibQuestieDB.EraToForever=nil
            p.Register(LibQuestieDB,10,'Waldwolf'); p.Sample()
            assert(p.Distance('Waldwolf')==nil) -- old Mulgore frame cannot be trusted
            LibQuestieDB.Support=nil
            LibQuestieDB.flavor={name='Forever'}
            p.Register(LibQuestieDB,10,'Waldwolf'); p.Sample()
            assert(p.Distance('Waldwolf')==nil)
        ''')

    def test_long_names_do_not_starve_either_role(self):
        self.lua.execute('''
            local mob=string.rep('M',140)
            local npc=string.rep('N',140)
            local e={name=mob,refs={},names={[mob]=true,[npc]=true},nameList={mob,npc},
                mobCount=1,finisherNames={[npc]=true}}
            local state,seen={},{}
            for i=1,6 do
                local macro=NS.Core.ClickMacro(e,{}, {autoMark=true,markerIcon=8},state)
                assert(#macro<=255)
                if i==1 then assert(macro:find(mob,1,true)) end
                if macro:find(mob,1,true) then seen.mob=true end
                if macro:find(npc,1,true) then seen.npc=true end
            end
            assert(seen.mob and seen.npc)
        ''')

    def test_vanilla_converter_percentages_same_name_ids_and_sentinels(self):
        self.spatial()
        self.lua.execute('''
            local p=NS.Proximity
            LibQuestieDB.flavor.name='Vanilla'
            conversions=0
            LibQuestieDB.EraToForever=function(area,x,y)
                assert(area==215 and x>=0 and x<=100)
                conversions=conversions+1; return x+10,y
            end
            records.Npc[10].spawns={[215]={{-1,-1},{30,50},{50,50}}}
            records.Npc[11].spawns={[215]={{41,50}}}
            p.Register(LibQuestieDB,10,'Shared'); p.Register(LibQuestieDB,11,'Shared'); p.Sample()
            assert(math.abs(p.Distance('Shared')-100)<0.001)
            assert(conversions==3)
            for i=1,20 do p.Distance('Shared') end
            assert(conversions==3 and reads==2)
            px=0.6; p.Sample(); p.Distance('Shared')
            assert(conversions==3 and reads==2) -- no new projection or database reads
        ''')

    def test_only_targeting_clicks_sample_position_for_resolved_targets(self):
        self.spatial()
        self.lua.execute('''
            assert(NS.Database.Provider()==LibQuestieDB)
            quests[3]={questID=3,title='Abgabe',complete=true,objectives={}}
            records.Quest[3]={name='Abgabe',finishedBy={{12}}}
            local positionReads=0
            local getPosition=C_Map.GetPlayerMapPosition
            C_Map.GetPlayerMapPosition=function(...)
                positionReads=positionReads+1
                return getPosition(...)
            end
            boot()
            tick()
            NS.app:Refresh(false)
            assert(positionReads==0, 'startup, refresh and polling should not read player coordinates')
            local entry={name='Waldwolf',refs={},names={Waldwolf=true},nameList={'Waldwolf'},mobCount=1}
            NS.Core.ClickMacro(entry,{}, {},{})
            assert(NS.Proximity.Distance('Waldwolf')==100)
            tick()
            local e=NS.UI.master.entry
            assert(e.nameList[1]=='Waldwolf')
            px=0.7
            tick()
            assert(positionReads==1 and NS.UI.master.entry.nameList[1]=='Waldwolf',
                'movement without a click should not change the ranking')
            NS.Core.ClickMacro(entry,{}, {},{})
            tick()
            assert(positionReads==2, 'each targeting click should read player coordinates once')
            assert(NS.UI.master.entry.nameList[1]=='Junger Waldwolf')
        ''')
