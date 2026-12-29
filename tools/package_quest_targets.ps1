param(
    [ValidateSet('All', 'Both', 'Classic', 'TBC', 'Mists', 'Forever', 'Retail', 'Minimal')][string]$Flavor = 'All',
    [switch]$AddonOnly,
    [switch]$ConnectAlpha,
    [switch]$StageForVerification,
    [switch]$CurseForge,
    [ValidatePattern('^\d+\.\d+\.\d+$')][string]$PreviewVersion,
    [ValidatePattern('^(?:-r(?:[2-9]|[1-9]\d+)|-rc[1-9]\d*)$')][string]$Revision,
    [string]$OutputDirectory
)
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskAddon = Join-Path $taskRoot 'QuestTargets'
$taskDist = Join-Path $taskRoot 'dist'
if ($OutputDirectory) { $taskDist = [IO.Path]::GetFullPath($OutputDirectory) }
$taskVersion = (Select-String -LiteralPath (Join-Path $taskAddon 'QuestTargets.toc') -Pattern '^## Version: (.+)$').Matches[0].Groups[1].Value
if ($PreviewVersion) {
    if ($Revision) { throw 'Preview builds cannot have a stable release revision' }
    $taskVersion = $PreviewVersion + '-preview.' + [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss-fff') + 'Z'
}
& (Join-Path $PSScriptRoot 'update_patch_notes.ps1') -Check -Version $taskVersion
if ($ConnectAlpha) {
    if ($CurseForge -or $PreviewVersion -or $Revision) { throw 'Connect alpha is local only' }
    $taskVersion = '2.0.0-alpha.13'
}
$modular = $ConnectAlpha -or ([int]($taskVersion.Split('.')[0]) -ge 2)
$taskClientPins = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'client-versions.json') -Raw | ConvertFrom-Json
$taskInterfaces = (Select-String -LiteralPath (Join-Path $taskAddon 'QuestTargets.toc') -Pattern '^## Interface: (.+)$').Matches[0].Groups[1].Value -split ',\s*'
foreach ($taskClientPin in $taskClientPins.flavors.PSObject.Properties) {
    if ([string]$taskClientPin.Value.interface -notin $taskInterfaces) {
        throw "TOC interface differs from pinned $($taskClientPin.Name) client"
    }
}
$taskRuntimeFiles = @('QuestTargets.toc','Bindings.xml','Core.lua','MyTargets.lua','Locale.lua', 'Locales/ptBR.lua', 'Locales/itIT.lua', 'Locales/koKR.lua', 'Locales/jaJP.lua', 'Locales/zhTW.lua', 'Locales/ruRU.lua', 'Locales/esMX.lua','Database.lua','Proximity.lua','PickerModel.lua','PickerDismiss.lua','Gamepad.lua', 'SourceContract.lua', 'ShortestPath.lua', 'PickerNavigation.lua', 'Bartender.lua','TargetPicker.lua','PickerLaunchers.lua','Resolvers.lua','Scanner.lua','UI.lua','LoginNotices.lua','Resize.lua','SettingsRows.xml','Master.lua','MasterMacro.lua','QuestieTracker.lua','EllesmereTracker.lua','FlareUITracker.lua','OneMoreQuestTracker.lua','TrackerOverlay.lua', 'DaylightUITracker.lua', 'QuestonTracker.lua', 'WoWPro.lua', 'OpenXP.lua', 'AdventureGuide.lua','TargetEngine.lua', 'TargetSources.lua', 'RestedXP.lua','ItemTree.lua', 'FarmActions.lua','RareScanner.lua', 'RareActions.lua','TargetActions.lua', 'BuiltinSources.lua', 'Diagnostics.lua','ConnectOverlays.lua', 'SourceRegistry.lua', 'API.lua', 'Main.lua','Textures/QuestCompassUp.tga','Textures/QuestCompassDown.tga','Textures/TransparencyEye.tga','Textures/FeedbackQR.tga','Textures/RarePulse.tga','Textures/PickerAdd.tga','Textures/PickerRemove.tga','Textures/PickerMasterChevron.tga')
$taskRuntimeFiles += @('PatchNotes.lua', 'PatchNotesData.lua', 'GazetteProvider.lua', 'Tutorial.lua', 'Preferences.lua', 'SettingsNews.lua', 'Textures/TutorialMrrml.tga', 'Textures/TutorialBubble.tga', 'Textures/PatchNotesGreetings.tga', 'Textures/TargetBarPlate.tga', 'Textures/TargetBarDivider.tga')
$taskRuntimeFiles += @('Textures/DividerWindrose.tga', 'Textures/DividerBrassPin.tga', 'Textures/DividerBronzeChain.tga')
$taskRuntimeFiles += @(Get-ChildItem -LiteralPath (Join-Path $taskAddon 'Libs') -File -Recurse | ForEach-Object {
    $_.FullName.Substring($taskAddon.Length + 1).Replace('\', '/')
})
if ($modular) {
    $delegatedFiles = @('ShortestPath.lua','Bartender.lua','OpenXP.lua','RestedXP.lua','AdventureGuide.lua','WoWPro.lua',
        'QuestieTracker.lua','EllesmereTracker.lua','FlareUITracker.lua','OneMoreQuestTracker.lua',
        'DaylightUITracker.lua','QuestonTracker.lua','RareScanner.lua','ItemTree.lua')
    $taskRuntimeFiles = @($taskRuntimeFiles | Where-Object { $_ -notin $delegatedFiles })
    $taskRuntimeFiles += @('ConnectPicker.lua','ConnectResources.lua','RareHover.lua','GuideQueries.lua', 'ConnectRequired.lua', 'ConnectAnnouncement.lua', 'ConnectWelcome.lua')
}
if ($AddonOnly -or $CurseForge) { $Flavor = 'Minimal' }
New-Item -ItemType Directory -Path $taskDist -Force | Out-Null
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.IO.Compression

# Render the TOC before opening the archive. Gazette verifies it against the ZIP
# together with the original provider, independently of the files in the ZIP.
$taskTocPath = Join-Path $taskAddon 'QuestTargets.toc'
if ($PreviewVersion -or $modular) {
    $text = [IO.File]::ReadAllText($taskTocPath)
    $text = [regex]::Replace($text, '(?m)^## Version: [^\r\n]+', ('## Version: ' + $taskVersion))
    if ($modular) {
        if ($ConnectAlpha) {
            # Recovery rehearsals deliberately allow Core to explain a missing companion.
            $text = $text.Replace('## OptionalDeps: ', '## OptionalDeps: NextConnect, ')
        } else {
            $text = $text.Replace('## OptionalDeps: ', "## Dependencies: NextConnect`n## OptionalDeps: ")
        }
        $text = [regex]::Replace($text, '(?m)^API\.lua\r?$', "API.lua`nGuideQueries.lua`nConnectPicker.lua`nConnectRequired.lua`nConnectAnnouncement.lua`nConnectWelcome.lua")
        $text = $text.Replace('FarmActions.lua', "ConnectResources.lua`nRareHover.lua`nFarmActions.lua")
        foreach ($file in $delegatedFiles) {
            $text = [regex]::Replace($text, '(?m)^' + [regex]::Escape($file) + '\r?\n', '')
        }
        $delegated = @('Bartender4','ShortestPathForever','Questie','RXPGuides','Polestar','FollowTheArrow','Guidelime','AdventureGuideForever','WoWPro','WoWPro_Leveling','OpenXP',
            'EllesmereUIQuestTracker','FlareUI','OneMoreQuest','DaylightUI','DaylightUI_Quests','QuestonForever','RareScanner','SilverDragon','ItemTree')
        $text = [regex]::Replace($text, '(?m)^## OptionalDeps: ([^\r\n]+)', {
            param($line)
            $keep = $line.Groups[1].Value -split ',\s*' | Where-Object { $_ -notin $delegated }
            '## OptionalDeps: ' + ($keep -join ', ')
        })
        if (-not $text.Contains('ConnectRequired.lua')) { throw 'Missing modular bootstrap' }
    }
    $taskTocBytes = [Text.UTF8Encoding]::new($false).GetBytes($text)
} else {
    $taskTocBytes = [IO.File]::ReadAllBytes($taskTocPath)
}
if ($StageForVerification) {
    $verification = Join-Path $taskDist 'verification/QuestTargets'
    New-Item -ItemType Directory -Path $verification | Out-Null
    [IO.File]::WriteAllBytes((Join-Path $verification 'QuestTargets.toc'), $taskTocBytes)
    Copy-Item -LiteralPath (Join-Path $taskAddon 'GazetteProvider.lua') -Destination $verification
}

function Add-FileEntry($archive, [string]$sourcePath, [string]$entryName) {
    $entry = $archive.CreateEntry($entryName, [IO.Compression.CompressionLevel]::Optimal)
    $entry.LastWriteTime = [DateTimeOffset]::new(2026, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
    if ($entryName -eq 'QuestTargets/QuestTargets.toc') {
        $target = $entry.Open()
        try { $target.Write($taskTocBytes, 0, $taskTocBytes.Length) } finally { $target.Dispose() }
        return
    }
    $source = [IO.File]::OpenRead($sourcePath)
    $target = $entry.Open()
    try { $source.CopyTo($target) } finally { $target.Dispose(); $source.Dispose() }
}

# Releases before the rename keep their historical archive names.
$taskArchivePrefix = if ([version]($taskVersion.Split('-')[0]) -ge [version]'1.8.1') { 'Next' } else { 'QuestTargets' }

# Legacy flavor switches remain accepted; every client uses the same archive.
$taskFlavors = @('All')
foreach ($taskFlavor in $taskFlavors) {
    $taskFiles = $taskRuntimeFiles
    foreach ($taskFile in $taskFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $taskAddon $taskFile))) { throw "Missing source: $taskFile" }
    }
    $taskZip = Join-Path $taskDist "$taskArchivePrefix-$taskVersion$Revision.zip"
    # Never replace an existing release or preview, including concurrent builds.
    $stream = [IO.File]::Open($taskZip, [IO.FileMode]::CreateNew)
    $archive = [IO.Compression.ZipArchive]::new($stream, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $taskFiles) {
            Add-FileEntry $archive (Join-Path $taskAddon $file) ('QuestTargets/' + $file.Replace('\', '/'))
        }
        if ($modular) {
            Add-FileEntry $archive (Join-Path $taskRoot 'LICENSE') 'QuestTargets/LICENSE'
        }
    } finally { $archive.Dispose(); $stream.Dispose() }
    $check = [IO.Compression.ZipFile]::OpenRead($taskZip)
    try {
        foreach ($file in $taskFiles) {
            if (-not $check.GetEntry('QuestTargets/' + $file.Replace('\', '/'))) { throw "Missing ZIP entry: $file" }
        }
        if (@($check.Entries | Where-Object { -not $_.FullName.StartsWith('QuestTargets/') }).Count) {
            throw 'Unexpected addon in release ZIP'
        }
    } finally { $check.Dispose() }
    Get-Item -LiteralPath $taskZip | Select-Object FullName, Length
}
