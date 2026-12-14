"""Prepare and compare Gazette's standalone build without replacing Next!'s live provider."""
import argparse
import re
from datetime import date
from pathlib import Path

from lupa.lua51 import LuaRuntime, lua_type

ADDON = Path(__file__).resolve().parents[1] / 'QuestTargets'
TOC = 'QuestTargets.toc'
PROVIDER = 'GazetteProvider.lua'
# The last published archive before structured changes. Its original Markdown
# is imported by Gazette, never reinterpreted as a new list of changes.
LEGACY = '1.9.6'
LAST_MARKDOWN_ID = 1009006
ALIASES = {'new': 'added', 'improved': 'changed'}
CHANGE_TYPES = {'added', 'changed', 'deprecated', 'removed', 'fixed', 'security', 'important'}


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
            AddonGazette = {
                apiVersion=1, apiMinorVersion=1, schemaVersion=1.1,
                features={keepAChangelog=true, yankedReleases=true},
                Register=function(name, value)
                    assert(name == "QuestTargets")
                    current = value
                    return true
                end,
            }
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
            assert(current, "Missing or withdrawn release " .. version)
            assert(current.schemaVersion == 1.1 and current.profile.locale == language
                and current.currentVersion == version, "Invalid Gazette provider for " .. language)
            return current
        ''', locale, version)
        return by_id(provider)


def by_id(provider):
    rows = provider.getReleases(None)
    releases = {row.id: row for row in array(rows)}
    if not releases or len(releases) != len(rows) or max(releases) != provider.currentReleaseId:
        raise ValueError('Missing or duplicate release ID')
    # Next! bundles the entire archive, so cached imports and full imports
    # must report exactly the same withdrawals.
    for row in releases.values():
        if row.yanked is not None and not isinstance(row.yanked, bool):
            raise ValueError(f'Invalid yanked flag for {row.version}')
    withdrawn = {key for key, row in releases.items() if row.yanked}
    ids = provider.yankedIds
    if ids is not None and (lua_type(ids) != 'table' or len(ids) > 256 or len(list(ids)) != len(ids)):
        raise ValueError('Expected a dense yankedIds array of at most 256 IDs')
    advertised = array(ids) if ids is not None else []
    if (len(advertised) != len(withdrawn) or set(advertised) != withdrawn
            or any(key <= 0 or key >= provider.currentReleaseId for key in withdrawn)):
        raise ValueError('Invalid yankedIds or mismatch with release history')
    return releases


def legacy_fixture(addon):
    """Make the published v1.9.6 provider executable in Gazette's restricted validator."""
    if metadata(addon, 'Version') != LEGACY:
        raise ValueError('Wrong Gazette migration baseline')
    # 1.9.6 predates profile.locale. Label its selected language and the shared
    # historical translations. Use the same calendar dates in ISO form.
    parts = ['''local name, ns = ...
local receiver = AddonGazette
function C_AddOns.GetAddOnMetadata(_, field)
    if field == "Version" then return "1.9.6" end
