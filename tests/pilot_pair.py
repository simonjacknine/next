"""Exercise the actual E04 addon load order, using product directories or verified ZIPs."""
import json
import os
from argparse import ArgumentParser
from pathlib import Path
import tempfile
from types import SimpleNamespace
from zipfile import ZipFile

from connect_pair import connect, client, load_core, pack
from test_quest_targets_master_macro import MasterMacroTests
from test_quest_targets_questie import QuestieTrackerTests


def product_catalog():
    root = Path(__file__).resolve().parents[1]
    catalog = json.loads((root / "tools/packages.json").read_text())
    if os.environ.get("NEXT_E09_ARCHIVE") == "1":
        for spec in catalog.values():
            if spec.get("host"):
                spec["flavors"] = {"Forever": spec["flavors"]["Forever"]}
    return catalog


CATALOG = product_catalog()


def supports(key, interface):
    return any(c["interface"] == interface for c in CATALOG[key]["flavors"].values())


def plugin(lua, path, host, key=None):
    catalog = CATALOG
    spec = catalog[key or host.lower()]
    name = spec["directory"]
    assert spec["host"] == host and spec["apiRequires"]["connect"]["major"] == catalog["connect"]["apiExports"]["connect"]
    assert len({p["directory"] for p in catalog.values()}) == len(catalog)
    assert len({p["repository"] for p in catalog.values()}) == len(catalog)
    if path.is_dir():
        manifest = json.loads((path / "tools/product.json").read_text())
        for field, value in spec.items():
            assert manifest[field] == value, field
        for key in spec["requiredProductIds"]:
            for field in ("directory", "curseforgeProjectId"):
                assert manifest["requiredDependencies"][key][field] == catalog[key][field]
    dependencies = ", ".join(catalog[key]["directory"] for key in spec["requiredProductIds"])


    def read(file):
        if path.is_dir():
            return (path / file).read_bytes()
        with ZipFile(path) as archive:
            return archive.read(name + "/" + file)

    toc = read(spec["toc"]).decode().splitlines()
    assert "## Dependencies: " + dependencies in toc
    interfaces = next(row for row in toc if row.startswith("## Interface: ")).split(": ", 1)[1]
    declared = {build["interface"] for build in spec["flavors"].values()}
    assert set(map(int, interfaces.split(","))) == declared, key
    optional = [host, *spec.get("hostAliases", [])]
    assert "## OptionalDeps: " + ", ".join(optional) in toc
    lua.execute("addon={}")
    for file in toc:
        if file.endswith(".lua") and not file.startswith("#"):
            lua.execute("local data,name=...; assert(loadstring(data,name))(name,addon)", read(file), name)
    lua.execute('event("ADDON_LOADED",...)', name)
    lua.execute("""
        local id, capability=...
        assert(peer.byId[id] and peer.byId[id].capability==capability,id)
    """, "jacknine.next." + name[4:].lower(), spec["requiredCapabilities"][0])
    descriptor = lua.globals().peer.byId["jacknine.next." + name[4:].lower()]
    assert set(descriptor.interfaces.keys()) == declared, key
    assert list(descriptor.hosts.values()) == optional, key


# Use the same geometry fixture that tests the standalone tracker, with the
# host available before login and a real two-line scroll child.
HOST = QuestieTrackerTests.drag_tracker.replace("boot(); flush()", "") + """
    TrackedQuestsScrollFrame,TrackedQuestsScrollChildFrame=view,child
    child.top=400
    function view:GetVerticalScroll() return self.offset or 0 end
    function view:GetParent() return base end
    function pool.HideUnusedLines() end
    function pool.ResetLinesForChange() end
    local getLine=pool.GetLine
    rowReads=0
    function pool.GetLine(i) rowReads=rowReads+1;return getLine(i) end
    q={view=view,base=base,child=child,lines=lines,pool=pool,step=step}
    for _,line in ipairs(lines) do
        line.expandQuest.questId=line.Quest.Id
        function line:SetQuest(quest) self.Quest=quest; self.expandQuest.questId=quest.Id end
    end
    guideReads,subscriptions=0,0
    wanted={{name="Kobold Vermin",enemy=true},{name="Hogger",enemy=true}}
    OpenXP={API={version=2,
        RegisterCallback=function(fn) changed=fn; subscriptions=subscriptions+1; return true end,
        GetTargets=function() guideReads=guideReads+1; return wanted end}}
    function loaded(host)
        hosts[host]=true
        event("ADDON_LOADED",host)
    end
    function state(which) return NextConnectAPI.GetPluginStatus("jacknine.next."..which).state end
"""


