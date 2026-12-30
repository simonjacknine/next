"""E07 cross-repository checks using the actual Core and product TOCs in Lua 5.1."""
from argparse import ArgumentParser
from pathlib import Path
from types import SimpleNamespace

from guide_pair import CATALOG, product
from pilot_pair import client, connect, load_core, MasterMacroTests, plugin


HOSTS = r"""
local loaded={RareScanner=true,SilverDragon=true,ItemTree=true}
C_AddOns={IsAddOnLoaded=function(k) return loaded[k],loaded[k] end}
map=20
menus,scans,models=0,0,0
function GetRealZoneText() return "Elwynn" end
function CreateVector2D(x,y) return {x=x,y=y} end
C_Map={
    GetBestMapForUnit=function() return map end,
    GetMapArtID=function(m) return m end,
    GetWorldPosFromMapPos=function(m,p) return 1, {x=p.x*1000,y=p.y*1000} end,
    GetPlayerMapPosition=function() return {x=.29,y=.5, GetXY=function() return .29,.5 end} end,
}
local indices, bodies={},{}
created,edits=0,0
function GetNumMacros() return 0,created end
function GetMacroIndexByName(name) return indices[name] or 0 end
function GetMacroBody(i) return bodies[i] end
function CreateMacro(name,icon,body,character)
    assert(not combat and not indices[name] and character and #body<=255,name)
    created=created+1
    indices[name]=120+created
    bodies[indices[name]]=body
    return indices[name]
end
function EditMacro(i,_,_,body)
    assert(not combat and bodies[i] and #body<=255)
    bodies[i]=body
    edits=edits+1
    return i
end
function macro(name) return bodies[indices[name]] end
function foreign(name) bodies[indices[name]]="/say hands off" end
local lib=LibStub
rsdb={char={overlayActive={[77]={}}},global={rare_names={deDE={[77]="Hogger"}},
    rares_found={[77]={mapID=20,coordX=.8,coordY=.5}}}}
local ace={GetAddon=function(_,name) if name=="RareScanner" then return {db=rsdb} end end}
local pins={AddMinimapIconMap=function() end}
function LibStub(k,...)
    if k=="AceAddon-3.0" then return ace end
    if k=="HereBeDragons-Pins-2.0" then return pins end
    return lib(k,...)
end
RSOverlayMixin={OnAcquired=function() end,SetInside=function() end}
RSPinMixin={OnAcquired=function() end}
RSMinimapPinMixin={OnEnter=function(self) self.tooltip=true end}
local pin=CreateFrame("Frame",nil,Minimap)
pin:SetSize(20,20)
pin.POI={isNpc=true,entityID=77,name="Hogger"}
pin.OnEnter=RSMinimapPinMixin.OnEnter
pin:SetScript("OnEnter",pin.OnEnter)
function Minimap:GetChildren() return pin end
function showRare()
    pins:AddMinimapIconMap(nil,pin)
    pin.scripts.OnEnter(pin)
    return pin
end
DropdownButtonMixin={SetupMenu=function(self,fn) self.menuGenerator=fn end}
RSWorldMapButtonMixin={SetupMenu=function(self)
    menus=menus+1
    local id=self:GetParent():GetMapID()
    DropdownButtonMixin.SetupMenu(self,function(_,root)
        local menu=root:CreateButton("|T123:14|t NPCs"):CreateButton("Filter NPCs")
        if id==30 then
            for i=1,24 do menu:CreateCheckbox("Rare "..i.." ("..(100+i)..")") end
        elseif id==20 then menu:CreateCheckbox("Hogger (77)")
        else menu:CreateCheckbox("Thistle (79)") end
        root:CreateButton("Containers")
    end)
end}
overlay={focus_id=78, IsFocused=function(self,id) return id==self.focus_id end}
SilverDragon={
    db={},GetModule=function() return overlay end,
    NameForMob=function(_,id)
        if fail then error("broken host") end
        return ({[77]="Hogger",[78]="Frostfang",[79]="Thistle"})[id]
    end,
    GetData=function(_,id)
        return {locations={[map]={id==78 and 30005000 or 80005000}}}
    end,
    GetXY=function(_,c) return math.floor(c/10000)/10000,c%10000/10000 end,
    IterateRelevantMobs=function(_,m)
        scans=scans+1
        local ids=m==20 and {77,78} or {79}
        local i=0
        return function() i=i+1;return ids[i] end
    end,
    ShouldIgnoreMob=function() return false end,
}
local frame=CreateFrame("Frame",nil,UIParent)
local function row(name,zone)
    return {kind="row",depth=1,node={kind="npc",name=name,id=990},
        source={type="Drop",zone=zone}}
end
rows={row("Golem","Elwynn"),row("Boar","Westfall")}
ItemTree={UI={Frame={frame=frame,rootKey="item:1",View=function() return "sources" end},
    Tree={pane=frame,rows={rows[1]},vm={opts={filter="text"}},
    RowPlaceGroups=function(row)
        if row.source.zone~="Elwynn" then return {} end
        return {{zone="Elwynn",points={{map=20,x=25,y=50}}}}
    end}},
    ViewModel={New=function(key,mode,opts)
        models=models+1
        assert(not opts.filter)
        return {SetSearching=function() end,Rows=function() return rows end}
    end}}
function status(key) return NextConnectAPI.GetPluginStatus("jacknine.next."..key).state end
function enabled(key,on)
    assert(NextConnectAPI.SetPluginEnabled(peer.byId["jacknine.next."..key].handle,on))
    flush();flush()
end
"""


