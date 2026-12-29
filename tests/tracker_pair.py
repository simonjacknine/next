"""Load E06 from its actual TOCs. Validate visible state before timers can mask lag."""
from argparse import ArgumentParser
from pathlib import Path
from types import SimpleNamespace

from guide_pair import CATALOG, product
from pilot_pair import client, connect, load_core, MasterMacroTests, plugin


TRACKERS = [k for k, spec in CATALOG.items()
            if spec.get("requiredCapabilities") == ["trackerOverlay"] and k != "questie"]

# The same slot is deliberately reused by two different quests. Position is in
# host units. The expected on-screen center is expressed in UIParent units.
MOCK = r"""
local host, version = ...
local loaded = false
UIParent:SetSize(1920,1080)
C_AddOns = {
    IsAddOnLoaded=function(name)
        local ready=loaded and name==host
        return ready,ready
    end,
    GetAddOnMetadata=function(name) return (name==host or name=="DaylightUI") and version or "2.0.0" end,
}
function loadHost() loaded=true; event("ADDON_LOADED",host) end
quests[2].objectives={{type="monster",text="Junger Waldwolf getötet: 0/4",numFulfilled=0,numRequired=4,finished=false}}
local parent=CreateFrame("Frame",nil,UIParent)
local row=CreateFrame("Frame",nil,parent)
slot=CreateFrame("Frame",nil,row)
slot:SetSize(16,16)
slot:SetFrameLevel(7)
slot:SetFrameStrata("HIGH")
local rows, active = {}, true
function publishFlare(list) rows=list;flare(rows) end
local id, hooked, visible
redraws=0
EllesmereUI={RegisterQuestTrackerRow=function(key,fn,width)
    assert(width==26)
    elle=fn
    return true
end}
FlareUI_QuestTrackerAPI={version=1,
    RegisterCallback=function(self,owner,fn) flare=fn end,
    UnregisterCallback=function() flare=nil end,
    GetRows=function() return rows end,
    IsActive=function() return active end}
local daylight={
    AddQuestSlot=function(key,v) day=v return true end,
    RemoveQuestSlot=function(key) day=nil return true end,
    RefreshQuestSlots=function() redraws=redraws+1 end,
}
DaylightUI={API={major=1,minor=22,For=function() return daylight end,
    GetQuestRow=function(key) if visible==key then return row end end}}
local omq={
    GetKinds=function() return {"tracker","trackerButtons"} end,
    RegisterIntegration=function(info) one=info.providers.trackerButtons;return true end,
    NotifyChanged=function() redraws=redraws+1 end}
OneMoreQuestAPI={GetInterface=function(v) assert(v==1);return omq end}
QuestonForever={API={version=2,
    RegisterRowDecorator=function(self,name,d) deco=d return true end,
    UnregisterRowDecorator=function() deco=nil end}}
function move(x,y,scale)
    slot.centerX,slot.centerY,slot.left,slot.top=x,y,x-8,y+8
    slot:SetScale(scale)
end
function draw(key,x,y,scale,complete)
    move(x,y,scale)
    if host=="EllesmereUIQuestTracker" then
        elle(slot,key)
    elseif host=="FlareUI" then
        rows={{point="TOPRIGHT",x=(x+8)*scale,y=(y+8)*scale,size=16*scale,questID=key,line=slot}}
        flare(rows)
    elseif host=="DaylightUI_Quests" then
        visible=key
        local quest={questID=key}
        if not combat then assert(day.show(quest),"missing eligible daylight row") end
        day.draw(slot,quest)
    elseif host=="OneMoreQuest" then
        if not combat then assert(one.wants({kind="quest",questId=key}),"missing eligible OMQ row") end
        one.place({{kind="quest",questId=key,frame=slot,x=slot.left,y=slot.top,width=16,height=16,scale=scale}})
    elseif host=="QuestonForever" then
        if key~=id or complete then
            deco.OnAttach(slot,key,{isComplete=complete==true,isFailed=false})
        end
        deco.OnLayout(slot,key,true)
    end
    id=key
end
function detach()
    if host=="FlareUI" then rows={};flare(rows)
    elseif host=="QuestonForever" then deco.OnDetach(slot,id)
    elseif host=="OneMoreQuest" then one.place({})
    else slot:Hide(); if slot.scripts.OnHide then slot.scripts.OnHide(slot) end end
    id=nil
end
function onlyButton()
    local current
    for i=1,96 do
        local b=_G["QuestTargetsConnectOverlay"..i]
        if b and b:IsShown() then assert(not current,"duplicate compass");current=b end
    end
    return current
end
function check(key,x,y)
    local b=assert(onlyButton(),"no visible compass")
    assert(b.entry.questID==key,"old quest")
    assert(math.abs(b.x-x)<0.001 and math.abs(b.y-y)<0.001, "center "..b.x.."/"..b.y.." expected "..x.."/"..y)
    assert(not slot.protected and not row.protected and not parent.protected)
    assert(b:GetAttribute("macrotext1"):find(key==1 and "Waldwolf" or "Junger Waldwolf",1,true))
    return b
end
function hideForCombat()
    combat=true
    event("PLAYER_REGEN_DISABLED")
    -- Model the secure state driver. The ordinary Lua mock rejects protected writes.
    local b=onlyButton()
    if b then assert(b:GetAttribute("_onstate-combat"));b.shown=false end
end
"""