def session(products, saved="", interface=16001, late=False, addons=("OpenXP", "Questie")):
    lua = client()
    MasterMacroTests.mock_macros(SimpleNamespace(lua=lua), interface)
    lua.execute("""
        hosts={}
        C_AddOns={IsAddOnLoaded=function(name) return hosts[name] or false,hosts[name] or false end,
            GetAddOnMetadata=function(name,key)
                if key=="Version" then return name=="OpenXP" and "2.1.3" or "12.22.0" end
            end}
    """)
    lua.execute(saved)
    connect(lua, products.connect)
    load_core(lua, products.core)
    lua.execute('event("ADDON_LOADED","QuestTargets")')
    lua.execute(HOST)
    if not late:
        lua.execute('loaded("OpenXP"); loaded("Questie")')
    for host in addons:
        plugin(lua, getattr(products, host.lower()), host)
    lua.execute("""
        event("VARIABLES_LOADED"); event("PLAYER_LOGIN"); event("PLAYER_ENTERING_WORLD"); flush(); flush()
        master,app,b=NS.UI.master,NS.app,QuestTargetsConnectOverlay1
        assert(master and master.entry.names.Waldwolf)
        assert(not NS.QuestieTracker and not NS.OpenXP)
    """)
    return lua


def guide(products):
    lua = session(products, addons=("OpenXP",))
    lua.execute("""
        assert(state("openxp")=="ACTIVE",state("openxp"))
        assert(master.entry.nameList[1]=="Kobold Vermin" and master.entry.names.Hogger)
        assert(macroBody:find("Kobold Vermin",1,true))
        assert(subscriptions==1 and not b)
        local toggle=NS.UI.settings.openXPToggle
        toggle:GetScript("OnClick")(toggle)
        assert(not master.entry.names.Hogger)
        toggle:GetScript("OnClick")(toggle)
        assert(master.entry.names.Hogger and subscriptions==1,"re-enable without waiting for a timer")
        flush()
        assert(#NS.SourceRegistry.GetTargetSnapshot("guide").candidates==2)
        assert(table.concat(NS.TargetSources.MasterModules(app),","):find("OpenXP",1,true))
        local count=guideReads
        wanted={{name="Marschall Dughan",enemy=false}}
        for i=1,100 do changed("STEP_CHANGED") end
        assert(guideReads==count and #NS.SourceRegistry.GetTargetSnapshot("guide").candidates==0)
        flush()
        assert(guideReads==count+1 and master.entry.finisherNames["Marschall Dughan"])
        assert(macroBody:find("Marschall Dughan",1,true) and not macroBody:find("Hogger",1,true))
        wanted={}
        tick()
        assert(not master.entry.names["Marschall Dughan"], "pause without callback")
        wanted={{name="Goldzahn",enemy=true}}
        SlashCmdList.QUESTTARGETSMASTER("prepare")
        assert(macroBody:find("Goldzahn",1,true), "direct macro preparation")
        wanted={}
        changed("STEPS_UPDATED")
        flush()
        assert(not master.entry.names["Marschall Dughan"] and master.entry.names.Waldwolf)
        LibQuestieDB={flavor={name="Forever"}, RequireContract=function() return true end,
            l10n={currentLocale=GetLocale()}, Item={Get=function() end}, Quest={Get=function() end},
            Npc={Get=function() end, IdsByName=function(name)
                if name=="Behüterin Ladimore" then return {576} end
            end}}
        wanted={{name="Behüterin Ladimore",enemy=false}}
        changed("GUIDE_LOADED")
        app:Refresh()
        assert(NS.Proximity.names["Behüterin Ladimore"][576])
        app.db.masterAllModules=false
        NS.TargetActions.Sync(app)
        assert(not master.entry.names["Behüterin Ladimore"])
        local previous=guideReads
        changed("STEP_CHANGED")
        flush()
        assert(guideReads==previous,"no hidden reads in quests-only mode")
        app.db.masterAllModules=true
        NS.TargetActions.Sync(app)
        assert(master.entry.names["Behüterin Ladimore"])
    """)


