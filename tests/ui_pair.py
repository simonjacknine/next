"""E08 cross-product checks. Exercise the exact alpha TOCs, never the legacy adapters."""
from argparse import ArgumentParser
from pathlib import Path
import unittest
from unittest.mock import patch

from guide_pair import CATALOG, product
from pilot_pair import client, connect, load_core, plugin
from test_quest_targets import QuestTargetsTests
from test_shortest_path import ShortestPathTests
from test_target_picker_ui import TargetPickerUITests
from test_gamepad_picker import GamepadPickerTests


PICKER = ("bartender4", "shortestpathforever")


def install(lua, args, key):
    plugin(lua, product(args.products, key), CATALOG[key]["host"], key)


def session(args, plugins=PICKER):
    lua = client()
    lua.execute("""
        function GetBuildInfo() return "", "", "", 16001 end
        C_AddOns={IsAddOnLoaded=function(name)
            local loaded=(name=="ShortestPathForever" and ShortestPathForever~=nil)
                or (name=="Bartender4" and type(LibStub)=="table")
            return loaded,loaded
        end}
        function toggle(key,enabled)
            local handle=peer.byId["jacknine.next."..key].handle
            assert(NextConnectAPI.SetPluginEnabled(handle,enabled))
        end
    """)
    connect(lua, product(args.products, "connect"))
    load_core(lua, args.core)
    for key in plugins:
        install(lua, args, key)
    return lua


def regressions(args):
    # Reuse the standalone assertions with the real Connect handshake.
    def setup(case):
        case.lua = session(args)

    suite = unittest.TestSuite()
    with patch.object(QuestTargetsTests, "setUp", setup), patch.object(
            TargetPickerUITests, "setUp", setup), patch.object(ShortestPathTests, "setUp", setup):
        for case in [ShortestPathTests, TargetPickerUITests, GamepadPickerTests]:
            suite.addTests(unittest.defaultTestLoader.loadTestsFromTestCase(case))
        result = unittest.TextTestRunner().run(suite)
        if not result.wasSuccessful():
            raise SystemExit(1)


