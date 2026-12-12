"""The Gazette workflow must preserve the live Next! provider and its archive."""
import tempfile
import unittest
from pathlib import Path

from tools import gazette_ci as ci


ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / 'QuestTargets'


class GazetteBuildTests(unittest.TestCase):
    def test_hotfix_and_revision_share_the_base_provider_version(self):
        for version in ('1.9.7', '1.9.7-hotfix'):
            self.assertEqual(ci.base_version(version), '1.9.7')
        for bad in ('v1.9.7', '1.9.7-r2', '1.9.7-preview', '1.9.7extra'):
            with self.assertRaises(ValueError):
                ci.base_version(bad)

    def test_projection_preserves_tags_and_section_order_in_every_translation(self):
        runtime = ci.NextProvider(ADDON)
        self.assertEqual(len(runtime.locales), 13)
        for locale in runtime.locales:
            with self.subTest(locale=locale):
                releases = runtime.releases(locale, '1.9.7')
                text = ci.markdown(releases)
                self.assertTrue(text.startswith('## 1.9.7\n### new\n'))
                self.assertIn('### important\n', text)
                self.assertIn('/qt picker', text)
                self.assertIn('Addon Gazette 1.0', text)
                self.assertNotIn('## 1.9.6', text)
                self.assertEqual(text.count('\n- '), len(releases[1009007].changes))

    def test_missing_or_changed_history_blocks_packaging(self):
        runtime = ci.NextProvider(ADDON)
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
        runtime = ci.NextProvider(ADDON)
        expected = runtime.releases('itIT', '1.9.7')
        generated = runtime.releases('itIT', '1.9.7')
        generated[1009007].changes[1].type = 'important'
        with self.assertRaisesRegex(ValueError, 'itIT.*1.9.7'):
            ci.compare('itIT', expected, generated)

    def test_plain_text_fallback_keeps_the_complete_body(self):
        runtime = ci.NextProvider(ADDON)
        rows = runtime.releases('enUS', '1.9.7')
        row = rows[1009007]
        row.changes = None
        projected = ci.markdown(rows).splitlines()
        self.assertEqual(projected[1:], ['- ' + row.lines[i] for i in range(1, len(row.lines) + 1)])

    def test_staged_inputs_do_not_overwrite_the_runtime_provider(self):
        before = (ADDON / 'GazetteProvider.lua').read_bytes()
        with tempfile.TemporaryDirectory() as work:
            folder = Path(work)
            ci.write_inputs(ADDON, folder, '1.9.7')
            self.assertEqual(len(list(folder.glob('*.md'))), 13)
            self.assertIn('## Version: 1.9.7\n', (folder / 'QuestTargets.toc').read_text())
            self.assertFalse((folder / 'GazetteProvider.lua').exists())
            self.assertEqual((ADDON / 'GazetteProvider.lua').read_bytes(), before)
