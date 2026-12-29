"""Run against the sibling repository or its final ZIP. No network access."""
import argparse
import json
from pathlib import Path
import tempfile
from zipfile import ZipFile

from test_connect_alpha import client, load_core, pack


def check_catalog(path, archive):
    root = Path(__file__).resolve().parents[1]
    catalog = json.loads((root / "tools/packages.json").read_text())
    core, connect = catalog["core"], catalog["connect"]
    for field in ("repository", "directory", "curseforgeProjectId"):
        assert core[field] != connect[field], field
    assert core["requiredProductIds"] == ["connect"] and not connect["requiredProductIds"]
    assert core["apiRequires"]["connect"]["major"] == connect["apiExports"]["connect"]
    assert core["apiExports"]["next"] == connect["runtimeEngineHandshake"]["next"]["major"]
    if path.is_dir():
        manifest = json.loads((path / "tools/product.json").read_text())
        for field, value in connect.items():
            assert manifest[field] == value, field
        toc = (path / connect["toc"]).read_text()
    else:
        with ZipFile(path) as z:
            toc = z.read(connect["directory"] + "/" + connect["toc"]).decode()
    with ZipFile(archive) as z:
        parent = z.read(core["directory"] + "/" + core["toc"]).decode()
        if "-alpha." not in parent or "## Version: 2.0.0-alpha.7" in parent.splitlines():
            assert "## Dependencies: NextConnect" in parent.splitlines()
        else:
            assert "## OptionalDeps: NextConnect, QuestieDB" in parent.splitlines()
            assert "## Dependencies:" not in parent
        assert parent.splitlines()[0] == toc.splitlines()[0]


def connect(lua, path):
    def load(name):
        if path.is_dir():
            return (path / name).read_bytes()
        with ZipFile(path) as addon:
            return addon.read('NextConnect/' + name)

    lua.execute('peer={}')
    toc = load('NextConnect.toc').decode()
    assert '## Dependencies:' not in toc and '## RequiredDeps:' not in toc
    for name in toc.splitlines():
        if name.endswith('.lua') and not name.startswith('#'):
            lua.execute('assert(loadstring(...))("NextConnect",peer)', load(name))
    lua.execute("""
        event("ADDON_LOADED","NextConnect")
        assert(NextConnectAPI.GetEngineStatus()=="WAITING_CORE" and not NextAPI)
    """)


def check(connect_path, core_zip, interface):
    lua = client()
    lua.execute("""
        local pin=...
        function GetBuildInfo() return "", "", "", pin end
        hosts={}
        C_AddOns={IsAddOnLoaded=function(name) return true,hosts[name] or false end}
    """, interface)
    connect(lua, connect_path)
    load_core(lua, core_zip)
    lua.execute("""
        local api=NextConnectAPI
        assert(NextAPI and api.GetEngineStatus()=="READY")
        boot()
        assert(NS.UI.master.entry.names.Waldwolf and #api.GetPluginSnapshot()==0)
        local revision,reads,mode=1,0,"ready"
        local h=assert(api.RegisterPlugin({
            id="check.guide",logicalSourceId="guide:check",version="1.0.0",apiMajor=1,minApiMinor=0,
            upstream={"TestGuide"},capabilities={"targetSource"},
        },{
            IsAvailable=function() return true end,
            GetSnapshot=function()
                reads=reads+1
                if mode=="error" then error("host error") end
                return {status="ready",revision=revision,candidates={{
                    scope="guide",intent="kill",entityKind="mob",targetName="Leopard"}}}
            end,
        }))
        assert(api.GetPluginStatus("check.guide").state=="MISSING_HOST" and reads==0)
        hosts.TestGuide=true
        event("ADDON_LOADED","TestGuide")
        flush()
        assert(NS.UI.master.entry.names.Leopard and reads==1)
        for i=1,50 do revision=revision+1; assert(api.Invalidate(h,"step",revision)) end
        flush()
        assert(reads==2 and api.GetPluginStatus("check.guide").revision==51)
        mode="error"
        for i=1,3 do assert(api.Invalidate(h,"step")); flush() end
        assert(api.GetPluginStatus("check.guide").state=="QUARANTINED")
        assert(not NS.UI.master.entry.names.Leopard and NS.UI.master.entry.names.Waldwolf)
        mode="ready"
        assert(api.RetryPlugin(h))
        flush()
        assert(NS.UI.master.entry.names.Leopard and api.UnregisterPlugin(h))
        flush()
        assert(not NS.UI.master.entry.names.Leopard)
        local x,id,ctx=80,1,nil
        assert(api.GetCapabilities().trackerOverlay)
        hosts.Tracker=true
        local tracker=assert(api.RegisterPlugin({
            id="check.tracker",logicalSourceId="tracker:check",version="1.0.0",apiMajor=1,minApiMinor=0,
            upstream={"Tracker"},capabilities={"trackerOverlay"},
        },{
            IsAvailable=function() return true end,
            OnEnable=function(context) ctx=context end,
            IsCurrent=function(key,q) return key=="row" and q==id end,
            GetRows=function()
                if id==0 then return {} end
                return {{rowId="row",questID=id,x=x,y=100,size=18}}
            end,
        }))
        local b=QuestTargetsConnectOverlay1
        assert(b and b:IsShown() and b.entry.questID==1 and b.x==80)
        for i=1,10 do x=x+3; assert(ctx.SyncRows() and b.x==x) end
        NS.app.db.showTooltips=true
        b.mouseOver=true
        b:GetScript("OnEnter")(b)
        local oldTitle=GameTooltip.text
        quests[1].title="Updated quest title"
        NS.app:Refresh(false)
        assert(GameTooltip:IsOwned(b) and GameTooltip.text~=oldTitle and GameTooltip.text==b.entry.title)
        id=2
        b:GetScript("PreClick")(b,"LeftButton",false)
        assert(not b:GetAttribute("macrotext1") and not b:IsShown() and not GameTooltip:IsOwned(b))
        NS.app:Refresh(false)
        assert(not b:IsShown() and not b.entry)
        id=0
        assert(ctx.SyncRows() and not b:IsShown() and not b.entry)
        id=1
        assert(ctx.SyncRows() and b:IsShown())
        combat=true;event("PLAYER_REGEN_DISABLED")
        x=222
        assert(not ctx.SyncRows())
        combat=false;event("PLAYER_REGEN_ENABLED");flush()
        assert(b.x==222 and b:IsShown())
        combat=true;event("PLAYER_REGEN_DISABLED")
        assert(api.UnregisterPlugin(tracker))
        assert(not ctx.SyncRows())
        combat=false;event("PLAYER_REGEN_ENABLED");flush()
        assert(not b:IsShown() and not b.entry and not b:GetAttribute("macrotext1"))
        assert(#api.GetPluginSnapshot()==0)
    """)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('connect', type=Path)
    parser.add_argument('--core', type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as out:
        archive = args.core or pack(out)
        check_catalog(args.connect, archive)
        for pin in (11509, 16001, 20506, 50504, 120107):
            check(args.connect, archive, pin)
            print(pin, "passed")
