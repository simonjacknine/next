import unittest

from lupa.lua51 import LuaRuntime
from test_quest_targets import ROOT


class PickerLauncherTests(unittest.TestCase):
    def setUp(self):
        self.lua = LuaRuntime(unpack_returned_tuples=True)
        self.lua.execute((ROOT / "tests/quest_targets_mock.lua").read_text(encoding="utf-8"))
        for name in ("Core", "MasterMacro", "Gamepad", "Bartender", "PickerLaunchers"):
            self.lua.execute('assert(loadstring(...))("QuestTargets", NS)',
                             (ROOT / "QuestTargets" / (name + ".lua")).read_text(encoding="utf-8"))
        self.lua.execute('''
            local master = CreateFrame("Button", nil, UIParent, "SecureActionButtonTemplate")
            NS.UI = {master=master}
            master:SetSize(18,18)
            app = {loggedIn=true, blizzardVariablesLoaded=true, enteredWorld=true, db={masterMacroEnabled=true, masterMacroBody="/stopmacro"}}
            MAX_ACCOUNT_MACROS=120
            macroIndex, macroBody = 121, "/stopmacro"
            GetMacroIndexByName = function(name) return name == "Next!" and macroIndex or 0 end
            GetMacroBody = function(index) if index == macroIndex then return macroBody end end
            EditMacro = function() error("must not edit a macro") end
            CreateMacro = function() error("must not create a macro") end
            slots = {[1]={"macro",121}, [25]={"macro",122}, [26]={"macro",121}}
            function GetActionInfo(slot) return unpack(slots[slot] or {}) end
            function newSlot(name, bar, number)
                local owner = CreateFrame("Button", name, bar, "SecureActionButtonTemplate")
                owner.bar = bar
                owner.GetID = function() return number end
                owner.GetPagedID = function()
                    return 12 * (bar:GetAttribute("actionpage") - 1) + number
                end
                owner:SetSize(36,36)
                owner.left = (number - 1) * 40
                owner.top = bar == _G.bar and 80 or 180
                owner:SetAttribute("type","action")
                return owner
            end
            bar = CreateFrame("Frame", nil, UIParent)
            bar:SetAttribute("actionpage", 1)
            otherBar = CreateFrame("Frame", nil, UIParent)
            otherBar:SetAttribute("actionpage", 3)
            newSlot("ActionButton1", bar, 1)
            newSlot("MultiBarLeftButton1", otherBar, 1)
            newSlot("MultiBarLeftButton2", otherBar, 2)
            arrows = {}
            NS.TargetPicker = {BindLauncher=function(_, arrow, anchor)
                local owner = arrow.parent
                assert(not arrows[owner], "duplicate launcher")
                arrows[owner] = arrow
                arrow.anchor = anchor
            end}
        ''')

    def test_controller_mode_suppresses_both_arrows_without_changing_preferences(self):
        self.lua.execute("""
            GetBuildInfo=function() return '', '', '', 16001 end
            InputUtil={IsGamepadUIEnabled=function() return controller end}
            app.db.showPickerArrow, app.db.showPickerMacroArrow=true,true
            for _, enabled in ipairs({false,true,false}) do
                controller=enabled
                NS.PickerLaunchers.SyncMaster(app, true)
                NS.PickerLaunchers.Sync(app)
                assert(arrows[NS.UI.master]:IsShown()==not enabled)
                assert(arrows[ActionButton1]:IsShown()==not enabled)
                assert(app.db.showPickerArrow and app.db.showPickerMacroArrow)
            end
        """)

    def test_tutorial_master_arrow_respects_visibility_and_restores_settings(self):
        self.lua.execute('''
            local launchers = NS.PickerLaunchers
            app.db.showPickerArrow, app.db.showPickerMacroArrow = false, false
            app.tutorialPickerRoute = "master"
            launchers.SyncMaster(app, true)
            launchers.Sync(app)
            local master = arrows[NS.UI.master]
            assert(master:IsVisible(), "show the real master arrow during its lesson")
            assert(launchers.TutorialArrow(app, "master") == master)
            assert(not launchers.TutorialArrow(app, "macro"))
            NS.UI.master:Hide()
            assert(not launchers.TutorialArrow(app, "master"))
            NS.UI.master:Show()
            launchers.SyncMaster(app, false)
            assert(not launchers.TutorialArrow(app, "master"))
            app.tutorialPickerRoute = nil
            launchers.SyncMaster(app, true)
            assert(not master:IsShown() and NS.UI.master.clampTop == 0)
            assert(app.db.showPickerArrow == false and app.db.showPickerMacroArrow == false)
        ''')

    def test_tutorial_macro_follows_the_visible_owned_slot_with_its_option_off(self):
        self.lua.execute('''
            local launchers = NS.PickerLaunchers
            app.db.showPickerArrow, app.db.showPickerMacroArrow = false, false
            app.tutorialPickerRoute = "macro"
            macroBody = "/say edited"
            launchers.SyncMaster(app, true)
            launchers.Sync(app)
            assert(not arrows[ActionButton1], "respect ownership even during the lesson")
            macroBody = "/stopmacro"
            event("UPDATE_MACROS"); flush()
            local first, third = arrows[ActionButton1], arrows[MultiBarLeftButton2]
            assert(not arrows[MultiBarLeftButton1])
            assert(first and first:IsVisible(), "watch for the owned macro while its arrow option is off")
            assert(not launchers.TutorialArrow(app, "master"))
            assert(launchers.TutorialArrow(app, "macro") == first, "prefer the main bar for duplicates")
            bar:Hide()
            assert(launchers.TutorialArrow(app, "macro") == third)
            otherBar:Hide()
            assert(not launchers.TutorialArrow(app, "macro"))
            bar:Show()
            slots[1] = {"macro",121,"spell"}
            assert(not launchers.TutorialArrow(app, "macro"), "ignore a replaced slot before repaint")
            otherBar:Show()
            slots[25], slots[26] = {"macro",121}, nil
            event("ACTIONBAR_SLOT_CHANGED"); flush()
            local second = assert(arrows[MultiBarLeftButton1])
            assert(launchers.TutorialArrow(app, "macro") == second)
            otherBar:SetAttribute("actionpage", 4)
            assert(not launchers.TutorialArrow(app, "macro"), "reject the previous page before repaint")
            slots[37] = {"macro",121}
            event("ACTIONBAR_PAGE_CHANGED"); flush()
            assert(launchers.TutorialArrow(app, "macro") == second)
            macroBody = "/say edited again"
            assert(not launchers.TutorialArrow(app, "macro"))
            macroBody = "/stopmacro"
            app.tutorialPickerRoute = nil
            launchers.Sync(app)
            assert(not second:IsShown() and not second:GetAttribute("qtMacroIndex"))
            assert(not launchers.TutorialArrow(app, "macro"))
            assert(app.db.showPickerArrow == false and app.db.showPickerMacroArrow == false)
        ''')

    def test_ownership_moves_hidden_bars_and_preserved_button_controls(self):
        self.lua.execute(r'''
            app.db.showPickerMacroArrow=false
            NS.PickerLaunchers.SyncMaster(app, true)
            NS.PickerLaunchers.Sync(app)
            local master = arrows[NS.UI.master]
            assert(not arrows[ActionButton1], "a disabled macro arrow must stay hidden")
            assert(master:IsVisible() and master.point[1] == "BOTTOM" and master.point[2] == NS.UI.master
                and master.point[3] == "TOP" and master.anchor == master)
            assert(master.clampedToScreen, "launcher must remain reachable at the top edge of the screen")
            assert(master.point[5]>=3 and NS.UI.master.clampTop==master:GetHeight()+master.point[5])
            assert(master:GetWidth() <= NS.UI.master:GetWidth() and master:GetWidth() == master:GetHeight()*2)
            for _, texture in ipairs({master:GetNormalTexture(), master:GetHighlightTexture(), master:GetPushedTexture()}) do
                assert(texture.texture == [[Interface\AddOns\QuestTargets\Textures\PickerMasterChevron]])
                assert(texture.allPoints and table.concat(texture.texCoords, ',') == '0,1,0,1', "show the complete texture")
            end
            app.db.showPickerMacroArrow=true
            NS.PickerLaunchers.Sync(app)
            local first, third = arrows[ActionButton1], arrows[MultiBarLeftButton2]
            assert(not arrows[MultiBarLeftButton1])
            assert(master:IsVisible() and first:IsVisible() and third:IsVisible())
            assert(first.point[1]=="BOTTOM" and first.point[2]==ActionButton1 and first.point[3]=="TOP")
            assert(first.point[4]==0 and first.point[5]>=2 and first.anchor==first)
            for _, launcher in ipairs({first, third}) do
                for _, getter in ipairs({"GetNormalTexture", "GetPushedTexture", "GetHighlightTexture"}) do
                    local region = launcher[getter](launcher)
                    assert(region.texture == master[getter](master).texture, "macro must use the master chevron")
                    assert(region.allPoints and table.concat(region.texCoords, ',') == '0,1,0,1', "show all three chevrons")
                end
                assert(launcher:GetWidth() == launcher:GetHeight()*2, "preserve the chevron proportions")
            end
            app.db.showPickerArrow=false
            NS.PickerLaunchers.SyncMaster(app, true)
            NS.PickerLaunchers.Sync(app)
            assert(not master:IsShown() and first:IsVisible() and third:IsVisible())
            assert(NS.UI.master.clampTop==0)
            app.db.showPickerArrow=true
            NS.PickerLaunchers.SyncMaster(app, true)
            assert(master:IsVisible())
            assert(#first.clicks == 1 and first.clicks[1]=="LeftButtonUp" and first.passThrough[1]=="RightButton")
            assert(not ActionButton1.clicks and not ActionButton1.passThrough and ActionButton1:GetAttribute("type")=="action")
            app.db.hotkeysOnly=true
            NS.PickerLaunchers.SyncMaster(app, false)
            assert(not master:IsShown() and first:IsVisible())
            otherBar:Hide()
            assert(not third:IsVisible())
            slots[1], slots[25], slots[26] = {"spell",121}, {"macro",121}, nil
            event("ACTIONBAR_SLOT_CHANGED"); flush()
            local second = assert(arrows[MultiBarLeftButton1])
            assert(not first:IsVisible() and not second:IsVisible() and not third:IsVisible())
            otherBar:Show()
            assert(second:IsVisible() and not third:IsVisible())
            macroBody="/say manually edited"
            assert(not second:isPickerSlotCurrent() and not second:GetAttribute("qtMacroIndex"))
            event("UPDATE_MACROS")
            combat=true
            assert(not second:IsShown() and not third:GetAttribute("qtMacroIndex"))
            flush()
            combat=false
            event("PLAYER_REGEN_ENABLED"); flush()
            macroIndex, macroBody = 122, "/stopmacro"
            slots[25]={"macro",122}
            event("UPDATE_MACROS"); flush()
            assert(second:IsShown() and second:GetAttribute("qtMacroIndex")==122)
            assert(NS.MasterMacro.Toggle(app,false)=="masterMacroDisabled")
            assert(not second:IsShown())
            app.db.hotkeysOnly=false
            app.db.masterHidden=true
            NS.PickerLaunchers.Sync(app)
            assert(not second:IsShown() and not master:IsShown())
            app.db.masterHidden=false
            NS.PickerLaunchers.SyncMaster(app, true)
            assert(master:IsVisible() and not second:IsShown())
        ''')

    def test_macro_tab_stays_clear_of_stacked_slots_and_screen_edge(self):
        self.lua.execute("""
            C_EditMode={}
            app.db.showPickerMacroArrow=true
            NS.PickerLaunchers.Sync(app)
            local arrow = arrows[ActionButton1]
            assert(arrow.point[1]=='BOTTOM' and arrow.anchor==arrow)
            assert(arrow:GetFrameLevel()>ActionButton1:GetFrameLevel())
            -- The upper row is at a different effective scale.
            MultiBarLeftButton1:SetScale(0.5)
            MultiBarLeftButton1.left=20
            MultiBarLeftButton1.top=200
            NS.PickerLaunchers.Sync(app)
            assert(arrow.point[1]=='TOP' and arrow.point[4]==0 and arrow.point[5]<0)
            otherBar:Hide()
            event('EDIT_MODE_LAYOUTS_UPDATED'); flush()
            assert(arrow.point[1]=='BOTTOM' and arrow.point[5]>=2)
            ActionButton1.top=UIParent:GetHeight()-1
            event('DISPLAY_SIZE_CHANGED'); flush()
            assert(arrow.point[1]=='TOP' and arrow.point[5]<0)
            ActionButton1.top=80
            otherBar:Show()
            MultiBarLeftButton1.left=150
            event('UI_SCALE_CHANGED'); flush()
            assert(arrow.point[1]=='BOTTOM' and arrow.point[2]==ActionButton1)
            NS.PickerLaunchers.SetExpanded(true)
            assert(arrow.point[1]=='BOTTOM' and arrow.point[5]>=2, 'opening must not move the tab')
        """)

    def test_native_arrows_use_displayed_slots_and_recover_after_combat(self):
        # Exercise the real click binding with secure wrapping available.
        source = (ROOT / "QuestTargets/TargetPicker.lua").read_text(encoding="utf-8")
        self.lua.execute('assert(loadstring(...))("QuestTargets", NS)', source)
        self.lua.execute("""
            local picker=NS.TargetPicker
            picker.frame=CreateFrame("Frame", nil, UIParent)
            local clicks=0
            picker.Toggle=function() clicks=clicks+1 end
            SecureHandlerWrapScript=function() error("native arrow installed a secure click or owner hook") end
            local bind=picker.BindLauncher
            picker.BindLauncher=function(app, arrow, anchor, outOfCombatOnly)
                arrows[arrow.parent]=arrow
                bind(app, arrow, anchor, outOfCombatOnly)
            end
            C_EventUtils={IsEventValid=function() return true end}
            app.db.showPickerMacroArrow=true
            -- Era-style owner, with a displayed slot independent of its parent page.
            ActionButton1.bar=nil
            local activeSlot=13
            ActionButton1.GetPagedID=function() return activeSlot end
            slots[1], slots[13]={"macro",121},{"spell",121}
            NS.PickerLaunchers.Sync(app)
            assert(not arrows[ActionButton1])
            slots[13]={"macro",121}
            event("ACTIONBAR_SLOT_CHANGED"); flush()
            local arrow=assert(arrows[ActionButton1])
            local click=arrow:GetScript("PreClick")
            assert(arrow.drivers.visibility=="[combat] hide" and arrow:IsVisible())
            click(arrow,"LeftButton",false)
            assert(clicks==1)

            -- A separate override owner appears before the queued repaint.
            OverrideActionBar=CreateFrame("Frame",nil,UIParent)
            local override=newSlot("OverrideActionBarButton1", OverrideActionBar, 1)
            click(arrow,"LeftButton",false)
            assert(clicks==1)
            event("UPDATE_OVERRIDE_ACTIONBAR"); flush()
            assert(not arrow:IsShown() and not arrows[override])
            OverrideActionBar:Hide()
            event("UPDATE_OVERRIDE_ACTIONBAR"); flush()
            assert(arrow:IsShown())

            combat=true
            click(arrow,"LeftButton",false) -- before the visibility driver updates
            assert(clicks==1)
            arrow.shown=false -- secure [combat] hide
            for _,kind in ipairs({"spell","item","macro"}) do
                activeSlot=25
                slots[25]={kind,122}
                event("ACTIONBAR_PAGE_CHANGED"); flush()
                assert(not arrow:IsShown() and not arrow:isPickerSlotCurrent())
            end
            combat=false
            event("PLAYER_REGEN_ENABLED"); flush()
            assert(not arrow:IsShown())
            slots[25]={"macro",121}
            event("ACTIONBAR_SLOT_CHANGED"); flush()
            assert(arrow:IsShown())
            for _,subtype in ipairs({"spell","item"}) do
                slots[25]={"macro",121,subtype}
                click(arrow,"LeftButton",false)
                assert(clicks==1)
            end
            slots[25]={"macro",121}
            macroBody="/say changed by player"
            click(arrow,"LeftButton",false)
            event("UPDATE_MACROS"); flush()
            assert(clicks==1 and not arrow:IsShown())
        """)

    def test_native_creations_track_only_owned_slots_in_full_layout(self):
        self.lua.execute("""
            local children, wraps=0,0
            local bind=NS.TargetPicker.BindLauncher
            NS.TargetPicker.BindLauncher=function(...)
                children=children+1
                bind(...)
            end
            SecureHandlerWrapScript=function() wraps=wraps+1 end
            SecureHandlerSetFrameRef=function() end
            local prefixes={"ActionButton","MultiBarBottomLeftButton","MultiBarBottomRightButton",
                "MultiBarRightButton","MultiBarLeftButton","MultiBar5Button","MultiBar6Button","MultiBar7Button"}
            slots={[1]={"macro",121}}
            for page,prefix in ipairs(prefixes) do
                local parent=CreateFrame("Frame",nil,UIParent)
                parent:SetAttribute("actionpage",page)
                for number=1,12 do newSlot(prefix..number,parent,number) end
            end
            local sync=NS.PickerLaunchers.Sync
            sync(app)
            assert(children==0 and wraps==0)
            app.db.showPickerMacroArrow=true
            sync(app)
            assert(children==1 and wraps==0)
            slots[1], slots[53]=nil,{"macro",121}
            event("ACTIONBAR_SLOT_CHANGED"); flush()
            assert(children==2 and wraps==0)
            event("DISPLAY_SIZE_CHANGED"); flush()
            combat=true
            sync(app)
            combat=false
            event("PLAYER_REGEN_ENABLED"); flush()
            assert(children==2 and wraps==0)
            app.db.showPickerMacroArrow=false
            sync(app)
            for _,arrow in pairs(arrows) do
                assert(not arrow:IsShown() and not arrow.drivers.visibility)
            end
        """)

    def test_bartender_secure_updates_during_combat_follow_pages_and_slot_replacements(self):
        self.lua.execute('''
            -- Execute the addon's restricted snippets with frame handles. Only
            -- the handles may change visibility during the mock's lockdown.
            local function restricted(body, arguments, environment)
                local chunk = assert(loadstring("return function(" .. arguments .. ") " .. body .. " end"))
                setfenv(chunk, environment)
                return chunk()
            end
            local handle
            handle = function(frame)
                return {
                    GetParent = function() return handle(frame.parent) end,
                    GetID = function() return frame:GetID() end,
                    GetAttribute = function(_, key) return frame:GetAttribute(key) end,
                    GetFrameRef = function(_, key) return handle(frame.refs[key]) end,
                    Show = function() frame.shown=true end,
                    Hide = function() frame.shown=false end,
                    RunAttribute = function(self, key)
                        return restricted(frame:GetAttribute(key), "self", {GetActionInfo=GetActionInfo})(self)
                    end
                }
            end
            SecureHandlerSetFrameRef = function(frame, name, ref)
                assert(not combat)
                frame.refs = frame.refs or {}
                frame.refs[name] = ref
            end
            SecureHandlerWrapScript = function(owner, script, header, body, post)
                assert(not combat)
                owner.secureHooks=owner.secureHooks or {}
                owner.secureHooks[script]=function(name)
                    local env = {control=handle(header)}
                    local allow, message = restricted(body, "self,name", env)(handle(owner),name)
                    if allow == false then return false end
                    if script == "OnAttributeChanged" then owner.originalCalled=true end
                    if post and message then
                        return restricted(post, "self,message,name", env)(handle(owner),message,name)
                    end
                end
            end
            app.db.showPickerMacroArrow=true
            NS.PickerLaunchers.Sync(app)
            assert(not ActionButton1.secureHooks and not MultiBarLeftButton2.secureHooks)
            slots[25]={"macro",121}
            event("ACTIONBAR_SLOT_CHANGED"); flush()
            local second=assert(arrows[MultiBarLeftButton1])

            -- Bartender registers LibActionButton buttons with their own
            -- secure action/type attributes and creates more on profile edits.
            local function bartenderButton(name)
                local button = CreateFrame("Button", name, bar, "SecureActionButtonTemplate")
                button.GetName = function() return name end
                button:SetSize(36,36)
                button:SetAttribute("type", "action")
                button:SetAttribute("action", 25)
                return button
            end
            local bt, unrelated = bartenderButton("BT4Button100"), bartenderButton("AnotherAddon1")
            local onCreated
            local library = {
                GetAllButtons = function() return {[bt]=true, [unrelated]=true} end,
                RegisterCallback = function(_, eventName, callback)
                    assert(eventName=="OnButtonCreated")
                    onCreated=callback
                end,
            }
            LibStub = {GetLibrary=function(_, name, silent)
                assert(name=="LibActionButton-1.0" and silent)
                return library
            end}
            event("ADDON_LOADED", "Bartender4"); flush()
            local btArrow = assert(arrows[bt])
            assert(btArrow:IsVisible() and btArrow:isPickerSlotCurrent() and not arrows[unrelated])
            assert(btArrow.point[2] == bt and not bt.clicks and not bt.passThrough)
            local added = bartenderButton("BT4Button121")
            onCreated("OnButtonCreated", added); flush()
            assert(arrows[added]:IsVisible(), "new profile buttons must receive launchers")
            assert(second:IsVisible(), "the native launchers still work")

            combat=true
            -- The mock writes secure state directly. Only the wrapped snippets
            -- may change visibility while the normal frame methods are locked.
            bt.attributes.action=27
            bt.secureHooks.OnAttributeChanged("action")
            assert(not btArrow:IsShown() and btArrow.secureHooks.OnClick()==false)
            slots[27]={"macro",121}
            bt.secureHooks.OnAttributeChanged("pressandholdaction")
            assert(btArrow:IsShown() and btArrow.secureHooks.OnClick()==nil)
            bt.attributes.type="custom"
            bt.secureHooks.OnAttributeChanged("type")
            assert(bt.attributes.action==27 and not btArrow:IsShown() and btArrow.secureHooks.OnClick()==false)
            bt.attributes.type="action"
            bt.secureHooks.OnAttributeChanged("type")
            assert(btArrow:IsShown())
            slots[27]={"macro",121,"item"}
            assert(btArrow.secureHooks.OnClick()==false)
            combat=false
            event("PLAYER_REGEN_ENABLED"); flush()
            assert(not btArrow:IsShown() and not btArrow:isPickerSlotCurrent())

        ''')

    def test_forever_restored_macro_recovers_ownership_and_opens_picker(self):
        self.lua.execute(r'''
            local function generated(first, second, generation)
                return "/stopmacro [combat,exists,harm,nodead]\n/cleartarget"
                    .. "\n/targetexact [noexists] " .. first .. "\n/cleartarget [dead]"
                    .. "\n/targetexact [noexists] " .. second .. "\n/cleartarget [dead]"
                    .. "\n/ping [@target,exists,nodead]\n/nxt c " .. generation
            end
            local saved = generated("Kobold Miner", "Kobold Tunneler", 92)
            local restored = generated("Sam Sarsaparilla", "Young Wolf", 141)
            app.db.masterMacroBody, macroBody = saved, restored .. "\r\n"
            app.db.showPickerMacroArrow = true
            C_Ping = {SendMacroPing=function() end}
            GetMacroInfo = function() return "Next!", NS.MasterMacro.Icon, macroBody end
            NS.MasterMacro.Initialize(app)
            NS.PickerLaunchers.Sync(app)
            local arrow = arrows[ActionButton1]
            assert(arrow and arrow:IsVisible() and arrow:isPickerSlotCurrent())
            assert(NS.MasterMacro.OwnedIndex(app) == 121 and app.db.masterMacroBody == restored)
            macroBody = generated("Changed by player", "Young Wolf", 142)
            event("UPDATE_MACROS"); flush()
            assert(not arrow:IsShown() and not arrow:isPickerSlotCurrent())
            assert(not NS.MasterMacro.OwnedIndex(app) and app.db.masterMacroBody == restored)
            macroBody = restored
            event("UPDATE_MACROS"); flush()
            assert(arrow:IsShown(), "restoring the exact generated body restores the arrow")
        ''')

    def test_restored_korean_macro_and_legacy_ping_recover_ownership(self):
        for cached, saved in (('/신호', '/ping'), ('/ping', '/신호')):
            with self.subTest(cached=cached):
                self.setUp()
                self.lua.execute(r'''
                    local cached, saved = ...
                    C_Ping = {SendMacroPing=function() end}
                    local function body(command, generation)
                        SLASH_PING1 = command
                        return NS.Core.Macro("Kobold Worker", {autoPing=true}, true) .. "\n/nxt c " .. generation
                    end
                    macroBody = body(cached, 141)
                    app.db.masterMacroBody = body(saved, 92)
                    SLASH_PING1 = "/신호"
                    app.db.showPickerMacroArrow = true
                    GetMacroInfo = function() return "Next!", NS.MasterMacro.Icon, macroBody end
                    NS.MasterMacro.Initialize(app)
                    NS.PickerLaunchers.Sync(app)
                    assert(arrows[ActionButton1] and arrows[ActionButton1]:IsVisible())
                    assert(NS.MasterMacro.OwnedIndex(app) == 121 and app.db.masterMacroBody == macroBody)
                ''', cached, saved)

    def test_foreign_or_edited_macros_do_not_gain_a_picker_at_login(self):
        for change in (
            'macroBody = macroBody:gsub("/cleartarget", "/cast Fireball", 1)',
            'macroBody = macroBody:gsub("Wolf", "Wolf; /say hello")',
            'macroBody = macroBody:gsub("141$", "92")',
            'macroBody = macroBody .. "\\n/say hello"',
            'icon = 1',
            'app.db.masterMacroBody = nil',
            'app.db.masterMacroEnabled = false',
            'macroIndex = 1; slots[1] = {"macro",1}',
        ):
            with self.subTest(change=change):
                self.setUp()
                self.lua.execute(r'''
                    local start = "/stopmacro [combat,exists,harm,nodead]\n/cleartarget\n/targetexact "
                    local tail = "\n/cleartarget [dead]\n/nxt c "
                    app.db.masterMacroBody = start .. "Bear" .. tail .. "92"
                    macroBody = start .. "Wolf" .. tail .. "141"
                    app.db.showPickerMacroArrow = true
                    icon = NS.MasterMacro.Icon
                    GetMacroInfo = function() return "Next!", icon, macroBody end
                ''')
                self.lua.execute(change)
                self.lua.execute('''
                    NS.MasterMacro.Initialize(app)
                    NS.PickerLaunchers.Sync(app)
                    assert(not arrows[ActionButton1] and not NS.MasterMacro.OwnedIndex(app))
                ''')
