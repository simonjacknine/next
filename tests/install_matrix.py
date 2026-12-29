"""Offline install rehearsal. Only disposable profiles and verified E09 inputs."""
import argparse
from hashlib import sha256
from io import BytesIO
import json
from pathlib import Path
import shutil
import sys
import tempfile
from types import SimpleNamespace
from zipfile import ZipFile

# Allow direct execution via python tests/install_matrix.py.
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from distribution_install import ROOT, snapshot
from guide_pair import BUILDS
from pilot_pair import CATALOG
from test_release_install import stage_release, verify
from transition_pair import version_of
from ui_pair import session

TOOLS = ROOT / 'tools'
PINS = json.loads((TOOLS / 'e09-preview.json').read_text())['products']
PINS.update(json.loads((TOOLS / 'e09-transition.json').read_text()))
PAIR = {'core', 'connect'}


def checksums(text):
    lines = [line.split('  ', 1) for line in text.splitlines()]
    result = {name: digest for digest, name in lines}
    assert len(result) == len(lines)
    return result


def contents(data):
    with ZipFile(BytesIO(data)) as archive:
        assert archive.testzip() is None
        files = {f.filename: archive.read(f) for f in archive.infolist() if not f.is_dir()}
        assert len(files) == len([f for f in archive.infolist() if not f.is_dir()])
        return files


def unpack(addons, files):
    for name, data in files.items():
        path = (addons / name).resolve()
        assert path.is_relative_to(addons.resolve()) and not path.is_symlink()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)


def remove(addons, keys):
    for key in keys:
        folder = CATALOG[key]['directory']
        assert folder.isalnum() and folder.startswith(('Next', 'QuestTargets'))
        shutil.rmtree(addons / folder)


def toc(files, key):
    spec = CATALOG[key]
    return files[spec['directory'] + '/' + spec['toc']].decode('utf-8-sig').splitlines()


def required(files, key):
    return {folder.strip() for line in toc(files, key) if line.startswith('## Dependencies:')
            for folder in line.split(':', 1)[1].split(',')}


def loadable(packages, installed, disabled=()):
    """Model the WoW required-dependency gate, before Lua can run."""
    remaining = set(installed) - set(disabled)
    loaded = set()
    while remaining:
        ready = {k for k in remaining if required(packages[k], k) <= loaded}
        if not ready:
            break
        remaining -= ready
        loaded.update(CATALOG[k]['directory'] for k in ready)
    return set(installed) - set(disabled) - remaining


def distribution(downloads, client, plugins, packages):
    prefix = 'Next-' + PINS['core']['version']
    path = downloads / f'{prefix}-{client}.zip'
    outer = path.read_bytes()
    assert sha256(outer).hexdigest() == checksums((downloads / 'SHA256SUMS.txt').read_text())[path.name]
    data = contents(outer)
    manifest = json.loads(data['Teststand.json'])
    assert manifest['client'] == client and manifest['interface'] == BUILDS[client]['interface']
    assert set(manifest['packages']) == PAIR | plugins
    for key, entry in manifest['packages'].items():
        assert all(entry[field] == PINS[key][field] for field in ('file', 'sha256'))
    inner = {name: sha256(raw).hexdigest() for name, raw in data.items() if name.endswith('.zip')}
    assert checksums(data['SHA256SUMS.txt'].decode()) == inner
    base = f'01-Basis/{prefix}-Core-Bundle.zip'
    expected = {'02-Optional/' + PINS[k]['file']: k for k in plugins}
    assert inner.keys() == {base, *expected}
    pair = contents(data[base])
    assert pair == packages['core'] | packages['connect']
    for name, key in expected.items():
        assert inner[name] == PINS[key]['sha256'] and contents(data[name]) == packages[key]
    return pair


