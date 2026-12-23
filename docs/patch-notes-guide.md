# Patchnotes für Next

Prüfe bei jeder Änderung, was WoW-Spieler davon sehen, anders bedienen oder
beim Update beachten müssen. Ergänze oder überarbeite den Eintrag der Zielversion
im selben Änderungssatz. Reine interne Änderungen brauchen keinen Spielereintrag,
solange sich Bedienung, Verhalten, Voraussetzungen und Leistung für Spieler
nicht merklich ändern.

Trage neue und geänderte Optionen in `QuestTargets/SettingsNews.lua` unter ihrer
Zielversion ein. Verwende die Einstellungsschlüssel aus `QuestTargets/UI.lua`,
damit Spieler an den betroffenen Zeilen das leuchtende NEW sehen.

## Was in einen Eintrag gehört

- **Beginne mit der Hauptänderung.** Nenne den Namen der Funktion oder des
  betroffenen Bedienelements zuerst. Beispiel: **RareScanner Button**.
- **Kennzeichne neue Funktionen und Integrationen.** Beginne den ersten
  dazugehörigen Listenpunkt mit **Neu – Funktionsname.** Verwende **New** in
  der englischen Fassung und übersetze die Kennzeichnung in den anderen Sprachen.
- **Beschreibe die Wirkung.** Sag, was ein Spieler jetzt tun kann oder was sich
  nach dem Update anders verhält. Bei einer Korrektur nenne den Auslöser und
  das korrigierte Verhalten. Beispiel: „Die **Patchnotes** bleiben nach dem
  automatischen Öffnen sichtbar, bis du das Fenster schließt.“
- **Gib den nötigen Weg an.** Nenne den echten Menüpfad, Buttonnamen oder
  Befehl sowie Linksklick, Rechtsklick oder Tastenkombination, wenn sie für die
  Bedienung wichtig sind. Übernimm die Schreibweise aus dem Spiel.
- **Nenne Voraussetzungen und Grenzen dort, wo sie die Bedienung ändern.**
  Dazu gehören Client, benötigtes Addon, Standardzustand einer neuen Option,
  Verhalten ohne Daten und Einschränkungen im Kampf. Schreibe konkrete Folgen
  statt pauschaler Versprechen über Reichweite oder Kompatibilität.
- **Erkläre erforderliche Schritte beim Update.** Wenn Spieler eine Abhängigkeit
  separat installieren, eine Option einschalten oder eine Belegung anpassen
  müssen, muss das im Eintrag stehen. Beschreibe bei einer entfernten Funktion
  die Auswirkung und gegebenenfalls den Ersatz.
- **Halte die Liste kurz.** Ein Eintrag deckt eine Spielerwirkung ab und hat
  normalerweise ein oder zwei Sätze. Fasse zusammengehörige Änderungen zusammen.
  Ersetze überholte Einträge derselben Vorschau durch den aktuellen Zustand.
  Bereits veröffentlichte Versionen behalten ihre damaligen Angaben.

Lua-Funktionen, Commit-Hashes, Testzahlen und Ursachenanalysen gehören in
Entwicklernotizen. Berichte nur von bestätigten Auswirkungen. Automatisierte
Tests allein belegen kein Verhalten im laufenden WoW-Client.

## Nach Funktionen gruppieren

Verwende pro Version eine Überschrift pro betroffenem Funktionsbereich, zum
Beispiel **RareScanner**, **Zielleiste** oder **Patchnotes-Fenster**. Beginne mit
der wichtigsten Funktion der Version. Sammle alle Änderungen zu diesem Bereich
direkt unter seiner Überschrift. Dazu gehören auch Einstellungen, Tastenkürzel
und Korrekturen für dieselbe Funktion.

- Ordne einen Eintrag nach der betroffenen Funktion ein. Der RareScanner-Hotkey
  steht bei **RareScanner**, der Abstand zwischen den Leistenbuttons bei
  **Zielleiste**.