def migration(products):
    for shared in (True, False):
        name = "QuestTargetsSettingsDB.preferences" if shared else "QuestTargetsDB.settingsDraft"
        preferences = "{openXPIntegration=false,questieTrackerButtons=false,questieTrackerOffset=-20}"
        setup = "QuestTargetsSettingsDB={preferences=" + preferences + "}" if shared else "QuestTargetsDB=" + preferences
        lua = session(products, setup)
        lua.execute("saved=" + name)
        lua.execute("""
            assert(state("openxp")=="USER_DISABLED" and state("questie")=="USER_DISABLED")
            assert(not b and subscriptions==0 and guideReads==0 and rowReads==0)
            local api=NextConnectAPI
            local handle=peer.byId["jacknine.next.questie"].handle
            assert(api.GetPluginSettings(handle).offset==-20)
            assert(api.SetPluginEnabled(handle,true) and saved.questieTrackerButtons)
            b=QuestTargetsConnectOverlay1
            assert(b and b:IsShown() and b.x==131)
            assert(api.UpdatePluginSetting(handle,"offset",0) and b.x==111 and saved.questieTrackerOffset==0)
            app.db.questieTrackerOffset=17
            assert(b.x==94 and api.GetPluginSettings(handle).offset==17)
            app.db.questieTrackerButtons=false
            assert(not b:IsShown() and state("questie")=="USER_DISABLED")
            app.db.openXPIntegration=true
            flush()
            assert(state("openxp")=="ACTIVE" and master.entry.names.Hogger)
            assert(api.SetPluginEnabled(peer.byId["jacknine.next.openxp"].handle,false))
            flush()
            assert(saved.openXPIntegration==false and not master.entry.names.Hogger)
            assert(not NS.UI.settings.openXPToggle:GetChecked())
            assert(not NS.UI.settings.questieTrackerToggle:GetChecked())
            assert(not next(NextConnectDB.plugins) and not next(NextConnectCharacterDB.plugins))
            if QuestTargetsDB.settingsDraft then assert(not QuestTargetsSettingsDB.preferences) end
        """)


def coexistence(products):
    for pin in (11509, 20506, 50504, 120107):
        lua = session(products, interface=pin)
        lua.execute("""
            local tracker,guide=...
            assert(state("questie")==(tracker and "ACTIVE" or "UNSUPPORTED"))
            assert(state("openxp")==(guide and "ACTIVE" or "UNSUPPORTED"))
            if tracker then
                assert(b and b:IsShown() and rowReads>0)
                q.view:GetScript("OnVerticalScroll")(q.view,0)
                assert(b:IsShown())
            else
                assert(not b and rowReads==0)
            end
            if guide then assert(changed and guideReads>0 and master.entry.names.Hogger)
            else assert(not changed and guideReads==0) end
        """, supports("questie",pin), supports("openxp",pin))
    lua = session(products, late=True)
    lua.execute("""
        assert(state("questie")=="MISSING_HOST" and state("openxp")=="MISSING_HOST")
        assert(not b and not changed and rowReads==0 and guideReads==0)
        loaded("Questie");loaded("OpenXP");flush()
        assert(state("questie")=="ACTIVE" and state("openxp")=="ACTIVE")
        assert(QuestTargetsConnectOverlay1 and master.entry.names.Hogger)
        local function descriptor()
            return {scope="guide", logicalSourceId="guide:openxp", apiMajor=1, minApiMinor=0,
                capabilities={"targetSource"}, GetSnapshot=function() error("duplicate") end}
        end
        local h,reason=NextAPI.RegisterTargetSource("another.openxp",descriptor())
        assert(not h and reason=="DUPLICATE_SOURCE")
        assert(#NextConnectAPI.GetPluginSnapshot()==2 and #NS.SourceRegistry.GetTargetSnapshot("guide").sources==1)
        assert(subscriptions==1 and not QuestTargetsConnectOverlay2)
        local api=NextConnectAPI
        assert(api.UnregisterPlugin(peer.byId["jacknine.next.openxp"].handle))
        assert(api.UnregisterPlugin(peer.byId["jacknine.next.questie"].handle))
        local count=guideReads
        changed("STEP_CHANGED")
        flush();tick()
        assert(not master.entry.names.Hogger and guideReads==count and not QuestTargetsConnectOverlay1:IsShown())
        assert(not NextAPI.RegisterTargetSource("jacknine.next.openxp",descriptor(),true))
        assert(not NS.PilotAvailable("tracker:questie") and not NS.PilotAvailable("guide:openxp"))
    """)


