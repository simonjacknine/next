# CurseForge · Anlage der 19 neuen Projekte

**Arbeitsliste für E09.** Die 19 GitHub-Repositories und ihre geprüften Vorschauen existieren. Laut Projektinhaber ist noch kein neues CurseForge-Projekt angelegt. Alle neuen Manifeste stehen auf `blocked`. Die Namen sind Vorschläge aus den jeweiligen Produktmanifesten. IDs und Slugs erst aus dem tatsächlich angelegten Projekt übernehmen.

## Reihenfolge

1. **NEXT! Connect** zuerst anlegen. Die fünf Clientlinien der Basis erst nach Freigabe der jeweiligen Builds auswählen. Connect darf keine Pflichtbeziehung zurück zu Next! erhalten.
2. **Next!** behält das [bestehende Projekt 1709717](https://www.curseforge.com/wow/addons/next) und den Ordner `QuestTargets`. Die Pflichtbeziehung zu Connect gilt erst für die neue 2.0-Datei. Der vorherige 1.9.x-Stand muss eigenständig bleiben.
3. **18 Plugins** jeweils separat für die im Produktmanifest vorgesehenen [Clients](e09-clients.md) vorbereiten. Vor der Veröffentlichung pro Client das Fremdaddon im Spiel prüfen und die passende CurseForge-Dateiversion bestätigen. Jedes benötigt Next! und Connect. Die passende externe Erweiterung muss für die Funktion vorhanden sein. Ihre automatische Installation ist kein Bestandteil dieses Tests. Addon Gazette bleibt optional. Beim Questie-Plugin ist auch Questie als optionale CurseForge-Beziehung vorgesehen.

## Kompatibilität auf beiden Projektseiten

Bei jeder Veröffentlichung die [gemeinsame Spielermatrix](../curseforge-compatibility.md) für Next! und Next! Connect anhand der [Release-Prüfung](e09-installation.md#wiederholen) aktualisieren. Den Text erst mit der passenden Version auf beiden Projektseiten veröffentlichen. Die Tabelle nach dem Einfügen im CurseForge-Editor einschließlich Spalten, Links und vorläufiger Unterstützung prüfen. Die Beschreibung der 1.9.x-Version bleibt bis zur Umstellung bestehen.

## Angaben für die Projektseiten

Alle 19 neuen Repositories verwenden die MIT-Lizenz. Der Projektname verlinkt auf den Quellcode, die zweite Spalte auf den zuständigen Issue-Tracker. Die englischen Kurztexte sind Entwürfe. Der jeweilige README-Abschnitt zur Bedienung lässt sich nach Freigabe in die Projektbeschreibung übernehmen. Vorab alle Alpha-Hinweise und Links zur tatsächlich verfügbaren Version prüfen.

| Projekt und Quelle | Support | Kurzbeschreibung |
| --- | --- | --- |
| [NEXT! Connect](https://github.com/simonjacknine/next-connect) | [Issues](https://github.com/simonjacknine/next-connect/issues) | Manage optional NEXT! integrations and check their status. |
| [NEXT! for OpenXP](https://github.com/simonjacknine/next-for-openxp) | [Issues](https://github.com/simonjacknine/next-for-openxp/issues) | Follow the targets in your active OpenXP guide with Next! |
| [NEXT! for Questie](https://github.com/simonjacknine/next-for-questie) | [Issues](https://github.com/simonjacknine/next-for-questie/issues) | Target quest objectives from the Questie tracker with Next! |
| [NEXT! for RestedXP](https://github.com/simonjacknine/next-for-restedxp) | [Issues](https://github.com/simonjacknine/next-for-restedxp/issues) | Select targets from RestedXP with Next! |
| [NEXT! for Polestar](https://github.com/simonjacknine/next-for-polestar) | [Issues](https://github.com/simonjacknine/next-for-polestar/issues) | Select targets from Polestar with Next! |
| [NEXT! for Follow The Arrow](https://github.com/simonjacknine/next-for-followthearrow) | [Issues](https://github.com/simonjacknine/next-for-followthearrow/issues) | Select targets from Follow The Arrow with Next! |
| [NEXT! for Guidelime](https://github.com/simonjacknine/next-for-guidelime) | [Issues](https://github.com/simonjacknine/next-for-guidelime/issues) | Select targets from Guidelime with Next! |
| [NEXT! for Adventure Guide Forever](https://github.com/simonjacknine/next-for-adventureguideforever) | [Issues](https://github.com/simonjacknine/next-for-adventureguideforever/issues) | Select targets from Adventure Guide Forever with Next! |
| [NEXT! for WoW-Pro Guides](https://github.com/simonjacknine/next-for-wowproguides) | [Issues](https://github.com/simonjacknine/next-for-wowproguides/issues) | Select targets from WoW-Pro Guides with Next! |
| [NEXT! for EllesmereUI](https://github.com/simonjacknine/next-for-ellesmereui) | [Issues](https://github.com/simonjacknine/next-for-ellesmereui/issues) | Target quest objectives from the EllesmereUI tracker with Next! |
| [NEXT! for FlareUI](https://github.com/simonjacknine/next-for-flareui) | [Issues](https://github.com/simonjacknine/next-for-flareui/issues) | Target quest objectives from the FlareUI tracker with Next! |
| [NEXT! for OneMoreQuest](https://github.com/simonjacknine/next-for-onemorequest) | [Issues](https://github.com/simonjacknine/next-for-onemorequest/issues) | Target quest objectives from the OneMoreQuest tracker with Next! |
| [NEXT! for DaylightUI](https://github.com/simonjacknine/next-for-daylightui) | [Issues](https://github.com/simonjacknine/next-for-daylightui/issues) | Target quest objectives from the DaylightUI tracker with Next! |
| [NEXT! for Queston Forever](https://github.com/simonjacknine/next-for-questonforever) | [Issues](https://github.com/simonjacknine/next-for-questonforever/issues) | Target quest objectives from the Queston Forever tracker with Next! |
| [NEXT! for RareScanner](https://github.com/simonjacknine/next-for-rarescanner) | [Issues](https://github.com/simonjacknine/next-for-rarescanner/issues) | Target marked rares from the map. |
| [NEXT! for SilverDragon](https://github.com/simonjacknine/next-for-silverdragon) | [Issues](https://github.com/simonjacknine/next-for-silverdragon/issues) | Follow a focused rare with the purple compass. |
| [NEXT! for ItemTree](https://github.com/simonjacknine/next-for-itemtree) | [Issues](https://github.com/simonjacknine/next-for-itemtree/issues) | Find creatures that drop the item you need. |
| [NEXT! for Bartender4](https://github.com/simonjacknine/next-for-bartender4) | [Issues](https://github.com/simonjacknine/next-for-bartender4/issues) | Open the target picker from a Bartender4 action bar. |
| [NEXT! for Shortest Path Forever](https://github.com/simonjacknine/next-for-shortest-path-forever) | [Issues](https://github.com/simonjacknine/next-for-shortest-path-forever/issues) | Get directions to a known spawn from the target picker. |

## Nach der Anlage

- Projekt-ID, Slug und URL gegen Produktname, Eigentümer, Repository-ID und Addon-Ordner abgleichen. Pro Projekt genau eine ID. Die Zuordnung in `tools/product.json` des jeweiligen Produkts und im [zentralen Katalog](../../tools/packages.json) eintragen. Im Core bleibt `tools/curseforge.json` maßgeblich.
- Die bestätigte Connect-ID und den Slug in die Abhängigkeiten der Plugins und in die Paketmetadaten übernehmen. Host und technische Ordnernamen können von einem CurseForge-Slug abweichen.
- Je Repository die geschützte Umgebung `curseforge`, Projektvariable `CURSEFORGE_PROJECT_ID`, Berechtigungen und produktbezogene Upload-Zugangsdaten separat prüfen. Keine Zugangsdaten in der Arbeitsliste speichern. Uploads bleiben bis zur Freigabe aus.
- Mit einem neuen Testlauf pro Produkt Build, Gazette-Provider, Übersetzungen, TOC, optionale Beziehungen, Prüfsummen und Übergabe an den separaten Uploader prüfen. Der Uploader muss genau die verifizierten Bytes verwenden.
- Geschützte Tags, Freigaben und manuell geprüfte App-Installation dokumentieren. Veröffentlichung von Connect, Core und Plugins koordinieren. Die Vorschau berechtigt zu keinem Upload.

Die [Client-Matrix](e09-clients.md) enthält die geprüften Hoststände. Die bisherige Bestätigung aus E08 betrifft den manuellen Ingame-Test.