end
AddonGazette = {apiVersion=1, Register=function(_, provider)
    local locale = GetLocale()
    provider.profile.locale = locale
    local languages, dates = {}, {}
    for _, entry in ipairs(ns.PatchNotesData.deDE) do
        local day, month, year = entry.date:match("^(%d%d)%.(%d%d)%.(%d%d%d%d)$")
        dates[entry.version] = year .. "-" .. month .. "-" .. day
    end
    for i, entry in ipairs(ns.PatchNotesData[locale]) do
        if entry == ns.PatchNotesData.enUS[i] then languages[entry.version] = "enUS"
        elseif entry == ns.PatchNotesData.esES[i] then languages[entry.version] = "esES" end
    end
    local fetch = provider.getReleases
    provider.getReleases = function(after)
        local rows = fetch(after)
        for _, row in ipairs(rows) do
            row.locale = languages[row.version] or locale
            row.date = dates[row.version]
        end
        return rows
    end
    if receiver then return receiver.Register(name, provider) end
    AddonGazettePendingV1 = {{name, provider}}
end}''']
    parts.extend(f'(function(...)\n{source}\nend)(name, ns)' for source in modules(addon))
    return ';\n'.join(parts)


def release_heading(row, draft):
    if draft and row.date is None:
        return f'## [{row.version}]'
    try:
        if date.fromisoformat(row.date).isoformat() != row.date:
            raise ValueError
    except (TypeError, ValueError) as exc:
        raise ValueError(f'Expected ISO release date for {row.version}') from exc
    status = ' [YANKED]' if row.yanked else ''
    return f'## [{row.version}] - {row.date}{status}'


def markdown(releases, *, preview=False):
    """Project Next!'s localized sections onto Gazette's supported category names."""
    lines = []
    for key in sorted(releases, reverse=True):
        row = releases[key]
        # Gazette keeps the baseline Markdown even when applying a withdrawal.
        if lines and key <= LAST_MARKDOWN_ID and not row.yanked:
            continue
        lines.append(release_heading(row, draft=preview and not lines))
        if not row.changes:
            lines.extend('- ' + text for text in array(row.lines))
            continue
        last = None
        for change in array(row.changes):
            if change.type not in CHANGE_TYPES:
                raise ValueError(f'Unsupported change type {change.type} in {row.version}')
            if change.type != last:
                lines.append('### ' + change.type.capitalize())
                last = change.type
            lines.append('- ' + change.text)
    return '\n'.join(lines) + '\n'


def write_inputs(addon, folder, version, *, preview=False):
    runtime = NextProvider(addon)
    toc = (addon / TOC).read_text(encoding='utf-8')
    toc = toc.replace('## Version: ' + metadata(addon, 'Version'), '## Version: ' + version)
    (folder / TOC).write_text(toc, encoding='utf-8')
    for locale in runtime.locales:
        notes = markdown(runtime.releases(locale, version), preview=preview)
        (folder / f'{locale}.md').write_text(notes, encoding='utf-8')


def contents(row):
    if row.id <= LAST_MARKDOWN_ID:
        return row.markdown
    if row.changes:
        return [(ALIASES.get(change.type, change.type), change.text) for change in array(row.changes)]
    return array(row.lines)


def compare(locale, expected, actual):
    if expected.keys() != actual.keys():
        raise ValueError(f'{locale} release IDs differ between Gazette and Next!')
    for key, row in expected.items():
        other = actual[key]
        if (row.version != other.version or row.locale != (other.locale or locale)
                or row.date != other.date or bool(row.yanked) != bool(other.yanked)
                or contents(row) != contents(other)):
            raise ValueError(f'{locale} content differs for {row.version} (ID {key})')


def verify(folder):
    runtime = NextProvider(ADDON)
    version = metadata(folder, 'Version')
    source = (folder / PROVIDER).read_text(encoding='utf-8')
    for client in [*runtime.locales, 'enGB', 'ptPT']:
        locale = runtime.lua.globals().NS.LanguageCode(client)
        lua = LuaRuntime(register_eval=False, register_builtins=False)
        lua.execute('locale = ...; function GetLocale() return locale end', client)
        lua.execute(source, 'QuestTargets')
        generated = lua.globals().AddonGazettePendingV1[1][2]
        if (generated.schemaVersion != 1.1 or generated.profile.locale != locale
                or generated.currentVersion != version):
            raise ValueError(f'Wrong generated schema, language or version for {client} {version}')
        compare(locale, runtime.releases(locale, version), by_id(generated))
        print(f'OK {client} · {locale} · {version} · {generated.currentReleaseId}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder', type=Path)
    parser.add_argument('--baseline', type=Path, help='Stage inputs using the published 1.9.6 addon')
    parser.add_argument('--preview', action='store_true', help='Check the newest draft in temporary files')
    args = parser.parse_args()
    if args.baseline:
        args.folder.mkdir(parents=True, exist_ok=False)
        target = NextProvider(ADDON).latest if args.preview else base_version(metadata(ADDON, 'Version'))
        write_inputs(ADDON, args.folder, target, preview=args.preview)
        (args.folder / 'previous.lua').write_text(legacy_fixture(args.baseline), encoding='utf-8')
    else:
        verify(args.folder)
