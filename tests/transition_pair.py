"""Simulate clean Lua logins across both distributions using the packaged load order.

Pass a validated announcement preview, the 2.0 Core ZIP and NextConnect ZIP.
No real profiles, installed addons or player data are read.
"""
from pathlib import Path
import argparse
import json
from zipfile import ZipFile

from connect_pair import connect
from test_connect_alpha import client, load_core
from test_shared_preferences import snapshot


def version_of(archive):
    with ZipFile(archive) as source:
        toc = source.read('QuestTargets/QuestTargets.toc').decode()
    return next(line.split(': ', 1)[1] for line in toc.splitlines() if line.startswith('## Version: '))


def start_with_database_state(lua, has_provider, version=None):
    """The Forever database notice takes priority on both sides of the upgrade."""
    lua.execute("""
        local present,legacy=...
        if legacy then prepareBindingPopups() end
        NS.Database.HasProvider=function() return present end
        boot();flush()
        local db=NS.UI.databaseNotice
        if legacy and not present and select(4, GetBuildInfo())~=120107 then
            assert(bindingPopup and bindingPopup.which=="QUESTTARGETS_MISSING_QUESTIEDB",
                   bindingPopup and bindingPopup.which or "no popup")
            StaticPopup_Hide(bindingPopup.which)
        elseif select(4, GetBuildInfo())==16001 and not present then
            assert(db and db:IsVisible(), "missing database notice")
            assert(not QuestTargetsConnectNotice or not QuestTargetsConnectNotice:IsVisible())
            assert(not QuestTargetsConnectWelcome or not QuestTargetsConnectWelcome:IsVisible())
            db.ok.scripts.OnClick()
            tick();flush()
        else
            assert(not db)
        end
    """, has_provider, version == "1.9.20")


def rehearse(old, core, companion, interface, has_provider=False):
    with ZipFile(old) as source:
        announcement = 'QuestTargets/ConnectNotice.lua' in source.namelist()
    account, characters = {}, {}
    for archive in (old, core, old):
        for name, key in (('Main', 'F'), ('Alt', 'G')):
            lua = client()
            version = version_of(archive)
            lua.execute("""
                local interface,version=...
                GetBuildInfo=function() return "", "", "", interface end
                GetAddOnMetadata=function(n,k) if n=="QuestTargets" and k=="Version" then return version end end
                IsAddOnLoaded=function(n) return n=="Questie" end
                C_AddOns={DoesAddOnExist=IsAddOnLoaded}
            """, interface, version)
            if archive == core:
                connect(lua, companion)
            load_core(lua, archive)
            state = characters.get(name, {})
            for var, saved in {**account, **state}.items():
                lua.globals()[var] = lua.table_from(saved, recursive=True)
            lua.execute("""
                local key=...
                local focus="CLICK QuestTargetsFocused:LeftButton"
                SetBinding(key,focus)
                SetBinding("H","JUMP")
                SetBinding=function() error("unexpected binding write") end
                SaveBindings=SetBinding
                SetBindingClick=SetBinding
                MAX_ACCOUNT_MACROS=120
                bodies=bodies or {["Personal"]="/say untouched"}
                local index, names={},{}
                function GetMacroIndexByName(title) return index[title] or 0 end
                function GetMacroBody(slot) return bodies[names[slot]] end
                function CreateMacro(title,icon,body,private)
                    assert(private and not index[title])
                    local slot=MAX_ACCOUNT_MACROS+1
                    while names[slot] do slot=slot+1 end
                    index[title],names[slot],bodies[title]=slot,title,body
                    return slot
                end
                function EditMacro(slot,_,_,body)
                    assert(names[slot] and names[slot]~="Personal")
                    bodies[names[slot]]=body
                end
                for title,body in pairs(bodies) do CreateMacro(title,nil,body,true) end
                QuestTargetsNewsDB=QuestTargetsNewsDB or {onboarding="done",showAutomatic=false}
                QuestTargetsSettingsDB=QuestTargetsSettingsDB or {preferences={masterSpacing=21,showTooltips=false}}
            """, key)
            start_with_database_state(lua, has_provider, version)
            lua.execute("""
                local name,key,first,modular,announcement=...
                local focus="CLICK QuestTargetsFocused:LeftButton"
                assert(NS.app and NS.app.loggedIn and (not modular or NextAPI))
                local db=NS.app.db
                if first then
                    assert(#db.myTargets==0)
                    NS.MyTargets.Add(NS.app,name.." Wolf")
                    if announcement and name=="Main" then
                        local notice=assert(QuestTargetsConnectNotice)
                        assert(notice:IsVisible())
                        notice.ok.scripts.OnClick()
                    end
                end
                assert(not QuestTargetsConnectNotice or not QuestTargetsConnectNotice:IsShown())
                if modular and name=="Main" then
                    local welcome=assert(QuestTargetsConnectWelcome)
                    assert(welcome:IsVisible() and not QuestTargetsNewsDB.connectWelcomeSeen)
                    assert(welcome.rows[1].plugin:GetText()=="NEXT! for Questie")
                    local status=select(4,GetBuildInfo())==120107 and "unavailable" or "missing"
                    assert(welcome.items[1].status==status)
                    welcome.ok.scripts.OnClick()
                else
                    assert(not QuestTargetsConnectWelcome)
                end
                if modular or not first then assert(QuestTargetsNewsDB.connectWelcomeSeen) end
                assert(QuestTargetsNewsDB.connectNoticeSeen==(announcement and "pre2-connect-v1" or nil))
                assert(not QuestTargetsNewsDB.showAutomatic)
                assert(db.masterSpacing==21 and db.showTooltips==false)
                assert(#db.myTargets==1 and db.myTargets[1]==name.." Wolf")
                assert(bodies["My Targets"]:find(name.." Wolf",1,true))
                assert(bodies.Personal=="/say untouched")
                assert(GetBindingKey(focus)==key and GetBindingAction("H")=="JUMP")
                event("PLAYER_LOGOUT")
            """, name, key, not state, archive == core, announcement)
            variables = lua.globals()
            account = {var: snapshot(variables[var]) for var in ('QuestTargetsNewsDB', 'QuestTargetsSettingsDB')}
            characters[name] = {var: snapshot(variables[var]) for var in ('QuestTargetsDB', 'bodies')}
    print(interface, f'{version_of(old)} -> {version_of(core)} -> {version_of(old)}, provider={has_provider}, two characters, settings, targets, macros and keys passed')


