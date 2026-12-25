# Vergleichsmessungen für E00

[Zur Bestandsaufnahme](README.md) · [Testaufbau](../../../tests/test_zone_performance.py)

## Welche Arbeit fällt bei einem Zonenwechsel an?

Für jedes Szenario startet eine frische Lua-5.1-Instanz mit den zwei Quests des vorhandenen Tests. Nach dem Login werden die Zähler zurückgesetzt. Beide untersuchten Stände ergaben in jeweils 100 Durchläufen die folgenden **Summen**.

| Szenario | Questlog lesen | Quest-Felder lesen | Gebietsname | Spawns lesen | RestedXP.Sync | MasterMacro.Sync | RareScanner.SyncMark |
|---|---:|---:|---:|---:|---:|---:|---:|
| Leerlauf, 100 Aufrufe von Poll | 0 | 0 | 0 | 0 | 100 | 100 | 100 |
| 100 Paare aus Unterzone und Innenraum bei gleicher Karte | 0 | 0 | 0 | 0 | 100 | 100 | 100 |
| 100 Wechsel zwischen Forest und Desert mit NEW_AREA | 100 | 1.000 | 200 | 0 | 100 | 100 | 100 |
| 100 simulierte Kampfeintritte mit Zonenmeldung, ohne Kampfende | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

`Quest-Felder lesen` zählt einzelne Aufrufe von `LibQuestieDB.Quest.Get`. Die bereits gespeicherten Spawnpunkte reichen bei diesem Gebietswechsel aus. Der Unterzonenpfad in `app:Refresh` führt bei gleicher Ansicht weiterhin über `app:Poll` zur Synchronisierung. Ein Aufruf von `SyncMark` belegt weder einen RareScanner-Datenbankzugriff noch ein aktives RareScanner-Addon. Ebenso entspricht `MasterMacro.Sync` keinem nachgewiesenen Makroschreibvorgang.

Der Test misst Arbeitsmenge im Mock. Er liefert keine CPU-Zeiten, Frame-Verzögerungen oder Aussagen über den Speicherverbrauch im Spiel. Für den Vergleich im Client zusätzlich mit aktiven Guides, RareScanner, vollem Questlog, geöffnetem Picker und vor und nach einem Kampf messen. Bei gleichem Szenario müssen Zielreihenfolge und Antwort auf den ersten Klick erhalten bleiben.

<details>
<summary>Zähler mit den vorhandenen Test-Fixtures reproduzieren (Bash im Repository)</summary>

```bash
PYTHONPATH="$PWD:$PWD/tests" python - <<'PY'
from test_zone_performance import ZonePerformanceTests
scenarios = [
    ('idle', 'NS.app:Poll()'),
    ('subzone', 'event("ZONE_CHANGED");event("ZONE_CHANGED_INDOORS");flush()'),
    ('zone', 'zone=zone=="Desert" and "Forest" or "Desert";event("ZONE_CHANGED_NEW_AREA");flush()'),
    ('combat', 'combat=true;event("PLAYER_REGEN_DISABLED");event("ZONE_CHANGED");flush()'),
]
for name,steps in scenarios:
    case=ZonePerformanceTests()
    case.setUp()
    print(name,case.lua.execute('''
    boot()
    clearCounts()
    local sync,macro,rare=0,0,0
    local actions=NS.TargetActions or NS.RestedXP
    local oldSync=actions.Sync
    actions.Sync=function(...)sync=sync+1;return oldSync(...)end
    local oldMacro=NS.MasterMacro.Sync
    NS.MasterMacro.Sync=function(...)macro=macro+1;return oldMacro(...)end
    local oldRare=NS.RareScanner.SyncMark
    NS.RareScanner.SyncMark=function(...)rare=rare+1;return oldRare(...)end
    for i=1,100 do ''' + steps + ''' end
    local total=0
    for _,v in pairs(lookup) do total=total+v end
    return readLog,total,areas,reads,sync,macro,rare
    '''))
PY
```

</details>

## Automatische Tests wiederholen

Beide Stände getrennt über ihren Commit auschecken oder mit `git archive` entpacken. Verwendet wurden Python 3.12.14, pytest 9.2.0, Lupa 2.8 mit `lupa.lua51`, cbor2 6.1.5, PowerShell 7.4.13 und Node 24.19.0.

