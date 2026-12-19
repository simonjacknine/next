"""Count work instead of depending on host-specific frame timings."""
import unittest

import test_quest_targets as addon
import test_quest_targets_master_macro as harness
import test_quest_targets_proximity as spatial


class ZonePerformanceTests(unittest.TestCase):
    database = addon.QuestTargetsTests.database

    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        harness.MasterMacroTests.mock_macros(self)
        spatial.ProximityTests.spatial(self)
        self.lua.execute("""
            zone,areas,lookup,readLog='Forest',0,{},0
            GetRealZoneText=function() return zone end
            GetZoneText=GetRealZoneText
            C_Map.GetAreaInfo=function(id)
                areas=areas+1
                return id==215 and 'Forest' or 'Desert'
            end
            local get=LibQuestieDB.Quest.Get
            LibQuestieDB.Quest.Get=function(id,key)
                lookup[id]=(lookup[id] or 0)+1
                return get(id,key)
            end
            local read=NS.Core.ReadQuests
            NS.Core.ReadQuests=function(...)
                readLog=readLog+1
                return read(...)
            end
            function clearCounts() areas,lookup,readLog,reads=0,{},0,0 end
        """)

    def test_subzone_reuses_resolution_but_refreshes_progress_and_real_zone_changes(self):
        self.lua.execute("""
            boot()
            local app=NS.app
            clearCounts()
            for i=1,5 do
                event('ZONE_CHANGED')
                event('ZONE_CHANGED_INDOORS')
                flush()
            end
            assert(not next(lookup) and areas==0 and reads==0,'same zone resolved the entire quest log')
            assert(readLog==0,'soft zone event rebuilt the quest list')
            quests[1].objectives[1].text='Waldwolf getötet: 3/8'
            quests[1].objectives[1].numFulfilled=3
            event('QUEST_LOG_UPDATE')
            event('ZONE_CHANGED')
            flush()
            assert(lookup[1] and not lookup[2])
            assert(app.allQuests[1].objectives[1].done==3)
            zone='Desert'
            event('ZONE_CHANGED_INDOORS')
            flush()
            assert(NS.Database.BlockedByZone(1,1))
            assert(not NS.UI.master.entry.names.Waldwolf)
            assert(NS.UI.master.entry.names['Alter Waldwolf'])
            zone='Forest'
            event('ZONE_CHANGED')
            flush()
            assert(NS.UI.master.entry.names.Waldwolf and not NS.Database.BlockedByZone(1,1))
        """)

    def test_zone_events_do_not_swallow_world_provider_or_manual_invalidations(self):
        self.lua.execute("""
            boot()
            clearCounts()
            event('ZONE_CHANGED_NEW_AREA')
            event('ZONE_CHANGED')
            flush()
            assert(lookup[1] and lookup[2])
            clearCounts()
            event('PLAYER_ENTERING_WORLD')
            event('ZONE_CHANGED_INDOORS')
            flush()
            assert(lookup[1] and lookup[2])
            clearCounts()
            NS.app:Refresh(true)
            assert(lookup[1] and lookup[2])
            clearCounts()
            local replacement={}
            for key,v in pairs(LibQuestieDB) do replacement[key]=v end
            LibQuestieDB=replacement
            event('ZONE_CHANGED')
            flush()
            assert(lookup[1] and lookup[2])
        """)

    def test_a_missing_spawn_does_not_repeat_all_quest_work_while_idle(self):
        self.lua.execute("""
            records.Npc[11].spawns=nil
            boot()
            clearCounts()
            local cache=NS.app.resolutionCache
            for second=1,125 do
                mockTime=second
                tick()
                flush()
            end
            assert(reads>0 and reads<=7,'missing spawn must retry with backoff')
            assert(readLog==0 and not next(lookup) and areas==0,'global refresh on each failed lookup')
            assert(NS.app.resolutionCache==cache and NS.UI.master.entry.names['Junger Waldwolf'])
            records.Npc[11].spawns={[99]={{61,22}}}
            mockTime=190
            tick()
            flush()
            assert(not lookup[1] and lookup[2], 'only the item quest depends on the missing source')
            assert(not NS.UI.master.entry.names['Junger Waldwolf'])
            assert(NS.UI.master.entry.names.Waldwolf and not NS.Proximity.retryAt)
        """)

    def test_recovered_shared_spawn_invalidates_both_quests_after_combat(self):
        self.lua.execute("""
            records.Npc[10].spawns=nil
            boot()
            clearCounts()
            combat=true
            event('PLAYER_REGEN_DISABLED')
            records.Npc[10].spawns={[99]={{61,22}}}
            mockTime=3
            tick()
            flush()
            assert(reads==0 and not next(lookup))
            combat=false
            event('PLAYER_REGEN_ENABLED')
            tick()
            flush()
            assert(lookup[1] and lookup[2])
            assert(not NS.UI.master.entry.names.Waldwolf)
            assert(NS.Database.BlockedByZone(1,1))
        """)

    def test_map_switch_reuses_valid_world_points_and_retries_partial_projections(self):
        self.lua.execute("""
            local p=NS.Proximity
            local project=C_Map.GetWorldPosFromMapPos
            local projections, ready=0,false
            C_Map.GetWorldPosFromMapPos=function(id,pos)
                if id==1412 and pos.x~=0.5 then
                    projections=projections+1
                    if pos.x==0.7 and not ready then return end
                end
                return project(id,pos)
            end
            p.Register(LibQuestieDB,10,'Wolf')
            p.Register(LibQuestieDB,11,'Cub')
            p.Sample()
            assert(p.Distance('Wolf')==100 and not p.Distance('Cub'))
            projections=0
            ready=true
            mapID,px=1413,0.8
            p.Sample()
            assert(p.Distance('Wolf')==0 and p.Distance('Cub')==10000)
            assert(projections==1,'re-projected already valid spawn points')
            mapID=nil
            p.Sample()
            assert(not p.Distance('Wolf'))
            mapID,px=1412,0.5
            p.Sample()
            assert(p.Distance('Wolf')==100 and projections==1)
            mapID=999
            p.Sample()
            assert(not p.Distance('Wolf'), 'cannot use old continent coordinates')
        """)

    def test_map_only_change_refreshes_views_without_rereading_questiedb(self):
        self.lua.execute("""
            boot()
            clearCounts()
            local old=NS.app.allEntries
            mapID=1413
            event('ZONE_CHANGED_INDOORS')
            flush()
            assert(NS.app.allEntries~=old and not next(lookup))
            old=NS.app.allEntries
            event('ZONE_CHANGED')
            flush()
            assert(NS.app.allEntries==old)
            event('ZONE_CHANGED')
            event('QUEST_LOG_UPDATE')
            flush()
            assert(NS.app.allEntries~=old)
        """)

    def test_subzone_without_map_evidence_keeps_normal_refresh(self):
        self.lua.execute("""
            C_Map=nil
            boot()
            clearCounts()
            event('ZONE_CHANGED')
            flush()
            assert(readLog>0)
        """)

    def test_zone_name_alone_does_not_hide_unavailable_player_map(self):
        self.lua.execute("""
            mapID=nil
            boot()
            clearCounts()
            event('ZONE_CHANGED_INDOORS')
            flush()
            assert(readLog>0)
        """)

    def test_subzone_and_retry_in_same_batch_do_not_lose_recovery(self):
        self.lua.execute("""
            records.Npc[11].spawns=nil
            boot()
            clearCounts()
            mockTime=3
            records.Npc[11].spawns={[99]={{61,22}}}
            event('ZONE_CHANGED')
            flush()
            assert(readLog==1 and lookup[2] and not lookup[1])
            assert(not NS.UI.master.entry.names['Junger Waldwolf'])
            assert(not NS.Proximity.retryAt)
        """)