def session(args, keys, interface=16001):
    lua = client()
    MasterMacroTests.mock_macros(SimpleNamespace(lua=lua), interface)
    lua.execute(HOSTS)
    if interface != 16001:
        # The four non-Forever builds use individual icons, not SetInside areas.
        lua.execute("RSOverlayMixin.SetInside=nil")
    connect(lua, product(args.products, "connect"))
    load_core(lua, args.core)
    lua.execute('event("ADDON_LOADED","QuestTargets")')
    for key in keys:
        plugin(lua, product(args.products, key), CATALOG[key]["host"], key)
    lua.execute("""
        event("VARIABLES_LOADED");event("PLAYER_LOGIN");event("PLAYER_ENTERING_WORLD");flush();flush()
        app=NS.app
        assert(NS.UI.master.entry.names.Waldwolf)
        rare=NS.RareScanner
        farm=NS.ItemTree
        function read() return rare.SearchEntry(app) end
    """)
    return lua


def farming(args):
    lua = session(args, ["itemtree"])
    lua.execute("""
        assert(status("itemtree")=="ACTIVE",status("itemtree"))
        assert(not rare.EnabledProvider(app))
        assert(farm.Enabled(app) and models==0 and not app.db.itemTreeTargets)
        local importButton
        for _,frame in ipairs(frames) do
            if frame:GetParent()==ItemTree.UI.Frame.frame and frame.scripts.OnClick then importButton=frame end
        end
        assert(importButton and importButton:IsShown(),"ItemTree import button missing")
        local click=importButton.scripts.OnClick
        click(importButton,"LeftButton")
        assert(app.db.itemTreeTargets,status("itemtree"))
        local saved=app.db.itemTreeTargets
        assert(#saved==2 and saved[1].ids[990] and saved[1].zones.elwynn)
        assert(saved[1].points[1].x==.25)
        assert(farm.SearchEntry(app).names.Golem)
        assert(macro("ItemTree Mobs"):find("Golem"))
        local snapshot=NS.SourceRegistry.GetTargetSnapshot("farm")
        local visible=snapshot.candidates[1]
        assert(visible and visible.targetName=="Golem" and visible.intent=="farm","missing farm snapshot")
        assert(visible.provenance[1].sourceId=="jacknine.next.itemtree")
        visible.targetName="changed"
        assert(NS.SourceRegistry.GetTargetSnapshot("farm").candidates[1].targetName=="Golem")
        local old=created
        combat=true;assert(not farm.Import(app));combat=false
        assert(models==1 and app.db.itemTreeTargets==saved)
        foreign("ItemTree Mobs")
        rows[1].node.name="New Golem"
        assert(farm.Import(app))
        assert(app.db.itemTreeTargets[1].name=="New Golem" and saved[1].name=="Golem")
        assert(macro("ItemTree Mobs")=="/say hands off")
        rows={}
        local current=app.db.itemTreeTargets
        assert(not farm.Import(app) and app.db.itemTreeTargets==current)
        enabled("itemtree",false)
        assert(not farm.Enabled(app) and app.db.itemTreeIntegration==false)
        assert(not importButton:IsShown() and not farm.SearchEntry(app))
        assert(#NS.SourceRegistry.GetTargetSnapshot("farm").candidates==0)
        local stale=models
        click(importButton,"LeftButton")
        assert(models==stale)
        enabled("itemtree",true)
        assert(farm.Enabled(app) and created==old and importButton:IsShown())
        click(importButton,"LeftButton")
        assert(models==stale)
        assert(macro("ItemTree Mobs")=="/say hands off")
        assert(not NS.ConnectResources.ValidateImport({status="ready",revision=1,candidates={},
            imports={{name="Bad/target",ids={},zones={}}}}))
        assert(not NS.ConnectResources.ValidateImport({status="ready",revision=1,candidates={},
            imports={{name="Bad",ids={},zones={},points={{map=1,x=2,y=0}}}}}))
    """)
    print("Explicit imports, atomic replacement, validation and character macro ownership passed")


