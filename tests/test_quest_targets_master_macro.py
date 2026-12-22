from itertools import permutations
import unittest

import test_quest_targets as addon


class MasterMacroTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def mock_macros(self, interface=16001):
        self.lua.globals().macroTestInterface = interface
        self.lua.execute(r"""
            GetBuildInfo=function() return '', '', '', macroTestInterface end
            if macroTestInterface==16001 or macroTestInterface==120107 then
                Constants={MacroConsts={MAX_ACCOUNT_MACROS=120}}
            else
                MAX_ACCOUNT_MACROS=120
            end
            macroIndex=nil
            macroBody=nil
            edits=0
            GetMacroIndexByName=function() return macroIndex or 0 end
            GetMacroBody=function(index) if index==macroIndex then return macroBody end end
            CreateMacro=function(name, icon, body, character)
                assert(not combat and not macroIndex and name=='Next!' and character)
                macroIndex, macroBody, macroIcon=121, body, icon
                return macroIndex
            end
            EditMacro=function(index, _, _, body)
                assert(not combat and index==macroIndex and #body<=255)
                macroBody=body
                edits=edits+1
            end
        """)

    def test_macro_setup_waits_for_login_variables_and_world_in_any_order(self):
        for order in permutations(('PLAYER_LOGIN', 'VARIABLES_LOADED', 'PLAYER_ENTERING_WORLD')):
            with self.subTest(order=order):
                self.setUp()
                self.mock_macros()
                self.lua.execute("""
                    local create=CreateMacro
                    writes=0
                    CreateMacro=function(...)
                        writes=writes+1
                        return create(...)
                    end
                    event('ADDON_LOADED','QuestTargets')
                """)
                for event in order[:2]:
                    self.lua.globals().event(event)
                    self.lua.execute("event('UPDATE_MACROS'); flush(); tick(); flush()")
                    self.assertEqual(self.lua.globals().writes, 0)
                self.lua.globals().event(order[2])
                self.lua.execute("flush(); assert(macroIndex==121 and NS.app.db.masterMacroEnabled)")
                writes = self.lua.globals().writes
                self.lua.execute("event('PLAYER_ENTERING_WORLD'); flush()")
                self.assertEqual(self.lua.globals().writes, writes)

    def test_delayed_character_macro_load_preserves_existing_macros(self):
        self.mock_macros()
        self.lua.execute(r"""
            local indices, bodies = {}, {}
            local writes = 0
            GetMacroIndexByName=function(name) return indices[name] or 0 end
            GetMacroBody=function(index) return bodies[index] end
            CreateMacro=function(name, icon, body, character)
                writes=writes+1
                assert(character and not indices[name])
                local index=125+writes
                indices[name], bodies[index]=index, body
                return index
            end
            EditMacro=function(index, _, _, body)
                writes=writes+1
                bodies[index]=body
            end
            ItemTree={UI={}}
            QuestTargetsDB={myTargets={'Bank wolf'}}
            event('ADDON_LOADED','QuestTargets')
            event('PLAYER_LOGIN')
            event('UPDATE_MACROS'); event('PLAYER_ENTERING_WORLD')
            flush(); tick(); flush()
            local app=NS.app
            NS.MasterMacro.Toggle(app,true)
            NS.MasterMacro.ResetAll(app)
            NS.ItemTree.SyncMacro(app,true)
            NS.RareScanner.SyncMacro(app,nil,true)
            assert(writes==0, 'wrote to the temporary empty macro list')
            indices['My bank'], bodies[121]=121, '/say banking'
            indices['Next!'], bodies[122]=122, '/say personal'
            event('VARIABLES_LOADED'); flush()
            assert(bodies[121]=='/say banking' and bodies[122]=='/say personal')
            assert(indices['My Targets'] and indices['ItemTree Mobs'])
            local after=writes
            event('VARIABLES_LOADED'); event('UPDATE_MACROS'); flush()
            assert(writes==after)
        """)

    def test_loaded_empty_macro_list_defers_setup_until_combat_ends(self):
        self.mock_macros()
        self.lua.execute(r"""
            event('ADDON_LOADED','QuestTargets'); event('PLAYER_LOGIN')
            combat=true
            event('VARIABLES_LOADED'); event('PLAYER_ENTERING_WORLD'); flush()
            assert(not macroIndex and not NS.app.masterMacroInitialized)
            combat=false
            event('PLAYER_REGEN_ENABLED'); flush()
            assert(macroIndex==121 and NS.app.db.masterMacroEnabled)
        """)

    def test_editor_preserves_drafts_and_poll_applies_latest_macro_bodies(self):
        for selected in (1, 121):
            with self.subTest(personal_macro_slot=selected):
                self.setUp()
                self.mock_macros()
                self.lua.globals().selected = selected
                self.lua.execute(r"""
                    local shown, draft = false, nil
                    local slots, bodies, edits = {}, {[selected]='/say saved'}, {}
                    local count = 121
                    MacroFrame = {IsShown=function() return shown end}
                    local function notify()
                        if shown then draft = bodies[selected] end
                        event('UPDATE_MACROS')
                    end
                    GetMacroIndexByName=function(name) return slots[name] or 0 end
                    GetMacroBody=function(slot) return bodies[slot] end
                    CreateMacro=function(name, icon, body)
                        count=count+1
                        slots[name], bodies[count]=count, body
                        notify()
                    end
                    EditMacro=function(slot, _, _, body)
                        edits[slot]=(edits[slot] or 0)+1
                        bodies[slot]=body
                        notify()
                    end
                    GetRealZoneText=function() return 'Local zone' end
                    ItemTree={UI={}}
                    QuestTargetsDB={myTargets={'Initial wolf'}}
                    quests={}
                    boot()
                    local app=NS.app
                    local rare={name='Old rare',nameList={'Old rare'},names={['Old rare']=true}}
                    NS.RareScanner.SyncMacro(app,rare,true)
                    local before=count
                    edits={}
                    event('PLAYER_TARGET_CHANGED') -- callback runs after the editor opens
                    shown, draft=true, '/say unsaved'
                    app.db.itemTreeTargets={{name='Farm wolf',zones={['local zone']=true}}}
                    NS.MyTargets.Remove(app,'Initial wolf')
                    NS.MyTargets.Add(app,'First wolf')
                    NS.MyTargets.Remove(app,'First wolf')
                    NS.MyTargets.Add(app,'Last wolf')
                    event('QUEST_LOG_UPDATE'); flush(); tick(); flush()
                    assert(NS.UI.master.entry.names['Last wolf'] and NS.ItemTree.target.entry.names['Farm wolf'])
                    assert(draft=='/say unsaved' and count==before and not next(edits))
                    shown=false
                    bodies[selected]=draft -- Blizzard saves on hide
                    shown, draft=true, '/say reopened'
                    tick(); flush()
                    assert(draft=='/say reopened' and not next(edits))
                    combat=true
                    shown=false
                    bodies[selected]=draft
                    tick(); flush()
                    assert(not next(edits))
                    combat=false
                    event('PLAYER_REGEN_ENABLED'); tick(); flush(); tick()
                    for name,expected in pairs({['Next!']='Last wolf',['My Targets']='Last wolf',
                            ['ItemTree Mobs']='Farm wolf',['Next! Rares']='/stopmacro'}) do
                        local slot=assert(slots[name], name)
                        assert(bodies[slot]:find(expected,1,true) and edits[slot]==1, name)
                        assert(not bodies[slot]:find('First wolf',1,true))
                    end
                    assert(count==before and bodies[selected]=='/say reopened')
                """)

    def test_editor_defers_login_setup_and_legacy_icon_until_next_poll(self):
        self.mock_macros()
        self.lua.execute(r"""
            macroIndex, macroBody, macroIcon=121,'/stopmacro',134400
            GetMacroInfo=function() return 'Next!',macroIcon,macroBody end
            local icons, creates=0,0
            local slots, bodies={['Next!']=121},{[121]=macroBody}
            GetMacroIndexByName=function(name) return slots[name] or 0 end
            GetMacroBody=function(slot) return bodies[slot] end
            EditMacro=function(_, _, icon) assert(icon); macroIcon=icon; icons=icons+1 end
            CreateMacro=function(name, icon, body)
                creates=creates+1
                slots[name], bodies[121+creates]=121+creates, body
            end
            RegisterStateDriver=function() end
            NS.RareScanner.EnabledProvider=function() return 'RareScanner' end
            quests={}
            QuestTargetsDB={masterMacroEnabled=true,masterMacroBody=macroBody,myTargets={"Wolf"}}
            local shown=true
            MacroFrame={IsShown=function() return shown end}
            ItemTree={UI={}}
            boot(); tick(); flush()
            NS.RareScanner.SyncMacro(NS.app,nil,true)
            assert(creates==0 and icons==0 and not NS.app.masterMacroInitialized)
            shown=false
            tick(); flush(); tick()
            assert(icons==1 and macroIcon==NS.MasterMacro.Icon and NS.app.masterMacroInitialized)
            assert(creates==3 and slots['My Targets'] and slots['ItemTree Mobs'] and slots['Next! Rares'])
        """)

    def test_module_macros_are_character_specific_and_respect_ownership(self):
        for flavor, interface in (('Forever', 16001), ('Retail', 120107), ('Classic Era', 11509),
                                  ('TBC Classic', 20506), ('Mists Classic', 50504)):
            with self.subTest(flavor=flavor):
                self.setUp()
                self.mock_macros(interface)
                self.check_module_macros()

    def check_module_macros(self):
        self.lua.execute(r"""
            local indices, macros, count={}, {}, 120
            GetMacroIndexByName=function(name) return indices[name] or 0 end
            GetMacroBody=function(index) return macros[index] and macros[index].body end
            CreateMacro=function(name, icon, body, character)
                assert(not combat and not indices[name] and character and #body<=255)
                count=count+1
                indices[name], macros[count]=count, {icon=icon,body=body}
            end
            EditMacro=function(index, _, _, body)
                assert(not combat and #body<=255)
                macros[index].body=body
            end
            function GetRealZoneText() return 'Local zone' end
            QuestTargetsDB={itemTreeButton=false,itemTreeTargets={{name='Farm wolf',zones={['local zone']=true}}}}
            ItemTree={UI={}}
            boot()
            local farm=macros[indices['ItemTree Mobs']]
            assert(farm and farm.icon=='INV_Misc_Bag_10' and farm.body:find('Farm wolf',1,true))
            assert(not indices['Next! Rares'])
            local app, rares=NS.app, NS.RareScanner
            RegisterStateDriver=function() end
            RSOverlayMixin={OnAcquired=function() end}
            local lib=LibStub
            LibStub=function(name, silent)
                if name=='AceAddon-3.0' then
                    return {GetAddon=function(_, addon)
                        if addon=='RareScanner' then return {db={char={},global={}}} end
                    end}
                end
                return lib(name, silent)
            end
            event('ADDON_LOADED','RareScanner'); flush()
            local rare=macros[indices['Next! Rares']]
            assert(rare and rare.icon=='INV_Misc_Skull_01' and rare.body=='/stopmacro')
            local entry={name='First rare',nameList={'First rare'},names={['First rare']=true},refs={}}
            rares.SyncMacro(app,entry,true)
            assert(rare.body:find('/stopmacro [combat]',1,true) and rare.body:find('First rare',1,true))
            rares.SyncMacro(app,nil,false)
            assert(rare.body=='/stopmacro')
            rare.body='/say mine'
            rares.SyncMacro(app,entry,true)
            assert(rare.body=='/say mine')
        """)

    def test_reset_restores_owned_macros_in_place_and_recreates_missing_modules(self):
        self.lua.execute(r"""
            GetBuildInfo=function() return '', '', '', 16001 end
            GetRealZoneText=function() return 'Local zone' end
            RegisterStateDriver=function() end
            MAX_ACCOUNT_MACROS=120
            local indices, macros, count={}, {}, 120
            GetMacroIndexByName=function(name) return indices[name] or 0 end
            GetMacroBody=function(index) return macros[index] end
            CreateMacro=function(name, icon, body, character)
                assert(not combat and not indices[name] and character and #body<=255)
                count=count+1
                indices[name], macros[count]=count, body
            end
            EditMacro=function(index, _, _, body)
                assert(not combat and #body<=255 and macros[index])
                macros[index]=body
            end
            QuestTargetsDB={itemTreeTargets={{name='Farm wolf',zones={['local zone']=true}}}}
            ItemTree={UI={}}
            boot()
            local app, native = NS.app, NS.MasterMacro
            local master, farm = indices['Next!'], indices['ItemTree Mobs']
            NS.RareScanner.EnabledProvider=function() return 'SilverDragon' end
            NS.RareScanner.SyncMacro(app,nil,true)
            local rare = indices['Next! Rares']
            assert(master and farm and rare)
            macros[master], macros[farm], macros[rare]='/say master','/say farm','/say rare'
            macros[1], macros[200]='/say account','/say unrelated'
            combat=true
            native.ResetAll(app)
            assert(macros[master]=='/say master' and macros[farm]=='/say farm' and macros[rare]=='/say rare')
            combat=false
            assert(#native.ResetAll(app)==0)
            assert(indices['Next!']==master and indices['ItemTree Mobs']==farm and indices['Next! Rares']==rare)
            assert(macros[master]==app.db.masterMacroBody and macros[master]~='/say master')
            assert(macros[farm]:find('Farm wolf',1,true) and macros[rare]=='/stopmacro')
            assert(macros[1]=='/say account' and macros[200]=='/say unrelated')
            indices['ItemTree Mobs'],macros[farm]=1,nil
            indices['Next! Rares'],macros[rare]=nil,nil
            indices['Next!'], macros[master]=nil,nil
            native.Sync(app, nil)
            assert(native.problem=='masterMacroMissing')
            prepareBindingPopups()
            NS.UI.Settings(app)
            NS.UI.settings.macroResetButton:GetScript('OnClick')()
            assert(bindingPopup.which=='NEXT_RESET_MACROS')
            local before=#messages
            acceptBindingPopup()
            assert(#messages==before+2, 'report creations and failures without repeating the old warning')
            assert(messages[before+1]==NS.L('resetMacrosCreated'):format('Next!, Next! Rares'))
            assert(messages[before+2]==NS.L('resetMacrosFailed'):format('ItemTree Mobs'))
            assert(not native.problem and macros[1]=='/say account')
            master=indices['Next!']
            assert(indices['Next! Rares'] and macros[indices['Next! Rares']]=='/stopmacro')
            assert(native.Toggle(app,false)=='masterMacroDisabled')
            macros[master]='/say master'
            local failures=native.ResetAll(app)
            assert(#failures==1 and failures[1]=='ItemTree Mobs')
            assert(app.db.masterMacroEnabled==false and macros[master]=='/stopmacro')
        """)

    def test_hiding_target_buttons_preserves_secure_bindings_and_macro_sources(self):
        self.mock_macros()
        self.lua.execute(r"""
            quests={}
            function GetRealZoneText() return 'Local zone' end
            QuestTargetsDB={masterHidden=true, restedXPButton=true, itemTreeButton=false,
                itemTreeTargets={{name='Farm',zones={['local zone']=true}}}, autoMark=false}
            ItemTree={UI={}}
            local original=LibStub
            LibStub=function(name, silent)
                if name=='AceAddon-3.0' then return {GetAddon=function(_, addon)
                    if addon=='RXPGuides' then
                        return {RXPFrame={activeSteps={}}, GetCreatureName=function() end,
                            targeting={GetCurrentTargets=function() return {}, {'Guide'}, {} end}}
                    end
                end} end
                return original(name, silent)
            end
            boot()
            local app, ui=NS.app, NS.UI
            SlashCmdList.QUESTTARGETS('macro')
            local master, guide, farm=ui.master, NS.RestedXP.button, NS.ItemTree.target
            assert(master:IsShown() and master:GetAlpha()==0 and master.barWidth==0)
            assert(guide:IsShown() and guide:GetAlpha()==0 and not guide.inBar)
            assert(farm:IsShown() and farm:GetAlpha()==0)
            assert(master.entry.names.Guide and master.entry.names.Farm)
            assert(macroBody:find('Guide',1,true) and macroBody:find('Farm',1,true))
            ui.Settings(app)
            assert(ui.settings.masterModulesToggle.enabled~=false)
            local bind=ui.settings.restedXPHotkey
            bind.scripts.OnClick(bind)
            bind.scripts.OnKeyDown(bind, 'G')
            assert(GetBindingKey('CLICK QuestTargetsRestedXPTarget:LeftButton')=='G')
            master.scripts.PreClick(master,'LeftButton',false)
            assert(master.entry.names.Guide and master.entry.names.Farm)
            guide.scripts.PreClick(guide,'LeftButton',false)
            assert(guide:GetAttribute('macrotext1'):find('Guide',1,true))
            farm.scripts.PreClick(farm,'LeftButton',false)
            assert(farm:GetAttribute('macrotext1'):find('Farm',1,true))
            app.db.itemTreeIntegration=false
            app:Refresh(false)
            assert(not farm:GetAttribute('macrotext1') and not master.entry.names.Farm)
            assert(not macroBody:find('Farm',1,true) and macroBody:find('Guide',1,true))
            app.db.masterAllModules=false
            app:Refresh(false)
            assert(macroBody:match('^/nxt prepare\n/stopmacro$') and guide:GetAttribute('macrotext1'))
            assert(GetBindingKey('CLICK QuestTargetsRestedXPTarget:LeftButton')=='G')
            app.db.masterAllModules=true
            ui.settings.restedXPToggle.scripts.OnClick()
            master.scripts.PreClick(master,'LeftButton',false)
            assert((not master.entry or not master.entry.names.Guide) and macroBody:match('^/nxt prepare\n/stopmacro$'))
            assert(not guide:GetAttribute('macrotext1'))
            ui.settings.restedXPToggle.scripts.OnClick()
            assert(master.entry.names.Guide and macroBody:find('Guide',1,true))
            app.db.itemTreeIntegration=true
            app.db.hotkeysOnly=true
            app:Refresh(false)
            ui.UpdateSettings(app)
            ui.settings.itemTreeToggle.scripts.OnClick()
            app:Refresh(false)
            assert(not guide.inBar and master:GetAlpha()==0 and farm.inBar)
        """)

    def test_legacy_restedxp_visibility_migrates_once(self):
        self.lua.execute(r"""
            QuestTargetsDB={restedXPIntegration=false, itemTreeButton=false, rareScannerButton=false}
            boot()
            local db=NS.app.db
            assert(db.restedXPButton==nil and db.restedXPIntegration~=false)
            assert(db.itemTreeButton==false and db.rareScannerButton==false)
            db.restedXPIntegration=false
            event('ADDON_LOADED','QuestTargets')
            assert(db.restedXPButton==nil and db.restedXPIntegration==false)
        """)

    def test_native_macro_rotates_misses_and_clears_after_combat(self):
        self.mock_macros()
        self.lua.execute(r"""
            QuestTargetsDB={hidden=true}
            boot()
            local app, native=NS.app, NS.MasterMacro
            assert(macroIndex==121 and app.db.masterMacroEnabled)
            local entry={nameList={}, names={}, refs={}, finisherNames={}, distanceOrder=true}
            for i=1,12 do
                local name='Example creature '..i
                entry.nameList[i], entry.names[name]=name, true
            end
            entry.name=entry.nameList[1]
            NS.UI.master.entry=entry
            native.Sync(app, entry)
            local first, count=macroBody, edits
            assert(#first<=255 and first:find('/stopmacro [combat,exists,harm,nodead]',1,true))
            native.Sync(app, entry)
            assert(edits==count)
            SlashCmdList.QUESTTARGETSMASTER('c '..native.generation)
            flush()
            assert(macroBody~=first and native.lastResult.selected==false)
            local second=macroBody
            combat=true
            native.Sync(app, nil)
            assert(macroBody==second)
            combat=false
            native.Sync(app, nil)
            assert(macroBody:match('^/nxt prepare\n/stopmacro$'))
            SlashCmdList.QUESTTARGETS('macro off')
            assert(not app.db.masterMacroEnabled and macroBody=='/stopmacro')
        """)

    def test_existing_character_and_account_macros_are_preserved(self):
        self.mock_macros()
        self.lua.execute(r"""
            QuestTargetsDB={hidden=true, masterMacroEnabled=false}
            boot()
            for _, index in ipairs({1,121}) do
                macroIndex, macroBody=index,'/say player macro'
                SlashCmdList.QUESTTARGETS('macro')
                assert(not NS.app.db.masterMacroEnabled and edits==0)
                assert(macroBody=='/say player macro')
            end
        """)

    def test_existing_character_macro_updates_on_quest_completion_and_turn_in(self):
        self.mock_macros()
        self.lua.execute(r"""
            QuestTargetsDB={hidden=true, autoMark=false}
            quests[2]=nil
            NS.Database.ResolveTurnIns=function(quest)
                return quest.ready and {['Marshal Dughan']=true} or {}
            end
            boot()
            local slot=macroIndex
            assert(slot==121 and macroBody:find('Waldwolf',1,true))
            quests[1].ready=true
            event('QUEST_LOG_UPDATE'); flush()
            assert(macroBody:find('Marshal Dughan',1,true) and not macroBody:find('Waldwolf',1,true))
            combat=true
            event('PLAYER_REGEN_DISABLED')
            quests={}
            event('QUEST_TURNED_IN',1); flush()
            assert(macroBody:find('Marshal Dughan',1,true))
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(macroIndex==slot and macroBody:match('^/nxt prepare\n/stopmacro$'))
        """)

    def test_manual_edit_pauses_sync_until_explicit_repair(self):
        self.mock_macros()
        self.lua.execute(r"""
            boot()
            local slot=macroIndex
            macroBody='/say my change'
            quests={}
            local before=#messages
            event('QUEST_TURNED_IN',1); flush()
            assert(macroBody=='/say my change' and #messages==before+1)
            tick()
            assert(#messages==before+1)
            SlashCmdList.QUESTTARGETS('macro repair')
            assert(macroIndex==slot and macroBody:match('^/nxt prepare\n/stopmacro$'))
            assert(NS.app.db.masterMacroBody==macroBody)
        """)

    def test_direct_master_click_syncs_new_guide_targets_before_periodic_poll(self):
        self.mock_macros()
        self.lua.execute(r"""
            quests={}
            local guideTarget='Earlier guide NPC'
            local rxp={RXPFrame={activeSteps={}}, GetCreatureName=function() end,
                targeting={GetCurrentTargets=function() return {guideTarget}, {}, {} end}}
            local original=LibStub
            LibStub=function(name, silent)
                if name=='AceAddon-3.0' then return {GetAddon=function(_, addon)
                    if addon=='RXPGuides' then return rxp end
                end} end
                return original(name, silent)
            end
            boot()
            assert(macroBody:find(guideTarget,1,true))
            guideTarget='New guide NPC'
            local master=NS.UI.master
            master.scripts.PreClick(master,'LeftButton',false)
            master.scripts.PostClick(master,'LeftButton',false)
            flush()
            assert(macroBody:find(guideTarget,1,true) and not macroBody:find('Earlier guide NPC',1,true))
            guideTarget='Following guide NPC'
            local guide=NS.RestedXP.button
            guide.scripts.PreClick(guide,'LeftButton',false)
            guide.scripts.PostClick(guide,'LeftButton',false)
            flush()
            assert(macroBody:find(guideTarget,1,true) and not macroBody:find('New guide NPC',1,true))
        """)

    def test_first_login_creates_sword_macro_and_intro_can_drag_it(self):
        for flavor, interface in (('Forever', 16001), ('Retail', 120107), ('Classic Era', 11509),
                                  ('TBC Classic', 20506), ('Mists Classic', 50504)):
            with self.subTest(flavor=flavor):
                self.setUp()
                self.mock_macros(interface)
                self.check_first_login_macro_and_intro()

    def test_macro_intro_preserves_tracker_preferences_after_hotkeys_only(self):
        self.mock_macros(16001)
        self.lua.execute("QuestTargetsDB={hotkeysOnly=true, questieTrackerButtons=true, flareUITrackerButtons=false}")
        self.check_first_login_macro_and_intro()
        self.lua.execute('''
            assert(NS.app.db.questieTrackerButtons==true and NS.app.db.flareUITrackerButtons==false)
            assert(NS.app.db.questonTrackerButtons==nil)
            assert(NS.Core.TrackerButtonsEnabled(NS.app.db, 'questonTrackerButtons'))
        ''')

    def check_first_login_macro_and_intro(self):
        self.lua.execute(r"""
            local picked
            PickupMacro=function(index) picked=index end
            prepareBindingPopups()
            boot()
            assert(NS.MasterMacro.Available())
            assert(NS.app.db.masterMacroEnabled and macroIndex==121)
            assert(macroBody:find('/targetexact',1,true) and #macroBody<=255)
            assert(macroIcon==NS.MasterMacro.Icon)
            local wasHotkeysOnly=NS.app.db.hotkeysOnly
            if wasHotkeysOnly then SlashCmdList.QUESTTARGETS('intro') end
            if not wasHotkeysOnly then acceptBindingPopup() end
            local intro,master=QuestTargetsTutorial,NS.UI.master
            if wasHotkeysOnly then intro.primary.scripts.OnClick() end
            assert(master.barWidth==0 and master:GetAlpha()==0)
            assert(intro.tertiary:IsShown() and intro.text:GetText()==NS.L('tutorialChoose'))
            intro.tertiary.scripts.OnClick()
            assert(intro.macro:IsShown() and intro.text:GetText()==NS.L('tutorialMacroDrag'))
            assert(master.barWidth==0)
            intro.macro.scripts.OnDragStart()
            assert(picked==121)
            assert(not intro.primary.enabled, 'Place the macro before continuing')
            GetActionInfo=function(slot) if slot==12 then return 'macro',macroIndex end end
            ActionButton12.GetPagedID=function() return 12 end
            event('ACTIONBAR_SLOT_CHANGED',12); flush()
            intro:GetScript('OnUpdate')(intro,0.25)
            assert(intro.primary.enabled)
            intro.primary.scripts.OnClick()
            assert(intro.pointer.target==ActionButton12 and NS.app.tutorialTrial)
            assert(intro.text:GetText():find('#12',1,true))
            SlashCmdList.QUESTTARGETSMASTER('prepare')
            units.target={name='Waldwolf',guid='w'};currentGUID='w'
            SlashCmdList.QUESTTARGETSMASTER('c '..NS.MasterMacro.ready.generation)
            assert(intro.text:GetText():find('Waldwolf',1,true))
            intro.secondary.scripts.OnClick()
            intro.primary.scripts.OnClick()
            local arrow=intro.pointer.target
            assert(not intro.macro:IsShown() and arrow and arrow.parent==ActionButton12)
            assert(intro.text:GetText()==NS.L('tutorialPickerMacro') and not NS.UI.frame:IsShown())
            arrow:GetScript('PreClick')(arrow,'LeftButton',false)
            assert(NS.TargetPicker.frame:IsShown() and NS.TargetPicker.frame.rows[1].entry.tutorial)
            assert(NS.app.db.hotkeysOnly==wasHotkeysOnly and NS.app.db.masterMacroEnabled)
            intro.secondary.scripts.OnClick()
            intro.buttons[4].scripts.OnClick()
            intro.primary.scripts.OnClick()
            NS.app:Refresh(false)
            assert(master.barWidth==0 and NS.app.db.hotkeysOnly)
            NS.app.db.showPickerMacroArrow=false
            NS.PickerLaunchers.Sync(NS.app)
            SlashCmdList.QUESTTARGETS('intro')
            assert(intro.text:GetText():find(NS.L('tutorialMacroChoice'),1,true))
            intro.primary.scripts.OnClick()
            assert(intro.pointer.target==ActionButton12)
            intro.close.scripts.OnClick()
            assert(not NS.app.db.showPickerMacroArrow)
            assert(not master.barBorder or not master.barBorder:IsShown())
            NS.UI.Settings(NS.app)
            assert(NS.UI.settings.macroResetButton:GetText()==NS.L('resetMacros'))
        """)

    def test_intro_requires_explicit_save_before_reenabling_disabled_macro(self):
        self.mock_macros()
        self.lua.execute("""
            PickupMacro=function() end
            prepareBindingPopups();boot();acceptBindingPopup()
            local intro=QuestTargetsTutorial
            NS.MasterMacro.Toggle(NS.app,false)
            local idle=macroBody
            intro.tertiary.scripts.OnClick()
            assert(not NS.app.db.masterMacroEnabled and macroBody==idle)
            assert(intro.primary:GetText()==NS.L('introSave'))
            intro.secondary.scripts.OnClick()
            assert(not NS.app.db.masterMacroEnabled)
            intro.tertiary.scripts.OnClick()
            intro.primary.scripts.OnClick()
            assert(NS.app.db.masterMacroEnabled and intro.macro:IsShown())
        """)

    def test_reload_recovers_late_owned_action_bar_macro_without_replacement(self):
        for interface in (11509, 20506, 50504, 16001, 120107):
            for delayed in ('index', 'body', 'info', 'icon', 'emptyBody', 'emptyInfo'):
                with self.subTest(interface=interface, delayed=delayed):
                    self.setUp()
                    self.mock_macros(interface)
                    self.lua.globals().delayed = delayed
                    self.lua.execute(r"""
                        local saved = "/stopmacro [combat,exists,harm,nodead]\n/cleartarget"
                            .. "\n/targetexact [noexists] Waldwolf\n/cleartarget [dead]\n/nxt c 8"
                        local cached = saved:gsub('Waldwolf','Bär'):gsub('8$','6')
                        QuestTargetsDB={masterMacroEnabled=true,masterMacroBody=saved}
                        macroIndex,macroBody=121,cached
                        GetActionInfo=function(slot) if slot==12 then return 'macro',121 end end
                        GetMacroIndexByName=function(name)
                            return name=='Next!' and delayed~='index' and macroIndex or 0
                        end
                        GetMacroBody=function(i)
                            if delayed=='emptyBody' then return '' end
                            if i==macroIndex and delayed~='body' then return macroBody end
                        end
                        GetMacroInfo=function(i)
                            if delayed=='emptyInfo' then return '',0,'' end
                            if i==macroIndex and delayed~='info' then
                                return 'Next!', delayed~='icon' and NS.MasterMacro.Icon or nil, macroBody
                            end
                        end
                        local creates=0
                        CreateMacro=function() creates=creates+1 end
                        boot()
                        local app,native=NS.app,NS.MasterMacro
                        assert(NS.UI.master:GetAttribute('macrotext1'):find('Waldwolf',1,true))
                        assert(edits==0 and app.db.masterMacroBody==saved)
                        assert(not native.problem,'premature repair advice')
                        local noEvent=delayed=='body'
                        delayed=nil
                        if not noEvent then event('UPDATE_MACROS'); flush() end
                        tick(); flush()
                        local kind,index=GetActionInfo(12)
                        assert(kind=='macro' and native.OwnedIndex(app)==index,'lost the placed macro')
                        assert(macroBody:find('Waldwolf',1,true) and not macroBody:find('Bär',1,true))
                        assert(not native.problem and native.ready.body==macroBody)
                        assert(edits==1 and creates==0)
                        -- Recovery must end with the first complete ownership decision.
                        macroBody=cached
                        event('UPDATE_MACROS'); event('PLAYER_ENTERING_WORLD'); tick(); flush()
                        assert(macroBody==cached and edits==1 and native.problem=='masterMacroEdited')
                    """)

    def test_master_waits_for_its_exact_delayed_write_then_rebuilds_current_quest(self):
        for interface in (11509,20506,50504,16001,120107):
            for interim in ('old','empty','nil','idle'):
                with self.subTest(interface=interface, interim=interim):
                    self.setUp()
                    self.mock_macros(interface)
                    self.lua.execute(r"""
                        local interim=...
                        boot()
                        local app,native=NS.app,NS.MasterMacro
                        local before,oldEdit,queued,writes=macroBody,EditMacro,nil,0
                        EditMacro=function(index,_,_,body)
                            assert(index==121 and not combat and not native.EditorOpen())
                            queued=body
                            writes=writes+1
                            if interim=='empty' then macroBody=''
                            elseif interim=='nil' then macroBody=nil end
                            event('UPDATE_MACROS')
                            return index
                        end
                        local all=quests
                        quests[1].objectives[1].text='Bär getötet: 2/8'
                        if interim=='idle' then quests={} end
                        event('QUEST_LOG_UPDATE'); flush()
                        assert(queued and app.db.masterMacroBody==before and not native.ready)
                        quests=all
                        quests[1].objectives[1].text='Ratte getötet: 2/8'
                        event('QUEST_LOG_UPDATE'); flush()
                        for i=1,3 do tick(); flush() end
                        assert(writes==1 and not native.problem and app.db.masterMacroBody==before)
                        macroBody=queued:gsub('\n','\r\n')..'\r\n'
                        combat=true; event('UPDATE_MACROS'); tick(); flush()
                        combat=false; MacroFrame={IsShown=function() return true end}
                        event('PLAYER_REGEN_ENABLED'); tick(); flush()
                        assert(writes==1 and app.db.masterMacroBody==before)
                        MacroFrame=nil; EditMacro=oldEdit; tick(); flush()
                        assert(macroIndex==121 and macroBody:find('Ratte',1,true),macroBody)
                        assert(app.db.masterMacroBody==macroBody and native.ready.body==macroBody and not native.problem)
                    """,interim)

    def test_pending_master_write_cannot_claim_an_edit_or_another_slot(self):
        for change in ('manual','deleted','moved','account'):
            with self.subTest(change=change):
                self.setUp()
                self.mock_macros()
                self.lua.execute(r"""
                    local change=...
                    boot()
                    local before,writes,queued=macroBody,0,nil
                    EditMacro=function(index,_,_,body) writes=writes+1; queued=body; return index end
                    quests[1].objectives[1].text='Bär getötet: 2/8'
                    event('QUEST_LOG_UPDATE'); flush()
                    assert(writes==1 and queued~=before)
                    if change=='manual' then macroBody='/say private'
                    elseif change=='deleted' then macroIndex=nil
                    else macroIndex=change=='moved' and 122 or 1; macroBody=queued end
                    event('UPDATE_MACROS'); tick(); flush()
                    assert(writes==1 and NS.app.db.masterMacroBody==before and NS.MasterMacro.problem)
                    macroIndex,macroBody=121,queued
                    tick(); flush()
                    assert(writes==1 and NS.app.db.masterMacroBody==before and not NS.MasterMacro.OwnedIndex(NS.app))
                """,change)

    def test_persistent_empty_readback_is_protected_but_can_be_explicitly_repaired(self):
        self.mock_macros()
        self.lua.execute("""
            boot()
            local old,write=macroBody,EditMacro
            EditMacro=function(index) macroBody=''; return index end
            quests[1].objectives[1].text='Bär getötet: 2/8'
            event('QUEST_LOG_UPDATE'); flush()
            EditMacro=write; mockTime=10; tick(); flush()
            assert(macroBody=='' and NS.app.db.masterMacroBody==old and NS.MasterMacro.problem)
            SlashCmdList.QUESTTARGETS('macro repair')
            assert(macroBody:find('Bär',1,true) and not NS.MasterMacro.problem)
        """)

    def test_lost_master_write_retries_only_after_verifying_the_old_body(self):
        self.mock_macros()
        self.lua.execute("""
            boot()
            local old,write=macroBody,EditMacro
            EditMacro=function(index) return index end
            quests[1].objectives[1].text='Bär getötet: 2/8'
            event('QUEST_LOG_UPDATE'); flush()
            assert(NS.app.db.masterMacroBody==old)
            EditMacro=write; mockTime=10; tick(); flush()
            assert(macroBody:find('Bär',1,true) and not NS.MasterMacro.problem)
        """)

    def test_reload_reports_a_persistently_missing_macro_without_recreating_it(self):
        self.mock_macros()
        self.lua.execute(r"""
            QuestTargetsDB={masterMacroEnabled=true,masterMacroBody='/stopmacro'}
            GetMacroInfo=function() return nil end
            boot()
            tick(); flush()
            assert(NS.MasterMacro.problem=='masterMacroMissing' and not macroIndex)
        """)

    def test_reload_never_claims_a_late_unverified_macro(self):
        self.mock_macros()
        self.lua.execute(r"""
            local saved="/stopmacro [combat,exists,harm,nodead]\n/cleartarget"
                .. "\n/targetexact Waldwolf\n/cleartarget [dead]\n/nxt c 8"
            QuestTargetsDB={masterMacroEnabled=true,masterMacroBody=saved}
            GetMacroInfo=function() return 'Next!',NS.MasterMacro.Icon,macroBody end
            boot()
            macroIndex,macroBody=121,'/say private'
            event('UPDATE_MACROS'); tick(); flush()
            assert(edits==0 and macroBody=='/say private' and NS.MasterMacro.problem=='masterMacroEdited')
            macroBody=saved:gsub('Waldwolf','Bär'):gsub('8$','6')
            event('UPDATE_MACROS'); tick(); flush()
            assert(edits==0 and not NS.MasterMacro.OwnedIndex(NS.app))
        """)

    def test_intro_reuses_previously_generated_macro_with_stale_saved_body(self):
        for bartender in (False, True):
            with self.subTest(bartender=bartender):
                self.setUp()
                self.lua.globals().useBartender = bartender
                self.mock_macros()
                self.lua.execute(r"""
                    local cachedBody = "/stopmacro [combat,exists,harm,nodead]\n/cleartarget"
                        .. "\n/targetexact [noexists] Wandering Swordsman\n/cleartarget [dead]"
                        .. "\n/targetexact [noexists] Soboz\n/cleartarget [dead]"
                        .. "\n/ping [@target,exists,harm,nodead]\n/nxt c 2"
                    C_Ping = {SendMacroPing=function() end}
                    QuestTargetsDB = {masterMacroEnabled=true, masterMacroBody='/stopmacro'}
                    macroIndex, macroIcon, macroBody = 121, NS.MasterMacro.Icon, cachedBody .. "\r\n"
                    GetMacroInfo = function() return 'Next!', macroIcon, macroBody end
                    GetActionInfo = function(slot) if slot==12 then return 'macro',macroIndex end end
                    local owner = ActionButton12
                    if useBartender then
                        owner = CreateFrame("Button", "BT4Button12", UIParent, "SecureActionButtonTemplate")
                        owner.GetName = function() return "BT4Button12" end
                        owner:SetSize(36,36)
                        owner:SetAttribute("type", "action")
                        owner:SetAttribute("action", 12)
                        local prior = LibStub
                        LibStub = setmetatable({GetLibrary=function(_, name, silent)
                            assert(name=="LibActionButton-1.0" and silent)
                            return {GetAllButtons=function() return {[owner]=true} end, RegisterCallback=function() end}
                        end}, {__call=function(_,...) return prior(...) end})
                    else
                        owner.GetPagedID = function() return 12 end
                    end
                    PickupMacro = function() error('already placed on the action bar') end
                    prepareBindingPopups()
                    boot()
                    assert(NS.MasterMacro.OwnedIndex(NS.app)==121, 'recover the cached macro at login')
                    assert(macroBody~=cachedBody and macroBody==NS.app.db.masterMacroBody)
                    local launchers=NS.PickerLaunchers
                    local function openAndClose()
                        local arrow=assert(launchers.TutorialArrow(NS.app, "macro"))
                        assert(arrow.parent==owner and arrow:IsVisible())
                        arrow:GetScript("PreClick")(arrow,"LeftButton",false)
                        assert(NS.TargetPicker.frame:IsShown())
                        arrow:GetScript("PreClick")(arrow,"LeftButton",false)
                        assert(not NS.TargetPicker.frame:IsShown())
                    end
                    openAndClose()
                    SlashCmdList.QUESTTARGETS('macro')
                    assert(not NS.MasterMacro.problem)
                    SlashCmdList.QUESTTARGETS('intro')
                    local intro = QuestTargetsTutorial
                    intro.secondary.scripts.OnClick()
                    intro.tertiary.scripts.OnClick()
                    assert(intro.text:GetText()==NS.L('tutorialMacroDrag') and intro.primary.enabled)
                    intro.primary.scripts.OnClick()
                    assert(intro.pointer.target==owner)
                    intro.close.scripts.OnClick()
                    openAndClose()
                    assert(GetActionInfo(12)=="macro" and NS.MasterMacro.OwnedIndex(NS.app)==121)
                """)

    def test_first_login_defers_macro_creation_in_combat(self):
        self.mock_macros()
        self.lua.execute(r"""
            combat=true
            boot()
            assert(not macroIndex)
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(macroIndex==121 and NS.app.db.masterMacroEnabled)
            SlashCmdList.QUESTTARGETS('macro off')
            event('PLAYER_LOGIN'); flush()
            assert(not NS.app.db.masterMacroEnabled)
        """)

    def test_confirmed_target_is_kept_until_it_dies_or_changes(self):
        self.mock_macros()
        self.lua.execute(r"""
            boot()
            local app, native=NS.app, NS.MasterMacro
            SlashCmdList.QUESTTARGETS('macro')
            local entry={name='Kobold Vermin', nameList={'Kobold Vermin','Kobold Worker','Gryan Stoutmantle'},
                names={['Kobold Vermin']=true,['Kobold Worker']=true,['Gryan Stoutmantle']=true},
                finisherNames={['Gryan Stoutmantle']=true}, refs={}, distanceOrder=true}
            NS.UI.master.entry=entry
            native.Sync(app, entry)
            local search=macroBody
            units.target={name='Kobold Vermin'}
            event('PLAYER_TARGET_CHANGED')
            SlashCmdList.QUESTTARGETSMASTER('c '..native.generation)
            flush()
            assert(native.lastResult.selected==true)
            local keep=macroBody
            assert(keep:match('^/nxt prepare\n/stopmacro %[exists,harm,nodead%]\n'))
            assert(keep:find('/cleartarget',1,true) and #keep<=255)
            assert(keep:find('/targetexact [noexists] Kobold Vermin',1,true))
            units.target.dead=true
            native.Sync(app, entry)
            assert(macroBody:match('^/nxt prepare\n/stopmacro %[%s*combat,'))
            units.target={name='Gryan Stoutmantle',friendly=true}
            event('PLAYER_TARGET_CHANGED')
            flush()
            assert(macroBody:match('^/nxt prepare\n/stopmacro %[exists,noharm,nodead%]\n'))
            units.target={name='Unrelated NPC',friendly=true}
            event('PLAYER_TARGET_CHANGED')
            flush()
            assert(macroBody:match('^/nxt prepare\n/stopmacro %[%s*combat,'))
        """)

    def test_retired_position_trial_never_listens_to_the_keyboard(self):
        self.mock_macros()
        self.lua.execute("""
            boot()
            SetBinding('W','MOVEFORWARD')
            SetBinding('SHIFT-H','ACTIONBUTTON12')
            SetBinding('J','CLICK BT4Button1:LeftButton')
            local count, body=#frames, macroBody
            for _,typing in ipairs({true,false}) do
                GetCurrentKeyBoardFocus=function() if typing then return {} end end
                SlashCmdList.QUESTTARGETS('macro position')
                assert(messages[#messages]:find(NS.L('masterMacroPositionRetired'),1,true))
                assert(#frames==count and macroBody==body)
                assert(GetBindingAction('W')=='MOVEFORWARD')
                assert(GetBindingAction('SHIFT-H')=='ACTIONBUTTON12')
                assert(GetBindingAction('J')=='CLICK BT4Button1:LeftButton')
            end
            assert(NS.app.db.masterMacroEnabled and not NS.MasterMacro.TogglePositionTrial)
        """)

    def test_master_key_labels_appear_only_in_tooltip_and_update_without_reloading(self):
        self.lua.execute(r"""
            boot()
            local master=NS.UI.master
            local action='CLICK QuestTargetsMaster:LeftButton'
            assert(not master.hotkey)
            master.scripts.OnEnter(master)
            SetBinding('SHIFT-G',action)
            SetBinding('BUTTON4',action)
            combat=true
            event('UPDATE_BINDINGS')
            assert(not master.hotkey)
            local found
            for _, line in ipairs(GameTooltip.lines) do
                if line==NS.L('masterBindingsTooltip'):format('SHIFT-G / BUTTON4') then found=true end
            end
            assert(found)
            SetBinding('SHIFT-G')
            SetBinding('BUTTON4')
            event('UPDATE_BINDINGS')
            for _, line in ipairs(GameTooltip.lines) do
                assert(not line:find('SHIFT-G',1,true) and not line:find('BUTTON4',1,true))
            end
        """)
