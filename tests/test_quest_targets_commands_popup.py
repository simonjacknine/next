"""Language and optional-provider startup behavior in the Lua addon."""
import unittest
import test_quest_targets as addon


class CommandsPopupTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_feedback_popup_places_localized_instructions_next_to_their_controls(self):
        self.lua.execute('''
            StaticPopupDialogs={}
            StaticPopup_Show=function(key, a, b, data, inserted)
                if key=='QUESTTARGETS_FEEDBACK_LINK' then qr=inserted end
            end
            boot(); NS.UI.FeedbackLink()
            assert(qr, 'feedback QR missing from copy-link popup')
            assert(qr.code.texture=='Interface\\\\AddOns\\\\QuestTargets\\\\Textures\\\\FeedbackQR')
            assert(qr.code.width==256 and qr.code.height==256)
            assert(qr.hint.text==NS.L('feedbackLink'))
            assert(qr.hint.point[2]==qr.code and qr.hint.point[3]=='BOTTOM')
            assert(StaticPopupDialogs.QUESTTARGETS_FEEDBACK_LINK.text==NS.L('feedbackQRHint'))
            local original=qr
            NS.app.db.language='deDE'; NS.UI.FeedbackLink()
            assert(qr==original and qr.hint.text==NS.L('feedbackLink'))
            assert(StaticPopupDialogs.QUESTTARGETS_FEEDBACK_LINK.text:find('Handy',1,true))
            assert(StaticPopupDialogs.QUESTTARGETS_FEEDBACK_LINK.hasEditBox)
        ''')

    def test_feedback_button_opens_copyable_site_url(self):
        self.lua.execute('''
            StaticPopupDialogs={}
            StaticPopup_Show=function(key) popup=StaticPopupDialogs[key] end
            boot(); NS.UI.Settings(NS.app)
            assert(not NS.UI.feedbackButton)
            assert(NS.UI.settings.feedbackButton:GetText()=='Feedback')
            NS.UI.settings.feedbackButton.scripts.OnClick()
            assert(popup and popup.hasEditBox)
            local box={SetText=function(self,v) self.text=v end,
                HighlightText=function(self) self.highlighted=true end,
                SetFocus=function(self) self.focused=true end}
            popup.OnShow({EditBox=box})
            assert(box.text=='https://feedback.jacknine.org/')
            assert(box.highlighted and box.focused)
            NS.app.db.language='deDE'; NS.UI.ApplyLanguage(NS.app)
            assert(NS.UI.settings.feedbackButton:GetText()==NS.L('feedback'))
        ''')

    def test_new_install_uses_wow_language_but_saved_language_wins(self):
        forever_locales = ('enUS', 'deDE', 'esES', 'esMX', 'frFR', 'ruRU', 'koKR', 'ptBR', 'zhTW', 'zhCN')
        expected = [(locale, locale) for locale in (*forever_locales, 'itIT', 'jaJP')]
        expected += [('enGB', 'enUS'), ('xxXX', 'enUS')]
        for locale, actual in expected:
            with self.subTest(locale=locale):
                self.setUp()
                self.lua.globals().clientLocale = locale
                self.lua.globals().expectedLocale = actual
                self.lua.execute('''GetLocale=function() return clientLocale end
                    boot()
                    assert(NS.LANGUAGES[NS.Language()]==expectedLocale)
                    assert(not NS.app.db.language)
                    assert(NS.LanguageSelection()==#NS.LANGUAGES+1)
                    NS.app.db.language='enUS'
                    assert(NS.Language()==1 and NS.L('settings')=='Settings')
                ''')

    def test_localized_commands_and_english_aliases(self):
        self.lua.execute('''boot()
            local examples={
                {'enUS','settings','refresh','help'},
                {'deDE','einstellungen','aktualisieren','hilfe'},
                {'esES','configuración','actualizar','ayuda'},
                {'frFR','paramètres','actualiser','aide'},
                {'trTR','ayarlar','yenile','yardım'},
                {'zhCN','设置','刷新','帮助'},
                {'ruRU','настройки','обновить','помощь'},
                {'esMX','configuración','actualizar','ayuda'},
            }
            for _,row in ipairs(examples) do
                NS.app.db.language=row[1]
                assert(NS.Command(row[2])=='settings')
                assert(NS.Command(row[3])=='refresh')
                assert(NS.Command(row[4])=='help')
                SlashCmdList.QUESTTARGETS(row[3])
                assert(NS.app.error==nil)
                SlashCmdList.QUESTTARGETS('settings')
                assert(openCategory==42)
            end
            NS.app.db.language='esES'
            SlashCmdList.QUESTTARGETS('diagnóstico')
            assert(messages[#messages]:find('Resultado tras el clic',1,true))
        ''')

    def test_missing_provider_popup_copyable_link_only_once_at_login(self):
        self.lua.execute('''
            popupCalls={}
            StaticPopupDialogs={}
            local invite
            StaticPopup_Show=function(key, _, _, data)
                if key=='NEXT_INTRO_INVITATION' then invite=data; return {} end
                popupCalls[#popupCalls+1]=key
                local box={SetText=function(self,v) self.text=v end,
                    HighlightText=function(self) self.highlighted=true end,
                    SetFocus=function(self) self.focused=true end}
                StaticPopupDialogs[key].OnShow({GetEditBox=function() return box end})
                popupEdit=box
            end
            boot()
            assert(#popupCalls==0)
            StaticPopupDialogs.NEXT_INTRO_INVITATION.OnHide(nil, invite)
            assert(#popupCalls==1)
            local key=popupCalls[1]
            assert(StaticPopupDialogs[key].hasEditBox)
            assert(popupEdit.text=='https://github.com/Questie/QuestieDB/releases/')
            assert(popupEdit.highlighted and popupEdit.focused)
            event('PLAYER_ENTERING_WORLD'); flush()
            assert(#popupCalls==1)
        ''')

    def test_loaded_provider_never_shows_missing_popup(self):
        self.lua.execute('''
            popupCalls=0
            StaticPopupDialogs={}
            StaticPopup_Show=function(key)
                if key=='QUESTTARGETS_MISSING_QUESTIEDB' then popupCalls=popupCalls+1 end
                return {}
            end
            LibQuestieDB={}
            boot()
            assert(popupCalls==0)
        ''')

    def test_named_provider_controls_startup_and_diagnostics_without_legacy_global(self):
        addon.QuestTargetsTests.database(self)
        self.lua.execute('''
            local provider=LibQuestieDB
            provider.RequireContract=nil
            LibQuestieDB=nil
            local accept=true
            GetLibQuestieDB=function(contract, name)
                assert(contract==1 and name=='QuestTargets')
                if accept then return provider end
            end
            StaticPopupDialogs={}
            local invite
            StaticPopup_Show=function(key, _, _, data)
                if key=='NEXT_INTRO_INVITATION' then invite=data; return {} end
                assert(key~='QUESTTARGETS_MISSING_QUESTIEDB', 'named provider was treated as missing')
            end
            boot()
            StaticPopupDialogs.NEXT_INTRO_INVITATION.OnHide(nil, invite)
            assert(NS.Database.Provider()==provider)
            assert(NS.Diagnostics.FeedbackSnapshot(NS.app):find('QuestieDB=active',1,true))

            accept=false
            provider.RequireContract=function() return true end
            LibQuestieDB=provider
            assert(not NS.Database.Provider())
            assert(NS.Database.status==NS.L('dbIncompatible'))
            LibQuestieDB=nil
            assert(NS.Diagnostics.FeedbackSnapshot(NS.app):find('QuestieDB=incompatible',1,true))
        ''')

    def test_forever_popup_and_select_button_keep_url_available(self):
        self.lua.execute('''
            function GetBuildInfo() return '1.60.1','70170','',16001 end
            function CopyToClipboard() error('restricted API must not be called') end
            StaticPopupDialogs={}
            local invite
            StaticPopup_Show=function(key, _, _, data)
                if key=='NEXT_INTRO_INVITATION' then invite=data; return {} end
                popup=StaticPopupDialogs[key]
            end
            QuestTargetsSettingsDB={preferences={language='enUS'}}; boot()
            StaticPopupDialogs.NEXT_INTRO_INVITATION.OnHide(nil, invite)
            assert(popup.text:find('QuestieDB Forever',1,true))
            assert(popup.text:find('QuestieDB-Forever.zip',1,true))
            assert(popup.button1=='Select URL' and popup.button2=='OK')
            local box={SetText=function(self,v) self.text=v end,
                HighlightText=function(self) self.highlighted=true end,
                SetFocus=function(self) self.focused=true end}
            assert(popup.OnAccept({EditBox=box})==true)
            assert(box.text=='https://github.com/Questie/QuestieDB/releases/')
            assert(box.highlighted and box.focused)
            for _,language in ipairs({'deDE','esES','frFR','trTR','zhCN'}) do
                NS.app.db.language=language
                assert(NS.L('dbInstallForeverText'):find('QuestieDB-Forever.zip',1,true))
            end
        ''')
