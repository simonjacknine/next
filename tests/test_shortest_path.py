"""Shortest Path Forever handoff through actual Next! picker rows in Lua 5.1."""
import unittest

import test_quest_targets_proximity as proximity


class ShortestPathTests(unittest.TestCase):
    setUp = proximity.ProximityTests.setUp
    database = proximity.ProximityTests.database
    spatial = proximity.ProximityTests.spatial

    def ready(self, interface=16001):
        self.lua.globals().clientInterface = interface
        self.spatial()
        self.lua.execute("""
            function GetBuildInfo() return "", "", "", clientInterface end
            function C_Map.GetMapPosFromWorldPos(continent, point, map)
                assert(continent==1 and map==1412)
                return map,{x=point.x/1000,y=point.y/1000}
            end
            calls, requests, journey = {}, 0, {busy=false}
            api = {
                version=2,
                JourneyState=function() requests=requests+1; return journey end,
                Navigate=function(...) calls[#calls+1]={...}; return true end,
            }
            ShortestPathForever = {API=api}
            function openRow(id, name)
                if not panel:IsShown() then NS.TargetPicker.Toggle(NS.app) end
                for _,r in ipairs(panel.rows) do
                    if r.entry and r.entry.questID == id then
                        if not panel.expanded[id] then r.arrow:GetScript("OnClick")(r.arrow, "LeftButton") end
                        for i,j in ipairs(panel.rows) do
                            if j==r then
                                for k=i+1,#panel.rows do
                                    local v=panel.rows[k]
                                    if not v.entry or v.entry.questID then break end
                                    if v.entry.name == name then return v end
                                end
                            end
                        end
                    end
                end
                error("Missing row "..name)
            end
            function start()
                boot()
                panel=NS.TargetPicker.frame
                return openRow(1, "Waldwolf")
            end
            function press(row, shift)
                shiftDown=shift
                row:GetScript("PreClick")(row,"LeftButton",false)
                local action = row:GetAttribute(shift and "shift-type1" or "type1")
                row:GetScript("PostClick")(row,"LeftButton",false)
                shiftDown=false
                return action
            end
            function tooltip(row,enabled)
                GameTooltip:ClearLines()
                row:GetScript("OnEnter")(row)
                assert(GameTooltip:GetText()==(row.entry.title or row.entry.name))
                if enabled then
                    assert(#GameTooltip.lines==2 and GameTooltip.lines[1]==NS.L("pickerTargetHint"))
                    assert(GameTooltip.lines[2]==NS.L("pickerRouteHint"))
                else
                    for _,line in ipairs(GameTooltip.lines) do
                        assert(line~=NS.L("pickerTargetHint") and line~=NS.L("pickerRouteHint"))
                    end
                end
                row:GetScript("OnLeave")(row)
            end
        """)

    def test_explicit_mob_click_uses_current_position_and_cached_spawns(self):
        self.ready()
        self.lua.execute("""
            local row=start()
            local count=reads
            assert(requests==0 and #calls==0)
            assert(press(row,false)=="macro" and #calls==0)
            tooltip(panel.rows[1],false)
            tooltip(row,true)
            assert(requests==0 and #calls==0)
            px=.79
            assert(press(row,true)=="", "Shift must suppress the target macro")
            assert(#calls==1 and requests==1 and not panel:IsShown() and not panel.selection)
            local owner,map,x,y,title,kind=unpack(calls[1])
            assert(owner=="QuestTargets" and map==1412 and x==.8 and y==.5)
            assert(title=="Waldwolf" and kind=="objective" and reads==count)
            row=openRow(1,"Waldwolf")
            px=.5
            journey={busy=true,owner="QuestTargets"}
            press(row,true)
            assert(#calls==2 and calls[2][3]==.51 and reads==count)
        """)

    def test_quest_identity_and_multi_objective_selection(self):
        self.ready()
        self.lua.execute("""
            records.Npc[13]={name="Waldwolf",spawns={[215]={{50,50}}}}
            records.Item[100]={name="Wolfsfell",npcDrops={13}}
            records.Quest[1].objectives[1][2]={11}
            quests[1].objectives[2]={type="monster",text="Junger Waldwolf getötet: 0/1",numRequired=1}
            local row=start()
            press(row,true)
            assert(#calls==1 and calls[1][3]==.51, "ignore the namesake belonging to the other quest")
            press(openRow(1,"Junger Waldwolf"),true)
            assert(#calls==2 and calls[2][3]==.7)
            press(openRow(2,"Waldwolf"),true)
            assert(#calls==3 and calls[3][3]==.5)
        """)

    def test_never_take_over_user_guide_or_corpse_and_never_replay(self):
        self.ready()
        self.lua.execute("""
            local row=start()
            for _,state in ipairs({{busy=true},{busy=true,owner="RestedXP"},{busy=false,owner="Other"},
                {busy=true,owner="QuestTargets",blocked="corpse"},{busy=false,blocked="combat"},
                {busy=false,pending=true},{busy=false,settling=true},{}}) do
                journey=state
                assert(press(row,true)=="")
                assert(#calls==0 and panel:IsShown())
            end
            journey={busy=false}
            local attempts=requests
            combat=true; event("PLAYER_REGEN_DISABLED")
            assert(press(row,true)=="" and requests==attempts)
            assert(press(row,false)=="macro")
            combat=false; event("PLAYER_REGEN_ENABLED"); flush()
            event("ZONE_CHANGED_NEW_AREA")
            press(row,true)
            flush()
            assert(#calls==0 and requests==attempts)
        """)

    def test_missing_data_or_failed_api_cannot_change_target(self):
        self.ready()
        self.lua.execute("""
            local row=start()
            local saved=row:GetAttribute("macrotext1")
            local function rejected()
                assert(press(row,true)=="" and not panel.selection)
                assert(panel:IsShown() and row:GetAttribute("macrotext1")==saved)
            end
            local state,project=api.JourneyState,C_Map.GetMapPosFromWorldPos
            api.JourneyState=function() error("unavailable") end; rejected()
            api.JourneyState=function() return nil,"loading" end; rejected()
            api.JourneyState=state
            for _,v in ipairs({0/0,math.huge,-.1,100}) do
                C_Map.GetMapPosFromWorldPos=function() return 1412,{x=v,y=.5} end
                rejected()
            end
            C_Map.GetMapPosFromWorldPos=function() return 999,{x=.5,y=.5} end; rejected()
            C_Map.GetMapPosFromWorldPos=function() return 1412,{x=0,y=0} end; rejected()
            C_Map.GetMapPosFromWorldPos=function() return 1412,true end; rejected()
            C_Map.GetMapPosFromWorldPos=project
            mapID=999; rejected(); mapID=1412
            assert(#calls==0)
            api.Navigate=function() return false end; rejected()
            api.Navigate=function() error("bad call") end; rejected()
            ShortestPathForever=nil; rejected()
            assert(press(row,false)=="macro")
        """)

    def test_ambiguous_names_and_unresolved_spawns_cannot_route(self):
        self.ready()
        self.lua.execute("""
            records.Quest[1].objectives={[5]={{{10,11},999,"Waldwolf",1}}}
            records.Npc[11].name="Waldwolf"
            records.Npc[10].spawns={[215]={{51,50}}}
            local row=start()
            press(row,true)
            assert(#calls==0 and messages[#messages]:find(NS.L("pickerRouteUnknown"),1,true))
            records.Quest[1].objectives={{{10}}}
            NS.app:Refresh()
            local spawn=NS.Proximity.spawns[10]
            NS.Proximity.spawns[10]=nil
            local count=reads
            press(openRow(1,"Waldwolf"),true)
            assert(#calls==0 and reads==count)
            NS.Proximity.spawns[10]=spawn
            press(openRow(1,"Waldwolf"),true)
            assert(#calls==1 and calls[1][3]==.51)
        """)

    def test_recycled_row_and_no_background_navigation(self):
        self.ready()
        self.lua.execute("""
            QuestTargetsDB={myTargets={"Waldwolf","Wache","Händler","Chef","Wolf","Bär"}}
            local row=start()
            for i=1,20 do
                px=.5+i/100
                NS.app:Poll()
                event("ZONE_CHANGED"); flush()
            end
            assert(#calls==0 and requests==0)
            row=openRow(1,"Waldwolf")
            panel.personalTab:GetScript("OnClick")(panel.personalTab,"LeftButton")
            assert(row.entry.personal and row:GetAttribute("shift-type1")=="")
            assert(not row.entry.routeQuest and row.entry.name~="Waldwolf")
            press(row,true)
            assert(#calls==0 and panel:IsShown())
        """)

    def test_my_targets_routes_without_quests_and_keeps_left_click(self):
        self.ready()
        self.lua.execute("""
            quests={}
            -- Isolate the picker from the master button's own ranking lookup.
            QuestTargetsDB={myTargets={"Händler"},myTargetsIntegration=false}
            records.Npc[40]={name="Händler",spawns={[215]={{77,50},{54,50}}}}
            local lookups=0
            LibQuestieDB.Npc.IdsByName=function(name)
                lookups=lookups+1
                assert(name=="Händler")
                return {40}
            end
            boot()
            NS.TargetPicker.Toggle(NS.app)
            panel=NS.TargetPicker.frame
            local row=panel.rows[1]
            assert(row.entry.personal and row:GetAttribute("shift-type1")=="")
            tooltip(row,true)
            assert(press(row,false)=="macro")
            assert(row:GetAttribute("macrotext1"):find("Händler",1,true))
            assert(lookups==0 and #calls==0 and requests==0)
            px=.75
            assert(press(row,true)=="" and not panel:IsShown())
            local owner,map,x,y,name,kind=unpack(calls[1])
            assert(owner=="QuestTargets" and map==1412 and x==.77 and y==.5)
            assert(name=="Händler" and kind=="objective" and lookups==1)
            assert(not NS.Proximity.names["Händler"],"do not change quest ranking")
            local count=reads
            NS.TargetPicker.Toggle(NS.app)
            px=.5
            press(row,true)
            assert(#calls==2 and calls[2][3]==.54 and reads==count)
        """)

    def test_thrall_routes_across_continents_without_changing_proximity(self):
        self.ready()
        self.lua.execute("""
            quests={}
            QuestTargetsDB={myTargets={"Thrall"},myTargetsIntegration=false}
            LibQuestieDB.Support.Get=function() return {private={areaIdToUiMapId={[1637]=1454}}} end
            LibQuestieDB.Npc.IdsByName=function(name) assert(name=="Thrall"); return {4949} end
            records.Npc[4949]={name="Thrall",spawns={[1637]={{31.73,37.82}}}}
            mapID=1429
            C_Map.GetWorldPosFromMapPos=function(id,p)
                return id==1429 and 0 or 1,{x=p.x*1000,y=p.y*1000}
            end
            boot()
            local p=NS.Proximity
            NS.TargetPicker.Toggle(NS.app)
            panel=NS.TargetPicker.frame
            local row=panel.rows[1]
            assert(row.entry.personal and press(row,true)=="")
            assert(#calls==1 and not panel:IsShown(), "hand off the unique Orgrimmar spawn from Elwynn")
            local owner,map,x,y,name,kind=unpack(calls[1])
            assert(owner=="QuestTargets" and map==1454 and name=="Thrall" and kind=="objective")
            assert(math.abs(x-.3173)<1e-8 and math.abs(y-.3782)<1e-8)
            assert(not p.names.Thrall)
            p.Register(LibQuestieDB,4949,"Thrall")
            assert(not p.Distance("Thrall"), "never mix continents when ranking targets")
            assert(not p.NearestSpawn(LibQuestieDB,4949,{[215]=true}))
        """)

    def test_remote_route_never_guesses_or_skips_coordinate_validation(self):
        self.ready()
        self.lua.execute("""
            mapID=999
            boot()
            local p,db=NS.Proximity,LibQuestieDB
            p.Sample()
            local function route(spawns)
                records.Npc[40]={spawns=spawns}
                p.spawns[40],p.points[40]=nil,nil
                p.Spawns(db,40)
                return p.NearestSpawn(db,40)
            end
            for _,xy in ipairs({{0,0},{-1,15},{10,102},{0/0,2},{"10",10}}) do
                assert(not route({[215]={xy}}))
            end
            assert(not route({[215]={{50,40},{53,50}}}))
            assert(not route({[215]={{50,40}},[1234]={{50,40}}}))
            assert(not route({[1234]={{50,40}}}))
            db.flavor.name="Vanilla"
            assert(not route({[215]={{50,40}}}))
            db.EraToForever=function(id,x,y) assert(id==215); return x+3,y-1 end
            local map,x,y=route({[215]={{50,40}}})
            assert(map==1412 and x==.53 and y==.39)
        """)

    def test_moving_waypoint_does_not_refresh_quests_while_native_focus_is_unchanged(self):
        self.ready()
        self.lua.execute("""
            local tracked=0
            C_SuperTrack={GetSuperTrackedQuestID=function() return tracked end}
            local row=start()
            press(row,true)
            flush()
            local app=NS.app
            local read, count=NS.Core.ReadQuests, 0
            NS.Core.ReadQuests=function(...)
                count=count+1
                return read(...)
            end
            for i=1,60 do
                px=.5+i/1000
                event("SUPER_TRACKING_CHANGED"); flush()
                tick(); flush()
            end
            assert(count==0 and #calls==1 and requests==1, "waypoint updates must not rescan the log")
            tracked=2
            event("SUPER_TRACKING_CHANGED"); flush()
            assert(count==1 and app.db.focusQuestID==2)
            event("SUPER_TRACKING_CHANGED"); flush()
            assert(count==1)
            tracked=nil
            event("SUPER_TRACKING_CHANGED"); flush()
            assert(count==2 and not app.db.focusQuestID)
            event("QUEST_LOG_UPDATE"); event("SUPER_TRACKING_CHANGED"); flush()
            assert(count==3, "the waypoint must not suppress a real quest update")
        """)

    def test_movement_after_handoff_only_reranks_hidden_picker(self):
        self.ready()
        self.lua.execute("""
            QuestTargetsDB={hidden=true, trackerNearbyOnly=false}
            records.Item[100].itemDrops=nil
            local row=start()
            NS.app.db.masterMacroEnabled=true
            press(row,true)
            assert(#calls==1 and not panel:IsShown())
            tick(); flush()
            local builds, model = 0, NS.PickerModel.Quests
            NS.PickerModel.Quests=function(...)
                builds=builds+1
                return model(...)
            end
            local first=panel.rows[1].entry
            assert(first.questID==1)
            for i=1,60 do
                px=.5+i/1000
                tick(); flush()
            end
            assert(panel.rows[1].entry==first and builds==0, "movement must reuse the filtered quest list")
            px=.7
            tick()
            assert(builds==0 and #calls==1 and requests==1)
            assert(panel.rows[1].entry.questID==2 and panel.rows[1].entry.name=="Junger Waldwolf")
            assert(panel.rows[1]:GetAttribute("macrotext1"):find("Junger Waldwolf",1,true))
            mapID=999
            tick()
            assert(builds>0, "the zone filter must run on a different map")
            local after=builds
            NS.Proximity.Register(LibQuestieDB,12,"Other")
            px=.71
            tick()
            assert(builds>after and requests==1, "new spawn data must invalidate the filtered list")
        """)

    def test_hidden_picker_updates_the_prepared_macro_when_only_mob_order_changes(self):
        self.ready()
        self.lua.execute("""
            quests[2]=nil
            records.Quest[1].objectives[1][2]={11}
            quests[1].objectives[2]={type="monster",text="Junger Waldwolf getötet: 0/1",numRequired=1}
            local row=start()
            NS.app.db.masterMacroEnabled=true
            press(row,true)
            tick()
            local header=panel.rows[1]
            assert(header.entry.name=="Waldwolf")
            header.fallbackIndex=2
            px=.7
            tick()
            assert(header.entry.name=="Junger Waldwolf" and not header.fallbackIndex)
            local macro=header:GetAttribute("macrotext1")
            assert(macro:find("] Junger Waldwolf",1,true)<macro:find("] Waldwolf",1,true))
            assert(not panel:IsShown() and #calls==1 and requests==1)
        """)

    def test_my_targets_rejects_ambiguous_stale_or_busy_routes_and_combat(self):
        self.ready()
        self.lua.execute("""
            QuestTargetsDB={myTargets={"Waldwolf"}}
            local ids={10,45}
            LibQuestieDB.Npc.IdsByName=function() return ids end
            start()
            panel.personalTab:GetScript("OnClick")()
            local row=panel.rows[1]
            assert(press(row,true)=="" and #calls==0 and panel:IsShown())
            assert(messages[#messages]:find(NS.L("pickerRouteUnknown"),1,true))
            ids={10}
            journey={busy=true,owner="Other"}
            press(row,true)
            assert(#calls==0 and panel:IsShown())
            journey={busy=false}
            combat=true; event("PLAYER_REGEN_DISABLED")
            tooltip(row,false)
            assert(press(row,true)=="" and press(row,false)=="macro")
            combat=false; event("PLAYER_REGEN_ENABLED"); flush()
            assert(#calls==0)
            tooltip(row,true)
            shiftDown=true
            row:GetScript("PreClick")(row,"LeftButton",false)
            panel.questsTab:GetScript("OnClick")()
            row:GetScript("PostClick")(row,"LeftButton",false)
            assert(#calls==0 and panel:IsShown() and row:GetAttribute("shift-type1")==nil)
        """)

    def test_my_targets_async_index_never_replays_a_click(self):
        self.ready()
        self.lua.execute("""
            local ready=false
            LibQuestieDB.Npc.BuildNameIndexAsync=function() coroutine.yield(); ready=true end
            LibQuestieDB.Npc.IdsByName=function() assert(ready); return {10} end
            start()
            NS.MyTargets.Add(NS.app,"Waldwolf")
            panel.personalTab:GetScript("OnClick")()
            local row=panel.rows[1]
            assert(press(row,true)=="" and #calls==0 and panel:IsShown())
            assert(messages[#messages]:find(NS.L("pickerRouteLoading"),1,true))
            flush(); flush()
            assert(ready and #calls==0)
            press(row,true)
            assert(#calls==1 and calls[1][3]==.51)
        """)

    def test_my_targets_no_addon_or_missing_spawns(self):
        self.ready()
        self.lua.execute("""
            QuestTargetsDB={myTargets={"Wache"},myTargetsIntegration=false}
            ShortestPathForever=nil
            LibQuestieDB.Npc.IdsByName=function() return {40} end
            local questRow=start()
            tooltip(questRow,false)
            panel.personalTab:GetScript("OnClick")()
            local row=panel.rows[1]
            tooltip(row,false)
            assert(row:GetAttribute("shift-type1")==nil and press(row,false)=="macro")
            assert(requests==0 and #calls==0)
            ShortestPathForever={API=api}
            event("ADDON_LOADED","ShortestPathForever")
            NS.TargetPicker.PersonalChanged(NS.app)
            tooltip(row,true)
            assert(press(row,true)=="" and panel:IsShown() and #calls==0)
            assert(messages[#messages]:find(NS.L("pickerRouteUnknown"),1,true))
            records.Npc[40]={name="Wache",spawns={[215]={{53,50}}}}
            press(row,true)
            assert(#calls==1 and calls[1][3]==.53,"a missing spawn must not be cached as empty")
        """)

    def test_era_conversion_and_zone_boundaries(self):
        self.ready()
        self.lua.execute("""
            LibQuestieDB.flavor.name="Vanilla"
            LibQuestieDB.EraToForever=function(id,x,y)
                assert(id==215)
                return x+3,y-1
            end
            local row=start()
            assert(NS.Proximity.NearestSpawn(LibQuestieDB,10,{[99]=true})==nil)
            press(row,true)
            assert(#calls==1 and calls[1][3]==.54 and calls[1][4]==.49)
        """)

    def test_no_interference_on_other_clients_or_without_a_compatible_api(self):
        for interface in (120107,11509,20506,50504,16001):
            with self.subTest(interface=interface):
                self.setUp()
                self.ready(interface)
                self.lua.execute("""
                    if clientInterface==16001 then api.version=3 end
                    QuestTargetsDB={myTargets={"Waldwolf"}}
                    local row=start()
                    assert(row:GetAttribute("shift-type1")==nil)
                    tooltip(row,false)
                    press(row,true)
                    panel.personalTab:GetScript("OnClick")()
                    local saved=panel.rows[1]
                    tooltip(saved,false)
                    assert(saved:GetAttribute("shift-type1")==nil and press(saved,false)=="macro")
                    assert(#calls==0 and requests==0)
                """)