- Beschreibe neue Funktionen, Verbesserungen und Fehlerkorrekturen im selben
  Themenabschnitt. Benenne den sichtbaren Effekt im Listenpunkt.
- Führe jeden Punkt einmal auf. Bei Überschneidungen wähle den Bereich, in dem
  Spieler die Änderung am ehesten suchen.
- Behalte die Reihenfolge der Themen und die Zuordnung der Punkte in allen
  Sprachen bei. Bereits veröffentlichte Einträge behalten ihre Struktur.

## Format und Ablage

| Ort | Inhalt |
| --- | --- |
| [`CHANGELOG.md`](../CHANGELOG.md) | Deutsche Spielerchronik und Ausgangsfassung für das Fenster im Spiel. |
| [`docs/changelog/`](changelog) | Übersetzungen für Englisch (`enUS`), Spanisch (`esES`), Französisch (`frFR`), Türkisch (`trTR`) und vereinfachtes Chinesisch (`zhCN`). Ab 1.9.4 auch brasilianisches Portugiesisch (`ptBR`), Italienisch (`itIT`), Koreanisch (`koKR`), Japanisch (`jaJP`), traditionelles Chinesisch (`zhTW`), Russisch (`ruRU`) und lateinamerikanisches Spanisch (`esMX`). Ältere Einträge zeigt das Add-on für `esMX` auf Spanisch (`esES`) und für die übrigen neuen Sprachen auf Englisch. |
| `docs/curseforge/<version>.md` | Englische Spielerhinweise für die jeweilige Veröffentlichung. Inhalt und Einschränkungen mit der englischen Ingame-Fassung abgleichen. |
| `docs/releases/<version>.md` | Technischer Hintergrund und Verifikation der jeweiligen Veröffentlichung. |

