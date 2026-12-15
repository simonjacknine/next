"""Master activation across the real binding, the UI and the managed action bar slot."""
import unittest
from xml.etree import ElementTree

import test_quest_targets as addon
import test_quest_targets_master_macro as harness
import test_quest_targets_proximity as proximity


class MasterActivationTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp
    database = addon.QuestTargetsTests.database

    def setup_actions(self, interface=16001):
        harness.MasterMacroTests.mock_macros(self, interface)
        proximity.ProximityTests.spatial(self)
        bindings = ElementTree.parse(addon.ROOT / 'QuestTargets' / 'Bindings.xml')
        self.lua.globals().masterBinding = bindings.find("Binding[@header='QUESTTARGETS']").get("name")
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
            -- Only dispatch a single global function with no arguments.
            function prepareSlot()
                local fn=macroBody:match('^/run ([%w_]+)%(%)\n')
                assert(fn and type(_G[fn])=='function', 'slot needs a live preparation command')
                _G[fn]()
                assert(#macroBody<=255)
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
            NS.RestedXP.Sync(NS.app)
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
            local run=assert(_G[macroBody:match('^/run ([%w_]+)%(%)\n')])
            px=0.501
            combat=true;run();combat=false
            MacroFrame={IsShown=function() return true end}
            run();MacroFrame=nil
            app.enteredWorld=false;run();app.enteredWorld=true
            assert(edits==oldWrites and macroBody==old)
            macroBody=old..'\n/say private'
            run()
            assert(edits==oldWrites and app.db.masterMacroBody==old and macroBody==old..'\n/say private')
        """)

    def test_prepared_combat_search_is_shared_after_a_miss(self):
        self.setup_actions()
        self.lua.execute(r"""
            targets={}
            for i=1,5 do targets[i]='NPC '..i..string.rep('x',60) end
            NS.RestedXP.Sync(NS.app)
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
            -- A client that copied the old lines before /run never tried this page.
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
