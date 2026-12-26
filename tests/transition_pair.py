"""Simulate clean Lua logins across both distributions using the packaged load order.

Pass a validated 1.9.21 preview, the 2.0 Core ZIP and NextConnect ZIP.
No real profiles, installed addons or player data are read.
"""
from pathlib import Path
import argparse
import json
from zipfile import ZipFile

from connect_pair import connect
from test_connect_alpha import client, load_core
from test_shared_preferences import snapshot


def rehearse(old, core, companion, interface):
    account, characters = {}, {}
    for archive in (old, core, old):
        for name, key in (('Main', 'F'), ('Alt', 'G')):
            lua = client()
            with ZipFile(archive) as source:
                toc = source.read('QuestTargets/QuestTargets.toc').decode()
                version = next(l.split(': ', 1)[1] for l in toc.splitlines() if l.startswith('## Version: '))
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
                local name,key,first,modular=...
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
                boot();flush()
                assert(NS.app and NS.app.loggedIn and (not modular or NextAPI))
                local db=NS.app.db
                if first then
                    assert(#db.myTargets==0)
                    NS.MyTargets.Add(NS.app,name.." Wolf")
                    if name=="Main" then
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
                    local status=select(4,GetBuildInfo())==16001 and "missing" or "unavailable"
                    assert(welcome.items[1].status==status)
                    welcome.ok.scripts.OnClick()
                else
                    assert(not QuestTargetsConnectWelcome)
                end
                if modular or not first then assert(QuestTargetsNewsDB.connectWelcomeSeen) end
                assert(QuestTargetsNewsDB.connectNoticeSeen=="pre2-connect-v1" and not QuestTargetsNewsDB.showAutomatic)
                assert(db.masterSpacing==21 and db.showTooltips==false)
                assert(#db.myTargets==1 and db.myTargets[1]==name.." Wolf")
                assert(bodies["My Targets"]:find(name.." Wolf",1,true))
                assert(bodies.Personal=="/say untouched")
                assert(GetBindingKey(focus)==key and GetBindingAction("H")=="JUMP")
                event("PLAYER_LOGOUT")
            """, name, key, not state, archive == core)
            variables = lua.globals()
            account = {var: snapshot(variables[var]) for var in ('QuestTargetsNewsDB', 'QuestTargetsSettingsDB')}
            characters[name] = {var: snapshot(variables[var]) for var in ('QuestTargetsDB', 'bodies')}
    print(interface, '1.9.21 -> 2.0 -> 1.9.21, two characters, shared preferences, targets, macros and keys passed')


def skip_preview(old, core, companion, interface):
    """An existing account that never ran the 1.9.21 announcement."""
    lua = client()
    load_core(lua, old)
    lua.execute("""
        QuestTargetsNewsDB={onboarding="done",showAutomatic=false}
        QuestTargetsDB={language="deDE"}
        boot();flush()
        NS.MyTargets.Add(NS.app,"Forest Wolf")
        event("PLAYER_LOGOUT")
    """)
    saved = {k: snapshot(lua.globals()[k]) for k in ("QuestTargetsNewsDB","QuestTargetsDB","QuestTargetsSettingsDB")}
    assert not saved['QuestTargetsNewsDB'].get('connectNoticeSeen')
    for installed in (False, True):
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
        lua.execute("""
            if not NextConnectAPI then prepareBindingPopups() end
            boot(); flush(); tick()
            local news=QuestTargetsNewsDB
            assert(not news.connectNoticeSeen and not news.connectWelcomeSeen and not news.showAutomatic)
            if not NextConnectAPI then
                assert(bindingPopup.which=="QUESTTARGETS_CONNECT_REQUIRED")
                assert(not QuestTargetsConnectWelcome and not NS.app)
            else
                local w=assert(QuestTargetsConnectWelcome)
                assert(w:IsVisible() and NS.app.db.myTargets[1]=="Forest Wolf")
                assert(w.rows[1].plugin:GetText()=="NEXT! for RestedXP")
                assert(w.items[1].status==(select(4, GetBuildInfo())==16001 and "missing" or "unavailable"))
                w.ok.scripts.OnClick()
                assert(news.connectWelcomeSeen and not news.connectNoticeSeen)
            end
        """)
    print(interface, "1.9.20 -> 2.0, missing and working Connect passed")


def check_plugin_titles(core, companion, folder):
    """Use player-facing TOC titles, including for aliases and disabled addons."""
    tools = Path(__file__).resolve().parents[1] / 'tools'
    catalog = json.loads((tools / 'packages.json').read_text())
    pins = json.loads((tools / 'e09-preview.json').read_text())['products']
    installed = {'QuestieDB': True, 'AddonGazette': True}
    titles = {}
    for key, product in catalog.items():
        if not product.get('host'):
            continue
        with ZipFile(folder / pins[key]['file']) as archive:
            toc = archive.read(product['directory'] + '/' + product['toc']).decode()
        title = next(line[10:] for line in toc.splitlines() if line.startswith('## Title: '))
        titles[title] = product['directory']
        for name in (product['host'], *product.get('hostAliases', [])):
            installed[name] = True
    assert len(titles) == 18
    lua = client()
    lua.globals().installed = lua.table_from(installed)
    lua.execute("""
        GetBuildInfo=function() return "", "", "", 16001 end
        C_AddOns={DoesAddOnExist=function(n) return installed[n]==true end,
            IsAddOnLoaded=function() return false,false end}
        QuestTargetsNewsDB={onboarding="done",showAutomatic=false}
    """)
    connect(lua, companion)
    load_core(lua, core)
    lua.execute("""
        boot(); flush()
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
        assert rows == dict.fromkeys(titles, lua.globals().NS.L(key)), rows
        if key == 'welcomeMissing':
            for directory in titles.values():
                lua.globals().installed[directory] = True
            lua.execute('SlashCmdList.QUESTTARGETS("2.0")')
    print("All 18 packaged titles, two built-ins and all pages passed with missing and installed plugins")


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('preview', 'core', 'connect'):
        parser.add_argument(key, type=Path)
    parser.add_argument('--direct-from', type=Path, help='Additional 1.9.20 ZIP to exercise skipping the announcement')
    parser.add_argument('--plugins', type=Path, help='Directory with the verified plugin archives')
    args = parser.parse_args()
    if args.plugins:
        check_plugin_titles(args.core, args.connect, args.plugins)
    for pin in (11509, 16001, 20506, 50504, 120107):
        rehearse(args.preview, args.core, args.connect, pin)
        if args.direct_from:
            skip_preview(args.direct_from, args.core, args.connect, pin)