Im Changelog steht die neueste Version oben. Das Format bleibt mit dem
Ingame-Generator kompatibel. Nutze `## x.y.z – Vorschau` für die laufende
Vorschau und `## x.y.z – TT.MM.JJJJ` für Veröffentlichungen. Eine Themenüberschrift
steht als `### Funktionsbereich` direkt unter der Version.
Jeder Listenpunkt beginnt mit `- ` und steht im Quelltext auf einer Zeile.
Ergänze in der deutschen Fassung den [Gazette-Typ](#addon-gazette) am Zeilenende.
Nutze `**Fettdruck**` sparsam für die Hauptfunktion, konkrete UI-Namen und
wichtige Menüpfade. Im Spiel erscheint diese Hervorhebung goldfarben.
Der Text soll auch ohne Farbe klar sein. Im Versionsblock funktionieren
Rubriken, einfache Listen, Fettdruck und ein eigener Absatz nach der Liste einer Rubrik funktionieren.
Setze einen Dank in diesen Absatz und trenne ihn mit einer Leerzeile von der Liste. Weitere Markdown-Formatierung wird
im Spiel nicht aufbereitet.

Pflege alle Sprachfassungen im selben Änderungssatz. Versionen, Reihenfolge,
Rubriken und Anzahl der Punkte pro Rubrik müssen übereinstimmen. Übersetze
Überschriften und Text für die jeweilige Sprache. Behalte Addon-Namen und
Slash-Befehle bei und verwende die tatsächlich angezeigten Namen aus
`QuestTargets/Locale.lua`. Übertrage auch Hinweise zu Voraussetzungen und
Grenzen. Der Generator prüft die Struktur. Ob die Aussagen übereinstimmen,
prüfst du beim Schreiben.

```markdown
## 2.0.0 – Vorschau

### RareScanner
- **Weltkarte:** Markiere einen Rare per Linksklick und suche ihn über den violetten **RareScanner Button**. <!-- gazette:added -->
- Unter **Tastenkürzel → RareScanner-Rares anvisieren** kannst du zwei Tasten für die Suche belegen. <!-- gazette:changed -->

### Zielleiste
- Unter **Buttons → Zielleiste** kannst du **Bronzerahmen anzeigen** und **Trennlinien anzeigen** getrennt einschalten. <!-- gazette:added -->

### Patchnotes-Fenster
- Das Fenster bleibt nach dem automatischen Öffnen sichtbar, bis du es schließt. <!-- gazette:fixed -->
```

## Vor dem Abschluss einer Änderung

1. Prüfe den Eintrag gegen das tatsächliche Verhalten. Sind Nutzen, Bedienung
   und gegebenenfalls Client, Abhängigkeit oder Update-Schritt klar?
2. Stelle den wichtigsten Funktionsbereich an den Anfang. Prüfe, ob alle
   zusammengehörigen Punkte unter derselben Überschrift stehen. Entferne
   doppelte Punkte und überholte Zwischenstände derselben Version.
3. Gleiche alle Sprachfassungen ab und führe danach den Generator aus. Die erzeugte
   Datei `QuestTargets/PatchNotesData.lua` gehört zur selben Änderung.

   ```powershell
   ./tools/update_patch_notes.ps1
   ./tools/update_patch_notes.ps1 -Check -Version 2.0.0
   ```

   Setze bei `-Version` die jeweilige Zielversion ein. Der Paketbau prüft
   automatisch, ob diese Version vorhanden und die erzeugte Datei aktuell ist.
4. Gleiche vor dem Taggen die englischen CurseForge-Notizen mit der
   englischen Ingame-Fassung ab. Prüfe besonders Bezeichnungen, unterstützte
   Clients und nötige Installationsschritte.

## Addon Gazette

Pflege den Typ jedes Listenpunkts einmal in der deutschen `CHANGELOG.md`.
Hänge dazu einen HTML-Kommentar wie `<!-- gazette:fixed -->` an den Text.
Verschiebe den Kommentar zusammen mit dem Punkt. Lass die Kommentare in den
Übersetzungen und in den CurseForge-Notizen weg.

`./tools/update_patch_notes.ps1` entfernt die Kommentare aus dem Spieltext
und speichert die Typen pro Abschnitt in `NS.GazetteReleases` in
`QuestTargets/PatchNotesData.lua`. Alle 13 Sprachen verwenden dieselbe
Reihenfolge, auch wenn ein Abschnitt mehrere Typen enthält.
`QuestTargets/GazetteProvider.lua` bleibt bei neuen Patchnotes unverändert.

| Änderung | Gazette API 1.1 ab Addon Gazette 1.1.1 | Ältere API 1 |
| --- | --- | --- |
| Neue Funktion | `added` | `new` |
| Geändertes Verhalten | `changed` | `improved` |
| Auslaufende Funktion | `deprecated` | `important` |
| Entfernte Funktion | `removed` | `important` |
| Fehlerkorrektur | `fixed` | `fixed` |
| Sicherheitskorrektur | `security` | `important` |
| Wichtiger Hinweis | `important` | `important` |

Wenn Next! zuerst lädt, bleibt der Eintrag in `AddonGazettePendingV1` für
beide API-Versionen lesbar. Beim Abruf erkennt Next! die unterstützten Typen.
Das Datum aus der deutschen Überschrift wird für Gazette einmalig beim
Generieren in `JJJJ-MM-TT` umgewandelt. Nur die Vorschau darf ohne Datum
bleiben. Die Prüfung für einen Release-Tag verlangt ein gültiges Datum.
Das Patchnotes-Fenster von Next! behält die lokalisierten Datumsangaben.

Der Generator lehnt unbekannte, doppelte und unvollständige Markierungen
sowie Markierungen in Übersetzungen ab. Bei einer Version ganz ohne Typen
(wie bis einschließlich 1.9.6) oder mit einem Schlussabsatz erhält Gazette
die vollständige Markdown-Fassung.
Bereits veröffentlichte Versionen behalten ihre IDs und Texte. Prüfe nach dem
Versionswechsel mit `/gazette check QuestTargets` den Import und teste in der
Suche einen Begriff zusammen mit dem passenden Änderungsfilter.

### Ein Release zurückziehen

Veröffentliche zuerst die Korrektur unter einer höheren Versionsnummer oder
bereite sie im selben Änderungssatz vor. Hänge nur in `CHANGELOG.md` an die
Überschrift der betroffenen älteren Version ` [YANKED]` an, etwa
`## x.y.z – TT.MM.JJJJ [YANKED]`. Behalte Versionsnummer, Datum, Texte und
die Markierung dauerhaft bei. Führe `./tools/update_patch_notes.ps1` erneut aus.

Ab API 1.1 erhalten alle Sprachen den Status `yanked`. Die Liste `yankedIds`
erreicht auch bereits importierte Archive. Gazette behält den Eintrag und
markiert ihn als gelesen. Ältere Gazette-Versionen zeigen den bisherigen
Eintrag weiter an. Maximal 256 ältere Versionen können zurückgezogen werden.

### GitHub Actions

Der Workflow [Build Next! with Addon Gazette](../.github/workflows/release-assets.yml)
prüft bei relevanten Branch-Änderungen und Pull Requests den neuesten Eintrag
einschließlich der Vorschau. Über **Actions → Build Next! with Addon Gazette →
Run workflow** kannst du dieselbe Prüfung manuell starten. Die Versionsnummer
der Vorschau gilt nur im Arbeitsverzeichnis des Runners.

Die Generierung und die ZIP-Prüfung verwenden denselben festgelegten Commit
der Gazette Action. Prüfe bei einem Update die Änderungen der Action und
aktualisiere die vollständige Commit-SHA in beiden `uses`-Zeilen zusammen.

1. `tools/gazette_ci.py` liest die 13 Sprachfassungen aus Next! und bereitet
   die Texte für [Gazettes Generator](https://github.com/simonjacknine/addongazette/blob/c6fca7b2d9282a7b19005301d7ef22e6469070e7/docs/GENERATION.md)
   auf. Die ursprünglichen Markdown-Einträge stammen aus dem festgelegten
   Release v1.9.6. Bei älteren Übersetzungen wird die tatsächliche Sprache
   des Eintrags übernommen.
2. Gazette erzeugt im temporären Verzeichnis eine eigenständige Referenz und
   prüft beide Ladereihenfolgen. Der Vergleich mit Next! umfasst IDs, Versionen,
   Sprachen, Texte, Änderungstypen, ISO-Daten und Rückzüge. Er prüft auch
   die Sprachzuordnungen `enGB → enUS` und `ptPT → ptBR`. Die numerischen IDs
   ergeben sich aus der Version. Die lokale Historie wird pro Lauf aus v1.9.6 und den aktuellen
   Sprachdateien aufgebaut. Für spätere Releases gibt es keinen separaten
   persistenten Stand früherer Texte.
3. Die ZIP-Prüfung vergleicht `QuestTargets.toc` und `GazetteProvider.lua`
   bytegenau mit den Dateien des Addons. Das Spielpaket verwendet weiter
   den Next!-Anbieter, damit ein Sprachwechsel in den Optionen sofort greift.
4. Nur ein Release-Tag startet nach erfolgreicher Prüfung den Upload in den
   vorhandenen GitHub-Entwurf. Revisionen und Hotfixes behalten den vollständigen
   Paketnamen und die Gazette-ID der Basisversion.

## Grundlagen

- [Keep a Changelog](https://keepachangelog.com/en/2.0.0/) für eine nach Version
  geordnete Auswahl relevanter Änderungen. Next verwendet das eigene
  deutsche Format, das der Ingame-Generator liest.
- [Blizzards WoW-Patchnotes für 12.1.5](https://worldofwarcraft.blizzard.com/en-us/news/24304162/)
  als Beispiel für konkrete Bedienhinweise und nachvollziehbare Fehlerkorrekturen.
- [Google Developer Documentation Style Guide](https://developers.google.com/style/highlights)
  für aktive Sprache, klare Listen und Hervorhebung von UI-Elementen.
