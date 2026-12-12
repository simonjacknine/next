import unittest

import unittest

import test_quest_targets as addon


class DaylightUITrackerTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp
    def test_title_slots_follow_quests_and_suspend_in_combat(self):
        self.lua.execute(r"""
            local interface=16001
            GetBuildInfo=function() return '', '', '', interface end
            RegisterStateDriver=function(button, state, condition)
                assert(state=='combat' and condition=='[combat] combat; peace')
                assert(button:GetAttribute('_onstate-combat'):find('self:Hide()',1,true))
            end
            quests[2].objectives={{type='monster',text='Junger Waldwolf getötet: 0/4',
                numFulfilled=0,numRequired=4,finished=false}}
            boot()
            local app=NS.app
            local tracker=assert(NS.DaylightUITracker)
            assert(not tracker.Available())
            local spec, adds, removes, redraws=nil,0,0,0
            local visible={}
            local view={
                AddQuestSlot=function(_, data) adds=adds+1; spec=data; return true end,
                RemoveQuestSlot=function() removes=removes+1; spec=nil; return true end,
                RefreshQuestSlots=function() redraws=redraws+1 end,
            }
            DaylightUI={API={major=1,minor=21,For=function() return view end,
                GetQuestRow=function(id) return visible[id] end}}
            assert(not tracker.Available())
            DaylightUI.API.minor=22
            interface=120107
            assert(not tracker.Available())
            interface=16001
            event('ADDON_LOADED','DaylightUI_Quests'); flush()
            assert(tracker.Available() and adds==1 and spec.width==16)
            local parent=CreateFrame('Frame',nil,UIParent)
            local row=CreateFrame('Frame',nil,parent)
            local slot=CreateFrame('Frame',nil,row)
            slot.GetParent=function() return row end
            slot:SetSize(16, 20)
            slot:SetScale(.8)
            slot.centerX,slot.centerY=420,240
            visible[1]=row
            assert(spec.show({questID=1}) and not spec.show({questID=999}))
            local function draw(id) spec.draw(slot,{questID=id}); flush() end
            draw(1)
            local button=assert(tracker.buttons[1])
            assert(button:IsShown() and button.entry.questID==1)
            assert(button.parent==UIParent and button.point[2]==UIParent)
            assert(button.point[4]==336 and button.point[5]==192 and button:GetWidth()==16*.8)
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button:GetAttribute('macrotext1'):find('Waldwolf',1,true))
            button.scripts.PostClick(button,'RightButton',false)
            assert(app.db.focusQuestID==1 and button.focusMark:IsShown())
            visible[1],visible[2]=nil,row
            spec.draw(slot,{questID=2})
            button.scripts.PreClick(button,'LeftButton',false)
            assert(not button:GetAttribute('macrotext1'), 'recycled row retained its old targeting')
            flush()
            assert(button.entry.questID==2 and not button.focusMark:IsShown())
            slot.centerX=440
            draw(2)
            assert(button.point[4]==352)
            slot:Hide()
            slot.scripts.OnHide(slot)
            assert(not button:IsShown() and not button:GetAttribute('macrotext1'))
            slot:Show()
            draw(2)
            assert(button:IsShown())
            button:Hide() -- model the secure state driver's combat transition
            combat=true
            event('PLAYER_REGEN_DISABLED')
            visible[2],visible[1]=nil,row
            draw(1)
            assert(not button:IsShown())
            combat=false
            event('PLAYER_REGEN_ENABLED'); flush()
            assert(button:IsShown() and button.entry.questID==1)
            NS.UI.Settings(app)
            local toggle=NS.UI.settings.daylightUIToggle
            assert(toggle:GetChecked())
            toggle.scripts.OnClick()
            assert(removes==1 and not spec and not button:IsShown())
            toggle.scripts.OnClick()
            assert(adds==2 and spec)
            draw(1)
            assert(tracker.buttons[1]==button and not tracker.buttons[2])
            app.db.hotkeysOnly=true
            app:Refresh(false)
            draw(1)
            assert(button:IsShown())
            app.db.daylightUITrackerButtons=false
            app:Refresh(false)
            assert(removes==2 and not button:IsShown())
        """)
