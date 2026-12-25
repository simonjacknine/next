# E00 · Ausgangsstand für NEXT! 2.0

**23. Dezember 2026** · [Dach-Ticket #156](https://github.com/simonjacknine/next/issues/156) · [Masterkonzept](../NEXT-2.0-Masterkonzept.md)

Vor der Entkopplung sind zwei Vergleichsstände nötig. Der veröffentlichte Tag sichert das Verhalten bei einem Upgrade. Der aktuelle Entwicklungsstand umfasst zusätzlich die Vorschau für 1.9.19, unter anderem die Questie-Größenänderung, die Picker-Ausrichtung, freundliche persönliche Ziele und die Shortest-Path-Probe. Beide TOCs melden 1.9.18. Die Versionsnummer allein reicht daher zum Vergleich nicht aus.

| Referenz | Release | Entwicklungsstand |
|---|---|---|
| Commit | [264e147](https://github.com/simonjacknine/next/tree/264e147bd6529fba12c9b8d634d76ed1beb83cfe) | [d3046ff](https://github.com/simonjacknine/next/tree/d3046ffe5933547b612a005aaaa570e6c42afecd) |
| TOC-Dateieinträge | 49 | 50 |
| Optionale Abhängigkeiten | 20 | 21 |
| Schema in Preferences.lua | 58 Schlüssel | 61 Schlüssel |
| Tests | 629 bestanden | 653 bestanden |
| Untertests | 3.292 bestanden | 3.393 bestanden |
| Fehlschläge / übersprungen | 0 / 0 | 0 / 0 |

- [Produktverzeichnis mit Commit-Links](produkte.md) – Core, Connect, 18 geplante Plugins und die heutigen Host-Zugriffe.
- [Daten und Aktionen](daten-und-aktionen.md) – Einstellungen, Charakterdaten, acht Bindings, Gamepad-Zuordnungen und vier verwaltete Makros.
- [Messungen und Wiederholung](messungen.md) – Testumgebung, Provider- und Clientstände, Warnungen und Zähler für Zonenwechsel.

## Release wiederherstellen und prüfen

Die beiden Originaldateien aus dem [Release v1.9.18](https://github.com/simonjacknine/next/releases/tag/v1.9.18) wurden heruntergeladen und gegen die veröffentlichten Digests geprüft. Die ZIP-Prüfung ergab 72 Dateien ausschließlich unter `QuestTargets/`, fehlerfreie CRCs und bytegleiche Inhalte zum Tag. `README.md` und `QUESTIEDB-NOTICE.md` aus dem Addon-Quellordner fehlen wie vorgesehen im Paket. Es wurde kein Ersatzpaket gebaut.

| Original | SHA-256 |
|---|---|
| [Next-1.9.18.zip](https://github.com/simonjacknine/next/releases/download/v1.9.18/Next-1.9.18.zip) | `8f73e86f4f12a74f1a1e40c6f8ce6234d5e7bda44519cf13113923a37b4be95a` |
| [SHA256SUMS.txt](https://github.com/simonjacknine/next/releases/download/v1.9.18/SHA256SUMS.txt) | `a92f9ee92c1b18af7853c779a564b32375a17d577800f3a5d490cd28653959af` |

Für eine Wiederholung beide Dateien in ein leeres Verzeichnis laden, den Hash der Prüfsummendatei mit der Tabelle vergleichen und dort `sha256sum -c SHA256SUMS.txt` ausführen. Für einen Rückrolltest vor dem Update die SavedVariables separat sichern. Der GitHub-Download belegt keinen CurseForge-Installationslauf.

## Laufzeit und UI

[QuestTargets.toc](../../../QuestTargets/QuestTargets.toc) legt die Ladereihenfolge fest. Die Tabelle gruppiert die Dateien nach den heute gemeinsam ausgeführten Aufgaben. Der Host-Katalog beschreibt die einzelnen Fremd-APIs und ihre Hooks.

| Dateien | Einstieg und Verhalten, das bei der Trennung erhalten bleiben muss |
|---|---|
| `Main.lua` | Lädt Einstellungen bei `ADDON_LOADED`. `PLAYER_LOGIN` startet das Tutorial und einen Sekunden-Ticker. `Schedule` bündelt Aktualisierungen für 0,15 Sekunden. Questlog, Watchlist, Annahme, Abbruch, Abgabe, Fortschritt, Supertracking, Nameplates, Zielwechsel, Zonen und Kampf können unterschiedliche Pfade auslösen. |
| `Scanner.lua`, `Database.lua`, `Resolvers.lua`, `Proximity.lua`, `Core.lua` | Questlog und beobachtete Namen, Auflösung direkter und indirekter Beute, QuestieDB, Abgaben, Gebietsfilter und Entfernungen. `ZONE_CHANGED` und `ZONE_CHANGED_INDOORS` können die Ansicht wiederverwenden. Bei `ZONE_CHANGED_NEW_AREA`, Weltbeitritt und Providerwechsel muss die Auflösung frisch geprüft werden. |
| `RestedXP.lua`, `AdventureGuide.lua`, `OpenXP.lua`, `WoWPro.lua` | Sieben Guide-Adapter. `RestedXP.lua` mischt vier Hosts mit dem allgemeinen Ranking, der Master-Synchronisierung und dem speziellen RestedXP-Button. `Sync` abonniert auch AdventureGuide und OpenXP. |
| `MyTargets.lua`, `ItemTree.lua`, `RareScanner.lua` | Persönliche Ziele, Farmziele und zwei Rare-Quellen mit eigenen Makro- und Buttonpfaden. RareScanner beobachtet Pins, Kartenmarken und Minimap. `PLAYER_TARGET_CHANGED` bestätigt Ergebnisse, ohne einen neuen vollständigen Questscan zu benötigen. |
| `Master.lua`, `MasterMacro.lua`, `Bindings.xml` | Master, Fokus, Leistenposition, Hotkeys und Makrovorbereitung. Fokus und Master bleiben getrennt. Hover, Modifikatortasten, Kampfwechsel und die Positionsbearbeitung beeinflussen das Layout. |
| `TargetPicker.lua`, `PickerModel.lua`, `PickerDismiss.lua`, `Gamepad.lua`, `ShortestPath.lua` | Eingabegerät, Zielwechsel, Außenklick, Ein-/Ausblenden, Kampf und sichere Bindings. Die Navigation ist auf einen bewussten Umschalt-Klick begrenzt. |
| `PickerLaunchers.lua` | Native Aktionsleisten, Slot-, Seiten-, Bonus-, Fahrzeug-, Stance-, Possess- und Override-Wechsel. Makros, Skalierung, Display, Edit Mode, Addon-Laden, Weltbeitritt und Kampfende können den Launcher verändern. Sichere Wrapper beobachten Attribute und Klicks. Die Bartender4-Pfade sind separat zu prüfen. |
| `TrackerOverlay.lua` und die sechs `*Tracker.lua` | Geschützte Buttons und Zuordnung zu den aktuellen Host-Zeilen. Scrollen, Größe, Drag, Recycling, Ausblenden und erneutes Binden nach Kampf müssen Aktion, Tooltip und Sichtbarkeit zusammen ändern. |
| `UI.lua`, `Resize.lua`, `SettingsRows.xml`, `Preferences.lua` | Suche, Scrollen, Größenänderung, Transparenz, Fokus, Tastenzuordnung und Einstellungsansichten. `SettingsPanel.DisplayCategory` sowie Ein-/Ausblenden, Suchtext und Hover sind Hook-Einstiege. |
| `Tutorial.lua`, `SettingsNews.lua`, `Diagnostics.lua` | Eingabeschritte, Zeiger und zeitlich begrenzte Beobachtung der Einstellungen. Diagnose beobachtet `ADDON_ACTION_BLOCKED` und `ADDON_ACTION_FORBIDDEN`. |
| `Locale.lua`, `Locales/*.lua`, `PatchNotesData.lua`, `PatchNotes.lua`, `GazetteProvider.lua` | Lokalisierung, generierte Versionshinweise, Scrollansicht, automatische Anzeige und optionale Gazette-Anbindung. |
| `Libs/` | LibStub, CallbackHandler-1.0, LibDataBroker-1.1 und LibDBIcon-1.0 gehören zum ausgelieferten Paket. |

## Erste Trennstelle für E01

Der Master führt auch ohne installiertes RestedXP durch `NS.RestedXP`. Das Entfernen der Datei würde die native Suche unterbrechen. Drei Pfade müssen beim ersten Vergleich dieselben Ergebnisse liefern.

1. **Aktualisierung.** [Main.lua](../../../QuestTargets/Main.lua) ruft nach den Trackern, ItemTree und My Targets einmal `RareScanner.SyncMark` auf. Das Ergebnis geht an `RestedXP.Sync`. Dort entstehen der Master-Eintrag, der Makroabgleich und gegebenenfalls das separate RestedXP-Ziel.
2. **Klick und Taste.** [Master.lua](../../../QuestTargets/Master.lua) führt über `UI.PrepareMaster` und `RestedXP.MasterAction` zur erneuten Distanzmessung, Zielauswahl und Makroerzeugung. `MasterModules` liefert zusätzlich die Modulübersicht für den Tooltip.
3. **Aktionsleistenmakro.** [MasterMacro.lua](../../../QuestTargets/MasterMacro.lua) ruft bei `/nxt prepare` außerhalb des Kampfes ebenfalls `UI.PrepareMaster` auf. Im Kampf bleibt der vorbereitete Text maßgeblich.

Bei [rankedEntry](../../../QuestTargets/RestedXP.lua) sind **Quellenreihenfolge und tatsächliche Zielreihenfolge** getrennt zu vergleichen. Bei aktiven Modulen werden RestedXP, Polestar, FollowTheArrow, Guidelime, AdventureGuide, WoW-Pro, OpenXP, ItemTree und Rares berücksichtigt. Es folgen die nativen Questziele und deduplizierte persönliche Ziele. `Proximity.Order` kann anschließend umsortieren. Ohne Entfernungen zählen auch bevorzugte Guide-Ziele, bisherige Suchposition und Abgabe-NPCs. Der reine RestedXP-Button benutzt einen eigenen Pfad. Persönliche Ziele dürfen keine Quest-NPC-ID überschreiben.

## Prüfstatus

**Lokal belegt** sind das Originalpaket, die Quellstände, das Repository-Verzeichnis, die beiden Testsuiten, die Aufrufzahlen im Mock und die Erreichbarkeit von WoWHated MCP in dieser Sitzung. [PR #158](https://github.com/simonjacknine/next/pull/158) hat die frühere Indexkonfiguration im Core entfernt.

**Offen** bleiben Vergleiche im WoW-Client, reale Hostversionen und Installationen, die im Messbericht gekennzeichneten Indexlücken und die Prüfung weiterer Entwicklungsumgebungen. Für das 18. Plugin fehlt noch die bestätigte Repository-Zuordnung. Die Dokumentation gibt weder E01-Verhaltensparität noch den Wechsel auf 2.0 frei.
