"""Offline checks for a pinned, non-publishable NEXT! distribution preview."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess
import sys
from zipfile import ZipFile, BadZipFile, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
TOOLS = ROOT / 'tools'
CLIENTS = json.loads((TOOLS / 'client-versions.json').read_text())['flavors']


def require(condition, message):
    if not condition:
        raise ValueError(message)


def check_catalog(catalog, pins):
    """The base pair has one hard dependency. Hosts are always optional."""
    require(catalog.keys() == pins.keys() and {'core', 'connect'} <= catalog.keys(),
            'Missing or unexpected product in distribution')
    core = catalog['core']
    public = json.loads((TOOLS / 'curseforge.json').read_text())
    require((core['repository'], core['repositoryId'], core['curseforgeProjectId']) ==
            (public['repository'], public['repositoryID'], public['projectID']),
            'Core identity differs from the live CurseForge project')
    pending = []
    for field in ('repository', 'repositoryId', 'directory', 'curseforgeProjectId'):
        seen = set()
        for key, spec in catalog.items():
            value = spec[field]
            if field == 'curseforgeProjectId' and value is None:
                pending.append(key)
                continue
            if field.endswith('Id'):
                require(type(value) is int and value > 0, f'{key}: invalid {field}')
            else:
                value = value.casefold()
            require(value not in seen, f'{key}: duplicate {field}')
            seen.add(value)
    for key, spec in catalog.items():
        pin = pins[key]
        for field in ('repository', 'repositoryId'):
            require(pin[field] == spec[field], f'{key}: wrong {field}')
        if pin.get('localOnly'):
            require(key in ('core', 'connect') and 'commit' not in pin and
                    re.fullmatch('[a-f0-9]{40}', pin['basedOn']), f'{key}: invalid local preview base')
        else:
            require(re.fullmatch('[a-f0-9]{40}', pin['commit']), f'{key}: missing commit pin')
        require(re.fullmatch('[a-f0-9]{64}', pin['sha256']), f'{key}: missing ZIP digest')
        prefix = 'Next' if key == 'core' else spec['directory']
        require(pin['file'] == f"{prefix}-{pin['version']}.zip" and Path(pin['file']).name == pin['file'],
                f'{key}: mismatched artifact name')
        deps = {'core': ['connect'], 'connect': []}.get(key, ['core', 'connect'])
        require(spec['requiredProductIds'] == deps, f'{key}: invalid dependency graph')
    return pending


def check_digest(path, pin):
    require(path.name == pin['file'] and sha256(path.read_bytes()).hexdigest() == pin['sha256'],
            f'{path.name}: wrong file or SHA-256')


def check_archive(path, product, pin):
    check_digest(path, pin)
    folder = product['directory']
    prefix = folder + '/'
    with ZipFile(path) as archive:
        files = set()
        seen = set()
        for info in archive.infolist():
            name = info.filename
            parts = name.rstrip('/').split('/')
            require(name.startswith(prefix) and not set(parts) & {'', '.', '..'}
                    and not set(name) & {'\\', ':'} and name.casefold() not in seen
                    and (info.external_attr >> 16) & 0o170000 != 0o120000,
                    f'{folder}: ambiguous or invalid path {name}')
            seen.add(name.casefold())
            if not info.is_dir():
                files.add(name[len(prefix):])
        require(archive.testzip() is None, f'{folder}: corrupt ZIP')
        require(product['toc'] in files and 'LICENSE' in files, f'{folder}: missing TOC or license')
        lines = archive.read(prefix + product['toc']).decode('utf-8-sig').splitlines()
        fields = {}
        scripts = []
        for raw in lines:
            line = raw.strip()
            if line.startswith('##'):
                label, _, value = line[2:].partition(':')
                key = label.strip().lower()
                require(key not in fields, f'{folder}: duplicate {key}')
                fields[key] = value.strip()
            elif line and not line.startswith('#'):
                scripts.append(line.replace('\\', '/'))
        require(all(re.fullmatch(r'(?:(?:Libs|Locales)/[A-Za-z0-9._/-]+|[A-Za-z0-9_]+)\.lua|SettingsRows\.xml', f)
                    for f in scripts), f'{folder}: non-runtime TOC entry')
        if folder != 'QuestTargets':
            require(scripts == pin['runtime'], f'{folder}: unexpected script order or file')
        require(set(scripts) <= files and 'GazetteProvider.lua' in scripts and fields.get('x-addongazette') == '1',
                f'{folder}: missing runtime file or Gazette provider')
        require(fields.get('version') in (pin['version'], 'v' + pin['version']), f'{folder}: wrong version')
        require(not fields.keys() & {'deps', 'requireddeps', 'requireddependencies', 'optionaldependencies'},
                f'{folder}: unexpected dependency alias')
        expected = [{'core': 'QuestTargets', 'connect': 'NextConnect'}[k] for k in product['requiredProductIds']]
        hosts = ['QuestieDB'] if folder == 'QuestTargets' else []
        # The immutable alpha.7 archive predates the recovery dialog. The
        # product dependency remains required, independently of WoW load order.
        if folder == 'QuestTargets' and pin['version'] != '2.0.0-alpha.7':
            hosts = expected + hosts
            expected = []
            require('ConnectRequired.lua' in scripts, 'Missing Connect recovery loader')
            if pin.get('localOnly'):
                require('ConnectWelcome.lua' in scripts and
                        scripts.index('ConnectRequired.lua') < scripts.index('ConnectWelcome.lua') < scripts.index('Main.lua'),
                        'Missing or misplaced 2.0 welcome window')
                require('ConnectAnnouncement.lua' in scripts and
                        scripts.index('ConnectRequired.lua') < scripts.index('ConnectAnnouncement.lua')
                        < scripts.index('ConnectWelcome.lua'), 'Missing or misplaced announcement archive')
        require(fields.get('dependencies', '') == ', '.join(expected), f'{folder}: wrong dependencies')
        if 'host' in product:
            hosts = [product['host'], *product.get('hostAliases', [])]
        require(fields.get('optionaldeps', '') == ', '.join(hosts), f'{folder}: wrong optional dependencies')
        interfaces = {str(v['interface']) for v in product.get('flavors', CLIENTS).values()}
        require(set(fields['interface'].split(', ')) == interfaces, f'{folder}: wrong client interfaces')
        allowed = set(scripts) | {product['toc'], 'LICENSE'}
        if folder == 'QuestTargets':
            require({'Bindings.xml', 'Libs/NOTICE.txt'} <= files, f'{folder}: missing bindings or notices')
            allowed.add('Bindings.xml')
            allowed.update(pin['assets'])
            allowed.update(f for f in files if f.startswith('Libs/') and f.endswith(('.txt', '.textile')))
        require(files == allowed, f'{folder}: file inventory differs {sorted(files ^ allowed)}')


def build_core_bundle(packages, catalog, pins, output):
    """Manual GitHub download only. Never pass this ZIP to the single-product uploader."""
    names = ('core', 'connect')
    for key in names:
        check_archive(packages / pins[key]['file'], catalog[key], pins[key])
    with ZipFile(output, 'x', compression=ZIP_DEFLATED) as bundle:
        for key in names:
            with ZipFile(packages / pins[key]['file']) as source:
                for entry in source.infolist():
                    if not entry.is_dir():
                        bundle.writestr(entry, source.read(entry))
    with ZipFile(output) as bundle:
        require(bundle.testzip() is None, 'Corrupt starter bundle')
        for key in names:
            with ZipFile(packages / pins[key]['file']) as source:
                for entry in source.infolist():
                    if not entry.is_dir():
                        require(bundle.read(entry.filename) == source.read(entry), 'Changed file in starter bundle')


def run_contracts(packages, pins, rollback):
    def archive(key):
        return packages / pins[key]['file']

    connect = archive('connect')
    for test, args in (
        ('connect', [connect]),
        ('pilot', [connect, archive('openxp'), archive('questie'), '--legacy', rollback]),
        ('guide', [packages, '--legacy', rollback]),
        ('tracker', [packages]),
        ('resource', [packages]),
        ('ui', [packages]),
    ):
        subprocess.run([sys.executable, ROOT / 'tests' / f'{test}_pair.py', *args,
                        '--core', archive('core')], cwd=ROOT, check=True)


def check_folder(packages, pins):
    # Several pair suites accept a sibling source checkout as an alternative to a ZIP.
    # This command must only exercise the exact set that passed the digest check.
    require(not any(f.is_dir() for f in packages.iterdir()), 'Use a package folder without subdirectories')
    found = {f.name for f in packages.iterdir() if f.suffix.lower() == '.zip'}
    expected = {p['file'] for p in pins.values()}
    require(found == expected, f'Missing {sorted(expected - found)}, extra {sorted(found - expected)}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('packages', type=Path, help='Directory with exactly the pinned preview ZIPs')
    parser.add_argument('--rollback', required=True, type=Path, help='Original GitHub release ZIP')
    parser.add_argument('--contracts', action='store_true', help='Run all six packaged Lua test suites')
    parser.add_argument('--core-bundle', type=Path, help='New path outside the package set for the manual starter ZIP')
    parser.add_argument('--transition', action='store_true', help='Verify the local transition builds')
    args = parser.parse_args()
    packages = args.packages.resolve()
    rollback = args.rollback.resolve()
    catalog = json.loads((TOOLS / 'packages.json').read_text())
    lock = json.loads((TOOLS / 'e09-preview.json').read_text())
    pins = lock['products']
    if args.transition:
        local = json.loads((TOOLS / 'e09-transition.json').read_text())
        require(set(local) == {'core', 'connect'} and all(p.get('localOnly') for p in local.values()),
                'Unexpected transition override')
        pins.update(local)
    pending = check_catalog(catalog, pins)
    check_digest(rollback, lock['rollback'])
    check_folder(packages, pins)
    for key, pin in pins.items():
        check_archive(packages / pin['file'], catalog[key], pin)
    print(f'Preview verified: {len(pins)} packages and rollback {rollback.name}', flush=True)
    print('Preview only. Pending CurseForge IDs:', ', '.join(pending) or 'none', flush=True)
    if args.contracts:
        args_install = ['--transition'] if args.transition else []
        subprocess.run([sys.executable, ROOT / 'tests/distribution_install.py', packages, rollback, *args_install],
                       check=True)
        run_contracts(packages, pins, rollback)
    if args.core_bundle:
        require(args.core_bundle.resolve().parent != packages, 'Keep the starter bundle separate from the verified set')
        build_core_bundle(packages, catalog, pins, args.core_bundle)


if __name__ == '__main__':
    try:
        main()
    except (OSError, KeyError, ValueError, BadZipFile) as exc:
        sys.exit(f'Distribution check failed: {exc}')
