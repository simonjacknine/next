# Next! 2.0.0-alpha.13 · Plugins nach Client

[Zurück zu E09](e09.md) · [Installationstests](e09-installation.md) · [Spielermatrix](../../README.md#next-20-compatibility) · [Paketmanifest](../../tools/packages.json) · [Prüfsummen der lokalen Änderungen](../../tools/e09-transition.json)

**Next! und Next! Connect werden immer gemeinsam installiert.** Die Tabelle zeigt, welche optionalen Plugins zum jeweiligen Testpaket gehören. Ein Häkchen steht für eine deklarierte und in Lua geprüfte Kombination. Ein Strich bedeutet, dass die Vorschau dieses Plugin dort nicht anbietet. Die Ingame-Abnahme der neuen Kombinationen steht aus.

| Integration | Forever | Era | TBC | Mists | Retail | Geprüfter Host |
| --- | :---: | :---: | :---: | :---: | :---: | --- |
| [RestedXP](https://github.com/simonjacknine/next-for-restedxp) | ✓ | ✓ | ✓ | ✓ | ✓* | 4.11.46 und 4.11.48 |
| [OpenXP](https://github.com/simonjacknine/next-for-openxp) | ✓ | ✓ | – | – | – | 2.1.3 |
| [Follow The Arrow](https://github.com/simonjacknine/next-for-followthearrow) | ✓ | ✓ | – | – | – | 0.5.3 Build 28 |
| [Guidelime](https://github.com/simonjacknine/next-for-guidelime) | ✓ | ✓ | ✓ | ✓ | – | 6.027 |
| [WoW-Pro Guides](https://github.com/simonjacknine/next-for-wowproguides) | ✓ | ✓ | ✓ | ✓ | – | 2026.12.10.A |
| [Polestar](https://github.com/simonjacknine/next-for-polestar) | ✓ | – | – | – | – | 0.5.1 |
| [Adventure Guide Forever](https://github.com/simonjacknine/next-for-adventureguideforever) | ✓ | – | – | – | – | 1.12.23 |
| [Questie](https://github.com/simonjacknine/next-for-questie) | ✓ | ✓ | ✓ | ✓ | – | 12.22.0 |
| [EllesmereUI](https://github.com/simonjacknine/next-for-ellesmereui) | ✓ | – | – | – | ✓ | 10.2.3 |
| [DaylightUI](https://github.com/simonjacknine/next-for-daylightui) | ✓ | – | – | – | ✓ | 2.6.1 und 3.1 |
| [FlareUI](https://github.com/simonjacknine/next-for-flareui) | ✓ | – | – | – | – | 7.4.4 |
| [OneMoreQuest](https://github.com/simonjacknine/next-for-onemorequest) | ✓ | – | – | – | – | 0.21.1 |
| [Queston Forever](https://github.com/simonjacknine/next-for-questonforever) | ✓ | – | – | – | – | 0.9.11 |
| [RareScanner](https://github.com/simonjacknine/next-for-rarescanner) | ✓ | ✓ | ✓ | ✓ | ✓ | siehe unten |
| [SilverDragon](https://github.com/simonjacknine/next-for-silverdragon) | ✓ | ✓ | ✓ | ✓ | ✓ | 2026.44 |
| [ItemTree](https://github.com/simonjacknine/next-for-itemtree) | ✓ | – | – | – | – | 1.4.7 |
| [Bartender4](https://github.com/simonjacknine/next-for-bartender4) | ✓ | ✓ | ✓ | ✓ | ✓ | 4.19.3 |
| [Shortest Path Forever](https://github.com/simonjacknine/next-for-shortest-path-forever) | ✓ | – | – | – | – | 1.59.5 |
| **Optionale Plugins** | **18** | **9** | **7** | **7** | **6** | **47 Kombinationen** |

\* **RestedXP auf Retail ist ein Testfall.** Die [TOC](https://github.com/RestedXP/RXPGuides/blob/v4.11.48/RXPGuides.toc) der geprüften Versionen führt Mainline-Guides und `Targeting.lua`, nennt als jüngste Retail-Schnittstelle aber 120105. Die Simulation mit 120107 liefert wie 1.9.22 die Guide-Ziele in derselben Reihenfolge. Vor Freigabe mit einem tatsächlich geladenen Retail-Guide prüfen.

## Grenzen der Unterstützung

- **Questie und QuestieDB** haben unterschiedliche Aufgaben. Der Questie-Tracker nutzt das Plugin. QuestieDB liefert dem Core direkt Questdaten für Era, TBC, Mists und Forever. WoW-Pro benötigt zusätzlich das Leveling-Modul und QuestieDB. Auf Retail nutzt der Core diesen Datenanbieter nicht.
- **Follow The Arrow** verwendet in der [geprüften Fassung](https://www.curseforge.com/wow/addons/follow-the-arrow/files/10469641) das Zielmakro auf Era und Forever. Die separate Retail-Variante bleibt wie in 1.9.22 ausgenommen. [Guidelime](https://www.curseforge.com/wow/addons/guidelime/files/10119811) lädt die Zielbuttons in vier Client-TOCs.
- **Tracker** benötigen das jeweilige aktive Modul. Für Retail wurden [DaylightUI_Quests 3.1](https://github.com/dayightt/DaylightUI/blob/3f5e4ed3eae155febff8b2123876f86e8819dc7a/DaylightUI_Quests/DaylightUI_Quests.toc) und [EllesmereUIQuestTracker 10.2.3](https://github.com/EllesmereGaming/EllesmereUI/blob/c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a/EllesmereUIQuestTracker/EllesmereUIQuestTracker.toc) geprüft.
- **Sieben Plugins** bleiben auf Forever beschränkt. Für die verwendeten Schnittstellen von Polestar, Adventure Guide Forever, FlareUI, OneMoreQuest, Queston Forever, ItemTree und Shortest Path Forever liegt nur dort ein passender Host vor.
- **RareScanner** liest die Zielzone unter [Era 1.15.9](https://www.curseforge.com/wow/addons/rarescanner/files/8493588), [TBC 2.5.6](https://www.curseforge.com/wow/addons/rarescanner/files/8399960) und [Mists 5.5.4.1](https://www.curseforge.com/wow/addons/rarescanner/files/8367251) über die Weltkarte. Bei abweichender Karte überspringt Next! dieses Menü und kann weiter markierte Rares nutzen. Nach dem Kartenwechsel greift der nächste reguläre Versuch. [Retail 12.1.7.3](https://www.curseforge.com/wow/addons/rarescanner/files/10325564) und [Forever 1.60.1.24](https://www.curseforge.com/wow/addons/rarescanner/files/10414050) nutzen das übergebene Kartenobjekt. Next! verschiebt die Weltkarte nie.

## Prüfumfang

Die Builds sind in [client-versions.json](../../tools/client-versions.json) festgelegt. Geprüft wurden Forever 1.60.1.71619 (16001), Era 1.15.9.71313 (11509), TBC Anniversary 2.5.6.71321 (20506), Mists Classic 5.5.4.71317 (50504) und Retail 12.1.7.71586 (120107).

Die [E09-Befehle](e09.md) prüfen die ZIPs, alle 90 Kombinationen mit und ohne installierte Plugins, die sichtbaren Paketnamen, den Start ohne Host und die Abgrenzung inkompatibler Clients. Die Hosttests verwenden Lua-5.1-Simulationen. Zusätzlich wurden für RareScanner Menüfunktionen und NPC-Daten der fünf lokalen Originalversionen mit simulierten WoW-APIs und NPC-Namen geprüft. Die 15 Läufe über Westfall, Elwynn und zurück zeigten bei je 100 Unterzonenwechseln keine neuen Menüaufrufe und keine zusätzlichen Makroänderungen. Die drei Classic-Varianten verwarfen eine fremde Weltkarte und erholten sich beim nächsten Versuch.

WoWHated meldete in den 20 Paketen bei 493 Lua-Prüfungen, 20 TOCs und zwei XML-Dateien keine Fehler. Die 3.243 Warnungen betreffen den Core, vor allem geschützte UI-Aktionen im Kampf. Die globale API-Liste für Forever ist unvollständig, TBC teilt sich Referenzdaten mit Classic und der Retail-Index liegt hinter der geprüften Schnittstelle. Die separat geprüfte Testumgebung ersetzt absichtlich `UIParent`, `GameTooltip` und `StaticPopupDialogs`. Diese drei Mock-Zuweisungen werden vom Linter beanstandet und sind in keinem Paket enthalten.

## Kurzer Test im Spiel

1. In einem separaten Profil beide Basisordner installieren. Mit `/qt 2.0` die Einträge erst ohne, dann mit passendem Plugin prüfen. Unter `/nextconnect` dürfen inkompatible Einträge keine Downloads nahelegen.
2. Einen Guide-Schritt wechseln. Ziel per Taste, Button und Makro auswählen. Nach einem Fehlversuch ein neues Namensschild in Reichweite bringen und erneut drücken.
3. Den Tracker scrollen, skalieren und zuklappen. Zeile und Kompass müssen synchron bleiben. Nach Kampfende die Zuordnung erneut prüfen.
4. Mit RareScanner und SilverDragon zwischen zwei Gebieten wechseln. Auf Era, TBC und Mists kurz ein anderes Gebiet auf der Weltkarte ansehen. Keine fremden Rares übernehmen. Bartender4 verschieben und die Zielauswahl erneut öffnen.