def session(args, key, late=False, interface=16001):
    spec = CATALOG[key]
    lua = client()
    MasterMacroTests.mock_macros(SimpleNamespace(lua=lua), interface)
    versions={"daylightui":"3.1" if interface==120107 else "2.6.1","onemorequest":"0.17.0","questonforever":"0.9.11","flareui":"7.0.17"}
    lua.execute(MOCK, spec["host"], versions.get(key,"1.0.0"))
    connect(lua, product(args.products, "connect"))
    load_core(lua, args.core)
    lua.execute('event("ADDON_LOADED","QuestTargets")')
    if not late:
        lua.execute("loadHost()")
    plugin(lua, product(args.products, key), spec['host'], key)
    lua.execute("""
        event("VARIABLES_LOADED");event("PLAYER_LOGIN");event("PLAYER_ENTERING_WORLD");flush();flush()
        app=NS.app
        local pluginID=...
        function status() return NextConnectAPI.GetPluginStatus(pluginID).state end
        handle=peer.byId[pluginID].handle
        assert(NS.UI.master.entry.names.Waldwolf)
        assert(not NS.QuestonTracker and not NS.DaylightUITracker and not NS.EllesmereTracker)
    """, "jacknine.next."+spec["directory"][4:].lower())
    return lua


def layout(args, key, interface=16001):
    lua = session(args,key,late=True,interface=interface)
    toggle={"ellesmereui":"ellesmere", "flareui":"flareUI", "onemorequest":"oneMoreQuest",
            "daylightui":"daylightUI", "questonforever":"queston"}[key]+"Toggle"
    lua.execute("""
        NS.UI.Settings(app)
        local toggle=NS.UI.settings[...]
        assert(not toggle.enabled)
        assert(status()=="MISSING_HOST" and not onlyButton(),status())
        loadHost()
        assert(toggle.enabled and toggle:GetChecked(),"stale tracker control on late login")
        flush()
        assert(status()=="ACTIVE",status())
        NS.UI.Settings(app)
        draw(1,450,280,1)
        local b=check(1,450,280)
        local setAttr=b.SetAttribute
        local writes=0
        b.SetAttribute=function(self,k,v)
            if k=="macrotext1" then writes=writes+1 end
            return setAttr(self,k,v)
        end
        for _,delta in ipairs({1,3,7,-4,-1,8,2}) do
            draw(1,450+delta,280-delta,0.875)
            check(1,(450+delta)*0.875,(280-delta)*0.875)
        end
        assert(writes==0,"macro rebuilt during movement")
        flush()
        check(1,452*0.875,278*0.875)
        b.scripts.PostClick(b,"RightButton",false)
        assert(app.db.focusQuestID==1 and b.focusMark:IsShown())
        app.db.showTooltips=true
        b.mouseOver=true
        b.scripts.OnEnter(b)
        assert(GameTooltip:IsOwned(b))
        draw(2,452,278,0.875)
        b=check(2,452*0.875,278*0.875)
        assert(not b.focusMark:IsShown() and GameTooltip:IsOwned(b),"recycled row has stale focus or tooltip")
        b.scripts.PreClick(b,"LeftButton",false)
        assert(b:GetAttribute("macrotext1"):find("Junger Waldwolf",1,true))
        b.scripts.PostClick(b,"LeftButton",false)
        b.mouseOver=false
        draw(2,620,322,1)
        assert(not GameTooltip:IsOwned(b))
        check(2,620,322)
        hideForCombat()
        draw(1,570,387,1)
        combat=false;event("PLAYER_REGEN_ENABLED")
        draw(1,571,389,1)
        check(1,571,389)
        flush();check(1,571,389)
        detach()
        assert(not onlyButton() and not b:GetAttribute("macrotext1"),"detached action")
        assert(NextConnectAPI.SetPluginEnabled(handle,false))
        assert(status()=="USER_DISABLED" and not onlyButton(),status())
        assert(NextConnectAPI.SetPluginEnabled(handle,true))
        slot:Show(); if slot.scripts.OnShow then slot.scripts.OnShow(slot) end
        draw(2,510,260,1)
        check(2,510,260)
        flush()
        check(2,510,260)
    """,toggle)
    if interface == 16001 and "Retail" in CATALOG[key]["flavors"]:
        layout(args, key, interface=120107)
    inactive = session(args,key,interface=11509)
    inactive.execute('assert(status()=="UNSUPPORTED" and not onlyButton())')