1. Die vier [QuestieDB-Archive v1.0.9](https://github.com/Questie/QuestieDB/releases/tag/v1.0.9) für Vanilla, TBC, Mists und Forever als `QuestieDB-<Flavor>.zip` im Unterordner `quest-targets-questiedb-v1.0.9` von `tempfile.gettempdir()` ablegen. Die erwarteten Hashes stehen in [test_quest_targets_packages.py](../../../tests/test_quest_targets_packages.py).
2. `QUESTON_FOREVER_DIR` auf das Verzeichnis mit `RowSlots.lua` aus Queston Forever 0.9.11 setzen. SHA-256 der Datei ist `0a4b5461f7c1c1025d9f9a724e791ea62fd5c1af045ea52f1cd65f9f21d5f8ca`.
3. `python -m pytest -q -rs tests` ausführen. Übersprungene Tests getrennt ausweisen. Die Zeiten der Testsuite sind keine Performance-Messwerte für das Addon.

### Separater Provider-Test auf d3046ff

Die Testsuite nutzt aus historischen Gründen Fixtures von 1.0.9. [client-versions.json](../../../tools/client-versions.json) nennt **1.1.16**. Der vorhandene Test `PackageTests.test_all_official_providers_satisfy_quest_targets_and_questie_contracts` lief zusätzlich mit diesen vier SHA-256-geprüften [Originalpaketen](https://github.com/Questie/QuestieDB/releases/tag/v1.1.16) erfolgreich. Nur `CACHE` und `HASHES` wurden im Testprozess auf diese Version umgestellt. Die 1.0.9-Fixtures blieben unverändert.

| Datei | SHA-256 |
|---|---|
| QuestieDB-1.1.16-Vanilla.zip | `bf662edb506e22fbf5910a8476cadd7f976ede0269a80add52ad48f2710d71f2` |
| QuestieDB-1.1.16-TBC.zip | `3f72f2419177a4cc0a50b84e1415fa7fb65d1e73bf0607dfac0a2d5b3446858e` |
| QuestieDB-1.1.16-Mists.zip | `e2785d2b3600b990e2ca727c0cf07127a6316e867badd6925fd54512811dae90` |
| QuestieDB-1.1.16-Forever.zip | `5fb4d92bb1d91a44e9946adcf6d2025582769d33146f4de4086bc76ff2159bd0` |

## WoWHated MCP in dieser Cloud-Sitzung

`hated-wow-mcp` 0.6.1 war über stdio erreichbar. Der Server meldete 20 Tools. `wow_data_status` und `wow_api_stats` liefen vor der Analyse. Für jeden Flavor wurden API-Suche, UI-Quelltextsuche, Atlas-Suche und Lua-Lint separat aufgerufen. Die UI-Spalte bezeichnet den Commit des lokalen Gethe-Quellindexes. Die Buildnummer der letzten Spalte vor den Warnungen gehört allein zum Atlas.

| Flavor | Client laut Repository | Interface | UI-Index | Atlas-Build | Lua-Warnungen Release → main |
|---|---|---:|---|---|---:|
| mainline | 12.1.7.71586 | 120107 | `80b603e1` | 12.1.7.71263 | 739 → 743 |
| forever | 1.60.1.71619 | 16001 | `733304dd` | 1.60.1.70938 | 666 → 670 |
| mists | 5.5.4.71317 | 50504 | `ed79d945` | 5.5.4.68077 | 736 → 740 |
| tbc | 2.5.6.71321 | 20506 | `2e340829` | 2.5.6.68575 | 736 → 740 |
| vanilla | 1.15.9.71313 | 11509 | `7ad9be45` | 1.15.9.69109 | 736 → 740 |

- 44 bzw. 45 eigene Lua-Dateien aus der TOC, je fünf Flavors, ergeben 445 Lint-Aufrufe ohne gemeldete Fehler. Die Warnungen überlappen zwischen Flavors. Gegenüber dem Release kommen pro Flavor vier Hinweise zu geschützten Frame-Aktionen in `TargetPicker.lua` und `PickerLaunchers.lua` hinzu. Im Spiel Umschalt-Klick, Aktionsleistenwechsel, Zeilenwiederverwendung und Kampfgrenzen prüfen.
- `wow_xml_validate` meldete für beide XML-Dateien je Stand keine Probleme. `wow_toc_validate` meldete für beide TOCs jeweils zwei Hinweise zu Retail-Interface 120107 und dem separat geführten `Bindings.xml`. Der Validator kennt nur 120100. Das reale Laden der Tasten ist im Client zu bestätigen.
- Die Atlasdaten sind älter als alle fünf Client-Pins. TBC teilt den Classic-API-Index. Für Forever fehlt die globale Funktionsliste. Die Suche nach `GetMacroInfo` ergab dort keinen exakten Treffer, der Aufruf ist im indizierten `Blizzard_MacroUI.lua` zu sehen. Für Änderungen an diesen Stellen sind buildgenaue Exporte und Clientprüfungen offen. Ein Vorabcheck in weiteren Entwicklungsumgebungen steht den jeweiligen Sitzungen zu.
