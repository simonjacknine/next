"""Quest picker scope, spawn evidence, ordering and advanced tracker coverage."""
import unittest

import test_quest_targets as addon


class PickerModelTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp
    database = addon.QuestTargetsTests.database

    def test_spawn_evidence_outweighs_quest_header_and_nearest_other_zone_spawn(self):
        self.database()
        self.lua.execute("""
            local db, p = LibQuestieDB, NS.Proximity
            db.flavor.name = 'Forever'
            db.Support = {Get=function() return {private={areaIdToUiMapId={[10]=100, [20]=200}}} end}
            local reads = 0
            CreateVector2D=function(x,y) return {x=x,y=y} end
            C_Map={GetBestMapForUnit=function() return 100 end,
                GetPlayerMapPosition=function() reads=reads+1; return {x=.5,y=.5} end,
                GetWorldPosFromMapPos=function(id, pos) return 1, {x=1000*pos.x, y=1000*pos.y} end}
            GetRealZoneText=function() return 'Mulgore' end
            local function register(id, name, spawns)
                records.Npc[id]={name=name, spawns=spawns}
                p.Register(db, id, name)
            end
            register(13, 'Shared', {[10]={{90,50}}, [20]={{50,50}}})
            register(14, 'Local', {[10]={{51,50}}})
            register(15, 'Other', {[20]={{50,50}}})
            local function source(name, id, outside)
                return {name=name, refs={{key=id..':1', questID=id, title='Quest '..id,
                    done=0, total=1, outsideZoneNames=outside}}}
            end
            local entries={source('Shared',1), source('Local',1), source('Other',2),
                source('Unknown local',3), source('Unknown away',4),
                source(nil,5,{Remote=true}), source(nil,6)}
            local app={resolutionProvider=db, allEntries=entries, entries={entries[4]},
                allQuests={{id=1,zone='Elsewhere'},{id=2,zone='Mulgore'},{id=3,zone='MULGORE'},
                    {id=4,zone='Other Zone'},{id=5},{id=6}}, quests={{id=3,zone='MULGORE'}}}
            p.Sample()
            local nearby=NS.PickerModel.Quests(app,false)
            assert(#nearby==2 and nearby[1].questID==1 and nearby[2].questID==3)
            assert(table.concat(nearby[1].nameList,',')=='Local,Shared' and nearby[1].name=='Local')
            assert(p.Distance('Shared')==0 and p.EntryDistance(nearby[1], 'Shared')==160000)
            local watched=NS.PickerModel.Quests(app, false, true)
            assert(#watched==1 and watched[1].questID==3)
            local all=NS.PickerModel.Quests(app,true)
            assert(#all==5 and all[1].name=='Shared' and all[2].name=='Other')
            assert(all[5].name=='Remote' and all[5].names.Remote)
            nearby[1].nameList[1]='Changed'
            assert(NS.Core.QuestEntriesFor(app,true)[1].nameList[1]=='Local')
            assert(reads==1, 'rendering views must never resample player coordinates')
            app.allEntries={source(nil,7,{Local=true,Remote=true})}
            local resolved=NS.PickerModel.Quests(app,false)
            assert(#resolved==1 and #resolved[1].nameList==1 and resolved[1].name=='Local')
        """)

    def test_missing_zone_or_coordinates_keeps_named_targets_selectable(self):
        self.lua.execute("""
            boot()
            local model=NS.PickerModel
            local first=model.Quests(NS.app,false)
            assert(#first==1 and first[1].name=='Waldwolf')
            C_Map={GetBestMapForUnit=function() return 123 end}
            NS.Proximity.position={mapID=124,x=1,y=1,continent=1}
            assert(model.Quests(NS.app,false)[1].name=='Waldwolf')
            C_Map=nil
            assert(model.Quests(NS.app,true)[1].name=='Waldwolf')
        """)

    def test_tracker_scope_preserves_position_watch_filter_and_combat_state(self):
        self.lua.execute("""
            QuestTargetsDB={hidden=false, position={x=173,y=22}, groupQuestZones=false}
            GetRealZoneText=function() return 'Mulgore' end
            table.insert(quests, 1, {title='Mulgore',isHeader=true})
            quests[#quests+1]={title='Tanaris',isHeader=true}
            quests[#quests+1]={questID=3,title='Distant quest',objectives=quests[2].objectives}
            boot()
            local ui,app=NS.UI,NS.app
            assert(#app.questListRows==5 and ui.frame:IsShown() and not app.db.trackerNearbyOnly)
            assert(app.questListRows[1].zoneKey=='Mulgore' and app.questListRows[4].zoneKey=='Tanaris')
            local filter=ui.nearbyFilter
            assert(filter:GetNormalTexture():GetTexture()==136460 and filter:GetPushedTexture():GetTexture()==136460)
            assert(not filter:GetNormalTexture().desaturated and filter:GetNormalTexture().vertexColor[3]==1)
            filter:GetScript('OnEnter')(filter)
            assert(GameTooltip:GetText()==NS.L('trackerShowNearby'))
            local samples, sample = 0, NS.Proximity.Sample
            NS.Proximity.Sample=function() samples=samples+1; return sample() end
            ui.nearbyFilter.scripts.OnClick()
            assert(samples==1, 'turning on the local tracker needs a current position')
            assert(app.db.trackerNearbyOnly and #app.questListRows==1 and ui.rows[1].entry.questID==1)
            assert(filter:GetNormalTexture().vertexColor[3]<1 and GameTooltip:GetText()==NS.L('trackerShowAll'))
            assert(ui.frame.point[4]==173 and ui.frame.point[5]==22)
            assert(ui.search.point[1]==\'RIGHT\' and ui.search.point[2]==ui.addMobByName and ui.addCurrentMob:IsShown())
            combat=true
            ui.nearbyFilter.scripts.OnClick()
            assert(app.db.trackerNearbyOnly)
            combat=false
            ui.filter.scripts.OnClick()
            assert(app.db.watchedOnly and #app.questListRows==1)
            ui.nearbyFilter.scripts.OnClick()
            assert(not app.db.trackerNearbyOnly and #app.questListRows==2)
            assert(app.questListRows[1].zoneKey=='Mulgore' and ui.rows[2].entry.questID==1)
        """)