def skip_preview(old, core, companion, interface, has_provider=False):
    """An existing account that never ran the pre-2.0 announcement."""
    lua = client()
    lua.execute("""
        local pin=...
        function GetBuildInfo() return "", "", "", pin end
        QuestTargetsNewsDB={onboarding="done",showAutomatic=false}
        QuestTargetsSettingsDB={preferences={language="deDE"}}
        QuestTargetsDB={language="deDE"}
    """, interface)
    load_core(lua, old)
    start_with_database_state(lua, has_provider, version_of(old))
    lua.execute("""
        NS.MyTargets.Add(NS.app,"Forest Wolf")
        event("PLAYER_LOGOUT")
    """)
    saved = {k: snapshot(lua.globals()[k]) for k in ("QuestTargetsNewsDB","QuestTargetsDB","QuestTargetsSettingsDB")}
    assert not saved['QuestTargetsNewsDB'].get('connectNoticeSeen')
    # A release TOC prevents WoW from running any Core code without Connect.
    # Only the recovery alpha can exercise the in-game missing dependency dialog.
    with ZipFile(core) as source:
        required = b'## Dependencies: NextConnect' in source.read('QuestTargets/QuestTargets.toc').splitlines()
    for installed in ((True,) if required else (False, True)):
        lua = client()
        lua.execute("""
            local interface=...
            GetBuildInfo=function() return "", "", "", interface end
            IsAddOnLoaded=function(n) return n=="RXPGuides" end
            C_AddOns={DoesAddOnExist=IsAddOnLoaded}
        """,interface)
        if installed:
            connect(lua, companion)
        load_core(lua, core)
        for key, data in saved.items():
            lua.globals()[key] = lua.table_from(data, recursive=True)
        if installed:
            start_with_database_state(lua, has_provider)
        else:
            lua.execute("prepareBindingPopups(); boot(); flush()")
        lua.execute("""
            tick()
            local news=QuestTargetsNewsDB
            assert(not news.connectNoticeSeen and not news.connectWelcomeSeen and not news.showAutomatic)
            if not NextConnectAPI then
                if select(4, GetBuildInfo())==16001 then
                    assert(not bindingPopup and NS.UI.connectNotice:IsVisible())
                else
                    assert(bindingPopup.which=="QUESTTARGETS_CONNECT_REQUIRED")
                end
                assert(not QuestTargetsConnectWelcome and not NS.app)
            else
                local w=assert(QuestTargetsConnectWelcome)
                assert(w:IsVisible() and NS.app.db.myTargets[1]=="Forest Wolf")
                assert(w.rows[1].plugin:GetText()=="NEXT! for RestedXP")
                assert(w.items[1].status=="missing")
                w.ok.scripts.OnClick()
                assert(news.connectWelcomeSeen and not news.connectNoticeSeen)
            end
        """)
    cases = "working Connect" if required else "missing and working Connect"
    print(interface, f"{version_of(old)} -> {version_of(core)}, provider={has_provider}, {cases} passed")


