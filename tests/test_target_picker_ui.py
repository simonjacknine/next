"""Exercise the picker through its controls and preconfigured secure click handlers."""
import unittest

import test_quest_targets as addon


class TargetPickerUITests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_compact_header_icons_and_stateful_tooltips(self):
        self.lua.execute("""
            boot()
            local app, picker=NS.app,NS.TargetPicker
            picker.Toggle(app)
            local panel=picker.frame
            local header=panel.title.parent
            assert(header.parent==panel and header:GetHeight()<panel:GetHeight())
            assert(not panel.backdrop and not header.backdrop and not header.allPoints)
            assert(header.textures[1].color[4]>0 and header.textures[1].color[4]<1)
            assert(panel.rows[1].caption.shadowColor[4]==1 and panel.rows[1].caption.shadowOffset[2]<0)
            local function click(control) control:GetScript('OnClick')(control,'LeftButton') end
            local textures={}
            local function icon(control, key)
                assert(not control:GetText() and control.template~='UIPanelButtonTemplate')
                local asset=control:GetNormalTexture():GetTexture()
                assert(asset and not textures[asset], key)
                textures[asset]=true
                control:GetScript('OnEnter')(control)
                assert(GameTooltip:IsOwned(control) and GameTooltip:GetText()==NS.L(key), key)
                control:GetScript('OnLeave')(control)
            end
            icon(panel.questsTab,'pickerQuests')
            icon(panel.personalTab,'myTargetsTitle')
            icon(panel.optionsButton,'pickerSearch')
            icon(QuestTargetsClosePicker,'pickerClose')
            assert(panel.questsTab.selection:IsShown() and not panel.personalTab.selection:IsShown())
            icon(panel.rows[1].arrow,'pickerExpandQuest')
            click(panel.rows[1].arrow)
            panel.rows[1].arrow:GetScript('OnEnter')(panel.rows[1].arrow)
            assert(GameTooltip:GetText()==NS.L('pickerCollapseQuest'))
            icon(panel.rows[2].save,'pickerSaveTarget')
            click(panel.optionsButton)
            assert(panel.search:IsShown() and panel.optionsButton.selection:IsShown())
            assert(panel.search:HasFocus() and not panel.hint:IsShown())
            icon(panel.area,'pickerOtherAreas')
            click(panel.area)
            assert(panel.area.selection:IsShown())
            panel.area:GetScript('OnEnter')(panel.area)
            assert(GameTooltip:GetText()==NS.L('pickerLocalArea'))
            for i=1,10 do app.db.myTargets[i]='Saved mob '..i end
            click(panel.personalTab)
            assert(panel.personalTab.selection:IsShown() and not panel.questsTab.selection:IsShown())
            assert(not panel.area:IsShown())
            icon(panel.byName,'myTargetsAddByName')
            icon(panel.current,'myTargetsAddCurrent')
            icon(panel.next,'pickerNextPage')
            click(panel.next)
            icon(panel.prev,'pickerPreviousPage')
            app.db.showTooltips=false
            panel.byName:GetScript('OnEnter')(panel.byName)
            assert(not GameTooltip:IsShown())
            panel.search:GetScript('OnEscapePressed')(panel.search)
            assert(not panel.search:HasFocus() and not panel:IsShown())
        """)

    def test_local_snapshot_search_expand_save_and_select(self):
        self.lua.execute("""
            boot()
            local app, picker = NS.app, NS.TargetPicker
            local sample = 0
            NS.Proximity.Sample=function() sample=sample+1 end
            local function quest(id, title, ...)
                local list, names = {...}, {}
                for _, name in ipairs(list) do names[name]=true end
                return {questID=id,title=title,name=list[1],nameList=list,names=names,refs={}}
            end
            local alternate = false
            NS.PickerModel.Quests=function(_, all)
                local a = quest(1, 'Den patrol', 'Wolf', 'Bear')
                local b = quest(2, 'Woods', 'Owl')
                local rows = alternate and {b,a} or {a,b}
                if all then rows[3] = quest(3, 'Over the ridge', 'Lion') end
                return rows
            end
            NS.UI.frame:Hide()
            NS.UI.master:Hide()
            picker.Toggle(app)
            local panel = picker.frame
            assert(panel:IsVisible() and panel.parent==UIParent)
            assert(panel.point[1]=='BOTTOMLEFT' and panel.point[4]==cursorX)
            assert(not panel.options and not panel.search:IsShown() and not panel.area:IsShown())
            assert(sample==1 and panel.rows[1].entry.questID==1 and panel.rows[2].entry.questID==2)
            assert(not panel.rows[3]:IsShown())
            alternate=true
            app.allEntries={}
            picker.Prepare(app)
            assert(panel.rows[1].entry.questID==1 and sample==1)
            local function click(control)
                control:GetScript('OnClick')(control, 'LeftButton')
            end
            NS.Proximity.revision=NS.Proximity.revision+1
            local questRow=panel.rows[1]
            questRow:GetScript('PreClick')(questRow, 'LeftButton', false)
            assert(sample==1 and questRow.entry.nameList[1]=='Wolf','quest click reordered the displayed snapshot')
            click(panel.rows[1].arrow)
            assert(panel.rows[1].entry.questID==1 and panel.rows[2].entry.name=='Wolf')
            assert(panel.rows[3].entry.name=='Bear' and not panel.rows[2].arrow:IsShown())
            click(panel.rows[2].save)
            assert(app.db.myTargets[1]=='Wolf')
            assert(panel.rows[1].entry.questID==1 and not panel.rows[2].save:IsShown())
            click(panel.rows[1].arrow)
            click(panel.optionsButton)
            assert(panel.area:IsShown() and panel.search:IsShown())
            local function search(value)
                panel.search:SetText(value)
                panel.search:GetScript('OnTextChanged')(panel.search, true)
            end
            search('BEAR')
            assert(panel.rows[1].entry.questID==1 and panel.rows[2].entry.name=='Bear')
            assert(not panel.rows[3]:IsShown())
            search('over')
            assert(panel.empty:IsShown())
            click(panel.area)
            assert(panel.rows[1].entry.questID==3)
            click(panel.optionsButton)
            assert(not panel.search:IsShown() and not panel.search:HasFocus())
            assert(not panel.otherAreas and panel.query=='' and panel.page==1)
            assert(panel.rows[1].entry.questID==2 and not panel.rows[3]:IsShown())
            click(panel.personalTab)
            local row=panel.rows[1]
            assert(row.entry.personal and row.entry.name=='Wolf')
            row:GetScript('PreClick')(row, 'LeftButton', false)
            assert(row:GetAttribute('macrotext1'):find('/targetexact Wolf',1,true))
            row:GetScript('PostClick')(row, 'LeftButton', false)
            assert(not panel:IsShown())
            assert(not app.db.focusQuestID)
        """)

    def test_long_list_pages_and_anchor_direction(self):
        self.lua.execute("""
            boot()
            local app, picker = NS.app, NS.TargetPicker
            NS.PickerModel.Quests=function() return {} end
            local anchor=CreateFrame('Button', nil, UIParent)
            anchor.top=170
            picker.Toggle(app, anchor)
            local panel=picker.frame
            assert(panel.point[1]=='BOTTOMLEFT' and panel.point[2]==anchor and panel.point[3]=='TOPLEFT')
            for i=1,12 do app.db.myTargets[i]='Mob '..i end
            panel.personalTab:GetScript('OnClick')()
            assert(panel.prev.enabled==false and panel.next.enabled==true)
            assert(panel.rows[8].entry.name=='Mob 8' and panel.pageText:GetText()=='1 / 2')
            panel.next:GetScript('OnClick')()
            assert(panel.rows[1].entry.name=='Mob 9' and not panel.rows[5]:IsShown())
            assert(panel.next.enabled==false)
            panel.rows[1]:GetScript('OnMouseWheel')(panel.rows[1], 1)
            assert(panel.rows[1].entry.name=='Mob 1')
            panel.search:GetScript('OnEscapePressed')(panel.search)
            assert(not panel:IsShown())
            anchor.top=1070
            picker.Toggle(app, anchor)
            assert(panel.point[1]=='TOPLEFT' and panel.point[3]=='BOTTOMLEFT')
        """)

    def install_secure_clicks(self):
        self.lua.execute("""
            -- Execute the restricted wrappers with the same self/control/click
            -- signature as Blizzard. Only their handles may mutate during combat.
            local function handle(frame)
                local proxy = {}
                setmetatable(proxy, {__index=function(_, method)
                    if method=='GetFrameRef' then return function(_, key) return handle(frame.refs[key]) end end
                    if method=='GetMousePosition' then return function() return 0.5,0.5 end end
                    if method=='GetRect' then return function() return 10,frame.top-20,20,20 end end
                    if method=='SetBindingClick' then return function(_, _, key, name) frame.bound={key,name} end end
                    if method=='ClearBindings' then return function() frame.bound=nil end end
                    return function(_, ...)
                        if method=='SetPoint' or method=='ClearAllPoints' or method=='Show' or method=='Hide' then
                            local protected=frame.protected
                            frame.protected=false
                            frame[method](frame,...)
                            frame.protected=protected
                            local event=method=='Show' and 'OnShow' or method=='Hide' and 'OnHide'
                            if event and frame:GetScript(event) then frame:GetScript(event)(frame) end
                        else return frame[method](frame, ...) end
                    end
                end})
                return proxy
            end
            function SecureHandlerSetFrameRef(frame, key, value)
                frame.refs=frame.refs or {}
                frame.refs[key]=value
            end
            function SecureHandlerWrapScript(frame, event, header, before, after)
                assert(not combat and header.protected)
                local original=frame:GetScript(event)
                local function run(code, mouse, down, message)
                    if not code then return end
                    local fn=assert(loadstring(code))
                    return setfenv(fn,setmetatable({self=handle(frame),control=handle(header),
                        button=mouse,down=down,message=message},{__index=_G}))()
                end
                frame.scripts[event]=function(f, mouse, down)
                    local button, message=run(before,mouse,down)
                    if button==false then return end
                    if original then original(f,button or mouse,down) end
                    if message~=nil then run(after,button or mouse,down,message) end
                end
            end
            function press(frame)
                for _, stage in ipairs({'PreClick','OnClick','PostClick'}) do
                    if frame:GetScript(stage) then frame:GetScript(stage)(frame,'LeftButton',false) end
                end
            end
        """)

    def test_prepared_hardware_actions_and_escape_in_combat(self):
        self.install_secure_clicks()
        self.lua.execute("""
            boot()
            local app, picker=NS.app,NS.TargetPicker
            local panel=picker.frame
            assert(panel and not panel:IsShown())
            local arrow=CreateFrame('Button', nil, UIParent, 'SecureActionButtonTemplate')
            arrow.top=100
            picker.BindLauncher(app, arrow, arrow)
            NS.UI.frame:Hide()
            NS.UI.master:Hide()
            combat=true
            event('PLAYER_REGEN_DISABLED')
            press(arrow)
            assert(panel:IsShown() and panel.point[1]=='BOTTOMLEFT')
            assert(not panel.controls:IsShown() and panel.combatHint:IsShown())
            assert(not panel.title:IsShown())
            assert(panel.bound[1]=='ESCAPE' and panel.bound[2]=='QuestTargetsClosePicker')
            press(QuestTargetsClosePicker)
            assert(not panel:IsShown() and not panel.bound)
            arrow.top=1070
            press(arrow)
            assert(panel:IsShown() and panel.point[1]=='TOPLEFT')
            press(arrow)
            press(QuestTargetsOpenPicker)
            assert(panel:IsShown() and panel.point[1]=='BOTTOMLEFT')
            units.target={name='Different hostile'}
            local row=panel.rows[1]
            local macro=row:GetAttribute('macrotext1')
            assert(not macro:find('/stopmacro [combat,exists,harm,nodead]',1,true))
            assert(macro:find('/cleartarget',1,true) and macro:find('Waldwolf',1,true))
            press(row)
            assert(not panel:IsShown() and not panel.bound)
            assert(row:GetAttribute('macrotext1')==macro)
        """)

    def test_first_save_primes_empty_picker_for_hidden_combat_hotkey(self):
        self.install_secure_clicks()
        self.lua.execute("""
            quests={}
            QuestTargetsDB={hidden=true,hotkeysOnly=true}
            boot()
            local app, panel=NS.app,NS.TargetPicker.frame
            assert(not NS.UI.frame:IsShown() and NS.UI.master:GetAlpha()==0)
            assert(not panel:IsShown() and panel.empty:IsShown())
            assert(NS.MyTargets.Add(app,'Silver Fox'))
            assert(not panel:IsShown() and not panel.empty:IsShown())
            combat=true
            event('PLAYER_REGEN_DISABLED')
            press(QuestTargetsOpenPicker)
            assert(panel:IsShown() and panel.personal and panel.rows[1].entry.name=='Silver Fox')
            assert(panel.rows[1]:GetAttribute('macrotext1'):find('/targetexact Silver Fox',1,true))
            press(panel.rows[1])
            assert(not panel:IsShown() and not app.db.focusQuestID)
        """)

    def test_tab_preference_survives_close_refresh_and_combat(self):
        self.install_secure_clicks()
        self.lua.execute("""
            QuestTargetsDB={myTargets={'Silver Fox'}}
            boot()
            local app, panel=NS.app,NS.TargetPicker.frame
            press(QuestTargetsOpenPicker)
            assert(not panel.personal)
            panel.personalTab:GetScript('OnClick')()
            press(panel.rows[1])
            assert(not panel:IsShown() and panel.personal and panel.rows[1].entry.name=='Silver Fox')
            app:Refresh()
            combat=true
            event('PLAYER_REGEN_DISABLED')
            press(QuestTargetsOpenPicker)
            assert(panel.personal and panel.rows[1].entry.name=='Silver Fox')
            press(panel.rows[1])
            combat=false
            event('PLAYER_REGEN_ENABLED')
            press(QuestTargetsOpenPicker)
            panel.questsTab:GetScript('OnClick')()
            panel.rows[1].arrow:GetScript('OnClick')()
            press(panel.rows[1])
            press(QuestTargetsOpenPicker)
            assert(not panel.personal and not panel.otherAreas and not panel.expanded[1])
            assert(panel.rows[1].entry.questID==1 and not app.db.focusQuestID)
            press(QuestTargetsClosePicker)
            quests={}; app:Refresh()
            assert(not panel:IsShown() and panel.personal and panel.rows[1].entry.name=='Silver Fox')
            NS.MyTargets.Remove(app, 'Silver Fox')
            assert(not panel.personal and panel.empty:IsShown())
        """)
