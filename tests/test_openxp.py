"""Next! consumes the public OpenXP.API v2 contract on WoW Forever."""
import unittest

import test_quest_targets as addon
import test_quest_targets_master_macro as harness


class OpenXPTests(unittest.TestCase):
    def load(self, interface=16001, late=False, native=True):
        addon.QuestTargetsTests.setUp(self)
        if native:
            harness.MasterMacroTests.mock_macros(self, interface)
        self.lua.execute("""
            local late, interface = ...
            GetBuildInfo=function() return '', '', '', interface end
            calls, subscriptions = 0, 0
            wanted={{name='Kobold Vermin',enemy=true},{name='Hogger',enemy=true}}
            api={version=2,
                GetTargets=function()
                    calls=calls+1
                    return wanted
                end,
                RegisterCallback=function(fn)
                    subscriptions=subscriptions+1
                    changed=fn
                    return true
                end,
            }
            if not late then OpenXP={API=api} end
            boot()
            app,master=NS.app,NS.UI.master
            function click()
                master.scripts.PreClick(master,'LeftButton',false)
                return master:GetAttribute('macrotext1')
            end
            function normal()
                click()
                assert(master.entry.names.Waldwolf and #master.entry.nameList==1)
            end
        """, late, interface)

    def test_master_keybind_and_macro_follow_current_targets_without_questiedb(self):
        self.load()
        self.lua.execute("""
            assert(subscriptions==1 and master.entry.nameList[1]=='Kobold Vermin')
            assert(master.entry.names.Hogger and not master.entry.finisherNames.Hogger)
            assert(macroBody:find('Kobold Vermin',1,true) and not UnitExists('target'))
            wanted={{name='Marschall Dughan',enemy=false}}
            changed('STEP_CHANGED')
            flush()
            assert(master.entry.finisherNames['Marschall Dughan'] and not master.entry.names.Hogger)
            assert(macroBody:find('Marschall Dughan',1,true) and not macroBody:find('Hogger',1,true))
            wanted={{name='Hogger',enemy=true}}
            assert(click():find('Hogger',1,true))
            wanted={{name='Goldzahn',enemy=true}}
            SlashCmdList.QUESTTARGETSMASTER('prepare')
            assert(macroBody:find('Goldzahn',1,true) and not macroBody:find('Hogger',1,true))
            wanted={}
            changed('STEPS_UPDATED')
            flush()
            assert(not master.entry.names.Goldzahn and master.entry.names.Waldwolf)
            assert(not macroBody:find('Goldzahn',1,true))
            wanted={{name='New Guide NPC',enemy=false}}
            changed('GUIDE_LOADED')
            flush()
            assert(master.entry.names['New Guide NPC'])
            wanted={}
            tick()
            assert(not master.entry.names['New Guide NPC'])
            assert(not UnitExists('target') and subscriptions==1)
        """)

    def test_no_macro_late_load_switches_and_other_guides(self):
        self.load(late=True, native=False)
        self.lua.execute("""
            normal()
            OpenXP={API=api}
            event('ADDON_LOADED','OpenXP')
            flush()
            assert(master.entry.names.Hogger and subscriptions==1)
            assert(table.concat(NS.TargetSources.MasterModules(app),' '):find('OpenXP',1,true))
            wanted={{name='Grayson',enemy=false}}
            changed('STEP_CHANGED')
            flush()
            assert(master.entry.finisherNames.Grayson and not master.entry.names.Hogger)
            NS.UI.Settings(app)
            local option=NS.UI.settings.openXPToggle
            assert(option:GetChecked())
            Polestar={Engine={
                GetStepIndex=function() return 1 end,
                GetStepView=function() return {goals={{status='active',t='talk',npcName='Other Guide'}}} end,
            }}
            option.scripts.OnClick()
            assert(not master.entry.names.Grayson and master.entry.names['Other Guide'])
            local before=calls
            changed('STEPS_UPDATED')
            flush()
            assert(calls==before and not option:GetChecked())
            option.scripts.OnClick()
            assert(master.entry.names.Grayson and master.entry.names['Other Guide'])
            app.db.masterAllModules=false
            normal()
            app.db.masterAllModules=true
            app.db.polestarIntegration=false
            app:Refresh()
            assert(master.entry.names.Grayson and not master.entry.names['Other Guide'])
            assert(subscriptions==1)
            OpenXP=nil
            normal()
        """)

    def test_combat_lockdown_and_stale_callbacks(self):
        self.load()
        self.lua.execute("""
            assert(master.entry.names.Hogger)
            local before, writes, reads = macroBody, edits, calls
            combat=true
            wanted={{name='New Target',enemy=true}}
            changed('STEP_CHANGED')
            tick()
            flush()
            assert(macroBody==before and edits==writes and calls==reads)
            combat=false
            event('PLAYER_REGEN_ENABLED')
            flush()
            assert(master.entry.names['New Target'] and not master.entry.names.Hogger)
            local old=changed
            OpenXP.API={version=3,RegisterCallback=api.RegisterCallback,GetTargets=api.GetTargets}
            app:Refresh()
            flush()
            assert(subscriptions==2)
            local prior=calls
            old('GUIDE_LOADED')
            changed('UNKNOWN_EVENT')
            flush()
            assert(calls==prior)
            OpenXP.API=api
            app:Refresh()
            assert(subscriptions==2)
        """)

    def test_invalid_targets_failed_reads_and_retry(self):
        self.load(late=True)
        self.lua.execute(r"""
            local subscribe=api.RegisterCallback
            api.RegisterCallback=function() return false end
            OpenXP={API=api}
            app:Refresh()
            assert(master.entry.names.Hogger)
            api.RegisterCallback=subscribe
            tick()
            assert(subscriptions==1)
            local get=api.GetTargets
            api.GetTargets=function() error('provider not ready') end
            normal()
            api.GetTargets=get
            wanted={{name='Hogger\n/run bad()',enemy=true},{name='/target [harm] Wolf',enemy=true},
                {name='[mod] Bad',enemy=true},{name='No role'},{name=3,enemy=false},false,
                {name='  ',enemy=true},{name='Friendly',enemy=false},{name='Friendly',enemy=false}}
            click()
            assert(#master.entry.nameList==2 and master.entry.finisherNames.Friendly)
            assert(not master:GetAttribute('macrotext1'):find('/run',1,true))
            wanted={{name='Friendly',enemy=true}}
            click()
            assert(master.entry.names.Friendly and not master.entry.finisherNames.Friendly)
            wanted='bad data'
            normal()
            api.version=1
            normal()
            assert(not NS.OpenXP.Available())
            api.version=2
            api.GetTargets=nil
            normal()
            assert(not NS.OpenXP.Available())
        """)

    def test_questiedb_enriches_localized_names_and_other_clients_ignore_openxp(self):
        self.load(late=True)
        self.lua.execute("""
            LibQuestieDB={flavor={name='Forever'}, RequireContract=function() return true end,
                l10n={currentLocale=GetLocale()}, Item={Get=function() end},Quest={Get=function() end},
                Npc={Get=function() end, IdsByName=function(name)
                    if name=='Behüterin Ladimore' then return {576} end
                end}}
            wanted={{name='Behüterin Ladimore',enemy=false}}
            OpenXP={API=api}
            app:Refresh()
            assert(master.entry.finisherNames['Behüterin Ladimore'])
            assert(NS.Proximity.names['Behüterin Ladimore'][576])
        """)
        for interface in (120107, 11509, 20506, 50504):
            with self.subTest(interface=interface):
                self.load(interface=interface)
                self.lua.execute("normal(); assert(calls==0 and subscriptions==0)")
