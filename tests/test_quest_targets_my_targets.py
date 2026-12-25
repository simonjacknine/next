import unittest

import test_quest_targets as addon_harness
import test_quest_targets_master_macro as macro_harness


class MyTargetsTests(unittest.TestCase):
    setUp = addon_harness.QuestTargetsTests.setUp

    def test_name_prompt_updates_five_sorted_questiedb_prefix_matches(self):
        self.lua.execute("""
            boot()
            local names={'Sandwolf', 'Anduin', 'André', 'Andor', 'Anders', 'Andra', 'Anduin',
                'And/say', 'Andre', 'Andrang'}
            local ids={}
            for i=1,251 do ids[i]=i end
            names[251]='Andala'
            local reads=0
            NS.Database.Provider=function() return {Npc={
                GetAllIds=function() return ids end,
                Get=function(id,field)
                    assert(field=='name')
                    reads=reads+1
                    return names[id]
                end,
            }} end
            local dialog=CreateFrame('Frame',nil,UIParent)
            local popup, panel
            StaticPopupDialogs={}
            StaticPopup_Show=function(key,_,_,_,inserted)
                popup=StaticPopupDialogs[key]
                panel=inserted
                popup.OnShow(dialog)
            end
            NS.MyTargets.Prompt(NS.app)
            local box=panel.box
            local function typeText(text)
                box:SetText(text)
                box:GetScript('OnTextChanged')(box, true)
            end
            local function visible()
                local names={}
                for _,row in ipairs(panel.rows) do
                    if row:IsShown() then names[#names+1]=row:GetText() end
                end
                return table.concat(names,'|')
            end
            typeText('a')
            flush()
            assert(reads==250)
            typeText('AnD')
            flush()
            assert(visible()=='Andala|Anders|Andor|Andra|Andrang', visible())
            typeText('André')
            assert(visible()=='André' and reads==251)
            typeText('Andu')
            assert(visible()=='Anduin')
            typeText('Bet')
            assert(visible()=='')
            typeText('')
            assert(visible()=='')
            typeText('and')
            panel.rows[2]:GetScript('OnClick')(panel.rows[2])
            assert(box:GetText()=='Anders' and #NS.app.db.myTargets==0)
            assert(not popup.OnAccept(dialog) and NS.app.db.myTargets[1]=='Anders')
            popup.OnHide(dialog)
            NS.MyTargets.Prompt(NS.app)
            typeText('a')
            popup.OnHide(dialog)
            flush()
            assert(reads==251)
        """)

    def test_bulk_import_appends_valid_unique_names_and_survives_reload(self):
        self.lua.execute(r"""
            QuestTargetsDB={myTargets={'Wolf'}}
            boot()
            local app=NS.app
            local function import(text) NS.MyTargets.Import(app, text) end
            StaticPopupDialogs={}
            local popup, inserted
            StaticPopup_Show=function(key, _, _, _, frame)
                popup, inserted=StaticPopupDialogs[key],frame
                return true
            end
            NS.MyTargets.Prompt(app)
            popup.OnAlt()
            local input=NS.MyTargets.listInput
            assert(popup.text==NS.L('myTargetsListPrompt'))
            assert(inserted==input.parent and inserted:GetHeight()>input:GetHeight())
            local point, parent, edge, _, gap=input:GetPoint()
            assert(point=='TOP' and parent==inserted and edge=='TOP' and gap<=-8)
            NS.MyTargets.listInput.EditBox:SetText(" wolf \r\n\r\n  Bär von O'gra  \nBär von O'gra\nLoup-garou\n/bad")
            popup.OnAccept()
            local expected="Wolf|Bär von O'gra|Loup-garou"
            assert(table.concat(app.db.myTargets,'|')==expected)
            assert(messages[#messages]:find(NS.L('myTargetsImportResult'):format(2,2,1),1,true))
            import("  \r\n")
            import("WOLF\nWolf")
            assert(messages[#messages]:find(NS.L('myTargetsImportResult'):format(0,2,0),1,true))
            combat=true
            import("Bear")
            combat=false
            event('ADDON_LOADED','QuestTargets')
            assert(table.concat(app.db.myTargets,'|')==expected)
        """)

    def test_personal_feedback_applies_to_saved_rows_and_button_independently(self):
        self.lua.execute("""
            C_Ping={SendMacroPing=function() end}
            QuestTargetsDB={myTargets={'Bear'}, myTargetsButton=true, myTargetsIntegration=true,
                markerIcon=3, autoPing=true, groupQuestZones=false, targetFeedback={questList=1, master=1}}
            boot()
            local app, ui, picker = NS.app, NS.UI, NS.TargetPicker
            ui.Settings(app)
            picker.Toggle(app)
            picker.frame.personalTab:GetScript('OnClick')()
            local selector
            for _, control in ipairs(ui.settings.feedbackControls) do
                if control.caption:GetText()==NS.L('myTargetsTitle') then selector=control.selector end
            end
            assert(selector and selector:GetText()==NS.L('feedbackRaidMarker'))
            local function check(mode)
                for _, button in ipairs({ui.rows[2], picker.frame.rows[1], NS.MyTargets.button}) do
                    local function matches()
                        local macro=button:GetAttribute('macrotext1')
                        assert(macro:find('Bear',1,true))
                        if mode==2 then
                            assert(macro:find('/tm [exists,nodead] !3',1,true), macro)
                        elseif mode==3 then
                            assert(macro:find('/ping [@target,exists,nodead]',1,true), macro)
                        else
                            assert(not macro:find('/tm ',1,true) and not macro:find('/ping ',1,true))
                        end
                    end
                    matches()
                    button:GetScript('PreClick')(button, 'LeftButton', false)
                    matches()
                    button:GetScript('PostClick')(button, 'LeftButton', false)
                    matches()
                end
                assert(not ui.master:GetAttribute('macrotext1'):find('/tm',1,true))
                assert(not ui.rows[3]:GetAttribute('macrotext1'):find('/tm',1,true))
            end
            check(2)
            selector:GetScript('OnClick')(); flush()
            check(3)
            selector:GetScript('OnClick')(); flush()
            event('ADDON_LOADED','QuestTargets')
            assert(app.db.targetFeedback.myTargets==1 and app.db.targetFeedback.questList==1)
            check(1)
        """)

    def test_tracker_capture_manual_input_and_direct_target_without_master(self):
        self.lua.execute("""
            QuestTargetsDB={myTargetsIntegration=false,myTargets={'  Wolf  ', 'wolf', '  ', false, 'Bad\u005c\u005cn/say x'}}
            boot()
            local app, ui = NS.app, NS.UI
            assert(#app.db.myTargets==1 and app.db.myTargets[1]=='Wolf')
            assert(ui.editTargets==nil and ui.rows[2].removePersonal:IsShown())
            assert(ui.addCurrentMob:IsShown() and ui.addMobByName:IsShown())
            ui.addCurrentMob:GetScript('OnEnter')(ui.addCurrentMob)
            assert(GameTooltip.text==NS.L('myTargetsAddCurrent'))
            assert(GameTooltip.lines[#GameTooltip.lines]==NS.L('myTargetsAddCurrentTip'))
            ui.addMobByName:GetScript('OnEnter')(ui.addMobByName)
            assert(GameTooltip.text==NS.L('myTargetsAddByName'))
            assert(GameTooltip.lines[#GameTooltip.lines]==NS.L('myTargetsNamePrompt'))
            QuestTargets_AddCurrentTarget()
            assert(messages[#messages]:find(NS.L('myTargetsInvalidCurrent'),1,true))
            units.target={name='Bear'}
            QuestTargets_AddCurrentTarget()
            assert(#app.db.myTargets==2 and app.db.myTargets[2]=='Bear')
            assert(NS.MyTargets.Add(app, '  BEAR  ')==false)
            assert(NS.MyTargets.Add(app, '  ') == false)
            local dialog = CreateFrame('Frame', nil, UIParent)
            dialog.editBox = CreateFrame('EditBox', nil, dialog)
            dialog.editBox.SetFocus = function(box) box.focused=true end
            dialog.editBox.GetParent = function() return dialog end
            local popup
            StaticPopupDialogs = {}
            StaticPopup_Show = function(key)
                popup = StaticPopupDialogs[key]
                dialog:Show()
                popup.OnShow(dialog)
            end
            ui.addMobByName:GetScript('OnClick')()
            assert(dialog.editBox.focused and dialog.editBox:GetText()=='')
            dialog.editBox:SetText('   ')
            assert(popup.OnAccept(dialog) and #app.db.myTargets==2)
            dialog.editBox:SetText('  Kobold  ')
            popup.EditBoxOnEnterPressed(dialog.editBox)
            assert(not dialog:IsShown())
            assert(app.db.myTargets[3]=='Kobold')
            assert(not ui.master.entry.names.Kobold)
            assert(app.questListRows[1].title:find(NS.L('myTargetsTitle'),1,true))
            local row=ui.rows[4]
            assert(row.entry.personal and row.entry.name=='Kobold')
            assert(row:GetAttribute('macrotext1'):find('/targetexact Kobold',1,true))
            row:GetScript('PreClick')(row, 'LeftButton', false)
            assert(row:GetAttribute('macrotext1'):find('/targetexact Kobold',1,true))
            assert(row.removePersonal:IsShown())
            row.removePersonal:GetScript('OnClick')()
            assert(#app.db.myTargets==2 and (not row.entry or not row.entry.personal))
            assert(ui.rows[2].removePersonal:IsShown() and not row.removePersonal:IsShown())
        """)

    def test_friendly_npc_capture_and_scoped_master_search(self):
        self.lua.execute(r"""
            QuestTargetsDB={myTargetsButton=true,groupQuestZones=false}
            boot()
            local app,core=NS.app,NS.Core
            for _,bad in ipairs({{name='Guard',dead=true}, {name='Guard',player=true},
                    {name=SECRET}, {name='Bad/say'}, {name='Guard',player=SECRET}}) do
                units.target=bad
                QuestTargets_AddCurrentTarget()
                assert(#app.db.myTargets==0)
            end
            units.target={name='Guard',friendly=true}
            QuestTargets_AddCurrentTarget()
            assert(app.db.myTargets[1]=='Guard', 'cannot save a friendly NPC')
            local button=NS.MyTargets.button
            assert(core.ValidCurrentTarget(button.entry))
            assert(not core.ValidCurrentTarget({name='Guard'}))
            local master=NS.UI.master.entry
            assert(core.ValidCurrentTarget(master))
            assert(not core.ValidCurrentTarget(NS.UI.master.defaultEntry))
            for _,bad in ipairs({{name='Guard',friendly=true,dead=true}, {name='Guard',friendly=true,player=true},
                    {name='Guard',player=SECRET}, {name='Stranger',friendly=true}}) do
                units.target=bad
                assert(not core.ValidCurrentTarget(master))
            end
            units.target=nil
            plate('Guard').friendly=true
            for _,b in ipairs({NS.UI.rows[2],button}) do
                assert(b.entry.personal)
                local function check()
                    local macro=b:GetAttribute('macrotext1')
                    assert(macro:find('Guard',1,true) and macro:find('/cleartarget [dead]',1,true))
                    assert(not macro:find('[noharm]',1,true) and not macro:find('/startattack',1,true))
                end
                check()
                b.scripts.PreClick(b,'LeftButton',false)
                check()
                b.scripts.PostClick(b,'LeftButton',false)
                check()
            end
            assert(core.NextUnit(button.entry,{})=='nameplate1')
            assert(core.NextUnit(master,{})=='nameplate1')
            assert(not core.NextUnit({name='Guard',names={Guard=true},refs={}},{},true))
            units.nameplate1.player=true
            assert(not core.NextUnit(master,{}))
            units.nameplate1.player=nil
            units.nameplate1.dead=true
            assert(not core.NextUnit(master,{}))
        """)

    def test_friendly_feedback_for_personal_clicks_and_short_macro_pages(self):
        self.lua.execute(r"""
            C_Ping={SendMacroPing=function() error('feedback must stay in the secure macro') end}
            SLASH_PING1='/signal'
            QuestTargetsDB={myTargets={'Guard'},myTargetsButton=true,markerIcon=3}
            boot()
            local core,app=NS.Core,NS.app
            local personal=NS.MyTargets.button.entry
            local master=NS.UI.master.entry
            local guard=plate('Guard')
            guard.friendly=true
            for mode,expected in pairs({[2]='/tm [exists,nodead] !3',[3]='/signal [@target,exists,nodead]'}) do
                app.db.targetFeedback.myTargets=mode
                local settings=core.TargetFeedbackSettings(app.db,'myTargets')
                units.target=nil
                local visible=core.ClickMacro(personal,{},settings)
                assert(core.lastClick.unit=='nameplate1')
                assert(visible:find('/targetexact Guard',1,true) and visible:find(expected,1,true),visible)
                units.target=guard
                local kept=core.ClickMacro(personal,{},settings,nil,nil,true,true)
                assert(kept=='\n'..expected:gsub('exists,','nocombat,exists,'),kept)

                -- A short page must fall back to a single complete name, including feedback.
                local compact=core.Macro('Guard',settings,true)
                local page=core.EntryMacro(personal,settings,nil,nil,#compact)
                assert(page==compact and page:find(expected,1,true),page)

                local mixed=core.EntryMacro(master,settings)
                assert(mixed:find('Guard\n/cleartarget [dead]',1,true) and not mixed:find('[noharm]',1,true),mixed)
                assert(mixed:find(expected,1,true),mixed)
                local keptMaster=core.ClickMacro(master,{},settings,nil,nil,true,true)
                assert(keptMaster=='\n'..expected:gsub('exists,','nocombat,exists,'),keptMaster)
            end
        """)

    def test_source_follows_module_settings_and_protected_refresh(self):
        self.lua.execute("""
            QuestTargetsDB={myTargets={'Unseen Mob'}}
            boot()
            local app, ui = NS.app, NS.UI
            assert(app.db.myTargetsIntegration and ui.settings.myTargetsToggle:GetChecked())
            assert(ui.master.entry.names['Unseen Mob'] and ui.master.entry.names.Waldwolf)
            assert(#ui.master:GetAttribute('macrotext1')<=255)
            assert(table.concat(NS.TargetSources.MasterModules(app), ','):find(NS.L('myTargetsTitle'),1,true))
            assert(NS.MyTargets.Add(app, 'Mountain Lion'))
            assert(ui.master.entry.names['Mountain Lion'])
            app.db.masterAllModules=false
            NS.TargetActions.Sync(app)
            assert(not ui.master.entry.names['Mountain Lion'] and ui.master.entry.names.Waldwolf)
            assert(ui.rows[3].entry.name=='Mountain Lion')
            app.db.masterAllModules=true
            app.db.myTargetsIntegration=false
            NS.TargetActions.Sync(app)
            assert(not ui.master.entry.names['Unseen Mob'] and ui.master.entry.names.Waldwolf)
            combat=true
            assert(NS.MyTargets.Add(app, 'Uncommitted')==false)
            assert(#app.db.myTargets==2)
        """)

    def test_native_macro_rotates_and_refreshes_when_personal_targets_change(self):
        macro_harness.MasterMacroTests.mock_macros(self)
        self.lua.execute(r"""
            QuestTargetsDB={myTargetsIntegration=true, myTargets={'Aardvark', 'Bear', 'Cat', 'Dragon', 'Eagle'}}
            boot()
            local app, ui, native = NS.app, NS.UI, NS.MasterMacro
            assert(macroBody:find('Waldwolf',1,true) and #macroBody<=255)
            assert(not macroBody:find('[noharm]',1,true))
            local tried = {}
            for _=1,8 do
                for target in macroBody:gmatch('/targetexact [^\n]+') do tried[target:match('([^ ]+)$')]=true end
                SlashCmdList.QUESTTARGETSMASTER('c '..native.generation)
                flush()
                assert(#macroBody<=255)
            end
            for _, name in ipairs(app.db.myTargets) do assert(tried[name], name) end
            assert(tried.Waldwolf)
            NS.MyTargets.Remove(app, 'Aardvark')
            assert(not ui.master.entry.names.Aardvark)
            assert(not macroBody:find('Aardvark',1,true))
            app.db.myTargetsIntegration=false
            NS.TargetActions.Sync(app)
            assert(macroBody:find('Waldwolf',1,true) and not macroBody:find('[noharm]',1,true))
            assert(#app.db.myTargets==4)
        """)

    def test_optional_bar_button_only_searches_personal_mobs(self):
        self.lua.execute(r"""
            QuestTargetsDB={myTargets={'Bear'}, myTargetsIntegration=false}
            boot()
            local app, ui = NS.app, NS.UI
            assert(not NS.MyTargets.button)
            UIParent:Show()
            ui.Settings(app)
            ui.settings.myTargetsButtonToggle:GetScript('OnClick')()
            local button = NS.MyTargets.button
            assert(button.inBar and button:IsShown() and button.barAnchor==ui.master)
            assert(not app.db.myTargetsIntegration)
            assert(button:GetAttribute('macrotext1'):find('Bear',1,true))
            button:GetScript('PreClick')(button, 'LeftButton', false)
            assert(not button:GetAttribute('macrotext1'):find('Waldwolf',1,true))
            assert(button:GetAttribute('macrotext1'):find('Bear',1,true))
            assert(NS.MyTargets.Add(app, 'Alpine Wolf'))
            local function tooltip()
                button:GetScript('OnEnter')(button)
                return table.concat(GameTooltip.lines, '|')
            end
            assert(tooltip()==NS.L('myTargetsButtonTip')..'|Bear|Alpine Wolf')
            NS.MyTargets.Remove(app, 'Bear')
            assert(tooltip()==NS.L('myTargetsButtonTip')..'|Alpine Wolf')
            NS.MyTargets.Remove(app, 'Alpine Wolf')
            assert(button:IsShown() and not button:GetAttribute('macrotext1'))
            assert(tooltip()==NS.L('myTargetsButtonEmpty'))
            ui.settings.myTargetsButtonToggle:GetScript('OnClick')()
            assert(not button.inBar and not button:IsShown())
        """)

    def test_tracker_collapses_personal_targets_and_shows_inline_quest_progress(self):
        self.lua.execute(r"""
            QuestTargetsDB={myTargets={'Bear'},groupQuestZones=false}
            boot()
            local app, ui = NS.app, NS.UI
            assert(ui.collapseZones:IsShown() and ui.zoneHeaders[1].personalHeader)
            ui.collapseZones:GetScript('OnClick')()
            assert(app.db.myTargetsCollapsed and ui.collapseZones.allCollapsed)
            assert(not ui.rows[2].entry.personal and ui.rows[2].detail:GetText()=='2/8')
            ui.zoneHeaders[1]:GetScript('OnClick')(ui.zoneHeaders[1])
            assert(not app.db.myTargetsCollapsed and ui.rows[2].entry.personal)
            assert(ui.rows[2].detail:GetText()=='')
        """)

    def test_personal_macro_is_character_specific_and_resets_in_place(self):
        self.lua.execute(r"""
            MAX_ACCOUNT_MACROS=120
            local slots, names, body = {}, {}, {}
            GetMacroIndexByName=function(name) return slots[name] or 0 end
            GetMacroBody=function(index) return body[index] end
            CreateMacro=function(name, icon, text, perCharacter)
                assert(perCharacter and not slots[name])
                local index=121+#names
                names[#names+1], slots[name], body[index]=name,index,text
                return index
            end
            EditMacro=function(index, _, _, text) assert(#text<=255); body[index]=text end
            boot()
            local app=NS.app
            assert(not slots['My Targets'])
            NS.MyTargets.Add(app,'Bear')
            local idx=assert(slots['My Targets'])
            assert(idx>120)
            assert(body[idx]:find('Bear',1,true) and not body[idx]:find('Waldwolf',1,true))
            assert(body[idx]:find('/tm [exists,nodead] !8',1,true),body[idx])
            assert(not body[idx]:find('[noharm]',1,true) and not body[idx]:find('/startattack',1,true))
            units.target={name='Bear',friendly=true}
            NS.MyTargets.SyncMacro(app)
            assert(body[idx]:find('/stopmacro [exists,noharm,nodead]',1,true))
            assert(NS.Core.SearchMacroMatches(app.personalMacro.entry,body[idx]))
            units.target=nil
            NS.MyTargets.SyncMacro(app)
            assert(body[idx]:find('/tm ',1,true))
            app.db.targetFeedback.myTargets=1
            app:Refresh()
            assert(not body[idx]:find('/tm ',1,true))
            body[idx]='/say manually edited'
            NS.MyTargets.Add(app,'Wolf')
            assert(body[idx]=='/say manually edited')
            NS.MasterMacro.ResetAll(app)
            assert(slots['My Targets']==idx and body[idx]:find('Bear',1,true) and body[idx]:find('Wolf',1,true))
            for i=1,5 do assert(NS.MyTargets.Add(app, ('Creature %d '):format(i)..('X'):rep(90))) end
            local seen = {}
            for _=1,10 do
                assert(#body[idx]<=255)
                for n in body[idx]:gmatch('Creature (%d) ') do seen[tonumber(n)]=true end
                local command = body[idx]:match('\n/nxt (p %d+)$')
                assert(command)
                SlashCmdList.QUESTTARGETSMASTER(command)
                flush()
            end
            for i=1,5 do assert(seen[i], 'missing macro candidate '..i) end
        """)
