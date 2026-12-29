"""Login and diagram regressions for the last pre-2.0 build, using WoW Lua 5.1."""
import unittest

import test_quest_targets as addon


class ConnectNoticeTests(unittest.TestCase):
    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute("""
            version = "1.9.23-preview.1"
            getmetatable(UIParent).__index.EnableGamePadButton=function(self,on) self.pad=on end
            GetAddOnMetadata = function(_, key) if key == "Version" then return version end end
            QuestTargetsDB = {language="deDE"}
            QuestTargetsNewsDB = {onboarding="done", seenVersion="1.9.22", showAutomatic=false}
            function visible() return QuestTargetsConnectNotice and QuestTargetsConnectNotice:IsShown() end
            function click(b) b.scripts.OnClick(b) end
        """)

    def test_once_on_deliberate_close_even_with_automatic_notes_off(self):
        self.lua.execute("""
            boot()
            assert(visible(), "missing login notice")
            local notice, news = QuestTargetsConnectNotice, QuestTargetsNewsDB
            assert(not news.connectNoticeSeen and not QuestTargetsPatchNotes)
            assert(not news.showAutomatic and news.seenVersion=="1.9.22")
            assert(not notice.protected and notice.clampedToScreen and notice.movable)
            click(notice.ok)
            assert(messages[#messages]:find("/qt 2.0",1,true))
            assert(not visible() and news.connectNoticeSeen=="pre2-connect-v1")
            assert(not news.showAutomatic and news.seenVersion=="1.9.22" and news.onboarding=="done")
            -- A new login on a second character shares the same news table.
            QuestTargetsDB = {language="enUS"}
            version = "1.9.23"
            boot(); tick(); flush()
            assert(not visible() and not QuestTargetsPatchNotes)
            NS.PatchNotes.Open()
            assert(QuestTargetsPatchNotes.noticeButton:IsVisible())
            click(QuestTargetsPatchNotes.noticeButton)
            assert(visible() and not QuestTargetsPatchNotes:IsShown())
            assert(not notice.diagram:GetScript("OnUpdate"))
            click(notice.close)
            assert(not visible() and QuestTargetsPatchNotes:IsShown())
            local hints=0
            for _,m in ipairs(messages) do if m:find("/qt 2.0",1,true) then hints=hints+1 end end
            assert(hints==1)
        """)

    def test_login_gates_and_precedence_without_stealing_focus(self):
        self.lua.execute("""
            QuestTargetsNewsDB.showAutomatic=true
            event("ADDON_LOADED", "QuestTargets"); event("PLAYER_LOGIN"); flush()
            assert(not visible() and not QuestTargetsPatchNotes)
            event("PLAYER_ENTERING_WORLD"); tick()
            assert(not visible())
            local editing, popup=true, true
            GetCurrentKeyBoardFocus=function() if editing then return UIParent end end
            StaticPopup_IsAnyDialogShown=function() return popup end
            event("VARIABLES_LOADED"); tick()
            assert(not visible())
            popup=false; tick(); assert(not visible())
            editing=false; tick()
            assert(visible() and not QuestTargetsPatchNotes)
            click(QuestTargetsConnectNotice.close); flush()
            assert(QuestTargetsNewsDB.showAutomatic and not QuestTargetsPatchNotes)
        """)

    def test_tutorial_and_database_prompt_finish_first(self):
        self.lua.execute("""
            QuestTargetsNewsDB=nil; QuestTargetsDB=nil
            prepareBindingPopups()
            StaticPopup_IsAnyDialogShown=function() return bindingPopup and bindingPopup.shown end
            NS.Database.HasProvider=function() return false end
            NS.Core.IsRetail=function() return false end
            boot()
            assert(bindingPopup.which=="NEXT_INTRO_INVITATION" and not visible())
            StaticPopup_Hide(bindingPopup.which); tick()
            assert(bindingPopup.which=="QUESTTARGETS_MISSING_QUESTIEDB" and not visible())
            StaticPopup_Hide(bindingPopup.which); tick()
            assert(visible() and QuestTargetsNewsDB.onboarding=="done")
        """)

    def test_forever_missing_database_notice_gets_priority_at_login(self):
        self.lua.execute("""
            function GetBuildInfo() return "1.60.1", "71619", "", 16001 end
            NS.Database.HasProvider=function() return false end
            InputUtil={IsGamepadUIEnabled=function() return true end}
            boot(); tick()
            local db=assert(NS.UI.databaseNotice)
            assert(db:IsShown() and not visible(), "announcement covers the database notice")
            event("PLAYER_STARTED_MOVING"); tick()
            assert(not db:IsShown() and visible())
            click(QuestTargetsConnectNotice.ok); tick()
            assert(not visible() and QuestTargetsNewsDB.connectNoticeSeen=="pre2-connect-v1")
        """)

    def test_forever_missing_database_notice_gets_priority_after_combat(self):
        self.lua.execute("""
            function GetBuildInfo() return "1.60.1", "71619", "", 16001 end
            NS.Database.HasProvider=function() return false end
            combat=true; boot()
            assert(not visible() and NS.app.databaseNoticePending)
            combat=false; event("PLAYER_REGEN_ENABLED"); tick()
            local db=assert(NS.UI.databaseNotice)
            assert(db:IsShown() and not visible(), "two dialogs after combat")
            click(db.ok); tick()
            assert(not db:IsShown() and visible())
        """)

    def test_manual_command_waits_for_forever_database_notice_even_after_acknowledgment(self):
        self.lua.execute("""
            function GetBuildInfo() return "1.60.1", "71619", "", 16001 end
            NS.Database.HasProvider=function() return false end
            QuestTargetsNewsDB.connectNoticeSeen="pre2-connect-v1"
            boot()
            local db=assert(NS.UI.databaseNotice)
            SlashCmdList.QUESTTARGETS("2.0")
            assert(db:IsShown() and not visible(), "command covers the database notice")
            tick(); assert(not visible())
            click(db.ok); tick()
            assert(not db:IsShown() and visible())
            click(QuestTargetsConnectNotice.ok); tick()
            assert(not visible() and not QuestTargetsPatchNotes)
        """)

    def test_patch_notes_request_waits_for_forever_database_notice_and_returns_once(self):
        self.lua.execute("""
            function GetBuildInfo() return "1.60.1", "71619", "", 16001 end
            NS.Database.HasProvider=function() return false end
            InputUtil={IsGamepadUIEnabled=function() return true end}
            combat=true; boot()
            combat=false; event("PLAYER_REGEN_ENABLED"); tick()
            local db=assert(NS.UI.databaseNotice)
            NS.PatchNotes.Open()
            local notes=QuestTargetsPatchNotes
            click(notes.noticeButton)
            assert(db:IsShown() and not visible(), "button covers the database notice")
            assert(not notes:IsShown() and not QuestTargetsNewsDB.connectNoticeSeen)
            SlashCmdList.QUESTTARGETS("2.0"); tick()
            assert(not visible())
            event("PLAYER_STARTED_MOVING"); tick()
            assert(not db:IsShown() and visible() and not notes:IsShown())
            assert(not QuestTargetsConnectNotice.diagram:GetScript("OnUpdate"))
            click(QuestTargetsConnectNotice.close); tick()
            assert(notes:IsShown() and not visible())
            click(notes.close); tick()
            assert(not visible() and QuestTargetsNewsDB.connectNoticeSeen=="pre2-connect-v1")
        """)

    def test_combat_and_world_transitions_preserve_page_without_acknowledgment(self):
        self.lua.execute("""
            combat=true; boot()
            assert(not visible())
            combat=false; event("PLAYER_REGEN_ENABLED"); tick()
            assert(visible())
            local w=QuestTargetsConnectNotice
            click(w.more); assert(w.details and not w.diagram:IsShown())
            combat=true; event("PLAYER_REGEN_DISABLED")
            assert(not visible() and not QuestTargetsNewsDB.connectNoticeSeen)
            combat=false; event("PLAYER_REGEN_ENABLED"); tick()
            assert(visible() and w.details)
            click(w.more)
            event("PLAYER_LEAVING_WORLD"); tick()
            assert(not visible() and not QuestTargetsNewsDB.connectNoticeSeen)
            event("PLAYER_ENTERING_WORLD"); tick()
            assert(visible() and not w.details and not w.diagram:GetScript("OnUpdate"))
            event("PLAYER_LOGOUT"); tick()
            assert(not visible() and not QuestTargetsNewsDB.connectNoticeSeen)
        """)

    def test_actual_flow_and_finite_animation(self):
        self.lua.execute("""
            boot()
            local w=assert(QuestTargetsConnectNotice)
            local d=w.diagram
            assert(d.plugin:GetText()=="Next! for RestedXP" and d.connect:GetText()=="Next! Connect")
            assert(d.core:GetText()=="Next!" and d.required:GetText():find("Basis"))
            assert(d.plugin.point[4]>d.connect.point[4] and d.connect.point[4]>d.core.point[4])
            assert(w.lines[1]:GetText():find("^Vielen Dank") and w.lines[2]:GetText():find("20"))
            assert(d.target:GetText()=="Targeting" and d.bridge:GetText()=="Plugin-Brücke")
            local animate=assert(d:GetScript("OnUpdate"))
            animate(d, .28); assert(d.glow[1].alpha>0 and d.glow[2].alpha==0)
            animate(d, 1); assert(d.glow[2].alpha>0 and d.glow[3].alpha>0)
            animate(d, 1); assert(not d:GetScript("OnUpdate"))
            click(w.more)
            assert(w.details and w.rows[3].name:GetText()==NS.L("noticeUnknown"))
            NS.app.db.language="enUS"; NS.UI.ApplyLanguage(NS.app)
            assert(w.details and w.ok:GetText()=="Close")
            assert(not QuestTargetsNewsDB.connectNoticeSeen)
            click(w.more); assert(not d:GetScript("OnUpdate"))
            w.scripts.OnKeyDown(w,"W"); assert(visible())
            w.scripts.OnKeyDown(w,"ESCAPE")
            assert(not visible() and QuestTargetsNewsDB.connectNoticeSeen)
        """)

    def test_reduced_motion_gamepad_and_no_completion_on_unsolicited_hide(self):
        self.lua.execute("""
            GetCVarBool=function(key) return key=="CameraReduceUnexpectedMovement" end
            boot()
            local w=assert(QuestTargetsConnectNotice)
            assert(w.diagram:IsVisible() and not w.diagram:GetScript("OnUpdate"))
            w:Hide(); if w.scripts.OnHide then w.scripts.OnHide(w) end
            assert(not QuestTargetsNewsDB.connectNoticeSeen)
            SlashCmdList.QUESTTARGETS("2.0")
            assert(visible())
            w.scripts.OnGamePadButtonDown(w,"PAD2")
            assert(not visible() and QuestTargetsNewsDB.connectNoticeSeen)
        """)

    def test_no_campaign_on_older_or_20_clients(self):
        self.lua.execute("""
            for _,v in ipairs({"1.9.20", "1.9.21", "1.9.22", "2.0.0-alpha.7", "2.0.0", "1.9.230"}) do
                version=v; boot(); tick(); flush()
                assert(not QuestTargetsConnectNotice and not QuestTargetsNewsDB.connectNoticeSeen)
            end
        """)

    def test_patch_notes_and_announcement_never_obscure_each_other(self):
        self.lua.execute("""
            boot()
            assert(visible())
            NS.PatchNotes.Open()
            assert(not visible() and QuestTargetsPatchNotes:IsShown())
            local hints=0
            for _,m in ipairs(messages) do if m:find("/qt 2.0",1,true) then hints=hints+1 end end
            assert(hints==0)
            tick()
            assert(not visible() and not QuestTargetsNewsDB.connectNoticeSeen)
            click(QuestTargetsPatchNotes.close); tick()
            assert(visible() and not QuestTargetsConnectNotice.diagram:GetScript("OnUpdate"))
            click(QuestTargetsConnectNotice.ok)
            NS.PatchNotes.Open()
            SlashCmdList.QUESTTARGETS("2.0")
            assert(visible() and not QuestTargetsPatchNotes:IsShown())
            click(QuestTargetsConnectNotice.ok)
            assert(QuestTargetsPatchNotes:IsShown())
        """)

    def test_native_arrow_points_to_connect_and_plus_joins_pair(self):
        self.lua.execute("""
            local methods=getmetatable(UIParent).__index
            local strokes={}
            function methods:CreateLine()
                local line=self:CreateTexture()
                line.SetStartPoint=function(s,_,_,x,y) s.x,s.y=x,y end
                line.SetEndPoint=function(s,_,_,x,y) s.x2,s.y2=x,y end
                line.SetThickness=function() end
                strokes[#strokes+1]=line
                return line
            end
            boot()
            assert(#strokes==3)
            local d=QuestTargetsConnectNotice.diagram
            local function left(index,source,destination)
                local shaft=strokes[index]
                assert(shaft.x2<source.point[4] and shaft.x>destination.point[4])
                assert(shaft.x<shaft.x2 and shaft.y==shaft.y2)
                for i=index+1,index+2 do
                    assert(strokes[i].x==shaft.x and strokes[i].x2>shaft.x)
                end
                assert(strokes[index+1].y2>shaft.y and strokes[index+2].y2<shaft.y)
            end
            left(1,d.plugin,d.connect)
            assert(d.plus:GetText()=="+" and d.plus.point[4]>d.core.point[4] and d.plus.point[4]<d.connect.point[4])
        """)

    def test_scrollable_translation_and_small_screen_do_not_hide_actions(self):
        self.lua.execute("""
            IsAddOnLoaded=function() return true end
            UIParent:SetSize(550,360)
            local methods=getmetatable(UIParent).__index
            local measure=methods.GetStringHeight
            methods.GetStringHeight=function(line)
                if line.parent== (QuestTargetsConnectNotice and QuestTargetsConnectNotice.content)
                   and line.width==QuestTargetsConnectNotice.content.width then return 98 end
                return measure(line)
            end
            boot()
            local w=QuestTargetsConnectNotice
            assert(w.scale>0 and w.scale*w.height<360 and w.scale*w.width<550)
            assert(w.scrollRange>0 and w.scrollbar:IsVisible())
            w.scroll.scripts.OnMouseWheel(w.scroll,-100)
            assert(w.scroll.verticalScroll==w.scrollRange and w.ok:IsVisible() and w.more:IsVisible())
            click(w.more); assert(w.scroll.verticalScroll==0)
            w.scroll.scripts.OnMouseWheel(w.scroll,-1)
            local y=w.scroll.verticalScroll
            combat=true; event("PLAYER_REGEN_DISABLED")
            combat=false; event("PLAYER_REGEN_ENABLED")
            assert(w:IsShown() and w.details and w.scroll.verticalScroll==y)
        """)

    def test_hidden_ui_and_account_question_defer_the_first_announcement(self):
        self.lua.execute("""
            UIParent:Hide()
            boot()
            assert(not visible())
            NS.Preferences.promptPending=true
            UIParent:Show(); tick()
            assert(not visible())
            NS.Preferences.promptPending=nil
            NS.UI.bindingCapture={}
            tick(); assert(not visible())
            NS.UI.bindingCapture=nil; tick()
            assert(visible())
        """)

    def test_personal_checklist_includes_only_active_hosts_and_builtin_separately(self):
        self.lua.execute("""
            local active={Questie=true,RareScanner=true,QuestieDB=true,AddonGazette=true,NextQuestie=true}
            C_AddOns={IsAddOnLoaded=function(n) return active[n] or false end,
              DoesAddOnExist=function(n) return active[n] or n=="RXPGuides" or n=="OpenXP" end,
              GetAddOnEnableState=function(n) return n=="RXPGuides" and 2 or 0 end}
            boot()
            local w=QuestTargetsConnectNotice
            assert(w.diagram.plugin:GetText()=="Next! for Questie")
            assert(w.diagram.example:GetText()=="Beispiel · Questie")
            click(w.more)
            assert(w.rows[1].name:GetText()=="[x] Next!" and w.rows[2].name:GetText()=="[ ] Next! Connect")
            assert(w.rows[3].name:GetText()=="[x] Next! for Questie")
            assert(w.rows[4].name:GetText()=="[ ] Next! for RestedXP")
            assert(w.rows[5].name:GetText()=="[ ] Next! for RareScanner")
            assert(w.rows[6].name:GetText()=="QuestieDB" and w.rows[7].name:GetText()=="Addon Gazette")
            assert(w.builtIn:IsVisible() and not w.rows[8].name:IsVisible())
            active.Questie=nil; active.QuestieDB=nil; active.AddonGazette=nil; active.NextConnect=true
            click(w.more)
            assert(w.diagram.plugin:GetText()=="Next! for RareScanner")
            click(w.more)
            assert(not w.builtIn:IsVisible() and not w.rows[5].name:IsVisible())
            assert(w.rows[2].name:GetText()=="[x] Next! Connect")
        """)

    def test_all_18_products_and_legacy_aliases(self):
        self.lua.execute("""
            local hosts={Questie="Questie",RXPGuides="RestedXP",OpenXP="OpenXP",Polestar="Polestar",
              Guidelime="Guidelime",AdventureGuideForever="Adventure Guide Forever",WoWPro="WoW-Pro Guides",
              WoWPro_Leveling="WoW-Pro Guides",FollowTheArrow="Follow The Arrow",ItemTree="ItemTree",
              EllesmereUIQuestTracker="EllesmereUI",FlareUI="FlareUI",DaylightUI="DaylightUI",
              DaylightUI_Quests="DaylightUI",OneMoreQuest="OneMoreQuest",QuestonForever="Queston Forever",
              RareScanner="RareScanner",SilverDragon="SilverDragon",Bartender4="Bartender4",
              ShortestPathForever="Shortest Path Forever"}
            local selected
            IsAddOnLoaded=function(n) return selected==n or (selected=="all" and hosts[n]~=nil) end
            boot()
            local w=QuestTargetsConnectNotice
            for host,name in pairs(hosts) do
                selected=host
                click(w.more)
                assert(w.rows[3].name:GetText()=="[ ] Next! for "..name,host)
                assert(not w.rows[4].name:IsVisible())
                click(w.more)
                assert(w.diagram.plugin:GetText()=="Next! for "..name,host)
            end
            selected="all"; click(w.more)
            assert(w.rows[20].name:IsVisible() and not w.rows[21].name:IsVisible())
            assert(w.scrollRange>0 and w.more:IsVisible() and w.ok:IsVisible())
        """)

    def test_empty_and_unknown_are_distinct_and_read_only(self):
        self.lua.execute("""
            local reads=0
            C_AddOns={IsAddOnLoaded=function(n) return false end,
              DoesAddOnExist=function(n) if n=="WoWPro_Leveling" then reads=reads+1 end; return n=="QuestieDB" end,GetAddOnEnableState=function() return 0 end}
            boot()
            local w=QuestTargetsConnectNotice
            assert(w.diagram.plugin:GetText()==NS.L("noticeEmpty"))
            assert(not w.diagram.arrow:IsVisible() and not w.diagram:GetScript("OnUpdate"))
            local before=reads
            tick();tick();tick();assert(reads==before)
            click(w.more); assert(w.rows[3].name:GetText()==NS.L("noticeNone") and not w.builtIn:IsVisible())
            C_AddOns.IsAddOnLoaded=function() error("unavailable") end
            C_AddOns.DoesAddOnExist=nil; C_AddOns.GetAddOnEnableState=nil
            click(w.more); assert(w.diagram.plugin:GetText()=="Next! for RestedXP")
            click(w.more); assert(w.rows[3].name:GetText()==NS.L("noticeUnknown"))
        """)

    def test_localized_copy_and_layout_after_switching_and_scrolling(self):
        self.lua.execute("""
            IsAddOnLoaded=function(n) return n=="ShortestPathForever" end
            boot()
            local w=QuestTargetsConnectNotice
            for _,code in ipairs(NS.LANGUAGES) do
                NS.app.db.language=code; NS.UI.ApplyLanguage(NS.app)
                assert(w.lines[2]:GetText():find("20") and w.lines[2]:GetText():find("RareScanner"),code)
                assert(w.lines[3]:GetText():find("QuestieDB") and w.lines[3]:GetText():find("Addon Gazette"),code)
                assert(w.lines[4]:GetText():find("NextConnect",1,true),code)
                assert(w.diagram.plus:IsVisible() and w.diagram.arrow:IsVisible(),code)
                assert(w.diagram.plugin.width==w.diagram.connect.width and w.diagram.core.width==w.diagram.connect.width)
                assert(-w.diagram.point[5]>=-w.lines[4].point[5]+w.lines[4]:GetStringHeight())
                assert(w.today:IsVisible() and w.more.point[1]=="BOTTOMLEFT" and w.ok.point[1]=="BOTTOMRIGHT")
                click(w.more)
                assert(w.install:GetText():find("CurseForge") and w.install:GetText():find("WowUp") and w.install:GetText():find("Wago"))
                assert(not w.today:IsVisible() and not w.diagram:IsVisible())
                assert(w.rows[3].name:GetText()=="[ ] Next! for Shortest Path Forever")
                click(w.more)
            end
        """)

    def test_animation_travels_left_only_to_bridge(self):
        self.lua.execute("""
            boot()
            local d=QuestTargetsConnectNotice.diagram
            local advance=d:GetScript("OnUpdate")
            advance(d,.8)
            local x=d.pulse.point[4]
            advance(d,.25)
            assert(d.pulse.point[4]<x and d.pulse.point[4]>d.connect.point[4])
            advance(d,.5);assert(not d.pulse:IsShown())
            click(QuestTargetsConnectNotice.more)
            assert(not d:GetScript("OnUpdate") and not d.pulse:IsShown())
        """)

    def test_loading_is_not_fully_loaded_and_no_false_matches_if_disabled(self):
        self.lua.execute("""
            C_AddOns={IsAddOnLoaded=function(n) return true,n=="RareScanner" end,
                GetAddOnEnableState=function() return 0 end}
            boot()
            local w=QuestTargetsConnectNotice
            assert(w.diagram.plugin:GetText()=="Next! for RareScanner")
            click(w.more)
            assert(w.rows[3].name:GetText()=="[ ] Next! for RareScanner")
            assert(not w.rows[4].name:IsVisible() and not w.builtIn:IsVisible())
        """)

    def test_only_the_current_characters_enabled_addons_are_suggested(self):
        self.lua.execute("""
            local original=UnitGUID
            UnitGUID=function(u) if u=="player" then return "Player-123" end return original(u) end
            C_AddOns={IsAddOnLoaded=function() return false,false end,
              DoesAddOnExist=function(n) return n=="Questie" or n=="RXPGuides" end,
              GetAddOnEnableState=function(n,who)
                  if not who then return 1 end -- enabled for some other characters
                  return who=="Player-123" and n=="RXPGuides" and 2 or 0
              end}
            boot()
            local w=QuestTargetsConnectNotice
            assert(w.diagram.plugin:GetText()=="Next! for RestedXP")
            click(w.more)
            assert(w.rows[3].name:GetText()=="[ ] Next! for RestedXP" and not w.rows[4].name:IsVisible())
        """)

    def test_footer_uses_native_hover_and_matching_unobstructed_buttons_on_both_pages(self):
        self.lua.execute("""
            boot()
            local w=QuestTargetsConnectNotice
            for _,code in ipairs(NS.LANGUAGES) do
                NS.app.db.language=code
                NS.UI.ApplyLanguage(NS.app)
                for _,details in ipairs({false,true}) do
                    assert(w.details==details)
                    for _,button in ipairs({w.more,w.ok}) do
                        assert(button.template=="UIPanelButtonTemplate",code)
                        -- The mock records only addon-created textures. An opaque
                        -- HIGHLIGHT covers ButtonText, even with no OnEnter script.
                        assert(not button.textures or #button.textures==0,code)
                        assert(not button.scripts.OnEnter and not button.scripts.OnLeave,code)
                        assert(button:IsVisible() and button:GetText()~="",code)
                    end
                    assert(w.more:GetText()==NS.L(details and "tutorialBack" or "noticeMore"))
                    assert(w.ok:GetText()==NS.L(details and "noticeClose" or "noticeOK"))
                    assert(w.more.height==w.ok.height and w.more.point[5]==w.ok.point[5])
                    assert(w.more.point[4]==-w.ok.point[4])
                    assert((details and w.more.width==w.ok.width) or (not details and w.more.width>w.ok.width))
                    click(w.more)
                end
            end
        """)
