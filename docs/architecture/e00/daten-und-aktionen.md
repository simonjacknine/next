# Daten, Bindings und Makros vor der Aufteilung

[Zur Bestandsaufnahme](README.md) · [Quellstand d3046ff](https://github.com/simonjacknine/next/tree/d3046ffe5933547b612a005aaaa570e6c42afecd/QuestTargets)

## Speicherorte

| Speicher | Geltung | Vor der Migration zu prüfen |
|---|---|---|
| `QuestTargetsDB` | Charakter | Persönliche Ziele, Fokus, gelernte Ziele, historische Makrozuordnungen und Tasten. Bestehende unbekannte Daten erhalten. |
| `QuestTargetsSettingsDB.preferences` | Account | [Preferences.Load](../../../QuestTargets/Preferences.lua) erstellt für neue Installationen gemeinsame Einstellungen. Für vorhandene Charaktere ohne Accountprofil bleibt `settingsDraft` die aktive Sicht, bis der Spieler das Teilen bestätigt. `settingsMigrationDeferred` merkt sich den Aufschub. |
| `QuestTargetsNewsDB` | Account | `seenVersion`, `showAutomatic`, `settingsSeen` und `onboarding` bleiben unabhängig von der Installation eines Plugins. |

`app.db` ist ein leerer Proxy. `pairs(app.db)` liefert die gespeicherten Werte nicht. `Preferences.Snapshot()` liefert eine flache Sicht. Verschachtelte Tabellen gehören weiterhin ihrem ursprünglichen Speicher. Beim Test für einen Charakter mit deaktivierter Integration muss auch nach zweimaliger Migration, Deaktivierung und Neuinstallation `false` von einem fehlenden Wert unterscheidbar bleiben.

### Schema in Preferences.lua

Die 58 Schlüssel des Releases sind auf `main` weiter vorhanden. Die drei zusätzlichen Schlüssel sind `pickerOpenDown`, `pickerOpenLeft` und `pickerOpenRight`. Rechts hat Vorrang, falls links und rechts zugleich gesetzt sind. Die Defaults beschreiben das Schema vor Auswertung durch die jeweilige Funktion.

| Default oder Validierung | Schlüssel |
|---|---|
| Wahr | `hidden`, `groupQuestZones`, `masterBackground`, `masterBorder`, `masterDividers`, `rareScannerZone`, `showTooltips`, `showPickerArrow`, `showPickerMacroArrow`, `pickerCloseOutside`, `muteDeadTargetSound`, `autoMark`, `myTargetsIntegration` |
| Falsch | `transparencyMode`, `watchedOnly`, `masterHidden`, `questHighContrast`, `masterLocked`, `minimapHidden`, `autoPing`, `pickerOpenDown`, `pickerOpenLeft`, `pickerOpenRight` |
| Guide, ohne expliziten Boolean | `openXPIntegration`, `wowProIntegration`, `adventureGuideIntegration`, `followTheArrowIntegration`, `guidelimeIntegration`, `polestarIntegration`, `restedXPIntegration` |
| Tracker, ohne expliziten Boolean | `daylightUITrackerButtons`, `questonTrackerButtons`, `ellesmereTrackerButtons`, `flareUITrackerButtons`, `oneMoreQuestTrackerButtons`, `questieTrackerButtons`, `trackerNearbyOnly` |
| Module und Anzeige, ohne expliziten Boolean | `hotkeysOnly`, `itemTreeButton`, `itemTreeIntegration`, `masterAllModules`, `myTargetsButton`, `myTargetsCollapsed`, `rareScannerButton`, `rareScannerIntegration` |
| Werte und Tabellen | `questContrastIntensity`, `masterSpacing`, `ellesmereTrackerOffset`, `questieTrackerOffset`, `menuWidth`, `menuHeight`, `menuScale`, `masterModernScale`, `masterDividerStyle`, `markerIcon`, `language`, `masterOrientation`, `position`, `masterPosition`, `targetFeedback`, `minimap` |

- `targetFeedback` unterscheidet `master`, `restedXP`, `itemTree`, `rare`, `focus`, `questList`, `myTargets`, `questie` und `ellesmere`. `minimap` umfasst `minimapPos`, `hide`, `lock` und `showInCompartment`.
- Die Altwerte `masterScaleBaseline`, `targetButtonVisibilityMigrated`, `restedXPButton` und `minimapAngle` beeinflussen die Normalisierung. Ein aktivierter Ping schaltet `autoMark` aus.
- Charakterbezogen bleiben u. a. `autoTargets` mit Sprache und Einträgen, `myTargets`, `itemTreeTargets`, `rareScannerMarks`, `collapsedQuestZones`, `focusQuestID`, `focusBindingsNative`, `focusHotkeyKey`, `focusHotkeyKey2` und `taintDiagnostics`. RareScanner und SilverDragon teilen sich den Rare-Pfad. Eine gemeinsame Präferenz darf beim Aufteilen nicht versehentlich beide Quellen einschalten.
- [Main.lua](../../../QuestTargets/Main.lua) räumt bereits beim Laden `masterMacroSetupPending`, `actionBarMode`, `minimapStyle`, `masterAppearance`, `masterTexture`, `masterText`, `masterScaleX`, `masterScaleY`, `focusMarkEnabled` und `focusHotkeyEnabled` auf. Das sind keine neuen Migrationsschlüssel.

## Acht Bindings

[Bindings.xml](../../../QuestTargets/Bindings.xml) definiert die stabilen Befehle. [UI.lua](../../../QuestTargets/UI.lua) ordnet jeder Aktion zwei Gamepad-Felder zu. [Gamepad.lua](../../../QuestTargets/Gamepad.lua) berücksichtigt zusätzlich `padMacro` mit `key` und `slot` für den Makro-Alias. Tastaturzuweisungen im WoW-Bindingsystem getrennt prüfen.

| Befehl | Primär | Sekundär |
|---|---|---|
| `CLICK QuestTargetsMaster:LeftButton` | `padMaster` | `padMaster2` |
| `CLICK QuestTargetsFocused:LeftButton` | `padFocus` | `padFocus2` |
| `CLICK QuestTargetsItemTree:LeftButton` | `padItemTree` | `padItemTree2` |
| `CLICK QuestTargetsRareScannerMark:LeftButton` | `padRareScanner` | `padRareScanner2` |
| `CLICK QuestTargetsRestedXPTarget:LeftButton` | `padRestedXP` | `padRestedXP2` |
| `CLICK QuestTargetsOpenPicker:LeftButton` | `padPicker` | `padPicker2` |
| `QUESTTARGETS_TOGGLE_TRACKER` | `padTracker` | `padTracker2` |
| `QUESTTARGETS_ADD_CURRENT_TARGET` | `padAddCurrent` | `padAddCurrent2` |

## Vier verwaltete Charaktermakros

| Name | Gespeicherter Besitznachweis | Rückmeldung über `/nxt` | Heute beteiligt |
|---|---|---|---|
| `Next!` | `masterMacroBody` | `c` | MasterMacro.lua, Master.lua, RestedXP.lua |
| `Next! Rares` | `rareMacroBody` | `r` | RareScanner.lua |
| `ItemTree Mobs` | `itemTreeMacroBody` | `i` | ItemTree.lua |
| `My Targets` | `myTargetsMacroBody` | `p` | MyTargets.lua |

[Main.lua](../../../QuestTargets/Main.lua) verarbeitet `/qt`, `/questtargets` und intern `/nxt prepare` bzw. den Buchstaben mit der Makrogeneration. [MasterMacro.lua](../../../QuestTargets/MasterMacro.lua) hält `masterMacroEnabled` und `masterMacroIconUpdated` separat. Die drei Startbedingungen sind `PLAYER_LOGIN`, `VARIABLES_LOADED` und `PLAYER_ENTERING_WORLD`. `UPDATE_MACROS` signalisiert Änderungen.

Für E01 festhalten, ob ein Klick dieselbe Aktion, Rückmeldung und denselben Makrotext erzeugt. Besonders wichtig sind ausgeschaltete Quellen, belegte Slots, gleichnamige fremde Makros, verzögerte Indizierung, geöffneter Makroeditor und Kampf. Das Abmelden einer Quelle darf die Zuordnung auf der Aktionsleiste nicht löschen.
