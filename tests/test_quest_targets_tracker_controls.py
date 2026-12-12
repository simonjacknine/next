import unittest

import test_quest_targets as addon


class TrackerControlsTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp
    database = addon.QuestTargetsTests.database

    def test_tracker_uses_lower_space_for_rows_without_resizing(self):
        self.lua.execute(r'''
            for id=3,9 do
                quests[id]={questID=id,title='Quest '..id,objectives=quests[1].objectives}
            end
            QuestTargetsDB={menuHeight=282, position={x=200,y=50}}
            boot()
            local ui, app=NS.UI, NS.app
            assert(ui.PAGE_SIZE==8 and ui.rows[8]:IsShown())
            assert(ui.scrollbar:IsShown() and ui.frame:GetHeight()==282)
            ui.search:SetText('no match')
            ui.search.scripts.OnTextChanged(ui.search)
            assert(ui.empty:IsShown() and not ui.scrollbar:IsShown())
            assert(ui.frame:GetHeight()==282 and ui.frame.point[5]==50)
        ''')

    def test_native_quest_focus_updates_target_tracker_and_focus_button(self):
        self.lua.execute(r'''
            local nativeQuestID=1
            C_SuperTrack={
                GetSuperTrackedQuestID=function() return nativeQuestID end,
                SetSuperTrackedQuestID=function() error('Next must only read native focus') end,
            }
            QuestTargetsDB={hidden=false}
            boot()
            local ui, app=NS.UI, NS.app
            assert(app.db.focusQuestID==1 and ui.focusButton.entry.questID==1)
            assert(ui.rows[1].focusMark:IsShown())
            nativeQuestID=2
            combat=true
            event('SUPER_TRACKING_CHANGED'); flush()
            assert(ui.focusButton.entry.questID==1)
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(app.db.focusQuestID==2 and ui.focusButton.entry.questID==2)
            nativeQuestID=0
            event('SUPER_TRACKING_CHANGED'); flush()
            assert(not app.db.focusQuestID and not ui.focusButton.entry)
            ui.ToggleFocus(app,ui.rows[1].entry)
            event('SUPER_TRACKING_CHANGED'); flush()
            assert(app.db.focusQuestID==1)
        ''')

    def test_focus_binding_follows_completion_with_or_without_queston(self):
        for mode in ('absent', 'disabled', 'enabled'):
            with self.subTest(queston=mode):
                self.setUp()
                self.database()
                self.lua.execute(r"""
                    local mode = ...
                    GetBuildInfo=function() return '', '', '', 16001 end
                    if mode~='absent' then
                        QuestonForever={API={version=1,
                            RegisterRowDecorator=function() return true end,
                            UnregisterRowDecorator=function() end}}
                    end
                    QuestTargetsDB={questonTrackerButtons=mode~='disabled'}
                    records.Quest[1].finishedBy={{42}}
                    records.Npc[42]={name='Försterin Mira'}
                    SetBindingClick('H','QuestTargetsFocused','LeftButton')
                    boot()
                    local app, ui=NS.app, NS.UI
                    assert(NS.QuestonTracker.Available()==(mode~='absent'))
                    assert(NS.QuestonTracker.Enabled(app)==(mode=='enabled'))
                    local row=ui.rows[1]
                    row.icon.mouseOver=true
                    row.scripts.PreClick(row,'RightButton',false)
                    row.scripts.PostClick(row,'RightButton',false)
                    local frame, mouse=GetBindingAction('H'):match('^CLICK (%S+):(%S+)$')
                    local button=_G[frame]
                    assert(button==ui.focusButton and button.entry.questID==1)
                    local before=button:GetAttribute('macrotext1')
                    assert(before:find('Waldwolf',1,true))

                    local resolve, reads=NS.Database.ResolveTurnIns, 0
                    NS.Database.ResolveTurnIns=function(quest)
                        reads=reads+1
                        return resolve(quest)
                    end
                    combat=true
                    event('PLAYER_REGEN_DISABLED')
                    quests[1].ready=true
                    quests[1].objectives[1].finished=true
                    event('QUEST_LOG_UPDATE'); flush()
                    assert(button:GetAttribute('macrotext1')==before and reads==0)
                    combat=false
                    event('PLAYER_REGEN_ENABLED')
                    assert(button.entry and button.entry.finisherNames['Försterin Mira'])
                    assert(ui.master.defaultEntry.nameList[1]~='Försterin Mira')
                    assert(ui.master.defaultEntry.finisherNames['Försterin Mira'])
                    plate('Försterin Mira','Wölfe im Wald','').friendly=true
                    button.scripts.PreClick(button,mouse,false)
                    assert(NS.Core.lastClick.unit=='nameplate1')
                    local macro=button:GetAttribute('macrotext1')
                    assert(macro:find('Försterin Mira',1,true) and not macro:find('Waldwolf',1,true))
                    button.scripts.PostClick(button,mouse,false)
                    assert(reads==1, 'Master and focus must reuse a single turn-in lookup')
                """, mode)

    def test_ready_focus_never_uses_another_or_stale_finisher(self):
        self.database()
        self.lua.execute(r"""
            local tracked=1
            C_SuperTrack={GetSuperTrackedQuestID=function() return tracked end}
            records.Quest[1].finishedBy={{42}}
            records.Quest[2].finishedBy={{43}}
            records.Npc[42]={name='Försterin Mira'}
            records.Npc[43]={name='Wachhauptmann Tor'}
            boot()
            local app, button=NS.app, NS.UI.focusButton
            local function check(expected, forbidden)
                button.scripts.PreClick(button,'LeftButton',false)
                local text=button:GetAttribute('macrotext1') or ''
                if expected then
                    assert(button.entry.questID==tracked and text:find(expected,1,true))
                    assert(not text:find(forbidden,1,true))
                else
                    assert(not button.entry and text=='')
                end
                button.scripts.PostClick(button,'LeftButton',false)
            end
            for _,quest in ipairs(quests) do
                quest.ready=true
                quest.objectives[1].finished=true
            end
            event('QUEST_LOG_UPDATE'); flush()
            check('Försterin Mira','Wachhauptmann Tor')
            tracked=2; event('SUPER_TRACKING_CHANGED'); flush()
            check('Wachhauptmann Tor','Försterin Mira')
            tracked=0; event('SUPER_TRACKING_CHANGED'); flush()
            check()
            tracked=1; event('SUPER_TRACKING_CHANGED'); flush()
            check('Försterin Mira','Wachhauptmann Tor')
            records.Quest[1].finishedBy=nil
            event('QUEST_LOG_UPDATE'); flush()
            assert(app.db.focusQuestID==1 and NS.UI.master.defaultEntry.names['Wachhauptmann Tor'])
            check()
            records.Quest[1].finishedBy={{42}}
            event('QUEST_LOG_UPDATE'); flush()
            check('Försterin Mira','Wachhauptmann Tor')
            table.remove(quests,1); event('QUEST_TURNED_IN',1); flush()
            assert(not app.db.focusQuestID)
            check()
            tracked=2; event('SUPER_TRACKING_CHANGED'); flush()
            check('Wachhauptmann Tor','Försterin Mira')
            quests={}; event('QUEST_REMOVED',2); flush()
            assert(not app.db.focusQuestID)
            check()
        """)

    def test_tracker_keybind_uses_the_native_binding_and_defers_in_combat(self):
        self.lua.execute(r'''
            QuestTargetsDB={hidden=true}
            QuestTargetsSettingsDB={preferences={language='enUS'}}; boot()
            local ui, app=NS.UI, NS.app
            ui.Settings(app)
            assert(BINDING_NAME_QUESTTARGETS_TOGGLE_TRACKER=='Show/Hide Target Tracker')
            local bind=ui.settings.targetTrackerHotkey
            bind.scripts.OnClick(bind)
            bind.scripts.OnKeyDown(bind,'J')
            assert(GetBindingKey('QUESTTARGETS_TOGGLE_TRACKER')=='J')
            assert(not ui.frame:IsShown())
            QuestTargets_ToggleTargetTracker()
            assert(ui.frame:IsShown())
            combat=true
            QuestTargets_ToggleTargetTracker()
            assert(ui.frame:IsShown())
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(not ui.frame:IsShown())
        ''')

    def test_transparent_toolbar_hides_with_eye_after_latest_hover(self):
        self.lua.execute("""
            table.insert(quests, 1, {title='Tanaris',isHeader=true})
            QuestTargetsDB={hidden=false, transparencyMode=true}
            boot()
            local ui, app=NS.UI, NS.app
            local pending = {}
            local after = C_Timer.After
            C_Timer.After=function(delay, callback)
                if delay==2 then pending[#pending+1]=callback
                else after(delay, callback) end
            end
            local function hover(over)
                local scale=ui.frame:GetEffectiveScale()
                ui.frame.top=700
                cursorX, cursorY = 180*scale, (over and 659 or 630)*scale
                ui.frame.scripts.OnUpdate(ui.frame)
            end
            assert(ui.trackerToolbar:GetAlpha()==0 and ui.transparencyButton:GetAlpha()==0)
            assert(ui.settingsButton:GetAlpha()==0)
            hover(true)
            assert(ui.trackerToolbar:GetAlpha()==1 and ui.filter:IsVisible())
            assert(ui.collapseZones:IsVisible() and ui.transparencyButton:GetAlpha()==1)
            assert(ui.settingsButton:GetAlpha()==1)
            hover(false)
            assert(#pending==1 and ui.trackerToolbar:GetAlpha()==1)
            hover(true)
            hover(false)
            assert(#pending==2)
            pending[1]()
            assert(ui.trackerToolbar:GetAlpha()==1 and ui.transparencyButton:GetAlpha()==1)
            pending[2]()
            assert(ui.trackerToolbar:GetAlpha()==0 and ui.transparencyButton:GetAlpha()==0)
            hover(true)
            hover(false)
            app.db.transparencyMode=false
            ui.UpdateTransparency(app)
            pending[3]()
            assert(ui.trackerToolbar:GetAlpha()==1 and ui.filter:IsVisible())
        """)

    def test_search_preserves_collapsed_groups_targets_and_watch_filter(self):
        self.lua.execute("""
            C_XMLUtil={GetTemplateInfo=function() return {} end}
            C_Texture={GetAtlasInfo=function() return {} end}
            table.insert(quests, 1, {title='Tanaris',isHeader=true})
            QuestTargetsDB={collapsedQuestZones={Tanaris=true}}
            boot()
            local ui, app = NS.UI, NS.app
            assert(ui.search.template=='SearchBoxTemplate')
            assert(ui.filter:GetNormalTexture():GetAtlas()=='ui-questtrackerbutton-filter')
            assert(ui.nearbyFilter:GetNormalTexture():GetAtlas()=='ui-hud-minimap-tracking-up')
            assert(ui.nearbyFilter:GetPushedTexture():GetAtlas()=='ui-hud-minimap-tracking-down')
            assert(not ui.help and not ui.database and not ui.feedbackButton)
            local function typeQuery(value)
                ui.search:SetText(value)
                ui.search.scripts.OnTextChanged(ui.search)
            end
            typeQuery(' FElle ')
            assert(#app.questListRows==2 and ui.rows[2].entry.questID==2)
            assert(app.db.collapsedQuestZones.Tanaris and #app.entries==2 and #app.allEntries==2)
            assert(ui.collapseZones:GetNormalTexture():GetAtlas()=='ui-questtrackerbutton-collapse-all-c60')
            ui.collapseZones.scripts.OnClick()
            assert(#app.questListRows==1)
            assert(ui.collapseZones:GetNormalTexture():GetAtlas()=='ui-questtrackerbutton-expand-all-c60')
            assert(ui.collapseZones:GetPushedTexture():GetAtlas()=='ui-questtrackerbutton-expand-all-pressed-c60')
            assert(ui.collapseZones.tooltipKey=='expandQuestZones')
            ui.collapseZones.scripts.OnClick()
            assert(ui.rows[2].entry.questID==2 and app.db.collapsedQuestZones.Tanaris)
            ui.filter.scripts.OnClick(); flush()
            assert(#app.questListRows==0 and ui.empty.text==NS.L('questSearchEmpty'))
            assert(ui.filter.tooltipKey=='tracked')
            typeQuery('')
            assert(app.db.collapsedQuestZones.Tanaris and #app.questListRows==1)
            assert(ui.zoneHeaders[1].zoneKey=='Tanaris')
        """)

    def test_minimal_scrollbar_tracks_wheel_drag_and_search_reset(self):
        self.lua.execute("""
            C_XMLUtil={GetTemplateInfo=function() return {} end}
            for id=3,20 do
                quests[id]={questID=id,title='Quest '..id,objectives=quests[1].objectives}
            end
            boot()
            local ui, app=NS.UI, NS.app
            local bar=ui.scrollbar
            assert(bar.template=='MinimalScrollBar' and bar:IsShown() and bar.extent<1)
            ui.ScrollQuests(app, 1)
            assert(app.scrollOffset==1 and bar.percentage>0)
            bar.scrollCallback(1)
            assert(app.scrollOffset==app.questScrollRange and app.scrollOffset>1)
            ui.search:SetText('Wölfe')
            ui.search.scripts.OnTextChanged(ui.search)
            assert(app.scrollOffset==0 and bar.percentage==0 and not bar:IsShown())
            assert(ui.rows[1].entry.questID==1)
        """)

    def test_quest_without_targets_shows_red_warning(self):
        self.lua.execute("""
            QuestTargetsDB={language='deDE'}
            boot()
            local ui=NS.UI
            assert(ui.rows[1].entry.name and not ui.rows[2].entry.name)
            ui.Tooltip(ui.rows[2])
            local warning=NS.L('questNoTarget')
            local found
            for index, line in ipairs(GameTooltip.lines) do
                if line==warning then found=GameTooltip.lineColors[index] end
            end
            assert(found and found[1]==1 and found[2]==0.2 and found[3]==0.2)
            ui.Tooltip(ui.rows[1])
            for _, line in ipairs(GameTooltip.lines) do assert(line~=warning) end
        """)

    def test_out_of_zone_targets_are_displayed_without_changing_macros(self):
        self.database()
        self.lua.execute("""
            quests[1]={questID=7721,title='Fuel for the Zapping', watched=true,
                objectives={{type='item',text='0/10 Water Elemental Core',numFulfilled=0,numRequired=10}}}
            quests[2]=nil
            records.Quest[7721]={name='Fuel for the Zapping',objectives={[3]={{18958}}}}
            records.Item[18958]={name='Water Elemental Core',npcDrops={}}
            records.Npc[5461]={name='Sea Elemental',spawns={[357]={{20,40}}}}
            records.Npc[5462]={name='Sea Spray',spawns={[357]={{20,42}}}}
            local zone='Tanaris'
            GetRealZoneText=function() return zone end
            C_Map={GetAreaInfo=function(id) return ({[357]='Feralas',[440]='Tanaris'})[id] end}
            boot()
            local ui, app = NS.UI, NS.app
            local row, master = ui.rows[1], ui.master
            assert(not row:GetAttribute('macrotext1') and not master:GetAttribute('macrotext1'))

            records.Item[18958].npcDrops={5462,5461,5462}
            app:Refresh()
            assert(row.detail:GetText()=='0/10')
            assert(not row:GetAttribute('macrotext1') and not master:GetAttribute('macrotext1'))
            row.scripts.PreClick(row, 'LeftButton', false)
            master.scripts.PreClick(master, 'LeftButton', false)
            assert(not row:GetAttribute('macrotext1') and not master:GetAttribute('macrotext1'))
            local function tooltip()
                ui.Tooltip(row)
                return table.concat(GameTooltip.lines,'|')
            end
            local text = tooltip()
            assert(text:find(NS.L('questOutsideZoneTargets') .. '|Sea Elemental|Sea Spray',1,true))
            assert(not text:find(NS.L('questNoTarget'),1,true))
            local function search(value)
                ui.search:SetText(value)
                ui.search.scripts.OnTextChanged(ui.search)
            end
            search('  eLeMeNtAl  ')
            assert(#app.questListRows==1 and row.entry.questID==7721)
            assert(not row:GetAttribute('macrotext1') and not master:GetAttribute('macrotext1'))
            app:Refresh(false)
            assert(tooltip()==text)

            zone='Feralas'; event('ZONE_CHANGED_NEW_AREA'); flush()
            assert(row.detail:GetText()=='0/10')
            assert(row:GetAttribute('macrotext1'):find('Sea Spray',1,true))
            assert(not tooltip():find(NS.L('questOutsideZoneTargets'),1,true))
            search('sPrAy')
            assert(#app.questListRows==1 and row.entry.questID==7721)
            search('no match')
            assert(#app.questListRows==0)
            search('')

            records.Npc[5463]={name='Remote Elemental',spawns={[440]={{40,50}}}}
            local localQuestMacro, localMasterMacro = row:GetAttribute('macrotext1'), master:GetAttribute('macrotext1')
            records.Item[18958].npcDrops={5461,5462,5463}
            app:Refresh()
            assert(row.detail:GetText()=='0/10')
            assert(tooltip():find(NS.L('questOutsideZoneTargets') .. '|Remote Elemental',1,true))
            assert(row:GetAttribute('macrotext1')==localQuestMacro and master:GetAttribute('macrotext1')==localMasterMacro)
        """)

    def test_forever_hover_callback_counts_follow_visibility_and_shift(self):
        self.lua.execute("""
            GetBuildInfo=function() return '', '', '', 16001 end
            QuestTargetsDB={hidden=false,transparencyMode=false}
            boot()
            local ui,app=NS.UI,NS.app
            local hover,lock,window=ui.barLockHover,ui.barLock,ui.frame
            -- Dispatch visibility scripts as WoW does (the frame mock only sets shown).
            local function dispatchVisibility(frame)
                local set=frame.SetShown
                function frame:SetShown(value)
                    local changed=self:IsShown()~=value
                    set(self,value)
                    local handler=self:GetScript(value and 'OnShow' or 'OnHide')
                    if changed and handler then handler(self) end
                end
            end
            dispatchVisibility(hover)
            dispatchVisibility(window)
            local function countUpdates(frame)
                local count=0
                for i=1,600 do
                    local handler=frame:GetScript('OnUpdate')
                    if handler and frame:IsVisible() then handler(frame,1/60); count=count+1 end
                end
                return count
            end
            assert(countUpdates(hover)==0 and countUpdates(window)==0)
            hover.mouseOver=true
            shiftDown=true; event('MODIFIER_STATE_CHANGED','RSHIFT',1)
            assert(lock:IsShown() and countUpdates(hover)==600)
            event('MODIFIER_STATE_CHANGED','LSHIFT',1)
            event('MODIFIER_STATE_CHANGED','RSHIFT',0)
            assert(hover:GetScript('OnUpdate') and lock:IsShown())
            hover.mouseOver=false; lock.mouseOver=true
            assert(countUpdates(hover)==600 and lock:IsShown())
            combat=true; event('PLAYER_REGEN_DISABLED')
            assert(not lock:IsShown() and not hover:GetScript('OnUpdate'))
            combat=false; event('PLAYER_REGEN_ENABLED')
            hover.mouseOver=true; lock.mouseOver=false
            assert(countUpdates(hover)==600 and lock:IsShown())
            ui.master.scripts.OnDragStart(ui.master)
            assert(not hover:GetScript('OnUpdate') and not lock:IsShown())
            ui.master.scripts.OnDragStop(ui.master)
            assert(hover:GetScript('OnUpdate') and lock:IsShown())
            app.db.hotkeysOnly=true; ui.LayoutTargetButtons(app)
            assert(not hover:GetScript('OnUpdate') and not lock:IsShown())
            app.db.hotkeysOnly=false; ui.LayoutTargetButtons(app)
            assert(hover:GetScript('OnUpdate') and lock:IsShown())
            shiftDown=false; event('MODIFIER_STATE_CHANGED','LSHIFT',0)
            assert(not lock:IsShown() and countUpdates(hover)==0)

            ui.transparencyButton.scripts.OnClick()
            assert(countUpdates(window)==600)
            local staleHide
            local after=C_Timer.After
            C_Timer.After=function(delay, callback)
                if delay==2 then staleHide=callback else after(delay,callback) end
            end
            window.top=700
            local scale=window:GetEffectiveScale()
            cursorX,cursorY=180*scale,680*scale
            window:GetScript('OnUpdate')(window)
            cursorY=600*scale
            window:GetScript('OnUpdate')(window)
            assert(staleHide and ui.transparencyControlsShown)
            app:Toggle()
            assert(not window:GetScript('OnUpdate') and countUpdates(window)==0)
            app:Toggle()
            cursorY=680*scale
            window:GetScript('OnUpdate')(window)
            cursorY=600*scale
            staleHide()
            assert(ui.transparencyControlsShown and countUpdates(window)==600)
            ui.transparencyButton.scripts.OnClick()
            assert(countUpdates(window)==0)
        """)
