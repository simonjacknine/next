"""Regressions for an offline, pinned 2.0 preview set."""
import copy
import hashlib
import json
from pathlib import Path
import tempfile
import unittest
from zipfile import ZipFile

from tools import check_distribution as distribution


class DistributionTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.catalog = json.loads((distribution.ROOT / 'tools/packages.json').read_text())
        self.pins = json.loads((distribution.ROOT / 'tools/e09-preview.json').read_text())['products']
        self.package = self.root / 'NextFlareUI-1.0.0.zip'

    def make_tracker(self, deps='QuestTargets, NextConnect', extra=None, omit=None, script="", adapter="test"):
        with ZipFile(self.package, 'w') as archive:
            archive.writestr('NextFlareUI/NextFlareUI.toc',
                             '## Interface: 16001\n## Version: v1.0.0\n## Dependencies: ' + deps +
                             '\n## OptionalDeps: FlareUI\n## X-AddonGazette: 1\n'
                             'GazetteProvider.lua\nCommon.lua\nAdapter.lua\nPlugin.lua\n' + script)
            for name in ('LICENSE', 'GazetteProvider.lua', 'Common.lua', 'Adapter.lua', 'Plugin.lua'):
                if name != omit:
                    archive.writestr('NextFlareUI/' + name, adapter if name == 'Adapter.lua' else 'test')
            if extra:
                archive.writestr(extra, 'extra')
        self.pins['flareui']['sha256'] = hashlib.sha256(self.package.read_bytes()).hexdigest()

    def check_tracker(self):
        distribution.check_archive(self.package, self.catalog['flareui'], self.pins['flareui'])

    def test_preview_identifies_pending_project_ids(self):
        pending = distribution.check_catalog(self.catalog, self.pins)
        self.assertIn('connect', pending)
        self.assertNotIn('core', pending)

    def test_reject_duplicate_product_identity_or_wrong_source(self):
        for field in ('repository', 'repositoryId', 'directory', 'curseforgeProjectId'):
            with self.subTest(field=field):
                catalog = copy.deepcopy(self.catalog)
                catalog['flareui'][field] = catalog['core'][field]
                with self.assertRaises(ValueError):
                    distribution.check_catalog(catalog, self.pins)
        self.pins['flareui']['commit'] = 'main'
        with self.assertRaises(ValueError):
            distribution.check_catalog(self.catalog, self.pins)

    def test_incomplete_or_cyclic_set_fails(self):
        for change in ('missing', 'cycle'):
            with self.subTest(change=change):
                catalog = copy.deepcopy(self.catalog)
                if change == 'missing':
                    del catalog['connect']
                else:
                    catalog['connect']['requiredProductIds'] = ['core']
                with self.assertRaises(ValueError):
                    distribution.check_catalog(catalog, self.pins)

    def test_repacked_same_version_is_rejected(self):
        self.make_tracker()
        self.check_tracker()
        with self.package.open('ab') as stream:
            stream.write(b'other build')
        with self.assertRaisesRegex(ValueError, 'SHA-256'):
            self.check_tracker()

    def test_bad_roots_or_non_runtime_paths_fail_even_with_matching_hash(self):
        for path in ('QuestTargets/Other.lua', 'NextFlareUI/../outside.lua',
                     'NextFlareUI/adapter.lua', 'NextFlareUI/tests/dev.py'):
            with self.subTest(path=path):
                self.make_tracker(extra=path)
                with self.assertRaises(ValueError):
                    self.check_tracker()

    def test_missing_dependency_provider_or_script_fails(self):
        for change in (dict(deps='QuestTargets'), dict(omit='Adapter.lua'),
                       dict(omit='GazetteProvider.lua'), dict(omit='LICENSE')):
            with self.subTest(change=change):
                self.make_tracker(**change)
                with self.assertRaises(ValueError):
                    self.check_tracker()

    def test_core_curseforge_id_cannot_be_reassigned_to_a_plugin(self):
        self.catalog['flareui']['curseforgeProjectId'] = self.catalog['core']['curseforgeProjectId']
        self.catalog['core']['curseforgeProjectId'] = None
        with self.assertRaises(ValueError):
            distribution.check_catalog(self.catalog, self.pins)

    def test_source_checkout_cannot_shadow_the_pinned_zip(self):
        for pin in self.pins.values():
            (self.root / pin['file']).touch()
        (self.root / 'next-for-flareui').mkdir()
        with self.assertRaises(ValueError):
            distribution.check_folder(self.root, self.pins)

    def test_toc_entry_cannot_authorize_development_files(self):
        self.make_tracker(extra='NextFlareUI/tests/dev.py', script='tests/dev.py')
        with self.assertRaises(ValueError):
            self.check_tracker()

    def test_plugin_cannot_write_protected_state_in_verified_zip(self):
        for call in ('EditMacro(1)', 'CreateMacro("A")', 'DeleteMacro(1)', 'SetBindingClick("F")',
                     'SetOverrideBindingMacro(frame)', 'frame:SetAttribute("macrotext", value)',
                     '_G.SetBinding("F")', 'SaveBindings(1)'):
            with self.subTest(call=call):
                self.make_tracker(adapter="local function write() " + call + " end")
                with self.assertRaisesRegex(ValueError, "Adapter.lua.*Core"):
                    self.check_tracker()

    def test_adapter_can_read_slots_and_document_core_calls(self):
        self.make_tracker(adapter='-- Never call EditMacro() here.\nlocal name = GetMacroInfo(slot)\n'
                                  'local message = "SetBindingClick() belongs to Core"')
        self.check_tracker()

    def test_plugin_interfaces_must_match_supported_builds(self):
        self.catalog['flareui']['flavors']['Forever']['interface'] = 16000
        with self.assertRaisesRegex(ValueError, 'flareui.*interface'):
            distribution.check_catalog(self.catalog, self.pins)

    def test_plugin_build_and_upload_type_must_match_the_client(self):
        for field, value in (("build", "1.60.1.71619"), ("gameVersionTypeID", 88568)):
            with self.subTest(field=field):
                catalog = copy.deepcopy(self.catalog)
                catalog["restedxp"]["flavors"]["Retail"][field] = value
                with self.assertRaisesRegex(ValueError, "restedxp.*interface"):
                    distribution.check_catalog(catalog, self.pins)

    def test_missing_compass_texture_fails(self):
        path = self.root / 'Next-2.0.0-alpha.7.zip'
        pin = self.pins['core']
        with ZipFile(path, 'w') as archive:
            archive.writestr('QuestTargets/QuestTargets.toc',
                             '## Interface: 11509, 20506, 50504, 16001, 120107\n'
                             '## Version: 2.0.0-alpha.7\n## Dependencies: NextConnect\n'
                             '## OptionalDeps: QuestieDB\n## X-AddonGazette: 1\n'
                             '## IconTexture: Interface\\AddOns\\QuestTargets\\Textures\\QuestCompassUp\n'
                             'GazetteProvider.lua\n')
            for name in ('LICENSE', 'Libs/NOTICE.txt', 'Bindings.xml', 'GazetteProvider.lua'):
                archive.writestr('QuestTargets/' + name, 'test')
        pin['sha256'] = hashlib.sha256(path.read_bytes()).hexdigest()
        with self.assertRaises(ValueError):
            distribution.check_archive(path, self.catalog['core'], pin)

    def test_core_bundle_refuses_repacked_input(self):
        self.make_tracker()
        output = self.root / "manual.zip"
        pins = copy.deepcopy(self.pins)
        pins["core"]["file"] = self.package.name
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            distribution.build_core_bundle(self.root, self.catalog, pins, output)
        self.assertFalse(output.exists())

    def test_local_pairs_keep_their_own_digests_and_do_not_impersonate_commits(self):
        transition = json.loads((distribution.ROOT / 'tools/e09-transition.json').read_text())
        expanded = {key for key, spec in self.catalog.items() if len(spec.get('flavors', {})) > 1}
        self.assertEqual(set(transition), {'core', 'connect'} | expanded)
        for name, product in transition.items():
            self.assertTrue(product['localOnly'])
            self.assertEqual(product['basedOn'], self.pins[name]['commit'])
            self.assertNotEqual(product['sha256'], self.pins[name]['sha256'])
        self.pins.update(transition)
        distribution.check_catalog(self.catalog, self.pins)
        self.pins['connect']['commit'] = self.pins['connect']['basedOn']
        with self.assertRaisesRegex(ValueError, 'invalid local preview'):
            distribution.check_catalog(self.catalog, self.pins)
