"""Compare the E05 alpha's real TOCs with a standalone 1.9.20 ZIP. Lua 5.1 only."""
from argparse import ArgumentParser
import json
from pathlib import Path
from types import SimpleNamespace

from pilot_pair import CATALOG, client, connect, load_core, MasterMacroTests, plugin, supports


BUILDS = json.loads((Path(__file__).resolve().parents[1] / 'tools/client-versions.json').read_text())['flavors']
GUIDES = [key for key, spec in CATALOG.items() if spec.get('requiredCapabilities') == ['targetSource']
          and key not in ('rarescanner', 'silverdragon', 'itemtree')]

SETUP = r"""
hosts={}
function loadHost(host) hosts[host]=true end
C_AddOns={IsAddOnLoaded=function(name)
    assert(type(name)=="string","Missing addon identifier")
    return hosts[name] or false,hosts[name] or false
end,GetAddOnMetadata=function(name,key)
    if key=="Version" then return name=="OpenXP" and "2.1.3" or "12.22.0" end
end}
QuestTargetsDB={masterAllModules=true,followTheArrowIntegration=true,restedXPIntegration=true,
    adventureGuideIntegration=true,openXPIntegration=true,polestarIntegration=true,
    guidelimeIntegration=true,wowProIntegration=true,autoMark=false}
reads={}
function count(k) reads[k]=(reads[k] or 0)+1 end
function setup(host)
    loadHost(host)
    if host=="RXPGuides" then
        local lib=LibStub
        rxpMob="Scout"
        local rxp={RXPFrame={activeSteps={}}, GetCreatureName=function(id) return id end,
            targeting={GetCurrentTargets=function()
                count("rxp")
                return {"Waldwolf","Trainer"},{rxpMob},{"Lookout"}
            end}}
        LibStub=function(name,...)
            if name=="AceAddon-3.0" then return {GetAddon=function() return rxp end} end
            return lib(name,...)
        end
    elseif host=="Polestar" then
        goals={{t="kill",subject="Spider",status="active"},{t="kill",subject="Boar",status="active"}}
        Polestar={Engine={GetStepIndex=function() return 1 end,
            GetStepView=function() count("polestar") return {current=2,goals=goals} end}}
    elseif host=="FollowTheArrow" then
        FTADB={profile={general={}}}
        FTACharDB={progress={activeModuleId="current"}}
        fta="/cleartarget\n/targetexact Vendor\n/cleartarget [dead]\n/cast NotAllowed"
        local find,body=GetMacroIndexByName,GetMacroBody
        GetMacroIndexByName=function(name)
            if name=="FTA Target" then return 25 end
            return find(name)
        end
        GetMacroBody=function(i)
            if i==25 then count("fta") return fta end
            return body(i)
        end
    elseif host=="Guidelime" then
        GuidelimeDataChar={currentGuide="Test",showTargetButtons="LEFT"}
        giver=CreateFrame("Button","GuidelimeTargetButton1",UIParent)
        giver.npc,giver.npcId="Guard",123
    elseif host=="AdventureGuideForever" then
        stop={pickupQuests={3},objectiveQuests={1}}
        AdventureGuideForever={API={version=1,Status=function() return "running" end,
            CurrentStop=function() count("adventure") return stop end,
            Subscribe=function(fn) listener=fn return function() listener=nil end end}}
    elseif host=="WoWPro" then
        WoWProDB={char={currentguide="Westfall"}}
        WoWProCharDB={Guide={Westfall={completion={},skipped={}}},skippedQIDs={}}
        WoWPro={GuideLoaded=true,Guides={Westfall={guidetype="Leveling"}},
            action={"T"},QID={"229"},target={"Watcher Ladimore"},
            ActiveStepIndex=function() count("wowpro") return 1 end}
    elseif host=="OpenXP" then
        OpenXP={API={version=2,RegisterCallback=function(fn) notify=fn return true end,
            GetTargets=function() count("openxp") return {{name="Hogger",enemy=true}} end}}
    end
end
function database()
    LibQuestieDB={flavor={name="Forever"},RequireContract=function() return true end,
        l10n={currentLocale=GetLocale()},Item={Get=function() end},
        Quest={Get=function(id,field)
            if id==3 and field=="startedBy" then return {{31}} end
            if id==229 and field=="finishedBy" then return {{576}} end
        end},
        Npc={Get=function(id,field)
            if field=="name" then return ({[31]="Giver",[576]="Behüterin Ladimore"})[id] end
        end,GetRaw=function(id) if id==576 then return "Watcher Ladimore" end end}}
end
function signature()
    local t={}
    for i,name in ipairs(master.entry.nameList) do
        t[i]=name..(master.entry.finisherNames[name] and "+" or "-")
    end
    return (master.entry.name or "").."|"..table.concat(t,",")
end
function click()
    master.scripts.PreClick(master,"LeftButton",false)
    assert(not master.attributes.macrotext1:find("NotAllowed",1,true))
end
"""


