"""The OneMoreQuest public trackerButtons integration."""
import unittest

import test_quest_targets as addon


class OneMoreQuestTrackerTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp
    database = addon.QuestTargetsTests.database

    def test_missing_tracker_capability_leaves_integration_disabled(self):
        self.lua.execute("""
            function GetBuildInfo() return '1.60.1','','',16001 end
            function RegisterStateDriver() end
            OneMoreQuestAPI={GetInterface=function()
                return {GetKinds=function() return {'tracker'} end, NotifyChanged=function() end,
                    RegisterIntegration=function() error('unsupported integration') end}
            end}
            boot()
            NS.UI.Settings(NS.app)
            assert(not NS.UI.settings.oneMoreQuestToggle.enabled)
            assert(#NS.OneMoreQuestTracker.buttons==0)
        """)

    def test_ready_api_renders_reuses_and_removes_independent_buttons(self):
        self.database()
        self.lua.execute("""
            function GetBuildInfo() return '1.60.1','','',16001 end
            function RegisterStateDriver(button, state, condition)
                assert(not combat and state=='combat' and condition=='[combat] combat; peace')
                button.driver=condition
            end
            local registrations, redraws, provider = 0, 0
            local api={
                GetKinds=function() return {'tracker','trackerButtons'} end,
                RegisterIntegration=function(info)
                    assert(info.id=='QuestTargets' and info.label=='Next!')
                    registrations=registrations+1
                    provider=info.providers.trackerButtons
                    return true
                end,
                NotifyChanged=function() redraws=redraws+1 end,
            }
            boot()
            OneMoreQuestAPI={GetInterface=function(version, caller)
                assert(version==1 and caller=='QuestTargets')
                return api
            end}
            event('ADDON_LOADED','OneMoreQuest'); flush()
            assert(registrations==1 and provider.width==16)
            NS.UI.Settings(NS.app)
            local toggle=NS.UI.settings.oneMoreQuestToggle
            assert(toggle.enabled and toggle:GetChecked())
            assert(not provider.wants({kind='line',questId=1}))
            assert(not provider.wants({kind='quest',questId=999}))
            assert(provider.wants({kind='quest',questId=1}))
            local width, height=16, 22
            local frame=CreateFrame('Frame',nil,UIParent)
            frame.left=125
            frame.top=210
            frame.GetTop=function(self) return self.top end
            frame:SetScale(0.85)
            frame:SetFrameStrata('HIGH')
            local function place(questID)
                provider.place({{kind='quest',questId=questID,frame=frame,x=frame.left,y=frame.top,
                    width=width,height=height,scale=frame:GetEffectiveScale()}})
            end
            place(1)
            local button=NS.OneMoreQuestTracker.buttons[1]
            assert(button:IsShown() and button.parent==UIParent and not frame.protected)
            assert(button.point[1]=='TOPLEFT' and button.point[2]==UIParent)
            assert(button.point[4]==125 and button.point[5]==207 and button:GetScale()==0.85)
            assert(button:GetFrameStrata()=='HIGH' and button.driver)
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button:GetAttribute('macrotext1'):find('Waldwolf',1,true))
            button.scripts.PostClick(button,'RightButton',false)
            assert(NS.app.db.focusQuestID==1 and button.focusMark:IsShown())
            local prepare=NS.Core.PrepareQuestRowClick
            local clicked
            NS.Core.PrepareQuestRowClick=function(self, app, feedback)
                assert(feedback=='questList')
                clicked=self.entry.questID
                prepare(self,app,feedback)
            end
            assert(provider.wants({kind='quest',questId=2}))
            button.scripts.PreClick(button,'LeftButton',false)
            assert(not button:GetAttribute('macrotext1') and not clicked)
            place(2)
            button.scripts.PreClick(button,'LeftButton',false)
            assert(clicked==2 and not button.focusMark:IsShown())
            frame.top=190
            button.scripts.PreClick(button,'LeftButton',false)
            assert(not button:GetAttribute('macrotext1'))
            place(2)
            assert(button.point[5]==187 and #NS.OneMoreQuestTracker.buttons==1)
            combat=true
            button.shown=false -- the secure state driver hides it
            event('PLAYER_REGEN_DISABLED')
            place(1)
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(not button:IsShown() and not button:GetAttribute('macrotext1'))
            place(1)
            assert(button:IsShown() and button.entry.questID==1)
            provider.place({})
            assert(not button:IsShown() and not button.entry and not button:GetAttribute('macrotext1'))

            place(1)
            toggle.scripts.OnClick()
            assert(redraws>=2 and not button:IsShown() and not provider.wants({kind='quest',questId=1}))
            place(1)
            assert(not button:IsShown())
            toggle.scripts.OnClick()
            place(1)
            assert(button:IsShown() and registrations==1)
            NS.app.db.hotkeysOnly=true
            NS.app:Refresh()
            place(1)
            assert(button:IsShown())
            NS.app.db.oneMoreQuestTrackerButtons=false
            NS.app:Refresh()
            assert(not button:IsShown())
        """)
