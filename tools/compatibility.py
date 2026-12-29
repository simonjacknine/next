"""Generate or check the Next! 2.0 player matrix. Never contacts a publishing service."""
import argparse
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
START = '<!-- next-compatibility:start -->'
END = '<!-- next-compatibility:end -->'
CLIENTS = {'Forever': 'Forever', 'Classic': 'Era', 'TBC': 'TBC', 'Mists': 'Mists', 'Retail': 'Retail'}
# Display names only. Eligibility and URLs come from the distribution manifest.
GROUPS = {
    'Leveling guides': {
        'adventureguideforever': 'Adventure Guide Forever', 'followthearrow': 'Follow The Arrow',
        'guidelime': 'Guidelime', 'openxp': 'OpenXP', 'polestar': 'Polestar', 'restedxp': 'RestedXP',
        'wowproguides': 'WoW-Pro Guides',
    },
    'Quest trackers': {
        'daylightui': 'DaylightUI', 'ellesmereui': 'EllesmereUI', 'flareui': 'FlareUI',
        'onemorequest': 'OneMoreQuest', 'questie': 'Questie', 'questonforever': 'Queston Forever',
    },
    'Rares and loot': {'itemtree': 'ItemTree', 'rarescanner': 'RareScanner', 'silverdragon': 'SilverDragon'},
    'Action bars': {'bartender4': 'Bartender4'},
    'Navigation': {'shortestpathforever': 'Shortest Path Forever'},
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def table_row(cells):
    return '| ' + ' | '.join(cells) + ' |'


def render(packages, clients):
    keys = [key for group in GROUPS.values() for key in group]
    require(sorted(keys) == sorted(set(packages) - {'core', 'connect'}), 'Check plugin groups and package IDs')
    require(set(clients) == set(CLIENTS), 'Check the client columns')
    require('Retail' in packages['restedxp']['flavors'], 'Update the provisional RestedXP note')
    totals = dict.fromkeys(CLIENTS, 0)
    lines = [
        '## Next! 2.0 compatibility', '',
        '**Start with Next! and Next! Connect on every client.** For quest and spawn data on Forever, '
        'Classic Era, TBC and Mists, also install the matching QuestieDB. Retail uses the game’s quest log.',
        '',
        'Find your addon below and read across to your client. For example, to use your current RestedXP '
        'step, keep RestedXP and add **Next! for RestedXP**. Skip plugins for addons you don’t use.',
        '',
        '**✓** Available in the test package · ✓\\* Provisional · **–** Unavailable for this client',
        '',
        table_row(['Integration', *CLIENTS.values()]), table_row(['---', *[':---:'] * len(CLIENTS)]),
    ]
    for group, items in GROUPS.items():
        lines.append(table_row([f'**{group}**', *[''] * len(CLIENTS)]))
        for key, name in items.items():
            product = packages[key]
            flavors = product['flavors']
            require(flavors and flavors.keys() <= CLIENTS.keys(), f'{key} has unknown or empty client support')
            cells = [f"[{name}](https://github.com/{product['repository']})"]
            for client in CLIENTS:
                if client not in flavors:
                    cells.append('–')
                    continue
                pin = clients[client]
                require((flavors[client]['interface'], flavors[client]['build']) == (pin['interface'], pin['version']),
                        f'{key} has stale {client} pins')
                totals[client] += 1
                cells.append('✓*' if (key, client) == ('restedxp', 'Retail') else '✓')
            lines.append(table_row(cells))
    lines += [
        table_row(['**Optional plugins**', *(f'**{n}**' for n in totals.values())]), '',
        '\\* **RestedXP on Retail** still needs an in-game check with a loaded guide. '
        'The totals include this test case. All checks so far are based on package and Lua tests.', '',
        '**Also check**', '',
        '- QuestieDB and Addon Gazette work without a plugin. The Questie tracker has its own plugin.',
        '- WoW-Pro Guides needs WoW-Pro Leveling and QuestieDB. Enable the Quests module for DaylightUI '
        'or the Quest Tracker module for EllesmereUI.',
        '- Type `/nextconnect` to see which addons and plugins are installed, disabled or missing.', '',
    ]
    return '\n'.join(lines)


def check_sibling(path, product, clients, title=None):
    manifest = json.loads((path / 'tools/product.json').read_text(encoding='utf-8'))
    for field, value in product.items():
        require(manifest.get(field) == value, f'{path} differs from packages.json in {field}')
    toc = (path / product['toc']).read_text(encoding='utf-8-sig')
    versions = re.findall(r'^## Interface: (.+)$', toc, re.M)
    flavors = product.get('flavors', clients)
    expected = sorted(pin['interface'] for pin in flavors.values())
    require(len(versions) == 1 and sorted(map(int, versions[0].split(','))) == expected,
            f'{path} has inconsistent TOC interfaces')
    if title:
        require(manifest['displayName'] == 'NEXT! for ' + title, f'{path} has a different plugin name')
        source = (path / 'Plugin.lua').read_text(encoding='utf-8')
        declarations = re.findall(r'\binterfaces\s*=\s*\{([^}]+)\}', source)
        require(len(declarations) == 1 and sorted(map(int, re.findall(r'\d+', declarations[0]))) == expected,
                f'{path} has inconsistent registration interfaces')
    else:
        require({k: (v['interface'], v['build']) for k, v in manifest['flavors'].items()} ==
                {k: (v['interface'], v['version']) for k, v in clients.items()}, 'Check Connect client pins')


def sync(repo, fragment, write):
    path = repo / 'README.md'
    text = path.read_text(encoding='utf-8')
    require(text.count(START) == text.count(END) == 1 and text.index(START) < text.index(END),
            f'{path} requires a single matrix block')
    updated = text.split(START)[0] + START + '\n' + fragment + END + text.split(END)[1]
    for output, content in [(path, updated), (repo / 'docs/curseforge-compatibility.md', fragment)]:
        if write:
            output.write_text(content, encoding='utf-8')
        else:
            require(output.is_file() and output.read_text(encoding='utf-8') == content,
                    f'{output} is stale. Run tools/compatibility.py --write with the matching checkouts.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--check', action='store_true')
    mode.add_argument('--write', action='store_true')
    parser.add_argument('--connect', type=Path, help='NextConnect checkout')
    parser.add_argument('--plugins', type=Path, help='Parent directory of the next-for-* checkouts')
    args = parser.parse_args()
    packages = json.loads((ROOT / 'tools/packages.json').read_text())
    clients = json.loads((ROOT / 'tools/client-versions.json').read_text())['flavors']
    fragment = render(packages, clients)
    if args.connect:
        check_sibling(args.connect, packages['connect'], clients)
    if args.plugins:
        for group in GROUPS.values():
            for key, title in group.items():
                product = packages[key]
                check_sibling(args.plugins / product['repository'].split('/')[-1], product, clients, title)
    sync(ROOT, fragment, args.write)
    if args.connect:
        sync(args.connect, fragment, args.write)
    print(f"Matrix verified for {len(packages) - 2} plugins and {len(clients)} clients.")


if __name__ == '__main__':
    main()