def product(folder, slug):
    name = CATALOG[slug]['directory']
    source = folder / CATALOG[slug]['repository'].split('/')[-1]
    return source if source.is_dir() else folder / (name + "-1.0.0.zip")


def session(args, guides, db=False, legacy=False, late=False, omitted=(), interface=16001):
    lua = client()
    MasterMacroTests.mock_macros(SimpleNamespace(lua=lua), interface)
    lua.execute(SETUP)
    if db:
        flavor = {11509:"Vanilla", 16001:"Forever", 20506:"TBC", 50504:"Mists"}[interface]
        lua.execute("database(); LibQuestieDB.flavor.name=...", flavor)
    if not legacy:
        connect(lua, product(args.products, "connect"))
    load_core(lua, args.legacy if legacy else args.core)
    lua.execute('event("ADDON_LOADED","QuestTargets")')
    if not late:
        for key in guides:
            lua.eval("setup")(CATALOG[key]["host"])
    if not legacy:
        for key in reversed(guides):
            if key not in omitted:
                plugin(lua, product(args.products, key), CATALOG[key]["host"], key)
    lua.execute("""
        event("VARIABLES_LOADED"); event("PLAYER_LOGIN"); event("PLAYER_ENTERING_WORLD"); flush(); flush()
        master,app=NS.UI.master,NS.app
        assert(master and master.entry.names.Waldwolf)
    """)
    return lua


def compare(args):
    expected = {"restedxp": "Trainer+", "polestar": "Boar-", "followthearrow": "Vendor+",
                "guidelime": "Guard+", "adventureguideforever": "Giver+", "wowproguides": "Behüterin Ladimore+",
                "openxp": "Hogger-"}
    for db in (False, True):
        for keys in [[key] for key in GUIDES] + [GUIDES]:
            old = session(args, keys, db, legacy=True)
            new = session(args, keys, db)
            for phase in ("", "click()", "app.db.masterAllModules=false; click()",
                          "app.db.masterAllModules=true; click()"):
                old.execute(phase)
                new.execute(phase)
                a, b = old.eval("signature()"), new.eval("signature()")
                assert a == b, (keys, db, phase, a, b)
                for key in keys:
                    if not db and key in ("adventureguideforever", "wowproguides"):
                        continue
                    assert (expected[key] in b) == ("=false" not in phase), (key, b)
            if keys == GUIDES:
                print("with DB" if db else "without DB", new.eval("signature()"))
    print("64 before/after comparisons passed")


def client_guides(args):
    targets = {"openxp":"Hogger-", "restedxp":"Trainer+", "guidelime":"Guard+",
               "followthearrow":"Vendor+", "wowproguides":"Behüterin Ladimore+"}
    for name,build in BUILDS.items():
        pin = build["interface"]
        for key,expected in targets.items():
            db = pin != 120107
            new = session(args, [key], db=db, interface=pin)
            plugin_id = "jacknine.next." + CATALOG[key]["directory"][4:].lower()
            state = new.globals().NextConnectAPI.GetPluginStatus(plugin_id).state
            if not supports(key, pin):
                assert state == "UNSUPPORTED" and expected not in new.eval("signature()"), (name, key, state)
                continue
            assert state == "ACTIVE", (name, key, state)
            assert expected in new.eval("signature()"), (name, key, new.eval("signature()"))
            if key == "restedxp":
                old = session(args, [key], db=db, interface=pin, legacy=True)
                for phase in ("", "click()", "app.db.masterAllModules=false; click()",
                              "app.db.masterAllModules=true; rxpMob='Ranger'; click()"):
                    old.execute(phase)
                    new.execute(phase)
                    assert old.eval("signature()") == new.eval("signature()"), (name, phase)
        print(name, "guide activation, target order and exclusions passed")


