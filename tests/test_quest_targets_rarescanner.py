import unittest
import test_quest_targets as addon


class RareScannerTests(unittest.TestCase):
    def test_rarescanner_bar_supports_all_packaged_clients(self):
        for interface in (11509, 16001, 20506, 50504, 120107):
            with self.subTest(interface=interface):
                addon.QuestTargetsTests.setUp(self)
                self.lua.execute("""
                    local interface = ...
                    GetBuildInfo=function() return '', '', '', interface end
                    RegisterStateDriver=function() end
                    GetTime=function() return 0 end
                    CreateVector2D=function(x,y) return {x=x,y=y} end
                    C_Map={
                        GetBestMapForUnit=function() return 20 end,
                        GetWorldPosFromMapPos=function(_, point) return 1,point end,
                    }
                    DropdownButtonMixin={SetupMenu=function() end}
                    RSWorldMapButtonMixin={SetupMenu=function(self)
                        self.menuGenerator=function(_, root)
                            local npcs=root:CreateButton('NPCs')
                            npcs:CreateTitle('Show'):SetOnEnter(function()
                                error('Reading the zone catalog must not run menu hover callbacks')
                            end)
                            npcs:CreateButton('Filter'):CreateCheckbox('Test Rare (123)')
                        end
                    end}
                    boot()
                    local app, integration=NS.app,NS.RareScanner
                    assert(not integration.MarkingAvailable())
                    local scanner={db={char={overlayActive={[123]={},[124]={}}},global={}}}
                    local lib=LibStub
                    LibStub=function(name,silent)
                        if name=='AceAddon-3.0' then return {GetAddon=function(_,key)
                            assert(key=='RareScanner')
                            return scanner
                        end} end
                        return lib(name,silent)
                    end
                    RSOverlayMixin={OnAcquired=function() end}
                    event('ADDON_LOADED','RareScanner'); flush()
                    local button=assert(integration.markButton, 'Missing RareScanner button')
                    assert(button:IsShown() and integration.ZoneAvailable())
                    NS.UI.Settings(app)
                    assert(NS.UI.settings.rareScannerToggle:GetChecked())
                    assert(integration.SearchEntry(app).names['Test Rare'])
                    assert(NS.UI.master.entry.names['Test Rare'])

                    app.db.rareScannerZone=false
                    RSOverlayMixin:OnAcquired(.25,.5,1,1,1,{
                        POI={entityID=123,isNpc=true,name='Test Rare',mapID=20},
                    })
                    local grouped = {entityID=124,isNpc=true,name='Grouped Rare',mapID=20}
                    local groupPin = (interface == 16001 or interface == 120107) and {} or nil
                    RSOverlayMixin:OnAcquired(3000,5000,1,1,1,grouped,groupPin)
                    button.scripts.PreClick(button,'LeftButton',false)
                    local entry=assert(integration.SearchEntry(app))
                    assert(entry.names['Test Rare'] and entry.names['Grouped Rare'])
                    assert(entry.mapPoints['Grouped Rare'][1].x==.3)
                    assert(button:GetAttribute('macrotext1'):find('Test Rare',1,true))
                """, interface)

    def test_area_targeting_respects_saved_preference_and_never_opens_explorer(self):
        for saved in ('true', 'false', 'nil'):
            with self.subTest(saved=saved):
                self.run_zone("""
                    RSOverlayMixin.SetInside=function() end
                    local saved=%s
                    QuestTargetsSettingsDB={preferences={rareScannerIntegration=saved,rareScannerZone=true}}
                    boot()
                    local app,rare=NS.app,NS.RareScanner
                    NS.UI.Settings(app)
                    local toggle=NS.UI.settings.rareScannerIntegrationToggle
                    assert(toggle.enabled and toggle:GetChecked()==(saved~=false))
                    assert(rare.MarkingAvailable() and rare.ZoneAvailable())
                    assert((rare.EnabledProvider(app)=='RareScanner')==(saved~=false))
                    for _,time in ipairs({1,4,16,65}) do
                        now=time
                        event('ZONE_CHANGED_NEW_AREA'); event('ZONE_CHANGED_INDOORS'); flush(); tick(); flush()
                    end
                    if saved==false then
                        assert(not search() and menus==0)
                        toggle.scripts.OnClick(toggle)
                        assert(app.db.rareScannerIntegration==true)
                    else
                        assert(QuestTargetsSettingsDB.preferences.rareScannerIntegration==saved)
                    end
                    local entry=assert(search())
                    assert(entry.names.Rare and entry.mapPoints.Rare[1].x==.8)
                    assert(NS.UI.master.entry.names.Rare and not rare.AdapterProblem(app))
                    assert(rare.markButton:GetAttribute('macrotext1'):find('Rare',1,true))
                    assert(reads==0, 'area overlays must never call the Explorer')
                """ % saved)

    def test_area_overlays_supply_single_and_grouped_points_without_questiedb(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            local samples=0
            C_Map.GetPlayerMapPosition=function() samples=samples+1; return {x=.25,y=.5} end
            rs.db.global.rares_found={}
            boot()
            assert(search().names.Rare and not search().mapPoints.Rare)
            local active=rs.db.char.overlayActive
            active[1]={}; active[2]={}; active[3]={}
            local single={entityID=1,isNpc=true,name='Rare',mapID=20}
            local grouped={entityID=2,isNpc=true,name='A Grouped',mapID=20}
            local overlay={'2500-5000','2500-5000','3950-5000','bad',false,'0000-0000','10001-3123'}
            RSOverlayMixin:OnAcquired(overlay,1,1,1,{POI=single},nil)
            RSOverlayMixin:OnAcquired({'7000-5000'},1,1,1,grouped,{POI={entityID=3}})
            RSOverlayMixin:OnAcquired({'2340-5100'},1,1,1,{POI={entityID=3,isContainer=true,name='Chest',mapID=20}})
            local zone=search()
            assert(#zone.mapPoints.Rare==2 and #overlay==7 and overlay[1]=='2500-5000')
            NS.app.db.rareScannerZone=false
            tick()
            local e=search()
            assert(#e.nameList==2 and not e.names.Chest)
            assert(#e.mapPoints.Rare==2 and e.mapPoints['A Grouped'][1].x==.7)
            assert(samples==0, 'passive overlay refresh must not sample player coordinates')
            local button=NS.RareScanner.markButton
            button.scripts.PreClick(button,'LeftButton',false)
            assert(samples==1 and button.markedNames[1]=='Rare')
            assert(NS.UI.master.entry.names['A Grouped'])
            C_Map.GetPlayerMapPosition=function() return {x=.7,y=.5} end
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button.markedNames[1]=='A Grouped')
            active[1]=nil; active[2]=nil
            assert(not search())
            NS.app.db.rareScannerZone=true
            assert(#search().mapPoints.Rare==2 and reads==0)
        """)

    def test_area_pins_supply_single_and_grouped_coordinates_lazily(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            RSPinMixin={OnAcquired=function() end}
            rs.db.global.rares_found={}
            menu=function(root)
                local filter=root:CreateButton('NPCs'):CreateButton('Filter')
                filter:CreateCheckbox('Rare (1)')
                filter:CreateCheckbox('A Group (2)')
            end
            boot()
            local queries, projections, samples=menus,0,0
            C_Map.GetPlayerMapPosition=function() samples=samples+1; return {x=.3,y=.5} end
            C_Map.GetWorldPosFromMapPos=function(_,pos)
                assert(not combat)
                projections=projections+1
                return 1,pos
            end
            local pin={entityID=1,isNpc=true,mapID=20,x=.3,y=.5}
            local child={entityID=2,isNpc=true,mapID=20,x=.6,y=.5}
            local group={isGroup=true,POIs={false,{isContainer=true,entityID=1},child},x=.1,y=.2}
            combat=true
            RSPinMixin:OnAcquired(pin,{})
            RSPinMixin:OnAcquired(group,{})
            pin.x=.9; child.x=.9
            assert(not search() and samples==0 and projections==0)
            combat=false
            local entry=search()
            assert(#entry.nameList==2 and entry.mapPoints.Rare[1].x==.3)
            assert(entry.mapPoints['A Group'][1].x==.6 and projections==2)
            assert(not next(rs.db.char.overlayActive) and samples==0)
            pin.x=.3; child.x=.6
            for i=1,20 do
                RSPinMixin:OnAcquired(pin,{})
                RSPinMixin:OnAcquired(group,{})
                assert(search()==entry)
            end
            assert(projections==2 and menus==queries and reads==0)
            local button=NS.RareScanner.markButton
            button.scripts.PreClick(button,'LeftButton',false)
            NS.TargetActions.MasterAction(NS.app)
            assert(button.markedNames[1]=='Rare' and NS.UI.master.entry.nameList[1]=='Rare')
            pin.x=.95
            RSPinMixin:OnAcquired(pin,{})
            button.scripts.PreClick(button,'LeftButton',false)
            NS.TargetActions.MasterAction(NS.app)
            assert(button.markedNames[1]=='A Group' and NS.UI.master.entry.nameList[1]=='A Group')
            assert(menus==queries and reads==0)
            NS.app.db.rareScannerZone=false
            assert(not search(), 'map pins never activate a mark')
        """)

    def test_area_pins_late_load_and_reject_non_spawn_data(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            boot()
            RSPinMixin={OnAcquired=function() end}
            event('ADDON_LOADED','RareScanner'); tick()
            local hooked=RSPinMixin.OnAcquired
            tick(); assert(RSPinMixin.OnAcquired==hooked)
            local initial=search()
            for _,bad in ipairs({{isNpc=false},{custom=true},{worldmap=true},{isDiscovered=true},
                {foundTime=123},{x=1.1},{y=-.3},{x=0,y=0},{x=0/0},{x=SECRET},{entityID=0/0},
                {mapID=100001},{mapID=20.1},{entityID=1.5}}) do
                local pin={entityID=1,mapID=20,isNpc=true,x=.45,y=.5}
                for key,value in pairs(bad) do pin[key]=value end
                RSPinMixin:OnAcquired(pin,{})
            end
            local pin={entityID=1,mapID=20,isNpc=true,x=.25,y=.5}
            RSPinMixin:OnAcquired(pin) -- guide without a map data provider
            NS.app.db.rareScannerIntegration=false
            RSPinMixin:OnAcquired(pin,{})
            NS.app.db.rareScannerIntegration=true
            pin.mapID=21
            RSPinMixin:OnAcquired(pin,{})
            assert(search()==initial and initial.mapPoints.Rare[1].x==.8)
            mapID=22
            assert(not search().mapPoints.Rare, 'a sighting on map 20 is not a map 22 spawn')
            mapID=21
            assert(search().mapPoints.Rare[1].x==.25 and reads==0)
        """)

    def test_area_pins_augment_questiedb_until_overlay_supersedes_both(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            RSPinMixin={OnAcquired=function() end}
            boot()
            local source={{continent=1,mapID=20,x=.25,y=.5}}
            local queries=0
            NS.app.resolutionProvider={}
            NS.Proximity.NpcMapPoints=function()
                queries=queries+1
                return source
            end
            assert(search().mapPoints.Rare[1].x==.25 and queries==1)
            local pin={entityID=1,mapID=20,isNpc=true,x=.25,y=.5,name='Rare'}
            RSPinMixin:OnAcquired(pin,{})
            assert(#search().mapPoints.Rare==1)
            pin.x=.4
            RSPinMixin:OnAcquired(pin,{})
            local points=search().mapPoints.Rare
            assert(#points==2 and points[1].x==.25 and points[2].x==.4 and #source==1)
            assert(queries==1, 'adding or moving pins should reuse projected QuestieDB points')
            local overlay={'5500-5000','6500-5000'}
            rs.db.char.overlayActive[1]={}
            RSOverlayMixin:OnAcquired(overlay,1,1,1,{POI=pin})
            rs.db.char.overlayActive[1]=nil
            overlay[1]='0100-0100'
            NS.app.db.rareScannerZone=false
            assert(not search())
            NS.app.db.rareScannerZone=true
            points=search().mapPoints.Rare
            assert(#points==2 and points[1].x==.55 and points[2].x==.65)
            pin.x=.9
            RSPinMixin:OnAcquired(pin,{})
            local count=queries
            now=77; mapID=21; NS.app.resolutionProvider=nil
            assert(not search().mapPoints.Rare)
            mapID=20
            assert(search().mapPoints.Rare[1]==points[1] and queries==count and reads==0)
            assert(not next(rs.db.char.overlayActive))
        """)

    def test_area_same_name_does_not_mutate_shared_spawn_lists(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            rs.db.global.rares_found={}
            menu=function(root)
                local filter=root:CreateButton('NPCs'):CreateButton('Filter')
                filter:CreateCheckbox('Rare (1)')
                filter:CreateCheckbox('Rare (2)')
            end
            boot()
            local active=rs.db.char.overlayActive
            for i=1,2 do
                local pin={entityID=i,isNpc=true,mapID=20,name='Rare'}
                active[i]={}
                RSOverlayMixin:OnAcquired({(i*1000)..'-5000'},1,1,1,{POI=pin})
            end
            for _,time in ipairs({1,16,75,155}) do
                now=time
                assert(#search().mapPoints.Rare==2)
            end
            NS.app.db.rareScannerZone=false
            assert(#search().mapPoints.Rare==2)
            active[2]=nil
            local one=search().mapPoints.Rare
            assert(#one==1 and one[1].x==.1)
            NS.app.db.rareScannerZone=true
            assert(#search().mapPoints.Rare==2 and #one==1 and reads==0)
        """)

    def test_area_replacing_a_mark_keeps_names_separate_from_coordinates(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            RSPinMixin={OnAcquired=function() end}
            rs.db.global.rares_found={}
            boot()
            local active=rs.db.char.overlayActive
            local pin={entityID=1,isNpc=true,name='Rare',mapID=20,x=.1,y=.2}
            local overlay={'5100-5000'}
            active[1]={}
            RSOverlayMixin:OnAcquired(overlay,1,1,1,{POI=pin})
            local first=search()
            RSOverlayMixin:OnAcquired({'5100-5000'},1,1,1,{POI=pin})
            assert(search()==first)
            overlay[1]='2300-5000'
            RSOverlayMixin:OnAcquired(overlay,1,1,1,{POI=pin})
            assert(search().mapPoints.Rare[1].x==.23)
            active[1]=nil
            for i=1,1050 do
                RSPinMixin:OnAcquired({entityID=i,mapID=21,isNpc=true,x=.2,y=.3},{})
            end
            now=125
            assert(search().mapPoints.Rare[1].x==.23, 'new pins should not evict full overlays')
            mapID=21
            assert(not search().mapPoints.Rare, 'oldest ordinary pin should be evicted')
            NS.app.db.rareScannerZone=false
            assert(not search())
            active[7]={}
            local synthetic={entityID=7,isNpc=true,name='Marked',mapID=100001}
            RSOverlayMixin:OnAcquired({'1234-5000'},1,1,1,{POI=synthetic})
            assert(search().names.Marked and not search().mapPoints.Marked and reads==0)
        """)

    def test_area_pins_retry_projection_and_drop_stale_batch_on_new_input(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            RSPinMixin={OnAcquired=function() end}
            rs.db.global.rares_found={}
            menu=function(root)
                local filter=root:CreateButton('NPCs'):CreateButton('Filter')
                for i=1,10 do filter:CreateCheckbox('Rare '..i..' ('..i..')') end
            end
            boot(); flush()
            local projections, unavailable, before=0,true,menus
            C_Map.GetWorldPosFromMapPos=function(_,pos)
                projections=projections+1
                if unavailable and pos.x==.1 then return end
                return 1,pos
            end
            for i=1,10 do
                RSPinMixin:OnAcquired({entityID=i,isNpc=true,mapID=20,x=i/10,y=.5},{})
            end
            local stale=search()
            assert(projections==8 and not stale.mapPoints['Rare 1'])
            RSPinMixin:OnAcquired({entityID=10,isNpc=true,mapID=20,x=.33,y=.5},{})
            local updated=search()
            flush()
            assert(not stale.mapPoints['Rare 10'] and updated.mapPoints['Rare 10'][1].x==.33)
            assert(projections==10 and menus==before and reads==0)
            unavailable=false
            now=2; assert(not search().mapPoints['Rare 1'])
            now=3; assert(search().mapPoints['Rare 1'][1].x==.1 and projections==11)
            now=15; assert(search()~=updated and menus==before+1)
        """)

    def test_area_projection_recovers_and_discards_recycled_overlay(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            boot()
            local unavailable, projections=true,0
            C_Map.GetWorldPosFromMapPos=function(_,pos)
                if pos.x==.4 then
                    projections=projections+1
                    if unavailable then return end
                end
                return 1,pos
            end
            local poi={entityID=1,isNpc=true,name='Rare',mapID=20}
            rs.db.char.overlayActive[1]={}
            combat=true
            RSOverlayMixin:OnAcquired({'2800-5000','4000-5000'},1,1,1,{POI=poi})
            assert(not search() and projections==0)
            combat=false
            assert(search().mapPoints.Rare[1].x==.8 and projections==1)
            unavailable=false
            now=2
            assert(search().mapPoints.Rare[1].x==.8 and projections==1)
            now=4
            assert(#search().mapPoints.Rare==2 and projections==2)
            RSOverlayMixin:OnAcquired({},1,1,1,{POI={entityID=1,isContainer=true,mapID=20}})
            assert(search().mapPoints.Rare[1].x==.8, 'a reused pin must drop stale points')
            assert(reads==0 and not NS.RareScanner.AdapterProblem(NS.app))
        """)

    def test_area_projection_batches_and_rechecks_live_marks(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            rs.db.global.rares_found={}
            rs.db.global.rare_names={}
            QuestTargetsDB.rareScannerZone=false
            boot(); flush()
            local active,projected=rs.db.char.overlayActive,{}
            C_Map.GetWorldPosFromMapPos=function(_,pos)
                assert(not combat)
                projected[#projected+1]=pos.x
                return 1,pos
            end
            for id=1,10 do
                active[id]={}
                local poi={entityID=id,isNpc=true,name='Mob '..id,mapID=20}
                RSOverlayMixin:OnAcquired({(id+2000)..'-5000'},1,1,1,{POI=poi})
            end
            assert(#projected==0)
            local e=search()
            assert(#e.nameList==10 and #projected==8)
            assert(#search().nameList==10 and #projected==8)
            for id=1,10 do
                if not e.mapPoints['Mob '..id] then active[id]=nil; break end
            end
            combat=true; flush()
            assert(#projected==8)
            combat=false
            assert(#search().nameList==9 and #projected==9 and reads==0)
        """)

    def test_area_spawns_use_scoped_npc_ids_and_reuse_questiedb_cache(self):
        self.run_zone("""
            RSOverlayMixin.SetInside=function() end
            local x,lookups=.25,0
            C_Map.GetPlayerMapPosition=function() return {x=x,y=.5} end
            menu=function(root)
                local filter=root:CreateButton('NPCs'):CreateButton('Filter')
                filter:CreateCheckbox('Rare (1)')
                filter:CreateCheckbox('A Far (2)')
            end
            boot()
            assert(search().mapPoints.Rare[1].x==.8)
            local db={RequireContract=function() return true end, flavor={name='Forever'},
                l10n={currentLocale='deDE'}, Quest={Get=function() end}, Item={Get=function() end},
                Support={Get=function() return {private={areaIdToUiMapId={[40]=20,[41]=21}}} end}}
            db.Npc={Get=function(id,key)
                if key=='spawns' then
                    lookups=lookups+1
                    return {[40]={{id==1 and 25 or 70,50}},[41]={{25,50}}}
                end
            end,IdsByName=function() error('No name index needed for known IDs') end}
            LibQuestieDB=db
            event('ADDON_LOADED','QuestieDB'); flush()
            local e=search()
            assert(#e.mapPoints.Rare==1 and e.mapPoints.Rare[1].x==.25)
            assert(e.mapPoints['A Far'][1].x==.7 and lookups==2)
            assert(not NS.Proximity.names.Rare, 'rare IDs must stay out of quest name resolution')
            local b=NS.RareScanner.markButton
            b.scripts.PreClick(b,'LeftButton',false)
            NS.TargetActions.MasterAction(NS.app)
            assert(b.markedNames[1]=='Rare' and NS.UI.master.entry.nameList[1]=='Rare')
            x=.7
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.markedNames[1]=='A Far')
            for _,time in ipairs({2,16,65,125}) do now=time; tick(); flush() end
            assert(lookups==2 and reads==0)
            rs.db.char.overlayActive[1]={}
            RSOverlayMixin:OnAcquired({'9000-5000'},1,1,1,{POI={entityID=1,isNpc=true,mapID=20,name='Rare'}})
            assert(search().mapPoints.Rare[1].x==.9)
            rs.db.char.overlayActive[1]=nil
            assert(search().mapPoints.Rare[1].x==.9 and reads==0)
        """)

    def test_silverdragon_reuses_rare_button_and_yields_to_rarescanner(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute("""
            GetBuildInfo=function() return '1.60.1','','',16001 end
            RegisterStateDriver=function() end
            GetTime=function() return 0 end
            local x, mapID = .2, 20
            CreateVector2D=function(a,b) return {x=a,y=b} end
            C_Map={
                GetBestMapForUnit=function() return mapID end,
                GetPlayerMapPosition=function() return CreateVector2D(x,.5) end,
                GetWorldPosFromMapPos=function(_,pos) return 1,CreateVector2D(pos.x*1000,pos.y*500) end,
            }
            local names={'Far rare','Close rare','Ignored rare'}
            local overlay={focus_id=2, IsFocused=function(self,id) return self.focus_id==id and not self.focus_treasure end}
            boot()
            NS.UI.Settings(NS.app)
            assert(not NS.UI.settings.rareScannerToggle:GetChecked())
            assert(not NS.RareScanner.markButton)
            SilverDragon={
                db={},
                GetModule=function(_,name) assert(name=='Overlay'); return overlay end,
                IterateRelevantMobs=function(_,zone)
                    local list=zone==20 and {1,2,3} or {}
                    return coroutine.wrap(function() for _,id in ipairs(list) do coroutine.yield(id) end end)
                end,
                NameForMob=function(_,id) return names[id] end,
                ShouldIgnoreMob=function(_,id) return id==3 end,
                GetData=function(_,id) return {locations={[20]={id==1 and 80005000 or 21005000}}} end,
                GetXY=function(_,coord) return math.floor(coord/10000)/10000,(coord%10000)/10000 end,
            }
            event("ADDON_LOADED","SilverDragon"); flush()
            NS.UI.UpdateSettings(NS.app)
            assert(NS.UI.settings.rareScannerToggle:GetChecked())
            local app, integration=NS.app,NS.RareScanner
            local button=assert(integration.markButton)
            assert(app.db.rareScannerZone==true)
            assert(button:IsShown() and button.markedNames[1]=='Close rare' and #button.markedNames==2)
            assert(integration.SearchEntry(app).names['Close rare'])
            assert(NS.UI.master.entry.names['Close rare'])
            app.db.masterAllModules=false
            NS.TargetActions.Sync(app)
            assert(not NS.UI.master.entry.names['Close rare'])
            app.db.masterAllModules=true
            app.db.showTooltips=true
            button.scripts.OnEnter(button)
            assert(GameTooltip.text==NS.L('silverDragonButton'))
            button.scripts.OnLeave(button)
            app.db.rareScannerZone=false
            overlay.focus_treasure=true
            integration.SyncMark(app)
            assert(not button.markedNames)
            app.db.rareScannerZone=true
            button.scripts.PreClick(button,'LeftButton',false)
            assert(table.concat(button.markedNames,'|')=='Close rare|Far rare')
            x=.79
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button.markedNames[1]=='Far rare')
            mapID=21
            integration.SyncMark(app)
            assert(not button.markedNames and button:GetAttribute('macrotext1')==nil)
            mapID=20
            app.db.rareScannerZone=false
            overlay.focus_treasure=false

            local scanner={db={char={overlayActive={}},global={}}}
            local lib=LibStub
            LibStub=function(name,silent)
                if name=='AceAddon-3.0' then return {GetAddon=function(_, key)
                    assert(key=='RareScanner'); return scanner end} end
                return lib(name,silent)
            end
            RSOverlayMixin={OnAcquired=function() end}
            integration.SyncMark(app)
            assert(integration.markButton==button and not button.markedNames)
            assert(integration.SearchEntry(app)==nil)
            NS.TargetActions.Sync(app)
            assert(not NS.UI.master.entry.names['Close rare'])
            scanner.db=nil
            integration.SyncMark(app)
            assert(button.markedNames[1]=='Close rare')
            app.db.rareScannerButton=false
            integration.SyncMark(app)
            assert(button:IsShown() and button:GetAlpha()==0 and integration.SearchEntry(app))
            app.db.rareScannerIntegration=false
            integration.SyncMark(app)
            assert(not button:IsShown() and not integration.SearchEntry(app))
        """)

    def test_search_prioritizes_rarescanner_spawns_and_reorders_after_movement(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute('''
            GetBuildInfo=function() return '1.60.1','','',16001 end
            GetTime=function() return 0 end
            RegisterStateDriver=function() end
            RSOverlayMixin={OnAcquired=function() end}
            local names={[1]='A Far Rare',[2]='Z Near Rare',[3]='B Unknown Rare',[4]='Y Sighting'}
            local rs={db={char={overlayActive={}},global={rare_names={deDE=names},rares_found={
                [4]={coordX='2000',coordY='5000',mapID=20},
            }}}}
            local originalLibStub=LibStub
            LibStub=function(name,silent)
                if name=='AceAddon-3.0' then return {GetAddon=function() return rs end} end
                return originalLibStub(name,silent)
            end
            local playerX=.1
            CreateVector2D=function(x,y) return {x=x,y=y} end
            C_Map={
                GetBestMapForUnit=function() return 20 end,
                GetMapArtID=function() return 42 end,
                GetPlayerMapPosition=function() return CreateVector2D(playerX,.5) end,
                GetWorldPosFromMapPos=function(_,pos) return 1,CreateVector2D(pos.x*1000,pos.y*500) end,
            }
            DropdownButtonMixin={SetupMenu=function(self,generator) self.menuGenerator=generator end}
            RSWorldMapButtonMixin={SetupMenu=function(self)
                DropdownButtonMixin.SetupMenu(self,function(_,root)
                    local filter=root:CreateButton('NPCs'):CreateButton('Filter NPCs')
                    for id,name in pairs(names) do filter:CreateCheckbox(name..' ('..id..')') end
                end)
            end}
            local reads=0
            RSExplorerRareList={OnElementSelectionChanged=function(self,data,selected)
                assert(selected and self.mapID==20 and data.isNpc)
                self.scrollView:FindFrame(data).Selected:Show()
                local map=self:GetParent().RareInfo.Map
                assert(map.mapArtID==42 and map:GetWidth()==1)
                reads=reads+1
                if data.entityID==1 then map.iconsPool:Acquire():SetPoint('CENTER',map,'TOPLEFT',.8,-.5)
                elseif data.entityID==2 then
                    map.iconsPool:Acquire():SetPoint('CENTER',map,'TOPLEFT',.6,-.5)
                    map.overlayIconsPool:Acquire():SetPoint('CENTER',map,'TOPLEFT',.12,-.5)
                end
            end}
            QuestTargetsDB={rareScannerZone=true,showTooltips=false}
            boot()
            local button=NS.RareScanner.markButton
            GameTooltip:Hide()
            button.scripts.OnEnter(button)
            assert(not GameTooltip:IsShown(), 'RareScanner tooltip ignored the disabled setting')
            NS.app.db.showTooltips=true
            button.scripts.OnEnter(button)
            assert(GameTooltip:IsShown() and GameTooltip.text==NS.L('rareScannerButton'))
            button.scripts.OnLeave(button)
            assert(reads==4 and NS.Proximity.position==nil)
            button.scripts.PreClick(button,'LeftButton',false)
            assert(reads==4 and table.concat(button.markedNames,'|')==
                'Z Near Rare|Y Sighting|A Far Rare|B Unknown Rare')
            local macro=button:GetAttribute('macrotext1')
            assert(macro:find('Z Near Rare',1,true)<macro:find('A Far Rare',1,true))
            button.scripts.PreClick(button,'LeftButton',false)
            local nextPage=button:GetAttribute('macrotext1')
            assert(nextPage:find('/targetexact [noexists] Z Near Rare',1,true)
                < nextPage:find('/targetexact [noexists] B Unknown Rare',1,true))
            playerX=.105
            button.scripts.PreClick(button,'LeftButton',false)
            assert(not button:GetAttribute('macrotext1'):find('B Unknown Rare',1,true),
                'movement must restart the first page even when the same rare remains closest')
            playerX=.79
            button.scripts.PreClick(button,'LeftButton',false)
            assert(reads==4 and button.markedNames[1]=='A Far Rare')
            playerX=.696
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button.markedNames[1]=='Z Near Rare')
            playerX=.704
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button.markedNames[1]=='A Far Rare', 'a click must refresh the ranking after a short move')
            playerX=.79
            NS.app.db.rareScannerZone=false
            local function mark(id,x)
                rs.db.char.overlayActive[id]={}
                local poi={entityID=id,name=names[id],isNpc=true,mapID=20}
                RSOverlayMixin:OnAcquired(x,.5,0,0,0,{POI=poi})
            end
            mark(1,.8)
            mark(3,.79)
            tick()
            assert(button.markedNames[1]=='B Unknown Rare' and button.markedNames[2]=='A Far Rare')
            playerX=.1
            tick()
            assert(button.markedNames[1]=='B Unknown Rare')
            playerX=.78
            units.target={name='A Far Rare'}
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button.markedNames[1]=='B Unknown Rare', 'a selected rare must not freeze the coordinate order')
            assert(button:GetAttribute('macrotext1')==nil, 'keep the selected rare')
            units.target=nil
            playerX=.1
            NS.app.db.rareScannerZone=true
            button.scripts.PreClick(button,'LeftButton',false)
            plate('Z Near Rare','','')
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button:GetAttribute('macrotext1'):find('/targetexact [nocombat] Z Near Rare',1,true),
                'a readable nearby plate must bypass the already advanced page')

        ''')

    def run_zone(self, scenario):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute("""
            GetBuildInfo=function() return '1.60.1','','',16001 end
            local now, mapID, reads, menus = 0, 20, 0, 0
            GetTime=function() return now end
            RegisterStateDriver=function() end
            RSOverlayMixin={OnAcquired=function() end}
            local rs={db={char={overlayActive={}},global={rare_names={deDE={[7]='Marked'}},
                rares_found={[1]={mapID=20,coordX=8000,coordY=5000},[7]={mapID=20}}}}}
            local lib, labels=LibStub, nil
            LibStub=function(name,silent)
                if name=='AceAddon-3.0' then return {GetAddon=function() return rs end} end
                if name=='AceLocale-3.0' then return {GetLocale=function() return labels end} end
                return lib(name,silent)
            end
            CreateVector2D=function(x,y) return {x=x,y=y} end
            C_Map={GetBestMapForUnit=function() return mapID end, GetMapArtID=function() return 42 end,
                GetWorldPosFromMapPos=function(_,pos) return 1,pos end}
            DropdownButtonMixin={SetupMenu=function(self,gen) self.menuGenerator=gen end}
            local menu=function(root)
                root:CreateButton('NPCs'):CreateButton('Filter'):CreateCheckbox('Rare (1)')
            end
            RSWorldMapButtonMixin={SetupMenu=function(self)
                self.menuGenerator=function(_,root) menus=menus+1; menu(root) end
            end}
            local draw=function() end
            RSExplorerRareList={OnElementSelectionChanged=function(self,data)
                assert(not combat)
                reads=reads+1
                self.scrollView:FindFrame(data).Selected:Show()
                draw(self:GetParent(), data.entityID)
            end}
            local function point(host,x)
                local map=host.RareInfo.Map
                map.iconsPool:Acquire():SetPoint('CENTER',map,'TOPLEFT',x,-.5)
            end
            local function search() return NS.RareScanner.SearchEntry(NS.app) end
            QuestTargetsDB={rareScannerZone=true}
        """ + scenario)

    def test_failed_or_unprojectable_spawn_is_discarded_and_retried_in_place(self):
        for failure in ("error('provider failed')", "point(host,1.5)", "point(host,nil)", "point(host,.4)"):
            with self.subTest(failure=failure):
                self.run_zone("""
                    C_Map.GetWorldPosFromMapPos=function(_,pos)
                        if pos.x~=.4 then return 1,pos end
                    end
                    draw=function(host)
                        if reads==1 then point(host,.1); """ + failure + """ end
                        point(host,.3)
                    end
                    boot()
                    local entry=search()
                    assert(#entry.mapPoints.Rare==1 and entry.mapPoints.Rare[1].x==.8)
                    for i=1,20 do search() end
                    assert(reads==1)
                    combat=true; now=4; tick(); search()
                    assert(reads==1)
                    combat=false; tick()
                    assert(search()==entry and menus==1 and reads==2)
                    assert(#entry.mapPoints.Rare==1 and entry.mapPoints.Rare[1].x==.3)
                    now=17; tick()
                    assert(menus==2 and reads==2)
                """)

    def test_spawn_prerequisites_and_empty_reads(self):
        self.run_zone("""
            local ready=false
            C_Map.GetMapArtID=function() if ready then return 42 end end
            boot()
            assert(reads==0 and search().names.Rare)
            ready=true; now=4; tick()
            assert(reads==1 and menus==1)
            for i=5,59 do now=i; tick() end
            assert(reads==1 and search().mapPoints.Rare[1].x==.8)
            messages={}; NS.Diagnostics.Print(NS.app); assert(#messages==0)
        """)

    def test_localized_menu_skips_unrelated_roots_actions_and_loot(self):
        self.run_zone("""
            local writes=0
            local function mutate() writes=writes+1 end
            labels={MAP_MENU_RARE_NPCS='Seltene Gegner',MAP_MENU_FILTER_NPCS='In diesem Gebiet'}
            RSWorldMapButtonMixin.OnLoad=mutate
            menu=function(root)
                root:CreateButton('Events'):CreateButton('Filter'):CreateCheckbox('Other (2)')
                local npcs=root:CreateButton('|Ticon:18|t Seltene Gegner')
                npcs:CreateButton('Route',mutate):SetEnabled(mutate)
                npcs:CreateButton('In diesem Gebiet'):CreateCheckbox('Rare (1)',mutate,mutate)
            end
            draw=function(host)
                point(host,.2)
                host.lootItemsPool:ReleaseAll()
                mutate()
            end
            boot()
            local entry=search()
            assert(entry.names.Rare and not entry.names.Other and #entry.nameList==1)
            assert(entry.mapPoints.Rare[1].x==.2 and writes==0)
        """)

    def test_broken_menu_falls_back_to_marks_and_diagnoses_only_on_request(self):
        self.run_zone("""
            rs.db.char.overlayActive[7]={}
            menu=function(root)
                if menus==1 then root:CreateButton('Events'):CreateButton('Filter'):CreateCheckbox('Trap (8)')
                elseif menus==2 then root:CreateButton('NPCs'):CreateButton('Unexpected')
                elseif menus==3 then
                    root:CreateButton('NPCs'):CreateButton('Filter'):CreateCheckbox('Partial (2)')
                    error('broken')
                else root:CreateButton('NPCs'):CreateButton('Filter'):CreateCheckbox('Rare (1)') end
            end
            boot()
            assert(search().name=='Marked' and menus==1)
            messages={}
            for i=1,12 do search() end
            assert(#messages==0 and menus==1)
            SlashCmdList.QUESTTARGETS('debug'); SlashCmdList.QUESTTARGETS('debug')
            local reports=0
            for _,msg in ipairs(messages) do
                if msg:find('RareScanner') then reports=reports+1 end
            end
            assert(reports==1)
            messages={}
            now=4; tick(); assert(search().name=='Marked' and menus==2)
            now=8; tick(); assert(search().name=='Marked' and menus==3)
            now=12; tick(); assert(search().name=='Rare' and menus==4)
            now=44; tick(); NS.Diagnostics.Print(NS.app); assert(#messages==0)
        """)

    def test_empty_zone_is_quiet_and_does_not_retry_or_target_marks(self):
        self.run_zone("""
            rs.db.char.overlayActive[7]={}
            labels={MAP_MENU_RARE_NPCS='Rare NPC icons',MAP_MENU_SHOW_RARE_NPCS='Show NPCs',
                MAP_MENU_SHOW='Show',MAP_MENU_FILTER_NPCS='Filter NPCs'}
            menu=function(root)
                local npcs=root:CreateButton('Rare NPC icons')
                npcs:CreateTitle('Show')
                npcs:CreateCheckbox('Show NPCs')
            end
            boot(); messages={}
            for i=1,14 do now=i; tick(); assert(not search()) end
            NS.Diagnostics.Print(NS.app)
            assert(#messages==0 and reads==0 and menus==1)
        """)

    def test_marked_spawns_share_the_batch_limit_across_maps_and_repeated_searches(self):
        for mode in ('marked','failedZone'):
            with self.subTest(mode=mode):
                self.run_zone("""
                    QuestTargetsDB.rareScannerZone=%s
                    menu=function() error('zone unavailable') end
                    local frames,after={},C_Timer.After
                    C_Timer.After=function(delay,fn)
                        if delay==0 then frames[#frames+1]=fn else after(delay,fn) end
                    end
                    for i=1,10 do
                        rs.db.char.overlayActive[i]={}
                        rs.db.global.rare_names.deDE[i]='Marked '..i
                        rs.db.global.rares_found[i]={mapID=19,coordX=8000,coordY=5000}
                    end
                    draw=function(host) point(host,.2) end
                    boot()
                    for i=1,4 do
                        local e=search()
                        assert(#e.nameList==10)
                        for _,name in ipairs(e.nameList) do assert(e.mapPoints[name]) end
                    end
                    assert(reads==8 and #frames==1,'cold marked reads: '..reads)
                    table.remove(frames,1)()
                    assert(reads==16 and #frames==1)
                    combat=true; table.remove(frames,1)()
                    assert(reads==16 and #frames==0)
                    combat=false; tick()
                    local e=search()
                    assert(reads==20 and #frames==0)
                    for _,name in ipairs(e.nameList) do
                        local points=e.mapPoints[name]
                        assert(#points==2 and points[1].x==.2 and points[2].x==.2)
                    end
                    mapID=22; search()
                    assert(reads==28 and #frames==1)
                    mapID=23; table.remove(frames,1)()
                    assert(reads==28 and #frames==0,'stale map read')
                    search(); assert(reads==36 and #frames==1)
                    rs.db.char.overlayActive={}
                    table.remove(frames,1)()
                    assert(reads==36 and #frames==0 and not search(),'removed marks read again')
                """ % ('true' if mode=='failedZone' else 'false'))

    def test_failed_marked_reads_do_not_starve_later_marks_or_bypass_cooldown(self):
        self.run_zone("""
            menu=function() error('zone unavailable') end
            for i=1,10 do
                rs.db.char.overlayActive[i]={}
                rs.db.global.rare_names.deDE[i]='Marked '..i
                rs.db.global.rares_found[i]={mapID=20}
            end
            draw=function(host) if now<3 then error('not ready') end; point(host,.2) end
            boot()
            assert(reads==8)
            flush(); flush()
            assert(reads==10 and #search().nameList==10)
            now=2; tick(); assert(reads==10)
            now=3; tick(); assert(reads==18)
            flush(); assert(reads==20 and search().mapPoints['Marked 10'][1].x==.2)
        """)

    def test_only_misses_reenter_the_batch_and_leaving_the_zone_cancels_them(self):
        self.run_zone("""
            local frames, calls={},{}
            local after=C_Timer.After
            C_Timer.After=function(delay,fn)
                if delay==0 then frames[#frames+1]=fn else after(delay,fn) end
            end
            menu=function(root)
                local filter=root:CreateButton('NPCs'):CreateButton('Filter NPCs')
                if mapID==20 then
                    for i=1,18 do filter:CreateCheckbox('Rare '..i..' ('..i..')') end
                end
            end
            draw=function(host,id)
                calls[id]=(calls[id] or 0)+1
                if id%2==0 and calls[id]==1 then error('unavailable') end
                point(host,.2)
            end
            boot()
            assert(reads==8 and #frames==1)
            table.remove(frames,1)(); assert(reads==16 and #frames==1)
            table.remove(frames,1)(); assert(reads==18 and #frames==0)
            now=4; tick(); assert(reads==26 and #frames==1)
            for i=1,17 do assert(calls[i]==(i%2==0 and 2 or 1)) end
            mapID=21; table.remove(frames,1)()
            now=10; tick()
            assert(calls[18]==1 and #frames==0 and not search())
        """)

    def test_unavailable_explorer_recovers_and_silverdragon_ignores_menu_errors(self):
        self.run_zone("""
            local explorer=RSExplorerRareList
            RSExplorerRareList=nil
            boot(); messages={}
            assert(search().mapPoints.Rare[1].x==.8)
            NS.Diagnostics.Print(NS.app)
            assert(#messages==1 and messages[1]:find('Explorer'))
            RSExplorerRareList=explorer
            draw=function(host) point(host,.2) end
            now=4; tick()
            assert(search().mapPoints.Rare[1].x==.2 and reads==1)
            RSWorldMapButtonMixin=nil
            rs.db.char.overlayActive[7]={}
            now=32; tick()
            assert(search().name=='Marked')
            NS.Diagnostics.Print(NS.app)
            assert(#messages==2 and messages[2]:find('SetupMenu'))
            rs.db=nil
            SilverDragon={
                db={}, GetModule=function() end, NameForMob=function() return 'Dragon' end,
                IterateRelevantMobs=function() return coroutine.wrap(function() coroutine.yield(9) end) end,
                ShouldIgnoreMob=function() return false end, GetData=function() return {} end,
                GetXY=function() end,
            }
            now=68; tick()
            assert(search().name=='Dragon')
            NS.Diagnostics.Print(NS.app); assert(#messages==2)
        """)

    def test_not_ready_catalogue_is_retried_without_debug_warning(self):
        self.run_zone("""
            local generate=menu
            menu=function(root)
                if menus==1 then root:CreateButton('NPCs'):CreateButton('Filter')
                elseif menus==2 then root:CreateButton('NPCs'):CreateButton('Filter'):CreateCheckbox('1')
                else generate(root) end
            end
            C_Map.GetMapArtID=function() if menus>1 then return 42 end end
            boot(); messages={}
            assert(not search() and menus==1)
            NS.Diagnostics.Print(NS.app)
            now=4; tick(); assert(not search() and menus==2)
            NS.Diagnostics.Print(NS.app)
            now=8; tick(); assert(search().name=='Rare' and menus==3 and #messages==0)
        """)

    def test_dungeon_catalogue_survives_pending_floor_art(self):
        self.run_zone("""
            GetInstanceInfo=function() return 'Deadmines','party',1,'Normal',5,0,false,36 end
            C_Map.GetMapArtID=function() if now>=3 then return 42 end end
            menu=function(root)
                local filter=root:CreateButton('NPCs'):CreateButton('Filter NPCs')
                if menus%2==0 then filter:CreateCheckbox('Miner Johnson (3586)')
                elseif now>=3 then filter:CreateCheckbox('Floor rare (1)') end
            end
            boot()
            assert(search().name=='Miner Johnson' and menus==2 and reads==0)
            now=4; tick()
            assert(#search().nameList==2 and menus==4 and reads==1)
        """)

    def test_cold_zone_spawn_queries_are_batched_without_hiding_targets(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute('''
            GetBuildInfo=function() return '1.60.1','','',16001 end
            local now=0
            GetTime=function() return now end
            RegisterStateDriver=function() end
            RSOverlayMixin={OnAcquired=function() end}
            local rs={db={char={overlayActive={}},global={}}}
            local originalLibStub=LibStub
            LibStub=function(name,silent)
                if name=='AceAddon-3.0' then return {GetAddon=function() return rs end} end
                return originalLibStub(name,silent)
            end
            local mapID=20
            C_Map={GetBestMapForUnit=function() return mapID end, GetMapArtID=function() return 42 end}
            DropdownButtonMixin={SetupMenu=function(self,generator) self.menuGenerator=generator end}
            RSWorldMapButtonMixin={SetupMenu=function(self)
                DropdownButtonMixin.SetupMenu(self,function(_,root)
                    local filter=root:CreateButton('NPCs'):CreateButton('Filter NPCs')
                    if mapID==20 then
                        for i=1,80 do filter:CreateCheckbox('Zone rare '..i..' ('..i..')') end
                    else
                        filter:CreateCheckbox('Other rare (81)')
                    end
                end)
            end}
            local reads, nextFrame=0,{}
            RSExplorerRareList={OnElementSelectionChanged=function(self)
                assert(not combat and self.mapID==mapID)
                self.scrollView:FindFrame().Selected:Show()
                reads=reads+1
            end}
            local after=C_Timer.After
            C_Timer.After=function(delay,fn)
                if delay==0 then nextFrame[#nextFrame+1]=fn else after(delay,fn) end
            end
            QuestTargetsDB={rareScannerZone=true}
            boot()
            local b=NS.RareScanner.markButton
            assert(#b.markedNames==80, 'every name must be available as soon as the list is built')
            assert(reads>0 and reads<=8 and #nextFrame==1, 'cold reads must be spread over frames')
            local first=reads
            combat=true
            table.remove(nextFrame,1)()
            assert(reads==first and #nextFrame==0)
            combat=false
            tick()
            while #nextFrame>0 do
                local before=reads
                table.remove(nextFrame,1)()
                assert(reads-before<=8)
            end
            assert(reads==80)
            now=16
            tick()
            assert(reads==80 and #nextFrame==0, 'a warm zone rebuild should reuse all spawn data')
            now=61
            tick()
            assert(reads==88 and #nextFrame==1, 'a cold rebuild should start one batch')
            mapID=21
            table.remove(nextFrame,1)()
            assert(reads==88 and #nextFrame==0, 'leaving the zone cancels the remaining work')
            b.scripts.PreClick(b,'LeftButton',false)
            assert(reads==89 and #b.markedNames==1 and b.markedNames[1]=='Other rare')
        ''')

    def test_opt_in_zone_search_uses_current_map_and_pages_all_zone_rares(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute('''
            GetBuildInfo=function() return '1.60.1','','',16001 end
            RegisterStateDriver=function() end
            quests={}
            Constants={MacroConsts={MAX_ACCOUNT_MACROS=120}}
            local indices, macros, count={}, {}, 120
            GetMacroIndexByName=function(name) return indices[name] or 0 end
            GetMacroBody=function(index) return macros[index] end
            CreateMacro=function(name, icon, body, character)
                assert(not combat and not indices[name] and character and #body<=255)
                count=count+1
                indices[name], macros[count]=count, body
                return count
            end
            EditMacro=function(index, _, _, body)
                assert(not combat and macros[index] and #body<=255)
                macros[index]=body
            end
            RSOverlayMixin={OnAcquired=function() end}
            local rs={db={char={overlayActive={[11]={}}},global={
                rares_found={[11]=true},rare_names={deDE={[11]='Marked rare'}}
            }}}
            local originalLibStub=LibStub
            LibStub=function(name,silent)
                if name=='AceAddon-3.0' then return {GetAddon=function() return rs end} end
                return originalLibStub(name,silent)
            end
            local mapID, reads, now=20,0,0
            GetTime=function() return now end
            C_Map=C_Map or {}
            C_Map.GetBestMapForUnit=function(unit)
                assert(unit=='player')
                return mapID
            end
            DropdownButtonMixin={SetupMenu=function(self,generator)
                assert(not self:IsShown())
                self.menuGenerator=generator
            end}
            local expected={}
            for i=1,11 do expected[i]='Zone rare '..string.char(64+i)..string.rep('x',25) end
            RSWorldMapButtonMixin={SetupMenu=function(self)
                DropdownButtonMixin.SetupMenu(self,function(owner,root)
                    reads=reads+1
                    root:SetTag('MENU_WORLD_MAP_RARESCANNER')
                    local npcs=root:CreateButton('NPCs')
                    local function action() error('Menu action was called') end
                    npcs:CreateTitle('Show'):SetOnEnter(action)
                    npcs:CreateTitle('Filter'):SetOnEnter(action)
                    local filter=npcs:CreateButton('Filter NPCs')
                    local function item(id,name)
                        filter:CreateCheckbox('|Ticon:18|t |A:atlas:18|a '..name..' ('..id..')',
                            action,action):SetEnabled(action)
                    end
                    local current=owner:GetParent():GetMapID()
                    if current==20 then
                        for id,name in ipairs(expected) do item(id,name) end
                        item(89,expected[1])
                        item(90,'Unsafe/Name')
                        filter:CreateCheckbox('|Ticon:18|t 91',action,action)
                    elseif current==21 then item(55,'Other zone rare')
                    elseif current==100001 then item(3586,'Miner Johnson')
                    elseif current==31 then item(101,'Upstairs rare')
                    elseif current==32 then item(102,'Downstairs rare')
                    elseif current==100011 then item(105,'Main gate rare')
                    elseif current==100036 then item(106,'Service entrance rare')
                    end
                    root:CreateButton('Containers'):CreateButton('Filter'):CreateCheckbox('Chest (44)',action,action)
                    root:CreateButton('Events'):CreateButton('Filter'):CreateCheckbox('Event (45)',action,action)
                end)
            end}
            boot()
            local b=NS.RareScanner.markButton
            local master=NS.UI.master
            local option=NS.UI.settings.rareScannerZoneToggle
            local hotkey=NS.UI.settings.rareScannerHotkey
            hotkey.scripts.OnClick(hotkey)
            hotkey.scripts.OnKeyDown(hotkey,'R')
            local function assertMacroTarget(body, name, source)
                assert(body and body:find('/targetexact ',1,true) and body:find(name,1,true), source)
            end
            local function checkRareTarget(name)
                local frameName, mouseButton=GetBindingAction('R'):match('^CLICK (%S+):(%S+)$')
                local boundButton=_G[frameName]
                assert(boundButton==b and mouseButton=='LeftButton' and b:GetAttribute('type1')=='macro')
                boundButton.scripts.PreClick(boundButton,mouseButton,false)
                assertMacroTarget(b:GetAttribute('macrotext1'), name, 'Rare button and keybind')
                assertMacroTarget(macros[indices['Next! Rares']], name, 'Next! Rares action-bar macro')
                master.scripts.PreClick(master,'LeftButton',false)
                assertMacroTarget(master:GetAttribute('macrotext1'), name, 'Master button')
                assertMacroTarget(macros[indices['Next!']], name, 'Next! action-bar macro')
            end
            assert(option:GetChecked())
            assert(NS.app.db.rareScannerZone==true and reads==1 and b:GetAlpha()==1)
            assert(#b.markedNames==#expected)
            local searched={}
            for i=1,#expected do
                tick()
                b.scripts.PreClick(b,'LeftButton',false)
                local macro=b.attributes.macrotext1
                assert(#macro<=NS.Core.MACRO_BYTES and not macro:find('Marked rare',1,true))
                for _,name in ipairs(expected) do
                    if macro:find(name,1,true) then searched[name]=true end
                end
            end
            for _,name in ipairs(expected) do assert(searched[name], name) end
            assert(reads==1)
            mapID=21
            combat=true
            tick()
            assert(reads==1)
            combat=false
            tick()
            assert(reads==2 and b.attributes.macrotext1=='/targetexact Other zone rare\\n/cleartarget [dead]')
            checkRareTarget('Other zone rare')
            NS.app.db.masterAllModules=false
            NS.app:Refresh(false)
            assert(macros[indices['Next!']]:match('^/nxt prepare\\n/stopmacro$'))
            assert(not master:GetAttribute('macrotext1'))
            assertMacroTarget(macros[indices['Next! Rares']], 'Other zone rare', 'Independent rare macro')
            NS.app.db.masterAllModules=true
            NS.app:Refresh(false)
            mapID=22
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b:IsShown() and b:GetAlpha()<1 and b.attributes.macrotext1==nil)
            now=16
            tick()
            assert(reads==4)
            option.scripts.OnClick()
            assert(NS.app.db.rareScannerZone==false and b.attributes.macrotext1=='/targetexact Marked rare\\n/cleartarget [dead]')

            local kind, instanceID='party',36
            GetInstanceInfo=function() return 'Dungeon',kind,1,'Normal',5,0,false,instanceID end
            Enum.UIMapType={Zone=3,Dungeon=4}
            C_Map.GetMapInfo=function(id)
                return {mapType=id==20 and Enum.UIMapType.Zone or Enum.UIMapType.Dungeon}
            end
            C_Map.GetMapGroupID=function(id) return (id==31 or id==32) and 8 or nil end
            C_Map.GetMapGroupMembersInfo=function(id)
                assert(id==8)
                return {{mapID=31},{mapID=32}}
            end
            mapID=nil
            option.scripts.OnClick()
            assert(b.attributes.macrotext1=='/targetexact Miner Johnson\\n/cleartarget [dead]')
            checkRareTarget('Miner Johnson')
            mapID=20
            tick()
            assert(b.attributes.macrotext1=='/targetexact Miner Johnson\\n/cleartarget [dead]')
            mapID=31
            tick()
            local names={}
            for _,name in ipairs(b.markedNames) do names[name]=true end
            assert(#b.markedNames==3 and names['Upstairs rare'] and names['Downstairs rare'] and names['Miner Johnson'])
            mapID=nil
            instanceID=329
            b.scripts.PreClick(b,'LeftButton',false)
            assert(#b.markedNames==2 and b.attributes.macrotext1:find('Main gate rare',1,true)
                and b.attributes.macrotext1:find('Service entrance rare',1,true))
            kind, mapID='none',21
            tick()
            assert(b.attributes.macrotext1=='/targetexact Other zone rare\\n/cleartarget [dead]')
        ''')

    def test_bar_button_tracks_active_world_map_rare_and_checks_again_on_click(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute('''
            GetBuildInfo=function() return '1.60.1','','',16001 end
            RegisterStateDriver=function(frame,state,condition)
                frame.stateDrivers=frame.stateDrivers or {}
                frame.stateDrivers[state]=condition
            end
            RSOverlayMixin={OnAcquired=function() end}
            local rs={db={char={overlayActive={}},global={}}}
            local ace={GetAddon=function(_,name) if name=='RareScanner' then return rs end end}
            local originalLibStub=LibStub
            LibStub=function(name, silent)
                if name=='AceAddon-3.0' then return ace end
                return originalLibStub(name, silent)
            end
            QuestTargetsSettingsDB={preferences={language='enUS'}}; boot()
            local b=NS.RareScanner.markButton
            assert(b:IsShown() and b:GetAlpha()<1 and b.attributes.macrotext1==nil)
            assert(NS.UI.settings.rareScannerToggle.caption:GetText()=='Show rare targeting button')
            local panel=NS.UI.settings
            local command='CLICK QuestTargetsRareScannerMark:LeftButton'
            assert(GetBindingKey(command)==nil and b.clicks[1]=='AnyUp')
            assert(panel.rareScannerHotkey.enabled and panel.rareScannerHotkey2.enabled)
            panel.rareScannerHotkey.scripts.OnClick(panel.rareScannerHotkey)
            panel.rareScannerHotkey.scripts.OnKeyDown(panel.rareScannerHotkey,'R')
            panel.rareScannerHotkey2.scripts.OnClick(panel.rareScannerHotkey2)
            panel.rareScannerHotkey2.scripts.OnKeyDown(panel.rareScannerHotkey2,'T')
            local first,second=GetBindingKey(command)
            assert(first=='R' and second=='T' and GetBindingAction('T')==command)
            assert(panel.rareScannerHotkey:GetText()=='R' and panel.rareScannerHotkey2:GetText()=='T')
            local applyCombatState=assert(loadstring('return function(self,newstate) '
                .. b:GetAttribute('_onstate-qtcombat') .. ' end'))()
            assert(b.stateDrivers.qtcombat=='[combat] combat; ready')
            assert(not b.stateDrivers.visibility and b.parent==UIParent)
            local function macroHas(name)
                return (b.attributes.macrotext1 or ''):find(name,1,true)
            end
            local function mark(id, name, isNpc, group)
                rs.db.char.overlayActive[id]={timestamp=100}
                local poi={entityID=id,name=name,isNpc=isNpc}
                RSOverlayMixin:OnAcquired(0,0,0,0,0,
                    group and poi or {POI=poi}, group)
                tick()
            end
            mark(11,'Singer',true)
            assert(b:IsShown() and b:GetAlpha()==1 and macroHas('Singer'))
            assert(b.barAnchor==NS.UI.master)
            NS.UI.settings.rareScannerToggle.scripts.OnClick()
            assert(b:IsShown() and b:GetAlpha()==0 and macroHas('Singer') and GetBindingAction('T')==command)
            assert(NS.UI.master.entry.names['Singer'])
            b.scripts.PreClick(b,'LeftButton',false)
            assert(macroHas('Singer'))
            NS.UI.settings.rareScannerToggle.scripts.OnClick()
            assert(b:IsShown())
            mark(5,'Other rare',true,{})
            mark(99,'A chest',false)
            assert(macroHas('Other rare') and macroHas('Singer') and not macroHas('A chest'))
            rs.db.char.overlayActive[5]=nil
            applyCombatState(b,'combat')
            combat=true
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b:IsShown() and b.barAnchor==NS.UI.master)
            assert(not b:GetAttribute('type1') and macroHas('Other rare'))
            combat=false
            applyCombatState(b,'ready')
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b:IsShown() and b:GetAttribute('type1')=='macro')
            assert(macroHas('Singer') and not macroHas('Other rare'))
            units.target={name='Singer'}
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.attributes.macrotext1==nil, 'a single-name list must also keep the target')
            units.target.player=true
            b.scripts.PreClick(b,'LeftButton',false)
            assert(macroHas('Singer'), 'a player with the same name must not block the search')
            units.target={name='Singer',dead=true}
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.attributes.macrotext1:find('/cleartarget [dead]',1,true),
                'a single unmarked target must also discard corpses')
            units.target=nil
            plate('Singer','','')
            C_Ping={SendMacroPing=function() end}
            local markers={[2]='/tm ', [3]='/ping '}
            for mode=1,3 do
                NS.app.db.targetFeedback={rare=mode}
                b.scripts.PreClick(b,'LeftButton',false)
                local macro=b.attributes.macrotext1
                assert(macro:find('/targetexact [nocombat] Singer',1,true))
                assert(macro:find('/cleartarget [dead]',1,true) and #macro<=NS.Core.MACRO_BYTES)
                if markers[mode] then assert(macro:find(markers[mode],1,true)) end
            end
            NS.app.db.targetFeedback={rare=1}
            nameplates, units.nameplate1={}, nil
            rs.db.char.overlayActive[11]=nil
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.attributes.macrotext1==nil)
            tick()
            assert(b:IsShown() and b:GetAlpha()<1)
            local expected={}
            for i=1,11 do
                expected[i]='Marked rare '..string.char(64+i)..string.rep('x',25)
                mark(i,expected[i],true)
            end
            local attempted={}
            b.scripts.PreClick(b,'LeftButton',false)
            local nextPage=b.markIndex
            units.target={name=expected[1]}
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.attributes.macrotext1==nil and b.markIndex==nextPage, 'a repeat click must keep the selected rare')
            units.target.friendly=true
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.attributes.macrotext1==nil and b.markIndex==nextPage, 'a listed friendly NPC is also a valid rare')
            units.target.dead=true
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.attributes.macrotext1 and b.markIndex~=nextPage, 'a dead rare must not block the search')
            units.target=nil
            for i=1,11 do
                tick()
                b.scripts.PreClick(b,'LeftButton',false)
                assert(#b.attributes.macrotext1<=NS.Core.MACRO_BYTES)
                for _,name in ipairs(expected) do
                    if macroHas(name) then attempted[name]=true end
                end
            end
            for _,name in ipairs(expected) do assert(attempted[name], name) end
        ''')

    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute('''
            GetBuildInfo=function() return '1.60.1','','',16001 end
            function RegisterStateDriver(frame, state, condition)
                frame.stateCondition=condition
            end
            local methods=getmetatable(Minimap).__index
            function methods:GetParent() return self.parent end
            function methods:GetChildren() return unpack(self.children or {}) end
            RSMinimapPinMixin={OnEnter=function(self) self.tooltipShown=true end}
            pins={AddMinimapIconMap=function() end}
            LibStub=function(name, silent) if name=='HereBeDragons-Pins-2.0' then return pins end end
            function rarePin(name, npc)
                local pin=CreateFrame('Frame',nil,Minimap)
                pin.POI={name=name,isNpc=npc,entityID=123}
                pin.OnEnter=RSMinimapPinMixin.OnEnter
                pin:SetScript('OnEnter',pin.OnEnter)
                pin:SetScript('OnLeave',function(self) self.tooltipShown=false end)
                return pin
            end
        ''')
        source = addon.ROOT / 'QuestTargets' / 'RareScanner.lua'
        self.assertTrue(source.exists(), 'RareScanner integration is missing')
        self.lua.execute('assert(loadstring(...))("QuestTargets", NS)', source.read_text(encoding='utf-8'))

    def test_hover_prepares_exact_target_and_recycled_pin_uses_new_name(self):
        self.lua.execute('''
            local pin=rarePin('Hogger',true)
            Minimap.children={pin}
            NS.RareScanner.Initialize()
            pin.scripts.OnEnter(pin)
            local b=NS.RareScanner.button
            assert(b:IsShown() and b.attributes.macrotext1=='/targetexact Hogger')
            assert(b.secure and b.parent~=pin and not pin.protected)
            assert(b.attributes['shift-type1']=='' and b.attributes['ctrl-type1']=='')
            pin.POI={name='Old Grizzlegut',isNpc=true,entityID=124}
            b.scripts.OnUpdate(b,0.1)
            assert(not b:IsShown())
            pin.scripts.OnEnter(pin)
            assert(b.attributes.macrotext1=='/targetexact Old Grizzlegut')
        ''')

    def test_ignores_treasure_unsafe_names_and_combat(self):
        self.lua.execute('''
            local pin=rarePin('Chest',false)
            Minimap.children={pin}
            NS.RareScanner.Initialize()
            local b=NS.RareScanner.button
            pin.scripts.OnEnter(pin)
            assert(not b:IsShown())
            pin.POI={isNpc=true,name='Hogger\\n/cast Fireball'}
            pin.scripts.OnEnter(pin)
            assert(not b:IsShown())
            combat=true
            pin.POI={isNpc=true,name='Hogger'}
            pin.scripts.OnEnter(pin)
            assert(not b:IsShown())
            combat=false
            pin.scripts.OnEnter(pin)
            assert(b:IsShown())
            assert(b.parent.stateCondition=='[combat] hide; show')
            pin:Hide()
            b.scripts.OnUpdate(b,0.1)
            assert(not b:IsShown())
        ''')

    def test_new_pins_are_hooked_and_other_addon_pins_are_ignored(self):
        self.lua.execute('''
            NS.RareScanner.Initialize()
            local pin=rarePin('Hogger',true)
            pins:AddMinimapIconMap({},pin)
            pin.scripts.OnEnter(pin)
            assert(NS.RareScanner.button:IsShown())
            NS.RareScanner.button.scripts.OnLeave(NS.RareScanner.button)
            local other=rarePin('Other',true)
            other.OnEnter=function() end
            other:SetScript('OnEnter',other.OnEnter)
            pins:AddMinimapIconMap({},other)
            other.scripts.OnEnter(other)
            assert(not NS.RareScanner.button:IsShown())
        ''')

    def test_combat_does_not_mutate_visible_button_or_protect_source_pin(self):
        self.lua.execute('''
            local pin=rarePin('Hogger',true)
            Minimap.children={pin}
            NS.RareScanner.Initialize()
            pin.scripts.OnEnter(pin)
            local b=NS.RareScanner.button
            combat=true
            pin.POI={isNpc=true,name='Different rare'}
            b.scripts.OnUpdate(b,0.1)
            b.scripts.OnLeave(b)
            pin:Hide()
            assert(b.attributes.macrotext1=='/targetexact Hogger')
            assert(not pin.protected and not Minimap.protected)
            combat=false
            for _, frame in ipairs(frames) do
                if frame.events.PLAYER_REGEN_ENABLED and frame.scripts.OnEvent then
                    frame.scripts.OnEvent(frame,'PLAYER_REGEN_ENABLED')
                end
            end
            assert(not b:IsShown() and b.attributes.macrotext1==nil)
        ''')

    def test_other_clients_and_missing_rarescanner_do_not_create_button(self):
        self.lua.execute('''
            GetBuildInfo=function() return '12.1.5','','',120105 end
            NS.RareScanner.Initialize()
            assert(NS.RareScanner.button==nil)
            GetBuildInfo=function() return '1.60.1','','',16001 end
            local mixin=RSMinimapPinMixin
            RSMinimapPinMixin=nil
            NS.RareScanner.Initialize()
            assert(NS.RareScanner.button==nil)
            RSMinimapPinMixin=mixin
            NS.RareScanner.Initialize()
            assert(NS.RareScanner.button)
        ''')

    def test_click_pulses_immediately_for_both_target_results_and_fades(self):
        self.lua.execute('''
            local pin=rarePin('Hogger',true)
            Minimap.children={pin}
            NS.RareScanner.Initialize()
            pin.scripts.OnEnter(pin)
            local button=NS.RareScanner.button
            local pulse=NS.RareScanner.feedback
            assert(not pulse:IsShown())
            units.target={name='Hogger'}
            button.scripts.PostClick(button,'LeftButton',false)
            assert(pulse:IsShown() and not pulse.text)
            local initialWidth, initialAlpha=pulse:GetWidth(), pulse:GetAlpha()
            pulse.scripts.OnUpdate(pulse,0.2)
            assert(pulse:GetWidth()>initialWidth and pulse:GetAlpha()<initialAlpha)
            units.target=nil
            button.scripts.PostClick(button,'LeftButton',false)
            assert(pulse:IsShown() and pulse:GetWidth()==initialWidth)
            button.scripts.OnLeave(button)
            pulse.scripts.OnUpdate(pulse,0.5)
            assert(not pulse:IsShown())
        ''')

    def test_native_minimap_click_can_pulse_on_a_rare_without_a_hover_event(self):
        self.lua.execute('''
            local pin=rarePin('Singer',true)
            local chest=rarePin('Chest',false)
            Minimap.children={pin,chest}
            local nativeClicks=0
            Minimap:SetScript('OnMouseUp',function() nativeClicks=nativeClicks+1 end)
            NS.RareScanner.Initialize()
            local pulse=NS.RareScanner.feedback
            Minimap.scripts.OnMouseUp(Minimap,'LeftButton')
            assert(not pulse:IsShown() and nativeClicks==1)
            chest.mouseOver=true
            Minimap.scripts.OnMouseUp(Minimap,'LeftButton')
            assert(not pulse:IsShown())
            chest.mouseOver=false
            pin.mouseOver=true
            Minimap.scripts.OnMouseUp(Minimap,'RightButton')
            assert(not pulse:IsShown())
            Minimap.scripts.OnMouseUp(Minimap,'LeftButton')
            assert(pulse:IsShown() and nativeClicks==4)
            assert(NS.RareScanner.button:GetAttribute('macrotext1')=='/targetexact Singer')
        ''')

    def test_modifier_right_down_and_combat_clicks_do_not_pulse(self):
        self.lua.execute('''
            local pin=rarePin('Hogger',true)
            Minimap.children={pin}
            NS.RareScanner.Initialize()
            pin.scripts.OnEnter(pin)
            local b=NS.RareScanner.button
            assert(b.scripts.PostClick, 'missing click result feedback')
            b.scripts.PostClick(b,'RightButton',false)
            b.scripts.PostClick(b,'LeftButton',true)
            shiftDown=true; b.scripts.PostClick(b,'LeftButton',false); shiftDown=false
            ctrlDown=true; b.scripts.PostClick(b,'LeftButton',false); ctrlDown=false
            altDown=true; b.scripts.PostClick(b,'LeftButton',false); altDown=false
            combat=true; b.scripts.PostClick(b,'LeftButton',false); combat=false
            flush()
            assert(not NS.RareScanner.feedback:IsShown())
        ''')


if __name__ == '__main__':
    unittest.main()
