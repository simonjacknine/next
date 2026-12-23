"""Optional Questie tracker buttons use the same quest-specific secure action."""
import unittest
import test_quest_targets as addon


class QuestieTrackerTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    scroll_tracker = """
        quests[2].watched=true
        plate('Fellwolf','Warme Felle','Wolfsfell: 1/4')
        boot(); flush()
        local tracker=NS.QuestieTracker
        local view=CreateFrame('ScrollFrame',nil,UIParent)
        local child=CreateFrame('Frame',nil,view)
        view:SetScrollChild(child)
        view:SetSize(250,100); view.top=400
        child:SetSize(250,800)
        function view:GetScrollChild() return self.scrollChild end
        function view:GetBottom() return self.top-self.height end
        function child:GetParent() return self.parent end
        local lines={}
        for i=1,2 do
            local line=CreateFrame('Button',nil,child)
            function line:GetParent() return self.parent end
            line.mode='quest'; line.Quest={Id=i}
            line.expandQuest=CreateFrame('Button',nil,line)
            line.expandQuest:SetSize(16,16)
            line.expandQuest.left=120
            line.expandQuest.centerY=390-(i-1)*100
            lines[i]=line
        end
        local reads=0
        local pool={GetHighestIndex=function() reads=reads+1; return 2 end,
                    GetLine=function(i) return lines[i] end}
        Questie={db={profile={trackerEnabled=true}}}
        QuestieLoader={ImportModule=function() return pool end}
    """

    drag_tracker = scroll_tracker + """
        local base=CreateFrame('Frame','Questie_BaseFrame',UIParent)
        base:SetSize(250,140); base.top=420
        base.GetBottom=view.GetBottom
        view:SetParent(base)
        local held=true
        function IsMouseButtonDown() return held end
        local function step()
            for _,frame in ipairs(frames) do
                local update=frame:GetScript('OnUpdate')
                if update and frame:IsVisible() then update(frame,1/60) end
            end
        end
    """

    def test_sizer_clips_at_outer_frame_before_questie_resizes_the_scroll_frame(self):
        self.lua.execute(self.drag_tracker + """
            NS.app.db.focusQuestID=2
            NS.app.db.showTooltips=true
            lines[2].expandQuest.centerY=330
            tracker.Sync(NS.app)
            local a,b=unpack(tracker.buttons)
            b.mouseOver=true
            b.scripts.OnEnter(b)
            assert(a:IsShown() and b:IsShown() and b.focusMark:IsShown() and GameTooltip:IsOwned(b))
            base.isSizing=true
            base:StartSizing('BOTTOMRIGHT')
            -- The bottom edge moves to 340. Questie's scroll frame still ends at 300.
            base:SetHeight(80); step()
            assert(a:IsShown() and not b:IsShown(), 'button below the moving edge')
            assert(not b.entry and not b:GetAttribute('macrotext1'))
            assert(not b.focusMark:IsShown() and not GameTooltip:IsOwned(b))
            -- Questie stops and restarts the native resize every 120 ms.
            base:StopMovingOrSizing(); base:StartSizing('BOTTOMRIGHT')
            base:SetHeight(98); step()
            assert(b:IsShown() and b.questID==2 and b.focusMark:IsShown())
            base:SetHeight(97); step()
            assert(not b:IsShown(), 'partially clipped button')
            base:SetHeight(160); step()
            lines[2].expandQuest.centerY=290
            view.scripts.OnVerticalScroll(view,0)
            assert(not b:IsShown(), 'outer frame cannot extend the visible list')
        """)

    def test_scaled_outer_top_and_bottom_also_guard_clicks_between_layouts(self):
        self.lua.execute(self.drag_tracker + """
            UIParent:SetScale(0.8); base:SetScale(0.5)
            -- Outer edges in row units are 380 and 310.
            base.top=760; base:SetHeight(140)
            lines[2].expandQuest.centerY=318
            tracker.Sync(NS.app)
            local b=tracker.buttons[1]
            assert(b.questID==2 and not tracker.buttons[2], 'clipped at upper edge')
            base:SetHeight(138)
            b.scripts.PreClick(b,'RightButton',false)
            b.scripts.PostClick(b,'RightButton',false)
            assert(not b:IsShown() and not b:GetAttribute('macrotext1') and not NS.app.db.focusQuestID)
            base:SetHeight(140); tracker.Sync(NS.app)
            assert(b:IsShown() and b.questID==2)
            base.GetBottom=function() return nil end
            tracker.Sync(NS.app)
            assert(not b:IsShown() and not b.entry)
        """)

    def test_move_follows_each_frame_then_checks_release_and_detaches(self):
        self.lua.execute(self.drag_tracker + """
            local built,make=0,NS.Core.EntryMacro
            NS.Core.EntryMacro=function(...) built=built+1; return make(...) end
            tracker.Sync(NS.app); tracker.Sync(NS.app)
            local button=tracker.buttons[1]
            local oldX=button.point[4]
            local n,prior=built,reads
            step()
            assert(reads==prior)
            base.isMoving=true
            base:StartMoving()
            local function move(dx,dy)
                base.top=420+dy; view.top=400+dy
                lines[1].expandQuest.centerY=390+dy
                lines[1].expandQuest.left=120+dx
                lines[2].expandQuest.centerY=290+dy
            end
            for _,d in ipairs({10,-12,7.5}) do
                move(d,-d); step()
                assert(button.point[4]==oldX+d and button.point[5]==390-d, 'stale drag position')
            end
            move(20,-15); base.isMoving=false; held=false
            base:StopMovingOrSizing()
            assert(button.point[5]==375, 'stale release position')
            move(21,-16); flush()
            assert(button.point[5]==374 and built==n, 'missed final layout or rebuilt macro')
            prior=reads; step(); step()
            assert(reads==prior and not base.protected)
        """)

    def test_lost_scroll_frame_never_turns_a_questie_list_into_a_flat_tracker(self):
        self.lua.execute(self.drag_tracker + """
            tracker.Sync(NS.app)
            local b=tracker.buttons[1]
            child:SetParent(UIParent)
            TrackedQuestsScrollFrame=view
            tracker.Sync(NS.app)
            assert(b:IsShown() and not tracker.buttons[2])
            TrackedQuestsScrollFrame=nil
            tracker.Sync(NS.app)
            assert(not b:IsShown() and not b:GetAttribute('macrotext1') and not b.entry)
            tracker.Sync(NS.app)
            assert(not b:IsShown() and not tracker.buttons[2])
            child:SetParent(view)
            tracker.Sync(NS.app)
            assert(b.questID==1 and b:IsShown() and not tracker.buttons[2])
            -- A temporary orphan at click time must not retain an action either.
            lines[1]:SetParent(UIParent)
            b.scripts.PreClick(b,'LeftButton',false)
            assert(not b:IsShown() and not b:GetAttribute('macrotext1'))
        """)

    def test_scroll_child_waits_for_its_first_viewport_and_safe_base_geometry(self):
        self.lua.execute(self.drag_tracker + """
            Questie_BaseFrame=nil
            TrackedQuestsScrollChildFrame=child
            child:SetParent(UIParent)
            tracker.Sync(NS.app)
            assert(not tracker.buttons[1], 'detached child treated as a flat tracker')
            child:SetParent(view)
            Questie_BaseFrame=base
            tracker.Sync(NS.app)
            local b=tracker.buttons[1]
            assert(b:IsShown())
            base.isMoving=true; base:StartMoving()
            Questie_BaseFrame={}
            step()
            assert(not b:IsShown() and not b.entry and NS.app.trackerError=='questie')
            base.isMoving=false
            Questie_BaseFrame=base
            tracker.Sync(NS.app)
            assert(b:IsShown() and b.questID==1)
        """)

    def test_drag_sampling_stops_on_cancel_hide_disable_combat_and_replacement(self):
        for reason in ('cancel', 'hide', 'disable', 'combat', 'replace'):
            with self.subTest(reason=reason):
                self.setUp()
                self.lua.globals().reason = reason
                self.lua.execute(self.drag_tracker + """
                    tracker.Sync(NS.app)
                    local b=tracker.buttons[1]
                    base.isMoving=true; base:StartMoving()
                    lines[1].expandQuest.left=160
                    step()
                    assert(b.point[4]==124, 'missing drag update')
                    if reason=='cancel' then
                        held=false -- a missed mouse-up can leave the host flag set
                    elseif reason=='hide' then
                        view:Hide(); view.scripts.OnHide(view)
                    elseif reason=='disable' then
                        NS.app.db.questieTrackerButtons=false
                        tracker.Sync(NS.app)
                    elseif reason=='combat' then
                        combat=true; event('PLAYER_REGEN_DISABLED')
                    else
                        local replacement=CreateFrame('Frame','Questie_BaseFrame',UIParent)
                        replacement.top=420; replacement:SetHeight(140)
                        replacement.GetBottom=view.GetBottom
                        view:SetParent(replacement)
                        tracker.Sync(NS.app)
                    end
                    step(); flush()
                    held=true
                    if reason=='combat' then combat=false end
                    if reason=='hide' or reason=='disable' then assert(not b:IsShown() and not b.entry) end
                    local before=reads
                    lines[1].expandQuest.left=200
                    if reason=='replace' then
                        base:StartMoving()
                        base.isMoving=false; base:StopMovingOrSizing()
                    end
                    step(); step(); flush()
                    assert(reads==before, 'drag continued after '..reason)
                """)

    def test_combat_end_resumes_only_a_held_drag_on_the_same_tracker(self):
        for action in ('move', 'resize', 'released'):
            with self.subTest(action=action):
                self.setUp()
                self.lua.globals().action = action
                self.lua.execute(self.drag_tracker + """
                    local anchor=lines[1].expandQuest
                    anchor.centerY=350
                    tracker.Sync(NS.app)
                    local b=tracker.buttons[1]
                    if action=='resize' then
                        base.isSizing=true; base:StartSizing('BOTTOMRIGHT')
                    else
                        base.isMoving=true; base:StartMoving()
                    end
                    combat=true; event('PLAYER_REGEN_DISABLED')
                    local before=reads
                    anchor.left=160
                    if action=='released' then held=false end -- stale Questie flag
                    step()
                    assert(reads==before)
                    combat=false; event('PLAYER_REGEN_ENABLED')
                    assert(b:IsShown() and b.point[4]==124, 'missing combat-end refresh')
                    -- Same frames, no new StartMoving/StartSizing or layout event.
                    before=reads
                    if action=='resize' then base:SetHeight(70) else anchor.left=180 end
                    step()
                    if action=='move' then
                        assert(b.point[4]==144, 'movement stalled after combat')
                    elseif action=='resize' then
                        assert(not b:IsShown() and not b:GetAttribute('macrotext1'),
                            'clipped action remained after combat')
                    else
                        assert(reads==before, 'released drag restarted after combat')
                    end
                    base.isMoving=false; base.isSizing=false; held=false
                    base:StopMovingOrSizing(); flush()
                    before=reads; step()
                    assert(reads==before, 'sampling continued after release')
                """)

    def test_only_complete_questie_icons_fit_the_viewport_and_screen(self):
        self.lua.execute(self.scroll_tracker + """
            assert(lines[2]:IsVisible()) -- WoW clips the row without hiding it.
            tracker.Sync(NS.app)
            local first=tracker.buttons[1]
            assert(first.questID==1 and not tracker.buttons[2], 'row below the tracker')
            local a,b=lines[1].expandQuest,lines[2].expandQuest
            a.centerY,b.centerY=393,307
            tracker.Sync(NS.app)
            assert(not first:IsShown() and not first.entry and not first:GetAttribute('macrotext1'))
            a.centerY,b.centerY=392,308
            tracker.Sync(NS.app)
            assert(first.questID==1 and tracker.buttons[2].questID==2)
            view.top=80
            a.centerY,b.centerY=100,5
            tracker.Sync(NS.app)
            assert(not first:IsShown() and not tracker.buttons[2]:IsShown())
            view.top=400; a.centerY=350
            view.GetBottom=function() return nil end
            tracker.Sync(NS.app)
            assert(not first:IsShown())
            view.GetBottom=function() return 300 end
            tracker.Sync(NS.app)
            assert(first:IsShown() and first.questID==1)
        """)

    def test_questie_size_focus_and_bounds_use_effective_scales(self):
        self.lua.execute(self.scroll_tracker + """
            UIParent:SetScale(0.8); view:SetScale(1.2)
            local anchor=lines[1].expandQuest
            anchor:SetScale(1); anchor.centerY=400
            NS.app.db.focusQuestID=1
            tracker.Sync(NS.app)
            local button=tracker.buttons[1]
            assert(button and button:GetWidth()==20 and button:GetHeight()==20)
            assert(button.focusMark:IsShown() and button.focusMark:GetWidth()==20)
            assert(button.point[4]==105 and button.point[5]==500)
            assert(button.parent==UIParent and not view.protected and not child.protected)
            assert(not tracker.buttons[2])
            anchor:SetScale(0.8); anchor:SetSize(13,13); anchor.centerY=520
            tracker.Sync(NS.app)
            assert(button:GetWidth()==13 and button.focusMark:GetHeight()==13)
            assert(button.point[4]==84 and button.point[5]==520)
            anchor:SetSize(29,29) -- Questie's largest title font (26) plus its padding.
            tracker.Sync(NS.app)
            assert(button:GetWidth()==29 and button.focusMark:GetHeight()==29)
            anchor:Hide()
            tracker.Sync(NS.app)
            assert(not button.entry and not button.focusMark:IsShown())
        """)

    def test_first_quest_without_a_zone_heading_fits_with_questies_one_pixel_inset(self):
        self.lua.execute(self.scroll_tracker + """
            -- LineBuilder anchors the expand control one unit above its title.
            lines[1].top=400; lines[1].expandQuest.centerY=393
            lines[2].top=355; lines[2].expandQuest.centerY=348
            local measurements=0
            function view:GetTop() measurements=measurements+1; return self.top end
            tracker.Sync(NS.app)
            local button=tracker.buttons[1]
            assert(button and button.questID==1 and button.point[5]==392)
            assert(measurements==1 and tracker.buttons[2].questID==2)
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button.entry and button:GetAttribute('macrotext1'))
            lines[1].top=401; lines[1].expandQuest.centerY=394
            tracker.Sync(NS.app)
            assert(button.questID==2 and not tracker.buttons[2].entry)
        """)

    def test_questie_scroll_resize_and_combat_do_not_leave_stale_click_targets(self):
        self.lua.execute(self.scroll_tracker + """
            local original=0
            view:SetScript('OnVerticalScroll',function() original=original+1 end)
            tracker.Sync(NS.app); tracker.Sync(NS.app)
            local button=tracker.buttons[1]
            lines[1].expandQuest.centerY=465
            lines[2].expandQuest.centerY=365
            -- A stale click before the scroll notification must still be rejected.
            button.scripts.PreClick(button,'RightButton',false)
            button.scripts.PostClick(button,'RightButton',false)
            assert(not NS.app.db.focusQuestID and not button:GetAttribute('macrotext1'))
            view.scripts.OnVerticalScroll(view,75)
            assert(original==1)
            assert(reads==3 and button.questID==2 and button:IsShown())
            assert(button:GetAttribute('macrotext1'):find('Fellwolf',1,true))
            lines[2].expandQuest.centerY=360
            button.scripts.PreClick(button,'LeftButton',false)
            assert(not button.entry and not button:GetAttribute('macrotext1'))
            view:SetHeight(20)
            view.scripts.OnSizeChanged(view)
            assert(not button:IsShown())
            combat=true
            view:SetHeight(100)
            view.scripts.OnSizeChanged(view)
            view.scripts.OnVerticalScroll(view,70); flush()
            assert(not button:IsShown())
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(button.questID==2 and button.point[5]==360)
            view:Hide(); view.scripts.OnHide(view)
            assert(not button:IsShown())
            view:Show(); view.scripts.OnShow(view)
            assert(button:IsShown() and button.questID==2)
            flush()
            assert(button:IsShown() and button.questID==2)
        """)

    def test_resize_and_hide_clear_live_buttons_before_the_next_frame(self):
        for hide in (False, True):
            with self.subTest(hide=hide):
                self.setUp()
                self.lua.globals().hideTracker = hide
                self.lua.execute(self.scroll_tracker + """
                    NS.app.db.focusQuestID=1
                    NS.app.db.showTooltips=true
                    lines[1].expandQuest.centerY=350
                    tracker.Sync(NS.app)
                    local button=tracker.buttons[1]
                    button.mouseOver=true
                    button.scripts.OnEnter(button)
                    assert(button:IsShown() and button.focusMark:IsShown() and GameTooltip:IsOwned(button))
                    assert(button.questID==1 and button:GetAttribute('macrotext1'))
                    if hideTracker then
                        view:Hide(); view.scripts.OnHide(view)
                    else
                        view:SetHeight(30); view.scripts.OnSizeChanged(view)
                    end
                    local function cleared()
                        assert(not button:IsShown(), 'stale Questie hit area')
                        assert(not button.entry and not button.questID and not button.questieLine)
                        assert(not button:GetAttribute('macrotext1'))
                        assert(not button.focusMark:IsShown() and not GameTooltip:IsOwned(button))
                    end
                    cleared()
                    flush()
                    cleared()
                """)

    def test_layout_burst_updates_each_step_and_rechecks_the_finished_rows_once(self):
        self.lua.execute(self.scroll_tracker + """
            local built, make = 0, NS.Core.EntryMacro
            NS.Core.EntryMacro=function(...)
                built=built+1
                return make(...)
            end
            tracker.Sync(NS.app)
            local button=tracker.buttons[1]
            local before, pending=built, #timers
            for step=1,10 do
                lines[1].expandQuest.centerY=390-step
                view:SetHeight(100-step)
                view.scripts.OnSizeChanged(view)
                assert(button.point[5]==390-step and button.questID==1)
            end
            assert(built==before, 'resizing an unchanged row rebuilt its macro')
            view:Hide(); view.scripts.OnHide(view)
            assert(not button:IsShown() and not button:GetAttribute('macrotext1'))
            lines[1].expandQuest.centerY=480
            lines[2].expandQuest.centerY=380
            NS.app.db.focusQuestID=2
            view:Show(); view.scripts.OnShow(view)
            assert(button:IsShown() and button.questID==2 and button.focusMark:IsShown())
            assert(button:GetAttribute('macrotext1'):find('Fellwolf',1,true))
            assert(#timers==pending+1)
            -- Questie finishes positioning the row after the last callback.
            lines[2].expandQuest.centerY=365
            flush()
            assert(button.point[5]==365 and button.questID==2)
            assert(#timers==pending)
        """)

    def test_replacing_the_view_keeps_the_new_layout_recheck_during_a_row_rebuild(self):
        self.lua.execute(self.scroll_tracker + """
            tracker.Sync(NS.app)
            view.scripts.OnSizeChanged(view)
            local replacement=CreateFrame('ScrollFrame',nil,UIParent)
            replacement:SetSize(250,100); replacement.top=400
            replacement.GetScrollChild, replacement.GetBottom=view.GetScrollChild, view.GetBottom
            child:SetParent(replacement); replacement:SetScrollChild(child)
            tracker.Sync(NS.app)
            local button=tracker.buttons[1]
            local prior=reads
            view:Hide(); view.scripts.OnHide(view)
            assert(reads==prior and button:IsShown())
            -- The replacement temporarily has no quest rows during the callback.
            lines[1].mode='zone'; lines[2].mode='zone'
            replacement.scripts.OnSizeChanged(replacement)
            assert(not button:IsShown() and not button:GetAttribute('macrotext1'))
            lines[2].mode='quest'; lines[2].expandQuest.centerY=350
            prior=reads
            flush()
            assert(reads==prior+1 and button:IsShown() and button.questID==2)
            assert(button.point[5]==350 and button:GetAttribute('macrotext1'):find('Fellwolf',1,true))
        """)

    def test_wheel_and_direction_changes_align_before_any_timer_runs(self):
        for delayed_layout in (False, True):
            with self.subTest(delayed_layout=delayed_layout):
                self.setUp()
                self.lua.globals().delayedLayout = delayed_layout
                self.lua.execute(self.scroll_tracker + """
                    view:SetScale(0.8); child:SetScale(0.8)
                    for _,line in ipairs(lines) do
                        line:SetScale(0.8); line.expandQuest:SetScale(0.8)
                    end
                    NS.app.db.focusQuestID=2
                    local function layout(offset)
                        child.top=view.top+offset
                        lines[1].expandQuest.centerY=365+offset
                        lines[2].expandQuest.centerY=285+offset
                    end
                    function view:GetVerticalScroll() return self.verticalScroll or 0 end
                    function view:SetVerticalScroll(offset)
                        self.verticalScroll=offset
                        if not delayedLayout then layout(offset) end
                        self.scripts.OnVerticalScroll(self,offset)
                        if delayedLayout then layout(offset) end
                    end
                    view:SetScript('OnMouseWheel',function(self,delta)
                        self:SetVerticalScroll(self:GetVerticalScroll()-30*delta)
                    end)
                    layout(0)
                    tracker.Sync(NS.app)
                    local button=tracker.buttons[1]
                    local timerCount=#timers
                    for _,direction in ipairs({-1,-1,1,-1,1,1,-1}) do
                        view.scripts.OnMouseWheel(view,direction)
                        local offset=view:GetVerticalScroll()
                        local expected=offset==0 and 1 or 2
                        local y=(expected==1 and 365 or 285)+offset
                        assert(button.questID==expected and button.point[5]==y*0.8,
                            'wrong quest or position during wheel event at offset '..offset)
                        assert(button.focusMark:IsShown()==(expected==2))
                        local target=expected==1 and 'Waldwolf' or 'Fellwolf'
                        assert(button:GetAttribute('macrotext1'):find(target,1,true))
                        assert(#timers==timerCount,'wheel scheduled a delayed update')
                    end
                    view:SetVerticalScroll(31.25)
                    assert(button.point[5]==316.25*0.8)
                    button.scripts.PreClick(button,'LeftButton',false)
                    assert(button.entry and button:GetAttribute('macrotext1'):find('Fellwolf',1,true))
                    flush()
                    assert(button.questID==2 and button.point[5]==316.25*0.8)
                """)

    def test_moving_the_same_quest_does_not_rebuild_its_macro_on_each_step(self):
        self.lua.execute(self.scroll_tracker + """
            local make=NS.Core.EntryMacro
            local built=0
            NS.Core.EntryMacro=function(...)
                built=built+1
                return make(...)
            end
            lines[1].expandQuest.centerY=345
            tracker.Sync(NS.app)
            local button=tracker.buttons[1]
            local before=built
            for step=1,20 do
                lines[1].expandQuest.centerY=345+step
                view.scripts.OnVerticalScroll(view,step)
                assert(button.point[5]==345+step)
            end
            assert(built==before)
            lines[1].Quest={Id=2}
            view.scripts.OnVerticalScroll(view,21)
            assert(built==before+1 and button.questID==2)
            assert(button:GetAttribute('macrotext1'):find('Fellwolf',1,true))
            NS.app.db.questieTrackerButtons=false
            tracker.Sync(NS.app)
            local prior=reads
            view.scripts.OnVerticalScroll(view,0)
            assert(reads==prior and not button.entry)
        """)

    def test_scrolling_another_quest_under_the_pointer_refreshes_the_tooltip(self):
        self.lua.execute(self.scroll_tracker + """
            NS.app.db.showTooltips=true
            tracker.Sync(NS.app)
            local button=tracker.buttons[1]
            button.mouseOver=true
            button.scripts.OnEnter(button)
            assert(GameTooltip:IsOwned(button) and GameTooltip.text==quests[1].title)
            lines[1].expandQuest.centerY=490
            lines[2].expandQuest.centerY=390
            view.scripts.OnVerticalScroll(view,100)
            assert(button.questID==2 and GameTooltip.text==quests[2].title)
            button.mouseOver=false
            lines[1].expandQuest.centerY=365
            lines[2].expandQuest.centerY=265
            view.scripts.OnVerticalScroll(view,0)
            assert(button.questID==1 and not GameTooltip:IsShown())
        """)

    def test_fractional_questie_scale_keeps_exact_edges_without_showing_clipped_rows(self):
        self.lua.execute(self.scroll_tracker + """
            view.top=520; view:SetHeight(173); view:SetScale(0.65)
            for i,line in ipairs(lines) do
                line:SetScale(0.65)
                line.expandQuest:SetScale(0.65)
            end
            lines[1].top=520
            lines[1].expandQuest:SetSize(13,13)
            lines[1].expandQuest.centerY=514.5
            lines[2].top=365
            lines[2].expandQuest:SetSize(19,19)
            lines[2].expandQuest.centerY=356.5
            tracker.Sync(NS.app)
            assert(#tracker.buttons==2 and tracker.buttons[1].questID==1 and tracker.buttons[2].questID==2)
            lines[1].top=520.5; lines[1].expandQuest.centerY=515
            lines[2].top=364.5; lines[2].expandQuest.centerY=356
            tracker.Sync(NS.app)
            assert(not tracker.buttons[1].entry and not tracker.buttons[2].entry)
        """)

    def test_scroll_percentage_roundoff_does_not_hide_edge_rows_or_cancel_valid_clicks(self):
        self.lua.execute(self.scroll_tracker + """
            view.top=520; view:SetHeight(173); view:SetScale(0.75)
            UIParent:SetScale(1.1); child:SetScale(0.75)
            for _,line in ipairs(lines) do
                line:SetScale(0.75); line.expandQuest:SetScale(0.75)
            end
            function view:GetVerticalScroll() return self.verticalScroll or 0 end
            child.top=520
            lines[1].top=458; lines[1].expandQuest.centerY=451
            lines[2].top=300; lines[2].expandQuest.centerY=293
            tracker.Sync(NS.app)
            -- A wheel step is converted to a percentage and back by ScrollUtil.
            view.verticalScroll=62.00000000000007
            view.scripts.OnVerticalScroll(view,view.verticalScroll)
            local a,b=tracker.buttons[1],tracker.buttons[2]
            assert(a and b and a.questID==1 and b.questID==2)
            -- The client finishes layout on the exact pixel before the click.
            child.top=582; view.verticalScroll=62
            lines[1].top=520; lines[1].expandQuest.centerY=513
            lines[2].top=362; lines[2].expandQuest.centerY=355
            b.scripts.PreClick(b,'LeftButton',false)
            assert(b.questID==2 and b:GetAttribute('macrotext1'))
            view.verticalScroll=61.99999999999993
            view.scripts.OnVerticalScroll(view,view.verticalScroll)
            assert(a.questID==1 and b.questID==2)
            view.verticalScroll=61.75
            view.scripts.OnVerticalScroll(view,view.verticalScroll)
            assert(a.questID==1 and not b.entry)
        """)

    def test_optional_tracker_buttons_follow_questie_lines(self):
        self.lua.execute('''
            boot(); NS.UI.Settings(NS.app)
            assert(NS.UI.settings.questieTrackerToggle and NS.UI.settings.questieOffsetControl)
            assert(#NS.QuestieTracker.buttons==0)
            local lines={}
            for i=1,3 do
                local line=CreateFrame('Button',nil,UIParent)
                line.mode=i==3 and 'achieve' or 'quest'
                line.Quest={Id=i}
                line:SetFrameStrata('HIGH')
                line:SetFrameLevel(100)
                line.expandQuest=CreateFrame('Button',nil,line)
                line.expandQuest.left=120
                line.expandQuest.centerY=400
                lines[i]=line
            end
            local pool={GetHighestIndex=function() return 3 end,
                GetLine=function(i) return lines[i] end}
            Questie={db={profile={trackerEnabled=true}}}
            QuestieLoader={ImportModule=function(_,name)
                assert(name=='TrackerLinePool'); return pool end}
            NS.QuestieTracker.Sync(NS.app)
            local button=NS.QuestieTracker.buttons[1]
            assert(button and button.shown and button.parent==UIParent)
            assert(not lines[1].protected)
            assert(button:GetFrameStrata()=='HIGH')
            assert(button:GetFrameLevel()==101)
            assert(button.point[2]==UIParent)
            assert(button.point[4]==84 and button.point[5]==400)
            NS.app.db.questieTrackerOffset=12
            NS.QuestieTracker.Sync(NS.app)
            assert(button.point[4]==107)
            NS.app.db.questieTrackerButtons=false
            NS.QuestieTracker.Sync(NS.app)
            assert(not button.shown and button.attributes.macrotext1==nil)
            event('ADDON_LOADED','QuestTargets')
            assert(NS.app.db.questieTrackerButtons==false and NS.app.db.questieTrackerOffset==12)
            NS.app.db.questieTrackerButtons=true
            NS.app.db.questieTrackerOffset=0
            NS.QuestieTracker.Sync(NS.app)
            assert(button.width==22 and button.height==22)
            assert(button.normalTexture.texture:find('QuestCompassUp',1,true))
            assert(button.pushedTexture.texture:find('QuestCompassDown',1,true))
            assert(button.highlight.texture:find('ButtonHilight-Square',1,true))
            assert(button.fontString==nil and button.number==nil)
            assert(button.entry.questID==1)
            assert(button.attributes.macrotext1:find('Waldwolf',1,true))
            assert(NS.QuestieTracker.buttons[2]==nil)
            lines[1].expandQuest.left=125
            NS.QuestieTracker.Sync(NS.app)
            assert(button.point[4]==124)
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button.attributes.macrotext1:find('Waldwolf',1,true))
            button.scripts.PostClick(button,'LeftButton',false)
            button.scripts.PreClick(button,'RightButton',false)
            button.scripts.PostClick(button,'RightButton',false)
            assert(NS.app.db.focusQuestID==1)
            assert(NS.UI.focusButton.entry.questID==1)
            assert(NS.UI.rows[1].entry.questID==1)
            assert(button.focusMark:IsShown())
            assert(NS.UI.rows[1].focusMark:IsShown())
            NS.UI.rows[1].icon.mouseOver=true
            NS.UI.rows[1].scripts.PostClick(NS.UI.rows[1],'RightButton',false)
            assert(NS.app.db.focusQuestID==nil and not button.focusMark:IsShown())
            NS.UI.rows[1].icon.mouseOver=false
            combat=true
            button.scripts.PreClick(button,'LeftButton',false)
            assert(button.attributes.macrotext1:find('Waldwolf',1,true))
            combat=false
            lines[1].Quest={Id=999}
            NS.QuestieTracker.Sync(NS.app)
            assert(not button.shown)
            lines[1].Quest={Id=1}
            NS.QuestieTracker.Sync(NS.app)
            assert(button.shown)
            Questie=nil; QuestieLoader=nil
            NS.QuestieTracker.Sync(NS.app)
            assert(not button.shown)
        ''')

    def test_no_questie_and_combat_do_not_mutate_secure_tracker_buttons(self):
        self.lua.execute('''
            boot()
            assert(#NS.QuestieTracker.buttons==0)
            NS.QuestieTracker.Sync(NS.app)
            combat=true
            NS.QuestieTracker.Sync(NS.app)
            combat=false
            assert(#NS.QuestieTracker.buttons==0)
        ''')

    def test_focus_glow_is_always_visible_in_both_lists_on_all_flavors(self):
        for flavor, interface in (('Forever', 16001), ('Retail', 120100),
                                  ('Classic', 11509), ('TBC', 20506), ('Mists', 50504)):
            for atlas_available in (True, False):
                with self.subTest(flavor=flavor, atlas=atlas_available):
                    self.setUp()
                    self.lua.globals().focusTestInterface = interface
                    self.lua.globals().focusTestAtlas = atlas_available
                    self.lua.execute('''
                        GetBuildInfo=function() return '', '', '', focusTestInterface end
                        C_Texture={GetAtlasInfo=function(atlas)
                            if atlas=='UI-QuestPoi-InnerGlow' and focusTestAtlas then return {width=32,height=32} end
                        end}
                        QuestTargetsDB={focusMarkEnabled=false}
                        quests[2].watched=true
                        plate('Fellwolf','Warme Felle','Wolfsfell: 1/4')
                        boot()
                        assert(NS.app.db.focusMarkEnabled==nil)
                        local lines={}
                        for i=1,2 do
                            local line=CreateFrame('Button',nil,UIParent)
                            line.mode='quest'; line.Quest={Id=i}
                            line.expandQuest=CreateFrame('Button',nil,line)
                            line.expandQuest.left=120; line.expandQuest.centerY=400-i*30
                            lines[i]=line
                        end
                        Questie={db={profile={trackerEnabled=true}}}
                        QuestieLoader={ImportModule=function()
                            return {GetHighestIndex=function() return 2 end,
                                GetLine=function(i) return lines[i] end}
                        end}
                        NS.QuestieTracker.Sync(NS.app)
                        local rows, buttons=NS.UI.rows, NS.QuestieTracker.buttons
                        for i=1,2 do
                            for _,mark in ipairs({rows[i].focusMark,buttons[i].focusMark}) do
                                assert(mark.blendMode=='ADD')
                                assert(not mark:IsShown())
                                if focusTestAtlas then
                                    assert(mark.atlas=='UI-QuestPoi-InnerGlow')
                                else
                                    assert(mark.texture=='Interface\\\\WorldMap\\\\UI-QuestPoi-NumberIcons')
                                    assert(mark.texCoords[1]==0.625 and mark.texCoords[2]==0.75
                                        and mark.texCoords[3]==0.375 and mark.texCoords[4]==0.5)
                                end
                            end
                        end
                        buttons[1].scripts.PostClick(buttons[1],'RightButton',false)
                        assert(rows[1].focusMark:IsShown() and buttons[1].focusMark:IsShown())
                        assert(not rows[2].focusMark:IsShown() and not buttons[2].focusMark:IsShown())
                        rows[2].icon.mouseOver=true
                        rows[2].scripts.PostClick(rows[2],'RightButton',false)
                        assert(not rows[1].focusMark:IsShown() and not buttons[1].focusMark:IsShown())
                        assert(rows[2].focusMark:IsShown() and buttons[2].focusMark:IsShown())
                        NS.app:Refresh()
                        assert(rows[2].focusMark:IsShown() and buttons[2].focusMark:IsShown())
                        buttons[2].scripts.PostClick(buttons[2],'RightButton',false)
                        assert(not rows[2].focusMark:IsShown() and not buttons[2].focusMark:IsShown())
                        NS.UI.Settings(NS.app)
                        assert(NS.UI.settings.focusMarkerToggle==nil)
                    ''')

    def test_automatic_questie_integration_does_not_install_pool_hooks(self):
        self.lua.execute('''
            boot(); NS.UI.Settings(NS.app)
            local pool={GetHighestIndex=function() return 0 end,
                GetLine=function() end,
                ResetLinesForChange=function() end,
                HideUnusedLines=function() end}
            local reset, hide=pool.ResetLinesForChange, pool.HideUnusedLines
            Questie={db={profile={trackerEnabled=true}}}
            QuestieLoader={ImportModule=function() return pool end}
            NS.QuestieTracker.Sync(NS.app)
            assert(pool.ResetLinesForChange==reset and pool.HideUnusedLines==hide)
            assert(NS.UI.settings.questieTrackerToggle and NS.UI.settings.questieOffsetControl)
        ''')

    def test_questie_buttons_appear_without_setting_or_reload(self):
        self.lua.execute('''
            boot(); NS.UI.Settings(NS.app)
            local line=CreateFrame('Button',nil,UIParent)
            line.mode='quest'; line.Quest={Id=1}
            line.expandQuest=CreateFrame('Button',nil,line)
            local pool={GetHighestIndex=function() return 1 end,
                GetLine=function() return line end}
            Questie={db={profile={trackerEnabled=true}}}
            QuestieLoader={ImportModule=function() return pool end}
            NS.QuestieTracker.Sync(NS.app)
            local button=NS.QuestieTracker.buttons[1]
            assert(button and button.shown)
            assert(not reloaded)
            NS.app.db.hotkeysOnly=true
            NS.QuestieTracker.Sync(NS.app)
            assert(button.shown, 'the default integration is independent of hotkey-only mode')
            NS.app.db.questieTrackerButtons=true
            NS.QuestieTracker.Sync(NS.app)
            assert(button.shown, 'an explicitly enabled quest compass works in hotkey-only mode')
            assert(NS.app.db.hotkeysOnly)
            Questie=nil; QuestieLoader=nil
            NS.QuestieTracker.Sync(NS.app)
            assert(not button.shown)
        ''')

    def test_combat_hides_two_compasses_until_fresh_questie_sync(self):
        self.lua.execute("""
            quests[2].watched=true
            plate('Fellwolf','Warme Felle','Wolfsfell: 1/4')
            boot()
            local lines={}
            for i=1,2 do
                local line=CreateFrame('Frame',nil,UIParent)
                line.mode='quest'; line.Quest={Id=i}
                line.expandQuest=CreateFrame('Button',nil,line)
                line.expandQuest.centerY=400-i*30
                lines[i]=line
            end
            Questie={db={profile={trackerEnabled=true}}}
            QuestieLoader={ImportModule=function()
                return {GetHighestIndex=function() return 2 end,
                    GetLine=function(i) return lines[i] end}
            end}
            local tracker=NS.QuestieTracker
            local driver=RegisterStateDriver
            RegisterStateDriver=nil
            tracker.Sync(NS.app)
            assert(#tracker.buttons==0)
            RegisterStateDriver=driver
            tracker.Sync(NS.app)
            local first,second=unpack(tracker.buttons)
            assert(first:IsVisible() and second:IsVisible())
            assert(first.questID==1 and second.questID==2)
            first.scripts.PostClick(first,'RightButton',false)
            assert(NS.app.db.focusQuestID==1 and first.focusMark:IsShown())

            local function transition(state)
                for _,button in ipairs(tracker.buttons) do
                    assert(button.template:find('SecureHandlerStateTemplate',1,true))
                    assert(button.drivers.combat=='[combat] combat; peace')
                    -- Execute the installed secure snippet at the lockdown boundary.
                    local snippet=assert(loadstring('local self,newstate=...; '..button:GetAttribute('_onstate-combat')))
                    snippet(button,state)
                end
            end
            transition('combat'); combat=true; event('PLAYER_REGEN_DISABLED')
            lines[1].Quest={Id=2}
            lines[1].expandQuest.centerY=240
            lines[2]:Hide()
            tracker.Sync(NS.app)
            assert(not first:IsVisible() and not second:IsVisible())
            assert(not lines[1].protected and not lines[2].protected)
            combat=false; transition('peace')
            assert(not first:IsVisible() and not second:IsVisible())
            event('PLAYER_REGEN_ENABLED')
            assert(first:IsVisible() and first.questID==2 and first.questieLine==lines[1])
            assert(first.point[2]==UIParent and first.point[5]==240)
            assert(not first.focusMark:IsShown())
            assert(not second:IsVisible() and not second.entry and not second:GetAttribute('macrotext1'))
            first.scripts.PreClick(first,'LeftButton',false)
            local macro=first:GetAttribute('macrotext1')
            assert(macro:find('Fellwolf',1,true) and not macro:find('Waldwolf',1,true))
            first.scripts.PostClick(first,'LeftButton',false)
            first.scripts.PostClick(first,'RightButton',false)
            assert(NS.app.db.focusQuestID==2 and first.focusMark:IsShown())

            transition('combat'); combat=true; event('PLAYER_REGEN_DISABLED')
            NS.app.db.questieTrackerButtons=false
            combat=false; transition('peace'); event('PLAYER_REGEN_ENABLED')
            assert(not first:IsVisible() and not second:IsVisible())
            assert(not first:GetAttribute('macrotext1') and not first.focusMark:IsShown())
        """)
