"""The Gazette workflow must preserve the live Next! provider and its archive."""
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

from tools import gazette_ci as ci


ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / 'QuestTargets'


class GazetteBuildTests(unittest.TestCase):
    def historical_provider(self):
        """Replay the original release before a later withdrawal in the live history."""
        runtime = ci.NextProvider(ADDON)
        runtime.lua.execute('for _, info in pairs(NS.GazetteReleases) do info.yanked = nil end')
        return runtime

    def test_hotfix_and_revision_share_the_base_provider_version(self):
        for version in ('1.9.7', '1.9.7-hotfix'):
            self.assertEqual(ci.base_version(version), '1.9.7')
        for bad in ('v1.9.7', '1.9.7-r2', '1.9.7-preview', '1.9.7extra'):
            with self.assertRaises(ValueError):
                ci.base_version(bad)

    def test_projection_preserves_tags_and_section_order_in_every_translation(self):
        runtime = self.historical_provider()
        self.assertEqual(len(runtime.locales), 13)
        for locale in runtime.locales:
            with self.subTest(locale=locale):
                releases = runtime.releases(locale, '1.9.7')
                text = ci.markdown(releases)
                self.assertTrue(text.startswith('## [1.9.7] - 2026-12-12\n### Added\n'))
                self.assertIn('### Changed\n', text)
                self.assertIn('### Important\n', text)
                self.assertIn('/qt picker', text)
                self.assertIn('Addon Gazette 1.0', text)
                self.assertNotIn('## [1.9.6]', text)
                self.assertEqual(text.count('\n- '), len(releases[1009007].changes))

    def test_missing_or_changed_history_blocks_packaging(self):
        runtime = self.historical_provider()
        old = runtime.releases('deDE', '1.9.6')
        new = runtime.releases('deDE', '1.9.7')
        with self.assertRaisesRegex(ValueError, 'ID'):
            ci.compare('deDE', old, new)
        old[1009007] = new[1009007]
        ci.compare('deDE', old, new)
        old[1009006].markdown = 'Different'
        with self.assertRaisesRegex(ValueError, '1.9.6'):
            ci.compare('deDE', old, new)

    def test_change_type_drift_is_detected(self):
        runtime = self.historical_provider()
        expected = runtime.releases('itIT', '1.9.7')
        generated = runtime.releases('itIT', '1.9.7')
        generated[1009007].changes[1].type = 'important'
        with self.assertRaisesRegex(ValueError, 'itIT.*1.9.7'):
            ci.compare('itIT', expected, generated)

    def test_only_legacy_aliases_are_equivalent_and_dates_must_match(self):
        runtime = self.historical_provider()
        expected = runtime.releases('jaJP', '1.9.8')
        generated = runtime.releases('jaJP', '1.9.8')
        expected[1009007].changes[1].type = 'new'
        expected[1009008].changes[2].type = 'improved'
        generated[1009007].changes[1].type = 'added'
        generated[1009008].changes[2].type = 'changed'
        ci.compare('jaJP', expected, generated)
        generated[1009008].date = '2026-12-11'
        with self.assertRaisesRegex(ValueError, 'jaJP.*1.9.8'):
            ci.compare('jaJP', expected, generated)

    def test_withdrawals_survive_projection_and_must_match_including_legacy(self):
        runtime = self.historical_provider()
        expected = runtime.releases('enUS', '1.9.9')
        other = runtime.releases('enUS', '1.9.9')
        for key in (1009008, 1009006):
            expected[key].yanked = True
            text = ci.markdown(expected, preview=True)
            self.assertIn(f'## [{expected[key].version}] - {expected[key].date} [YANKED]', text)
            with self.assertRaisesRegex(ValueError, 'enUS content differs'):
                ci.compare('enUS', expected, other)
            other[key].yanked = True
            ci.compare('enUS', expected, other)

    def test_withdrawal_index_must_match_history(self):
        runtime = self.historical_provider()
        runtime.releases('deDE', '1.9.9')
        provider = runtime.lua.globals().current
        provider.yankedIds = runtime.lua.table_from([1009007])
        with self.assertRaisesRegex(ValueError, 'yankedIds'):
            ci.by_id(provider)
        info = runtime.lua.globals().NS.GazetteReleases['1.9.7']
        info.yanked = 'true'
        with self.assertRaisesRegex(ValueError, 'yanked'):
            ci.by_id(provider)
        info.yanked = True
        provider.yankedIds[2] = 1009007
        with self.assertRaisesRegex(ValueError, 'yankedIds'):
            ci.by_id(provider)

    def test_projection_supports_every_gazette_category(self):
        rows = self.historical_provider().releases('enUS', '1.9.8')
        kinds = ('added', 'changed', 'deprecated', 'removed', 'fixed', 'security', 'important')
        for i, kind in enumerate(kinds, 1):
            rows[1009008].changes[i].type = kind
        headings = [line for line in ci.markdown(rows).splitlines() if line.startswith('### ')]
        self.assertEqual(headings[:len(kinds)], ['### ' + kind.capitalize() for kind in kinds])

    def test_only_latest_preview_can_omit_date_and_unknown_types_fail(self):
        rows = self.historical_provider().releases('enUS', '1.9.9')
        row = rows[1009009]
        row.date = None
        self.assertTrue(ci.markdown(rows, preview=True).startswith('## [1.9.9]\n'))
        with self.assertRaisesRegex(ValueError, '1.9.9'):
            ci.markdown(rows)
        row.date = '14.12.2026'
        with self.assertRaisesRegex(ValueError, '1.9.9'):
            ci.markdown(rows)
        row.date = '2026-12-14'
        rows[1009008].date = None
        with self.assertRaisesRegex(ValueError, '1.9.8'):
            ci.markdown(rows, preview=True)
        rows[1009008].date = '2026-12-13'
        row.changes[1].type = 'typo'
        with self.assertRaisesRegex(ValueError, 'typo'):
            ci.markdown(rows)

    @unittest.skipUnless(shutil.which('pwsh'), 'requires PowerShell')
    def test_one_historical_marker_updates_all_languages_without_changing_ui_dates(self):
        with tempfile.TemporaryDirectory() as work:
            root = Path(work)
            addon = root / 'QuestTargets'
            (root / 'tools').mkdir()
            addon.mkdir()
            for path in (ADDON / 'Locale.lua', ADDON / ci.TOC, ADDON / ci.PROVIDER):
                shutil.copy(path, addon)
            shutil.copytree(ADDON / 'Locales', addon / 'Locales')
            shutil.copytree(ROOT / 'docs/changelog', root / 'docs/changelog')
            script = shutil.copy(ROOT / 'tools/update_patch_notes.ps1', root / 'tools')
            log = (ROOT / 'CHANGELOG.md').read_text(encoding='utf-8').replace(' [YANKED]', '')
            (root / 'CHANGELOG.md').write_text(log.replace(
                '## 1.9.7 – 12.12.2026', '## 1.9.7 – 12.12.2026 [YANKED]'), encoding='utf-8')
            subprocess.run(['pwsh', '-NoProfile', '-File', script], check=True)
            runtime = ci.NextProvider(addon)
            for locale in runtime.locales:
                withdrawn = runtime.releases(locale, '1.9.8')[1009007]
                self.assertTrue(withdrawn.yanked)
                self.assertEqual(withdrawn.date, '2026-12-12')
            self.assertNotIn('[YANKED]', (addon / 'PatchNotesData.lua').read_text(encoding='utf-8'))
            result = subprocess.run(['pwsh', '-NoProfile', '-File', script, '-Check', '-Version', '1.9.7'],
                                    capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn('1.9.7', result.stderr)

    def test_plain_text_fallback_keeps_the_complete_body(self):
        runtime = self.historical_provider()
        rows = runtime.releases('enUS', '1.9.7')
        row = rows[1009007]
        row.changes = None
        projected = ci.markdown(rows).splitlines()
        self.assertEqual(projected[1:], ['- ' + row.lines[i] for i in range(1, len(row.lines) + 1)])

    def test_staged_inputs_do_not_overwrite_the_runtime_provider(self):
        before = (ADDON / 'GazetteProvider.lua').read_bytes()
        with tempfile.TemporaryDirectory() as work:
            folder = Path(work)
            latest = ci.NextProvider(ADDON).latest
            ci.write_inputs(ADDON, folder, latest, preview=True)
            self.assertEqual(len(list(folder.glob('*.md'))), 13)
            self.assertIn(f'## Version: {latest}\n', (folder / 'QuestTargets.toc').read_text())
            self.assertFalse((folder / 'GazetteProvider.lua').exists())
            self.assertEqual((ADDON / 'GazetteProvider.lua').read_bytes(), before)
