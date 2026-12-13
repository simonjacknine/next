import unittest

import test_quest_targets as addon


class MacroSetupRetryTests(unittest.TestCase):
    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute("""
            MAX_ACCOUNT_MACROS=120
            local characterLimit=4
            MAX_CHARACTER_MACROS=characterLimit
            QuestTargetsDB={myTargets={'Wolf'}}
            slots, bodies, attempts={}, {}, {}
            used, nextSlot, reads=4, 121, 0
            GetNumMacros=function() reads=reads+1; return 100, used end
            GetMacroIndexByName=function(name) return slots[name] or 0 end
            GetMacroBody=function(slot) return bodies[slot] end
            CreateMacro=function(name, icon, body, character)
                attempts[name]=(attempts[name] or 0)+1
                assert(character and used<characterLimit and not slots[name])
                if transient then error('temporary API failure') end
                local slot=nextSlot
                slots[name], bodies[slot], nextSlot, used=slot, body, slot+1, used+1
                event('UPDATE_MACROS')
                C_Timer.After(0, function() event('UPDATE_MACROS') end)
                return slot
            end
            EditMacro=function(slot, _, _, body)
                bodies[slot]=body
                event('UPDATE_MACROS')
            end
            function settle() tick(); flush(); tick(); flush() end
        """)

    def test_free_character_slots_restore_master_then_module_in_same_session(self):
        self.lua.execute("""
            boot(); settle()
            assert(not NS.app.masterMacroInitialized and not next(attempts) and reads==1)
            local failures=#messages
            used=3
            MacroFrame={IsShown=function() return true end}
            event('UPDATE_MACROS'); event('UPDATE_MACROS'); settle()
            assert(not next(attempts))
            MacroFrame=nil
            combat=true
            settle()
            assert(not next(attempts))
            combat=false
            event('PLAYER_REGEN_ENABLED'); settle()
            assert(attempts['Next!']==1 and NS.app.db.masterMacroEnabled and NS.app.masterMacroInitialized)
            assert(not slots['My Targets'] and not attempts['My Targets'])
            used=3
            event('UPDATE_MACROS'); settle()
            assert(attempts['My Targets']==1 and bodies[slots['My Targets']]:find('Wolf',1,true))
            assert(#messages==failures)
            slots['Next!'],slots['My Targets'],used=nil,nil,2
            event('UPDATE_MACROS'); settle()
            assert(attempts['Next!']==1 and attempts['My Targets']==1)
        """)

    def test_retry_after_api_error_rechecks_current_data_without_an_event(self):
        self.lua.execute("""
            used=0
            transient=true
            boot(); settle()
            local app=NS.app
            assert(not app.masterMacroInitialized and not app.db.myTargetsMacroBody)
            assert(attempts['Next!']==1 and attempts['My Targets']==1)
            transient=false
            NS.MyTargets.Add(app,'Bear')
            for i=1,10 do event('UPDATE_MACROS'); settle() end
            assert(attempts['Next!']==1 and attempts['My Targets']==1)
            mockTime=5
            settle()
            assert(app.masterMacroInitialized and app.db.masterMacroEnabled)
            assert(app.db.myTargetsMacroBody:find('Bear',1,true))
            assert(attempts['Next!']==2 and attempts['My Targets']==2)
        """)

    def test_retry_respects_disabled_master_and_same_name_conflicts(self):
        self.lua.execute("""
            boot(); settle()
            assert(NS.MasterMacro.Toggle(NS.app,false)=='masterMacroDisabled')
            slots['My Targets'],bodies[1],used=1,'/say personal',0
            event('UPDATE_MACROS'); settle()
            assert(not next(attempts) and bodies[1]=='/say personal')
            slots['My Targets'],bodies[122]=122,'/say private'
            event('UPDATE_MACROS'); settle()
            assert(not next(attempts) and bodies[122]=='/say private')
            assert(NS.app.db.masterMacroEnabled==false and not NS.app.db.myTargetsMacroBody)
        """)

    def test_creation_waits_for_confirmed_body_before_recording_ownership(self):
        self.lua.execute("""
            used=0
            local read=GetMacroBody
            GetMacroBody=function() return nil end
            boot(); settle()
            assert(not NS.app.db.masterMacroEnabled and not NS.app.db.myTargetsMacroBody)
            GetMacroBody=read
            event('UPDATE_MACROS'); settle()
            assert(NS.app.masterMacroInitialized and NS.app.db.myTargetsMacroBody)
            assert(attempts['Next!']==1 and attempts['My Targets']==1)
        """)

    def test_module_disabled_while_waiting_does_not_take_a_free_slot(self):
        self.lua.execute("""
            QuestTargetsDB.masterMacroEnabled=false
            QuestTargetsDB.myTargets={}
            ItemTree={UI={}}
            boot(); settle()
            assert(not next(attempts))
            NS.app.db.itemTreeIntegration=false
            used=0
            event('UPDATE_MACROS'); settle()
            assert(not next(attempts))
        """)

    def test_created_slot_with_blank_readback_is_verified_without_recreation(self):
        self.lua.execute(r"""
            used=0
            local read=GetMacroBody
            GetMacroBody=function() return '\r\n' end
            boot(); settle()
            mockTime=10; settle()
            assert(not NS.app.db.masterMacroBody and not NS.app.db.myTargetsMacroBody)
            GetMacroBody=read
            event('UPDATE_MACROS'); settle()
            assert(attempts['Next!']==1 and attempts['My Targets']==1)
            assert(NS.app.db.masterMacroBody==bodies[slots['Next!']])
            assert(NS.app.db.myTargetsMacroBody==bodies[slots['My Targets']])
            assert(NS.app.masterMacroInitialized and NS.app.db.masterMacroEnabled)
        """)

    def test_retry_rejects_foreign_body_after_partial_creation(self):
        self.lua.execute("""
            used=0
            local create=CreateMacro
            CreateMacro=function(name, icon, body, character)
                return create(name, icon, '/say mine', character)
            end
            boot(); settle()
            mockTime=60
            event('UPDATE_MACROS'); settle()
            assert(attempts['Next!']==1 and attempts['My Targets']==1)
            assert(bodies[slots['Next!']]=='/say mine' and bodies[slots['My Targets']]=='/say mine')
            assert(not NS.app.db.masterMacroBody and not NS.app.db.myTargetsMacroBody)
        """)

    def test_native_full_notice_and_manual_creation_from_settings(self):
        self.lua.execute("""
            prepareBindingPopups()
            local show, notices=StaticPopup_Show,0
            StaticPopup_Show=function(which,...)
                if which=='NEXT_CHARACTER_MACROS_FULL' then
                    notices=notices+1
                    local dialog=show(which,...)
                    assert(dialog.text:find('kein Charaktermakroplatz frei',1,true))
                    assert(dialog.text:find(NS.L('buttonsBar')..' → '..NS.L('resetMacros'),1,true))
                    return dialog
                end
                return show(which,...)
            end
            MacroFrame={IsShown=function() return true end}
            boot(); settle()
            assert(notices==0)
            MacroFrame=nil
            combat=true
            settle()
            assert(notices==0)
            combat=false
            event('PLAYER_REGEN_ENABLED'); settle()
            assert(notices==1 and not next(attempts))
            StaticPopup_Hide('NEXT_CHARACTER_MACROS_FULL')
            event('UPDATE_MACROS'); settle(); mockTime=35; settle()
            assert(notices==1)
            used=0 -- click before delivery of the queued UPDATE_MACROS
            NS.UI.Settings(NS.app)
            NS.UI.settings.macroResetButton:GetScript('OnClick')()
            assert(bindingPopup.which=='NEXT_RESET_MACROS')
            acceptBindingPopup(); settle()
            assert(notices==1 and slots['Next!'] and slots['My Targets'])
        """)

    def test_unknown_capacity_defers_to_create_macro_and_retries_api_failures(self):
        for capacity in ("GetNumMacros=nil", "GetNumMacros=function() error('unavailable') end",
                         "GetNumMacros=function() return 100,nil end", "MAX_CHARACTER_MACROS=nil"):
            with self.subTest(capacity=capacity):
                self.setUp()
                self.lua.execute(capacity)
                self.lua.execute("""
                    prepareBindingPopups()
                    local show=StaticPopup_Show
                    StaticPopup_Show=function(which,...)
                        assert(which~='NEXT_CHARACTER_MACROS_FULL' and which~='NEXT_RESET_MACROS_SPACE')
                        return show(which,...)
                    end
                    used=0; transient=true
                    boot(); settle()
                    assert(attempts['Next!']==1 and attempts['My Targets']==1)
                    assert(not NS.app.db.masterMacroBody)
                    transient=false; mockTime=5; settle()
                    assert(NS.app.db.masterMacroEnabled and slots['My Targets'])
                    slots['My Targets']=nil; used=1
                    local failures=NS.MasterMacro.ResetAll(NS.app)
                    assert(#failures==0 and slots['My Targets'])
                """)

    def test_allocated_slots_wait_for_name_lookup_across_retries_and_manual_reset(self):
        self.lua.execute("""
            local lookup=GetMacroIndexByName
            GetMacroIndexByName=function() return 0 end
            used=2
            boot(); settle()
            local app=NS.app
            assert(used==4 and not app.db.masterMacroBody and not app.db.myTargetsMacroBody)
            for _,time in ipairs({1,6,120}) do
                used=time==1 and 3 or 4 -- a manual retry has space even before backoff expires
                mockTime=time
                event('UPDATE_MACROS'); settle()
                NS.MasterMacro.Toggle(app,true)
                NS.MasterMacro.Repair(app)
                assert(NS.MasterMacro.CheckResetSlots(app))
                NS.MasterMacro.ResetAll(app)
                assert(not app.db.masterMacroBody and not app.db.myTargetsMacroBody)
            end
            used=2 -- capacity alone must never trigger duplicate creation
            mockTime=180; event('UPDATE_MACROS'); settle(); NS.MasterMacro.ResetAll(app)
            assert(attempts['Next!']==1 and attempts['My Targets']==1)
            GetMacroIndexByName=lookup
            assert(NS.MasterMacro.Repair(app)=='masterMacroEnabled')
            settle()
            assert(app.db.masterMacroBody and app.db.myTargetsMacroBody)
            assert(attempts['Next!']==1 and attempts['My Targets']==1)
        """)

    def test_reset_separates_allocated_and_confirmed_macros(self):
        self.lua.execute("""
            prepareBindingPopups()
            used=0
            boot(); settle()
            slots['Next!'], slots['My Targets'], used=nil,nil,0
            ItemTree={UI={}}
            local lookup=GetMacroIndexByName
            local itemTreeVisible=false
            GetMacroIndexByName=function(name)
                if name=='ItemTree Mobs' and not itemTreeVisible then return 0 end
                return lookup(name)
            end
            local app=NS.app
            local refresh=app.Refresh
            app.Refresh=function(self, ...)
                refresh(self, ...)
                NS.MasterMacro.SyncModule(self,'Future Macro',1,'futureMacroBody','/stopmacro',true)
            end
            NS.UI.Settings(app)
            NS.UI.settings.macroResetButton:GetScript('OnClick')()
            local before=#messages
            acceptBindingPopup()
            assert(#messages==before+2, 'separate allocated slots from confirmed creations')
            local report=messages[before+1]
            assert(report:find('Next!',1,true) and report:find('My Targets',1,true))
            assert(not report:find('ItemTree Mobs',1,true) and report:find('Future Macro',1,true), report)
            assert(messages[before+2]==NS.L('resetMacrosPending'):format('ItemTree Mobs'))
            assert(attempts['ItemTree Mobs']==1 and not app.db.itemTreeMacroBody)
            itemTreeVisible=true
            settle()
            assert(attempts['ItemTree Mobs']==1 and app.db.itemTreeMacroBody and #messages==before+2)
        """)

    def test_open_editor_reports_reason_before_confirmation_and_on_accept(self):
        self.lua.execute("""
            prepareBindingPopups()
            used=0
            boot(); settle()
            NS.UI.Settings(NS.app)
            local click=NS.UI.settings.macroResetButton:GetScript('OnClick')
            local hint=NS.L('macroEditorOpen')
            local writes=0
            local function forbid() writes=writes+1; error('macro write with open editor') end
            CreateMacro,EditMacro=forbid,forbid
            MacroFrame={IsShown=function() return true end}
            local popup=bindingPopup
            click()
            assert(bindingPopup==popup and messages[#messages]==hint)
            for _,cmd in ipairs({'macro','macro repair','macro off'}) do
                local count=#messages
                SlashCmdList.QUESTTARGETS(cmd)
                assert(#messages==count+1 and messages[#messages]:find(hint,1,true))
            end
            MacroFrame=nil
            click()
            assert(bindingPopup.which=='NEXT_RESET_MACROS')
            MacroFrame={IsShown=function() return true end}
            local count=#messages
            acceptBindingPopup()
            assert(#messages==count+1 and messages[#messages]==hint and writes==0)
        """)

    def test_reset_button_reports_current_shortfall_on_every_click(self):
        self.lua.execute("""
            prepareBindingPopups()
            boot(); settle()
            NS.UI.Settings(NS.app)
            local click=NS.UI.settings.macroResetButton:GetScript('OnClick')
            local function shortage(needed, free)
                click()
                assert(bindingPopup.which=='NEXT_RESET_MACROS_SPACE')
                assert(bindingPopup.text==NS.L('resetMacroSpace'):format(needed, free, needed-free))
                StaticPopup_Hide(bindingPopup.which)
                assert(not next(attempts))
            end
            shortage(2, 0)
            used=3
            shortage(2, 1)
            ItemTree={UI={}}
            NS.RareScanner.EnabledProvider=function() return 'RareScanner' end
            shortage(4, 1)
            slots['Next! Rares']=1 -- a same-name account macro blocks creation
            slots['My Targets']=121
            shortage(2, 1)
            NS.app.db.masterMacroEnabled=false
            click()
            assert(bindingPopup.which=='NEXT_RESET_MACROS')
        """)

    def test_registered_module_participates_in_capacity_check_and_reset(self):
        self.lua.execute("""
            prepareBindingPopups()
            used=4
            boot(); settle()
            local master=NS.MasterMacro
            master.RegisterResetMacro('Extra Macro',function() return true end,function(app)
                return master.SyncModule(app,'Extra Macro',1,'extraMacroBody','/stopmacro',true,true)
            end)
            used=2
            assert(not master.CheckResetSlots(NS.app) and not attempts['Extra Macro'])
            used=1
            local failures, _, created=master.ResetAll(NS.app)
            assert(#failures==0 and #created==3 and attempts['Extra Macro']==1)
            assert(NS.app.db.extraMacroBody=='/stopmacro')
        """)

    def test_reset_rechecks_on_accept_before_editing_existing_macros(self):
        self.lua.execute("""
            prepareBindingPopups()
            boot(); settle()
            NS.UI.Settings(NS.app)
            local click=NS.UI.settings.macroResetButton:GetScript('OnClick')
            slots['Next!'],bodies[121],nextSlot=121,'/say draft',122
            NS.app.db.masterMacroBody='/stopmacro'
            used=3
            click()
            assert(bindingPopup.which=='NEXT_RESET_MACROS')
            used=4
            acceptBindingPopup()
            assert(bindingPopup.which=='NEXT_RESET_MACROS_SPACE' and bindingPopup.shown)
            assert(bindingPopup.text==NS.L('resetMacroSpace'):format(1,0,1))
            assert(bodies[121]=='/say draft' and not next(attempts))
            StaticPopup_Hide(bindingPopup.which)
            used=3
            click(); acceptBindingPopup()
            assert(used==4 and attempts['My Targets']==1 and bodies[121]~='/say draft')
            click() -- all character slots are full, but both macros exist
            assert(bindingPopup.which=='NEXT_RESET_MACROS')
            acceptBindingPopup()
            assert(attempts['My Targets']==1 and not attempts['Next!'])
        """)