def pending_quest_log(args, key):
    lua = session(args,key)
    lua.execute("""
        draw(1,450,280,1)
        local b=check(1,450,280)
        b.scripts.PostClick(b,"RightButton",false)
        app.db.showTooltips=true
        b.mouseOver=true
        b.scripts.OnEnter(b)
        assert(GameTooltip:IsOwned(b))
        -- FlareUI 7.0.17 and 7.4.4 render at 100 ms. Next! batches the same
        -- event for 150 ms. There may be no further host layout after this.
        local goal=quests[1].objectives[1]
        goal.text,goal.numFulfilled="Waldwolf getötet: 3/8",3
        event("QUEST_LOG_UPDATE")
        assert(app.dirty)
        draw(1,455,290,1)
        assert(onlyButton()==b and b.x==455 and b.y==290 and b.focusMark:IsShown(),
            "a live quest row must follow its host during the pending refresh")
        assert(GameTooltip:IsOwned(b),"pending layout dropped the live tooltip")
        b.scripts.PreClick(b,"LeftButton",false)
        assert(not b:GetAttribute("macrotext1"),"pending quest data cannot authorize a click")
        flush()
        assert(not app.dirty and check(1,455,290)==b and GameTooltip:IsOwned(b))
        b.mouseOver=false
        b.scripts.PreClick(b,"LeftButton",false)
        assert(b:GetAttribute("macrotext1"):find("Waldwolf",1,true))
        b.scripts.PostClick(b,"LeftButton",false)

        event("QUEST_LOG_UPDATE")
        draw(2,520,340,1)
        assert(not b:IsShown() and not b:GetAttribute("macrotext1"),"recycled action")
        flush()
        local second=check(2,520,340)
        assert(not second.focusMark:IsShown())
        event("QUEST_LOG_UPDATE")
        detach()
        flush()
        assert(not onlyButton() and not second:GetAttribute("macrotext1"),"collapsed tracker")
    """)
    print(key,"pending quest update, secure click, recycling and collapse passed")


def eligibility(args):
    q = session(args, "questonforever")
    q.execute("""
        draw(1,430,330,1)
        check(1,430,330)
        draw(1,430,330,1,true)
        assert(not onlyButton(),"a ready slot cannot target an unfinished objective")
        local old=NS.Database.ResolveTurnIns
        NS.Database.ResolveTurnIns=function(quest)
            if quest.id==1 then return {Trainer=true} end
            return old(quest)
        end
        quests[1].ready=true
        quests[1].objectives[1].finished=true
        app:Refresh(false)
        draw(1,430,330,1,true)
        local b=assert(onlyButton())
        assert(b.entry==app.turnInEntries[1] and b:GetAttribute("macrotext1"):find("Trainer"))
        deco.OnLayout(slot,1,false)
        assert(not onlyButton() and not b:GetAttribute("macrotext1"))
        deco.OnAttach(slot,1,{isComplete=true,isFailed=true})
        deco.OnLayout(slot,1,true)
        assert(not onlyButton())
    """)
    e = session(args, "ellesmereui")
    e.execute("""
        draw(1,400,320,0.875)
        local b=check(1,350,280)
        assert(b.feedbackKey=="ellesmere")
        assert(NextConnectAPI.UpdatePluginSetting(handle,"offset",24))
        assert(app.db.ellesmereTrackerOffset==24)
        check(1,371,280)
        app.db.ellesmereTrackerOffset=-16
        check(1,336,280)
        assert(NextConnectAPI.GetPluginSettings(handle).offset==-16)
        -- The host moved the frame silently before its next callback.
        slot.centerX,slot.centerY=600,310
        b.scripts.PreClick(b,"LeftButton",false)
        assert(not b:IsShown() and not b:GetAttribute("macrotext1"))
        draw(2,600,310,1)
        check(2,584,310)
        flush();check(2,584,310)
    """)
    for key in ("onemorequest","daylightui"):
        lua = session(args, key)
        lua.execute("""
            local count=redraws
            for i=1,10 do NS.ConnectOverlays.Sync(app) end
            assert(redraws==count,"a stable eligibility set must not rebuild slots")
            draw(1,422,301,1)
            local b=check(1,422,301)
            quests[1].objectives[1].finished=true
            quests[1].ready=true
            app:Refresh(false)
            assert(redraws==count+1 and not b:IsShown() and not b:GetAttribute("macrotext1"))
            app:Refresh(false)
            assert(redraws==count+1)
            quests[1].objectives[1].finished=false
            quests[1].ready=false
            app:Refresh(false)
            assert(redraws==count+2)
            draw(1,422,301,1)
            check(1,422,301)
        """)
    print("Quest role, clipping, offset, stale-click and slot eligibility checks passed")


