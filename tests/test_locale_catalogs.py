"""Protect the locale catalogs against dropped keys or altered format strings."""
import re
import unittest

import test_quest_targets as addon


NEW_LANGUAGES = ('ptBR', 'itIT', 'koKR', 'jaJP', 'zhTW', 'ruRU', 'esMX')
PLACEHOLDERS = re.compile(r'%[%aAcdeEfgGiouxXqs]|%[-+ #0]*\d+(?:\.\d+)?[cdeEfgGiouxXqs]')
SLASH_COMMANDS = re.compile(r'/qt(?: [a-z]+)?(?=[\W\d]|$)')


class LocaleCatalogTests(unittest.TestCase):
    setUp = addon.QuestTargetsTests.setUp

    def test_new_catalogs_cover_the_english_ui_and_preserve_formatting(self):
        source = (addon.ROOT / 'QuestTargets/Locale.lua').read_text(encoding='utf-8')
        # Evaluate the actual Lua strings, including escaped quotes and newlines.
        catalog = source.split('local phrases = ', 1)[1].split('\nlocal indices', 1)[0]
        english = dict(self.lua.eval(catalog.strip()).items())
        localizations = self.lua.globals().NS.Locale
        for code in NEW_LANGUAGES:
            with self.subTest(locale=code):
                translations = dict(localizations[code].items())
                self.assertEqual(translations.keys(), english.keys())
                for key, value in translations.items():
                    with self.subTest(phrase=key):
                        original = english[key][1]
                        self.assertTrue(value.strip())
                        self.assertEqual(PLACEHOLDERS.findall(value), PLACEHOLDERS.findall(original))
                        self.assertEqual(value.count('\n'), original.count('\n'))
                        self.assertEqual(value.count('|r'), original.count('|r'))
                        self.assertEqual(SLASH_COMMANDS.findall(value), SLASH_COMMANDS.findall(original))
                self.assertEqual(len(translations['markers'].split(',')), 8)

    def test_new_locales_have_current_notes_and_fallback_history(self):
        self.lua.execute('''
            GetAddOnMetadata=function() return '1.9.6' end
            boot()
            NS.PatchNotes.Open()
        ''')
        g = self.lua.globals()
        for code in NEW_LANGUAGES:
            with self.subTest(locale=code):
                g.NS.app.db.language = code
                g.NS.UI.ApplyLanguage(g.NS.app)
                entries = g.NS.PatchNotesData[code]
                self.assertEqual(entries[1].version, '1.9.6')
                self.assertEqual(entries[2].version, '1.9.5')
                self.assertEqual(entries[3].version, '1.9.4')
                self.assertEqual(entries[4].version, '1.9.3')
                history = 'esES' if code == 'esMX' else 'enUS'
                fallback = g.NS.PatchNotesData[history][4].sections[1]['items'][1]
                self.assertEqual(entries[4].sections[1]['items'][1], fallback)
                heading = g.QuestTargetsPatchNotes.cards[1].sections[1].heading
                self.assertEqual(heading.GetText(heading), entries[1].sections[1].title)