def dragons(args):
    lua = session(args, ["silverdragon"])
    lua.execute("""
        assert(status("silverdragon")=="ACTIVE",status("silverdragon"))
        assert(rare.EnabledProvider(app)=="SilverDragon")
        assert(read().names.Frostfang)
        app.db.rareScannerZone=false
        app.db.masterAllModules=false
        NS.TargetActions.Refresh(app)
        assert(not NS.UI.master.entry.names.Frostfang)
        local button=rare.markButton
        button.scripts.PreClick(button,"LeftButton",false)
        assert(button:GetAttribute("macrotext1"):find("Frostfang"))
        assert(read().name=="Frostfang")
        app.db.rareScannerIntegration=false;flush()
        assert(not read() and not rare.markButton:IsShown())
        app.db.rareScannerIntegration=true;flush();flush()
        assert(read().names.Frostfang)
        app.db.masterAllModules=true
        flush();flush()
        local plugin=peer.byId["jacknine.next.silverdragon"]
        local count, original=0,plugin.read
        plugin.read=function(...) count=count+1; return original(...) end
        overlay.focus_id=77
        for i=1,100 do assert(NextConnectAPI.Invalidate(plugin.handle,"focus")) end
        flush()
        assert(count==1,"reads per burst "..count)
        assert(button:GetAttribute("macrotext1"):find("Hogger"),"stale rare button after source change")
        assert(NS.UI.master.entry.names.Hogger)
        overlay.focus_id=78
        count=0
        assert(NextConnectAPI.Invalidate(plugin.handle,"focus"))
        NS.TargetActions.Refresh(app)
        assert(count==1,"reads per refresh "..count)
        assert(NS.UI.master.entry.names.Frostfang and not NS.UI.master.entry.names.Hogger)
    """)
    print("Independent SilverDragon focus, shared settings and quests-only Master passed")


def cold(args):
    lua=session(args,["rarescanner"])
    counters=lua.execute("""
        flush();flush()
        local calls,previous,projects=0,0,0
        local hits={}
        local original=NS.Proximity.MapPoint
        NS.Proximity.MapPoint=function(...)
            projects=projects+1
            return original(...)
        end
        NS.Proximity.NpcMapPoints=function(db,id,zone,normalized)
            assert(zone==30 and normalized)
            calls=calls+1
            assert(not hits[id],"duplicate spawn read")
            hits[id]=true
            return {{mapID=zone,x=.1+(id-100)/100,y=.5}}
        end
        map=30
        for n=1,3 do
            mockTime=n/60
            if n>1 then flush() end
            for i=1,4 do assert(#read().nameList==24) end
            assert(calls-previous==8,"cold reads in frame "..n.." = "..(calls-previous))
            previous=calls
        end
        flush();flush()
        local before=projects
        for n=1,100 do
            local targets=read()
            assert(#targets.nameList==24 and targets.mapPoints["Rare 24"])
        end
        assert(calls==24 and projects==before,"warm cache")
        return {calls,projects-before}
    """)
    print(f"{counters[1]} cold spawn reads in 3 frames, {counters[2]} repeated projections in 100 warm reads")


def scanner(args):
    lua=session(args,["rarescanner"])
    lua.execute("""
        assert(status("rarescanner")=="ACTIVE",status("rarescanner"))
        local pin=showRare()
        local hover=rare.button
        assert(hover and hover:IsShown() and hover:GetAttribute("macrotext1")=="/targetexact Hogger")
        assert(hover:GetParent()~=pin and not pin.protected)
        pin.centerX=700
        hover.scripts.OnUpdate(hover,.016)
        assert(hover:IsShown())
        pin.POI={isNpc=true,entityID=78,name="Frostfang"}
        hover.scripts.PreClick(hover,"LeftButton",false)
        assert(not hover:IsShown() and not hover:GetAttribute("macrotext1"))
        showRare()
        assert(hover:GetAttribute("macrotext1")=="/targetexact Frostfang")
        combat=true;event("PLAYER_REGEN_DISABLED")
        enabled("rarescanner",false)
        combat=false;event("PLAYER_REGEN_ENABLED");flush();flush()
        assert(not read() and not hover:IsShown())
        showRare()
        assert(not hover:IsShown())
        enabled("rarescanner",true)
        showRare()
        assert(hover:IsShown() and rare.button==hover)
    """)
    print("RareScanner minimap pin recycling, combat disable and button reuse passed")


