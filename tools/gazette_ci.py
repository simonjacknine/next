"""Prepare and compare Gazette's standalone build without replacing Next!'s live provider."""
import argparse
import re
from pathlib import Path

from lupa.lua51 import LuaRuntime

ADDON = Path(__file__).resolve().parents[1] / 'QuestTargets'
TOC = 'QuestTargets.toc'
PROVIDER = 'GazetteProvider.lua'
# The last published archive before structured changes. Its original Markdown
# is imported by Gazette, never reinterpreted as a new list of changes.
LEGACY = '1.9.6'
LAST_MARKDOWN_ID = 1009006


def base_version(version):
    if not re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+(?:-hotfix)?', version):
        raise ValueError(f'Unsupported TOC version {version}')
    return version.removesuffix('-hotfix')


def metadata(addon, field):
    values = [line.split(': ', 1)[1] for line in (addon / TOC).read_text(encoding='utf-8').splitlines()
              if line.startswith(f'## {field}: ')]
    if len(values) != 1:
        raise ValueError(f'Expected one {field} in {TOC}')
    return values[0]


def modules(addon):
    for line in (addon / TOC).read_text(encoding='utf-8').splitlines():
        path = line.strip().replace('\\', '/')
        if path in ('Locale.lua', 'PatchNotesData.lua', PROVIDER) or path.startswith('Locales/'):
            yield (addon / path).read_text(encoding='utf-8')


def array(values):
    """Lua table iteration does not guarantee array order."""
    return [values[i] for i in range(1, len(values) + 1)]


class NextProvider:
    """Load the real Lua modules in manifest order with just the WoW metadata API."""

    def __init__(self, addon):
        self.lua = LuaRuntime(register_eval=False, register_builtins=False)
        self.lua.execute('''
            NS = {}
            meta = {Author=...}
            function GetAddOnMetadata(_, key) return meta[key] end
            function GetLocale() return "enUS" end
            AddonGazette = {apiVersion=1, Register=function(name, value)
                assert(name == "QuestTargets")
                current = value
                return true
            end}
        ''', metadata(addon, 'Author'))
        for source in modules(addon):
            self.lua.execute(source, 'QuestTargets', self.lua.globals().NS)
        self.locales = array(self.lua.globals().NS.LANGUAGES)
        self.latest = self.lua.globals().NS.PatchNotesData.deDE[1].version

    def releases(self, locale, version):
        provider = self.lua.execute('''
            local language, version = ...
            NS.app = {db={language=language}}
            meta.Version, current = version, nil
            NS.RegisterGazette()
            assert(current and current.profile.locale == language and current.currentVersion == version)
            return current
        ''', locale, version)
        return by_id(provider)


def by_id(provider):
    rows = provider.getReleases(None)
    releases = {row.id: row for row in array(rows)}
    if len(releases) != len(rows) or max(releases) != provider.currentReleaseId:
        raise ValueError('Missing or duplicate release ID')
    return releases


def legacy_fixture(addon):
    """Make the published v1.9.6 provider executable in Gazette's restricted validator."""
    if metadata(addon, 'Version') != LEGACY:
        raise ValueError('Wrong Gazette migration baseline')
    # 1.9.6 predates profile.locale. Label its selected language and the shared
    # historical translations without changing the original IDs, dates or text.
    parts = ['''local name, ns = ...
local receiver = AddonGazette
function C_AddOns.GetAddOnMetadata(_, field)
    if field == "Version" then return "1.9.6" end
end
AddonGazette = {apiVersion=1, Register=function(_, provider)
    local locale = GetLocale()
    provider.profile.locale = locale
    local languages = {}
    for i, entry in ipairs(ns.PatchNotesData[locale]) do
        if entry == ns.PatchNotesData.enUS[i] then languages[entry.version] = "enUS"
        elseif entry == ns.PatchNotesData.esES[i] then languages[entry.version] = "esES" end
    end
    local fetch = provider.getReleases
    provider.getReleases = function(after)
        local rows = fetch(after)
        for _, row in ipairs(rows) do row.locale = languages[row.version] or locale end
        return rows
    end
    if receiver then return receiver.Register(name, provider) end
    AddonGazettePendingV1 = {{name, provider}}
end}''']
    parts.extend(f'(function(...)\n{source}\nend)(name, ns)' for source in modules(addon))
    return ';\n'.join(parts)


def markdown(releases):
    """Project Next!'s localized sections onto Gazette's supported category names."""
    lines = []
    for key in sorted(releases, reverse=True):
        # A rebuild of the baseline itself uses the seeded record verbatim.
        if lines and key <= LAST_MARKDOWN_ID:
            break
        row = releases[key]
        lines.append('## ' + row.version)
        if not row.changes:
            lines.extend('- ' + text for text in array(row.lines))
            continue
        last = None
        for change in array(row.changes):
            if change.type != last:
                lines.append('### ' + change.type)
                last = change.type
            lines.append('- ' + change.text)
    return '\n'.join(lines) + '\n'


def write_inputs(addon, folder, version):
    runtime = NextProvider(addon)
    toc = (addon / TOC).read_text(encoding='utf-8')
    toc = toc.replace('## Version: ' + metadata(addon, 'Version'), '## Version: ' + version)
    (folder / TOC).write_text(toc, encoding='utf-8')
    for locale in runtime.locales:
        notes = markdown(runtime.releases(locale, version))
        (folder / f'{locale}.md').write_text(notes, encoding='utf-8')


def contents(row):
    if row.id <= LAST_MARKDOWN_ID:
        return row.date, row.markdown
    if row.changes:
        return [(change.type, change.text) for change in array(row.changes)]
    return array(row.lines)


def compare(locale, expected, actual):
    if expected.keys() != actual.keys():
        raise ValueError(f'{locale} release IDs differ between Gazette and Next!')
    for key, row in expected.items():
        other = actual[key]
        if (row.version != other.version or row.locale != (other.locale or locale)
                or contents(row) != contents(other)):
            raise ValueError(f'{locale} content differs for {row.version} (ID {key})')


def verify(folder):
    runtime = NextProvider(ADDON)
    version = metadata(folder, 'Version')
    source = (folder / PROVIDER).read_text(encoding='utf-8')
    for locale in runtime.locales:
        lua = LuaRuntime(register_eval=False, register_builtins=False)
        lua.execute('locale = ...; function GetLocale() return locale end', locale)
        lua.execute(source, 'QuestTargets')
        generated = lua.globals().AddonGazettePendingV1[1][2]
        if generated.profile.locale != locale or generated.currentVersion != version:
            raise ValueError(f'Wrong generated language or version for {locale} {version}')
        compare(locale, runtime.releases(locale, version), by_id(generated))
        print(f'OK {locale} · {version} · {generated.currentReleaseId}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder', type=Path)
    parser.add_argument('--baseline', type=Path, help='Stage inputs using the published 1.9.6 addon')
    parser.add_argument('--preview', action='store_true', help='Check the newest draft in temporary files')
    args = parser.parse_args()
    if args.baseline:
        args.folder.mkdir(parents=True, exist_ok=False)
        target = NextProvider(ADDON).latest if args.preview else base_version(metadata(ADDON, 'Version'))
        write_inputs(ADDON, args.folder, target)
        (args.folder / 'previous.lua').write_text(legacy_fixture(args.baseline), encoding='utf-8')
    else:
        verify(args.folder)
