"""Login ordering for the quest UI, polling, and the first tutorial invitation."""
import unittest

import test_quest_targets as addon


class StartupRefreshTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_prelogin_events_wait_for_login_and_late_providers_still_refresh(self):
        self.lua.execute("""
            local app=NS.app
            QuestTargetsDB={masterHidden=false}
            local calls={}
            local function count(object,key)
                local original=object[key]
                calls[key]=0
                object[key]=function(...)
                    calls[key]=calls[key]+1
                    return original(...)
                end
            end
            count(NS.Core,'ReadQuests')
            count(NS.Scanner,'Scan')
            count(NS.Scanner,'Prune')
            count(NS.QuestieTracker,'Sync')
            count(NS.Database,'RefreshZone')
            count(C_Timer,'NewTicker')
            event('ADDON_LOADED','QuestTargets')
            app.zoneDirty=false
            event('ADDON_LOADED','QuestieDB')
            event('QUEST_LOG_UPDATE')
            event('ZONE_CHANGED_NEW_AREA')
            event('PLAYER_TARGET_CHANGED')
            event('PLAYER_REGEN_ENABLED')
            app:Refresh(); app:Schedule(true); app:Scan(); app:Poll()
            flush(); tick(); flush()
            assert(app.db and app.zoneDirty and not app.scheduled)
            assert(not NS.UI.frame and not NS.UI.master)
            for key,n in pairs(calls) do assert(n==0,key) end

            event('PLAYER_LOGIN'); flush()
            assert(app.ticker and calls.NewTicker==1)
            assert(NS.UI.master:GetAlpha()==1 and not app.tutorialBarHidden)
            assert(calls.ReadQuests>0 and calls.Scan>0 and calls.Prune>0 and calls.Sync>0)
            assert(calls.RefreshZone>0 and not app.zoneDirty)
            assert(not NS.MasterMacro.DataReady(app))
            local scans=calls.Scan
            tick()
            assert(calls.Scan>scans)
            local syncs=calls.Sync
            event('ADDON_LOADED','ItemTree'); flush()
            assert(calls.Sync>syncs and calls.NewTicker==1)
            event('QUEST_LOG_UPDATE'); event('PLAYER_LOGOUT')
            local reads=calls.ReadQuests
            scans=calls.Scan
            flush(); tick()
            assert(calls.ReadQuests==reads and calls.Scan==scans)
        """)

    def test_first_render_before_the_invitation_and_recovery(self):
        for popup in ('decline', 'no_frame', 'unavailable'):
            with self.subTest(popup=popup):
                self.setUp()
                self.lua.globals().popup = popup
                self.lua.execute("""
                    prepareBindingPopups()
                    if popup=='no_frame' then StaticPopup_Show=function() return nil end end
                    if popup=='unavailable' then StaticPopup_Show=nil end
                    local invite
                    local awaitingChoice=true
                    local render=NS.UI.RenderMaster
                    NS.UI.RenderMaster=function(app)
                        render(app)
                        if awaitingChoice then
                            assert(NS.UI.master:GetAlpha()==0 and NS.UI.master.barWidth==0)
                        end
                    end
                    local after=C_Timer.After
                    C_Timer.After=function(delay, callback)
                        if delay==0.35 then invite=callback else after(delay,callback) end
                    end
                    event('ADDON_LOADED','QuestTargets')
                    event('QUEST_LOG_UPDATE'); flush()
                    event('PLAYER_LOGIN'); flush(); tick()
                    local app,master=NS.app,NS.UI.master
                    assert(invite and master and app.tutorialBarHidden)
                    assert(master:GetAlpha()==0 and master.barWidth==0)
                    awaitingChoice=popup=='decline'
                    invite()
                    if popup=='decline' then
                        assert(bindingPopup.which=='NEXT_INTRO_INVITATION' and master:GetAlpha()==0)
                        awaitingChoice=false
                        StaticPopup_Hide(bindingPopup.which)
                    end
                    assert(not app.tutorialBarHidden and master:GetAlpha()==1 and master.barWidth>0)
                """)

    def test_login_during_lockdown_waits_for_regen(self):
        self.lua.execute("""
            prepareBindingPopups()
            event('ADDON_LOADED','QuestTargets')
            event('VARIABLES_LOADED')
            event('PLAYER_ENTERING_WORLD')
            combat=true
            event('PLAYER_LOGIN'); flush(); tick()
            assert(NS.app.ticker and NS.app.dirty and not NS.UI.frame)
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(NS.app.entries[1] and NS.MasterMacro.DataReady(NS.app))
            assert(NS.UI.master:GetAlpha()==0 and bindingPopup.which=='NEXT_INTRO_INVITATION')
            StaticPopup_Hide(bindingPopup.which)
            assert(NS.UI.master:GetAlpha()==1)
        """)
