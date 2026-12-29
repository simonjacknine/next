"""Master activation across the real binding, the UI and the managed action bar slot."""
import unittest
from xml.etree import ElementTree

import test_quest_targets as addon
import test_quest_targets_master_macro as harness
import test_quest_targets_proximity as proximity


class MasterActivationTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp
    database = addon.QuestTargetsTests.database

    def master_binding(self):
        bindings = ElementTree.parse(addon.ROOT / 'QuestTargets' / 'Bindings.xml')
        return bindings.find("Binding[@header='QUESTTARGETS']").get("name")

    def setup_actions(self, interface=16001):
        harness.MasterMacroTests.mock_macros(self, interface)
        proximity.ProximityTests.spatial(self)
        self.lua.globals().masterBinding = self.master_binding()
        self.lua.execute(r"""
            QuestTargetsDB={language='enUS',autoMark=true,markerIcon=8,masterAllModules=true}
            quests={}
            dane,drusilla='Dane Winslow','Drusilla La Salle'
            LibQuestieDB.flavor.name=({[11509]='Vanilla',[20506]='TBC',[50504]='Mists'})[macroTestInterface] or 'Forever'
            records.Npc[6373]={name=dane,spawns={[12]={{50.05,42.69}}}}
            records.Npc[459]={name=drusilla,spawns={[12]={{49.87,42.65}}}}
            LibQuestieDB.Support={Get=function() return {private={areaIdToUiMapId={[12]=1429}}} end}
            LibQuestieDB.Npc.IdsByName=function(n)
                if n==dane then return {6373} elseif n==drusilla then return {459} end
            end
            px,py,mapID=0.497,0.427,1429
            C_Map.GetWorldPosFromMapPos=function(_,p)return 1,{x=p.x*3470,y=p.y*2313} end
            targets={dane,drusilla}
            local rxp={RXPFrame={activeSteps={}}, GetCreatureName=function() end,
                targeting={GetCurrentTargets=function() return targets, {}, {} end}}
            local orig=LibStub
            LibStub=function(name,silent)
                if name=='AceAddon-3.0' then return {GetAddon=function(_,a)
                    if a=='RXPGuides' then return rxp end
                end} end
                return orig(name,silent)
            end
            boot()
            master=NS.UI.master
            function click(key)
                local name,button=masterBinding:match('^CLICK (.+):(.+)$')
                local b=key and assert(_G[name]) or master
                b.scripts.PreClick(b,button,false)
                local body=b:GetAttribute('macrotext1')
                b.scripts.PostClick(b,button,false)
                return body
            end
            -- Emulate the client's same-press readback, not protected targeting.
            function prepareSlot()
                local command,action=macroBody:match('^(/%w+) (%w+)\n')
                assert(command==SLASH_QUESTTARGETSMASTER1 and action=='prepare',macroBody)
                SlashCmdList.QUESTTARGETSMASTER(action)
                assert(#macroBody<=255 and not macroBody:find('/run ',1,true)
                    and not macroBody:find('/script ',1,true),macroBody)
                local commands,callback=macroBody:match('^[^\n]+\n(.-)/nxt (c %d+)$')
                if commands then commands=commands:gsub('\n$','') end
                return commands,callback
            end
            function slot()
                local commands,callback=prepareSlot()
                if callback then SlashCmdList.QUESTTARGETSMASTER(callback) end
                return commands
            end
        """)

    def test_managed_script_macros_upgrade_in_place_without_script_permission(self):
        for saved, cached in (('idle', 'idle'), ('active', 'active'), ('idle', 'active'),
                              ('active', 'idle'), ('idle', 'edited')):
            with self.subTest(saved=saved, cached=cached):
                self.setUp()
                harness.MasterMacroTests.mock_macros(self)
                self.lua.execute(r"""
                    local saved,cached=...
                    local legacy='/run Next_Prepare()\n'
                    local bodies={
                        idle=legacy..'/stopmacro',
                        active=legacy..NS.Core.Macro('Wolf',{startEmpty=true})..'\n/nxt c 39',
                    }
                    bodies.edited=bodies.active:gsub('Next_Prepare','My_Prepare')
                    QuestTargetsDB={masterMacroEnabled=true,masterMacroBody=bodies[saved]}
                    macroIndex,macroBody=121,bodies[cached]:gsub('\n','\r\n')..'\r\n'
                    GetMacroInfo=function() return 'Next!',NS.MasterMacro.Icon,macroBody end
                    boot()
                    if cached=='edited' then
                        assert(edits==0 and not NS.MasterMacro.OwnedIndex(NS.app))
                        return
                    end
                    assert(macroIndex==121 and NS.MasterMacro.OwnedIndex(NS.app)==121)
                    assert(macroBody:match('^/nxt prepare\n') and not macroBody:find('/run',1,true),macroBody)
                    assert(macroBody==NS.app.db.masterMacroBody)
                """, saved, cached)

    def test_preparation_dispatch_rejects_extra_arguments(self):
        self.setup_actions()
        self.lua.execute(r"""
            local calls=0
            NS.UI.PrepareMaster=function() calls=calls+1 end
            for _,input in ipairs({'prepare 2','prepare()','prepare /run x','p',''}) do
                SlashCmdList.QUESTTARGETSMASTER(input)
            end
            assert(calls==0)
            SlashCmdList.QUESTTARGETSMASTER('prepare')
            assert(calls==1)
        """)

    def test_saved_friendly_survives_guide_change_on_all_master_inputs(self):
        for gamepad in (False, True):
            with self.subTest(gamepad=gamepad):
                self.setUp()
                self.setup_actions()
                self.lua.execute(r"""
                    local pad=...
                    InputUtil={IsGamepadUIEnabled=function() return pad end}
                    targets={dane}
                    local npc={name=dane,friendly=true,guid='npc6373'}
                    units.target=npc
                    QuestTargets_AddCurrentTarget()
                    assert(NS.app.db.myTargets[1]==dane)
                    assert(NS.Core.ValidCurrentTarget(master.entry))
                    targets={}
                    NS.TargetActions.Sync(NS.app)
                    local hotkey=function() return click(true) end
                    for _,press in ipairs({slot,click,hotkey,slot}) do
                        units.target=nil
                        event('PLAYER_TARGET_CHANGED'); flush()
                        local body=assert(press())
                        assert(body:find(dane..'\n/cleartarget [dead]',1,true),body)
                        assert(not body:find('[noharm]',1,true) and not body:find('/startattack',1,true),body)
                        assert(body:find('/tm [exists,nodead] !8',1,true),body)
                        if pad then assert(body:find('/targetexact '..dane,1,true),body) end
                        units.target=npc
                        event('PLAYER_TARGET_CHANGED'); flush()
                        assert(NS.Core.ValidCurrentTarget(master.entry))
                        assert(not press():find('/targetexact',1,true))
                        flush()
                    end
                    plate(dane).friendly=true
                    units.target=nil
                    assert(slot():find(dane,1,true) and NS.Core.lastClick.unit=='nameplate1')
                    flush()
                    NS.app.db.myTargetsIntegration=false
                    NS.TargetActions.Sync(NS.app)
                    assert(not master.entry.names[dane])
                    units.target=npc
                    assert(not NS.Core.ValidCurrentTarget(master.entry))
                """, gamepad)

    def gold_dust(self, interface=16001):
        self.setup_actions(interface)
        # QuestieDB 1.1.17 Forever, item 773. Only the nearest Elwynn spawn
        # of each drop source is needed for the short walk in issue #165.
        self.lua.execute("""
            targets={}
            local drops={40,327,475,476,248464,248474}
            records.Quest[47]={name='Gold Dust Exchange', objectives={[3]={{773}}}}
            records.Item[773]={name='Gold Dust',npcDrops=drops}
            records.Npc[40]={name='Kobold Miner',spawns={[12]={{41.60,80.04}}}}
            records.Npc[327]={name='Goldtooth',spawns={[12]={{41.71,78.03}}}}
            records.Npc[475]={name='Kobold Tunneler',spawns={[12]={{41.79,79.67}}}}
            records.Npc[476]={name='Kobold Geomancer',spawns={[12]={{60.97,56.51}}}}
            records.Npc[248464]={name='Nimsy',spawns={[12]={{41.62,79.90}}}}
            records.Npc[248474]={name='Geosculptor Yip',spawns={[12]={{61.38,48.93}}}}
            quests={{questID=47,title='Gold Dust Exchange',watched=true, objectives={
                {type='item',text='Gold Dust: 0/10',numFulfilled=0,numRequired=10,finished=false}}}}
            px,py=.4162,.7990
            NS.app:Refresh()
            plate('Kobold Tunneler','Gold Dust Exchange','Gold Dust: 0/10')
        """)

    def test_gold_dust_search_reaches_visible_tunneler_on_each_master_input(self):
        for action in ('button', 'binding', 'macro'):
            for moving in (False, True):
                for marking in (True, False):
                    with self.subTest(action=action, moving=moving, marking=marking):
                        self.setUp()
                        self.gold_dust()
                        self.lua.execute(r"""
                            local action,moving,marking=...
                            NS.app.db.targetFeedback={master=marking and 2 or 1}
                            local press=({button=click,binding=function() return click(true) end,macro=slot})[action]
                            local seen,hits={},{}
                            for i=1,10 do
                                local body=assert(press())
                                assert(#body<=255 and (body:find('/tm ',1,true)~=nil)==marking,body)
                                assert(NS.Core.lastCycle.candidates==1 and #master.entry.nameList==6)
                                if i==1 then
                                    assert(master.entry.nameList[3]=='Kobold Tunneler')
                                    assert(body:match('/targetexact %[noexists%] ([^\n]+)')=='Nimsy',body)
                                end
                                for name in body:gmatch('/targetexact %[noexists%] ([^\n]+)') do
                                    seen[name]=true
                                    if name=='Kobold Tunneler' then hits[#hits+1]=i end
                                end
                                flush()
                                if moving then py=py+1/2313 end
                            end
                            for _,name in ipairs(master.entry.nameList) do assert(seen[name],name) end
                            if marking then assert(table.concat(hits,',')=='2,5,8',table.concat(hits,',')) end
                        """, action, moving, marking)

    def test_newly_visible_miner_gets_one_retry_without_starving_the_tunneler(self):
        for action in ('button', 'binding', 'macro'):
            for movement in (0, 1, 3.5):
                with self.subTest(action=action, movement=movement):
                    self.setUp()
                    self.gold_dust()
                    self.lua.execute(r"""
                        local action,step=...
                        local press=({button=click,binding=function() return click(true) end,macro=slot})[action]
                        nameplates,units={},{}
                        local miner='Kobold Miner'
                        assert(press():find(miner,1,true))
                        flush()
                        py=py+step/2313
                        plate(miner,'Gold Dust Exchange','Gold Dust: 0/10')
                        -- A real click must see the new unit even before a tick or plate event.
                        local retry=press()
                        assert(retry:find(miner,1,true),retry)
                        flush()
                        local seen={}
                        for i=1,5 do
                            local body=press()
                            for name in body:gmatch('/targetexact %[noexists%] ([^\n]+)') do seen[name]=true end
                            if i==1 then assert(not body:find(miner,1,true),body) end
                            flush()
                            if seen['Kobold Geomancer'] and seen['Geosculptor Yip'] then break end
                        end
                        assert((seen['Kobold Tunneler'] or retry:find('Kobold Tunneler',1,true))
                            and seen['Goldtooth'] and seen['Kobold Geomancer'] and seen['Geosculptor Yip'])
                    """, action, movement)

    def test_visible_miner_is_prepared_before_lockdown_without_spending_another_click(self):
        for step in (0, 1, 3.5):
            for refresh in ('event', 'poll'):
                with self.subTest(step=step, refresh=refresh):
                    self.setUp()
                    self.gold_dust()
                    self.lua.execute(r"""
                        local step,refresh=...
                        nameplates,units={},{}
                        local miner='Kobold Miner'
                        assert(click(true):find(miner,1,true))
                        flush()
                        py=py+step/2313
                        plate(miner,'Gold Dust Exchange','Gold Dust: 0/10')
                        if refresh=='event' then
                            event('NAME_PLATE_UNIT_ADDED','nameplate1')
                            flush(); flush()
                        else
                            for i=1,3 do NS.app:Poll(); flush() end
                        end
                        local before=macroBody
                        local armed=master:GetAttribute('macrotext1')
                        assert(armed:find(miner,1,true) and before:find(miner,1,true),before)
                        assert(not armed:find('/targetexact [nocombat]',1,true))
                        combat=true; event('PLAYER_REGEN_DISABLED')
                        C_NamePlate.GetNamePlates=function() error('combat scan') end
                        for i=1,6 do
                            assert(click(true)==armed and click()==armed and prepareSlot()==armed)
                            assert(macroBody==before)
                        end
                    """, step, refresh)

    def test_guide_retries_a_new_plate_on_all_clients_even_without_quest_scans(self):
        for interface in (16001, 11509, 20506, 50504, 120107):
            with self.subTest(interface=interface):
                self.setUp()
                self.setup_actions(interface)
                self.lua.execute(r"""
                    targets={}
                    for i=1,20 do targets[i]=('Candidate %02d'):format(i) end
                    local first=slot()
                    assert(first:find(targets[2],1,true) and not first:find(targets[3],1,true))
                    flush()
                    plate(targets[2])
                    event('NAME_PLATE_UNIT_ADDED','nameplate1'); flush(); flush()
                    assert(macroBody:find(targets[2],1,true),macroBody)
                    assert(click(true):find(targets[2],1,true))
                    flush()
                    local seen={}
                    for i=1,12 do
                        py=py+1/2313
                        mockTime=i
                        NS.app:Poll()
                        local page=slot()
                        for n in page:gmatch('/targetexact %[noexists%] ([^\n]+)') do seen[n]=true end
                        flush()
                    end
                    for i=4,20 do assert(seen[targets[i]],targets[i]) end
                """)

    def test_idle_misses_expire_even_with_background_updates(self):
        self.gold_dust()
        self.lua.execute(r"""
            nameplates,units={},{}
            local first=click()
            flush()
            for i=1,120 do
                mockTime=i
                NS.app:Poll(); flush()
                if i==2 then assert(not macroBody:find('Nimsy',1,true),macroBody) end
            end
            assert(master:GetAttribute('macrotext1')==first,macroBody)
            assert(slot()==first)
            flush()
            assert(click(true):find('Kobold Tunneler',1,true))
        """)

    def test_large_steps_reconsider_the_nearest_name_without_restarting_every_press(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={}
            for i=1,8 do targets[i]='NPC '..i..string.rep('x',60) end
            local first=click()
            local seen={}
            for i=1,9 do
                py=py+45/2313
                mockTime=i
                NS.app:Poll(); flush()
                local body=slot()
                if i==1 then assert(body==first,body) end
                for n in body:gmatch('/targetexact %[noexists%] ([^\n]+)') do seen[n]=true end
                flush()
            end
            for _,name in ipairs(targets) do assert(seen[name],name) end
        """)

    def test_unrepresentable_first_name_does_not_block_the_rest_of_a_moving_guide(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={string.rep('界',60)}
            for i=2,7 do targets[i]='NPC '..i..string.rep('x',62) end
            for i=2,7 do
                py=py+1/2313
                local body=slot()
                assert(body:find(targets[i],1,true) and not body:find('界',1,true),body)
                flush()
            end
        """)

    def test_plate_retry_with_managed_slot_disabled_uses_the_button_only(self):
        self.setup_actions()
        self.lua.execute(r"""
            NS.app.db.masterMacroEnabled=false
            local before=macroBody
            targets={}
            for i=1,7 do targets[i]='NPC '..i..string.rep('x',62) end
            assert(click(true):find(targets[1],1,true))
            assert(click():find(targets[2],1,true))
            plate(targets[2])
            event('NAME_PLATE_UNIT_ADDED','nameplate1')
            flush()
            NS.app:Poll(); flush()
            combat=true
            local armed=click(true)
            assert(armed:find(targets[2],1,true),armed)
            assert(macroBody==before)
        """)

    def test_plate_refresh_replaces_stale_evidence_and_respects_unit_filters(self):
        self.gold_dust()
        self.lua.execute(r"""
            nameplates,units={},{}
            click(); flush()
            local miner='Kobold Miner'
            local unit=plate(miner,'Gold Dust Exchange','Gold Dust: 0/10')
            local calls=0
            local read=C_NamePlate.GetNamePlates
            C_NamePlate.GetNamePlates=function() calls=calls+1; return read() end
            for _,flag in ipairs({'dead','player','friendly'}) do
                unit[flag]=true
                NS.app:Poll(); flush()
                assert(not macroBody:find(miner,1,true),macroBody)
                unit[flag]=nil
            end
            NS.app:Poll(); flush()
            assert(calls==4 and macroBody:find(miner,1,true),calls)
            nameplates,units={},{}
            event('NAME_PLATE_UNIT_REMOVED','nameplate1'); flush()
            assert(not macroBody:find(miner,1,true),macroBody)
            assert(click(true):find('Kobold Tunneler',1,true))
        """)

    def test_prepared_slot_misses_do_not_ping_pong_between_changing_leaders(self):
        self.setup_actions()
        self.lua.execute(r"""
            local names={}
            for i=1,6 do names[i]='Guide '..i..string.rep('x',62) end
            targets=names
            local seen={}
            for i=1,9 do
                px=px+1/3470
                targets={unpack(names)}
                if i%2==0 then targets[1],targets[2]=targets[2],targets[1] end
                NS.app:Poll(); flush()
                -- The managed slot can execute its pre-armed body without a
                -- live rewrite. Only a matching completion counts as a miss.
                local body=macroBody
                local callback=assert(body:match('/nxt (c %d+)$'))
                for n in body:gmatch('/targetexact %[noexists%] ([^\n]+)') do seen[n]=true end
                SlashCmdList.QUESTTARGETSMASTER(callback)
                flush()
            end
            for _,n in ipairs(names) do assert(seen[n],n) end
        """)

    def test_retail_quest_without_spawn_distances_prepares_the_visible_mob(self):
        self.setup_actions(120107)
        self.lua.execute(r"""
            targets={}
            for i=1,8 do
                local name='Candidate '..i
                quests[i]={questID=4000+i,title='Hunter '..i,watched=true, objectives={
                    {type='monster',text=name..' slain: 0/5',numFulfilled=0,numRequired=5,finished=false}}}
            end
            NS.app:Refresh(true)
            local first=click(true)
            assert(first:find('Candidate 2',1,true) and not first:find('Candidate 3',1,true),first)
            flush()
            plate('Candidate 2','Hunter 2','Candidate 2 slain: 0/5')
            NS.app:Poll(); flush()
            combat=true
            local armed=click(true)
            assert(armed:find('Candidate 2',1,true) and prepareSlot()==armed,armed)
        """)

    def test_new_visible_leader_precedes_a_retry_after_the_guide_reorders(self):
        self.setup_actions()
        self.lua.execute(r"""
            local names={}
            for i=1,5 do names[i]='Guide '..i..string.rep('x',62) end
            targets=names
            assert(slot():find(names[1],1,true))
            flush()
            targets={names[2],names[1],names[3],names[4],names[5]}
            plate(names[1])
            plate(names[2])
            NS.app:Poll(); flush()
            assert(macroBody:find(names[2],1,true),macroBody)
            assert(click(true):find(names[2],1,true))
            assert(click():find(names[1],1,true))
            assert(slot():find(names[3],1,true))
        """)

    def test_stationary_gamepad_continues_after_a_page_that_wraps_to_the_first_name(self):
        self.setup_actions()
        self.lua.execute(r"""
            InputUtil={IsGamepadUIEnabled=function() return true end}
            targets={'Nimsy','Koboldminenarbeiter','Koboldtunnelgräber','Goldzahn',
                'Koboldgeomant','Geoformerin Yip'}
            local pages={}
            for i=1,6 do
                pages[i]=click(true)
                flush()
            end
            assert(pages[3]:find('Geoformerin Yip',1,true) and pages[3]:find('Nimsy',1,true),pages[3])
            assert(pages[4]:find('Koboldminenarbeiter',1,true),pages[4])
            assert(pages[5]:find('Goldzahn',1,true) and not pages[5]:find('Nimsy',1,true),pages[5])
            assert(pages[5]:find('Geoformerin Yip',1,true) and pages[6]:find('Nimsy',1,true),pages[6])
        """)

    def test_moving_master_shares_misses_across_inputs_and_refreshes(self):
        for interface in (16001, 11509, 20506, 50504):
            for source in ('quest', 'guide', 'both'):
                with self.subTest(interface=interface, source=source):
                    self.setUp()
                    self.gold_dust(interface)
                    self.lua.execute(r"""
                        local source=...
                        local db=NS.app.db
                        local expected={'Nimsy','Kobold Miner','Kobold Tunneler','Goldtooth',
                            'Kobold Geomancer','Geosculptor Yip'}
                        if source~='quest' then
                            expected[7],expected[8]='First guide NPC','Second guide NPC'
                        end
                        if source=='guide' then
                            quests,targets={},expected
                            db.myTargetsIntegration=false
                            db.myTargets={'Not active'}
                        elseif source=='both' then
                            targets={expected[7],expected[8]}
                            db.myTargets={'Nimsy',targets[1]}
                        else
                            db.masterAllModules=false
                        end
                        nameplates,units={},{}
                        NS.app:Refresh()
                        local inputs={click,function() return click(true) end,slot}
                        local seen={}
                        for i=1,12 do
                            px=px+.0001
                            py=py+1/2313
                            NS.Proximity.Sample()
                            NS.app:Refresh(false)
                            local body=assert(inputs[(i-1)%3+1]())
                            assert(#body<=255 and not body:find('Not active',1,true),body)
                            for name in body:gmatch('/targetexact %[noexists%] ([^\n]+)') do seen[name]=true end
                            flush()
                        end
                        for _,name in ipairs(expected) do assert(seen[name],name) end
                    """,source)

    def test_moving_master_follows_attempted_names_when_guide_order_changes(self):
        self.setup_actions()
        self.lua.execute(r"""
            local a,b,c=string.rep('A',75),string.rep('B',75),string.rep('C',75)
            targets={a,b,c}
            local first=click()
            assert(first:find(a,1,true) and not first:find(b,1,true))
            -- The numeric cursor would try A a second time after the swap.
            py,targets=py+.001,{b,a,c}
            local second=slot()
            assert(second:find(b,1,true) and not second:find(a,1,true),second)
            flush()
            py,targets=py+.001,{a,c,b}
            local third=click(true)
            assert(third:find(c,1,true),third)
        """)

    def test_moving_quests_without_local_spawns_reset_when_a_target_changes(self):
        self.gold_dust()
        self.lua.execute(r"""
            nameplates,units={},{}
            mapID=1430
            C_Map.GetWorldPosFromMapPos=function(id,p)
                return id==1429 and 1 or 2,{x=p.x*3470,y=p.y*2313}
            end
            local first=click()
            assert(master.entry==master.defaultEntry and first:find('Goldtooth',1,true),first)
            py=py+.001
            assert(slot()~=first,'the quest-only fallback repeated the first page')
            flush()
            records.Item[773].npcDrops[5]=91
            records.Npc[91]={name='New objective'}
            NS.app:Refresh()
            assert(master.defaultEntry.names['New objective'] and not master.defaultEntry.names.Nimsy)
            assert(click(true)==first,'a new quest target must start a fresh search')
        """)

    def test_guide_misses_reset_on_map_and_target_changes(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={'First guide NPC','Second guide NPC','Third guide NPC','Fourth guide NPC',
                'Fifth guide NPC','Sixth guide NPC'}
            local first=click()
            assert(first:find(targets[1],1,true) and not first:find(targets[3],1,true))
            mapID=1430
            assert(click(true)==first)
            targets[4]='New guide NPC'
            assert(slot()==first)
            flush()
            py=py+.001
            local page=click()
            assert(page:find(targets[3],1,true) and page:find(targets[4],1,true),page)
            units.target={name=targets[3],friendly=true}
            event('PLAYER_TARGET_CHANGED'); flush()
            units.target=nil
            event('PLAYER_TARGET_CHANGED'); flush()
            py=py+.001
            assert(click(true)==first,'a successful search must no longer skip the closest names')
        """)

    def test_personal_pages_progress_on_the_move_across_inputs_and_stop_on_success(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={dane}
            local saved={'Unseen mob '..string.rep('x',65),'Other mob '..string.rep('y',65),
                'Frostmane Troll Whelp'}
            for _,name in ipairs(saved) do assert(NS.MyTargets.Add(NS.app,name)) end
            local function press(input)
                py=py+.016
                local body=assert(input())
                flush()
                return body
            end
            local first=press(click)
            assert(first:find(dane,1,true) and not first:find(saved[1],1,true),first)
            for i,input in ipairs({slot,function() return click(true) end,click}) do
                local body=press(input)
                assert(body:find(saved[i],1,true),body)
            end
            units.target={name=saved[3]}
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(not slot():find('/targetexact',1,true))
            units.target=nil
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(press(click)==first,'a confirmed hit must release the old search position')
        """)

    def test_changing_distance_between_missed_names_cannot_starve_a_saved_target(self):
        self.setup_actions()
        self.lua.execute(r"""
            local saved='Other mob '..string.rep('x',65)
            assert(NS.MyTargets.Add(NS.app,saved))
            local first=slot()
            assert(first:find(dane,1,true) and first:find(drusilla,1,true))
            assert(not first:find(saved,1,true))
            flush()
            px=.501
            local nextPage=click(true)
            assert(master.entry.name==dane)
            assert(nextPage:find(saved,1,true),nextPage)
            px=.497
            assert(slot()==first,'the next pass must use the live ranking')
            flush()
            targets={'New guide target'}
            local fresh=click()
            assert(fresh:find('New guide target',1,true),fresh)
        """)

    def test_hit_after_distance_change_can_be_reacquired_on_the_same_page(self):
        self.setup_actions()
        self.lua.execute(r"""
            local saved='Other mob '..string.rep('x',65)
            assert(NS.MyTargets.Add(NS.app,saved))
            click()
            px=.501
            local page=slot()
            assert(page:find(saved,1,true),page)
            units.target={name=saved,friendly=true}
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(NS.MasterMacro.lastResult.selected)
            units.target=nil
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(click(true)==page,'repeat the actual successful page after deselecting')
        """)

    def test_prepared_slot_hit_ends_a_moving_search_even_without_live_preparation(self):
        self.setup_actions()
        self.lua.execute(r"""
            local saved='Other mob '..string.rep('x',65)
            assert(NS.MyTargets.Add(NS.app,saved))
            local first=click()
            flush()
            assert(macroBody:find(saved,1,true),macroBody)
            units.target={name=saved,friendly=true}
            SlashCmdList.QUESTTARGETSMASTER('c '..NS.MasterMacro.generation)
            flush()
            assert(NS.MasterMacro.lastResult.selected)
            units.target=nil
            event('PLAYER_TARGET_CHANGED'); flush()
            py=py+.02
            assert(click(true)==first,'a pre-armed hit must end the previous pass')
        """)

    def test_gamepad_turn_in_skips_empty_clear_with_hidden_nameplates(self):
        self.setup_actions()
        self.lua.execute(r"""
            InputUtil={IsGamepadUIEnabled=function() return true end}
            C_Ping={SendMacroPing=function() end}
            targets={}
            NS.app.db.restedXPIntegration=false
            NS.app.db.targetFeedback.master=3
            local npc='Marshal McBride'
            records.Quest[783]={name='A Threat Within',finishedBy={{197}}}
            records.Npc[197]={name=npc,spawns={[12]={{48.92,41.61}}}}
            quests={{questID=783,title='A Threat Within',watched=true,ready=true,objectives={}}}
            px,py=0.484,0.419
            event('QUEST_ACCEPTED',783); event('QUEST_LOG_UPDATE'); flush(); flush()

            -- Even /cleartarget [exists] before the lookup reproduced the miss
            -- in a standalone controller macro with no addon preparation.
            local action=master:GetAttribute('macrotext1')
            local first=assert(action:find('/targetexact '..npc..'\n/cleartarget [dead]',1,true),action)
            assert(not action:sub(1,first):find('/cleartarget',1,true),action)
            assert(action:find('/ping [@target,exists,nodead]',1,true),action)
            assert(macroBody:find(action,1,true) and #macroBody<=255)
            for _,press in ipairs({slot,click,function() return click(true) end,slot}) do
                assert(press()==action)
                assert(NS.Core.lastCycle.plates==0)
                units.target={name=npc,friendly=true,guid='npc197'}
                event('PLAYER_TARGET_CHANGED'); flush(); flush()
                assert(not slot():find('/cleartarget',1,true))
                units.target=nil
                event('PLAYER_TARGET_CHANGED'); flush(); flush()
            end
            plate(npc).friendly=true
            assert(slot():find('/targetexact [nocombat] '..npc,1,true))
        """)

    def test_gamepad_search_guard_is_scoped_and_preserves_alternatives(self):
        for interface in (16001, 11509, 20506, 50504, 120107):
            with self.subTest(interface=interface):
                self.setUp()
                self.setup_actions(interface)
                self.lua.execute(r"""
                    local plain=assert(slot())
                    flush()
                    assert(plain:find('/cleartarget\n/targetexact [noexists] ',1,true),plain)
                    InputUtil={IsGamepadUIEnabled=function() return true end}
                    local guarded=assert(slot())
                    flush()
                    if macroTestInterface==16001 then
                        assert(guarded:find('/stopmacro [combat,exists,nodead]\n/targetexact '..drusilla,1,true),guarded)
                        assert(guarded:find('/cleartarget [dead]\n/targetexact [noexists] '..dane,1,true))
                        combat=true
                        assert(prepareSlot()==guarded and click(true)==guarded)
                        combat=false
                        units.target={name='Other NPC',friendly=true}
                        assert(slot()==plain)
                        units.target=nil
                        local exists=UnitExists
                        UnitExists=function(unit) if unit=='target' then return 'secret' end return exists(unit) end
                        issecretvalue=function(value) return value=='secret' end
                        assert(slot()==plain)
                        UnitExists,issecretvalue=exists,nil
                        InputUtil=nil
                        assert(slot()==plain)
                    else
                        assert(plain==guarded)
                    end
                """)

    def test_gamepad_rotated_pages_start_directly_without_splitting_names(self):
        self.setup_actions()
        self.lua.execute(r"""
            InputUtil={IsGamepadUIEnabled=function() return true end}
            targets={}
            for i=1,3 do targets[i]=string.rep('霜',22)..i end
            for i,press in ipairs({slot,click,function() return click(true) end,slot}) do
                local name=targets[(i-1)%3+1]
                local body=assert(press())
                assert(body:find('/targetexact '..name..'\n/cleartarget [dead]',1,true),body)
                assert(#body<=NS.MasterMacro.CommandBytes and #macroBody<=255)
                flush()
            end
        """)

    def test_gamepad_search_recovers_after_login_in_mouse_mode_but_not_manual_edits(self):
        self.setup_actions()
        self.lua.execute(r"""
            InputUtil={IsGamepadUIEnabled=function() return true end}
            local app=NS.app
            NS.TargetActions.Sync(app)
            local cached=macroBody
            assert(cached:find('/stopmacro [combat,exists,nodead]\n/targetexact '..drusilla,1,true),cached)
            InputUtil=nil
            GetMacroInfo=function() return 'Next!',NS.MasterMacro.Icon,macroBody end
            local saved='/run Next_Prepare()\n/stopmacro'
            app.db.masterMacroBody=saved
            app.masterMacroInitialized=nil
            NS.MasterMacro.Initialize(app)
            assert(app.db.masterMacroBody==cached)
            macroBody=cached:gsub('%[combat,exists,nodead%]','[help]',1)
            app.db.masterMacroBody=saved
            app.masterMacroInitialized=nil
            NS.MasterMacro.Initialize(app)
            assert(app.db.masterMacroBody==saved and macroBody~=cached)
        """)

    def test_move_before_poll_reorders_the_first_press_on_each_client(self):
        for interface in (16001, 11509, 20506, 50504):
            with self.subTest(interface=interface):
                self.setUp()
                self.setup_actions(interface)
                self.lua.execute(r"""
                    for _,x in ipairs({0.501,0.497}) do
                        px=x
                        local expected=x==0.501 and dane or drusilla
                        local action=assert(slot())
                        assert(action:match('/targetexact %[noexists%] ([^\n]+)')==expected,action)
                        flush()
                        assert(click()==action and click(true)==action)
                        flush()
                    end
                """)

    def test_retail_uses_latest_guide_order_without_questiedb(self):
        self.setup_actions(120107)
        self.lua.execute(r"""
            targets={drusilla,dane}
            local action=assert(slot())
            assert(action:match('/targetexact %[noexists%] ([^\n]+)')==drusilla)
            flush()
            assert(click(true)==action and click()==action)
        """)

    def test_alternating_inputs_share_misses_and_do_not_advance_twice(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={}
            for i=1,7 do targets[i]='NPC '..i..string.rep('x',60) end
            for i,activate in ipairs({click,slot,function() return click(true) end,slot,slot,click}) do
                local body=assert(activate())
                assert(body:find(targets[i],1,true),body)
                flush()
            end
        """)

    def test_live_nameplates_and_valid_target_use_the_same_decision(self):
        self.setup_actions()
        self.lua.execute(r"""
            plate(drusilla).friendly=true
            plate(dane).friendly=true
            currentGUID='nameplate1'
            local action=assert(slot())
            assert(action:find('/targetexact [nocombat] '..dane,1,true),action)
            assert(action==click(true))
            flush()
            nameplates={}
            local keep=assert(slot())
            assert(not keep:find('/cleartarget') and not keep:find('/targetexact'))
            assert(keep:find('/tm',1,true) and keep==click())
            flush()
            units.nameplate1.dead=true
            assert(slot():find('/targetexact',1,true))
        """)

    def test_idle_slot_sees_new_guide_target_before_next_tick(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={}
            NS.TargetActions.Sync(NS.app)
            assert(not macroBody:find('/targetexact'))
            targets={'New Guide NPC'}
            assert(slot():find('/targetexact [noexists] New Guide NPC',1,true))
        """)

    def test_keep_with_and_without_marker_has_no_blank_macro_lines(self):
        self.setup_actions()
        self.lua.execute(r"""
            units.target={name=drusilla,friendly=true}
            for _,mode in ipairs({2,1}) do
                NS.app.db.targetFeedback.master=mode
                local kept=assert(slot())
                assert(not macroBody:find('\n\n',1,true),macroBody)
                assert(kept==click() and kept==click(true))
                assert(mode==2 and kept:find('/tm',1,true) or mode==1 and kept=='')
                flush()
            end
        """)

    def test_a_quest_turn_in_changes_the_page_layout_even_with_identical_names(self):
        self.setup_actions()
        self.lua.execute(r"""
            local entry=master.entry
            NS.Proximity.Order(entry)
            entry.mobCount=2
            NS.Core.SetSearchStart(entry,master,2,1)
            assert(NS.Core.SearchStart(entry,master)==2)
            entry.mobCount=1
            assert(NS.Core.SearchStart(entry,master)==nil)
        """)

    def test_intro_practice_is_shared_and_never_used_for_the_next_real_search(self):
        self.setup_actions()
        self.lua.execute(r"""
            local practice='/target [nocombat] player\n/tm [nocombat,exists,nodead] !8'
            local completions=0
            NS.Tutorial.PracticeClicked=function()
                completions=completions+1
                NS.app.tutorialMarkMacro=nil
            end
            for _,activate in ipairs({slot,click,function() return click(true) end}) do
                NS.app.tutorialMarkMacro=practice
                assert(activate()==practice)
                flush()
                assert(not macroBody:find(' player',1,true))
                assert(master:GetAttribute('macrotext1'):find('/targetexact',1,true))
            end
            assert(completions==3)
        """)

    def test_slot_observes_lockdown_editor_manual_edits_and_delayed_login(self):
        self.setup_actions()
        self.lua.execute(r"""
            local app=NS.app
            local old,oldWrites=macroBody,edits
            px=0.501
            combat=true;prepareSlot();combat=false
            MacroFrame={IsShown=function() return true end}
            prepareSlot();MacroFrame=nil
            app.enteredWorld=false;prepareSlot();app.enteredWorld=true
            assert(edits==oldWrites and macroBody==old)
            macroBody=old..'\n/say private'
            prepareSlot()
            assert(edits==oldWrites and app.db.masterMacroBody==old and macroBody==old..'\n/say private')
        """)

    def test_prepared_combat_search_is_shared_after_a_miss(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={}
            for i=1,5 do targets[i]='NPC '..i..string.rep('x',60) end
            NS.TargetActions.Sync(NS.app)
            slot();flush()
            combat=true
            local armed=prepareSlot()
            assert(armed:find(targets[2],1,true),armed)
            assert(click(true)==armed and click()==armed,master:GetAttribute('macrotext1'))
        """)

    def test_successful_slot_click_restores_shared_page_even_on_delayed_target(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={}
            for i=1,4 do targets[i]='NPC '..i..string.rep('x',60) end
            slot();flush()
            assert(slot():find(targets[2],1,true))
            units.target={name=targets[2],friendly=true}
            event('PLAYER_TARGET_CHANGED');flush()
            assert(NS.MasterMacro.lastResult.selected)
            units.target=nil
            assert(click(true):find(targets[2],1,true))
        """)

    def test_stale_callback_cannot_consume_the_live_page(self):
        self.setup_actions()
        self.lua.execute(r"""
            local old=assert(macroBody:match('/nxt (c %d+)$'))
            targets={}
            for i=1,4 do targets[i]='NPC '..i..string.rep('x',60) end
            local action,current=prepareSlot()
            assert(current~=old and action:find(targets[1],1,true))
            -- A client that copied the old lines before preparation never tried this page.
            SlashCmdList.QUESTTARGETSMASTER(old)
            flush()
            assert(click(true)==action,'skipped unconfirmed page')
            flush()
            assert(slot():find(targets[2],1,true))
        """)

    def test_utf8_names_localized_ping_and_mute_share_the_command_budget(self):
        self.setup_actions()
        self.lua.execute(r"""
            local mutes=0
            MuteSoundFile=function() mutes=mutes+1 end
            UnmuteSoundFile=function() end
            C_Ping={SendMacroPing=function() end}
            SLASH_PING1='/сигнал'
            NS.app.db.targetFeedback.master=3
            NS.app.db.muteDeadTargetSound=true
            targets={}
            for i=1,3 do targets[i]=string.rep('霜',22)..i end
            for i,activate in ipairs({slot,click,function() return click(true) end,slot}) do
                local body=assert(activate())
                local name=targets[(i-1)%3+1]
                assert(body:find(name..'\n',1,true) and body:find(SLASH_PING1,1,true),body)
                assert(mutes==i)
                flush()
            end
        """)

    def test_pending_macro_edit_does_not_spend_a_search_page(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={}
            for i=1,4 do targets[i]='NPC '..i..string.rep('x',60) end
            local queued,write=nil,EditMacro
            EditMacro=function(_,_,_,body) queued=body end
            prepareSlot()
            assert(queued:find(targets[1],1,true))
            assert(click():find(targets[1],1,true))
            macroBody,EditMacro=queued,write
            tick()
            assert(slot():find(targets[2],1,true))
        """)
