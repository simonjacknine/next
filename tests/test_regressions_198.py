"""Readback, event ordering and tracker regressions using the live addon modules."""
import json
from pathlib import Path
import unittest

import test_quest_targets_master_macro as harness


class RegressionTests(unittest.TestCase):
    pins = Path(__file__).resolve().parents[1] / 'tools/client-versions.json'
    clients = json.loads(pins.read_text(encoding="utf-8"))["flavors"]

    def simulate(self, scenario, *, database=False):
        for flavor, pin in self.clients.items():
            if database and flavor == "Retail":  # Retail intentionally runs without QuestieDB.
                continue
            with self.subTest(flavor=flavor):
                harness.MasterMacroTests.setUp(self)
                harness.MasterMacroTests.mock_macros(self, pin["interface"])
                self.lua.globals().dbFlavor = "Vanilla" if flavor == "Classic" else flavor
                self.lua.execute(self.macros + (self.forest if database else "") + scenario)

    macros = r"""
        local slots,bodies,icons,pending,edits={},{},{},{},0
        local nextSlot=120
        GetMacroIndexByName=function(name) return slots[name] or 0 end
        GetMacroBody=function(i) return bodies[i] end
        CreateMacro=function(name,icon,body,perChar)
          assert(not combat and not slots[name] and perChar and #body<=255)
          nextSlot=nextSlot+1
          slots[name], bodies[nextSlot], icons[nextSlot]=nextSlot, body, icon
          return nextSlot
        end
        EditMacro=function(i,_,_,body)
          assert(not combat and #body<=255)
          edits=edits+1
          if delayed then pending[i]=body else bodies[i]=body end
          return i
        end
        local function confirm()
          for i,b in pairs(pending) do bodies[i]=b end
          pending={}
          event("UPDATE_MACROS")
        end
        local function body(name) return bodies[slots[name]] or "missing" end
        targetName='not selected'
        local app=NS.app
    """

    forest = r"""
        local calls=0
        local where='Forest'
        C_Map={GetAreaInfo=function(id) return id==55 and 'Forest' or 'Sand' end}
        GetRealZoneText=function() return where end
        GetZoneText=GetRealZoneText
        local db={flavor={name=dbFlavor},l10n={currentLocale='deDE'},Item={Get=function()end}}
        db.Quest={Get=function(id,field)
            if id~=1 then return end
            if field=='name' then return quests[1].title end
            if field=='objectives' then return {{{123}}} end
        end}
        db.Npc={Get=function(id,field)
            if field=='name' then return 'Waldwolf' end
            if field=='spawns' then
                calls=calls+1
                if calls==1 and unavailable then error('not loaded') end
                return {[55]={{10,20}}}
            end
        end}
        GetLibQuestieDB=function() return db end
        local function assertOutside()
            local first=NS.Core.QuestEntries(app.allEntries)[1]
            assert(NS.Database.BlockedByZone(1,1) and not first.name)
            assert(first.outsideZoneNameList[1]=='Waldwolf' and not body('Next!'):find('Waldwolf',1,true))
        end
    """

    questie = r"""
        boot();flush()
        app.db.questieTrackerButtons=true
        Questie={db={profile={trackerEnabled=true}}}
        local pool={GetHighestIndex=function() return 1 end}
        QuestieLoader={ImportModule=function() return pool end}
        quests[1].objectives[1].finished=true
    """

    def test_my_targets_accept_late_readback_and_protect_manual_changes(self):
        self.simulate(r"""
            QuestTargetsDB={myTargets={'First'}}
            boot(); delayed=true; NS.MyTargets.Add(app,'Second')
            confirm(); delayed=false
            NS.MyTargets.Remove(app,'First')
            assert(app.db.myTargetsMacroBody==body('My Targets') and not body('My Targets'):find("First"))
            bodies[slots['My Targets']]='/say manual'
            NS.MyTargets.Add(app,'Third')
            assert(body('My Targets')=='/say manual')
        """)

    def test_itemtree_accepts_late_readback(self):
        self.simulate(r"""
            ItemTree={UI={}}; GetRealZoneText=function() return 'Local' end; boot();flush();
            local function setMob(name)
             app.db.itemTreeTargets={{name=name,zones={['local']=true}}}
             NS.ItemTree.Sync(app,true)
            end
            setMob('First'); delayed=true;setMob('Second');confirm();delayed=false; setMob("Third");for i=1,10 do mockTime=i;flush();tick()end
            assert(body('ItemTree Mobs'):find('Third') and body('ItemTree Mobs')==app.db.itemTreeMacroBody)
        """)

    def test_rares_accept_late_readback(self):
        self.simulate(r"""
            boot();flush();local function setMob(name)
             NS.RareScanner.SyncMacro(app,{name=name,nameList={name},names={[name]=true},refs={}},true)
            end
            setMob('First');delayed=true;setMob('Second');confirm();delayed=false; for i=1,10 do mockTime=i;setMob('Third')end
            assert(body('Next! Rares'):find('Third') and body('Next! Rares')==app.db.rareMacroBody)
        """)

    def test_missing_log_row_preserves_focus_and_learned_names(self):
        self.simulate(r"""
            C_SuperTrack={GetSuperTrackedQuestID=function()return 1 end}
            boot()
            flush()
            local key=NS.Core.ObjectiveKey(1,1)
            app.learned[key]={signature=NS.Core.Signature(app.allQuests[1].objectives[1]),names={Wolf=true}}
            app:Refresh(false)
            local start=app.db.focusQuestID
            local kept=app.learned[key]~=nil
            local read=C_QuestLog.GetInfo
            C_QuestLog.GetInfo=function(i) if i~=1 then return read(i) end end
            event("QUEST_LOG_UPDATE")
            flush()
            local p=app.pendingData
            C_QuestLog.GetInfo=read
            event("QUEST_LOG_UPDATE")
            flush()
            assert(start==1 and kept and p and app.db.focusQuestID==1 and app.learned[key])
        """)

    def test_pending_objectives_keep_verified_macro(self):
        self.simulate(r"""
            boot()
            flush()
            local m=body('Next!')
            local read=C_QuestLog.GetQuestObjectives
            C_QuestLog.GetQuestObjectives=function(i) if i~=1 then return read(i) end end
            event("QUEST_LOG_UPDATE")
            flush()
            local p=app.pendingData
            local b=body("Next!")
            C_QuestLog.GetQuestObjectives=read
            mockTime=1
            tick()
            assert(p and m:find('Waldwolf') and m==b and body('Next!')==m)
        """)

    def test_confirmed_removal_wins_over_pending_rows(self):
        self.simulate(r"""
            boot();flush()
            app.db.focusQuestID=1
            C_QuestLog.GetInfo=function(i) return nil end
            event('QUEST_REMOVED',1);flush()
            assert(not app.db.focusQuestID and not body("Next!"):find('Waldwolf'))
        """)

    def test_my_targets_pages_with_client_line_endings(self):
        self.simulate(r"""
            QuestTargetsDB={myTargets={'First','Second','Third','Fourth','Fifth','Sixth'}}
            boot()
            local before=body("My Targets")
            local s=slots["My Targets"]
            bodies[s]=before:gsub("\n","\r\n").."\r\n"
            NS.MyTargets.CompleteMacro(app,app.personalMacro.generation)
            flush()
            assert(app.personalMacro.body~=before and app.personalMacro.body==body('My Targets'))
        """)

    def test_movement_without_coordinates_avoids_hidden_redraws(self):
        self.simulate(r"""
            local pos=0
            C_Map={GetBestMapForUnit=function()return 1 end,
                GetPlayerMapPosition=function()return {x=pos,y=5}end,
                GetWorldPosFromMapPos=function(_,p) return 1,p end}
            QuestTargetsDB={hidden=true}
            boot();flush();flush();tick()
            local renders,picks,writes=0,0,0
            local methods=getmetatable(NS.UI.master).__index
            local render,model,write=NS.UI.Render,NS.PickerModel.Quests,methods.SetAttribute
            NS.UI.Render=function(...) renders=renders+1;return render(...) end
            NS.PickerModel.Quests=function(...) picks=picks+1;return model(...) end
            methods.SetAttribute=function(f,key,val)
                if key=='macrotext1' then writes=writes+1 end
                return write(f,key,val)
            end
            edits=0
            for i=1,60 do pos=pos+7;mockTime=i;tick();flush() end
            assert(not NS.UI.frame:IsShown() and not NS.TargetPicker.frame:IsShown())
            assert(renders==0 and picks==0 and writes==0 and edits==0)
        """)

    def test_identical_quest_events_share_nameplate_cooldown(self):
        self.simulate(r"""
            boot();flush()
            for i=1,12 do plate('Test','Other','Other').guid='id'..i end
            tooltipCalls=0
            for i=1,10 do mockTime=i*0.2; event('QUEST_LOG_UPDATE');flush() end
            assert(tooltipCalls==12, tooltipCalls)
            quests[1].objectives[1].finished=true
            event('QUEST_LOG_UPDATE');flush()
            assert(tooltipCalls==24)
        """)

    def test_continent_is_not_a_local_itemtree_zone(self):
        self.simulate(r"""
            Enum.UIMapType={Continent=2, Zone=3, World=1}
            GetRealZoneText=function() return 'Tanaris' end
            local maps={[11]={name='Tanaris',mapType=3,parentMapID=22},
                [22]={name='Kalimdor',mapType=2,parentMapID=33},[33]={name='Azeroth',mapType=1}}
            C_Map={GetAreaInfo=function()return 'Kalimdor'end, GetBestMapForUnit=function()return 11 end,
                GetMapInfo=function(id) return maps[id] end}
            ItemTree={UI={}}
            QuestTargetsDB={itemTreeTargets={
                {name='Far Mob',zones={kalimdor=true}},{name='Local Mob',zones={tanaris=true}}}}
            boot();flush()
            local z=NS.Database.currentZoneNames
            assert(z.Tanaris and not z.Kalimdor and not z.Azeroth)
            assert(body('ItemTree Mobs'):find('Local Mob',1,true))
            assert(not body('ItemTree Mobs'):find('Far Mob',1,true) and not body('Next!'):find('Far Mob',1,true))
        """)

    def test_learned_names_need_local_evidence_when_db_reports_elsewhere(self):
        self.simulate(r"""
            boot();flush()
            local key=NS.Core.ObjectiveKey(1,1)
            local quest=quests[1]
            plate('Waldwolf',quest.title,quest.objectives[1].text).guid='A'
            app:Scan()
            assert(app.learned[key])
            nameplates={};units={};where='Sand'
            event("ZONE_CHANGED_NEW_AREA");flush()
            assertOutside()
            plate('Waldwolf',quest.title,quest.objectives[1].text).guid='B'
            event('NAME_PLATE_UNIT_ADDED','nameplate1');flush()
            assert(body('Next!'):find('Waldwolf',1,true))
        """, database=True)

    def test_spawn_cache_recovers_after_provider_exception(self):
        self.simulate(r"""
            unavailable=true
            boot();flush()
            where='Sand'
            event("ZONE_CHANGED_NEW_AREA");flush()
            app:Refresh(true)
            assertOutside()
            assert(calls==2)
        """, database=True)

    def test_automatic_recovery_rechecks_failed_spawn_data(self):
        self.simulate(r"""
            unavailable=true
            where='Sand'
            boot();flush()
            assert(calls==1)
            mockTime=10;tick()
            assert(calls==2)
            assertOutside()
        """, database=True)

    def test_questie_invalid_geometry_skips_row(self):
        self.simulate(self.questie + r"""
            local anchor=CreateFrame('Button',nil,UIParent)
            anchor.GetEffectiveScale=function() return nil end
            anchor.GetCenter=function() return 1,1 end
            anchor.GetLeft=function() return 1 end
            local line=CreateFrame('Frame',nil,UIParent)
            line.mode,line.Quest,line.expandQuest='quest',{Id=2},anchor
            line:Show()
            pool.GetLine=function() return line end
            quests[2].objectives[1]={type="monster",text="Waldmaus getötet: 1/8",numFulfilled=1,numRequired=8,finished=false}
            app:Refresh(false)
            assert(body('Next!'):find('Waldmaus',1,true))
        """)

    def test_questie_pool_exception_does_not_block_master(self):
        self.simulate(self.questie + r"""
            pool.GetLine=function() error('provider down') end
            app:Refresh(false)
            assert(not body('Next!'):find('Waldwolf',1,true) and app.trackerError=='questie')
        """)

    def test_hidden_picker_prepares_changed_order_for_combat(self):
        self.simulate(r"""
            boot();flush()
            local picker,p=NS.TargetPicker,NS.Proximity
            local order={'Bear','Wolf'}
            p.names={Bear={}, Wolf={}}
            NS.PickerModel.Quests=function()
                return {{questID=1,title='Den',name=order[1],nameList=order,names={Bear=true,Wolf=true},refs={}}}
            end
            p.revision=p.revision+1
            picker.Prepare(app)
            local row=picker.frame.rows[1]
            local old=row.entry
            assert(not picker.frame:IsShown() and old.name=='Bear')
            p.revision=p.revision+1
            picker.Prepare(app)
            assert(row.entry==old, 'same ordering should keep the existing row')
            order={'Wolf','Bear'}
            p.revision=p.revision+1
            picker.Prepare(app)
            combat=true
            assert(row.entry.name=='Wolf' and row:GetAttribute('macrotext1'):find('Wolf',1,true))
        """)

    def test_missing_geometry_and_zero_scale_are_not_valid_placements(self):
        self.simulate(r"""
            boot()
            local frame=CreateFrame('Frame',nil,UIParent)
            frame.GetCenter=function()return 1,2 end
            frame.GetEffectiveScale=function()return 1 end
            frame.GetHeight=function()return nil end
            assert(not NS.TrackerOverlay.Position(frame,16))
            frame.GetHeight=function() return 12 end
            UIParent.GetEffectiveScale=function()return 0 end
            assert(not NS.TrackerOverlay.Position(frame,16))
        """)

    def test_unavailable_spawns_back_off_and_do_not_invalidate_good_entries(self):
        self.simulate(r"""
            local calls={0,0}
            local p=NS.Proximity
            local db={Npc={Get=function(id)
                calls[id]=calls[id]+1
                if id==2 then return {} end
                error('offline')
            end}}
            for i=1,20 do p.Spawns(db,1);p.Spawns(db,2) end
            assert(calls[1]==1 and calls[2]==1)
            mockTime=2;assert(p.RetryDue());p.BeginRefresh()
            p.Spawns(db,1);p.Spawns(db,2)
            assert(calls[1]==2 and calls[2]==1)
            mockTime=4;assert(not p.RetryDue())
            mockTime=6;assert(p.RetryDue())
        """)

    def test_unconfirmed_creation_needs_verified_deletion_and_explicit_reset(self):
        self.simulate(r"""
            QuestTargetsDB={myTargets={"Wolf"}}
            local original=CreateMacro
            local created
            CreateMacro=function(name,...)
                local slot=original(name,...)
                if name=='Next!' and not created then
                    bodies[slot]=nil
                    created=slot
                end
                return slot
            end
            GetMacroInfo=function(slot)
                for name,i in pairs(slots) do if i==slot then return name,icons[i],bodies[i] end end
            end
            GetNumMacros=function()
                local count=0
                for _ in pairs(slots) do count=count+1 end
                return 0,count
            end
            boot();flush()
            local failed,_,made,waiting=NS.MasterMacro.ResetAll(app)
            assert(#failed==0 and #made==0 and waiting[1]=='Next!')
            mockTime=90
            event('UPDATE_MACROS');tick()
            failed,_,made,waiting=NS.MasterMacro.ResetAll(app)
            assert(#waiting==1 and slots['Next!']==created)
            slots['Next!']=nil
            event('UPDATE_MACROS');tick()
            assert(not slots['Next!'])
            failed,_,made,waiting=NS.MasterMacro.ResetAll(app)
            assert(#waiting==0 and #failed==0 and made[1]=='Next!' and slots['Next!']~=created)
        """)

    def test_impossible_names_skip_to_next_page_without_cutting_utf8(self):
        self.simulate(r"""
            boot();flush()
            local name=string.rep("ä",90)
            local e={name=name,nameList={name},names={[name]=true},refs={},fixedOrder=true}
            assert(not NS.Core.EntryMacro(e,{},nil,nil,243))
            assert(not NS.Core.Macro(name,{},nil,243))
            e.name='Wolf';e.nameList={'Wolf',name,'Bär'};e.names.Wolf=true;e.names['Bär']=true
            local macro=NS.Core.EntryMacro(e,{},2,nil,243)
            assert(#macro<=243 and macro:find("Bär",1,true) and not macro:find(string.rep('ä',2),1,true))
            e.nameList={'Wolf',name}
            NS.MasterMacro.Sync(app,e)
            NS.UI.master.entry=e
            NS.MasterMacro.Completed(app,NS.MasterMacro.ready.generation);flush()
            assert(body('Next!'):find('Wolf',1,true) and #body('Next!')<=255)
        """)

    def test_overlong_role_cannot_block_other_role(self):
        self.simulate(r"""
            local long=string.rep("x",180)
            local e={name=long,nameList={long,'Bär','NPC'},names={[long]=true,['Bär']=true,NPC=true},
                refs={},fixedOrder=true,finisherNames={NPC=true},mobCount=2}
            local command=NS.Core.EntryMacro(e,{},1,nil,243)
            assert(command and #command<=243 and command:find('Bär',1,true))
            e.nameList={'Bär',long};e.mobCount=1;e.finisherNames={[long]=true}
            command=NS.Core.EntryMacro(e,{},1,-1,243)
            assert(command and command:find('Bär',1,true))
            e.mobCount=2
            assert(NS.Core.EntryMacro(e,{},1,-1,243))
        """)

    def test_itemtree_localized_names_keep_their_first_spelling(self):
        self.simulate(r"""
            local frame=CreateFrame('Frame',nil,UIParent);frame:Show()
            local function row(name)
                return {node={name=name,kind="npc"},depth=1,kind="row",source={type="Drop",zone='Local'}}
            end
            GetRealZoneText=function() return 'Local' end
            ItemTree={UI={Frame={frame=frame,View=function() return 'sources' end,rootKey='item:123'},
                Tree={pane=frame,rows={row('Ätherwolf'),row('ätherwolf'),row('ВОЛК'),row('волк')}}}}
            boot();flush();NS.ItemTree.Import(app)
            local localNames=NS.ItemTree.SearchEntry(app)
            assert(#app.db.itemTreeTargets==2 and #localNames.nameList==2)
            assert(localNames.names['Ätherwolf'] and localNames.names['ВОЛК'])
            GetRealZoneText=function() return 'östlich' end
            app.db.itemTreeTargets={{name='Ätherwolf',zones={['Östlich']=true}}}
            NS.ItemTree.Sync(app,true)
            assert(NS.ItemTree.SearchEntry(app).name=='Ätherwolf')
        """)

    def test_my_targets_delayed_pagination_keeps_the_requested_page(self):
        self.simulate(r"""
            QuestTargetsDB={myTargets={'First','Second','Third','Fourth','Fifth','Sixth'}}
            boot()
            local before=body("My Targets")
            delayed=true
            NS.MyTargets.CompleteMacro(app,app.personalMacro.generation)
            flush()
            local wanted=pending[slots['My Targets']]
            assert(wanted and wanted~=before and app.db.myTargetsMacroBody==before)
            tick()
            confirm()
            delayed=false
            tick()
            assert(wanted==body('My Targets') and app.personalMacro.body==wanted)
        """)

    def test_delayed_manual_edits_are_not_reclaimed_by_the_addon(self):
        self.simulate(r"""
            QuestTargetsDB={myTargets={'First'}}
            boot()
            local i=slots['My Targets']
            delayed=true
            NS.MyTargets.Add(app,'Second')
            bodies[i]='/say manual'
            event('UPDATE_MACROS');tick()
            delayed=false;mockTime=10
            NS.MyTargets.Add(app,'Third')
            assert(body('My Targets')=='/say manual' and app.db.myTargetsMacroBody~=pending[i])
        """)

    def test_module_write_retries_only_while_old_text_is_still_owned(self):
        self.simulate(r"""
            QuestTargetsDB={myTargets={'First'}}
            boot()
            local old=body('My Targets')
            delayed=true
            NS.MyTargets.Add(app,'Second')
            local attempts=edits
            mockTime=2;tick()
            assert(edits==attempts and old==body('My Targets'))
            delayed=false;mockTime=6
            combat=true;tick()
            assert(edits==attempts)
            combat=false;event('PLAYER_REGEN_ENABLED')
            assert(body('My Targets'):find('Second') and body('My Targets')==app.db.myTargetsMacroBody)
        """)

    def test_turn_in_cannot_reappear_between_stale_log_events(self):
        self.simulate(r"""
            boot();flush()
            event('QUEST_TURNED_IN',1);flush()
            assert(not body('Next!'):find('Waldwolf'))
            event('QUEST_LOG_UPDATE');flush()
            assert(not body('Next!'):find('Waldwolf'))
            event('QUEST_ACCEPTED',1);flush()
            assert(body('Next!'):find('Waldwolf') and not app.pendingData)
        """)

    def test_unreadable_row_keeps_other_quest_progress_and_limits_retries(self):
        self.simulate(r"""
            boot();flush()
            local read,calls=C_QuestLog.GetInfo,0
            C_QuestLog.GetInfo=function(i)
                calls=calls+1
                if i~=1 then return read(i) end
            end
            quests[2].objectives[1].numFulfilled=3
            event("QUEST_LOG_UPDATE");flush()
            local byId={}
            for _,quest in ipairs(app.allQuests) do byId[quest.id]=quest end
            assert(byId[2].objectives[1].done==3 and byId[1].objectives[1].done==2)
            for i=1,30 do mockTime=i;tick() end
            assert(calls<20 and app.pendingData)
            C_QuestLog.GetInfo=read
            event('QUEST_LOG_UPDATE');flush()
            assert(not app.pendingData)
        """)
