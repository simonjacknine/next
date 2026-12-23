"""Picker selection confirms Blizzard's resulting target before dismissing."""
import unittest

import test_quest_targets as addon
import test_target_picker_ui as picker_ui


class PickerSelectionTests(unittest.TestCase):
    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        picker_ui.TargetPickerUITests.install_secure_clicks(self)
        self.lua.execute("""
            QuestTargetsDB = {myTargets={'Silver Fox', 'Snow Bear'}}
            boot()
            panel = NS.TargetPicker.frame
            press(QuestTargetsOpenPicker)
            panel.personalTab:GetScript('OnClick')()
        """)

    def test_row_requires_a_matching_living_unclaimed_npc(self):
        self.lua.execute("""
            local row = panel.rows[1]
            press(row)
            assert(panel:IsShown(), 'no target')
            for _, target in ipairs({
                {name='Snow Bear'}, {name='Silver Fox', dead=true},
                {name='Silver Fox', player=true}, {name='Silver Fox', player=true, friendly=true},
                {name='Silver Fox', denied=true}, {name='Silver Fox', denied=SECRET},
                {name=SECRET},
            }) do
                units.target = target
                press(row)
                assert(panel:IsShown(), 'unsuitable target')
            end
            units.target = {name='Silver Fox'}
            for _, api in ipairs({function() end, function() error('restricted') end}) do
                UnitIsTapDenied = api
                press(row)
                assert(panel:IsShown(), 'unavailable tap status')
            end
            UnitIsTapDenied = nil
            press(row)
            assert(panel:IsShown(), 'missing tap API')
            UnitIsTapDenied = function() return false end
            press(row)
            assert(not panel:IsShown(), 'already targeting selected mob')
        """)

    def test_personal_row_keeps_a_friendly_npc_but_quest_rows_still_need_a_hostile(self):
        self.lua.execute("""
            local row=panel.rows[1]
            local friendly={name='Silver Fox',friendly=true,guid='Creature-1'}
            local function check()
                local macro=row:GetAttribute('macrotext1')
                assert(macro:find('/targetexact Silver Fox',1,true))
                assert(macro:find('/tm [exists,nodead] !8',1,true),macro)
                assert(not macro:find('[noharm]',1,true) and not macro:find('/startattack',1,true))
            end
            check()
            units.nameplate1=friendly
            nameplates[1]={namePlateUnitToken='nameplate1'}
            row.scripts.PreClick(row,'LeftButton',false)
            check()
            units.target=friendly
            row.scripts.PostClick(row,'LeftButton',false)
            assert(not panel:IsShown())
            press(QuestTargetsOpenPicker)
            panel.questsTab:GetScript('OnClick')()
            units.target={name='Waldwolf',friendly=true}
            press(panel.rows[1])
            assert(panel:IsShown())
            panel.personalTab:GetScript('OnClick')()
            combat=true; event('PLAYER_REGEN_DISABLED')
            units.target=friendly; press(row)
            assert(panel:IsShown())
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(not panel:IsShown())
        """)

    def test_delayed_results_belong_to_the_most_recent_click_and_opening(self):
        self.lua.execute("""
            press(panel.rows[1])
            press(panel.rows[2])
            units.target = {name='Silver Fox'}
            event('PLAYER_TARGET_CHANGED')
            assert(panel:IsShown(), 'previous row won race')
            units.target = {name='Snow Bear'}
            event('PLAYER_TARGET_CHANGED')
            assert(not panel:IsShown(), 'delayed target ignored')

            press(QuestTargetsOpenPicker)
            press(panel.rows[1])
            flush()
            units.target = {name='Silver Fox'}
            event('PLAYER_TARGET_CHANGED')
            assert(panel:IsShown(), 'later manual targeting counted as click')
            app = NS.app
            app.db.pickerCloseOutside = false
            units.target = nil
            press(panel.rows[1])
            event('GLOBAL_MOUSE_DOWN', 'LeftButton')
            units.target = {name='Silver Fox'}
            event('PLAYER_TARGET_CHANGED')
            assert(panel:IsShown(), 'world click counted as row selection')
            units.target = nil
            press(panel.rows[1])
            press(QuestTargetsClosePicker)
            press(QuestTargetsOpenPicker)
            units.target = {name='Silver Fox'}
            event('PLAYER_TARGET_CHANGED')
            assert(panel:IsShown(), 'result closed a new opening')
        """)

    def test_quest_row_accepts_an_alternative_and_child_row_requires_its_own_name(self):
        self.lua.execute("""
            NS.PickerModel.Quests=function()
                return {{questID=77, title='Forest hunt', name='Wolf',
                    nameList={'Wolf','Owl'}, names={Wolf=true,Owl=true}, refs={}}}
            end
            press(QuestTargetsClosePicker)
            press(QuestTargetsOpenPicker)
            panel.questsTab:GetScript('OnClick')()
            panel.rows[1].arrow:GetScript('OnClick')()
            units.target = {name='Owl'}
            press(panel.rows[2])
            assert(panel:IsShown(), 'sibling accepted on a mob row')
            press(panel.rows[1])
            assert(not panel:IsShown(), 'second quest mob ignored')
        """)

    def test_retry_searches_an_eligible_plate_then_rotates_beyond_the_denied_name(self):
        self.lua.execute("""
            local names={'Wolf','Owl','Bear'}
            NS.PickerModel.Quests=function()
                return {{questID=77, title='Forest hunt', name='Wolf',
                    nameList=names, names={Wolf=true,Owl=true,Bear=true}, refs={}, distanceOrder=true}}
            end
            press(QuestTargetsClosePicker)
            press(QuestTargetsOpenPicker)
            panel.questsTab:GetScript('OnClick')()
            local row=panel.rows[1]
            local function prepare()
                row:GetScript('PreClick')(row,'LeftButton',false)
                return row:GetAttribute('macrotext1')
            end
            nameplates[1]={namePlateUnitToken='nameplate1'}
            units.nameplate1={name='Bear',guid='bear'}
            local initial=prepare()
            assert(initial:find('/targetexact [noexists] Wolf',1,true),
                'an off-plate closer name lost priority before any denied match')
            units.target={name='Wolf',guid='wolf1',denied=true}
            row:GetScript('PostClick')(row,'LeftButton',false)
            assert(panel:IsShown())
            for i,data in ipairs({units.target, {name='Wolf',guid='wolf2'},
                    {name='Owl',guid='owl',denied=true}, {name='Bear',guid='bear'}}) do
                local unit='nameplate'..i
                nameplates[i]={namePlateUnitToken=unit}
                units[unit]=data
            end
            local macro=prepare()
            assert(macro:find('/targetexact Bear',1,true),'kept denied wolf despite an eligible bear')
            units.nameplate4=nil
            macro=prepare()
            assert(macro:find('/targetexact Wolf',1,true),'did not retry for the eligible namesake')
            nameplates={}
            macro=prepare()
            assert(macro:find('/targetexact [noexists] Owl',1,true) < macro:find('/targetexact [noexists] Wolf',1,true),
                'fallback repeated the denied name first')
            units.target={name='Owl',denied=true}
            row:GetScript('PostClick')(row,'LeftButton',false)
            macro=prepare()
            assert(macro:find('/targetexact [noexists] Bear',1,true) < macro:find('/targetexact [noexists] Owl',1,true),
                'another denied match interrupted rotation')
            units.target={name='Bear'}
            row:GetScript('PostClick')(row,'LeftButton',false)
            assert(not panel:IsShown())
        """)

    def test_restricted_tap_waits_for_same_click_and_identity(self):
        self.lua.execute("""
            local row=panel.rows[1]
            local function begin(guid,denied)
                combat=true; event('PLAYER_REGEN_DISABLED')
                units.target={name='Silver Fox',guid=guid,denied=denied}
                press(row); flush()
                assert(panel:IsShown())
            end
            local function regen()
                combat=false; event('PLAYER_REGEN_ENABLED')
                assert(not panel.selection)
            end
            begin('A',true)
            units.target.denied=false
            regen(); assert(panel:IsShown(),'confirmed denial was reconsidered')
            begin('A',SECRET)
            units.target.guid='B'; event('PLAYER_TARGET_CHANGED')
            units.target.guid='A'; units.target.denied=false
            regen(); assert(panel:IsShown(),'changed away and back')
            begin('A',SECRET)
            regen(); assert(panel:IsShown(),'still unreadable')
            units.target.denied=false; event('PLAYER_TARGET_CHANGED')
            assert(panel:IsShown(),'stale attempt')
            begin(SECRET,SECRET)
            units.target.guid='A'; units.target.denied=false
            regen(); assert(panel:IsShown(),'no proof of identity')
            begin('A',SECRET)
            units.target.denied=true
            regen(); assert(panel:IsShown(),'denied at regen')
            begin('A',SECRET)
            units.target.denied=false
            regen(); assert(not panel:IsShown(),'delayed tap status lost the verified GUID')
        """)

    def test_delayed_target_with_restricted_tap_expires_on_new_input(self):
        self.lua.execute("""
            combat=true; event('PLAYER_REGEN_DISABLED')
            NS.app.db.pickerCloseOutside=false
            local row=panel.rows[1]
            UnitIsTapDenied=function() error('restricted') end
            press(row)
            units.target={name='Silver Fox',guid='A'}
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(panel.selection and panel.selection.guid=='A')
            event('GLOBAL_MOUSE_DOWN','LeftButton')
            UnitIsTapDenied=function() return false end
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(panel:IsShown() and not panel.selection)
            combat=true; event('PLAYER_REGEN_DISABLED')
            UnitIsTapDenied=function() return nil end
            press(row); flush()
            press(panel.rows[2]); flush()
            UnitIsTapDenied=function() return false end
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(panel:IsShown() and not panel.selection)
        """)

    def test_delayed_click_requires_readable_identity_and_final_validation(self):
        self.lua.execute("""
            local row=panel.rows[1]
            for _,field in ipairs({'guid','name','dead','friendly','player'}) do
                combat=true; event('PLAYER_REGEN_DISABLED')
                units.target={name='Silver Fox',guid='A',denied=SECRET}
                press(row); flush()
                assert(panel.selection and panel.selection.guid=='A')
                units.target.denied=false
                units.target[field]=field=='guid' and 'B' or field=='name' and 'Snow Bear' or true
                combat=false; event('PLAYER_REGEN_ENABLED')
                assert(panel:IsShown() and not panel.selection,field)
            end
            combat=true; event('PLAYER_REGEN_DISABLED')
            units.target=nil
            press(row)
            units.target={name='Silver Fox',guid='B',denied=SECRET}
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(panel:IsShown() and not NS.Core.TapAvailable('target'))
            units.target.denied=false
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(not panel:IsShown())
        """)

    def test_combat_confirmation_revalidates_the_same_target_at_regen(self):
        self.lua.execute("""
            combat=true
            event('PLAYER_REGEN_DISABLED')
            local row = panel.rows[1]
            local macro = row:GetAttribute('macrotext1')
            units.target = {name='Silver Fox',guid='Creature-A'}
            press(row)
            assert(panel:IsShown() and row:GetAttribute('macrotext1')==macro)
            units.target = {name='Silver Fox',guid='Creature-B'}
            event('PLAYER_TARGET_CHANGED')
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(panel:IsShown(), 'different same-name mob closed the picker')

            combat=true
            event('PLAYER_REGEN_DISABLED')
            press(row)
            flush()
            assert(panel:IsShown())
            units.target.denied=true
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(panel:IsShown(), 'lost tap eligibility before end of combat')
            units.target.denied=false
            combat=true
            event('PLAYER_REGEN_DISABLED')
            press(row)
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(not panel:IsShown(), 'confirmed combat click was lost')
        """)