def file_cycle(profile, packages, pair, plugins, old):
    addons = profile / 'Interface/AddOns'
    for name in ('WTF/Account/Test/bindings-cache.wtf', 'WTF/Account/Test/macros-cache.txt',
                 'WTF/Account/Test/SavedVariables/QuestTargets.lua',
                 'WTF/Account/Test/Realm/Alt/SavedVariables/QuestTargets.lua',
                 'Interface/AddOns/Unrelated/Unrelated.toc'):
        path = profile / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(name)
    untouched = snapshot(profile)
    unpack(addons, pair)
    base = snapshot(profile)
    for key in plugins:
        unpack(addons, packages[key])
        remove(addons, [key])
        assert snapshot(profile) == base, key
    for key in plugins:
        unpack(addons, packages[key])
    fresh = snapshot(profile)
    remove(addons, PAIR | plugins)
    assert snapshot(profile) == untouched
    for version, files in old.items():
        unpack(addons, files)
        before = snapshot(profile)
        # Reproduce an unsafe overwrite, then repeat with clean folder replacement.
        unpack(addons, pair)
        stale = set(files) - pair.keys()
        assert stale and all((addons / name).exists() for name in stale)
        assert not {p.split('/', 1)[1] for p in stale} & set(toc(pair, 'core'))
        remove(addons, PAIR)
        unpack(addons, pair)
        for key in plugins:
            unpack(addons, packages[key])
        assert snapshot(profile) == fresh, version
        remove(addons, PAIR | plugins)
        unpack(addons, files)
        assert snapshot(profile) == before, version
        remove(addons, ['core'])
        assert snapshot(profile) == untouched


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('packages', type=Path)
    parser.add_argument('downloads', type=Path)
    parser.add_argument('old', nargs='+', type=Path, help='Previously verified 1.9.x archives')
    args = parser.parse_args()
    packages = {}
    for key, pin in PINS.items():
        data = (args.packages / pin['file']).read_bytes()
        assert sha256(data).hexdigest() == pin['sha256']
        packages[key] = contents(data)
    old = {version_of(path): contents(path.read_bytes()) for path in args.old}
    assert len(old) == len(args.old)
    with tempfile.TemporaryDirectory() as work:
        root = Path(work)
        staged = stage_release(root / 'stage')
        verify(staged)
        release = dict(packages, core=contents(staged.read_bytes()))
        for version, files in old.items():
            assert version.startswith('1.9.') and all(k.startswith('QuestTargets/') for k in files)
            print(version, 'obsolete files after overwrite:', len(files.keys() - release['core'].keys()))
        assert packages['core'].keys() == release['core'].keys()
        assert [f for f in packages['core'] if packages['core'][f] != release['core'][f]] == [
            'QuestTargets/QuestTargets.toc']
        assert loadable(release, {'core'}) == set()
        assert loadable(release, PAIR, {'connect'}) == set()
        assert loadable(release, PAIR, {'core'}) == {'connect'}
        assert loadable(release, PAIR) == PAIR
        for client, build in BUILDS.items():
            plugins = {k for k, s in CATALOG.items() if client in s.get('flavors', {})}
            included = {k for k in packages if str(build['interface']) in
                        toc(packages[k], k)[0].split(': ', 1)[1].split(', ')}
            assert included == PAIR | plugins
            pair = distribution(args.downloads, client, plugins, packages)
            file_cycle(root / client / 'manual', packages, pair, plugins, old)
            file_cycle(root / client / 'release', release, release['core'] | release['connect'], plugins, old)
            for key in plugins:
                group = PAIR | {key}
                assert loadable(release, group) == group
                assert loadable(release, group, {'connect'}) == set()
                assert loadable(release, group, {'core'}) == {'connect'}
                assert loadable(release, group, {key}) == PAIR
            # One clean login per plugin, the base alone and all matching plugins together.
            for selection in ([], *([key] for key in sorted(plugins)), sorted(plugins)):
                lua = session(SimpleNamespace(products=args.packages, core=staged), selection, build['interface'])
                lua.execute("""
                    boot();flush()
                    assert(NextConnectAPI.GetEngineStatus()=="READY" and NS.app.loggedIn)
                    assert(#NextConnectAPI.GetPluginSnapshot()==...)
                    assert(NS.UI.master.entry.names.Waldwolf)
                """, len(selection))
            print(client, len(plugins), 'plugins, both installation paths and rollbacks passed')


if __name__ == '__main__':
    main()