def recovery(products):
    lua = session(products, addons=("Questie",))
    lua.execute("""
        local line=q.lines[1]
        local anchor=line.expandQuest
        anchor:SetSize(22,22)
        anchor.centerY=380
        q.view:GetScript("OnVerticalScroll")(q.view,0)
        assert(b.size==22 and b.focusMark:GetHeight()==22,"focus size")
        event("QUEST_LOG_UPDATE")
        anchor.centerY=375
        q.view:GetScript("OnVerticalScroll")(q.view,0)
        assert(app.dirty and b:IsShown() and b.entry.questID==1 and b.y==375)
        b:GetScript("PreClick")(b,"LeftButton",false)
        assert(not b:GetAttribute("macrotext1"))
        flush()
        assert(b:IsShown() and b.y==375 and b:GetAttribute("macrotext1"):find("Waldwolf"))
        app.db.showTooltips=true
        b.mouseOver=true
        b:GetScript("OnEnter")(b)
        assert(GameTooltip:IsOwned(b))
        b.mouseOver=false
        q.view.offset=40
        q.view:GetScript("OnVerticalScroll")(q.view,40)
        assert(not GameTooltip:IsOwned(b),"tooltip moved outside cursor")
        local recycled=q.lines[2]
        recycled.Quest.Id=1
        recycled.expandQuest.questId=1
        b:GetScript("PreClick")(b,"LeftButton",false)
        assert(not b:IsShown() and not b:GetAttribute("macrotext1"))
        flush()
        assert(b:IsShown() and b.entry.questID==1,"silent row recycle")
        combat=true;event("PLAYER_REGEN_DISABLED")
        local get=q.pool.GetLine
        q.pool.GetLine=function() error("temporary layout failure") end
        combat=false;event("PLAYER_REGEN_ENABLED")
        local status=NextConnectAPI.GetPluginStatus("jacknine.next.questie")
        assert(not b:IsShown() and status.state=="ERROR" and status.failures==1,"layout failure")
        q.pool.GetLine=get
        flush()
        assert(state("questie")=="ACTIVE" and b:IsShown(),"post-combat retry")
    """)


def tracker(products):
    lua = session(products)
    lua.execute("""
        assert(b and b:IsShown() and b.x==76 and b.y==390 and b.feedbackKey=="questie")
        assert(b.entry.questID==1 and b:GetAttribute("macrotext1"):find("Waldwolf"))
        b:GetScript("PostClick")(b,"RightButton",false)
        assert(app.db.focusQuestID==1 and b.focusMark:IsShown())
        q.view.offset=40
        q.view:GetScript("OnVerticalScroll")(q.view,40)
        assert(b:IsShown() and b.entry.questID==2 and b.y==330 and not b.focusMark:IsShown())
        assert(b:GetAttribute("macrotext1"):find("Fellwolf"))
        q.base.isSizing=true
        q.base:StartSizing("BOTTOM")
        for i=1,12 do
            q.lines[2].expandQuest.left=120+i
            q.step()
            assert(b.x==76+i and b.y==330)
        end
        q.base.isSizing=false
        q.base:StopMovingOrSizing()
        flush()
        local count=rowReads
        for i=1,60 do q.step() end
        assert(rowReads==count,"idle polling")
        -- Recycle without notification. PreClick must cancel the stale macro.
        q.lines[2].Quest.Id=1
        b:GetScript("PreClick")(b,"LeftButton",false)
        assert(not b:IsShown() and not b:GetAttribute("macrotext1"))
        q.lines[2]:SetQuest({Id=2})
        assert(b:IsShown() and b.entry.questID==2)
        combat=true;event("PLAYER_REGEN_DISABLED")
        count=guideReads
        q.view.offset=0
        q.view:GetScript("OnVerticalScroll")(q.view,0)
        wanted={{name="New Target",enemy=true}}
        changed("STEP_CHANGED");flush()
        assert(guideReads==count)
        combat=false;event("PLAYER_REGEN_ENABLED");flush()
        assert(b.entry.questID==1 and b.y==390 and master.entry.names["New Target"])
        local id=peer.byId["jacknine.next.questie"].handle
        for i=1,8 do
            assert(NextConnectAPI.SetPluginEnabled(id,false) and not b:IsShown())
            assert(NextConnectAPI.SetPluginEnabled(id,true) and b:IsShown())
        end
        count=rowReads
        q.view:GetScript("OnVerticalScroll")(q.view,0)
        assert(rowReads==count+2 and not QuestTargetsConnectOverlay2,"duplicate observer or overlay")
    """)


