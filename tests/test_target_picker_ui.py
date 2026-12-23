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
            local function icon(control, key, hint)
                assert(not control:GetText() and control.template~='UIPanelButtonTemplate')
                local normal=control:GetNormalTexture()
                local asset=normal:GetAtlas() or normal:GetTexture()
                assert(asset and not textures[asset], key)
                textures[asset]=true
                control:GetScript('OnEnter')(control)
                assert(GameTooltip:IsOwned(control) and GameTooltip:GetText()==NS.L(key), key)
                if hint then assert(GameTooltip.lines[#GameTooltip.lines]==NS.L(hint), hint) end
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
            local ui = NS.UI
            for _,pair in ipairs({{panel.rows[2].save,'PickerAdd'},{ui.addCurrentMob,'PickerAdd'},
                {panel.rows[2].remove,'PickerRemove'},{ui.rows[2].removePersonal,'PickerRemove'}}) do
                local control,asset = unpack(pair)
                assert(control.template~='UIPanelButtonTemplate' and control:GetWidth()>=20)
                for _,region in ipairs({control:GetNormalTexture(),control:GetPushedTexture(),control:GetHighlightTexture()}) do
                    assert(region:GetTexture():match(asset..'$'), 'use the list glyph for every button state')
                end
            end
            assert(ui.addMobByName:GetNormalTexture():GetTexture()==panel.byName:GetNormalTexture():GetTexture())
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
            icon(panel.byName,'myTargetsAddByName','myTargetsNamePrompt')
            icon(panel.current,'myTargetsAddCurrent','myTargetsAddCurrentTip')
            icon(panel.next,'pickerNextPage')
            click(panel.next)
            icon(panel.prev,'pickerPreviousPage')
            local remove=panel.rows[1].remove
            icon(remove,'myTargetsRemove')
            assert(remove:IsShown() and remove:GetWidth()>=20)
            assert(remove:GetPoint()=='TOPRIGHT', 'place deletion away from the mob name')
            local edge, inset=panel.rows[1].caption:GetPoint()
            assert(edge=='RIGHT' and -inset>remove:GetWidth(), 'reserve the delete hit area')
            click(remove)
            assert(panel:IsShown() and #app.db.myTargets==9)
            assert(panel.rows[1].entry.name=='Saved mob 10' and not app.db.focusQuestID)
            app.db.showTooltips=false
            panel.byName:GetScript('OnEnter')(panel.byName)
            assert(not GameTooltip:IsShown())
            panel.search:GetScript('OnEscapePressed')(panel.search)
            assert(not panel.search:HasFocus() and not panel:IsShown())
        """)

    def test_header_uses_native_quest_and_search_art_with_consistent_hit_boxes(self):
        for interface, atlas_pair in ((16001, False), (120107, True), (11509, False)):
            with self.subTest(interface=interface, atlas_pair=atlas_pair):
                self.setUp()
                self.lua.globals().testInterface = interface
                self.lua.globals().hasQuestAtlas = atlas_pair
                self.lua.execute("""
                    GetBuildInfo=function() return '', '', '', testInterface end
                    local foreverArt=testInterface==16001
                    C_Texture={GetAtlasInfo=function(name)
                        if foreverArt and name=='common-icon-search' then return {} end
                        if name=='UI-HUD-MicroMenu-Questlog-Up' or name=='UI-HUD-MicroMenu-Questlog-Down' then
                            return hasQuestAtlas and {} or nil
                        end
                    end}
                    boot()
                    local panel=NS.TargetPicker.frame
                    local quest,search=panel.questsTab,panel.optionsButton
                    for _,region in ipairs({quest:GetNormalTexture(),quest:GetPushedTexture(),quest:GetHighlightTexture()}) do
                        local pushed=region==quest:GetPushedTexture()
                        if foreverArt then
                            assert(region:GetTexture()==8200846, 'display the native Forever quest sheet even without atlas aliases')
                            local l,r,t,b=region:GetTexCoord()
                            assert(l*1024==397 and r*1024==461 and t*512==(pushed and 1 or 169) and b*512==(pushed and 83 or 251))
                        elseif hasQuestAtlas then
                            assert(region:GetAtlas()==(pushed and 'UI-HUD-MicroMenu-Questlog-Down' or 'UI-HUD-MicroMenu-Questlog-Up'))
                        else
                            assert(region:GetTexture()==132049, 'show the standalone quest mark without the micro menu atlas')
                        end
                    end
                    assert(search:GetNormalTexture():GetAtlas()==(foreverArt and 'common-icon-search' or 'common-search-magnifyingglass'))
                    local slots={quest,panel.personalTab,search,QuestTargetsClosePicker}
                    local heights={foreverArt and 27 or hasQuestAtlas and 30 or 20,18,19,30}
                    for i,button in ipairs(slots) do
                        assert(button:GetWidth()==23 and button:GetHeight()==23)
                        local point,relative,edge,x,y=button:GetPoint()
                        assert(point=='RIGHT' and relative==panel.title.parent and edge=='RIGHT' and x==-4-(4-i)*27 and y==0)
                        for _,region in ipairs({button:GetNormalTexture(),button:GetPushedTexture(),button:GetHighlightTexture()}) do
                            assert(region:GetPoint()=='CENTER' and region:GetHeight()==heights[i])
                        end
                        local normal,hover=button:GetNormalTexture(),button:GetHighlightTexture()
                        assert((normal:GetAtlas() or normal:GetTexture())==(hover:GetAtlas() or hover:GetTexture()))
                    end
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
            panel.rows[1].mouseOver=true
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
            units.target = {name='Wolf'}
            row:GetScript('PostClick')(row, 'LeftButton', false)
            assert(not panel:IsShown())
            assert(not app.db.focusQuestID)
        """)

    def test_open_picker_tracks_quest_log_zone_and_combat_without_resetting_search(self):
        self.lua.execute("""
            local zone='Forest'
            GetRealZoneText=function() return zone end
            local function quest(id)
                return {questID=id,title='Patrol '..id,
                    objectives={{type='monster',text='Wolf getötet: 0/1',numRequired=1,numFulfilled=0}}}
            end
            quests={{title=zone,isHeader=true}}
            for id=10,19 do table.insert(quests,quest(id)) end
            table.insert(quests,{title='Desert',isHeader=true})
            table.insert(quests,quest(20))
            boot()
            local app,picker=NS.app,NS.TargetPicker
            picker.Toggle(app)
            local panel=picker.frame
            panel.optionsButton.scripts.OnClick()
            panel.search:SetText('PATROL')
            panel.search.scripts.OnTextChanged(panel.search,true)
            panel.next.scripts.OnClick()
            panel.rows[1].arrow.scripts.OnClick()
            assert(panel.page==2 and panel.rows[1].entry.questID==18 and panel.expanded[18])
            local added=quest(21)
            table.insert(quests,12,added)
            event('QUEST_ACCEPTED'); flush()
            assert(panel.query=='patrol' and panel.search:HasFocus() and panel.options)
            assert(panel.page==2 and panel.expanded[18] and panel.rows[4].entry.questID==21)
            panel.rows[1].mouseOver=true
            panel.rows[1].scripts.OnEnter(panel.rows[1])
            assert(GameTooltip:GetText()=='Patrol 18')
            for _,q in ipairs(quests) do
                if q.questID==18 then q.objectives[1].finished=true end
            end
            event('QUEST_LOG_UPDATE'); flush()
            assert(panel.rows[1].entry.questID==19 and panel.page==2 and GameTooltip:GetText()=='Patrol 19')
            zone='Desert'
            event('ZONE_CHANGED_NEW_AREA'); flush()
            assert(panel.page==1 and panel.rows[1].entry.questID==20 and not panel.rows[2]:IsShown())
            assert(not panel.personal and panel.query=='patrol' and panel.options)
            combat=true; event('PLAYER_REGEN_DISABLED')
            quests={}; event('QUEST_REMOVED'); flush(); tick()
            assert(panel.rows[1].entry.questID==20 and panel.combatHint:IsShown())
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(panel:IsShown() and panel.query=='patrol' and panel.empty:IsShown())
            assert(not panel.rows[1]:IsShown() and panel.rows[1]:GetAttribute('macrotext1')==nil)
        """)

    def test_live_distance_order_follows_visible_view_and_defers_while_pointing(self):
        self.lua.execute("""
            boot()
            local app,picker,p=NS.app,NS.TargetPicker,NS.Proximity
            local position, sampled, reads = 0,-1,0
            p.Sample=function()
                reads=reads+1
                if sampled~=position then sampled=position; p.revision=p.revision+1; return true end
            end
            NS.PickerModel.Quests=function()
                local names=sampled==0 and {'Bear','Wolf'} or {'Wolf','Bear'}
                local den={questID=1,title='Den',name=names[1],nameList=names,names={Bear=true,Wolf=true},refs={}}
                local river={questID=2,title='River',name='Otter',nameList={'Otter'},names={Otter=true},refs={}}
                return sampled==0 and {den,river} or {river,den}
            end
            tick(); assert(reads==0)
            picker.Toggle(app)
            local panel=picker.frame
            panel.rows[1].arrow.scripts.OnClick()
            panel.rows[2].mouseOver=true
            position=1; tick()
            assert(sampled==1 and reads==2 and panel.rows[1].entry.questID==1)
            assert(panel.rows[2].entry.name=='Bear' and panel.rows[1].entry.nameList[1]=='Bear')
            panel.rows[2].mouseOver=false
            tick()
            assert(panel.rows[1].entry.questID==2 and panel.rows[2].entry.questID==1)
            assert(panel.rows[3].entry.name=='Wolf' and panel.expanded[1])
            panel.personalTab.scripts.OnClick()
            local personalReads=reads
            position=0; tick(); assert(reads==personalReads)
            panel.questsTab.scripts.OnClick()
            assert(sampled==0 and panel.rows[1].entry.questID==1)
            combat=true; event('PLAYER_REGEN_DISABLED')
            position=1; tick(); assert(sampled==0 and panel.rows[1].entry.questID==1)
            combat=false; event('PLAYER_REGEN_ENABLED')
            assert(sampled==1 and panel.rows[1].entry.questID==2)
            panel:Hide()
            local hiddenReads=reads
            tick(); assert(reads==hiddenReads)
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
                    if method=='GetParent' then return function()
                        return frame.parent and handle(frame.parent)
                    end end
                    if method=='RunAttribute' then return function(_,key)
                        local fn=assert(loadstring(frame:GetAttribute(key)))
                        return setfenv(fn,{self=proxy,GetActionInfo=GetActionInfo})()
                    end end
                    if method=='GetFrameRef' then return function(_, key)
                        local ref=frame.refs and frame.refs[key]
                        return ref and handle(ref)
                    end end
                    if method=='GetMousePosition' then return function() return frame.mouseX or 0.5,frame.mouseY or 0.5 end end
                    if method=='SetBindingClick' then return function(_, _, key, name)
                        frame.bound={key,name}
                        frame.shortcuts=frame.shortcuts or {}
                        frame.shortcuts[key]=name
                    end end
                    if method=='ClearBindings' then return function() frame.bound,frame.shortcuts=nil,nil end end
                    if method=='CallMethod' then return function(_, name, ...) frame[name](frame,...) end end
                    return function(_, ...)
                        if method=='SetPoint' or method=='ClearAllPoints' or method=='Show' or method=='Hide' or method=='SetAttribute' then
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
                        name=event=='OnAttributeChanged' and mouse or nil,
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

    def test_layout_directions_on_buttons_and_cursor_before_and_during_combat(self):
        self.install_secure_clicks()
        self.lua.execute("""
            QuestTargetsDB={pickerOpenDown=true,pickerOpenLeft=true}
            boot()
            local app,picker=NS.app,NS.TargetPicker
            local panel,screen=picker.frame,QuestTargetsOpenPicker
            screen:SetSize(1920,1080)
            assert(panel.clampedToScreen)
            local master=NS.UI.master
            local arrow
            for _,f in ipairs(frames) do
                if f.parent==master and f.pickerBound then arrow=f end
            end
            assert(arrow)
            local function check(expected,relative)
                if not combat then
                    picker.Toggle(app,arrow)
                    assert(panel.point[1]==expected and panel.point[3]==relative, 'normal '..expected)
                    assert(panel.point[2]==(expected=='CENTER' and UIParent or master),'wrong picker anchor')
                    picker.Toggle(app,arrow)
                end
                press(arrow)
                assert(panel:IsShown() and panel.point[1]==expected and panel.point[3]==relative,'secure '..expected)
                press(arrow)
            end
            local function cursor(expected)
                if not combat then
                    cursorX,cursorY=screen.mouseX*1920,screen.mouseY*1080
                    picker.Toggle(app)
                    assert(panel.point[1]==expected,'cursor '..expected)
                    picker.Toggle(app)
                end
                press(screen)
                assert(panel:IsShown() and panel.point[1]==expected,'secure cursor '..expected)
                press(screen)
            end
            for _,direction in ipairs({'down','left','right'}) do
                app.db.masterOrientation=direction=='down' and 'horizontal' or 'vertical'
                if direction=='right' then
                    app.db.pickerOpenLeft,app.db.pickerOpenRight=false,true
                end
                picker.Prepare(app)
                assert(panel:GetAttribute('qtDirection')==direction, direction)
                master:SetScale(0.75)
                for _,locked in ipairs({false,true}) do
                    combat=locked
                    master.left,master.top=620,700
                    screen.mouseX,screen.mouseY=0.5,0.5
                    if direction=='down' then
                        check('TOPLEFT','BOTTOMLEFT')
                        cursor('TOPLEFT')
                        master.top=45;screen.mouseY=0.01
                        check('BOTTOMLEFT','TOPLEFT')
                        cursor('BOTTOMLEFT')
                    elseif direction=='left' then
                        check('TOPRIGHT','TOPLEFT')
                        cursor('TOPRIGHT')
                        master.left=300;screen.mouseX=0.01 -- only 225 UI units left
                        check('TOPLEFT','TOPRIGHT')
                        cursor('TOPLEFT')
                    else
                        -- Prefer right even when both sides have room.
                        check('TOPLEFT','TOPRIGHT')
                        cursor('TOPLEFT')
                        master.left=0;screen.mouseX=0
                        check('TOPLEFT','TOPRIGHT')
                        cursor('TOPLEFT')
                        master.left=2460;screen.mouseX=0.99
                        check('TOPRIGHT','TOPLEFT')
                        cursor('TOPRIGHT')
                    end
                    master.GetRect=function() return nil end
                    check('CENTER','CENTER')
                    master.GetRect=nil
                end
                combat=false
            end
        """)

    def test_master_tab_reacts_to_direction_drag_and_combat_recovery(self):
        self.install_secure_clicks()
        self.lua.execute("""
            QuestTargetsDB={pickerOpenDown=true,pickerOpenRight=true,showPickerMacroArrow=false}
            boot()
            local app,picker,master=NS.app,NS.TargetPicker,NS.UI.master
            local arrow=assert(NS.PickerLaunchers.TutorialArrow(app,'master'))
            master.left,master.top=620,700
            NS.PickerLaunchers.LayoutMaster()
            assert(arrow.point[3]=='BOTTOM' and arrow.point[5]<0 and master.clampTop==0)
            app.db.masterOrientation='vertical'
            picker.SyncDirection(app)
            assert(arrow.point[3]=='RIGHT' and arrow.point[4]>0 and arrow:GetHeight()==2*arrow:GetWidth())
            master.left=1880
            master.moving,master.pendingStop=true,true
            NS.UI.StopMaster(app)
            assert(arrow.point[3]=='LEFT' and arrow.point[4]<0)
            combat=true
            master.left=0
            event('UI_SCALE_CHANGED')
            assert(arrow.point[3]=='LEFT')
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(arrow.point[3]=='RIGHT')
            -- Incomplete geometry must not break setup or the next layout pass.
            master.GetRect=function() return nil end
            NS.PickerLaunchers.LayoutMaster()
            master.GetRect=nil
            master.left=1920-274-master:GetWidth()
            event('DISPLAY_SIZE_CHANGED')
            assert(arrow.point[1]=='RIGHT' and arrow.point[3]=='RIGHT' and arrow:GetAttribute('qtTabSpace')==0)
        """)

    def test_launcher_hitbox_art_and_panel_follow_each_action_bar(self):
        self.install_secure_clicks()
        self.lua.execute("""
            QuestTargetsDB={pickerOpenDown=true,pickerOpenLeft=true,
                showPickerMacroArrow=true,masterMacroEnabled=true}
            function GetActionInfo(slot) if slot==1 or slot==13 then return 'macro',121 end end
            NS.MasterMacro.OwnedIndex=function() return 121 end
            local function slot(name,id,x,y)
                local button=CreateFrame('Button',name,UIParent,'SecureActionButtonTemplate')
                button:SetSize(36,36)
                button.left,button.top=x,y
                button.GetPagedID=function() return id end
                return button
            end
            local h=slot('ActionButton1',1,420,700)
            slot('ActionButton2',2,460,700)
            local v=slot('MultiBarLeftButton1',13,950,700)
            local second=slot('MultiBarLeftButton2',14,950,660)
            boot()
            local app,picker=NS.app,NS.TargetPicker
            local panel=picker.frame
            QuestTargetsOpenPicker:SetSize(1920,1080)
            local function arrowFor(owner)
                for _,f in ipairs(frames) do
                    if f.parent==owner and f.pickerBound then return f end
                end
            end
            local function art(arrow,coords)
                for _,region in ipairs({arrow:GetNormalTexture(),arrow:GetPushedTexture(),arrow:GetHighlightTexture()}) do
                    assert(table.concat(region.texCoords,',')==coords, 'wrong chevron direction')
                end
            end
            local function check(owner,edge,point,x,y,coords,reverse,menuEdge)
                local arrow=assert(arrowFor(owner))
                local a=arrow.point
                assert(a[2]==owner and a[3]==edge and a[1]==point and a[4]==x and a[5]==y, 'wrong tab edge '..edge)
                assert((x==0 and arrow:GetWidth()==2*arrow:GetHeight()) or
                       (y==0 and arrow:GetHeight()==2*arrow:GetWidth()))
                art(arrow,coords)
                press(arrow)
                assert(panel:IsShown() and panel.point[3]==menuEdge)
                local offset=math.abs(panel.point[x==0 and 5 or 4])
                assert(offset>=(point==edge and 3 or 3+12*owner:GetEffectiveScale()),'picker covers the tab')
                NS.PickerLaunchers.SetExpanded(true)
                art(arrow,reverse)
                assert(arrow.point==a)
                press(arrow)
                NS.PickerLaunchers.SetExpanded(false)
                art(arrow,coords)
            end
            local up,down='0,1,0,1','0,1,1,0'
            local left,right='1,0,0,0,1,1,0,1','0,1,1,1,0,0,1,0'
            check(h,'BOTTOM','TOP',0,-3,down,up,'BOTTOMLEFT')
            check(v,'LEFT','RIGHT',-3,0,left,right,'TOPLEFT')
            app.db.pickerOpenLeft,app.db.pickerOpenRight=false,true
            picker.SyncDirection(app)
            check(v,'RIGHT','LEFT',3,0,right,left,'TOPRIGHT')
            -- A neighboring slot only blocks the outer tab, not the chosen side.
            local blocker=slot('MultiBarRightButton1',25,1978,1400)
            blocker:SetScale(0.5)
            event('UI_SCALE_CHANGED'); flush()
            check(v,'RIGHT','RIGHT',-3,0,right,left,'TOPRIGHT')
            blocker:Hide()
            v.left,second.left=1860,1860
            h.top,ActionButton2.top=40,40
            event('DISPLAY_SIZE_CHANGED'); flush()
            check(h,'TOP','BOTTOM',0,3,up,down,'TOPLEFT')
            check(v,'LEFT','RIGHT',-3,0,left,right,'TOPLEFT')
            v.left,second.left=300,300
            app.db.pickerOpenRight=false
            picker.SyncDirection(app)
            event('ACTIONBAR_SLOT_CHANGED'); flush()
            check(v,'RIGHT','LEFT',3,0,right,left,'TOPRIGHT')
        """)

    def test_bartender_uses_each_live_bar_layout_independently_of_next(self):
        self.install_secure_clicks()
        self.lua.execute("""
            QuestTargetsDB={masterOrientation='horizontal',pickerOpenDown=true,pickerOpenRight=true,
                showPickerMacroArrow=true,masterMacroEnabled=true}
            local slots={[1]=121,[13]=121}
            function GetActionInfo(slot) return 'macro',slots[slot] end
            NS.MasterMacro.OwnedIndex=function() return 121 end
            boot()
            local app,picker=NS.app,NS.TargetPicker
            QuestTargetsOpenPicker:SetSize(1920,1080)
            local panel=picker.frame
            local function bartender(id,width,height)
                local bar=CreateFrame('Frame','BT4Bar'..id,UIParent,'SecureHandlerStateTemplate')
                -- BT4 4.19.3 uses a 1x1 anchor. Its GetSize returns the layout dimensions.
                bar:SetSize(1,1)
                function bar:GetSize() return self.w,self.h end
                function bar:UpdateButtonLayout(w,h) self.w,self.h=w,h end
                function bar:SavePosition() end
                function bar:LoadPosition() end
                bar:UpdateButtonLayout(width,height)
                local slot=(id-1)*12+1
                local button=CreateFrame('Button','BT4Button'..slot,bar,'SecureActionButtonTemplate')
                function button:GetName() return 'BT4Button'..slot end
                button:SetSize(36,36)
                button:SetScale(0.75)
                button.left,button.top=15,850
                button:SetAttribute('type','action')
                button:SetAttribute('action',slot)
                return bar,button
            end
            local vertical,a=bartender(1,44,462)
            local horizontal,b=bartender(2,462,44)
            local lab={GetAllButtons=function() return {[a]=true,[b]=true} end,
                RegisterCallback=function() end}
            local prior=LibStub
            LibStub=setmetatable({GetLibrary=function(_,name)
                if name=='LibActionButton-1.0' then return lab end
            end},{__call=function(_,...) return prior(...) end})
            event('ADDON_LOADED','Bartender4'); flush()
            local function arrowFor(owner)
                for _,frame in ipairs(frames) do
                    if frame.parent==owner and frame.pickerBound then return frame end
                end
            end
            local function check(owner,point,relative)
                local arrow=assert(arrowFor(owner))
                assert(arrow:IsVisible())
                local edge=relative=='BOTTOMLEFT' and 'BOTTOM' or relative=='TOPRIGHT' and 'RIGHT' or 'LEFT'
                assert(arrow.point[3]==edge,'wrong Bartender tab edge '..edge)
                if not combat then
                    picker.Toggle(app,arrow)
                    assert(panel.point[1]==point and panel.point[2]==owner and panel.point[3]==relative,
                        'normal '..tostring(panel.point[3])..' expected '..relative)
                    picker.Toggle(app,arrow)
                end
                press(arrow)
                assert(panel:IsShown() and panel.point[1]==point and panel.point[3]==relative,
                    'secure '..tostring(panel.point[3])..' expected '..relative)
                local gap=3+arrow:GetAttribute('qtTabSpace')*owner:GetEffectiveScale()
                assert(math.abs(panel.point[edge=='BOTTOM' and 5 or 4])==gap,'scaled secure tab clearance')
                press(arrow)
                assert(not panel:IsShown())
            end
            check(a,'TOPLEFT','TOPRIGHT')
            check(b,'TOPLEFT','BOTTOMLEFT')
            a.left=2380 -- scaled button close to the right edge
            vertical:SavePosition()
            check(a,'TOPRIGHT','TOPLEFT')
            a.left=520
            vertical:LoadPosition()
            assert(panel:GetAttribute('qtDirection')=='down')
            horizontal:UpdateButtonLayout(44,462)
            combat=true
            check(b,'TOPLEFT','TOPRIGHT') -- first click after a layout change, no timer
            check(a,'TOPLEFT','TOPRIGHT')
            local arrow=arrowFor(a)
            a.attributes.action=25
            a.scripts.OnAttributeChanged(a,'action',25)
            assert(not arrow:IsShown())
            press(arrow)
            assert(not panel:IsShown())
            slots[25]=121
            a.scripts.OnAttributeChanged(a,'pressAndHoldAction',false)
            check(a,'TOPLEFT','TOPRIGHT')
            -- A layout notification in combat cannot rewrite a protected attribute.
            horizontal:UpdateButtonLayout(462,44)
            check(b,'TOPLEFT','TOPRIGHT')
            combat=false; event('PLAYER_REGEN_ENABLED'); flush()
            check(b,'TOPLEFT','BOTTOMLEFT')
            app.db.masterOrientation='vertical'
            app.db.pickerOpenLeft,app.db.pickerOpenRight=true,false
            picker.SyncDirection(app)
            check(a,'TOPRIGHT','TOPLEFT')
            check(b,'TOPLEFT','BOTTOMLEFT')
            app.db.masterOrientation='horizontal'
            picker.SyncDirection(app)
            vertical:UpdateButtonLayout(44,44) -- a single slot inherits the Next! preference
            check(a,'TOPLEFT','BOTTOMLEFT')
            vertical:UpdateButtonLayout(44,462)
            check(a,'TOPRIGHT','TOPLEFT')
            vertical:UpdateButtonLayout(nil,462)
            check(a,'TOPLEFT','BOTTOMLEFT')
            app.db.showPickerMacroArrow=false
            NS.PickerLaunchers.Sync(app)
            assert(not arrow:IsShown())
            vertical:UpdateButtonLayout(44,462)
            assert(not arrow:GetAttribute('qtDirectionKey'))
            app.db.showPickerMacroArrow=true
            NS.PickerLaunchers.Sync(app)
            check(a,'TOPRIGHT','TOPLEFT')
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
            assert(panel:IsShown() and panel.bound[1]=='ESCAPE')
            press(QuestTargetsClosePicker)
            assert(not panel:IsShown() and not panel.bound)
            assert(row:GetAttribute('macrotext1')==macro)
        """)

    def test_tutorial_quests_use_only_self_targeting_and_restore_real_selection(self):
        self.install_secure_clicks()
        self.lua.execute("""
            QuestTargetsDB={myTargets={'Silver Fox'}}
            boot()
            local app, picker=NS.app,NS.TargetPicker
            local panel=picker.frame
            press(QuestTargetsOpenPicker)
            panel.personalTab:GetScript('OnClick')()
            assert(panel.personal and panel.rows[1].entry.name=='Silver Fox')
            press(QuestTargetsClosePicker)

            local realModel, realPrepare, realRecord=NS.PickerModel.Quests,NS.Core.PrepareQuestRowClick,NS.Core.RecordClickResult
            local function unexpected() error('practice used live target handling') end
            NS.PickerModel.Quests,NS.Core.PrepareQuestRowClick,NS.Core.RecordClickResult=unexpected,unexpected,unexpected
            local visible, clicks={},0
            NS.Tutorial.PickerVisibilityChanged=function(shown)
                assert(shown==panel:IsShown() and panel.rows[1].entry.tutorial)
                visible[#visible+1]=tostring(shown)
            end
            NS.Tutorial.PracticeClicked=function() clicks=clicks+1 end
            app.tutorialPicker=true
            picker.RefreshTutorial(app)
            assert(not panel:IsShown() and #visible==0)
            press(QuestTargetsOpenPicker)
            assert(table.concat(visible,',')=='true' and panel.bound[1]=='ESCAPE')
            for i,key in ipairs({'tutorialQuestCatch','tutorialQuestSplash'}) do
                local row=panel.rows[i]
                assert(row:IsVisible() and row.entry.tutorial and not row.entry.questID)
                assert(row.caption:GetText()==NS.L(key) and row:GetAttribute('type1')=='macro')
                assert(row:GetAttribute('macrotext1')=='/target [nocombat] player')
                assert(not row.arrow:IsVisible() and not row.save:IsVisible() and not row.remove:IsVisible())
                row:GetScript('PostClick')(row,'RightButton',false)
                row:GetScript('PostClick')(row,'LeftButton',true)
                press(row)
                assert(clicks==i and not panel.selection and panel:IsShown())
            end
            for i=3,#panel.rows do
                assert(not panel.rows[i]:IsShown() and not panel.rows[i]:GetAttribute('macrotext1'))
            end
            for _,button in ipairs({panel.personalTab,panel.optionsButton,panel.byName,panel.current,panel.rows[1].save}) do
                button:GetScript('OnClick')()
            end
            assert(not panel.personal and not panel.options and app.db.myTargets[1]=='Silver Fox' and #app.db.myTargets==1)
            app.tutorialMarkMacro='/target [nocombat] player\\n/tm [@player,nocombat] !3'
            picker.RefreshTutorial(app)
            picker.Prepare(app)
            picker.PersonalChanged(app)
            assert(panel:IsShown() and table.concat(visible,',')=='true')
            for i=1,2 do assert(panel.rows[i]:GetAttribute('macrotext1')==app.tutorialMarkMacro) end
            combat=true
            event('PLAYER_REGEN_DISABLED')
            picker.RefreshTutorial(app)
            press(panel.rows[2])
            assert(clicks==2 and not panel.selection)
            press(QuestTargetsClosePicker)
            press(QuestTargetsOpenPicker)
            assert(table.concat(visible,',')=='true,false,true')
            combat=false
            event('PLAYER_REGEN_ENABLED')
            assert(panel:IsShown() and panel.rows[1].entry.tutorial)
            NS.Tutorial.PickerVisibilityChanged=nil
            NS.PickerModel.Quests,NS.Core.PrepareQuestRowClick,NS.Core.RecordClickResult=realModel,realPrepare,realRecord
            app.tutorialPicker, app.tutorialMarkMacro=nil,nil
            picker.RefreshTutorial(app)
            assert(panel:IsShown() and panel.personal and panel.rows[1].entry.name=='Silver Fox')
            assert(not panel.rows[1].entry.tutorial and not app.db.focusQuestID)
            assert(panel.rows[1]:GetAttribute('macrotext1'):find('/targetexact Silver Fox',1,true))
            panel.questsTab:GetScript('OnClick')()
            assert(panel.rows[1].entry.questID==1)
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
            assert(panel:IsShown() and not app.db.focusQuestID)
            press(QuestTargetsClosePicker)
            assert(not panel:IsShown())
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
            units.target = {name='Silver Fox'}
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
            units.target = {name=panel.rows[1].entry.name}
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
