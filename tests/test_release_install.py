"""Rehearse the normal 2.0 packaging path without changing the source TOC."""
import hashlib
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from zipfile import ZipFile

from tools import gazette_ci, publish_curseforge as publisher
from tools.check_distribution import CLIENTS

ROOT = Path(__file__).resolve().parents[1]


def stage_release(stage):
    # Same task as the tag workflow. Never publish this temporary preview.
    for folder in ('QuestTargets', 'tools', 'docs/changelog'):
        shutil.copytree(ROOT / folder, stage / folder)
    for name in ('LICENSE', 'CHANGELOG.md'):
        shutil.copyfile(ROOT / name, stage / name)
    draft = stage / 'gazette'
    draft.mkdir()
    gazette_ci.write_inputs(ROOT / 'QuestTargets', draft, '2.0.0', preview=True)
    shutil.copyfile(draft / 'QuestTargets.toc', stage / 'QuestTargets/QuestTargets.toc')
    subprocess.run(['pwsh', '-NoProfile', '-File', str(stage / 'tools/package_quest_targets.ps1'),
                    '-StageForVerification'],
                   cwd=stage, check=True, stdout=subprocess.PIPE)
    return stage / 'dist/Next-2.0.0.zip'


def verify(path):
    publisher.verify_asset(path, '2.0.0', {path.name: hashlib.sha256(path.read_bytes()).hexdigest()},
                           [v['interface'] for v in CLIENTS.values()])


@unittest.skipUnless(shutil.which('pwsh'), 'requires the production PowerShell packager')
class ReleaseInstallTests(unittest.TestCase):
    def test_release_archive_and_rejected_variants(self):
        with tempfile.TemporaryDirectory() as working:
            stage = Path(working)
            path = stage_release(stage)
            toc = 'QuestTargets/QuestTargets.toc'
            with ZipFile(path) as source:
                files = {f: source.read(f) for f in source.namelist()}
            for name in (toc, 'QuestTargets/GazetteProvider.lua'):
                self.assertEqual(files[name], (stage / 'dist/verification' / name).read_bytes())
            self.assertNotEqual(files[toc], (stage / toc).read_bytes())
            self.assertIn(b'## Dependencies: NextConnect', files[toc].splitlines())
            self.assertIn(b'## OptionalDeps: QuestieDB', files[toc].splitlines())
            self.assertNotIn('QuestTargets/RareScanner.lua', files)
            verify(path)
            for name, changes in {
                'optional': {toc: files[toc].replace(b'Dependencies: NextConnect', b'OptionalDeps: NextConnect')},
                'missing script': {'QuestTargets/ConnectRequired.lua': None},
                'unlisted Lua': {'QuestTargets/Stray.lua': b'-- leftover'},
                'old adapter': {'QuestTargets/OpenXP.lua': b'-- leftover', toc: files[toc] + b'\nOpenXP.lua\n'},
                'wrong order': {toc: files[toc].replace(b'ConnectWelcome.lua', b'Main.lua')},
                'extra host': {toc: files[toc].replace(b'QuestieDB', b'QuestieDB, Questie')},
            }.items():
                with self.subTest(name=name):
                    with ZipFile(path, 'w') as archive:
                        for file, data in {**files, **changes}.items():
                            if data is not None:
                                archive.writestr(file, data)
                    with self.assertRaises(publisher.PublishError):
                        verify(path)