def rollback(products):
    # Simulate restarting the client with the three persisted keys. Include
    # a real 1.9.x ZIP so a clean install cannot depend on an alpha-only file.
    lua = session(products)
    lua.execute("""
        app.db.questieTrackerOffset=-13
        app.db.questieTrackerButtons=false
        app.db.openXPIntegration=false
    """)
    prefs = lua.globals().QuestTargetsSettingsDB.preferences
    saved = "QuestTargetsSettingsDB={preferences={%s}}" % ",".join(
        key + "=" + str(prefs[key]).lower()
        for key in ("questieTrackerOffset", "questieTrackerButtons", "openXPIntegration")
    )
    old = client()
    old.execute(saved)
    MasterMacroTests.mock_macros(SimpleNamespace(lua=old))
    load_core(old, products.legacy)
    old.execute(HOST)
    old.execute("""
        boot()
        assert(not NextConnectAPI and not NextAPI and NS.OpenXP and NS.QuestieTracker)
        assert(NS.app.db.questieTrackerOffset==-13 and NS.app.db.questieTrackerButtons==false)
        assert(subscriptions==0 and not NS.UI.master.entry.names.Hogger)
        NS.app.db.openXPIntegration=true
        NS.app:Refresh()
        assert(NS.UI.master.entry.names.Hogger and subscriptions==1)
    """)
    again = session(products, saved)
    again.execute("""
        assert(state("openxp")=="USER_DISABLED" and state("questie")=="USER_DISABLED")
        assert(app.db.questieTrackerOffset==-13 and not b)
    """)


def profile(products):
    # Instrument the actual public callback and row observer boundaries. Lua
    # instruction counts include the simulator, never use them as frame times.
    for mode in ("idle", "poll", "zone", "click", "scroll", "burst"):
        lua = session(products)
        result = lua.execute("""
            local mode=...
            local function measure(n)
                for i=1,n do
                    if mode=="scroll" then
                        local v=q.view
                        v.offset=(i%2)*40
                        v:GetScript("OnVerticalScroll")(v,v.offset)
                    elseif mode=="burst" then
                        for j=1,100 do changed("STEPS_UPDATED") end
                        flush()
                    elseif mode=="zone" then
                        zone=zone=="Forest" and "Desert" or "Forest"
                        event("ZONE_CHANGED_NEW_AREA")
                        flush()
                    elseif mode=="poll" then
                        app:Poll()
                    elseif mode=="click" then
                        NS.UI.PrepareMaster(app)
                    else
                        q.step()
                    end
                end
            end
            measure(10)
            flush()
            collectgarbage("collect")
            local count,gr,qr=0,guideReads,rowReads
            debug.sethook(function() count=count+1 end,"",1)
            measure(20)
            debug.sethook()
            return count/20,(guideReads-gr)/20,(rowReads-qr)/20
        """, mode)
        instructions, guides, rows = result
        if mode in ("scroll", "idle"):
            assert guides == 0
        if mode == "scroll":
            assert rows == 2
        else:
            assert rows == 0
        if mode == "burst":
            assert guides == 1
        print(f"{mode:6s}  {instructions:9.2f} instructions  {guides:g} GetTargets  {rows:g} GetLine")


def run(products):
    guide(products)
    migration(products)
    coexistence(products)
    tracker(products)
    recovery(products)
    if products.legacy:
        rollback(products)
    print("E04 pilot integration checks passed")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    for key in ("connect", "openxp", "questie"):
        parser.add_argument(key, type=Path)
    parser.add_argument("--core", type=Path)
    parser.add_argument("--legacy", type=Path)
    parser.add_argument("--profile", action="store_true")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as out:
        args.core = args.core or pack(out)
        run(args)
        if args.profile:
            profile(args)
