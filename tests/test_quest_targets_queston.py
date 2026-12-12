import os
from pathlib import Path
import unittest

import test_quest_targets as addon


class QuestonTrackerTests(unittest.TestCase):
    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        addon.QuestTargetsTests.database(self)
        self.lua.execute("""
            build=16001
            GetBuildInfo=function() return '', '', '', build end
            RegisterStateDriver=function(button, state, condition)
                assert(button.parent==UIParent and state=='combat' and condition=='[combat] combat; peace')
                assert(button:GetAttribute('_onstate-combat'):find('self:Hide()',1,true))
            end
            quests[2].ready=true
            records.Quest[2].finishedBy={{42}}
            records.Npc[42]={name='Försterin Mira'}
            tracker=NS.QuestonTracker
            function click(button, name)
                assert(button:IsShown() and button.parent==UIParent and button.point[2]==UIParent)
                button.scripts.PreClick(button,'LeftButton',false)
                assert(button:GetAttribute('macrotext1'):find(name,1,true))
            end
        """)

    def test_optional_api_and_slot_lifecycle(self):
        self.lua.execute("""
            boot()
            NS.UI.Settings(NS.app)
            local toggle=NS.UI.settings.questonToggle
            assert(not tracker.Available() and not toggle.enabled)
            local spec, count
            QuestonForever={API={version=0,
                RegisterRowDecorator=function(_,name,decorator)
                    assert(name=='QuestTargets' and not spec)
                    spec=decorator
                    count=(count or 0)+1
                    return true
                end,
                UnregisterRowDecorator=function(_,name) assert(name=='QuestTargets'); spec=nil end}}
            NS.app:Refresh(false)
            assert(not spec and not tracker.Available())
            QuestonForever.API.version=2
            build=11509
            NS.app:Refresh(false)
            assert(not spec)
            build=16001
            event('ADDON_LOADED','QuestonForever'); flush()
            NS.UI.Settings(NS.app)
            assert(count==1 and toggle.enabled and toggle:GetChecked())
            local slot=CreateFrame('Frame',nil,UIParent)
            slot:SetSize(16,16)
            spec.OnAttach(slot,1,{isComplete=false})
            assert(#tracker.buttons==0)
            spec.OnLayout(slot,1,true)
            local button=tracker.buttons[1]
            click(button,'Waldwolf')
            button.scripts.PostClick(button,'RightButton',false)
            assert(NS.app.db.focusQuestID==1 and button.focusMark:IsShown())
            slot.centerX,slot.centerY=450,200
            slot:SetScale(.8)
            button.scripts.PreClick(button,'LeftButton',false)
            assert(not button:GetAttribute('macrotext1'))
            spec.OnLayout(slot,1,true)
            assert(button.point[4]==360 and button.point[5]==160 and button:GetWidth()==12.8)
            spec.OnLayout(slot,1,false)
            assert(not button:IsShown() and not button.entry)
            spec.OnDetach(slot,1)
            spec.OnAttach(slot,2,{isComplete=true})
            spec.OnLayout(slot,1,true)
            assert(not button:IsShown())
            spec.OnLayout(slot,2,true)
            click(button,'Försterin Mira')
            button.scripts.PostClick(button,'RightButton',false)
            assert(NS.app.db.focusQuestID==2 and NS.UI.focusButton.entry.finisherNames['Försterin Mira'])
            slot:Hide(); slot.scripts.OnHide(slot)
            assert(not button:IsShown())
            slot:Show(); spec.OnLayout(slot,2,true)
            button:Hide() -- secure state driver on entering combat
            combat=true
            spec.OnDetach(slot,2)
            spec.OnAttach(slot,1,{isComplete=false})
            spec.OnLayout(slot,1,true)
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(not button:IsShown())
            spec.OnLayout(slot,1,true)
            click(button,'Waldwolf')
            spec.OnAttach(slot,1,{isFailed=true})
            assert(not button:IsShown())
            spec.OnAttach(slot,1,{isFailed=false})
            click(button,'Waldwolf')
            toggle.scripts.OnClick()
            assert(not spec and not button:IsShown() and not slot.protected)
            toggle.scripts.OnClick()
            assert(count==2)
            spec.OnAttach(slot,999,{})
            spec.OnLayout(slot,999,true)
            assert(not button:IsShown() and #tracker.buttons==1)
            NS.app.db.hotkeysOnly=true
            NS.app:Refresh(false)
            assert(spec)
            spec.OnAttach(slot,1,{})
            spec.OnLayout(slot,1,true)
            assert(button:IsShown())
            NS.app.db.questonTrackerButtons=false
            NS.app:Refresh(false)
            assert(not spec)
        """)

    @unittest.skipUnless(os.environ.get('QUESTON_FOREVER_DIR'), 'requires Queston Forever RowSlots.lua')
    def test_published_row_decorator_in_both_layouts(self):
        self.lua.execute("""
            QuestonForever={RegisterModule=function() end, RegisterEvent=function() return true end,
                SafeString=function(_,s) return s end, CallSafely=function(fn, handler, ...)
                    return pcall(fn, ...)
                end, Model={UsesZoneLayout=function() return zones end}}
            local methods=getmetatable(UIParent).__index
            methods.GetBottom=function(self) return self:GetTop()-self:GetHeight() end
            methods.IsProtected=function(self) return self.protected==true end
            rows={CreateFrame('Frame',nil,UIParent)}
            scroll=CreateFrame('Frame',nil,UIParent)
            scroll.top=600
            scroll:SetHeight(300)
            QuestonForever.Tracker={frame={scroll=scroll}}
        """)
        source = Path(os.environ['QUESTON_FOREVER_DIR'], 'RowSlots.lua').read_text(encoding='utf-8-sig')
        self.lua.execute('assert(loadstring(...))("QuestonForever", QuestonForever)', source)
        self.lua.execute("""
            boot()
            local q=QuestonForever
            local rs=q.RowSlots
            local function draw(id, complete)
                rs:BeginRender(rows)
                rs:Place(rows[1],{kind='quest',id=id,title=quests[id].title,isComplete=complete})
                rs:EndRender(rows)
                flush()
            end
            for _,zoneLayout in ipairs({false,true}) do
                zones=zoneLayout
                draw(1,false)
                local button=tracker.buttons[1]
                click(button,'Waldwolf')
                draw(2,true)
                click(button,'Försterin Mira')
                scroll.top=420
                rs:ScheduleLayout(); flush()
                assert(not button:IsShown())
                scroll.top=600
                rs:ScheduleLayout(); flush()
                click(button,'Försterin Mira')
                rs:BeginRender(rows); rs:EndRender(rows); flush()
                assert(not button:IsShown() and not rows[1].protected)
            end
            assert(q.API:IsRowDecoratorActive('QuestTargets') and rs.decorators[1].errors==0)
        """)