def combined(args):
    lua = session(args, ["silverdragon","rarescanner","itemtree"])
    lua.execute("""
        assert(status("rarescanner")=="ACTIVE",status("rarescanner"))
        assert(status("silverdragon")=="ACTIVE")
        local entry=read()
        assert(entry and #entry.nameList==2 and entry.names.Frostfang and entry.names.Hogger)
        local snapshot=NS.SourceRegistry.GetTargetSnapshot("rare")
        assert(#snapshot.candidates==2)
        for _,c in ipairs(snapshot.candidates) do
            if c.targetName=="Hogger" then
                assert(#c.provenance==2 and c.provenance[1].sourceId~=c.provenance[2].sourceId)
            end
        end
        local diag=NS.Diagnostics.FeedbackSnapshot(app)
        for _, name in ipairs({"ItemTree","RareScanner","SilverDragon"}) do
            assert(diag:find(";"..name.."=active;",1,true),name)
        end
        assert(menus==1 and scans==1,menus.."/"..scans)
        local button=rare.markButton
        assert(button:GetAttribute("macrotext1"):find("Frostfang"))
        assert(NS.UI.master.entry.names.Hogger and NS.UI.master.entry.names.Frostfang)
        assert(macro("Next! Rares"):find("Hogger") and not macro("Next! Rares"):match("Hogger.*Hogger"))
        local writes=created+edits
        for i=1,100 do
            event("ZONE_CHANGED");event("ZONE_CHANGED_INDOORS");flush()
            NS.TargetActions.Refresh(app)
        end
        assert(menus==1 and scans==1 and models==0 and created+edits==writes,
            menus.."/"..scans.."/"..models.."/"..(created+edits-writes))
        map=21
        event("ZONE_CHANGED_NEW_AREA");flush()
        entry=read()
        assert(entry.name=="Thistle" and #entry.nameList==1 and menus==2 and scans==2)
        map=20
        enabled("silverdragon",false)
        assert(rare.markButton==button and read().name=="Hogger" and #read().nameList==1)
        enabled("silverdragon",true)
        enabled("rarescanner",false)
        assert(rare.EnabledProvider(app)=="SilverDragon" and rare.markButton==button)
        enabled("rarescanner",true)
        app.db.rareScannerZone=false
        assert(read().names.Hogger and read().names.Frostfang)
        assert(macro("Next! Rares") and not macro("SilverDragon"))
        fail=true
        for i=1,3 do
            local targets=read()
            assert(targets.names.Hogger and not targets.names.Frostfang)
        end
        assert(status("silverdragon")=="QUARANTINED",status("silverdragon"))
        assert(NS.Diagnostics.FeedbackSnapshot(app):find(";SilverDragon=error;",1,true))
        assert(status("rarescanner")=="ACTIVE" and read().names.Hogger)
        fail=false
        assert(NextConnectAPI.RetryPlugin(peer.byId["jacknine.next.silverdragon"].handle))
        assert(read().names.Frostfang)
        local calls=menus+scans
        combat=true;event("PLAYER_REGEN_DISABLED")
        assert(not read() and not farm.Import(app))
        assert(not NextConnectAPI.SetPluginEnabled({},true))
        assert(calls==menus+scans)
        combat=false;event("PLAYER_REGEN_ENABLED");flush();flush()
        assert(read().names.Hogger and rare.markButton==button)
        foreign("Next! Rares")
        NS.TargetActions.Refresh(app)
        assert(macro("Next! Rares")=="/say hands off")
    """)
    print("Both rare sources, one action, quarantine and retry passed")
    print("100 paired subzone events and refreshes without new menus, enumerations, imports or macro writes")
    print("Changing the map caused one new menu read and one new SilverDragon enumeration")
    for client_name,pin in (("Classic",11509), ("TBC",20506), ("Mists",50504), ("Retail",120107)):
        other=session(args,["rarescanner","silverdragon","itemtree"],pin)
        other.execute("""
            assert(status("itemtree")=="UNSUPPORTED" and not farm.Enabled(app) and models==0)
            if not ... then
                assert(status("rarescanner")=="UNSUPPORTED" and status("silverdragon")=="UNSUPPORTED")
                assert(not read() and menus+scans==0)
                return
            end
            assert(status("rarescanner")=="ACTIVE" and status("silverdragon")=="ACTIVE")
            local entry=read()
            assert(#entry.nameList==2 and entry.names.Hogger and entry.names.Frostfang)
            local writes=created+edits
            for i=1,100 do
                event("ZONE_CHANGED"); event("ZONE_CHANGED_INDOORS"); flush()
                NS.TargetActions.Refresh(app)
            end
            assert(menus==1 and scans==1 and models==0 and created+edits==writes)
            map=21
            event("ZONE_CHANGED_NEW_AREA"); flush()
            assert(read().name=="Thistle" and menus==2 and scans==2)
        """, client_name in CATALOG["rarescanner"]["flavors"])


if __name__ == "__main__":
    parser=ArgumentParser()
    parser.add_argument("products",type=Path)
    parser.add_argument("--core",required=True,type=Path)
    args=parser.parse_args()
    farming(args)
    dragons(args)
    combined(args)
    scanner(args)
    cold(args)
