import unittest
import test_quest_targets as addon


class PatchNotesTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_reader_help_expands_once_below_the_current_release_and_resets_on_open(self):
        self.lua.execute('''
            GetAddOnMetadata=function() return '1.7.0-preview' end
            QuestTargetsDB={language='enUS'}
            boot()
            NS.PatchNotes.Open()
            local panel=QuestTargetsPatchNotes
            local help=panel.readerHelp
            local first,history=panel.cards[1],panel.cards[2]
            local range,historyY=panel.scrollRange,history.point[3]
            assert(first.heading:GetText()=='1.7.0')
            assert(help.question:GetText()=='Where can I read updates for my add-ons?')
            assert(help:IsVisible() and not help.answer:IsVisible())
            assert(-help.point[3]>=first:GetHeight() and historyY<help.point[3])
            local plus=help.icon:GetTexture()
            help.scripts.OnClick(help)
            assert(help.answer:IsVisible() and help.icon:GetTexture()~=plus)
            assert(help.answer:GetText():find('Addon Gazette',1,true))
            assert(help.answer:GetText():find('/gazette',1,true))
            local extra=panel.scrollRange-range
            assert(extra>0 and history.point[3]==historyY-extra and first.point[3]==0)
            assert(panel.scrollbar.maxValue==panel.scrollRange)
            help.scripts.OnClick(help)
            assert(not help.answer:IsVisible() and help.icon:GetTexture()==plus)
            assert(panel.scrollRange==range and history.point[3]==historyY)
            help.scripts.OnClick(help)
            panel.close.scripts.OnClick()
            NS.PatchNotes.Open()
            assert(panel.readerHelp==help and not help.answer:IsVisible())
            assert(panel.scrollRange==range and panel.scrollOffset==0)
            assert(not QuestTargetsNewsDB.showAutomatic)
        ''')

    def test_reader_help_wraps_scrolls_into_view_and_follows_language(self):
        self.lua.execute('''
            C_XMLUtil={GetTemplateInfo=function(name) if name=='MinimalScrollBar' then return {} end end}
            boot()
            NS.PatchNotes.Open()
            local panel=QuestTargetsPatchNotes
            local help=panel.readerHelp
            help.answer.GetStringHeight=function() return 112 end
            local viewport=panel.content:GetHeight()-panel.scrollRange
            local bottom=-help.point[3]+help:GetHeight()
            panel.scrollbar.scrollCallback(math.max(0,bottom-viewport)/panel.scrollRange)
            local before=panel.scrollRange
            help.scripts.OnClick(help)
            assert(panel.scrollRange>=before+112)
            assert(panel.scrollOffset+viewport>=bottom+112)
            assert(panel.scroll.verticalScroll==panel.scrollOffset)
            for _,locale in ipairs(NS.LANGUAGES) do
                NS.app.db.language=locale
                NS.UI.ApplyLanguage(NS.app)
                assert(panel.readerHelp==help and help.answer:IsVisible(),locale)
                assert(help.question:GetText()==NS.L('patchNotesReaderQuestion'),locale)
                assert(help.answer:GetText():find('Addon Gazette',1,true),locale)
                assert(help.answer:GetText():find('/gazette',1,true),locale)
                assert(not help.answer:GetText():find('**',1,true),locale)
            end
            help.scripts.OnClick(help)
            assert(not help.answer:IsShown())
        ''')

    def test_reader_help_does_not_change_the_gazette_feed_or_open_a_second_window(self):
        self.lua.execute('''
            local provider
            -- Exercise automatic notes on the latest ordinary release. The 1.9.21
            -- announcement deliberately takes their place for just that edition.
            GetAddOnMetadata=function() return "1.9.20" end
            AddonGazette={apiVersion=1, apiMinorVersion=1,
                Register=function(_,value) provider=value end}
            SlashCmdList.ADDONGAZETTE=function() error('Unexpected Gazette command') end
            QuestTargetsNewsDB={showAutomatic=true}
            boot()
            local help=QuestTargetsPatchNotes.readerHelp
            assert(help:IsVisible() and not help.answer:IsShown())
            local before=provider.getReleases()[1].markdown
            help.scripts.OnClick(help)
            local current=provider.getReleases()[1]
            assert(help.answer:IsVisible() and QuestTargetsNewsDB.showAutomatic)
            assert(current.changes and current.markdown==before)
            assert(not current.markdown:find(help.question:GetText(),1,true))
            assert(not current.markdown:find('/gazette',1,true))
        ''')

    def test_notes_stay_visible_and_keep_scroll_when_options_close(self):
        self.lua.execute('''
            UISpecialFrames={}
            boot()
            local options=NS.UI.settings
            options:Show()
            options.patchNotesButton.scripts.OnClick()
            local panel=QuestTargetsPatchNotes
            assert(panel:IsVisible() and panel.parent==UIParent)
            panel.scroll.scripts.OnMouseWheel(panel.scroll,-1)
            local offset=panel.scrollOffset
            assert(offset>0)
            options:Hide()
            -- Simulate WoW closing the other special windows alongside Options.
            for _,name in ipairs(UISpecialFrames) do
                local frame=_G[name]
                if frame and frame:IsShown() then frame:Hide() end
            end
            assert(panel:IsVisible() and panel.scrollOffset==offset)
            panel.close.scripts.OnClick()
            assert(not panel:IsShown())
        ''')

    def test_only_the_title_bar_drags_notes_and_hiding_stops_the_drag(self):
        self.lua.execute('''
            NS.PatchNotes.Open()
            local panel=QuestTargetsPatchNotes
            local title=panel.TitleContainer
            assert(panel.movable and panel.clampedToScreen)
            assert(title.mouseEnabled and title.dragButton=='LeftButton')
            assert(not panel.scripts.OnDragStart and not panel.scroll.scripts.OnDragStart)
            title.scripts.OnDragStart(title)
            assert(panel.moving)
            title.scripts.OnDragStop(title)
            assert(not panel.moving)
            title.scripts.OnDragStart(title)
            panel:Hide()
            title.scripts.OnHide(title)
            assert(not panel.moving)
        ''')

    def test_automatic_notes_default_off_and_allow_opt_in(self):
        self.lua.execute('''
            local version='1.7.3'
            GetAddOnMetadata=function() return version end
            boot()
            assert(not QuestTargetsPatchNotes)
            NS.PatchNotes.Open()
            local panel=QuestTargetsPatchNotes
            local toggle=panel.autoOpenToggle
            assert(panel:IsShown() and not toggle:GetChecked())
            assert(toggle.caption:GetText()==NS.L('patchNotesShowAutomatic'))
            toggle:SetChecked(true); toggle.scripts.OnClick(toggle)
            panel:Hide()
            version='1.7.4'; NS.PatchNotes.OnLogin(); flush()
            assert(panel:IsShown() and toggle:GetChecked() and QuestTargetsNewsDB.seenVersion=='1.7.4')
            toggle:SetChecked(false); toggle.scripts.OnClick(toggle)
            panel:Hide()
            version='1.7.5'; NS.PatchNotes.OnLogin(); flush()
            assert(not panel:IsShown() and QuestTargetsNewsDB.seenVersion=='1.7.4')
        ''')

    def test_complete_history_updates_in_place_for_each_language(self):
        self.lua.execute('''
            GetAddOnMetadata=function() return '1.7.0' end
            boot()
            NS.PatchNotes.Open()
            local panel=QuestTargetsPatchNotes
            local expected={
                enUS={'Targeting bar','Patch Notes window'},
                deDE={'Zielleiste','Patchnotes-Fenster'},
                esES={'Barra de objetivos','Ventana de notas del parche'},
                frFR={'Barre de ciblage','Fenêtre des notes de mise à jour'},
                trTR={'Hedef çubuğu','Yama notları penceresi'},
                zhCN={'目标按钮栏','更新说明窗口'},
            }
            local firstCard
            for _,locale in ipairs(NS.LANGUAGES) do
                NS.app.db.language=locale
                NS.UI.ApplyLanguage(NS.app)
                assert(panel:IsShown() and #panel.cards==26)
                assert(panel.dwarfGreeting:GetText()==NS.L('patchNotesDwarfGreeting'))
                assert(panel.murlocGreeting:GetText()==NS.L('patchNotesMurlocGreeting'))
                assert(panel.cards[26].heading:GetText()=='1.0.11')
                firstCard=firstCard or panel.cards[1]
                assert(panel.cards[1]==firstCard)
                local sections=firstCard.sections
                assert(#sections==3 and sections[1].heading:GetText()=='RareScanner', locale)
                local history = expected[locale] or (locale == "esMX" and expected.esES or expected.enUS)
                assert(sections[2].heading:GetText()==history[1], locale)
                assert(sections[3].heading:GetText()==history[2], locale)
                assert(sections[3].notes:GetText():find(' > ', 1, true), locale)
                assert(not sections[3].notes:GetText():find('→', 1, true), locale)
                for index, count in ipairs({7,3,1}) do
                    local notes=sections[index].notes:GetText()
                    local _, bullets=notes:gsub('• ', '')
                    assert(bullets==count and notes:find('|cffffd100',1,true), locale)
                    assert(not notes:find('**',1,true))
                end
            end
        ''')

    def test_uses_native_minimal_scrollbar_when_available(self):
        self.lua.execute('''
            C_XMLUtil={GetTemplateInfo=function(name) if name=='MinimalScrollBar' then return {} end end}
            NS.PatchNotes.Open()
            local panel=QuestTargetsPatchNotes
            assert(panel.scrollbar.template=='MinimalScrollBar')
            panel.scroll.scripts.OnMouseWheel(panel.scroll,-1)
            assert(panel.scroll.verticalScroll==44 and panel.scrollbar.percentage>0)
            panel.scrollbar.scrollCallback(1)
            assert(panel.scroll.verticalScroll==panel.scrollRange)
        ''')

    def test_update_opens_once_and_manual_view_stays_open(self):
        self.lua.execute('''
            QuestTargetsNewsDB={showAutomatic=true}
            local version='1.7.0-preview.20261119T010000Z'
            GetAddOnMetadata=function(_, key) if key=='Version' then return version end end
            boot()
            assert(NS.PatchNotes, 'missing patch notes')
            local panel=QuestTargetsPatchNotes
            assert(panel and panel:IsShown())
            assert(panel.template=='DefaultPanelFlatTemplate')
            assert(panel.close.template=='UIPanelCloseButtonNoScripts')
            assert(panel.cards[1].template=='InsetFrameTemplate')
            assert(QuestTargetsNewsDB.seenVersion==version)
            assert(panel.cards[1].heading:GetText()=='1.7.0')
            assert(panel.cards[#panel.cards].heading:GetText()=='1.0.11')
            panel.scroll.scripts.OnMouseWheel(panel.scroll,-1)
            assert(panel.scroll.verticalScroll>0)
            assert(panel.scripts.OnUpdate==nil, 'automatically opened notes must stay open')
            flush()
            assert(panel:IsShown())
            panel.close.scripts.OnClick()
            assert(not panel:IsShown())
            event('PLAYER_LOGIN')
            event('PLAYER_ENTERING_WORLD')
            flush()
            assert(not panel:IsShown())
            NS.UI.settings.patchNotesButton.scripts.OnClick()
            assert(panel:IsShown())
            assert(panel.scripts.OnUpdate==nil)
            assert(panel.scroll.verticalScroll==0)
        ''')

    def test_auto_open_waits_until_out_of_combat(self):
        self.lua.execute('''
            QuestTargetsNewsDB={seenVersion='1.7.0',showAutomatic=true}
            GetAddOnMetadata=function() return '1.7.1' end
            event('ADDON_LOADED','QuestTargets')
            combat=true
            event('PLAYER_LOGIN')
            flush()
            assert(not QuestTargetsPatchNotes and QuestTargetsNewsDB.seenVersion=='1.7.0')
            combat=false
            event('PLAYER_REGEN_ENABLED')
            local panel=QuestTargetsPatchNotes
            assert(panel and panel:IsShown() and QuestTargetsNewsDB.seenVersion=='1.7.1')
            assert(panel.cards[1].heading:GetText()=='1.7.1')
            assert(panel.scripts.OnUpdate==nil)
            assert(panel:IsShown())
        ''')
