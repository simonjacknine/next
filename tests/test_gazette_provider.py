"""Exercise the v1 and v1.1 receivers without an installed Addon Gazette."""
import unittest

import test_quest_targets as addon


class GazetteProviderTests(unittest.TestCase):
    def setUp(self):
        addon.QuestTargetsTests.setUp(self)
        self.lua.execute('''
            -- Replay old installations before any simulated withdrawals.
            for _, info in pairs(NS.GazetteReleases) do info.yanked=nil end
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
            function receiver(minor)
                AddonGazette = {apiVersion=1, apiMinorVersion=minor, Register=function(name, value)
                    assert(name=="QuestTargets")
                    provider=value
                    return true
                end}
            end
        ''')

    def test_api_11_preserves_ids_and_uses_iso_dates_for_all_languages(self):
        self.lua.execute('''
            metadata.Version="1.9.9-preview"
            receiver(1)
            boot()
            for _, lang in ipairs(NS.LANGUAGES) do
                NS.app.db.language=lang
                NS.RegisterGazette()
                assert(provider.schemaVersion==1.1 and provider.currentReleaseId==1009009)
                local rows=provider.getReleases(1009006)
                assert(#rows==3 and rows[1].id==1009009 and rows[1].locale==lang)
                local found
                for _, item in ipairs(rows[1].changes) do
                    if item.type=="changed" and item.text:find("Addon Gazette",1,true) then found=true end
                end
                assert(found)
                assert(rows[2].id==1009008 and rows[2].date=="2026-12-13")
                assert(rows[3].id==1009007 and rows[3].date=="2026-12-12")
                assert(rows[2].changes[2].type=="changed" and rows[3].changes[1].type=="added")
                for _, row in ipairs(provider.getReleases()) do
                    if row.id<1009009 then assert(row.date:match("^%d%d%d%d%-%d%d%-%d%d$")) end
                end
            end
            assert(notesFor("deDE","1.9.8").date=="13.12.2026")
            assert(notesFor("enUS","1.9.8").date=="Dec 13, 2026")
        ''')

    def test_pending_header_works_before_either_receiver_loads(self):
        self.lua.execute('''
            boot()
            local queued=AddonGazettePendingV1[1][2]
            assert(queued.schemaVersion==1)
            receiver(0)
            assert(queued.getReleases(1009006)[1].changes[1].type=="new")
            receiver(1)
            assert(queued.getReleases(1009006)[1].changes[1].type=="added")
        ''')

    def test_all_change_types_and_explicit_feature_fallbacks(self):
        self.lua.execute('''
            receiver(1)
            boot()
            local kinds={"added","changed","deprecated","removed","fixed","security","important"}
            local legacy={"new","improved","important","important","fixed","important","important"}
            local items={"A","B","C","D","E","F","G"}
            notesFor("deDE","1.9.7").sections={{title="Test",items=items}}
            NS.GazetteReleases["1.9.7"].types={kinds}
            local function check(expected)
                NS.RegisterGazette()
                local row=provider.getReleases(1009006)[1]
                for i, kind in ipairs(expected) do
                    assert(row.changes[i].type==kind and row.changes[i].text=="Test – "..items[i])
                end
            end
            check(kinds)
            AddonGazette.features={keepAChangelog=false}
            check(legacy)
            receiver(0)
            check(legacy)
            assert(provider.schemaVersion==1)
        ''')

    def test_withdrawals_reach_full_cached_and_queued_imports(self):
        self.lua.execute('''
            metadata.Version="1.9.9"
            NS.GazetteReleases["1.9.7"].yanked=true
            boot()
            local queued=AddonGazettePendingV1[1][2]
            receiver(1)
            NS.RegisterGazette()
            for _, p in ipairs({queued,provider}) do
                assert(#p.yankedIds==1 and p.yankedIds[1]==1009007)
                local full=p.getReleases()
                assert(full[3].id==1009007 and full[3].yanked and full[3].date=="2026-12-12")
                assert(not full[1].yanked and not full[2].yanked)
                local delta=p.getReleases(1009008)
                assert(#delta==1 and delta[1].id==1009009)
            end
            AddonGazette.features={yankedReleases=false}
            NS.RegisterGazette()
            assert(not provider.yankedIds and not provider.getReleases()[3].yanked)
            receiver(0)
            NS.RegisterGazette()
            assert(not provider.yankedIds and not provider.getReleases()[3].yanked)
            provider=nil
            metadata.Version="1.9.7"
            NS.RegisterGazette()
            assert(not provider, "never announce a withdrawn installed version")
            metadata.Version="1.9.6"
            receiver(1)
            NS.RegisterGazette()
            assert(not provider.yankedIds or #provider.yankedIds==0)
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
