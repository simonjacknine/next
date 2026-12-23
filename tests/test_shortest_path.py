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
        """)

    def test_explicit_mob_click_uses_current_position_and_cached_spawns(self):
        self.ready()
        self.lua.execute("""
            local row=start()
            local count=reads
            assert(requests==0 and #calls==0)
            assert(press(row,false)=="macro" and #calls==0)
            row:GetScript("OnEnter")(row)
            assert(GameTooltip.lines and GameTooltip.lines[#GameTooltip.lines]==NS.L("pickerRouteHint"))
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
            assert(row.entry.personal and row:GetAttribute("shift-type1")==nil)
            press(row,true)
            assert(#calls==0 and requests==0)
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
                    local row=start()
                    assert(row:GetAttribute("shift-type1")==nil)
                    press(row,true)
                    assert(#calls==0 and requests==0)
                """)
