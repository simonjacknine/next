import unittest

import test_quest_targets as addon


class PickerDismissTests(unittest.TestCase):
    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute("""
            local methods = getmetatable(UIParent).__index
            function methods:GetParent() return self.parent end
            boot()
            app, picker = NS.app, NS.TargetPicker
            panel = picker.frame
            function open()
                assert(not panel:IsShown())
                picker.Toggle(app)
                assert(panel:IsShown())
            end
            function mouse(button, ...)
                local regions = {...}
                GetMouseFoci = function() return regions end
                event('GLOBAL_MOUSE_DOWN', button)
            end
        """)

    def test_controls_owned_dialog_and_unrelated_ui(self):
        self.lua.execute("""
            app.db.pickerCloseOutside = nil
            open()
            for _, region in ipairs({panel, panel.personalTab, panel.area, panel.search,
                    panel.rows[1], panel.rows[1].save, QuestTargetsClosePicker}) do
                mouse('LeftButton', region)
                assert(panel:IsShown())
            end
            local popup = CreateFrame('Frame', nil, UIParent)
            local edit = CreateFrame('EditBox', nil, popup)
            StaticPopup_FindVisible = function(which)
                assert(which == 'QUESTTARGETS_ADD_PERSONAL_MOB')
                return popup
            end
            mouse('LeftButton', edit)
            assert(panel:IsShown())
            -- Another dialog obscures the picker at the same coordinates.
            panel.mouseOver = true
            local other = CreateFrame('Button', nil, UIParent)
            local clicks = 0
            other:SetScript('OnClick', function() clicks = clicks + 1 end)
            local original = other:GetScript('OnClick')
            mouse('LeftButton', other)
            assert(not panel:IsShown() and other:GetScript('OnClick') == original)
            other:GetScript('OnClick')(other, 'LeftButton')
            assert(clicks == 1)
            open()
            mouse('RightButton')
            assert(not panel:IsShown())
        """)

    def test_mrrml_choices_keep_the_demo_open_and_world_clicks_still_close_it(self):
        self.lua.execute("""
            QuestTargetsTutorial=CreateFrame('Frame',nil,UIParent)
            local choice=CreateFrame('Button',nil,QuestTargetsTutorial)
            app.tutorialPicker=true
            open()
            mouse('LeftButton',choice)
            assert(panel:IsShown())
            mouse('LeftButton',UIParent)
            assert(not panel:IsShown())
        """)

    def test_launcher_binding_disable_and_hidden_ui(self):
        self.lua.execute("""
            local arrow
            for _, frame in ipairs(frames) do
                if frame.pickerBound and frame ~= QuestTargetsOpenPicker then arrow = frame; break end
            end
            assert(arrow)
            local function pressArrow()
                mouse('LeftButton', arrow)
                arrow:GetScript('PreClick')(arrow, 'LeftButton', false)
            end
            pressArrow()
            assert(panel:IsShown())
            pressArrow()
            assert(not panel:IsShown())
            open()
            mouse('RightButton', arrow)
            assert(not panel:IsShown())
            open()
            bindings = {['CLICK QuestTargetsOpenPicker:LeftButton'] = {'BUTTON4'}}
            mouse('Button4', UIParent)
            QuestTargetsOpenPicker:GetScript('PreClick')(QuestTargetsOpenPicker, 'LeftButton', false)
            assert(not panel:IsShown())
            open()
            mouse('LeftButton', QuestTargetsOpenPicker)
            assert(not panel:IsShown())
            open()
            app.db.pickerCloseOutside = false
            mouse('RightButton', UIParent)
            assert(panel:IsShown())
            app.db.pickerCloseOutside = true
            UIParent:Hide()
            GetMouseFoci = function() error('queried mouse while UI was hidden') end
            event('GLOBAL_MOUSE_DOWN', 'LeftButton')
            UIParent:Show()
            assert(panel:IsShown())
            local forbidden = {IsForbidden=function() return true end,
                GetParent=function() error('accessed forbidden parent') end}
            mouse('LeftButton', forbidden)
            assert(not panel:IsShown())
        """)

    def test_lockdown_defers_only_the_current_open_picker(self):
        self.lua.execute("""
            open()
            combat = true
            mouse('RightButton', UIParent)
            assert(panel:IsShown())
            combat = false
            event('PLAYER_REGEN_ENABLED')
            assert(not panel:IsShown())
            open()
            combat = true
            mouse('LeftButton', UIParent)
            -- The existing secure close and launcher can hide and show the
            -- picker again during lockdown. Deliver the native visibility hooks.
            panel.shown = false
            panel:GetScript('OnHide')(panel)
            panel.shown = true
            combat = false
            event('PLAYER_REGEN_ENABLED')
            assert(panel:IsShown())
            combat = true
            mouse('LeftButton', panel.rows[1])
            combat = false
            event('PLAYER_REGEN_ENABLED')
            assert(panel:IsShown())
        """)
