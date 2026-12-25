"""Emit comparable Lua observations for two checkouts. See docs/architecture/e01.md."""
import argparse
import json

from test_zone_performance import ZonePerformanceTests
import test_quest_targets as addon
import test_quest_targets_master_macro as harness
import test_quest_targets_proximity as spatial


INTERFACES = [(16001, 'Forever'), (11509, 'Vanilla'), (120107, None), (20506, 'TBC'), (50504, 'Mists')]


def trace(interface, flavor, use_db, managed):
    case = ZonePerformanceTests()
    addon.QuestTargetsTests.setUp(case)
    harness.MasterMacroTests.mock_macros(case, interface)
    spatial.ProximityTests.spatial(case)
    lua = case.lua
    lua.execute('''
        local flavor, use_db, managed = ...
        if not use_db then LibQuestieDB=nil
        elseif flavor then LibQuestieDB.flavor.name=flavor end
        local baseLib=LibStub
        rxpCalls=0
        kind=1
        local rxp={RXPFrame={activeSteps={}}, GetCreatureName=function(id) return id end,
          targeting={GetCurrentTargets=function()
             rxpCalls=rxpCalls+1
             if kind==1 then return {"Mage"},{"Waldwolf","Fox"},{"Watcher"} end
             if kind==2 then return {},{"Fox","Bear"},{} end
             return {},{},{}
          end}}
        LibStub=function(name,...)
          if name=='AceAddon-3.0' then return {GetAddon=function()return rxp end} end
          return baseLib(name,...)
        end
        Polestar={Engine={
            GetStepIndex=function()return 1 end,
            GetStepView=function()return {current=2,goals={
                {t='kill',status='active',subject='Fox'},
                {t='turnin',status='active',npcName='Guide',map=1412,x=55,y=50}}}end}}
        QuestTargetsDB={myTargets={'Scout','Waldwolf'},masterAllModules=true,restedXPIntegration=true}
        if not managed then QuestTargetsDB.masterMacroEnabled=false end
        boot()
        local app,master=NS.app,NS.UI.master
        function observe(i)
            kind=i%3+1
            px=.4+i/100
            app.db.restedXPIntegration=i%5~=0
            app.db.polestarIntegration=i%4~=0
            app.db.masterAllModules=i%6~=0
            app.db.myTargetsIntegration=i%7~=0
            if i%2==0 then event("ZONE_CHANGED");flush() else app:Poll() end
            local e=master.entry
            local m=NS.UI.PrepareMaster(app)
            local blue=NS.RestedXP.button
            local friendly={}
            for _,n in ipairs(e.nameList) do
                if e.finisherNames[n] then friendly[#friendly+1]=n end
            end
            return e.name,table.concat(e.nameList,'/'),table.concat(friendly,'/'),m,
                macroBody,master:GetAttribute('macrotext1'),blue and blue:GetAttribute('macrotext1'),
                blue and blue:IsShown(),reads,rxpCalls,edits,NS.Diagnostics.FeedbackSnapshot(app)
        end
    ''', flavor, use_db, managed)
    assert lua.eval('NS.Database.Provider() ~= nil') == (use_db and flavor is not None)
    assert lua.eval('NS.app.db.masterMacroEnabled') == managed
    for i in range(1, 31):
        values = lua.globals().observe(i)
        print(json.dumps([interface, use_db, managed, i, *values], ensure_ascii=False))


def instruction_counts():
    # Keep the Lua loop and debug hook identical in both checkouts. No wall-time thresholds.
    for mode in ('poll', 'sync', 'subzone', 'zone', 'click'):
        case = ZonePerformanceTests()
        case.setUp()
        lua = case.lua
        lua.execute('''
            boot()
            local sync = (NS.TargetActions or NS.RestedXP).Sync
            local app = NS.app
            local modes = {
                poll=function() app:Poll() end,
                sync=function() sync(app, false) end,
                subzone=function() event('ZONE_CHANGED'); event('ZONE_CHANGED_INDOORS'); flush() end,
                zone=function()
                    zone=zone=='Forest' and 'Desert' or 'Forest'
                    event('ZONE_CHANGED_NEW_AREA')
                    flush()
                end,
                click=function() NS.UI.PrepareMaster(app) end,
            }
            function measure(id, n)
                local f = modes[id]
                for i=1,n do f() end
            end
        ''')
        lua.globals().measure(mode, 10)
        lua.globals().mode = mode
        mean = lua.execute('''
            collectgarbage("collect")
            local count = 0
            local function tick() count = count + 1 end
            debug.sethook(tick, "", 1)
            measure(mode, 20)
            debug.sethook()
            return count / 20
        ''')
        print(mode, mean)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--counts', action='store_true', help='Measure instruction counts instead of emitting the trace')
    if parser.parse_args().counts:
        instruction_counts()
    else:
        for interface, flavor in INTERFACES:
            for use_db in (False, True):
                for managed in (False, True):
                    trace(interface, flavor, use_db, managed)
