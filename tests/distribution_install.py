"""Rehearse file operations only, on pre-verified ZIPs in a disposable profile.

Run via tools/check_distribution.py --contracts. No client path is accepted.
"""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import shutil
import tempfile
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]


def snapshot(folder):
    return {f.relative_to(folder): sha256(f.read_bytes()).digest()
            for f in folder.rglob('*') if f.is_file()}


def rehearse(packages, rollback, transition=False):
    catalog = json.loads((ROOT / 'tools/packages.json').read_text())
    lock = json.loads((ROOT / 'tools/e09-preview.json').read_text())
    pins = lock['products']
    if transition:
        pins.update(json.loads((ROOT / 'tools/e09-transition.json').read_text()))
    with tempfile.TemporaryDirectory() as work:
        profile = Path(work)
        addons = profile / 'Interface/AddOns'
        for path in ('WTF/Account/Test/SavedVariables/QuestTargets.lua',
                     'WTF/Account/Test/Realm/Test/SavedVariables/QuestTargets.lua',
                     'WTF/Account/Test/bindings-cache.wtf', 'WTF/Account/Test/macros-cache.txt',
                     'Interface/AddOns/Unrelated/Unrelated.toc'):
            file = profile / path
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_text('fixture ' + path)
        untouched = snapshot(profile)

        def install(archive, pin):
            if sha256(archive.read_bytes()).hexdigest() != pin['sha256']:
                raise ValueError(f'Unverified ZIP {archive.name}')
            with ZipFile(archive) as z:
                z.extractall(addons)

        def preview(keys):
            for key in keys:
                install(packages / pins[key]['file'], pins[key])
                folder = addons / catalog[key]['directory']
                assert (folder / catalog[key]['toc']).is_file(), folder

        def remove(keys):
            for key in keys:
                folder = catalog[key]['directory']
                assert folder.isalnum() and folder.startswith(('Next', 'QuestTargets'))
                shutil.rmtree(addons / folder)

        pair = ['connect', 'core']
        plugins = [k for k in catalog if k not in pair]
        preview(pair)
        base = snapshot(profile)
        assert len(list(addons.iterdir())) == 3
        preview(plugins)
        fresh = snapshot(profile)
        remove(plugins)
        assert snapshot(profile) == base, 'Plugin removal changed another addon'
        remove(pair)
        assert snapshot(profile) == untouched

        install(rollback, lock['rollback'])
        stable = snapshot(profile)
        remove(['core'])
        preview(pair + plugins)
        assert snapshot(profile) == fresh, 'Upgrade differs from clean installation'
        remove(plugins + pair)
        install(rollback, lock['rollback'])
        assert snapshot(profile) == stable, 'Rollback left unexpected files'
        remove(['core'])
        assert snapshot(profile) == untouched, 'Profile or unrelated addon changed'
        print(f'ZIP rehearsal passed: base pair, {len(plugins)} plugins, uninstall, upgrade and rollback')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('packages', type=Path)
    parser.add_argument('rollback', type=Path)
    parser.add_argument('--transition', action='store_true')
    args = parser.parse_args()
    rehearse(args.packages, args.rollback, args.transition)