def toggles(args):
    case = ShortestPathTests()
    case.lua = lua = session(args, ())
    case.ready()
    lua.execute("""
        row=start()
        assert(not NextAPI.Navigate and not NextConnectAPI.Navigate)
        assert(not NS.ConnectPicker.Open("navigation:shortestpathforever","foreign.id",{}))
        assert(not row:GetAttribute("shift-type1") and press(row,false)=="macro")
        row=openRow(1,"Waldwolf")
    """)
    install(lua, args, "shortestpathforever")
    lua.execute("""
        assert(NS.PickerNavigation.Available() and row:GetAttribute("shift-type1")=="")
        assert(requests==0 and #calls==0)
        assert(press(row,true)=="" and #calls==1 and requests==1)
        row=openRow(1,"Waldwolf")
        toggle("shortestpathforever",false)
        assert(not row:GetAttribute("shift-type1") and not NS.PickerNavigation.Available())
        toggle("shortestpathforever",true)
        assert(row:GetAttribute("shift-type1")=="")
        combat=true; event("PLAYER_REGEN_DISABLED")
        toggle("shortestpathforever",false)
        assert(press(row,true)=="" and requests==1)
        combat=false; event("PLAYER_REGEN_ENABLED"); flush()
        assert(requests==1 and #calls==1 and not NS.PickerNavigation.Available())
    """)
    lua = session(args)
    lua.execute("""
        local buttons,bars={},{}
        local measurements,lists,callbacks,actions=0,0,0,0
        for i=1,10 do
            local bar=CreateFrame("Frame","TestBar"..i,UIParent)
            bars[i]=bar
            function bar:UpdateButtonLayout() end
            function bar:GetSize() measurements=measurements+1;return 40,440 end
            function bar:StartMoving() end
            function bar:SavePosition() end
            for j=1,12 do
                local slot=(i-1)*12+j
                local name="BT4Button"..slot
                local button=CreateFrame("Button",name,bar,"SecureActionButtonTemplate")
                function button:GetName() return name end
                button:SetSize(36,36)
                button.left,button.top=50*i,40*j
                button:SetAttribute("action",slot); button:SetAttribute("type","action")
                buttons[button]=true
            end
        end
        local bar,btn=bars[1],BT4Button4
        local lab={
            GetAllButtons=function() lists=lists+1;return buttons end,
            RegisterCallback=function() callbacks=callbacks+1 end,
        }
        local prior=LibStub
        LibStub=setmetatable({GetLibrary=function(_,name)
            if name=="LibActionButton-1.0" then return lab end
        end},{__call=function(_,...) return prior(...) end})
        function GetActionInfo(slot)
            actions=actions+1
            if slot==4 then return "macro",121 end
        end
        NS.MasterMacro.OwnedIndex=function() return 121 end
        QuestTargetsDB={showPickerMacroArrow=true,masterMacroEnabled=true}
        boot()
        local arrow=assert(NS.PickerLaunchers.TutorialArrow(NS.app,"macro"))
        assert(arrow:GetParent()==btn and arrow:isPickerSlotCurrent())
        local warm=measurements
        actions=0
        for i=1,100 do event("ACTIONBAR_SLOT_CHANGED",4);flush() end
        assert(lists==1 and callbacks==1 and measurements==warm)
        assert(actions>=12000,"recheck each slot even when geometry is cached")
        bar:UpdateButtonLayout()
        assert(measurements>warm)
        local before=measurements
        bar:StartMoving()
        bar.isMoving=true
        local worker=frames[#frames]
        local move=assert(worker:GetScript("OnUpdate"))
        actions=0
        for i=1,100 do
            btn.left=i%2==0 and 5 or UIParent:GetWidth()-42
            move(worker,.01)
            assert(arrow.pickerSide==(i%2==0 and "right" or "left"))
        end
        assert(actions==0 and lists==1)
        assert(before==measurements,"dragging should reuse button identities and bar dimensions")
        bar.isMoving=nil
        bar:SavePosition()
        assert(not worker:GetScript("OnUpdate"))
        toggle("bartender4",false)
        assert(not arrow:IsShown() and not arrow:GetAttribute("qtMacroIndex") and not arrow:isPickerSlotCurrent())
        toggle("bartender4",true)
        assert(arrow:IsShown() and arrow:isPickerSlotCurrent() and lists==2)
        combat=true; event("PLAYER_REGEN_DISABLED")
        toggle("bartender4",false)
        combat=false; event("PLAYER_REGEN_ENABLED"); flush()
        assert(not arrow:IsShown() and not arrow:GetAttribute("qtMacroIndex"))
        assert(not NS.PickerLaunchers.TutorialArrow(NS.app,"macro"))
    """)


def all_plugins(args):
    lua = session(args, [k for k in CATALOG if k not in ("core","connect")])
    lua.execute("""
        boot()
        local rows = NextConnectAPI.GetPluginSnapshot()
        assert(#rows==18 and NS.UI.master)
        for _,language in ipairs(NS.LANGUAGES) do
            NS.app.db.language=language
            assert(NS.L("showPickerMacroArrowTip"):find("NextBartender4",1,true))
        end
        for _,status in ipairs(rows) do
            assert(status.state=="MISSING_HOST" or status.state=="USER_DISABLED",status.id..status.state)
        end
        NS.TargetPicker.Toggle(NS.app)
        assert(NS.TargetPicker.frame:IsShown() and not NS.PickerNavigation.Available())
    """)


if __name__ == "__main__":
    parser = ArgumentParser()
    parser.add_argument("products",type=Path)
    parser.add_argument("--core",required=True,type=Path)
    args = parser.parse_args()
    regressions(args)
    toggles(args)
    all_plugins(args)
    print("Picker, gamepad, navigation, plugin toggles and 18-plugin cold start passed")
