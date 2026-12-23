param(
    [switch]$Check,
    [string]$Version
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$output = Join-Path $root 'QuestTargets/PatchNotesData.lua'
$locales = @('deDE', 'enUS', 'esES', 'frFR', 'trTR', 'zhCN', 'ptBR', 'itIT', 'koKR', 'jaJP', 'zhTW', 'ruRU', 'esMX')
$translationStart = @{ptBR = '1.9.4'; itIT = '1.9.4'; koKR = '1.9.4'; jaJP = '1.9.4'; zhTW = '1.9.4'; ruRU = '1.9.4'; esMX = '1.9.4'}
$historySources = @{esMX = 'esES'}
$lines = [System.Collections.Generic.List[string]]::new()
$gazette = [ordered]@{}
$changeTypes = @('added', 'changed', 'deprecated', 'removed', 'fixed', 'security', 'important')
$withdrawals = 0
$lines.Add('-- Generated from CHANGELOG.md and docs/changelog/*.md by tools/update_patch_notes.ps1.')
$lines.Add('local _, NS = ...')
$lines.Add('NS.PatchNotesData = {')

function LuaString([string]$value) {
    '"' + $value.Replace('\', '\\').Replace('"', '\"') + '"'
}

$referenceShape = $null
$localizedCounts = @{}
foreach ($locale in $locales) {
    $relativePath = if ($locale -eq 'deDE') { 'CHANGELOG.md' } else { "docs/changelog/$locale.md" }
    $versions = @{}
    $shape = [System.Collections.Generic.List[string]]::new()
    $previous = $null
    $sections = 0
    $items = 0
    $hasParagraph = $false
    $lines.Add("    $locale = {")
    foreach ($line in [IO.File]::ReadLines((Join-Path $root $relativePath))) {
        # A category belongs to its German bullet, never to the displayed text.
        $kind = $null
        if ($line -match '<!--\s*gazette\b') {
            if ($locale -ne 'deDE' -or $sections -eq 0 -or
                $line -cnotmatch '^(- \S.*?)[ \t]+<!--\s*gazette:([a-z]+)\s*-->\s*$') {
                throw "${relativePath}: expected one Gazette marker at the end of a German bullet: $line"
            }
            $line = $Matches[1]
            $kind = $Matches[2]
            if ($kind -cnotin $changeTypes -or $line -match '<!--\s*gazette\b') {
                throw "${relativePath}: invalid or duplicate Gazette type '$kind' in ${number}: $line"
            }
        }
        if ($line -match '^## (\d+\.\d+\.\d+) . (.+)$') {
            $number = $Matches[1]
            $date = $Matches[2]
            # Gazette needs one calendar date and withdrawal status across all
            # languages. The in-game journal keeps its translated display dates.
            $yanked = $date -match ' \[YANKED\]$'
            if ($yanked) {
                if ($locale -ne 'deDE') { throw "Mark withdrawals in CHANGELOG.md only ($relativePath)." }
                if ($null -eq $previous -or ($Version -and $Version.Split('-')[0] -eq $number)) {
                    throw "Cannot withdraw the current or packaged version $number."
                }
                if (++$withdrawals -gt 256) { throw 'Gazette supports at most 256 withdrawals.' }
                $date = $date -replace ' \[YANKED\]$', ''
            }
            if ($locale -eq 'deDE') {
                $fields = @()
                if ($date -ne 'Vorschau' -or $null -ne $previous) {
                    $culture = [cultureinfo]::InvariantCulture
                    $iso = [datetime]::ParseExact($date, 'dd.MM.yyyy', $culture).ToString('yyyy-MM-dd', $culture)
                    $fields += 'date=' + (LuaString $iso)
                }
                if ($yanked) { $fields += 'yanked=true' }
                $entry = [pscustomobject]@{
                    Fields = $fields
                    Tagged = $null
                    Sections = [System.Collections.Generic.List[object]]::new()
                }
                $gazette[$number] = $entry
            }
            if ($null -ne $previous) {
                if ([version]$number -ge $previous -or $items -eq 0) {
                    throw "$($relativePath): expected a nonempty entry and descending versions near $line"
                }
                $lines.Add('                }},')
                $lines.Add('            }},')
                $shape.Add("items=$items")
            }
            $versions[$number] = $true
            $shape.Add("version=$number")
            $previous = [version]$number
            $lines.Add(('        {{ version = {0}, date = {1}, sections = {{' -f (LuaString $number), (LuaString $date)))
            $sections = 0
            $items = 0
            $hasParagraph = $false
        } elseif ($null -ne $previous -and $line -match '^### (.+)$') {
            if ($sections -gt 0) {
                if ($items -eq 0) { throw "$($relativePath): empty section before $line" }
                $lines.Add('                }},')
                $shape.Add("items=$items")
            }
            $lines.Add(('                {{ title = {0}, items = {{' -f (LuaString $Matches[1])))
            if ($locale -eq 'deDE') {
                $sectionTypes = [System.Collections.Generic.List[string]]::new()
                $entry.Sections.Add($sectionTypes)
            }
            $sections += 1
            $items = 0
            $hasParagraph = $false
        } elseif ($sections -gt 0 -and $line -match '^- (.+)$') {
            if ($hasParagraph) { throw "$($relativePath): bullets must precede the section paragraph." }
            $lines.Add(('                    {0},' -f (LuaString $Matches[1])))
            if ($locale -eq 'deDE') {
                # Preserve untyped Markdown releases. A partial mapping would
                # silently drop all categories for the release in the adapter.
                if ($null -eq $entry.Tagged) { $entry.Tagged = [bool]$kind }
                if ($entry.Tagged -ne [bool]$kind) {
                    throw "CHANGELOG.md: mark every bullet or none with a Gazette type in ${number}: $line"
                }
                if ($kind) { $sectionTypes.Add($kind) }
            }
            $items += 1
        } elseif ($items -gt 0 -and -not $hasParagraph -and $line -match '^([^#\s-].*)$') {
            $lines.Add(('                    paragraph = {0},' -f (LuaString $Matches[1])))
            $hasParagraph = $true
            $shape.Add('paragraph')
        } elseif ($null -ne $previous -and $line.Trim()) {
            throw "$($relativePath): unexpected changelog line: $line"
        }
    }
    if (-not $versions.Count -or $items -eq 0) { throw "$($relativePath): no complete final entry." }
    $shape.Add("items=$items")
    $lines.Add('                }},')
    $lines.Add('            }},')
    $lines.Add('    },')
    if ($locale -eq 'deDE') { $referenceShape = $shape }
    $expectedShape = $referenceShape
    if ($translationStart.ContainsKey($locale)) {
        # The new translations cover 1.9.4 onward. Reuse earlier entries below.
        for ($i = 0; $i -lt $referenceShape.Count; $i++) {
            if ($referenceShape[$i] -match '^version=(.+)$' -and [version]$Matches[1] -lt [version]$translationStart[$locale]) {
                $expectedShape = $referenceShape.GetRange(0, $i)
                break
            }
        }
    }
    if (($shape -join '|') -cne ($expectedShape -join '|')) {
        throw "$($relativePath): translated versions, sections and bullet counts must match CHANGELOG.md."
    }
    if ($translationStart.ContainsKey($locale)) { $localizedCounts[$locale] = $versions.Count }
    if ($Version) {
        $baseVersion = $Version.Split('-')[0]
        $historical = $translationStart.ContainsKey($locale) -and [version]$baseVersion -lt [version]$translationStart[$locale]
        if (-not $historical -and -not $versions.ContainsKey($baseVersion)) {
            throw "No entry for $Version in $relativePath"
        }
    }
}
$lines.Add('}')
$lines.Add('')
$lines.Add('NS.GazetteReleases = {')
foreach ($number in $gazette.Keys) {
    $entry = $gazette[$number]
    $fields = $entry.Fields
    if ($entry.Tagged) {
        $rows = foreach ($section in $entry.Sections) {
            $types = foreach ($kind in $section) { LuaString $kind }
            '{' + ($types -join ', ') + '}'
        }
        $fields += 'types={' + ($rows -join ', ') + '}'
    }
    $lines.Add(('    [{0}] = {{{1}}},' -f (LuaString $number), ($fields -join ', ')))
}
$lines.Add('}')
$lines.Add('')
$lines.Add('-- Reuse entries published before these translations were added.')
$lines.Add('local historySources = {')
foreach ($locale in $locales) {
    if ($localizedCounts.ContainsKey($locale)) {
        $source = if ($historySources.ContainsKey($locale)) { $historySources[$locale] } else { 'enUS' }
        $lines.Add(('    {0} = {{locale = "{1}", translated = {2}}},' -f $locale, $source, $localizedCounts[$locale]))
    }
}
$lines.Add('}')
$lines.Add('for locale, fallback in pairs(historySources) do')
$lines.Add('    local history = NS.PatchNotesData[fallback.locale]')
$lines.Add('    for index = fallback.translated + 1, #history do')
$lines.Add('        history[index].locale = fallback.locale')
$lines.Add('        table.insert(NS.PatchNotesData[locale], history[index])')
$lines.Add('    end')
$lines.Add('end')
$result = ($lines -join "`n") + "`n"
if ($Check) {
    if (-not (Test-Path -LiteralPath $output) -or [IO.File]::ReadAllText($output).Replace("`r`n", "`n") -cne $result) {
        throw 'PatchNotesData.lua is out of date. Run tools/update_patch_notes.ps1.'
    }
} else {
    [IO.File]::WriteAllText($output, $result, [Text.UTF8Encoding]::new($false))
}
