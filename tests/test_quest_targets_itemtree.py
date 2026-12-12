import unittest
import test_quest_targets as addon
import test_quest_targets_proximity as proximity


class ItemTreeTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp
    database = addon.QuestTargetsTests.database

    def test_import_full_sources_and_rotate_only_local_action_bar_targets(self):
        proximity.ProximityTests.spatial(self)
        self.lua.execute('''
            local zone='Elwynn Forest'
            function GetRealZoneText() return zone end
            C_Map.GetAreaInfo=function(id) return id==215 and 'Other zone' or 'Elwynn Forest' end
            local frame=CreateFrame('Frame',nil,UIParent)
            local function row(name, place)
                return {kind='row',depth=1,node={kind='npc',name=name},source={type='Drop',zone=place}}
            end
            local rows={row('Bloodhound Runt','Other zone')}
            for i=2,27 do rows[i]=row('Remote Wolf '..i,'Other zone') end
            rows[28]=row('Young Wolf')
            for i=29,31 do rows[i]=row('Local Wolf '..i,'Elwynn Forest') end
            local options={showPredicted=true,filter='drops'}
            ItemTree={UI={Frame={frame=frame,rootKey='item:2672',View=function() return 'sources' end},
                Tree={pane=frame,rows={rows[1]},vm={opts=options},
                    RowPlaceGroups=function(entry)
                        if entry==rows[28] then
                            return {{zone='Elwynn Forest',points={{map=1411,x=50,y=50}}}}
                        end
                    end}},
                ViewModel={New=function(key, view, opts)
                    assert(key=='item:2672' and view=='sources' and opts.showPredicted and not opts.filter)
                    assert(options.filter=='drops')
                    local expanded
                    return {SetSearching=function(_, value) expanded=value end,
                        Rows=function() assert(expanded); return rows end}
                end}}
            boot()
            local macro
            MAX_ACCOUNT_MACROS=120
            function GetMacroIndexByName() return macro and 121 or 0 end
            function GetMacroBody() return macro end
            function CreateMacro(_, _, body) macro=body; return 121 end
            function EditMacro(_, _, _, body) assert(not combat); macro=body; return 121 end
            NS.ItemTree.Import(NS.app)
            local target=NS.ItemTree.target
            assert(#NS.app.db.itemTreeTargets==31 and #target.entry.nameList==4)
            assert(macro:match('/targetexact [^ ]+ ([^\\n]+)')=='Young Wolf', macro)
            assert(not macro:find('Bloodhound Runt',1,true))
            assert(not NS.UI.master.entry.names['Bloodhound Runt'])
            target.scripts.OnEnter(target)
            assert(table.concat(GameTooltip.lines,'|'):find('Young Wolf',1,true))
            assert(not table.concat(GameTooltip.lines,'|'):find('Bloodhound Runt',1,true))
            local visited={}
            local function click()
                for name in macro:gmatch('/targetexact [^ ]+ ([^\\n]+)') do visited[name]=true end
                SlashCmdList.QUESTTARGETSMASTER(assert(macro:match('/nxt (i %d+)')))
                flush()
            end
            local initial=macro
            click()
            assert(macro~=initial, 'A missed click must advance without a target event')
            for _=1,4 do click() end
            for i=29,31 do assert(visited['Local Wolf '..i]) end
            units.target={name='Young Wolf'}
            click()
            assert(macro=='/stopmacro [harm,nodead]', macro)
            units.target=nil
            zone='Other zone'; event('ZONE_CHANGED_NEW_AREA'); flush()
            assert(#NS.app.db.itemTreeTargets==31 and #target.entry.nameList==27)
            assert(macro:find('Bloodhound Runt',1,true) and not macro:find('Young Wolf',1,true))
            zone='Unknown zone'; event('ZONE_CHANGED_NEW_AREA'); flush()
            assert(not target.entry and macro=='/stopmacro')
        ''')

    def test_import_uses_itemtree_instance_for_missing_spawn_maps(self):
        self.lua.execute('''
            boot()
            local frame=CreateFrame('Frame',nil,UIParent)
            local row={kind='row',depth=1,node={kind='npc',key='npc:299',name='Young Wolf'},
                source={type='Drop'}}
            local function groups()
                return {
                    {areaId=12,points={{x=25,y=75},{map=1426,x=50,y=12.5}}},
                    {areaId=99999,points={{x=10,y=20}}},
                }
            end
            local module, lookups={}, {}
            local instance={source={zm={[12]=1429}}}
            function module.PageCreatureId(key)
                if key=='npc:299' then return 299 end
            end
            function module.MapOf(source, areaId)
                return source.zm and source.zm[areaId]
            end
            function instance:MapOf(areaId)
                lookups[areaId]=self
                return module.MapOf(self.source,areaId)
            end
            ItemTree={EraSources=module,eraSources=instance,
                UI={Frame={frame=frame,rootKey='item:2672',View=function() return 'sources' end},
                    Tree={pane=frame,rows={row},RowPlaceGroups=groups}}}

            NS.ItemTree.Import(NS.app)
            local mob=NS.app.db.itemTreeTargets[1]
            assert(mob.ids[299], 'creature ID must come from the module')
            assert(lookups[12]==instance and lookups[99999]==instance, 'expected original area IDs on the instance')
            assert(#mob.points==2, 'skip only the unmappable spawn')
            local fallback, explicit=mob.points[1], mob.points[2]
            assert(fallback.map==1429 and fallback.x==0.25 and fallback.y==0.75)
            assert(explicit.map==1426 and explicit.x==0.5 and explicit.y==0.125)
        ''')

    def test_import_ranks_current_zone_then_spawn_distance_without_a_macro_slot(self):
        proximity.ProximityTests.spatial(self)
        self.lua.execute('''
            C_Map.GetAreaInfo=function(area) return area==215 and 'Local zone' or 'Far zone' end
            function GetRealZoneText() return 'Local zone' end
            boot()
            local frame=CreateFrame('Frame',nil,UIParent)
            local function row(id, name, zone)
                return {kind='row',depth=1,node={kind='npc',id=id,name=name},source={type='Drop',zone=zone}}
            end
            ItemTree={UI={Frame={frame=frame,rootKey='item:2673',View=function() return 'sources' end},
                Tree={pane=frame,rows={row(nil,'AAA outside zone','Far zone'),
                    row(11,'Distant wolf','Local zone'),row(10,'Close wolf','Local zone')}}}}
            NS.ItemTree.Import(NS.app)
            local target=NS.ItemTree.target
            target.scripts.PreClick(target,'LeftButton',false)
            assert(table.concat(target.entry.nameList,'|')=='Waldwolf|Junger Waldwolf')
            assert(#NS.app.db.itemTreeTargets==3)
            assert(NS.Proximity.Distance('Waldwolf') < NS.Proximity.Distance('Junger Waldwolf'))
            px=0.7
            target.scripts.PreClick(target,'LeftButton',false)
            assert(target.entry.nameList[1]=='Junger Waldwolf')
        ''')

    def test_hotkeys_disabled_until_itemtree_is_loaded(self):
        self.lua.execute('''
            local loaded=false
            C_AddOns={IsAddOnLoaded=function(name) return name=='ItemTree' and loaded end}
            boot()
            NS.UI.Settings(NS.app)
            local panel=NS.UI.settings
            assert(panel.itemTreeHotkey.enabled==false and panel.itemTreeHotkey2.enabled==false)
            assert(panel.itemTreeHotkeyAction.textColor[1]==0.5)
            loaded=true
            NS.UI.UpdateSettings(NS.app)
            assert(panel.itemTreeHotkey.enabled and panel.itemTreeHotkey2.enabled)
            assert(panel.itemTreeHotkeyAction.textColor[1]==1)
        ''')

    def test_import_current_mob_drops_and_assign_key(self):
        self.lua.execute('''
            function GetRealZoneText() return 'Local zone' end
            QuestTargetsDB={showTooltips=false}; boot()
            local frame=CreateFrame('Frame',nil,UIParent)
            local pane=CreateFrame('Frame',nil,frame)
            local function row(name, source, depth)
                return {kind='row',depth=depth or 1,node={kind='npc',name=name},source={type=source,zone='Local zone'}}
            end
            ItemTree={UI={Frame={frame=frame,rootKey='item:2673',View=function() return 'sources' end},
                Tree={pane=pane,rows={row('Kojote','Drop'),row('Kojote','Drop'),
                    row('Other mob','Drop',2),row('Vendor','Vendor'),row('Kojotenrudelanführer','Drop')}}}}
            local macro
            MAX_ACCOUNT_MACROS=120
            local macroIndex=121
            function GetMacroIndexByName(name) assert(name=='ItemTree Mobs'); return macro and macroIndex or 0 end
            function GetMacroBody() return macro and (macro:gsub('\\n','\\r\\n')..'\\r\\n') end
            function CreateMacro(name, icon, body, character)
                assert(name=='ItemTree Mobs' and character and not combat); macro=body; return 1
            end
            function EditMacro(index, name, icon, body) assert(not combat); macro=body; return 1 end
            NS.ItemTree.Sync(NS.app)
            local button=NS.ItemTree.button
            assert(button:IsShown() and button.parent==frame)
            button.scripts.OnClick()
            assert(macro:find('Kojote',1,true) and macro:find('Kojotenrudelanführer',1,true))
            assert(NS.UI.master.entry.names.Kojote)
            assert(macro:match('^/stopmacro %[combat,harm,nodead%]'))
            units.target={name='Unrelated wolf'}
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(macro:find('/cleartarget [harm,nodead]',1,true))
            units.target={name='Kojote'}
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(macro:match('^/stopmacro %[harm,nodead%]'))
            combat=true
            units.target={name='Unrelated wolf'}
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(macro:match('^/stopmacro %[harm,nodead%]'))
            combat=false
            units.target=nil
            event('PLAYER_TARGET_CHANGED'); flush()
            assert(macro:match('^/stopmacro %[combat,harm,nodead%]'))
            assert(macro:find('/tm [exists,harm,nodead] !8',1,true))
            NS.app.db.markerIcon=3
            NS.ItemTree.Sync(NS.app)
            assert(macro:find('/tm [exists,harm,nodead] !3',1,true))
            NS.app.db.autoMark=false
            NS.ItemTree.Sync(NS.app)
            assert(not macro:find('/tm ',1,true))
            macro=macro:gsub('^/stopmacro %[combat,harm,nodead%]', '/cleartarget')
            NS.app.db.itemTreeMacroBody=macro
            NS.ItemTree.Sync(NS.app)
            assert(macro:match('^/stopmacro %[combat,harm,nodead%]'))
            assert(not macro:find('Other mob',1,true) and not macro:find('Vendor',1,true))
            assert(#macro<=255 and NS.ItemTree.target.attributes.macro1==nil)
            local rows={}
            for i=1,8 do rows[i]=row('Wolf number '..i,'Drop') end
            ItemTree.UI.Tree.rows=rows
            button.scripts.OnClick()
            local target=NS.ItemTree.target
            assert(#target.entry.nameList==8 and target.attributes.macro1==nil)
            GameTooltip:Hide()
            target.scripts.OnEnter(target)
            assert(not GameTooltip:IsShown())
            NS.app.db.showTooltips=true
            target.scripts.OnEnter(target)
            assert(GameTooltip:IsShown() and #GameTooltip.lines==9)
            for i=1,8 do assert(GameTooltip.lines[i+1]==target.entry.nameList[i]) end
            target.scripts.OnLeave(target)
            target.scripts.PreClick(target,'LeftButton',false)
            assert(target.attributes.macrotext1:find('Wolf number 1',1,true))
            target.scripts.PostClick(target,'LeftButton',false)
            target.scripts.PreClick(target,'LeftButton',false)
            assert(not target.attributes.macrotext1:find('Wolf number 1',1,true))
            target.scripts.PostClick(target,'LeftButton',false)
            local visited={}
            for _=1,8 do
                target.scripts.PreClick(target,'LeftButton',false)
                for name in target.attributes.macrotext1:gmatch('/targetexact %[noexists%] ([^\\n]+)') do
                    visited[name]=true
                end
                target.scripts.PostClick(target,'LeftButton',false)
            end
            for i=1,8 do assert(visited['Wolf number '..i]) end
            plate('Wolf number 8')
            target.scripts.PreClick(target,'LeftButton',false)
            assert(target.attributes.macrotext1:find('/targetexact [nocombat] Wolf number 8',1,true))
            target.scripts.PostClick(target,'LeftButton',false)
            NS.UI.Settings(NS.app)
            local key=NS.UI.settings.itemTreeHotkey
            key.scripts.OnClick(key)
            key.scripts.OnKeyDown(key,'F9')
            assert(GetBindingAction('F9')=='CLICK QuestTargetsItemTree:LeftButton')
            local enabledMacro=macro
            NS.app.db.itemTreeButton=false
            NS.ItemTree.Sync(NS.app)
            assert(target:IsShown() and target:GetAlpha()==0 and macro==enabledMacro)
            NS.app.db.itemTreeIntegration=false
            NS.ItemTree.Sync(NS.app)
            assert(macro=='/stopmacro' and not target:GetAttribute('macrotext1'))
            NS.app.db.itemTreeIntegration=true
            NS.ItemTree.Sync(NS.app)
            assert(macro:gsub('/nxt i %d+', '')==enabledMacro:gsub('/nxt i %d+', '')
                and target:GetAttribute('macrotext1'))
            ItemTree.UI.Tree.rows={row('New mob','Drop')}
            combat=true; button.scripts.OnClick(); combat=false
            assert(not macro:find('New mob',1,true) and #target.entry.nameList==8)
            macro='/cleartarget\\n/targetexact [noexists][dead][help] Kojote\\n/cleartarget [dead][help]'
            NS.app.db.itemTreeMacroBody=nil
            macroIndex=1
            button.scripts.OnClick()
            assert(macro:find('Kojote',1,true))
            assert(target.entry.nameList[1]=='New mob')
            target.scripts.OnEnter(target)
            assert(#GameTooltip.lines==2 and GameTooltip.lines[2]=='New mob')
            target.scripts.OnLeave(target)
            macroIndex=121
            button.scripts.OnClick()
            assert(macro:find('New mob',1,true) and not macro:find('Kojote',1,true))
            C_Ping={SendMacroPing=function() error('Ping must run in the secure macro') end}
            SLASH_PING1='/신호'
            NS.app.db.targetFeedback.itemTree=3
            local previous='/cleartarget\\n/targetexact [noexists][dead][help] Kojote\\n/cleartarget [dead][help]'
            for _, alias in ipairs({'/ping', '/신호'}) do
                NS.app.db.itemTreeMacroBody=nil
                macro=previous..'\\n'..alias..' [@target,exists,harm,nodead]'
                button.scripts.OnClick()
                assert(macro:find('New mob',1,true) and not macro:find('Kojote',1,true))
                assert(#macro<=255 and macro:find('/신호 [@target,exists,harm,nodead]',1,true))
            end
            local edited=macro..'\\n/say my own text'
            NS.app.db.itemTreeMacroBody=nil
            macro=edited
            button.scripts.OnClick()
            NS.ItemTree.Sync(NS.app)
            assert(macro==edited and NS.ItemTree.target.attributes.macro1==nil)
            ItemTree.UI.Frame.View=function() return 'uses' end
            NS.ItemTree.Sync(NS.app)
            assert(not button:IsShown())
        ''')
