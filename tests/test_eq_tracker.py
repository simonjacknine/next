import unittest

import test_quest_targets as addon
import test_quest_targets_master_macro as harness


class EQTrackerTests(unittest.TestCase):
    def load(self, interface=16001):
        addon.QuestTargetsTests.setUp(self)
        harness.MasterMacroTests.mock_macros(self, interface)
        self.lua.execute("""
            api = { registrations = 0 }
            function api:AddMenuItem(spec)
                self.registrations = self.registrations + 1
                self.spec = spec
                return true
            end
            function api:UsesBlizzardTracker() return self.fallback == true end
            eq = { GetModule = function(_, name) if name == 'API' then return api end end }
            function C_QuestLog.GetLogIndexForQuestID(id)
                for i, q in ipairs(quests) do if q.questID == id then return i end end
            end
            quests[2].objectives = {{type='monster',text='Bär getötet: 0/1',numFulfilled=0,numRequired=1}}
        """)

    def test_explicit_focus_switch_and_removal_leave_master_alone(self):
        for interface in (16001, 120107, 11509, 20506):
            with self.subTest(interface=interface):
                self.load(interface)
                self.lua.execute("""
                    EQObjectiveTracker = eq
                    boot()
                    local app = NS.app
                    app:Refresh()
                    tick()
                    assert(api.registrations == 1)
                    local s = api.spec
                    assert(s.providerID == 'quests' and s.label:find('Next!', 1, true))
                    assert(s.shouldShow('quests',1) and s.shouldShow('quests',2))
                    assert(not s.shouldShow('achievements',1) and not s.shouldShow('quests',99))
                    assert(not s.shouldShow('quests','1') and not s.shouldShow('quests',0/0))
                    local before = macroBody
                    local function focus(id, expected, target)
                        s.onClick('quests',id)
                        assert(app.db.focusQuestID == expected)
                        local text = NS.UI.focusButton:GetAttribute('macrotext1')
                        assert(target and text:find(target,1,true) or text == '' and not target)
                        assert(macroBody == before and not UnitExists('target'))
                    end
                    focus(1,1,'Waldwolf')
                    focus(2,2,'Bär')
                    focus(2,nil)
                    focus(1,1,'Waldwolf')
                    quests[2] = nil
                    focus(2,1,'Waldwolf')
                    quests[1] = nil
                    app:Refresh()
                    assert(not app.db.focusQuestID and NS.UI.focusButton:GetAttribute('macrotext1') == '')
                    assert(not s.shouldShow('quests',1))
                """)

    def test_late_load_fallback_combat_and_invalid_callbacks(self):
        self.load()
        self.lua.execute("""
            boot()
            EQObjectiveTracker = {GetModule=function() error('unavailable') end}
            event('ADDON_LOADED','EQObjectiveTracker')
            flush()
            EQObjectiveTracker = eq
            event('ADDON_LOADED','EQObjectiveTracker')
            flush()
            assert(api.registrations == 1)
            local s = api.spec
            api.fallback = true
            assert(not s.shouldShow('quests',1))
            s.onClick('quests',1)
            assert(not NS.app.db.focusQuestID)
            api.fallback, combat = false, true
            assert(not s.shouldShow('quests',1))
            s.onClick('quests',1)
            combat = false
            s.onClick('achievements',1)
            s.onClick('quests',999)
            assert(not NS.app.db.focusQuestID)
            event('PLAYER_REGEN_ENABLED')
            event('ADDON_LOADED','EQObjectiveTracker')
            flush()
            assert(api.registrations == 1 and s.shouldShow('quests',1))
        """)

    def test_classic_log_removal_before_refresh_and_native_focus_deduplication(self):
        for legacy in (False, True):
            with self.subTest(legacy=legacy):
                self.load(11509)
                self.lua.execute("""
                    C_QuestLog.GetLogIndexForQuestID = nil
                    if ... then
                        GetNumQuestLogEntries=C_QuestLog.GetNumQuestLogEntries
                        GetQuestLogTitle=function(i)
                            local q=quests[i]
                            return q.title,1,1,false,nil,nil,nil,q.questID
                        end
                        C_QuestLog.GetNumQuestLogEntries,C_QuestLog.GetInfo=nil,nil
                    end
                    EQObjectiveTracker=eq
                    C_SuperTrack={GetSuperTrackedQuestID=function() return 2 end}
                    boot()
                    local s, app=api.spec, NS.app
                    assert(app.db.focusQuestID==2)
                    s.onClick('quests',1)
                    assert(app.db.focusQuestID==1 and NS.UI.rows[1].focusMark:IsShown())
                    app:Refresh()
                    assert(app.db.focusQuestID==1)
                    quests[2]=nil
                    s.onClick('quests',2)
                    assert(app.db.focusQuestID==1 and not s.shouldShow('quests',2))
                    s.onClick('quests',1)
                    assert(not app.db.focusQuestID and not NS.UI.rows[1].focusMark:IsShown())
                """, legacy)

    def test_blizzard_fallback_registration_retry_and_turn_in_targets(self):
        self.load()
        self.lua.execute("""
            EQObjectiveTracker=eq
            api.fallback=true
            boot()
            assert(api.registrations==0)
            api.fallback=false
            local add=api.AddMenuItem
            api.AddMenuItem=function() return false end
            NS.app:Refresh()
            assert(not NS.EQTracker.active)
            api.AddMenuItem=add
            quests[1].ready=true
            NS.Database.ResolveTurnIns=function(q)
                return q.id==1 and {Grayson=true} or {}
            end
            NS.app:Refresh()
            local spec=api.spec
            assert(api.registrations==1 and spec.shouldShow('quests',1))
            spec.onClick('quests',1)
            assert(NS.UI.focusButton:GetAttribute('macrotext1'):find('Grayson',1,true))
            GetLocale=function() return 'enUS' end
            NS.app:Refresh()
            assert(api.registrations==2 and api.spec.id==spec.id and api.spec.label~=spec.label)
            event('QUEST_REMOVED',1)
            assert(not api.spec.shouldShow('quests',1))
        """)