def coexistence(args):
    lua = session(args,"questonforever")
    lua.execute("""
        draw(1,710,330,1)
        first=check(1,710,330)
        C_AddOns.IsAddOnLoaded=function() return true,true end
        C_AddOns.GetAddOnMetadata=function() return "12.22.0" end
    """)
    for key in ("ellesmereui","flareui","onemorequest","daylightui"):
        plugin(lua, product(args.products, key), CATALOG[key]["host"], key)
    lua.execute("""
        local function frame(x,y)
            local f=CreateFrame("Frame",nil,UIParent)
            f:SetSize(16,16); f.centerX,f.centerY=x,y
            f.left,f.top=x-8,y+8
            return f
        end
        local left=frame(125,410)
        elle(left,2)
        publishFlare({{questID=1,point="TOPRIGHT",x=238,y=468,size=16,line=frame(230,460)}})
        local placed=frame(325,338)
        assert(one.wants({kind="quest",questId=2}))
        one.place({{kind="quest",questId=2,frame=placed,x=317,y=346,width=16,height=16,scale=1}})
        local last=frame(428,360)
        last:SetParent(CreateFrame("Frame",nil,UIParent))
        DaylightUI.API.GetQuestRow=function(key) return last:GetParent() end
        day.draw(last,{questID=2})
        local function count()
            local seen,n={},0
            for i=1,96 do
                local b=_G["QuestTargetsConnectOverlay"..i]
                if b and b:IsShown() then
                    assert(not seen[b.x],"duplicate display")
                    seen[b.x]=b.entry.questID
                    n=n+1
                end
            end
            return n,seen
        end
        local n,seen=count()
        assert(n==5 and seen[710]==1 and seen[125]==2 and seen[230]==1
            and seen[325]==2 and seen[428]==2,"simultaneous rows "..n)
        assert(NextConnectAPI.SetPluginEnabled(handle,false))
        assert(not first:IsShown() and not first.entry and count()==4)
        assert(NextConnectAPI.SetPluginEnabled(handle,true))
        draw(2,740,330,1)
        assert(count()==5 and not QuestTargetsConnectOverlay6)
    """)
    print("Five simultaneous trackers, isolated disable and secure button reuse passed")


def movement_profile(args,key):
    lua=session(args,key)
    counters=lua.execute("""
        draw(1,425,305,1)
        local b=check(1,425,305)
        local writes,builds,scans,lookups=0,0,0,0
        local oldSet,oldMacro=b.SetAttribute,NS.Core.EntryMacro
        local oldRead,oldLookup=NS.Core.ReadQuests,NS.Database.Provider
        function b:SetAttribute(k,v)
            if k=="macrotext1" then writes=writes+1 end
            return oldSet(self,k,v)
        end
        NS.Core.EntryMacro=function(...) builds=builds+1;return oldMacro(...) end
        NS.Core.ReadQuests=function(...) scans=scans+1;return oldRead(...) end
        NS.Database.Provider=function(...) lookups=lookups+1;return oldLookup(...) end
        for i=1,100 do
            local x,y=420+i,300+i%8
            draw(1,x,y,1)
            assert(b.x==x and b.y==y and b.entry.questID==1)
        end
        return builds,writes,scans,lookups
    """)
    assert counters==(0,0,0,0),(key,counters)
    print(key,"100 position changes without macro builds, macro writes, quest scans or provider calls")


if __name__ == "__main__":
    parser=ArgumentParser(description=__doc__)
    parser.add_argument("products",type=Path)
    parser.add_argument("--core",type=Path,required=True)
    parser.add_argument("--only",choices=TRACKERS,nargs="+")
    args=parser.parse_args()
    for key in args.only or TRACKERS:
        print(key,flush=True)
        layout(args,key)
        pending_quest_log(args,key)
        movement_profile(args,key)
    if not args.only:
        eligibility(args)
        coexistence(args)
    print("Tracker integration checks passed")