def transitions(args):
    lua = session(args, GUIDES, True)
    lua.execute(r"""
        NS.UI.Settings(app)
        assert(NS.UI.settings.polestarToggle:GetChecked())
        local button=QuestTargetsRestedXPTarget
        assert(button and button.entry.names.Scout and not button.entry.names.Hogger)
        assert(not button.entry.finisherNames.Waldwolf and button.entry.finisherNames.Trainer)
        for _,id in ipairs({"restedXP","polestar","followTheArrow","guidelime","adventureGuide","wowPro","openXP"}) do
            local handle=peer.byId["jacknine.next."..id:lower()].handle
            assert(NextConnectAPI.SetPluginEnabled(handle,false))
            assert(app.db[id.."Integration"]==false and NS.TargetSources.Available(id),id)
            if id=="restedXP" then assert(not button:IsShown() and not master.entry.names.Scout) end
            if id=="polestar" then assert(not master.entry.names.Spider) end
            app.db[id.."Integration"]=true
            NS.TargetActions.Sync(app)
            assert(NextConnectAPI.GetPluginStatus("jacknine.next."..id:lower()).state=="ACTIVE",id)
        end
        assert(button:IsShown() and master.entry.names.Scout and master.entry.names.Spider)
        flush()
        app.db.masterAllModules=false
        rxpMob="Runner"
        reads={}
        button.scripts.PreClick(button,"LeftButton",false)
        assert(button.entry.names.Runner and not button.entry.names.Scout)
        assert(reads.rxp==1 and not reads.polestar and not reads.fta)
        click()
        assert(not master.entry.names.Runner and not master.entry.names.Hogger)
        assert(reads.rxp==1,"quests-only master must skip all guide reads")
        app.db.masterAllModules=true
        giver:Hide()
        fta="/cleartarget\n/targetexact Replacement\n/cleartarget [dead]"
        reads={}
        click()
        assert(master.entry.names.Runner and not master.entry.names.Scout)
        assert(not master.entry.names.Guard and master.entry.names.Replacement and not master.entry.names.Vendor)
        for k,v in pairs(reads) do assert(v==1,k..v) end
        assert(reads.rxp and reads.fta and reads.wowpro and reads.adventure and reads.openxp and reads.polestar)
        local old=listener
        local p=peer.byId["jacknine.next.adventureguide"]
        assert(NextConnectAPI.SetPluginEnabled(p.handle,false))
        flush()
        assert(listener==nil and not master.entry.names.Giver)
        assert(NextConnectAPI.SetPluginEnabled(p.handle,true))
        flush()
        assert(master.entry.names.Giver and listener~=old)
        reads={}
        old({stop=true}); flush()
        assert(not reads.adventure)
        combat=true; event("PLAYER_REGEN_DISABLED")
        stop={}; listener({stop=true}); flush()
        assert(not reads.adventure)
        combat=false; event("PLAYER_REGEN_ENABLED"); flush()
        assert(not master.entry.names.Giver and master.entry.names.Runner)
    """)
    partial = session(args, GUIDES, True, omitted=["restedxp", "polestar", "guidelime"])
    partial.execute("""
        assert(not QuestTargetsRestedXPTarget and not master.entry.names.Scout)
        assert(not master.entry.names.Guard and not master.entry.names.Spider)
        assert(master.entry.names.Hogger and master.entry.names.Vendor)
    """)
    late = session(args, ['restedxp'], late=True)
    late.execute("""
        assert(not QuestTargetsRestedXPTarget and not master.entry.names.Scout)
        setup("RXPGuides"); event("ADDON_LOADED","RXPGuides"); flush()
        assert(QuestTargetsRestedXPTarget and master.entry.names.Scout)
    """)
    print("Binding, role, single-read, host change, combat and isolation checks passed")


def locations_and_failures(args):
    # A quest and a guide can share a name without sharing an NPC role.
    for legacy in (True, False):
        lua = session(args, ["polestar"], legacy=legacy)
        lua.execute("""
            CreateVector2D=function(x,y) return {x=x,y=y} end
            transforms=0
            C_Map={GetWorldPosFromMapPos=function(map,p)
                transforms=transforms+1
                return 1,{x=100*p.x,y=100*p.y}
            end}
            goals={{t="talk",npcName="Scout",status="active",map=20,x=25,y=50},
                   {t="talk",npcName="Waldwolf",status="active"}}
            click()
            local point=master.entry.mapPoints.Scout[1]
            assert(point.x==25 and point.y==50 and master.entry.finisherNames.Scout)
            assert(not master.entry.finisherNames.Waldwolf)
            click()
        """)
        if not legacy:
            assert lua.eval("transforms") == 1
        lua.execute("""
            goals[1].x=75
            goals[2]={t="collect",status="active",source={kind="npc",name="Waldwolf",enemy=false}}
            click()
            assert(master.entry.mapPoints.Scout[1].x==75 and master.entry.finisherNames.Waldwolf)
        """)
    lua = session(args, ["guidelime","openxp"])
    lua.execute("""
        giver.npc="/cast Unwanted"
        for i=1,3 do
            click()
            assert(not master.entry.names.Guard and master.entry.names.Hogger)
            assert(not master.attributes.macrotext1:find("Unwanted",1,true))
        end
        assert(NextConnectAPI.GetPluginStatus("jacknine.next.guidelime").state=="QUARANTINED")
        assert(NextConnectAPI.GetPluginStatus("jacknine.next.openxp").state=="ACTIVE")
    """)
    print("Location reuse, changed coordinates, role collisions and error isolation passed")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("products", type=Path, help="Parent of product checkouts or directory with verified ZIPs")
    parser.add_argument("--core", type=Path, required=True)
    parser.add_argument("--legacy", type=Path, required=True)
    args = parser.parse_args()
    compare(args)
    client_guides(args)
    transitions(args)
    locations_and_failures(args)
