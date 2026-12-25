import unittest

import test_quest_targets as addon
import test_quest_targets_master_macro as harness


class WoWProTests(unittest.TestCase):
    def load(self, interface=16001, locale="deDE", late=False):
        addon.QuestTargetsTests.setUp(self)
        harness.MasterMacroTests.mock_macros(self, interface)
        self.lua.execute("""
            local locale, late = ...
            GetLocale = function() return locale end
            local raw = {[391]='Old Murk-Eye', [576]='Watcher Ladimore', [10877]='Courier Hammerfall'}
            local translated = {[576]='Behüterin Ladimore', [10877]='Kurier Hammerfall'}
            local function name(id)
                return locale=='deDE' and translated[id] or raw[id]
            end
            LibQuestieDB = {
                flavor={name='Forever'}, RequireContract=function() return true end,
                l10n={currentLocale=locale}, Item={Get=function(id,field)
                    if id==3636 and field=='npcDrops' then return {391} end
                end},
                Quest={Get=function(id,field)
                    if id==104 and field=='objectives' then return {[3]={{3636}}} end
                    if id==229 and field=='finishedBy' then return {{576}} end
                    if id==1019 and field=='startedBy' then return {{10877}} end
                end},
                Npc={Get=function(id,field) if field=='name' then return name(id) end end,
                    GetRaw=function(id,field) if field=='name' then return raw[id] end end,
                    IdsByName=function(query)
                        for id in pairs(raw) do if name(id)==query then return {id} end end
                    end}
            }
            progress={completion={},skipped={}}
            WoWProDB={char={currentguide='Westfall'}}
            WoWProCharDB={Guide={Westfall=progress},skippedQIDs={}}
            guide={GuideLoaded=true,Guides={Westfall={guidetype='Leveling'}},
                rows={{index=1},{index=2}},sticky={true},action={'K','C','T','A','R'},
                QID={'1019','104','229','1019'},target={'Courier Hammerfall','Old Murk-Eye',
                    'Watcher Ladimore','Courier Hammerfall','Old Murk-Eye'},
                GetActiveStickyCount=function() return 1 end,
                QIDsInTable=function(_,qid,skips) return skips[tonumber(qid)] end}
            function guide.ActiveStepIndex()
                local row = guide.rows[guide:GetActiveStickyCount()+1]
                return row and row.index
            end
            if not late then WoWPro=guide end
            boot()
            master,app=NS.UI.master,NS.app
            function step(i)
                guide.rows[2].index = i
                master.scripts.PreClick(master,'LeftButton',false)
            end
            function normal()
                step(guide.rows[2].index)
                assert(master.entry.names.Waldwolf and #master.entry.nameList==1)
            end
        """, locale, late)

    def test_active_non_sticky_mob_and_friendly_npcs_in_both_locales(self):
        for locale in ("enUS", "deDE"):
            with self.subTest(locale=locale):
                self.load(locale=locale)
                self.lua.execute("""
                    local watcher = GetLocale()=='deDE' and 'Behüterin Ladimore' or 'Watcher Ladimore'
                    local courier = GetLocale()=='deDE' and 'Kurier Hammerfall' or 'Courier Hammerfall'
                    assert(master.entry.names['Old Murk-Eye'] and not master.entry.names[courier])
                    assert(not master.entry.finisherNames['Old Murk-Eye'])
                    assert(macroBody:find('Old Murk-Eye',1,true))
                    assert(select(2,macroBody:gsub('/tm ',''))==1)
                    app.db.targetFeedback={master=1}
                    step(3)
                    assert(master.entry.finisherNames[watcher] and not master.entry.names['Old Murk-Eye'])
                    assert(master:GetAttribute('macrotext1'):find(watcher,1,true))
                    guide.rows[2].index=4
                    SlashCmdList.QUESTTARGETSMASTER('prepare')
                    assert(macroBody:find(courier,1,true) and not macroBody:find(watcher,1,true))
                    assert(not macroBody:find('/tm ',1,true))
                    assert(not UnitExists('target') and guide.target[4]=='Courier Hammerfall')
                    step(5)
                    normal()
                    step(6)
                    normal()
                """)

    def test_guide_state_changes_and_incomplete_api_fail_closed(self):
        self.load()
        self.lua.execute("""
            assert(master.entry.names['Old Murk-Eye'])
            progress.completion[2]='done'
            normal()
            progress.completion[2], progress.skipped[2]=false,true
            normal()
            progress.skipped[2], WoWProCharDB.skippedQIDs[104]=nil,true
            normal()
            WoWProCharDB.skippedQIDs[104],guide.sticky[2]=nil,true
            normal()
            guide.sticky[2],guide.GuideLoaded=nil,false
            normal()
            guide.GuideLoaded=true
            WoWProDB.char.currentguide='Other'
            guide.Guides.Other={guidetype='Leveling'}
            WoWProCharDB.Guide.Other={completion={},skipped={}}
            normal()
            guide.target={[2]='Watcher Ladimore'}
            guide.QID[2],guide.action[2]='229','T'
            tick()
            assert(master.entry.names['Behüterin Ladimore'] and not master.entry.names['Old Murk-Eye'])
            guide.Guides.Other.guidetype='Dailies'
            normal()
            guide.Guides.Other.guidetype='Leveling'
            guide.ActiveStepIndex=function() error('unavailable') end
            normal()
            guide.ActiveStepIndex=nil
            normal()
        """)

    def test_adapter_failures_are_reported_without_repeating_calls_or_leaking_errors(self):
        for code in ('ActiveStepIndex', 'IsEnabled', 'Leveling.IsEnabled', 'QIDsInTable'):
            with self.subTest(operation=code):
                self.load()
                self.lua.execute("""
                    local code=...
                    local calls=0
                    local function broken()
                        calls=calls+1
                        error('PRIVATE player and guide data')
                    end
                    local function listed()
                        return table.concat(NS.TargetSources.MasterModules(app), ','):find('WoW-Pro',1,true)
                    end
                    guide.Leveling={IsEnabled=function() return true end}
                    guide.IsEnabled=function() return true end
                    local owner=code=='Leveling.IsEnabled' and guide.Leveling or guide
                    local key=code:match('[^.]+$')
                    local original=owner[key]
                    owner[key]=broken
                    normal()
                    assert(calls>0 and NS.WoWPro.Available())
                    local before=calls
                    local report=NS.Diagnostics.FeedbackSnapshot(app)
                    assert(report:find(';WoWPro=error;',1,true), 'failed guide reported active')
                    assert(report:find(';wowProError='..code..';',1,true))
                    assert(not listed() and not report:find('PRIVATE',1,true))
                    messages={}
                    NS.Diagnostics.Print(app)
                    local output=table.concat(messages,' ')
                    assert(output:find(code,1,true) and not output:find('PRIVATE',1,true))
                    assert(calls==before, 'diagnostics must not probe a failed adapter')
                    owner[key]=original
                    step(2)
                    local recovered=NS.Diagnostics.FeedbackSnapshot(app)
                    assert(recovered:find(';WoWPro=active;',1,true) and listed())
                    assert(not recovered:find('wowProError',1,true))
                    assert(master.entry.names['Old Murk-Eye'])
                """, code)

    def test_no_false_adapter_errors_for_disabled_guides_or_normal_fallback(self):
        self.load()
        self.lua.execute("""
            local function clean()
                assert(not NS.Diagnostics.FeedbackSnapshot(app):find('wowProError',1,true))
            end
            local index=guide.ActiveStepIndex
            guide.ActiveStepIndex=function() error('unavailable') end
            normal()
            assert(NS.Diagnostics.FeedbackSnapshot(app):find('wowProError=ActiveStepIndex',1,true))
            app.db.wowProIntegration=false
            clean()
            app.db.wowProIntegration=true
            app.db.masterAllModules=false
            clean()
            app.db.masterAllModules=true
            WoWPro=nil
            clean()
            WoWPro=guide
            guide.ActiveStepIndex=function() return nil end
            normal()
            clean()
            guide.ActiveStepIndex=index
            step(5)
            clean()
            guide.IsEnabled=function() return false end
            normal()
            clean()
            guide.IsEnabled=nil
            LibQuestieDB.Npc.Get=function() error('database unavailable') end
            step(2)
            clean()
        """)

    def test_unreadable_or_malformed_step_index_cannot_be_used_as_a_target(self):
        self.load()
        self.lua.execute("""
            local index=guide.ActiveStepIndex
            local forbidden={}
            issecretvalue=function(v) return v==forbidden end
            for _,bad in ipairs({forbidden, 1.5, '2', math.huge}) do
                guide.ActiveStepIndex=function() return bad end
                normal()
                assert(NS.WoWPro.AdapterProblem(app)=='ActiveStepIndex')
            end
            guide.ActiveStepIndex=index
            tick()
            assert(not NS.WoWPro.AdapterProblem(app) and master.entry.names['Old Murk-Eye'])
        """)

    def test_no_guide_commands_compound_names_or_unresolved_targets(self):
        self.load()
        self.lua.execute(r"""
            assert(master.entry.names['Old Murk-Eye'])
            for _,bad in ipairs({'/target Old Murk-Eye','Old Murk-Eye,wave','Old Murk-Eye\\n/run evil()',
                'Old Murk-Eye\n/tm 8','|cFFFFFFFFOld Murk-Eye|r','[harm] Old Murk-Eye',
                'Old Murk-Eye;foo','Not in database', '', true, {}}) do
                guide.target[2]=bad
                normal()
                SlashCmdList.QUESTTARGETSMASTER('prepare')
                assert(not macroBody:find('Old Murk-Eye',1,true) and not macroBody:find('/run',1,true))
            end
            guide.target[2]='Old Murk-Eye'
            LibQuestieDB.Npc.Get=function() error('not ready') end
            normal()
            LibQuestieDB=nil
            normal()
        """)

    def test_late_load_combat_opt_out_and_other_clients(self):
        self.load(late=True)
        self.lua.execute("""
            normal()
            WoWPro=guide
            event('ADDON_LOADED','WoWPro')
            flush()
            assert(master.entry.names['Old Murk-Eye'])
            local before, writes = macroBody, edits
            combat=true
            guide.rows[2].index=3
            tick()
            SlashCmdList.QUESTTARGETSMASTER('prepare')
            assert(before==macroBody and edits==writes)
            combat=false
            event('PLAYER_REGEN_ENABLED')
            flush()
            assert(master.entry.names['Behüterin Ladimore'] and not master.entry.names['Old Murk-Eye'])
            NS.UI.Settings(app)
            assert(NS.UI.settings.wowProToggle:GetChecked())
            NS.UI.settings.wowProToggle.scripts.OnClick()
            normal()
            app.db.wowProIntegration=true
            app.db.masterAllModules=false
            normal()
            app.db.masterAllModules=true
            WoWPro=nil
            normal()
        """)
        for interface in (120107, 11509, 20506, 50504):
            with self.subTest(interface=interface):
                self.load(interface=interface)
                self.lua.execute("normal(); assert(not NS.WoWPro.Available())")

    def test_disabled_module_and_provider_errors_do_not_keep_an_old_target(self):
        self.load()
        self.lua.execute("""
            assert(master.entry.names['Old Murk-Eye'])
            guide.Leveling={IsEnabled=function() return false end}
            normal()
            guide.Leveling.IsEnabled=function() return true end
            guide.QIDsInTable=function() error('guide unloaded') end
            normal()
            guide.QIDsInTable=function() return false end
            step(2)
            assert(master.entry.names['Old Murk-Eye'])
            guide.QID[2]=nil
            guide.target[2]='Behüterin Ladimore'
            guide.action[2]='T'
            step(2)
            assert(master.entry.finisherNames['Behüterin Ladimore'])
            guide.target[2]='Old Murk-Eye'
            guide.QID[2]='104'
            guide.action[2]='C'
            LibQuestieDB.Quest.Get=function() return {'bad layout'} end
            LibQuestieDB.Npc.IdsByName=nil
            normal()
        """)
