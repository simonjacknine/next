# Next! 2.0 · Installation, Update und Rückwechsel

[Übersicht](e09.md) · [Kompatibilität für Spieler](../../README.md#next-20-compatibility) · [Client- und Addon-Versionen](e09-clients.md) · [CurseForge-Checkliste](e09-curseforge.md)

**Ergebnis der lokalen Probe** — Die fünf Testpakete und der reguläre Paketbau für 2.0 bestanden die Installations- und Rückwechseltests. Die Lua-Tests verwenden simulierte WoW-Clients. Die Abnahme im Spiel und mit echten Addon-Managern steht noch aus.

## Was Spieler beim Update tun müssen

1. WoW schließen. Für den Test eine Kopie von `WTF` und `Interface/AddOns` sichern.
2. Den alten Ordner `QuestTargets` vollständig ersetzen. Beim Überkopieren blieben je 13 alte Lua-Dateien aus 1.9.20, 1.9.21 und 1.9.22 zurück, bei der 1.9.23-Vorschau waren es 14. Die 2.0-TOC lädt keine davon.
3. **Next! und Next! Connect gemeinsam installieren und aktivieren.** Im manuellen Clientpaket zuerst das äußere ZIP öffnen, dann das ZIP unter `01-Basis` nach `Interface/AddOns` entpacken. Dort müssen `QuestTargets/QuestTargets.toc` und `NextConnect/NextConnect.toc` direkt erreichbar sein.
4. Für die verwendeten Fremdaddons die passenden ZIPs unter `02-Optional` einzeln entpacken. Die ursprünglichen Addons behalten. Für Questdaten auf Forever, Era, TBC und Mists die passende QuestieDB installieren.
5. Bei fehlender Abhängigkeit vor dem Login im Addon-Menü prüfen, ob Connect für diesen Charakter aktiviert ist. Bei Bedarf WoW schließen, das passende Paket installieren und neu starten. Nach dem Login die Liste mit `/qt 2.0` und die Einstellungen mit `/nextconnect` prüfen.
6. Zum Rückwechsel WoW schließen, die Testordner entfernen und beide Sicherungen wiederherstellen. Keine anderen Addon-Ordner löschen.

## Die beiden Paketvarianten

| Paket | Verhalten, wenn Connect fehlt oder deaktiviert ist |
| --- | --- |
| 2.0.0-alpha.13 mit `-ConnectAlpha` | WoW darf den Core laden. Der Core zeigt eine Starthilfe. Die Zielauswahl bleibt inaktiv. |
| Regulärer 2.0.0-Build aus einer temporären Kopie | `Dependencies: NextConnect` verhindert den Start des Core. Die Hilfe steht deshalb auch in beiden READMEs. Nur QuestieDB bleibt in `OptionalDeps`. |

Der reguläre Build verwendet die Versionsnummer aus der temporären TOC. Die 1.9.x-Quelldatei bleibt unverändert. Connect selbst hat keine Pflichtabhängigkeit vom Core. Die Plugins benötigen beide Basisordner. Die Zuordnung für Addon-Manager muss diese Reihenfolge ebenfalls abbilden.

## Ergebnisse der Testläufe

| Prüfung | Umfang und Ergebnis |
| --- | --- |
| Regressionstests | 3.408 Tests in 20 Repositories bestanden. Davon 770 im Core, 159 in Connect und 2.479 in den Plugins. Dazu kamen 3.786 Untertests im Core. |
| Downloads | Alle fünf äußeren Prüfsummen, die inneren ZIPs, Client-IDs und Paketlisten stimmen. Alle Dateien des manuellen Basispakets entsprechen den geprüften Einzelpaketen. |
| Neuinstallation | 57 simulierte Logins mit dem regulären Build. Je Client einmal nur die Basis, jede passende Integration einzeln und alle passenden Plugins zusammen. Das Basispaar blieb nach einzelnem Entfernen der Plugins unverändert. |
| Kompatibilität | 90 Fälle, davon 47 angeboten und 43 ausgeschlossen. Auch beim erzwungenen Laden aller Plugins wurde die Clientgrenze geprüft. Die 6 Retail-Einträge enthalten den vorläufigen RestedXP-Fall. |
| Dateien und Backup | 40 Varianten aus fünf Clients, zwei Paketwegen und vier Ausgangsversionen. Nach vollständigem Ordnerwechsel stimmte jede Installation mit der Neuinstallation überein. Nach dem Rückwechsel waren die Dateien des Ausgangsprofils identisch, einschließlich fremdem Addon und Testdateien unter `WTF`. |
| Gespeicherte Daten | 80 Lua-Durchläufe mit je zwei Charakteren. Vier Ausgangsversionen × fünf Clients × zwei Paketwege × mit und ohne Datenanbieter. Eigene Ziele, persönliche Makros, Zielmakro, Tasten, gemeinsame Einstellungen und Lesestatus blieben beim Wechsel auf 2.0 und zurück erhalten. |
| Direkte Updates | 60 zusätzliche Durchläufe ohne gelesene Vorankündigung aus 1.9.20, 1.9.21 und 1.9.22. Die 1.9.23-Vorschau prüft den Weg mit Vorankündigung. Der Datenbankhinweis hat auf Forever Vorrang. |
| Falsche Installation | Abhängigkeiten aus den tatsächlichen TOCs ausgewertet. Fehlender oder deaktivierter Core, deaktiviertes Plugin und fehlendes Connect wurden getrennt geprüft. Das ist eine Simulation der Laderegeln. |
| Build und Gazette | Der normale Build entfernte bislang die ausgelagerten Adapter nur im Alpha-Modus. Der korrigierte Build entfernt sie auch für 2.0. Gazette 1.5.2 vergleicht die vor dem Packen erzeugte TOC und den Original-Provider bytegenau mit dem Archiv. Vorschau, Tag und Revision `-r2` wurden lokal geprüft, ebenso 13 Sprachen sowie enGB und ptPT. |
| Fehlerhafte ZIPs | Die Freigabeprüfung verwirft weiche Connect-Abhängigkeit, fehlendes Startskript, fremde Lua-Datei, alten Adapter, fehlerhafte Startreihenfolge und zusätzliche Host-Abhängigkeit. |
| WoWHated | 493 Lua-Prüfungen, 20 TOCs und zwei XML-Dateien. Keine Fehler, 3.243 bestehende Warnungen wie bei alpha.13. Die [Grenzen der API-Daten](e09-clients.md#prüfumfang) gelten weiter. |

Die Ergebniszahlen der einzelnen Testarten beschreiben unterschiedliche Prüfungen und werden nicht zusammengerechnet.

Die drei veröffentlichten 1.9.x-ZIPs wurden mit ihren Release-Prüfsummen abgeglichen. Die lokale 1.9.23-Vorschau ist kein veröffentlichtes Release. Bei gleicher Quelldatei unterscheiden sich die Inhalte von Core alpha.13 und dem simulierten 2.0.0-Paket nur in der TOC. Der Test-Build mit der Versionsnummer 2.0.0 dient ausschließlich der lokalen Prüfung.

## Wiederholen

Im Next!-Checkout mit PowerShell, Python, den Testabhängigkeiten und separaten Paketverzeichnissen ausführen. Die Pfade an die Checkouts anpassen. `Pakete` enthält die 20 Einzel-ZIPs aus dem [E09-Manifest](../../tools/e09-preview.json) und der [lokalen Ergänzung](../../tools/e09-transition.json). `Downloads` enthält die fünf verschachtelten Client-Downloads und ihre `SHA256SUMS.txt`. Vorher die alten ZIPs gegen die Prüfsummen ihrer jeweiligen Releases kontrollieren.

```sh
python tools/compatibility.py --check --connect ../next-connect --plugins ..
python -m pytest -q tests
python tools/check_distribution.py Pakete --transition --rollback Alt/Next-1.9.20.zip --contracts
python tests/install_matrix.py Pakete Downloads Alt/Next-1.9.20.zip Alt/Next-1.9.21.zip Alt/Next-1.9.22.zip Alt/Next-1.9.23-preview.zip
python tests/transition_pair.py Alt/Next-1.9.23-preview.zip Pakete/Next-2.0.0-alpha.13.zip Pakete/NextConnect-1.0.0.zip --plugins Pakete --direct-from Alt/Next-1.9.20.zip --direct-from Alt/Next-1.9.21.zip --direct-from Alt/Next-1.9.22.zip
```

Für den zweiten Lua-Durchlauf das Core-Argument durch den geprüften regulären 2.0-Build ersetzen. Den regulären Build immer in einer separaten Kopie wie im [Release-Test](../../tests/test_release_install.py) erzeugen. Das Testskript für die Dateivorgänge arbeitet ausschließlich mit temporären Profilen.

## Vor der Freigabe

- [ ] Die 19 fehlenden CurseForge-Projekte für Connect und die optionalen Plugins anlegen und IDs und Slugs prüfen. Die Uploadsperre muss bis dahin greifen.
- [ ] In CurseForge, WowUp und Wago die echte Neuinstallation und das automatische Update von 1.9.22 mit und ohne zuvor installiertem Connect prüfen. Anschließend ein passendes Plugin installieren und wieder entfernen. Andere Addons und Einstellungen müssen erhalten bleiben.
- [ ] Pro Client den ersten Login, zweiten Charakter, erneutes Einloggen und Rückwechsel im Spiel prüfen. Tasten, Makros, Tracker, Zielwahl vor und nach dem Kampf sowie deaktivierte Plugins vergleichen. Auf Retail einen aktiven RestedXP-Schritt prüfen.
- [ ] Bei jedem Release die [Spielermatrix](../curseforge-compatibility.md) mit `python tools/compatibility.py --write --connect ../next-connect --plugins ..` aktualisieren und anschließend mit `--check` prüfen. Die Connect-Tests vergleichen die Tabelle mit dem laufenden Lua-Katalog. Beide GitHub- und später beide CurseForge-Seiten kontrollieren.