def check_plugin_titles(core, companion, folder, interface):
    """Use player-facing TOC titles, including for aliases and disabled addons."""
    tools = Path(__file__).resolve().parents[1] / 'tools'
    catalog = json.loads((tools / 'packages.json').read_text())
    pins = json.loads((tools / 'e09-preview.json').read_text())['products']
    pins.update(json.loads((tools / 'e09-transition.json').read_text()))
    supported = set()
    installed = {'QuestieDB': True, 'AddonGazette': True}
    titles = {}
    for key, product in catalog.items():
        if not product.get('host'):
            continue
        with ZipFile(folder / pins[key]['file']) as archive:
            toc = archive.read(product['directory'] + '/' + product['toc']).decode()
        title = next(line[10:] for line in toc.splitlines() if line.startswith('## Title: '))
        titles[title] = product['directory']
        if any(c['interface']==interface for c in product['flavors'].values()):
            supported.add(title)
        for name in (product['host'], *product.get('hostAliases', [])):
            installed[name] = True
    assert len(titles) == 18
    lua = client()
    lua.globals().installed = lua.table_from(installed)
    lua.execute("""
        local pin=...
        GetBuildInfo=function() return "", "", "", pin end
        C_AddOns={DoesAddOnExist=function(n) return installed[n]==true end,
            IsAddOnLoaded=function() return false,false end}
        QuestTargetsNewsDB={onboarding="done",showAutomatic=false}
    """, interface)
    connect(lua, companion)
    load_core(lua, core)
    start_with_database_state(lua, True)
    lua.execute("""
        function readList()
            local w=assert(QuestTargetsConnectWelcome)
            local result={}
            repeat
                for _,row in ipairs(w.rows) do
                    if row.host:IsShown() then
                        local name=row.plugin:GetText()
                        if name=="—" then name=row.host:GetText() end
                        assert(not result[name])
                        result[name]=row.status:GetText()
                    end
                end
                if w.page * #w.rows >= #w.items then break end
                w.nextPage.scripts.OnClick()
            until false
            w.ok.scripts.OnClick()
            return result
        end
    """)
    for key in ('welcomeMissing', 'welcomeInstalled'):
        rows = dict(lua.globals().readList())
        for builtin in ('Addon Gazette', 'QuestieDB'):
            assert rows.pop(builtin) == lua.globals().NS.L('welcomeBuiltin')
        expected = {name:lua.globals().NS.L(key if name in supported else 'welcomeUnavailable')
                    for name in titles}
        assert rows == expected, (interface, rows)
        if key == 'welcomeMissing':
            for directory in titles.values():
                lua.globals().installed[directory] = True
            lua.execute('SlashCmdList.QUESTTARGETS("2.0")')
    print(interface, "18 packaged titles, two built-ins and all pages passed with missing and installed plugins")


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('preview', 'core', 'connect'):
        parser.add_argument(key, type=Path)
    parser.add_argument('--direct-from', type=Path, action='append', default=[],
                        help='Stable ZIP to upgrade and roll back without the announcement (repeatable)')
    parser.add_argument('--plugins', type=Path, help='Directory with the verified plugin archives')
    args = parser.parse_args()
    with ZipFile(args.preview) as source:
        assert 'QuestTargets/ConnectNotice.lua' in source.namelist(), 'Expected an announcement preview'
    for pin in (11509, 16001, 20506, 50504, 120107):
        if args.plugins:
            check_plugin_titles(args.core, args.connect, args.plugins, pin)
        for provider in (False, True):
            rehearse(args.preview, args.core, args.connect, pin, provider)
            for stable in args.direct_from:
                rehearse(stable, args.core, args.connect, pin, provider)
                skip_preview(stable, args.core, args.connect, pin, provider)
