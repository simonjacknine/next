"""Exercise the API v1 contract without requiring an installed Addon Gazette."""
import unittest

import test_quest_targets as addon


class GazetteProviderTests(unittest.TestCase):
    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute('''
            metadata = {Version="1.9.7", Author="jackNine"}
            GetAddOnMetadata = function(name, key)
                if name == "QuestTargets" then return metadata[key] end
            end
            function notesFor(locale, version)
                for index, notes in ipairs(NS.PatchNotesData[locale]) do
                    if notes.version == version then return notes, index end
                end
                error("Missing notes for " .. version)
            end
        ''')

    def test_installed_version_controls_history_and_legacy_fallbacks(self):
        self.lua.execute('''
            metadata.Version = "1.9.6"
            C_AddOns = {GetAddOnMetadata=GetAddOnMetadata}
            QuestTargetsDB.language = "esMX"
            AddonGazette = {apiVersion=1, Register=function(name, value)
                registeredName, provider = name, value
                return true
            end}
            boot()
            assert(registeredName == "QuestTargets" and not AddonGazettePendingV1)
            assert(provider.schemaVersion == 1 and provider.currentVersion == "1.9.6")
            assert(provider.currentReleaseId == 1009006)
            assert(provider.profile.locale == "esMX" and provider.profile.refreshLocale)
            assert(provider.profile.title == "Next!" and provider.profile.author == "jackNine")
            local releases = provider.getReleases(nil)
            local _, first = notesFor("esMX", "1.9.6")
            assert(#releases == #NS.PatchNotesData.esMX - first + 1)
            assert(releases[1].version == "1.9.6" and releases[1].locale == "esMX")
            assert(releases[#releases].locale == "esES")
            assert(not releases[1].changes and releases[1].markdown:match("^### "))
            assert(#releases[1].lines > 1 and not releases[1].lines[2]:find("**", 1, true))
            assert(#provider.getReleases(1009005) == 1 and #provider.getReleases(1009006) == 0)
        ''')

    def test_pending_language_switch_replaces_only_our_entry(self):
        self.lua.execute('''
            GetLocale = function() return "enGB" end
            AddonGazettePendingV1 = {{"Other", {}}}
            boot()
            local queue = AddonGazettePendingV1
            assert(#queue == 2 and queue[2][1] == "QuestTargets")
            local original = queue[2][2]
            assert(original.profile.locale == "enUS")
            NS.app.db.language = "koKR"
            NS.UI.ApplyLanguage(NS.app)
            assert(#queue == 2 and queue[1][1] == "Other")
            local updated = queue[2][2]
            assert(updated.profile.locale == "koKR")
            local history = updated.getReleases()
            assert(history[1].locale == "koKR" and history[#history].locale == "enUS")
            assert(original.getReleases()[1].locale == "enUS")
        ''')

    def test_all_languages_refresh_closed_notes_and_filter_new_releases(self):
        self.lua.execute('''
            local count = 0
            AddonGazette = {apiVersion=1, Register=function(name, value)
                count, provider = count+1, value
                return true
            end}
            boot()
            assert(provider.profile.locale == "deDE" and count == 1)
            for _, locale in ipairs(NS.LANGUAGES) do
                NS.app.db.language = locale
                NS.UI.ApplyLanguage(NS.app)
                assert(not QuestTargetsPatchNotes and provider.profile.locale == locale)
                local batch = provider.getReleases(1009006)
                assert(#batch == 1 and batch[1].id == 1009007 and batch[1].locale == locale)
                local release = batch[1]
                local source = notesFor(locale, "1.9.7")
                assert(release.version == provider.currentVersion and release.version == "1.9.7")
                assert(release.lines[1] == source.sections[1].title and release.markdown:find("**",1,true))
                local types, index = {}, 0
                for _, section in ipairs(source.sections) do
                    for _, item in ipairs(section.items) do
                        index = index + 1
                        local change = release.changes[index]
                        types[change.type] = true
                        assert(change.text:find((item:gsub("%*%*(.-)%*%*", "%1")),1,true))
                        assert(not change.text:find("**",1,true) and #change.text <= 2048)
                    end
                end
                assert(#release.changes == index and types.new and types.fixed and types.improved and types.important)
                assert(release.changes[1].type == "new" and release.changes[2].type == "fixed")
                local found = false
                for _, change in ipairs(release.changes) do
                    if change.text:find("Addon Gazette",1,true) then
                        assert(change.type == "new")
                        found = true
                    end
                end
                assert(found)
            end
        ''')

    def test_unmapped_bullets_or_paragraphs_never_disappear(self):
        self.lua.execute('''
            boot()
            local provider = AddonGazettePendingV1[1][2]
            local items = notesFor("deDE", "1.9.7").sections[1].items
            table.insert(items, "Another bullet")
            local release = provider.getReleases(1009006)[1]
            assert(not release.changes and release.markdown:find("Another bullet"))
            table.remove(items)
            items.paragraph = "Closing paragraph"
            release = provider.getReleases(1009006)[1]
            assert(not release.changes and release.markdown:find("Closing paragraph"))
            assert(release.lines[4] == "Closing paragraph")
        ''')

    def test_unavailable_or_faulty_receiver_cannot_break_next(self):
        self.lua.execute('''
            C_AddOns = {DoesAddOnExist=function() return false end}
            boot()
            assert(not AddonGazettePendingV1)
            C_AddOns.DoesAddOnExist = function() return true end
            C_AddOns.GetAddOnEnableState = function() return 0 end
            NS.PatchNotes.RefreshLanguage()
            assert(not AddonGazettePendingV1)
            C_AddOns = nil
            AddonGazette = {apiVersion=2}
            NS.PatchNotes.RefreshLanguage()
            assert(not AddonGazettePendingV1)
            AddonGazette = nil
            AddonGazettePendingV1 = "foreign"
            NS.PatchNotes.RefreshLanguage()
            assert(AddonGazettePendingV1 == "foreign")
            AddonGazette = {apiVersion=1, Register=function() error("addon failed") end}
            NS.PatchNotes.RefreshLanguage()
            NS.PatchNotes.Open()
            assert(QuestTargetsPatchNotes:IsShown())
        ''')

    def test_missing_or_unpublished_version_is_not_advertised(self):
        self.lua.execute('''
            metadata.Version = nil
            boot()
            assert(not AddonGazettePendingV1)
            metadata.Version = "8.0.0"
            NS.PatchNotes.RefreshLanguage()
            assert(not AddonGazettePendingV1)
        ''')
