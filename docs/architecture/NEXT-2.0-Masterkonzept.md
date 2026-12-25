# NEXT! 2.0 — MASTERKONZEPT

## Targeting Engine · Connect Framework · Integration Plugins

**Projekt:** NEXT! / jackNine  
**Dokumentstatus:** Masterkonzept, Architekturentscheidung vom 23. Dezember 2026  
**Zielrelease:** NEXT! 2.0 (kein zugesagtes Datum)  
**Dokumentrevision:** 2.0.0-Entwurf, Revision 5 · Shortest Path Forever als 18. Plugin, eigenständige Produkt-Repositories, automatisierter Gazette-/BigWigs-Release und verpflichtender WoWHated MCP (G5/G9/G10, ADR-01/02/03/07/10/11/12)<br>
**Masterkonzept- und Core-Repository:** [simonjacknine/next](https://github.com/simonjacknine/next)  
**Verantwortung:** Produktentscheidung Simon/jackNine; Ausführung nach diesem Konzept mit Codex und den bestehenden Repository-Regeln.

> Dieses Dokument ist die maßgebliche Architektur- und Implementierungsgrundlage für NEXT! 2.0. Der Projektinhaber hat die korrigierte Drei-Ebenen-Hierarchie mit **NEXT! Connect als zwingender Abhängigkeit von NEXT!** und einem **angekündigten harten Funktionsschnitt in 2.0** ausdrücklich entschieden. Alle ausgelagerten Hostintegrationen erfordern dann ihr eigenes optionales Plugin; kein produktiver Legacy-Adapter-Fallback in 2.0. Die Ankündigung findet bereits in mindestens einer Pre-2.0-Version statt. Die gegenseitige funktionale Bindung wird azyklisch umgesetzt. Jedes von jackNine auf CurseForge veröffentlichte Addon erhält nach G5/ADR-07 ein eigenes GitHub-Repository; diese Repository-Trennung verändert die Laufzeitabhängigkeiten nicht. Für jedes neue Produkt-Repository sind eine automatische GitHub-Actions-CurseForge-Release-Pipeline mit Addon Gazette und BigWigs Packager sowie WoWHated MCP als verpflichtender Entwicklungsstandard in der jeweiligen `AGENTS.md` festgelegt (ADR-11/12). Detailnamen und APIs sind Architekturentwürfe; keine vorhandenen Funktionen oder Releasezusagen.

---

## 0. Inhaltsübersicht

1. Vision, Ziele und Nichtziele
2. Verbindliche Architekturentscheidungen und Systemübersicht
3. Bestandsanalyse und technische Abhängigkeiten
4. Verantwortlichkeiten von Core, Connect und Plugins
5. Vollständiger Plugin-Katalog und Abhängigkeitsmodell
6. Modul- und Dateimigrationsplan
7. Öffentliche API, Provider-Vertrag und Datenmodell
8. Lebenszyklus, Fehlergrenzen, Leistung und Secure Actions
9. Bedienoberfläche und Nutzerszenarien
10. Settings, SavedVariables, Makros und Übergangskompatibilität
11. Repository, Build, Versionierung und Veröffentlichung
12. Umsetzungsfahrplan und Migrationsentscheidung
13. Teststrategie, Akzeptanzkriterien und Release-Gates
14. Entwickler-Ökosystem und Support
15. Risiken, offene Entscheidungen und Quellen
16. Abschluss und nächster konkreter Entwicklungsschritt

---

## 1. Vision, Ziele und Nichtziele

### 1.1 Vision

NEXT! entwickelt sich von einem einzelnen Smart-Targeting-Addon zu einem wiederverwendbaren, modularen Targeting-Ökosystem für World of Warcraft. Die Engine liefert die gemeinsame Zielverarbeitung; das Integrationsframework verbindet fremde Datenquellen; unabhängige Plugins bilden den Anschluss zu einzelnen Addons. Neue Anwendungen wie Dungeon-Targeting, Rares, Farming oder alternative Benutzeroberflächen können auf derselben Engine aufbauen, ohne den Targeting-Code zu duplizieren.

Das Vorbild ist [BagBrother](https://www.curseforge.com/wow/addons/bagbrother) mit [Bagnon](https://www.curseforge.com/wow/addons/bagnon) und Bagnonium: Der Entwickler beschreibt BagBrother als gemeinsame Engine, in der nahezu sämtliche gemeinsame Programmlogik liegt. Bagnon und Bagnonium nutzen unterschiedliche Oberflächen. Bagnon weist BagBrother als [Required Dependency](https://www.curseforge.com/wow/addons/bagnon/relations/dependencies) aus. NEXT! übernimmt das Architekturprinzip: Connect ist die zwingende gemeinsame Grundlage, NEXT! das darauf aufbauende Targeting-Produkt. Beide zusammen (ohne optionale Plugins) ergeben die vollständige Basisfunktionalität.

### 1.2 Ziele

- **G1 – Eine gemeinsame Engine:** Eine zentrale, stabile, dokumentierte Zielverarbeitung für alle Quellen, Clients und Bedienwege. Keine konkurrierenden Makro-Engines in Plugins.
- **G2 – Modularität:** NEXT! 2.0 benötigt NEXT! Connect zwingend. Connect bootstrapt unabhängig und wartet ohne Engine in einem sicheren, funktionsinaktiven Zustand. Mit kompatiblem NEXT! + Connect und null Plugins steht die native Basis bereit; Nutzer installieren weitere Integrationen nur nach Bedarf.
- **G3 – Isolation:** Drittanbieteränderungen sollen den betroffenen Adapter betreffen, nicht zwangsläufig andere Zielquellen. Klare Fehlergrenzen, Diagnose, Disable und Recovery.
- **G4 – Transparenter Major-Wechsel und Datenerhalt:** Vor einer 2.0-Veröffentlichung in mindestens einer Pre-2.0-Version die Pflichtabhängigkeit und den Funktionsschnitt ausdrücklich ankündigen. In 2.0 entfallen eingebettete Hostintegrationen ohne Plugin; Settings, persönliche Ziellisten, Bindings und Makroownership bleiben erhalten. Keine ungekennzeichnete Entfernung, kein Legacy-Adapter-Fallback in 2.0.
- **G5 – Wartbarkeit und unabhängige Produkt-Repositories:** Jedes von jackNine auf CurseForge veröffentlichte Addon erhält ein eigenes GitHub-Repository (NEXT!, NEXT! Connect und jedes einzeln veröffentlichte Integrationsplugin). Ein Repository ↔ ein CurseForge-Projekt ↔ ein verantwortlicher Laufzeitordner/Releasepaket. Keine Monorepository-Struktur. Jedes Produkt besitzt seine eigene Historie, Issues/PRs, Tests, CI, Releases und Dokumentation; gemeinsame versionierte API-Verträge, Buildvorlagen und eine zentrale Kompatibilitätsmatrix verhindern divergierende Standards und doppelte Runtime-Logik. Alle neuen Produkt-Repositories starten mit der standardisierten Release-Automation und verbindlichen `AGENTS.md`-MCP-Regeln (G9/G10).
- **G6 – Entwickler-Ökosystem:** Externe Addon-Entwickler können selbst Integrationen implementieren oder gemeinsame Datenquellen anbieten, ohne interne NEXT!-Tabellen kennen zu müssen.
- **G7 – WoW-Regelkonformität:** Schutzmechanismen, Hardwareaktionen, Makrolimits, Client-/Flavor-Unterschiede und Combat Lockdown werden zentral berücksichtigt.
- **G8 – Produktklarheit:** Jedes veröffentlichte Plugin hat eine reale, erklärbare Aufgabe und eigene Kompatibilitätsangaben. Kein künstliches Vervielfachen von Downloads; separate Zahlen sind keine zusätzlichen eindeutigen Spieler.
- **G9 – Automatische Veröffentlichung:** Jedes neue Addon-Repository erhält ab Anlage eine GitHub-Actions-Pipeline für Build, Validierung und automatischen CurseForge-Release mittels Addon Gazette und BigWigs Packager. Veröffentlichung ausschließlich nach autorisiertem Release-Trigger und bestandenen Gates; fehlerhafte Artefakte dürfen niemals hochgeladen werden. Gazette ist optional für Spieler.
- **G10 – Verbindlicher Entwicklungsstandard:** WoWHated MCP (Hated WoW MCP, Serverkennung `hated-wow-mcp`) muss in jeder lokalen, Cloud-, IDE- und Coding-Agent-Entwicklungsumgebung vor relevanten WoW-Codeänderungen eingerichtet, erreichbar und tatsächlich verwendet werden. Alle Produkt-Repositories erhalten eine entsprechende `AGENTS.md`; keine zusätzliche externe Referenzindexierung oder Index-Pflicht. Fehlende MCP-Abdeckung transparent behandeln, niemals API-Verhalten erfinden oder unbestätigt freigeben.

### 1.3 Nichtziele

- Kein Botting, keine autonomen Zielwechsel aus Timer-/Provider-Callbacks, keine Ausführung beliebigen Scripts oder übergebenen Makrotexts und keine Umgehung geschützter Clientaktionen.
- Keine Behauptung, jedes lebende NPC-Exemplar eindeutig anhand seiner NPC-ID oder GUID auswählen zu können; keine garantierte Auswahl des nächstgelegenen, ungetaggten oder sichtbaren Mobs. Spawnpunkte und Koordinaten sind Daten zur Kandidatensortierung, keine garantierten Live-Positionen.
- Keine Änderung fremder Addons, kein Zugriff auf externe Datenbanken ohne passende dokumentierte Schnittstelle und keine neue HTTP-/Download-Funktion im Spiel.
- Keine Pflicht zur Installation aller Plugins. Keine neue harte Abhängigkeit von QuestieDB auf Retail.
- Kein sofortiger Rewrite aller Module ohne verifizierte Funktionsparität. Keine Vermischung von Architekturumbau und beliebigen Feature-Erweiterungen.
- Keine automatische Veröffentlichung, Erstellung von CurseForge-Projekten oder GitHub-Änderung allein durch dieses Dokument.

---

## 2. Verbindliche Architekturentscheidungen und Systemübersicht

### 2.1 Drei Ebenen – bestätigt (korrigierte Pflichtabhängigkeit)

```text
                     LEVEL 3: optionale Integration Plugins
    NEXT! for RestedXP · Questie · RareScanner · ItemTree · weitere
                    │                            │
                    └─────── Required ───────────┘
                       ▼                       │
                   LEVEL 2: NEXT!              │
           Core Targeting Engine (QuestTargets) │
     Questlog · Master · Picker · Secure Actions│
          Makros · Bindings · Core Settings     │
                       │ Required              │ Required (direkt)
                       ▼                       ▼
                  LEVEL 1: NEXT! Connect (NextConnect)
      Bootstrap · Registry/Lifecycle · Capability · Settingsdienste
       Diagnostics · gemeinsame Integrations-/Overlay-Helfer
```

**Richtung der Pfeile:** Ein abhängiges Produkt zeigt auf seine erforderliche Grundlage. Ladefolge ist umgekehrt: zuerst Connect, dann NEXT!, dann Plugins. Die Plugins benötigen beide Grundlagen, sind aber für Spieler freiwillig. Connect wird im Bootstrapping geladen, registriert aber erst nach erfolgreichem Engine-Handshake Targeting-Dienste. Ohne NEXT! wartet Connect in `WAITING_CORE` und bietet keine Targeting-Funktion; ohne Connect startet NEXT! 2.0 absichtlich nicht. Dies ist eine beidseitige funktionale Bindung, jedoch **keine gegenseitige harte TOC-/CurseForge-Abhängigkeit**: eine zirkuläre Ladeabhängigkeit ist ausgeschlossen.

### 2.2 Dependency Graph und Regeln

| ID | Architekturentscheidung | Verbindliche Zielregel |
|---|---|---|
| ADR-01 | Drei Ebenen und Pflichtbindung | Connect = Foundation; NEXT! = Targeting Engine mit Required Dependency `NextConnect`; Plugins = freiwillig installierbar, technische Required Dependencies `QuestTargets, NextConnect`. Alle Pfeile azyklisch. |
| ADR-02 | Verbindliches Basispaar | `QuestTargets` bleibt vorhandener Ordner und CurseForge-Projekt; Standard-Quest-Targeting und My Targets benötigen NEXT! **plus** kompatibles Connect, aber keinerlei weitere Plugins. Connect allein wartet inaktiv auf NEXT!. |
| ADR-03 | Kein Dependency-Kreis | Core deklariert Connect als Required. Connect deklariert **keine** erforderliche/optionale Rückwärtsabhängigkeit auf Core oder Plugins. Connect bootstrapt eigenständig, Core registriert sich zur Laufzeit. Plugins deklarieren beide Basispakete und werden über Registry erkannt. |
| ADR-04 | Single Engine Owner | Nur Core entscheidet Zielzusammenführung, Priorität, sichere Aktion, Makro-/Binding-Ownership. Connect und Plugins liefern deklarative Beiträge. |
| ADR-05 | Ein logischer Provider | Niemals zwei aktive Adapter für dieselbe logische Integration. In Entwicklungs-/Pre-2.0-Tests darf ein kontrollierter Handoff die Migration prüfen; in 2.0 sind ausschließlich die neuen Plugin-Provider aktiv. |
| ADR-06 | Single Source of Truth | Ein Eigentümer pro Settingsfeld, klar definierte API, keine Direktzugriffe auf private `NS.app`/SavedVariables fremder Ebenen, keine Forks des Engine-Codes. |
| ADR-07 | Unabhängige Produkte, Repositories und Pakete | **Ein eigenes GitHub-Repository pro von jackNine veröffentlichtem CurseForge-Addon**, ein technischer Laufzeitordner je offiziellem ZIP/CurseForge-Projekt. Jedes Produkt besitzt unabhängige Versionen, Tags, Tests, Issues/PRs, CI und Veröffentlichung. Das Core-Repository hält Masterkonzept und Produktkatalog; keine Monorepository-Struktur, keine Runtime-Duplikation, keine überschneidenden Installationspfade. |
| ADR-08 | Fehlerbehandlung und Daten | Verfügbarkeits- und Fehlerzustände werden getrennt von korrekt leeren Ergebnissen behandelt. Fehlerhafte Quellen werden deaktiviert/eingegrenzt, andere Quellen bleiben nutzbar. |
| ADR-09 | API statt Interna | Offizielle und externe Integrationen konsumieren versionierte öffentliche API(s); optionaler direkter Core-API-Zugriff für Anwendungen, die Connect-Adapterdienste nicht selbst aufrufen müssen, setzt weiterhin das obligatorische Basispaar voraus. |
| ADR-10 | Angekündigter harter Funktionsschnitt | In mindestens einer **Pre-2.0-Version** (z. B. letztes 1.9.x-Release) Pflicht-Connect und die Auslagerung ausdrücklich ankündigen. Mit **NEXT! 2.0** werden die eingebetteten externen Integrationen und hostbezogenen Altadapter abrupt aus dem Core entfernt. Kein Legacy-Adapter-Fallback im produktiven 2.0; ohne das jeweilige Plugin entfällt dessen Integration. Bestehende Daten, Bindings und Makroownership bleiben für Wiederaktivierung per Plugin erhalten. |
| ADR-11 | Verbindliche automatisierte Release-Pipeline | Jedes neue Produkt-Repository implementiert GitHub Actions mit Addon Gazette → BigWigs Packager (`-d`) → Gazette-ZIP-Verifikation → automatisiertem Upload exakt der geprüften ZIPs auf CurseForge nach autorisiertem Release-Trigger. Eigene CF-ID, Secrets, Changelog, stabile Gazette-IDs und `.pkgmeta`; optionale Gazette-Relation, keine ungeprüften/doppelten Uploads. Bestehende NEXT!-CI bleibt bis zu einer separat geprüften Migration unverändert. |
| ADR-12 | Verbindlicher WoWHated-MCP-Standard | Jede Produkt-`AGENTS.md` verpflichtet alle Entwicklungsumgebungen auf `hated-wow-mcp`: Setup, Start-Preflight, zielclientbezogene API/UI/Flavor-/Lint-/Validierungsprüfungen. Kein zusätzlicher Referenzindex im Repository, keine diesbezüglichen Skripte oder Pflichtschritte. Bei fehlender Verbindung betroffene MCP-pflichtige Änderung pausieren und Blocker melden; passende offizielle Clientquellen nur als dokumentierte, vorläufige Evidenz für nicht abgedeckte Daten, kein erfundener MCP-Nachweis. |

Das gemeinsame Basispaar ist verpflichtend; nur die Plugins sind optional. Connect benötigt zur vollständigen Funktion die registrierte Core Engine, aber nicht als TOC-/CF-Dependency. Das verhindert Ladezyklen und wahrt die gewünschte beidseitige funktionale Bindung. Das Produktziel erzwingt bewusst den Major-Cutover gemäß ADR-10.

### 2.3 Warum Connect eine eigene Ebene ist

Connect ist eine zwingende und inhaltlich notwendige Grundlage: Bereits Core nutzt seine Bootstrap-/Registry-/Lifecycle-/Capability- und Diagnosedienste auch mit null Plugins. Connect ist kein künstlicher Abhängigkeitsknoten. Es erhält deshalb klar messbare gemeinsame Aufgaben: einheitlicher Provider-Lebenszyklus, Host-Feature-Detection, Versions- und Capability-Prüfung, Registrierung und Statusverwaltung, Fehler- und Retry-Handling, gemeinsame Event-/Invalidate-Mechanismen, Integrations-UI/Settings, hostunabhängige Adapter- und Overlay-Helfer, Konfliktarbitration bei optionalen Plugins sowie ein dokumentiertes SDK. All diese Funktionen werden nur einmal implementiert und von vielen Plugins genutzt. Connect pollt nicht selbst zusätzlich alle Ziele.

### 2.4 Datenfluss und Kontrollfluss

```text
Host-Ereignis (z. B. Guide-Schritt geändert)
  → jeweiliges Plugin liest nur benötigte Hostinformationen
  → Connect prüft Verfügbarkeit und markiert Quelle als dirty
  → gemeinsamer Scheduler fragt Snapshot der Quelle ab
  → Core validiert, normalisiert, dedupliziert und rankt Kandidaten
  → Core bereitet zulässige sichere Aktion und UI vor
  → Spieler betätigt Master-/Picker-/Quellbutton oder Binding
  → vorbereitete Core-Aktion wird im erlaubten Clientumfang ausgeführt
  → Core verarbeitet Ergebnis, Feedback/Ping/Marker nach bestehender Logik
```

Im Kampf werden nicht plötzlich neue unsichere Zielaktionen aus Plugin-Ereignissen ausgelöst. Nicht ausführbare/geschützte Änderungen werden als pending gehalten und nach dem Kampf neu bewertet. Die Reihenfolge geplanter Ziele ist keine Garantie für das tatsächlich gewählte Unit-Exemplar.

---

## 3. Bestandsanalyse – gesicherte Ausgangslage

### 3.1 Datenstand und Nachweise

Erneut über den GitHub-Connector geprüft am 23.12.2026: `main` SHA [`bc716bed15835a7fc07e332dd49103edff8afa6d`](https://github.com/simonjacknine/next/tree/bc716bed15835a7fc07e332dd49103edff8afa6d); TOC-Version 1.9.18, [GitHub-Release v1.9.18](https://github.com/simonjacknine/next/releases/tag/v1.9.18) vom 22.12.2026. Abgerufener CF-Seitenausschnitt nannte noch 1.9.16 und ist kein Beweis des aktuellen Uploadstands. Für die spätere Implementierung unmittelbar vor Beginn erneut `main`, laufende Issues, aktuelle Release-Assets, Client-Builds und Hostversionen prüfen.

Die Aussagen der ursprünglichen Bestandsanalyse beziehen sich auf statische Quellcodelektüre und aktuelle Repo-Dokumentation. Keine Codeänderung, kein Refactoring-PoC, kein Live-Client-Test und keine nachgewiesene Leistungssteigerung durch diesen Entwurf.

**Nachtrag E00** – Die [Bestandsaufnahme](e00/README.md) trennt den veröffentlichten Tag v1.9.18 vom Entwicklungsstand `d3046ff`. [PR #155](https://github.com/simonjacknine/next/pull/155) ergänzt die Navigation über Shortest Path Forever. Der Projektinhaber hat sie als festes 18. Plugin eingeplant. Die Installation bleibt wie bei allen Host-Plugins freiwillig.

**Nachtrag E01** – Die [Core-Entkopplung](e01.md) beschreibt die internen Schnittstellen, den wiederholbaren Vergleich mit E00 und die noch offenen Prüfungen im WoW-Client.

**Nachtrag E02** – [NextAPI 1.0](e02.md) beschreibt den implementierten Core-Vertrag und den Testpartner für Connect.

**Nachtrag E03** – Die [Connect-Alpha](e03.md) umfasst das eigenständige Framework und ein separates 2.0-Testpaket des Core. Der reguläre 1.9.x-Build bleibt unabhängig.

### 3.2 Bestand: Produktfunktionen zu erhalten bzw. in Plugins auszulagern

- Master Button, Master-Hotkey und Next!-Makro nutzen dieselbe zentrale Zielermittlung; Questziele, Abgabe-NPCs und optionale externe Quellen. Bestehende Prioritäten, Fallbacks, Suchseiten und wiederholte Suchversuche erhalten.
- Einzelquestbuttons, Questfenster, native Questlog-Verknüpfung, Focused Quest Targets, Fokusmarkierung, separate Fokus-Taste.
- Target Picker mit Quest-/Zielauswahl, Richtungs-/Positionslogik, Fokus, Makro- und Actionbar-Launchern, Gamepad-Navigation und vorbereiteten Kampffunktionen.
- Persönliche Ziele: My Targets inkl. manueller Anlage/Import, aktuelles Ziel, Namenlisten, vorhandene zugehörige Bindings, Settings/Makros.
- Auto Raid Marker, Ping, Feedback und bestehende Schutzregeln/Dead-Target-Sound.
- Quest-/QuestieDB-Resolver, Questtexte und beobachtete Namenplaketten als Fallback, offene Unterziele, Abgabe-/Pickup-NPC-Daten, Spawn-/Zonen-/Entfernungsfilter, Caches und Datenbank-Hinweis. Auf Retail heute keine QuestieDB erforderlich; tatsächliche Funktionslücken ohne Datenquelle beibehalten/dokumentieren, niemals raten.
- Guide-Integrationen, Rare-Suche und Rare-Karten-Interaktion, ItemTree-Quellen-Import, fremde Tracker-Compass-Buttons, Bartender4-Aktionsleistenunterstützung: ab 2.0 nur per jeweiligem Plugin; alle bestehenden Hostadapter werden aus dem Core entfernt (ADR-10). Native Actionbar- und Core-Bedienung bleiben.
- /qt-Befehle, native Settings, lokale/accountweite Präferenzen, Minimap-Button, UI-Größe/Position/Leistenführung/Design, Tutorial inkl. Gamepad, Feedbackdiagnose, Patchnotes und Addon-Gazette-Provider.

### 3.3 Client- und Paketbasis

Aus `QuestTargets.toc` und [`tools/client-versions.json`](https://github.com/simonjacknine/next/blob/main/tools/client-versions.json), Stand der oben geprüften Revision:

| Flavor | Interface | Client-Pin im Repo |
|---|---:|---|
| Classic Era | 11509 | 1.15.9.71313 |
| TBC Classic / Anniversary | 20506 | 2.5.6.71321 |
| Mists Classic | 50504 | 5.5.4.71317 |
| WoW Forever | 16001 | 1.60.1.71619 |
| Retail | 120107 | 12.1.7.71586 |

QuestieDB-Pin im Repo: 1.1.16. Dies sind Referenzwerte zum Analysestand, keine zugesagten 2.0-Builds. Zur Aussage über unterstützte Flavors eines Plugins werden tatsächliche Host-Verfügbarkeit, geprüfte API und eigene Tests verlangt. Engine unterstützt alle bisher unterstützten Flavors nach Paritätstest. Ein Plugin kann bewusst nur eine Teilmenge unterstützen, z. B. Forever, ohne eine falsche Retail-Kompatibilität aus Marketinggründen zu deklarieren.

Aktuelles ZIP `Next-1.9.18.zip` hat `QuestTargets/` als einzigen Laufzeitordner. Die aktuelle CF-Projekt-ID ist 1709717; sie bleibt für NEXT! erhalten. Die derzeitigen TOC-SavedVariables sind `QuestTargetsDB` pro Charakter sowie `QuestTargetsNewsDB`, `QuestTargetsSettingsDB` accountweit.

### 3.4 Kritische Kopplungsstellen

- [`RestedXP.lua:278–389`](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/RestedXP.lua#L278-L389) (u. a. `rankedEntry`) behandelt nicht nur RestedXP, sondern zentrale Rangbildung für mehrere Quellen; `Sync` ab 441 und `MasterAction` koppeln an Master/Native Macro. **Zuerst diese generische Logik entfernen und in Core/TargetEngine überführen, erst dann Adapter splitten.** Separate Provider-Kandidaten für RestedXP, Polestar, Guidelime, FollowTheArrow herstellen.
- [`Main.lua:74–87`, `105–168`](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/Main.lua#L74-L168) ruft konkrete Adapter und Darstellung direkt auf; `Refresh`, Poll, Login, Map- und Combat-Events sind gekoppelt. Neue Registry/Lifecycle/Dispatch müssen diese Hardcodes ablösen. Native `/nxt`-Macro-Callback-Pfade (`c`, `r`, `i`, `p`) ab 408 müssen abwärtskompatibel bleiben.
- `Master.lua`, `MasterMacro.lua`, `UI.lua` und `Diagnostics.lua` besitzen direkte Modulreferenzen. `MasterMacro` hat bereits `SyncModule`, `RegisterResetMacro`; allgemeine Ownership-/Aktionsimplementierung daraus entwickeln. Nicht einfach alle Code-Dateien ohne refactoring in neue TOCs verschieben.
- `Resolvers.Register` ist schon eine private Questresolver-Registry; sinnvoller Vorläufer, aber kein öffentliches Target-Provider-API. Questies Datenauflösung im Core behalten; Integration-Provider-Registry muss eine eigene Abstraktion sein.
- `RareScanner.lua` enthält SilverDragon-bezogene Pfade: externe Hooks/Quellzugriff trennen, gemeinsame seltene Ziele/Markierung/Bedienung über Core/Connect bereitstellen. ItemTree besitzt eigene Macro- und Buttonpfade, die über Core-Aufrufvertrag vereinheitlicht werden müssen.
- `TrackerOverlay.lua` stellt wiederverwendbare Overlay-Helfer bereit; einzelne Tracker besitzen komplexe Frame-/Scroll-/Pooling-Verträge. Gemeinsame sichere Frame-Fabrik in Core; hostneutrale Layout-/Lebenszyklus-Helfer in Connect; Host-spezifische Backends in Plugins.
- `PickerLaunchers.lua` enthält Bartender4-spezifische Pfade neben generischem Launcher-Code; Core-Basis darf nicht vom Fremdaddon abhängen. UI-Brücke als gesonderter Plugin-Typ nach erfolgreichem Basissplit.
- Die Lua-Dateien verwenden `local _, NS = ...`. Der Namespace gehört jeweils seinem Addon, ist nicht automatisch zwischen Ordnern geteilt. Neue Addon-übergreifende Verträge müssen explizit aufgebaut werden.
- `Preferences.lua`: `app.db` ist ein leeres Lua-5.1-Proxy-Objekt mit `__index`/`__newindex`; `pairs(app.db)` wäre kein valider Export. Nur schema- und scopebewusster Zugriff; interne Snapshot-Funktion liefert flache Sicht, nicht frei persistierbare Kopie. Bestehende Einstellungs-Migration respektieren.

---

## 4. Verantwortlichkeiten der drei Ebenen

### 4.1 LEVEL 1 – NEXT! Connect / grundlegendes Integrationsframework

**Displayname:** NEXT! Connect  
**Ordner/TOC:** `NextConnect/NextConnect.toc` (Vorschlag)  
**Eigenes CF-Projekt:** nach Produktfreigabe und getesteter MVP-Funktion, ID noch nicht vergeben  
**Required Dependency:** keine auf NEXT! oder Plugins. Connect lädt zuerst; seine Engine-spezifischen Dienste bleiben bis erfolgreicher Registrierung von NEXT! inaktiv (`WAITING_CORE`).

Connect-Module (Vorschläge):

| Modul | Aufgabe |
|---|---|
| `Init.lua` | Eigenständiger Bootstrap vor Core; Connect-API und Runtime-Registrys bereitstellen. Auf `RegisterEngine`/Capability-Handshake von NEXT! warten; keine Core-API beim Dateiladen aufrufen. |
| `PluginRegistry.lua` | Identitäten/Manifest, eindeutige logische Quellen, Capability- und Versionsermittlung, Aktivierung und Ownership-Handoff. |
| `Lifecycle.lua` | Host-Ladezustand, Enable/Disable/Pause, Event-Subscriptions, kontrollierte Retry-/Quarantäne, Degradation; nutzt zentrale Core-Scheduling-Schnittstellen. |
| `ProviderBridge.lua` | Plugins in normalisierte Core-TargetSources übersetzen, validierte Status-/Snapshot-Verträge, Mapping der Hostevents zu Invalidation. |
| `Adapters/Shared/` | Wiederverwendbare Datentyp-Prüfung, Hostfähigkeit, Guide-/Tracker-/Rare-/Farming-Adapter-Hilfen, kanonische Gültigkeits-/Update-Regeln. Keine konkreten Hostimplementierungen im finalen Framework. |
| `OverlaySupport.lua` | Hostneutrale Geometrie, slots/stabile Row-Identitäten, Hook-/Release-Utilities; delegiert sichere Frames an Core. |
| `PreferenceBridge.lua` | Versioniertes Settingsschema mit namespaces, Scope (account/char), Migration, Freigabe und lesenden Snapshots. |
| `Diagnostics.lua` | Providerstatus, Kompatibilitätsmatrix, begrenzte Fehler-/Leistungsdaten, Snapshot für Support und Core. |
| `IntegrationManager.lua` | Optionale Plugins auflisten, Status und konfigurieren, fehlende Module/Updates erklären; statischer lokaler Katalog. |
| `ConnectAPI.lua` | Dokumentierte öffentliche Plugin-Schnittstelle und Capability-Handshake. |
| `Locale/`, `GazetteProvider.lua`, `PatchNotes*` | Eigene übersetzte Texte und Release-Information bei tatsächlichen Spieleränderungen. |

Connect ist mit registrierter kompatibler Engine und null Plugins funktionsfähig (Integrationsmanager/SDK ohne zusätzliche Hostquellen). Ohne registrierte Engine ist ausschließlich sicheres Bootstrapping und ein verständlicher Verfügbarkeitsstatus möglich; kein Targeting oder Start von Hostadaptern. Es gibt keine getrennte Connect-Targeting-Engine. Core bleibt die einzige Quelle von Zielpriorität, Sicherheits- und Macroregeln.

### 4.2 LEVEL 2 – NEXT! / Core

**Displayname:** NEXT!  
**Technischer Name und Ordner:** `QuestTargets`  
**CF-Projekt:** bestehendes NEXT!, ID 1709717  
**Required Dependency:** `NextConnect` (NEXT! Connect). Bestehende optionale QuestieDB-Datenoption und notwendige Core-Bibliotheken bleiben; hostbezogene alte OptionalDeps und deren Adapter werden beim 2.0-Cutover entfernt.

Core-Module (Zielstruktur, genaue Dateinamen sind Implementierungsvorschlag):

- `Core/TargetEngine.lua`: kanonischer Kandidatenpool, gemeinsame Zielpriorisierung, Gruppierung und Deduplizierung, Scope-/Kontextlogik, Fallbacks.
- `Core/TargetSources.lua`: Registry aller Quellen (intern und extern), stabile IDs, Quellenrevision, Besitz, Snapshot/Invalidate, Abonnements, Servicegrenzen.
- `Core/QuestSources.lua` / bestehende `Database`, `Resolvers`, `Scanner`, `Proximity`: Bootstrapping, Questlog, QuestieDB-Abstraktion, gelernte Beobachtung, Namensauflösung, Spawninformationen, zonale Caches.
- `Core/Actions.lua` / `MasterMacro.lua`: zentrale Aktionspläne und sichere Ausführung, Makroownership, dedizierte Scope-Bindings, Legacy-Routing, Scope-Aktionsregister, Klickresultat/Feedback, Ping/Marker.
- `Core/Lifecycle.lua`: Login-/SV-/Combat-/Map-/Event-Management, gemeinsame Refresh-Warteschlange und Revisionskontrolle. Kein separater Scan-Ticker pro Plugin.
- `UI/`: Standard-Master, Buttons, Fokus, Questfenster, TargetPicker, Gamepad, native und Bartender-unabhängige Launchers, My Targets, UI-Fabrik und sichere Overlay-Grundlage. UI-Basiseinstellungen, Locale, Tutorial, Patchnotes, Minimap, Feedback.
- `API.lua`: schmale, explizit veröffentlichte versionierte Verträge für Connect und externe Entwickler; keine privaten Frame-/DB-Interna.

Core verantwortet die einheitliche Targeting-Erfahrung als obligatorisches Basispaar mit Connect. Ohne kompatibles Connect wird Core nicht aktiviert; mit Connect und null Plugins funktionieren normaler Quest-/Fokus-Button und My Targets. Externe Hostquellen können Basisdaten ergänzen, nicht die Existenz des nativen Questresolvers bestimmen. Core registriert seine Engine und native Quellen über die notwendigen Connect-Lifecycle-/Registry-Dienste, besitzt aber selbst Zielverarbeitung und sichere Aktionen.

### 4.3 LEVEL 3 – Einzelne Integration Plugins

**Beispiel:** NEXT! for RestedXP, `NextRestedXP/NextRestedXP.toc`.  
**Required Dependencies:** `QuestTargets, NextConnect` (Connect auch transitiv über Core erforderlich; direkte Deklaration für klare API- und Paketanforderungen).  
**Funktionale Voraussetzung:** installierter und in der relevanten Version unterstützter Host, z. B. `RXPGuides`.

Jedes Plugin kapselt genau eine externe Addon-Familie und, wenn nötig, deren technischen Varianten. Es übersetzt Host-Daten/-Ereignisse zu einer deklarativen Quelle oder einem UI-Beitrag. Mindestens:

```text
NextRestedXP/
├── NextRestedXP.toc
├── Init.lua                   # Registrierung & Identität
├── HostAdapter.lua            # host-spezifische API / Datenübersetzung
├── Settings.lua               # optionale deklarative Settings
├── Locale.lua                 # eigene UI-Texte, optional
├── OverlayAdapter.lua         # nur für UI-/Tracker-Host notwendig
├── GazetteProvider.lua        # falls eigenes Gazette-Release unterstützt
├── README.md
└── LICENSE / erforderliche NOTICE-Angaben
```

Ein Plugin darf nur seine eigenen, notwendigen Hostevents und Frames beobachten. Es nutzt Connect zur Verwaltung sowie Core für sichere Aktionen; kein eigenes `TargetUnit`, keine direkten Macro-/Binding-Writes, keine fremden SavedVariables-Schreibzugriffe und keine versteckte zweite Engine. Host-internes Wissen (API-Felder, Flavor-Version, Frame-Recycling, Guide-Format) gehört ausschließlich hierher, soweit es nicht sinnvoll als allgemeiner Helfer modelliert werden kann.

Connect kann mehrere Capabilities eines Plugins verwalten (z. B. TargetSource und TrackerOverlay). Dennoch besitzt eine Integration nur einen eindeutigen `logicalSourceId` bzw. mehrere ausdrücklich deklarierte, unterscheidbare Quellen; keine zwei praktischen Duplikate.

---

## 5. Vollständiger Plugin-Katalog und Abhängigkeitsmodell

### 5.1 Katalog zum Analysestand

Im Release v1.9.18 stehen 20 technische OptionalDeps, auf `main` nach PR #155 sind es 21. QuestieDB bleibt im Core optional. DaylightUI und WoW-Pro haben je zwei technische Einträge für dasselbe Produkt. Der Plan umfasst **18 Plugins** für sieben Guides, sechs Tracker, zwei Rare-Quellen, ItemTree, Bartender4 und Shortest Path Forever. Display-, Ordner- und ID-Namen bleiben Entwürfe. Vor Veröffentlichung Verfügbarkeit, Projekt-IDs, Hostnamen und Namenskollisionen prüfen.

| Typ | Vorgeschlagener Displayname | Laufzeitordner | Bestehende Host-TOC-ID(s) | Bestand / Zielaufgabe |
|---|---|---|---|---|
| Guide | NEXT! for RestedXP | `NextRestedXP` | `RXPGuides` | Guide-Schritt, Zielnamen/Prioritätshints; extrahierter Host-Teil aus RestedXP.lua |
| Guide | NEXT! for Polestar | `NextPolestar` | `Polestar` | Host-Schritt, Ziele; derzeit RestedXP.lua |
| Guide | NEXT! for FollowTheArrow | `NextFollowTheArrow` | `FollowTheArrow` | Aktueller Host-Schritt; derzeit RestedXP.lua |
| Guide | NEXT! for Guidelime | `NextGuidelime` | `Guidelime` | Guideziele; derzeit RestedXP.lua |
| Guide | NEXT! for AdventureGuideForever | `NextAdventureGuide` | `AdventureGuideForever` | AdventureGuide.lua |
| Guide | NEXT! for WoW-Pro | `NextWoWPro` | `WoWPro`, `WoWPro_Leveling` | WoWPro.lua; beide Hostvarianten in einem Plugin |
| Guide | NEXT! for OpenXP | `NextOpenXP` | `OpenXP` | OpenXP.lua; Vorschlag Pilot für TargetSource |
| Tracker | NEXT! for Questie | `NextQuestie` | `Questie` | QuestieTracker.lua; QuestieDB bleibt getrennt |
| Tracker | NEXT! for EllesmereUI | `NextEllesmere` | `EllesmereUIQuestTracker` | EllesmereTracker.lua |
| Tracker | NEXT! for FlareUI | `NextFlareUI` | `FlareUI` | FlareUITracker.lua |
| Tracker | NEXT! for OneMoreQuest | `NextOneMoreQuest` | `OneMoreQuest` | OneMoreQuestTracker.lua |
| Tracker | NEXT! for DaylightUI | `NextDaylightUI` | `DaylightUI`, `DaylightUI_Quests` | DaylightUITracker.lua; kein zweites Alias-Plugin |
| Tracker | NEXT! for Queston | `NextQueston` | `QuestonForever` | QuestonTracker.lua |
| Rare | NEXT! for RareScanner | `NextRareScanner` | `RareScanner` | Host-Zieldaten und -Interaktion; RareScanner.lua aufteilen |
| Rare | NEXT! for SilverDragon | `NextSilverDragon` | `SilverDragon` | SilverDragon-Teil aus RareScanner.lua; gleiche Core-Rare-Scope logik |
| Farming | NEXT! for ItemTree | `NextItemTree` | `ItemTree` | Quellen-/Importadapter aus ItemTree.lua; sichere Aktion/Makro in Core |
| UI-Bridge | NEXT! for Bartender4 | `NextBartender4` | `Bartender4` | Host-spezifischer Teil aus PickerLaunchers.lua; als Plugin auslagern oder konkrete Funktionslücke vorab ankündigen (ADR-10) |
| Navigation | NEXT! for Shortest Path Forever | `NextShortestPathForever` | `ShortestPathForever` | WoW Forever. Umschalt-Klick auf einen Questmob im Target Picker übergibt den nächsten bekannten Spawnpunkt. |

**Sonderfälle:**

- `QuestieDB`: grundlegende optionale Datenquelle für natives Quest-Targeting und dessen Resolver/Koordinaten. Kein NEXT! for QuestieDB im empfohlenen Masterdesign. Questie-Tracker-Integration ist davon unabhängig. Nicht in Plugin-ZIP bündeln, insbesondere auf Retail nicht erzwingen. Dokumentiere Client- und Datenprovider-Anforderungen getrennt.
- Addon Gazette: vorhandener Patchnotes-Austausch, kein Target-Provider. Core und veröffentlichte Plugins/Connect können eigene Gazette-Provider und Release-IDs registrieren; kein Connect-Runtime-Zwang für Gazette. Ingame-Patchnotes bleiben sinnvoll und optional austauschbar.
- My Targets: eigenständige Core-Funktion (manuelle Datenquelle). Eine spätere NEXT! Target Studio-Erweiterung kann erweiterte Listen-/Profil-UI anbieten, ohne existierende Listen oder Grundfunktionen aus Core zu entfernen.

### 5.2 Perspektivische Produkte (nicht Teil der zugesagten 2.0-MVP-Funktionen)

| Idee | Zielnutzen | Voraussetzungen |
|---|---|---|
| NEXT! for DungeonJournal / NEXT! Dungeons | Verfügbare Routen-/Pull-Daten, priorisierte Zielgruppen, Rollen- und Marker-Workflows | [Issue #41](https://github.com/simonjacknine/next/issues/41); Host-Identität, öffentliche Daten/API, tatsächliche Routenverfügbarkeit, Secure Actions pro Flavor untersuchen. Nicht unterstellen, dass ein Klick alle Mobs in einem Pull sicher markiert oder nach Markern exakt targetet. |
| NEXT! Target Studio | Erweiterte persönliche Listen, Presets, Import/Export, Prioritätseditor, Farming-Kontexte | Core-eigene Basislisten erhalten, separate neue Daten/Settings und eindeutige Ownership. Umgang mit Importvalidierung definieren. |
| Drittanbieter-Plugins | Unterstützung beliebiger passender Guide-/Quest-/UI-Werkzeuge | Dokumentiertes Connect SDK und Contract-Tests; Capability- und Vertrauensgrenzen beachten. |

Nächste Feature-Erweiterungen sollen bevorzugt als Plugin realisiert werden, wenn sie sich eindeutig auf einen Host beziehen. Ein eigenständiges Produkt ohne Host kann die öffentliche Core-API direkt nutzen; es setzt trotzdem das Basispaar NEXT! + Connect voraus. Keine leeren CurseForge-Projekte für noch nicht funktionsfähige Plugins.

### 5.3 Technische TOC-Regeln (Schema, keine fertigen TOCs)

```toc
# NextConnect/NextConnect.toc — Foundation lädt zuerst
## Title: NEXT! Connect
## SavedVariables: NextConnectDB

# QuestTargets/QuestTargets.toc — bestehende Metadaten/Interfaces erhalten
## Title: Next
## Dependencies: NextConnect
## OptionalDeps: QuestieDB
## SavedVariablesPerCharacter: QuestTargetsDB
## SavedVariables: QuestTargetsNewsDB, QuestTargetsSettingsDB

# NextRestedXP/NextRestedXP.toc
## Title: NEXT! for RestedXP
## Dependencies: QuestTargets, NextConnect
## OptionalDeps: RXPGuides
```

- `## Dependencies` führt dazu, dass die erforderlichen Addons zuerst geladen werden müssen. `OptionalDeps` kontrolliert Ladefolge, wenn ein optionales Addon vorhanden/geladen ist; es installiert keine zusätzlichen Addons und ist kein Ersatz für Feature Detection.
- Connect hat **keine RequiredDeps/OptionalDeps** auf `QuestTargets` oder konkrete Plugins. NEXT! 2.0 startet ohne `NextConnect` nicht. Connect registriert seine APIs vor Core, wartet auf `RegisterEngine`; NEXT! prüft beim Bootstrapping Connect-API und registriert seine Engine, beide werden erst danach betriebsbereit. Die zweifache funktionale Bindung erzeugt keinen Ladezyklus.
- Pre-2.0-Versionen dürfen ihre bisherigen Host-OptionalDeps bis zum Cutover behalten; mit 2.0 werden die ausgelagerten Hostadapter und deren zugehörige OptionalDeps aus Core entfernt. Keine Legacy-Adapter zur Laufzeit in 2.0. Basis-Datenquelle QuestieDB bleibt optional.
- `RXPGuides` ist hier funktional notwendig, aber im Beispiel bewusst optional zur robusten Statusanzeige, auch wenn der Host nicht installiert/deaktiviert ist. Alternative valide Variante: Host als zusätzliche Required Dependency, wenn seine korrekte Identität verfügbar und für alle Plugin-Flavors eindeutig ist. **Standard für NEXT! Plugins:** Host in TOC optional, aktiv erst mit erfolgreicher Host-/Capability-Prüfung. Bei eindeutiger Host-/CF-Relation separat bestimmen, ob Nutzer beim Plugin-Download den Host automatisch erhalten sollen; bei Aliassen, LoD und flavor-begrenzten Varianten nur geprüfte Relation.
- **Offizielle CF-Relationen:** `NEXT! → NEXT! Connect = Required`; `jedes Plugin → NEXT! = Required` und `→ NEXT! Connect = Required`. Kein Rückpfeil von Connect zu NEXT! oder Plugins. Plugins bleiben für Nutzer freiwillig. CF-Hostrelation abhängig vom verifizierten Bedarf; weiterführende Plugins im Connect-Katalog/Beschreibung verlinken; keine gegenseitigen Required-/Optional-Kreisläufe. Transitive CF-Installation und insbesondere Update bestehender NEXT!-Installationen bei neu hinzugekommener Required Relation vor Veröffentlichung in der tatsächlichen App testen. Manuell werden stets die beiden Basis-ZIPs plus freiwillige Plugin-ZIPs installiert.
- Plugin-Interfaces und CF-Flavors aus zugelassener Manifestquelle; TOC-Name entspricht dem Addon-Ordner exakt. Alle technischen IDs und Groß-/Kleinschreibung überprüfen; die Beispiele sind noch kein finaler Runtime-Manifest.

---

## 6. Konkreter Modul- und Dateimigrationsplan

### 6.1 Mapping der aktuellen Runtime-Dateien

| Ausgang unter `QuestTargets/` | Zielinhaber/Umsetzung |
|---|---|
| Core.lua | Core: SafeName/Readable, Questlog, BuildEntries und Targeting; Daten- und Action-Logik intern modularisieren. |
| Database.lua, Resolvers.lua, Scanner.lua, Proximity.lua | Core: ursprüngliche Quest-/QuestieDB- und Beobachtungsauflösung, Spawn-/Zonenfilter, Caching. Private Resolver-Registry bleibt getrennt von öffentlicher Quellenregistry. |
| RestedXP.lua | Core: `rankedEntry`, generische Sync-/MasterAction-/Macro-Logik. Connect: wiederverwendbare Guide-Adapterdienste. Plugins: RestedXP, Polestar, FollowTheArrow, Guidelime getrennt. |
| AdventureGuide.lua, WoWPro.lua, OpenXP.lua | Jeweils Hostadapter-Plugin; Core übernimmt sichere Aktion, Connect gemeinsame Lifecycle-/Guide-Helfer. |
| MasterMacro.lua | Core: Legacy-Next!-Makroownership, native `SyncModule`, ResetMacro, zentraler Dispatch für sämtliche vorhandene/modulare Aktionen. |
| Master.lua | Core: Engine- und Standard-Master-/Fokus-Button/-Layout, Modul-Button-UI via registrierte Aktionen; keine direkten Hostaufrufe. |
| Main.lua | Core: zentraler Startup, Slash-/Macro-Dispatch, lifecycle, Event-Scheduler/Refresh; Plugin-Registry ersetzt harte Referenzen; keine Core-Funktionsgates auf Fremd-Addon. |
| MyTargets.lua | Core: Liste, Import/Editor, persönliche Zielquelle und sichere Aktionszuordnung, bestehende Daten. |
| PickerModel.lua, TargetPicker.lua, PickerDismiss.lua | Core: Standard-Picker, Modell, Sichtbarkeit/Close, Quest-Fokus und generische Beiträge. Connect kann Quellen-/Status-Metadaten beisteuern, keine eigenen parallelen Picker-Daten. |
| ShortestPath.lua | Core behält die Eingabe im Picker, die sichere Makrosteuerung und die Spawnpunktauswahl. Connect vermittelt die registrierte Aktion. Das Plugin prüft den Host und kapselt `JourneyState` und `Navigate`. Direkte Hostaufrufe und die TOC-Abhängigkeit entfallen im Core. |
| PickerLaunchers.lua | Core: native Launcher und gemeinsame Actionbar-Logik; Bartender4-Host-Pfade für `NextBartender4` isolieren; kein hostbezogener Altcode in 2.0, bei fehlendem Plugin Funktionslücke vorab ankündigen. |
| Gamepad.lua, Resize.lua, Bindings.xml, SettingsRows.xml | Core: native Bedienung, Layout, historische Tasten, XML; generische UI-Slots für optionale Beiträge. |
| UI.lua | Core: Questfenster, Standard-Settings, Master-/Picker-UI, generische Slot-/Settingsfabrik; Connect: IntegrationManager, providerbezogene Settings. Plugins: Host-spezifische Labels/Settings. |
| TrackerOverlay.lua | Core: sichere Frame-/Action-Fabrik & Feedback. Connect: hostneutrale Row-/Layout-/Slot-Helfer. Jeder Tracker-Plugin-Adapter: seine Host-Reihenfolge/Geometrie/Events. |
| QuestieTracker.lua, EllesmereTracker.lua, FlareUITracker.lua, OneMoreQuestTracker.lua, DaylightUITracker.lua, QuestonTracker.lua | Je ein Tracker-Plugin, keine doppelte Overlay-Sicherheitslogik. Core-/Connect-Fabrik nutzen, Host-Hooks im Plugin. |
| RareScanner.lua | Core: generische Rare-Scopes/Aktionspläne/Legacy-IDs; Connect: wiederverwendbare Rare-Adapterdienste; zwei separate Hostadapter `NextRareScanner` und `NextSilverDragon`; Karten-/Iconinteraktion sauber trennen. |
| ItemTree.lua | Core: generische Farm-/Import-Aktion und bestehende Macro-/Bindings-IDs; Connect: gemeinsamer Import-/Scope-Vertrag; ItemTree-Plugin: Host-Zielquellen, Host-Views/Optionen. |
| Diagnostics.lua | Core: Engine-/Target-/Macro-/Taintdiagnose; Connect: Plugin-/Hoststatus und error boundaries; Core liest ggf. registrierten Snapshot. |
| Preferences.lua | Core verwaltet bestehende Präferenzen (per char/account inkl. Draft/Migration). Connect verwaltet pluginbezogene Optionsschema, Migrationsprojektion; Plugin deklariert Hostsettings. |
| Locale.lua, Locales/* | Core: gemeinsame Begriffe, Standard-UI; Connect: Integrationsmanager/Katalog; Plugins: Host-Funktionstexte. Bestehende Übersetzungen übernehmen, nicht neu verlieren. |
| Tutorial.lua, SettingsNews.lua, PatchNotesData.lua, PatchNotes.lua, GazetteProvider.lua | Core: Story/Bedienung/News und eigener Gazette-Provider; Connect/Plugins eigene tatsächliche Releaseinformationen. Data Generation pro Produkt. |
| Libs/LibStub, CallbackHandler, LibDataBroker, LibDBIcon | Core für bisherige Minimap-/Broker-Basis; Lizenz/NOTICE erhalten; kein unkontrolliertes doppeltes Einbetten in jedem Plugin. Neue Shared-Lib nur bei echtem Bedarf und Lizenzprüfung. |
| Textures, README.md, QUESTIEDB-NOTICE.md, Lizenz/NOTICE | Assets nach Nutzung/Ownership, Referenzen technischer Pfade erhalten bzw. geprüft migrieren. Runtime-Manifeste korrekt und keine fremden Markenassets ohne Berechtigung kopieren. |

Alle zur Analysezeit im Core-TOC gelisteten Laufzeitmodule sind abgedeckt. Im Implementierungsschritt zusätzlich neue/geänderte Dateien, aktuelle Issues, Tests, XML-/TOC-Loadorder und Assetreferenzen inventarisieren. Kein Verschieben großer UI-/Adapter-Dateien ohne vorherige Trennung von generischem und hostspezifischem Code.

---

## 7. Öffentliche API, Provider-Vertrag und Datenmodell

### 7.1 Getrennte, versionierte Verträge

Diese Spezifikation ist ein Zielvertrag, keine im aktuellen Repo vorhandene API. Funktionsnamen sind zunächst Masterkonzept-Namen (vor SDK-Freeze API-Review). Kein Plugin darf sich auf private Namespaces, globale Fremdtabellen, Layoutinternas oder beliebige Makrotexte verlassen. Connect stellt `NextConnectAPI` zuerst als zwingende Bootstrap-/Framework-Schnittstelle bereit und wartet auf die Engine. Core prüft die Connect-API und registriert `NextAPI` über den Engine-Handshake. Erst dann verwendet Connect die registrierte Core-API für Dienste, die tatsächlich die Engine benötigen; niemals blind während des Connect-Dateiladens.

| Ebene | Vertrag | Verantwortlich für |
|---|---|---|
| `NextAPI` (Core API v1) | TargetSource- und Core-Dienste | Kandidaten, gemeinsame UI-/Aktionsslots, sichere Aktionen, Scheduler, Zustands-Snapshots, Events |
| `NextConnectAPI` (Connect API v1) | Zwingender Bootstrap- und Plugin-/Adapter-Vertrag | RegisterEngine/Readiness, gemeinsame Registry-/Lifecycle-/Diagnosedienste, Pluginregistration, Host-Capability, Status, Subscription/Lifecycle, Invalidate, optionale UI- und Settingsbeiträge |

Release-Versionen (z. B. NEXT! 2.0.0, Connect 1.0.0, Plugin 1.0.0) sind nicht gleich API-Major/Minor. `apiMajor` beschreibt inkompatible Schnittstellenänderungen, `apiMinor` Additionen, `GetCapabilities()` verfügbare optionale Funktionen. APIs werden dokumentiert und durch Contract-Tests abgesichert. Semver numerisch parsen statt Strings lexikografisch vergleichen. Alte Major-Verträge bis dokumentiertem Auslauf unterstützen, alternativ inkompatibles Plugin klar inaktiv schalten. Kein Host-/Core-Codezugriff vor Kompatibilitätsprüfung und eigener Aktivierung.

### 7.2 Core API (Soll)

| Schnittstelle | Konzeptverhalten |
|---|---|
| `GetAPIVersion()` / `GetCapabilities()` | API-Major, -Minor, unterstützte optionale Capabilities; keine geschätzten Flavor-Zusagen. |
| `RegisterTargetSource(id, descriptor)` | Versionierte Beschreibung einer eindeutigen Quelle anmelden; erzeugt opaque Handle/Generation; keine unmittelbare Zielaktion oder Hook-Aktivierung. Validiert Schema & Ownership. |
| `UnregisterTargetSource(handle)` | Nur Eigentümer mit gültigem Handle kann Quelle entfernen; alle zugehörigen Kandidaten, Beiträge und Abos bereinigen, geschützte Änderungen auf sicheren Zeitpunkt verschieben. |
| `InvalidateSource(handle, reason, revision)` | Aktualisierungsbedarf nur für betroffene registrierte Quelle signalisieren; mehrfach eintreffende Events zusammenfassen. Kein direktes Executing. |
| `GetTargetSnapshot(scope)` | Begrenzter defensiver Snapshot normalisierter Ziele und Status/Revision, keine mutierbaren Engine-Tabellen, keine fremden geschützten Units/Frames. |
| `Subscribe(event, callback)` | Definierte Engine-Events (Quelle/Status/Revision, optionale UI-Beiträge). Registrierung gibt Abmeldefunktion zurück; Fehler in Callback isolieren. |
| `RegisterActionContribution(handle, descriptor)` | Deklarativer Scope/Aktions-ID, optional Core-Button/Picker-Slot. Core entscheidet ob/wie sichere Aktion zulässig ist. Keine willkürlichen Macro-/Scriptstrings. |
| `RegisterUIContribution(handle, descriptor)` | Deklarative status-/option-/row-/UI-Slots; Core-Fabrik verwaltet geschützte Frames. Connect kann eigene ungeschützte UI hosten. |
| `GetIntegrationStatus()` / Statusbeitrag | Engine-/Integrationsdiagnose über registriertes Connect-Interface. Core validiert Pflichtkompatibilität vor Aktivierung. |

Source-Descriptor: dauerhaft eindeutige ID, `logicalSourceId` (Übernahme-/Konfliktidentität), angegebene API-Version, Scope/Capabilities, `GetSnapshot(context)`, Status/Verfügbarkeitsvertrag, Lifecycle-/Subscription-Handles und optionale Settings-/UI-Deskriptoren. Core initiiert Aufrufe kontrolliert; Handles sind nicht frei fälschbarer Ersatz für Engine-Sicherheitsregeln. Externe Entwickler können einfache Quellen direkt über Core anmelden; offizielle Hosts werden nach der Migration über Connect angeschlossen. Direkter Core-Zugriff auf öffentliche Methoden bleibt zulässig, wenn Connect-Adapterdienste nicht separat aufgerufen werden müssen; Connect bleibt Pflichtabhängigkeit des Core.

### 7.3 Connect API (Soll)

| Schnittstelle | Konzeptverhalten |
|---|---|
| `GetAPIVersion()` / `GetCapabilities()` | Connect-API-Vertrag und bereits registrierte Engine-Capabilities; vor Engine-Registrierung keine Core-Capability vortäuschen. |
| `RegisterEngine(engineDescriptor)` / `GetEngineStatus()` | Core meldet seine API und kompatible Version/Capabilities an Connect an; Connect validiert und liefert Status `WAITING_CORE`, `INCOMPATIBLE`, `READY`. Keine protected Aktion; eine aktive Engine-Registrierung pro Session. Core und Provider-Aktivierung nur nach erfolgreichem Handshake. |
| `RegisterPlugin(metadata, adapter)` | Eindeutiges Paket und logische Quelle(n) registrieren, kompatible Capabilities/Host prüfen; Handle zurückgeben; idempotente Registrierung oder nachvollziehbarer Konflikt. |
| `UnregisterPlugin(handle)` | Host-Lifecycle, Observer, Core-Source(s), UI und Abos freigeben, sofern sicher; queued work per Generation invalidieren. |
| `Invalidate(handle, reason)` | Ziel-/Layout-/Status-Update signalisieren; über ProviderBridge unterscheiden, was tatsächlich neu berechnet werden muss. |
| `GetPluginStatus(id)` / `GetPluginSnapshot()` | Nur lesende Status-/Versions-/Capability- und begrenzte Diagnosesnapshots. |
| `GetPluginSettings(handle)` / `UpdatePluginSetting(handle, key, value)` | Ausschließlich validierte, eigene namespaced Optionen; expliziter Scope, keine fremden SV-Zugriffe. |
| `Subscribe(event, handler)` | Deklarierte Abonnements mit Token/Unsubscribe. Einmalig registrieren, lifecyclegebunden freigeben. |

Ein minimaler Adapter enthält `IsAvailable(context)`, `GetSnapshot(context)`, optional `OnEnable(context)`, `OnDisable()` und optionale UI-/Settings-Descriptor-Funktionen. Hostevents dürfen ausschließlich eigene Daten invalidieren oder einen erlaubten Status-/Layoutbeitrag ändern. Falls Host-Hooks verwendet werden, hält Connect die Lebenszyklus-/Ownership-Verwaltung; das tatsächliche Host-API-Mapping ist Aufgabe des Plugins. Die Adapter-Funktionen dürfen nicht selbst geschützte Targets setzen oder unkontrolliert Timer starten.

**Beispiel – rein illustratives Lua-Schema, keine produktionsfertige Implementierung:**

```lua
local api = _G.NextConnectAPI
if type(api) ~= "table" or api.apiMajor ~= 1 then
    return -- kein direkter Hostzugriff und keine eigenen Core-Aktionen
end

local handle, reason = api.RegisterPlugin({
    id = "jacknine.next.restedxp",
    logicalSourceId = "guide:restedxp",
    version = "1.0.0",
    apiMajor = 1,
    minApiMinor = 0,
    upstream = { "RXPGuides" },
    capabilities = { "targetSource" },
    -- Flavor- und Hostversionen erst nach expliziter Prüfung deklarieren.
}, {
    IsAvailable = IsRestedXPAvailable,  -- Host-spezifische Funktion
    GetSnapshot = GetRestedXPTargetSnapshot,
    OnEnable = EnableAdapter,          -- eigene Eventabos anmelden
    OnDisable = DisableAdapter,        -- generation-bound Cleanup
})

-- Nur der relevante Host-Event ruft nach erfolgreicher Registrierung auf:
-- api.Invalidate(handle, "guide_step_changed")
-- kein selbstständiges Anvisieren / Makro-Editieren!
```

Die Plugin-Metadaten dürfen früh registriert werden, aber Gameplay-Dispatch setzt kompatible registrierte Engine, Host und erforderliche Readiness voraus. In der Realisierung werden alle undefinierten Beispiel-Funktionen implementiert und gegen die passende Hostversion geprüft. Das Originalprojekt darf nicht dadurch neue globale Namen oder TOC-Reihenfolgen unkontrolliert überschreiben; globales API-Objekt einmalig anlegen, Versionskollision erkennen. Keine Pluginregistrierung löst vorm Login bereits Gameplay-Scans aus.

### 7.4 Verträge, IDs und Capabilities

- **Plugin-ID:** dauerhaft, im Namespace des Entwicklers, z. B. `jacknine.next.restedxp`; Produktname, CF-ID oder Versionsnummer nicht als einzige ID verwenden.
- **Logical Source ID:** funktionaler Quellenschlüssel (z. B. `guide:restedxp`, `tracker:questie`, `rare:rarescanner`), historische Legacy-Daten und neues Plugin benutzen dieselbe logische Identität für Settings/Bindungs-Migration. Alias-Ordner desselben Hosts erzeugen nicht automatisch zwei Provider.
- **Lifecycle Handle:** generation-bound Eigentumsnachweis; späte Rückrufe alter Registrierungen ignorieren. Registrierung erneut beim Reload deterministisch. Wiederholte Registration darf nicht weitere Events/Frames/Hooks erzeugen.
- **Capabilities:** zunächst `targetSource`, `guideSource`, `trackerOverlay`, `rareSource`, `farmSource`, `launcherBridge`, als Vorschlag für E02 `navigation`, optional `settingsContribution`, `diagnostics` und zukünftig `dungeonContext`. Engine entscheidet, welche davon tatsächlich unterstützt werden; Plugins sollen nicht zwingend Capabilities annehmen, nur weil die Versionsnummer ähnlich ist. Capabilities in SDK eindeutig definieren, keine uneingeschränkte Self-Declaration von sicheren Aktionen.
- **Upstream Host:** technische ID(s), Feature-/Versionsprüfung, getestete Flavors, tatsächliche verfügbare API; fremde private Interna ausdrücklich kennzeichnen, keine leere Liste aufgrund ungeprüfter Rückgaben.
- **Konflikt:** Registry meldet doppelte logische Quelle; im optionalen Pre-2.0-Entwicklungstest kann ein validiertes Plugin einen alten Adapter exklusiv übernehmen. In 2.0 gibt es keine produktiven Legacy-Adapter. Bei konkurrierenden Drittanbietern explizite Nutzerauswahl/manifestierte Priorität, keine stillschweigende Überschreibung; keine fremden IDs übernehmen.

### 7.5 Normalisierte Provider-Daten

Ziel-Snapshot (Schema-Entwurf, Lua-Tabellen und keine externen Netzwerkdaten):

```lua
{
    status = "ready", -- ready | waiting | unavailable | unsupported | degraded | error
    revision = 42,   -- monoton innerhalb registrierter Generation
    candidates = {
        {
            targetName = "Example NPC",  -- clientlokalisierter lesbarer Name
            entityKind = "mob",           -- npc | mob; nur anvisierbare Entitäten
            intent = "kill",              -- kill | interact | turnin | farm | rare | route-pull
            scope = "guide",              -- quest | focus | guide | rare | farm | personal | dungeon
            npcID = 12345,                 -- optionaler Daten-ID-Hinweis, keine Live-Unit-Adresse
            questID = nil,                  -- optional
            priorityHint = "primary",    -- begrenzte deklarative Kategorie
            mapID = nil,                    -- optional, validiert
            knownSpawns = nil,              -- optionale bekannte Kartenkoordinaten, niemals Live-Versprechen
            detail = "Current guide step", -- optionaler nicht ausführbarer Labeltext
        },
    },
}
```

`sourceId`, Ownership, Generation, Zeit/Revision und Provenienz weist Core/Connect zu. Kandidaten werden nicht aus mutable Hosttabellen referenziert, sondern als begrenzter Snapshot übernommen. Die Engine besitzt den finalen Rang. Optional `questID`, `npcID`, Host-Metadaten dürfen nur nach Lesbarkeits-/Typ-/Flavorprüfung verwendet werden; kein Speichern oder Vergleich geschützter/secret Werte. Keine freien Executables, keine Makrotexte, keine geschützten Framehandles im Datenvertrag.

**Semantik:** Nur `ready` mit `candidates={}` ist ein erfolgreiches, gültig leeres Ergebnis. `waiting`, `unavailable`, `error` oder veraltete Revision sind keine gültigen leeren Ergebnisse. Bei fehlerhafter/abgelaufener Quelle dürfen alte Kandidaten nicht unbesehen in neu vorbereitete Aktionspläne gelangen. Im Combat können bereits vorbereitete sichere Aktionen bis zum zulässigen Refresh bestehen; UI kennzeichnet pending oder veralteten Status, Core entscheidet sicheren Umgang. Revisions- und Generation-Guards verhindern verspätete Events nach Disable/Handoff.

### 7.6 Validierung, Ranking und Provenienz

1. Provider-Ausgabe auf Schema, Lesbarkeit, Typen, endliche Zahlen, begrenzte Listen/Längen/Mengen/Revisionen und unterstützte Scopes prüfen. Namen über bestehende `Core.SafeName`, `Core.NameKey`, `Core.Readable` verarbeiten; Zeilenumbrüche, Steuerzeichen und Slash-/Macro-Injection blockieren. UTF-8/Clientsprache nicht beschädigen.
2. Stabile Daten zum Kandidaten ableiten; NPC-ID/Quest-ID als optionale Datenprovenienz. Namensgleiche NPC-Exemplare bleiben nur soweit die Client-API sie unterscheiden kann, unterscheidbar. Nicht zielbare Weltobjekte nicht als NPC ausgeben.
3. Quelle, Kontext, intent, Status und bestätigte Positionen erhalten; deduplizieren, ohne mehrere Gründe zu verlieren, warum dasselbe Ziel relevant ist. Kein Last-Writer-Wins-Ranking.
4. Zunächst Prioritäts-/Fallback-Verhalten von 1.9.x mittels Golden Fixtures replizieren: native Questziele, bereite Abgabeziele, Fokus, aktive Guidequelle(n), Rare, Farming, My Targets und bestehende Optionskombinationen. Keine neue Prioritätsstrategie als Nebenwirkung des Architekturumbaus. Danach optional bewusst konfigurierbare Prioritäten mit definierten Defaults.
5. Core entscheidet Scope und Aktionsplan; dedizierte Rare-/Farm-/Guide-/Fokus-Slots dürfen nicht bei fehlender Quelle versehentlich einen anderen Zieltyp wählen, wenn das bestehende Produktverhalten keinen solchen Fallback vorsieht.
6. Sichtbare Ziel- und Statusinformationen, Plugin-Provenienz und userseitige Priority-Hints an UI als lesenden Snapshot liefern. Nur geänderte Revisionen aktualisieren. Bei veralteten Kartendaten nicht garantieren, dass die tatsächlich nächste lebende Einheit gewählt wird.

---

## 8. Lebenszyklus, Fehlergrenzen, Leistung und Secure Actions

### 8.1 Initialisierung und Lifecycle-Zustände

```text
Connect geladen / öffentliche ConnectAPI verfügbar
   └─ Ladephase: Connect-SavedVariables / Registry / WAITING_CORE
      └─ Core lädt (TOC Required: NextConnect), prüft Connect API
         └─ RegisterEngine: gemeinsamer Capability-Handshake
            ├─ INCOMPATIBLE → Core/Plugins sicher inaktiv
            └─ READY → Core/Connect bereit; Plugins registrieren Descriptor
               ├─ WAITING_LOGIN / WAITING_UPSTREAM / COMPATIBILITY_CHECK
               ├─ ACTIVE (sicherer Aktivierungszeitpunkt)
               ├─ UNSUPPORTED / MISSING_HOST / USER_DISABLED / PAUSED
               └─ DEGRADED / ERROR / QUARANTINED
ACTIVE → Invalidate → neue validierte Revision → Core Snapshot
ACTIVE → Disable/Error → CLEANUP bzw. PENDING_COMBAT → inaktiv
```

Praktische Anforderungen:

- Connect stellt Bootstrap/Registry früh bereit, ohne Core aufzurufen. Ohne Engine `WAITING_CORE`: keine Ziel- oder Secure-Aktion, keine unnötigen Hosts/Ticker, verständliche Installations-/Kompatibilitätsdiagnose. Core lädt erst mit Connect, prüft dessen API und registriert `NextAPI`; bei echter Versionsinkompatibilität kontrollierter Nichtstart, nie unvollständiges Targeting vorgeben.
- Beide Module lesen eigene SavedVariables erst zum passenden `ADDON_LOADED`; vorhandene `PLAYER_LOGIN`-Gates für Scans/UI/`C_Timer` und strengere `DataReady()`-Checks für Macro-Writes beibehalten. Gemeinsamer Engine-Handshake vor spielrelevanten Aktionen. Plugin darf früh einen Descriptor anmelden, aber nicht vor kompletter Readiness aktiv werden.
- TOC sichert `Connect → Core → Plugins` Ladefolge. Externer Host kann vor oder nach dem Plugin geladen, deaktiviert, inkompatibel oder Load-on-Demand sein. Echte Hostevents/Capability-Ready verwenden, Late Load und `/reload` auch im Kampf beachten. Alte Adapter sind in 2.0 aus dem Runtimepaket entfernt.
- Plugin aktiviert erst nach kompatibler Core-/Connect-API, Hostverfügbarkeit und Nutzereinstellung. Unbenutzte Plugins erzeugen keine leeren Makros, keinen unnötigen Scanner, keine Hook-Kaskaden und keine sichtbaren toten Controls.
- Pause/Disable/Deinstallation entfernt Quelle aus neuem Aktionsplan und UI, räumt eigene Subs/Frames/Timer auf. Unvermeidbare dauerhaft installierte Host-Hooks werden mit aktiver Eigentümer-/Generation-Freigabe passiv. Zeige pending combat oder Reload erforderlich, wenn nicht sofort sicher abschaltbar. Kein Versprechen echten dynamischen WoW-Code-Unloadings und kein Legacy-Fallback.
- Null Plugins = obligatorisches Basispaar mit allen nativen Funktionen, keine zusätzlichen Host-Targetscans. Connect bleibt Manager und deaktiviert nur die jeweilige Quelle bei Fehler. Zustandsübergänge zentral testbar.

### 8.2 Fehlerbehandlung und Quarantäne

RareScanner-Zwischenfall (gemeldet im Dezember 2026) illustriert die Bedeutung von kontrollierten Host-Schnittstellen. Dateitrennung allein isoliert keine Laufzeitfehler, da alle WoW-Lua-Addons in derselben VM laufen.

- Vor Hostaufruf genaue API und Rückgabestruktur der betroffenen Version prüfen, optional API bevorzugen; private Adapter isolieren, Versionsbereich, geforderte Fähigkeiten und Rückfall dokumentieren.
- Eng begrenztes `pcall` für riskante externe Zugriffe, Fehlerschlüssel und Context erfassen; zusätzliche Schutzgrenze um Adapter-Dispatch verhindert, dass ein einzelner Lua-Fehler die gesamte Refresh-Kette abbricht. Fehler nicht still als leere gültige Zielmenge behandeln.
- Fehlgeschlagene Area-/Map-/Spawn-/Host-Lookups nicht negativ cachen, sofern Voraussetzungen fehlen oder Daten erst später verfügbar sind. Gezielte Events, begrenzter Backoff und Retry, keine unbegrenzte Sofort-Retry-Schleife.
- Bei wiederholten Fehlern einen betroffenen Provider in `QUARANTINED` versetzen, Beitrag aus neuen Plänen entfernen, Status/Fehler in Connect anzeigen. Keine Flut von Popups/Chatmessages. Nutzer kann nach Host-/Pluginupdate kontrolliert neu aktivieren. Schwellenwerte/Budgets im PoC messen und dokumentieren; keine willkürlichen veröffentlichten Leistungsversprechen.
- In 2.0 bedeutet fehlendes/inkompatibles/fehlerhaftes Plugin: betroffene Integration inaktiv/quarantänisiert, aktive Quellen arbeiten weiter. Kein erneutes Aktivieren eines ausgelagerten Altadapters. In Pre-2.0-Entwicklungstests darf Handoff/Rollback überprüft werden; in Produktion erfolgt Rollback nur auf ein dokumentiertes früheres Paketset.
- `pcall` schützt nicht vor nicht terminierenden Funktionen oder schweren Sync-Operationen. Keine beliebig großen synchronen Host-DB-Scans, Begrenzung/gestaffelte Arbeit auf eigener Datenkopie, kleine Hostabfragen, kooperative Time-Budgets. Keine Behauptung einer echten Prozess-Sandbox oder vollständigen Schutzes gegen beliebig fehlerhafte/maliziöse Fremdaddons.

### 8.3 Gemeinsamer Scheduler und Leistung

- Ein zentraler Core-Refresh-/Scan-Scheduler orchestriert Questlog/Zone/Hostquellen; Connect markiert dirty/revision/reason und nutzt zentrale Budgetierung. Bereits bestehende Tick-/Eventpfade in Main auf tatsächlichen Bedarf analysieren, nutzen oder gezielt ersetzen, statt pro Plugin neue permanente `OnUpdate`/Ticker einzuführen.
- Coalescing pro Quelle; gleichzeitige Events zusammenfassen, valide Resultate cachen, gezielt invalidieren. Eine Generation/in-flight-Arbeit pro individueller Quelle. Keine vollumfänglichen DB-/Makro-Neuberechnungen für reine Layoutänderungen, Drag oder Scroll.
- Bei unveränderten Daten keine neugenerierten Frames, Listen, Macro-Text, Snapshot-Events und vermeidbare Tabellenallokation. Getrennte Revisionen für Zieldaten, Layout, Settings und registrierte Quellen.
- Sichtbare Tracker müssen Position/Row-Ziel/Tooltip/Fokus im selben Frame aktualisieren; relevante Host-Callbacks beobachten. Ticker nur als begründete begrenzte Ergänzung während tatsächlicher Drag-Bewegung/erforderlicher temporärer Aufgaben, außerhalb nicht dauerhaft.
- Grenzen definieren und messen: Kandidaten/Scope, Cacheeinträge, Snapshotgrößen, Error-History, höchstens notwendige Subscriptions, maximaler Retry-Aufwand, Makrolänge und reale clientabhängige Slots; bei großen Listen kontrollierte Pagination analog Bestand.
- Messszenarien vor/nach Umbau: Idle (1.9.x Baseline, 2.0 Basispaar ohne Plugins, ein Plugin, alle kompatiblen Plugins), Zonewechsel, volle Questlisten, Guide-Step, Rare-Karte, ItemTree-Import, Klick, Picker, Scroll/Drag, Kampfende. Metriken: CPU-Zeit/Peak, Speicher, Anzahl/Zeiten Refresh, Ticker/Hooks/Frames, Makros, Reaktionslatenz, Logs. Baseline und Regessionsgrenze vor Freigabe mit Messprotokoll definieren. Keine pauschale Behauptung, mehrere Addons seien automatisch schneller. Gesonderte Messungen je Flavor, Host-Version und installierter Kombination.

### 8.4 Geschützte Aktionen, Macro-Editor und Taint-Invarianten

Die jeweils aktuelle `AGENTS.md` des betreffenden Produkt-Repositories ist Teil dieses Masterkonzepts; die verbindliche Zielregel für WoWHated MCP steht in ADR-12. Für neue Repositories gilt die Vorlage in §11.7. Die bisherigen Sicherheits-/Runtime-Regeln bleiben bestehen:

- Alle echten geschützten Ziel-/Macro-/Binding-Aktionen bleiben in Core und nur im von WoW erlaubten Umfang. Hardwareaktionen/korrekt vorbereitete Secure Buttons, keine neue autonome Ausführung durch Events oder Timer.
- `InCombatLockdown()` vor unsicheren Macro-Edits, geschützten Frame-/Attributänderungen und Binding-Mutationen; während Combat vorbereitete Aktionen im zulässigen Umfang nutzen. Änderungen nach `PLAYER_REGEN_ENABLED` mit aktueller Revision/Row-Identität neu bewerten, nicht ungeprüft alte Makros nachziehen. Secret-/restricted-Werte mit `Core.Readable` prüfen; Feature-Detection nach Client.
- Macroeditor geöffnet → keine Macro-Writes, keine Ausnahmen für Reset/Slash. Nach Schließen Vorgang neu berechnen. Slotlimits aus aktuellem Client, Ownership prüfen; erfolgreiche Erstellung/Readback statt voreiligem Setup-Latch; eigene UPDATE_MACROS-Rekursion vermeiden; gelöschte Nutzermakros nicht eigenmächtig sofort neu anlegen.
- Keine ungeprüften Schreibzugriffe oder custom fields auf Blizzard-/Hostframes; bevorzugt UIParent-geparentete Overlays, stabile Position relativ zu Host. Taint-Schutz, sichere Combat-Hide-Strategie, Fresh Bind nach Kampf. Row-Reuse, Tabwechsel, Scale, native/Addon-Actionbar Paging, Stance, Vehicle, Possess, Override und Gamepad-Flavors prüfen. Geschützte Trigger nicht durch freie Plugin-Attributmanipulation vermehren.
- Sichere Row-Bindings: stable row/quest-ID, Tooltip/Fokus/Klickziel gemeinsam aktualisieren, Host-Geometrie genau berechnen, Viewport/Clipping, Scroll, Drag, Frame-Recycling und effektive Scales; nil/0-Werte absichern. Observer für Layout statt breitflächiger SecureHandler-Wraps. Revalidate vor Ausführung. Restricted snippets und FrameRefs mit nil-Guards.
- Taint-/Performance-Evidenz trennen: Quellcodeprüfung, WoWHated MCP, statisches Lint/Mock-Tests können Live-Client-Fehler nicht ausschließen. Keine pauschalen Aussagen „taint-free“ oder „vollständig behoben“ ohne konkrete Ingame-Testfälle.

### 8.5 Sicherheits- und Datenschutzgrenzen

Keine Netzwerkanfragen im Spiel, keine Telemetrie/Übertragung von Spielerprofilen oder Logs durch Core/Connect. Diagnose bleibt lokal, begrenzt und nur bewusst kopierbar/exportierbar durch Nutzer. Keine personenbezogenen Informationen erzwingen, keine Geheimnisse/Tokens in Repo, Paket oder Logs. Plugins können beliebigen Lua-Code besitzen; Registry/Validate ist ein Qualitätsvertrag, keine echte Sandbox. Offizielle Plugins werden code-reviewed, externe Projekte nicht automatisch installiert, als offiziell verifiziert oder vertrauenswürdig dargestellt. Lizenzen und fremde Code-/API-Nutzungsrechte vor Übernahme klären.

---

## 9. Bedienoberfläche und Nutzerszenarien

### 9.1 Integration Manager in NEXT!

Vorgeschlagener Ort: native NEXT!-Einstellungen → **Integrations**. Mit dem obligatorischen Connect erhält der Nutzer ein einheitliches Dashboard. Ohne Connect lädt NEXT! 2.0 nicht; erkläre die fehlende Pflichtabhängigkeit in der AddOn-Liste/Installationsanleitung statt eines nicht ausführbaren NEXT!-Einstellungsdialogs. Core stellt generische UI-Slots bereit; Connect rendert Integrationseinträge, Plugin liefert notwendige Host-/Option-Metadaten. Keine zusätzliche permanente Actionbar pro Plugin.

```text
NEXT! → Integrations                                   Engine: ready
NEXT! Connect: 1.0.0                                  Connect: ready

Guides
  RestedXP          Active · Plugin 1.0.0 · RXPGuides [Manage] [Disable]
  OpenXP            Host missing                      [How to install]
  Polestar          Not installed                     [Project link]
Trackers
  Questie           Not installed                     [Install guide]
Rares
  RareScanner       Incompatible host                  [Details] [Support]
  SilverDragon      Disabled                           [Enable]
Farming
  ItemTree          Pending until combat ends          [Details]
```

Die UI ist ein Konzept, kein bereits getesteter Screenshot. Angezeigte Informationen nur wenn real verfügbar: Name, Projektlink (copyable), offizieller/extern gelisteter Anbieter, Plugin-/Host-/Core-/Connect-Version, unterstützter Flavor, Status/Grund, aktive Quelle/Ownership, Anzahl validierter Ziele, Zeitpunkt letzte Aktualisierung, optionale Einstellungen, ggf. eindeutige Fehlerdiagnose. Nicht installierte Projekte aus statischem lokalen Katalog (keine HTTP-Abfrage); keine Ingame-Installation/Browseröffnung vortäuschen. Links dürfen erst auf tatsächliche CF-Projekte zeigen, nachdem diese existieren. Nicht verfügbare geplante Plugins als geplant oder gar nicht anzeigen.

### 9.2 Rollen und Zustände sichtbar

| Nutzerstatus | Anzuzeigende Aktion/Hilfe |
|---|---|
| NEXT! ohne Connect | WoW verweigert das Laden aufgrund fehlender Required Dependency. Connect installieren/aktivieren; keine Targeting-/UI-Funktion von NEXT! vortäuschen. |
| Connect ohne NEXT! | `WAITING_CORE`; minimale Statusdiagnose und Installationshinweis, kein Targeting. |
| Core + Connect, kein Plugin | Standard-Master-/Quest-/MyTargets-Bedienung vollständig; Integrationsmanager zeigt „No integrations installed“, passende veröffentlichte Plugins, null zusätzliche Hostquellen. |
| Core + Connect + Plugin aktiv/ready leer | Quellstatus, ggf. „kein aktuelles Ziel“, nicht als Fehler darstellen. |
| Plugin nicht installiert/deaktiviert | Klarer Status; dokumentierter CF-Link bzw. Hinweis zum Aktivieren/Reload. |
| Plugin vorhanden, Host fehlt/deaktiviert | Welche Software benötigt wird, kein Core-Absturz. |
| API/Flavor/Hostversion nicht unterstützt | Kompatibilitätsgrund, sichere Inaktivität; Update-/Supporthinweis, keine falsche Aktivstatusmarkierung. |
| Wechsel 1.9.x → 2.0 | Klarer Hinweis: alte Integration entfernt, entsprechendes Plugin freiwillig installieren; erhaltene Daten/Bindungen werden bei erfolgreicher Pluginaktivierung wieder genutzt. |
| Paused / Quarantined / Error | Begrenzte Fehlerursache, Status, Diagnose kopieren, kontrollierter Retry/Disable. |
| Pending Combat/Reload | Aktion noch nicht ausgeführt; beim sicheren Zeitpunkt oder nach Reload neu validieren. |

Bestehende Standardoptionen, native Tastenbindung, Actionbars, Master Button, Target Picker, Focused Quest Targets, Gamepad-Navigation und My Targets bleiben. Neue Integrationseinstellungen können nach connect/plugin namespace in dieselbe UI eingebettet werden; Core bleibt bei gemeinsamer Leisten-/Feedback-UI verantwortlich. Bei Plugins für reine UI-Brücken keine künstlichen neuen TargetSources erfinden. UI-Beiträge/Controls dürfen nur deklarierte Aktionen auslösen und müssen bei Inaktivität passend deaktiviert oder verborgen werden; keine falsche success-Meldung vor tatsächlichem Zustand.

### 9.3 Konkrete Nutzerprozesse

1. **Neuer casual Spieler:** installiert NEXT! und damit das erforderliche Connect (App-Verhalten vor Freigabe prüfen); lässt optionale externe Guide-Plugins unberührt, nutzt Master Button / Quests / Fokus. Keine Pflichtinstallation weiterer Integrationsplugins.
2. **RestedXP-Nutzer:** installiert `NEXT! for RestedXP`; CF Required-Chain soll nach tatsächlicher App-Prüfung Connect und NEXT! bereitstellen. Host RestedXP anhand tatsächlicher Relation/Anleitung installieren. Nach Login prüft Connect Host-Version; Quelle wird bei gültigem Guide registriert, Master/Picker zeigen die relevanten Ziele gemäß vorhandener Priorität.
3. **Mehrere Plugins:** Questie + RestedXP + RareScanner: unabhängige Adapter mit einem gemeinsamen Core-Zustand, native und externe Quellaktionen konsistent. Optionale Plugins und Prioritäten individuell ein-/ausschaltbar; keine doppelte Zielverarbeitung oder mehrfach angelegten Makros.
4. **Bestandsnutzer 1.9.x:** erhält in einer Pre-2.0-Version eine ausdrückliche Ankündigung mit Auslagerungsliste und Installationsanleitung. Mit 2.0 muss Connect installiert sein; alte Hostintegration ist ohne jeweiliges Plugin **nicht mehr verfügbar**. Einstellungen, Bindings und persönliche Daten bleiben; nach freiwilliger Plugininstallation reaktiviere die entsprechende Quelle über die Migration. Keine Legacy-Adapter in 2.0.
5. **Störung eines Hosts:** betroffene Integration suspendiert/quarantänisiert, übrige Quellen und Basis weiter nutzbar, nachvollziehbarer Grund in Manager/Feedbackdiagnose.
6. **Manuelle Installation & Updates:** Spiel schließen; zwingend beide Basisordner `NextConnect` und `QuestTargets` sowie gewünschte Pluginordner aus den jeweiligen ZIPs installieren/ersetzen. Keine zwei Pakete überschreiben denselben technischen Ordner. Save-Daten nicht voreilig löschen; bei Plugin-only-Update Core-/Connect-Version und Kompatibilitätsstatus prüfen.

---

## 10. Einstellungen, SavedVariables, Macro- und Binding-Kompatibilität

### 10.1 Ownership und permanente IDs

| Bestand | Regel für 2.0 |
|---|---|
| Ordner `QuestTargets` / TOC | Unverändert. Kein Rebrand auf neuen technischen Ordner, der Bindings/Settings-Verlust auslöst. |
| `QuestTargetsDB` (char) | Erhalten: u. a. persönliche Daten, Legacy-Felder, Charaktersettings, learned targets und vorhandene Macro-/Binding-Zuordnungen. Scope genau prüfen. |
| `QuestTargetsSettingsDB` (account) | Erhalten: bisherige Präferenzschema, opt-in Account-Sharing, Draft/Legacy-Mechanik; Owner Core, alte Daten nicht destruktiv überschreiben. |
| `QuestTargetsNewsDB` | Core-News/Versionzustand erhalten; Connect/Plugins eigene News-/Projektidentität nur bei tatsächlichem Bedarf. |
| `NextConnectDB` (neu, Vorschlag) | Manager-/Pluginstatusoptionen, Priorität, bewusstes En-/Disablement, API-/Schema-Migration; accountweiter Scope nur wo korrekt. Plugin-/char-spezifische SV ggf. eigener dokumentierter Scope. |
| `NextPlugin...DB` (nur wenn erforderlich) | Ausschließlich eigene spezifische Daten. Bevorzugt versionierte Plugin-Namespaces über Connect-Settings-API, statt unkontrolliert viele eigene SV und doppelte Wahrheiten. |

Eine logische Option hat genau einen autoritativen Writer. Gemeinsame visuelle/Targeting-Settings (z. B. Feedback, Marker, Master-Sichtbarkeit/Layout) bleiben Core. Connect verwaltet Provider-Aktivierung/Präferenz/Adapterstatus. Plugin deklariert Host-spezifische Werte, speichert diese in seinem Connect-Namespace oder eigener klar begründeter, versionierter SV (nicht beides parallel). Kein fremdes SV-Objekt direkt editieren. Separate UI-Anzeigen des gleichen Settings verwenden dieselbe autoritative API.

### 10.2 Ausdrückliche Einstellungs-Migration

Aus `Preferences.lua` ermittelbare wichtige bisherige Integrations-Keys (Startinventar, weitere tatsächlich in Code verwendete Keys beim Baseline-Task erfassen):

| Kategorie | Beispiele (bestehende Schlüssel) | Migration |
|---|---|---|
| Guide | `restedXPIntegration`, `polestarIntegration`, `followTheArrowIntegration`, `guidelimeIntegration`, `adventureGuideIntegration`, `wowProIntegration`, `openXPIntegration` | Logische Integration-ID und bisherige Aktivierung/Default-Präferenz beibehalten. |
| Tracker | `questieTrackerButtons`, `ellesmereTrackerButtons`, `flareUITrackerButtons`, `oneMoreQuestTrackerButtons`, `daylightUITrackerButtons`, `questonTrackerButtons`, `ellesmereTrackerOffset`, `questieTrackerOffset` | Sichtbarkeit/Offsets gemäß ursprünglichem Scope, Row-/Button-Verhalten beibehalten; Handoff nur nach aktiver UI-/Hostprüfung. |
| Rare/Farming | `rareScannerZone`, `rareScannerButton`, `rareScannerIntegration`, `itemTreeButton`, `itemTreeIntegration` | Host-/Scope-Verhalten, bisherige Makro- und Buttonoptionen erhalten. RareScanner/SilverDragon-Zuordnung konkret anhand aktueller Logik prüfen; keine falsche automatische Doppelaktivierung. |
| Übergreifend | `masterAllModules`, `hotkeysOnly`, `trackerNearbyOnly`, `targetFeedback` inkl. master/restedXP/itemTree/rare/focus/questList/myTargets/questie/ellesmere | Core-eigene Quell-/Feedbackregeln nicht als konkurrierende Plugin-SavedVariables duplizieren. Historische Labels/Aktionszuordnung erhalten. |
| Core | `myTargetsIntegration`, `myTargetsButton`, `myTargetsCollapsed`, `masterPosition`, `masterOrientation`, `menuScale`, `autoMark`, `autoPing`, `markerIcon`, Fokus-/Hotkey- und UI-Keys u. a. | Keine Extraktion bloß wegen eines Integrationsbegriffs. Native Daten/Option bleiben im Core. |

Explizite Migrationstabelle pro Plugin mit `oldKey`, `newNamespace`, `scope`, Validator, Default-/nil-/false-Semantik, Legacy-Projektion und SchemaVersion. Die vorhandene `Preferences.Load` unterstützt accountweite Migration und Charakter-Drafts; deren bisheriges Wahlrecht und geerbte Einstellungen bleiben gültig. Nicht alles als accountweit migrieren; erst scope- und fieldgenau prüfen. Kein `pairs(app.db)`-Export; bestehender Snapshot-/Schema-Vertrag dient als begrenzte Leseschnittstelle. Keine komplette Duplikation der gesamten Charakter-DB.

Migration läuft idempotent, validiert fehlerhafte/fehlende Werte, synchronisiert zum definierten Zeitpunkt nur den autoritativen Writer. Migration-Stempel erst nach erfolgreicher Initialisierung/Übernahme setzen. Legacy-Werte für Downgrade über klar definierten Read-/Projection-Bridge oder begrenzte Kopie erhalten, kein automatisches Löschen persönlicher Targets/Makroreferenzen. Wird Plugin entfernt oder ein Downgrade vorgenommen, darf ein explizit deaktiviertes Feature nicht plötzlich wieder aktiviert sein. Fixtures für account-/character-scope, Benutzerpräferenz `false` vs `nil`, doppelte Migration, Rückfall und vorhandene benutzerdefinierte Einstellungen erstellen.

### 10.3 Binding- und Macrovertrag

Bestätigte Bindings aus dem aktuellen `Bindings.xml`:

```text
CLICK QuestTargetsMaster:LeftButton
CLICK QuestTargetsFocused:LeftButton
CLICK QuestTargetsItemTree:LeftButton
CLICK QuestTargetsRareScannerMark:LeftButton
CLICK QuestTargetsRestedXPTarget:LeftButton
CLICK QuestTargetsOpenPicker:LeftButton
QUESTTARGETS_TOGGLE_TRACKER
QUESTTARGETS_ADD_CURRENT_TARGET
```

Technische IDs, bestehendes `Next!`-Makro, vorhandene Modulmakros, Buttonnamen, Macroownership und `/qt`-/`/nxt`-Commands/Callback-Routing bleiben rückwärtskompatibel. Neue Aktionen erhalten stabile IDs; Registry mappt vorhandene IDs auf entsprechende Scope-/Quellaktionen bei aktivem Provider. Dedizierte alte Tasten werden nicht ohne Zustimmung neu belegt. Bei fehlender Funktion sichere Inaktivität bzw. exakt dokumentierter bestehender Fallback, nicht willkürlich auf anderen Modus umleiten. Keine Platzhalter-Makros für nicht installierte Plugins; bisherige legitime Nutzer-Makros nicht überschreiben oder löschen. Umbenennung/Versionierung der UI-Labels darf technische IDs nicht ändern, auch im Gamepad-Modus und auf Actionbars. Ownership-Konflikte, vollständige Makroslots, geöffneten Editor und Combat Lockdown wie bisher mit klaren Statusmeldungen behandeln.

---

## 11. Eigenständige GitHub-Repositories, Packaging, Versionierung und Veröffentlichung

### 11.1 Repository-Struktur (Ziel)

**Verbindliche Produktentscheidung (G5/ADR-07):** Jedes von jackNine separat auf CurseForge veröffentlichte Addon hat genau ein eigenes GitHub-Repository. Das bestehende `simonjacknine/next` bleibt Core-Repository, Eigentümer der Masterarchitektur und zentraler Einstieg in die Produktfamilie. Die anderen Produkte werden in ihren eigenen Repositories entwickelt, getestet, versioniert und veröffentlicht. Keine neuen Addon-Repositories werden allein aufgrund dieses Katalogs öffentlich angelegt; dies geschieht bei tatsächlichem Entwicklungsbedarf bzw. vor Veröffentlichung durch den Projektinhaber.

Das [Produktverzeichnis mit Commit-Links](e00/produkte.md) belegt die vorhandenen Repositories. Für Shortest Path Forever ist der Name ein Vorschlag. Die endgültige Zuordnung und Anlage liegen beim Projektinhaber.

| GitHub-Repository | Zugehöriges CurseForge-Addon | Laufzeitordner |
|---|---|---|
| `simonjacknine/next` (bestehend) | NEXT! | `QuestTargets` |
| `simonjacknine/next-connect` | NEXT! Connect | `NextConnect` |
| `simonjacknine/next-for-restedxp` | NEXT! for RestedXP | `NextRestedXP` |
| `simonjacknine/next-for-polestar` | NEXT! for Polestar | `NextPolestar` |
| `simonjacknine/next-for-followthearrow` | NEXT! for FollowTheArrow | `NextFollowTheArrow` |
| `simonjacknine/next-for-guidelime` | NEXT! for Guidelime | `NextGuidelime` |
| `simonjacknine/next-for-adventureguideforever` | NEXT! for AdventureGuideForever | `NextAdventureGuide` |
| `simonjacknine/next-for-wowproguides` | NEXT! for WoW-Pro | `NextWoWPro` |
| `simonjacknine/next-for-openxp` | NEXT! for OpenXP | `NextOpenXP` |
| `simonjacknine/next-for-questie` | NEXT! for Questie | `NextQuestie` |
| `simonjacknine/next-for-ellesmereui` | NEXT! for EllesmereUI | `NextEllesmere` |
| `simonjacknine/next-for-flareui` | NEXT! for FlareUI | `NextFlareUI` |
| `simonjacknine/next-for-onemorequest` | NEXT! for OneMoreQuest | `NextOneMoreQuest` |
| `simonjacknine/next-for-daylightui` | NEXT! for DaylightUI | `NextDaylightUI` |
| `simonjacknine/next-for-questonforever` | NEXT! for Queston | `NextQueston` |
| `simonjacknine/next-for-rarescanner` | NEXT! for RareScanner | `NextRareScanner` |
| `simonjacknine/next-for-silverdragon` | NEXT! for SilverDragon | `NextSilverDragon` |
| `simonjacknine/next-for-itemtree` | NEXT! for ItemTree | `NextItemTree` |
| `simonjacknine/next-for-bartender4` | NEXT! for Bartender4 (falls freigegeben) | `NextBartender4` |
| `simonjacknine/next-for-shortestpathforever` (Vorschlag) | NEXT! for Shortest Path Forever | `NextShortestPathForever` |

Schematische Zielstruktur (jedes Wurzelverzeichnis ist ein **eigenständiges GitHub-Repository**, kein Verzeichnis in einem gemeinsamen Repo):

```text
next/                               # bestehendes GitHub-Repository
├── QuestTargets/                   # bestehender Core-Installationsordner unverändert
│   ├── QuestTargets.toc
│   ├── API.lua
│   ├── Core/ …
│   └── UI/ …
├── docs/architecture/              # Masterkonzept und ADRs
├── docs/sdk/                       # öffentliche API-Verträge, SDK, Kompatibilitätsmatrix
├── tools/                          # bestehende Core-Tools; zentraler Ökosystem-Index
├── tests/                          # Core-, Contract-, Migrations- und Integrationsmatrix
├── AGENTS.md · README.md · LICENSE
└── .github/workflows/ …

next-connect/                       # eigenes GitHub-Repository
├── NextConnect/                    # nur Connect-Runtime (TOC, Lua, Assets)
├── docs/ · tools/ · tests/          # API- und Lifecycle-Tests, eigenes Produktmanifest
├── AGENTS.md · README.md · LICENSE · Changelog
└── .github/workflows/ …

next-for-restedxp/                   # eigenes GitHub-Repository, exemplarisch für jedes Plugin
├── NextRestedXP/                   # ausschließlich dieser Adapter (TOC, Lua, Assets)
├── docs/ · tools/ · tests/          # Host- und Contract-Tests, eigenes Produktmanifest
├── AGENTS.md · README.md · LICENSE · Changelog
└── .github/workflows/ …
```

Jedes Repository besitzt eigene Repository-Regeln, Branch Protection, Lizenz-/NOTICE-Dateien, Issues/PRs, Changelog, Tooling und Build-/Publish-Workflows. Bei neuen Repositories sind `.pkgmeta`, Gazette-Provider-/Changelog-Konvention, automatische CurseForge-Release-Pipeline mit BigWigs Packager und die verbindliche WoWHated-MCP-Regel in `AGENTS.md` ab Anlage Teil des Bootstrap-Templates (§11.7). Wiederverwendbare GitHub-Actions-Workflows, SDK-/Contract-Test-Fixtures und Buildvorlagen werden versioniert (Tag/Commit-SHA fixiert) aus einer gemeinsamen autoritativen Quelle bezogen; ein separates reines Tooling-Repository ist optional und kein CurseForge-Addon. Kein Kopieren der Core-/Connect-Runtime in Plugin-Repositories. Repo-übergreifende Änderungen mit verlinkten Issues/PRs und abgestimmter Kompatibilitätsmatrix koordinieren; kein atomarer Multi-Repository-Commit vorausgesetzt. Entwicklungs-/Migrationsfixtures bleiben privat im Test-/Entwicklungsbereich und gelangen nicht in Runtime-ZIPs. Bestehende Ordner, Mocks und Build-Einstiege kleinschrittig bewahren.

### 11.2 Aktuelle Build-/CI-Constraints zu berücksichtigen

[`tools/package_quest_targets.ps1`](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/tools/package_quest_targets.ps1) nutzt eine Runtime-Allowlist und akzeptiert aktuell nur `QuestTargets/` als ZIP-Root. [`tools/publish_curseforge.py`](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/tools/publish_curseforge.py) prüft TOC, Versionsnummer, Bindings.xml, Checksummen und Paketpfad; publiziert mit projektbezogenen CF-Game-Version-IDs. Bestehende Preview-/Release-/Hotfix- und Tagregeln, Upload-Reservierung, dry run und Checks müssen für den Core weiterhin funktionieren.

Betroffen sind `.github/workflows/addon-tests.yml`, `release-assets.yml`, `curseforge-checks.yml`, `curseforge-publish.yml`, `discord-patchnotes.yml`, `tools/update_patch_notes.ps1`, `tools/gazette_ci.py`, weitere Manifeste und die vorhandenen `docs/curseforge-publishing.md`-/Patchnote-Regeln. Bei Änderungen des Releaseverfahrens alle Tagregexes, Versionen, Pfade, Produktzuordnung und Schutz vor mehrfachen Uploads gemeinsam prüfen. Neue Produkt-Repositories übernehmen verpflichtend die versionierte Addon-Gazette-/BigWigs-Packager-GitHub-Actions-Vorlage (§11.7), passen TOC, Flavor, Manifest und Tests explizit an und erhalten ausschließlich für das jeweilige CurseForge-Projekt autorisierte Publishing-Secrets. Jeder Repo-Build prüft seine eigene Identität und veröffentlicht ausschließlich das eigene Produkt. Repo-übergreifende Contract-/Integrationstests beziehen reproduzierbar kompatible Tags, Commit-SHAs oder geprüfte Artefakte von Core, Connect und Plugins; kein ungepinnter Checkout von fremdem `main` als Release-Input.

### 11.3 Produktmanifest und Paketgrenzen

Das Core-Repository führt einen zentralen Ökosystem-Katalog, z. B. `tools/packages.json`, als Index für GitHub-Repository-Zuordnung, CF-Projekt-ID, API-Verträge und Kompatibilitätsmatrix. Die alleinige operative Build-/Release-Konfiguration liegt in jedem Produkt-Repository in einem eigenen Produktmanifest (z. B. `tools/product.json` bzw. bestehendes Core-Manifest). Der Katalog wird daraus überprüfbar synchronisiert, enthält keine Secrets und publiziert keine fremden Produkte. Beispiel-Katalog (neue Repository-Namen nur Vorschläge, keine realen neuen CF-IDs):

```json
{
  "core": {
    "displayName": "NEXT!",
    "repository": "simonjacknine/next",
    "directory": "QuestTargets",
    "toc": "QuestTargets.toc",
    "curseforgeProjectId": 1709717,
    "tagPrefix": "v",
    "artifactPrefix": "Next",
    "flavors": ["Classic", "TBC", "Mists", "Forever", "Retail"],
    "requiredProductIds": ["connect"],
    "apiRequires": {"connect": {"major": 1, "minMinor": 0}},
    "apiExports": {"next": 1}
  },
  "connect": {
    "displayName": "NEXT! Connect",
    "repository": "simonjacknine/next-connect",
    "directory": "NextConnect",
    "toc": "NextConnect.toc",
    "curseforgeProjectId": null,
    "tagPrefix": "v",
    "artifactPrefix": "NextConnect",
    "requiredProductIds": [],
    "runtimeEngineHandshake": {"next": {"major": 1, "minMinor": 0}},
    "apiExports": {"connect": 1}
  }
}
```

Pro Produkt-Repository: eindeutige GitHub-Repository-ID/-Zuordnung zum eigenen CurseForge-Projekt, technische Ordner-/TOC-Namen, Core/Connect/Host-Abhängigkeiten, API-Anforderungen und Capabilities, Ziel-Flavors (nur validierte), CF-ID/Spielversionsmapping, Release-Tag-/Artifactpräfix, Versionsschema, Laufzeitdateien/Assets/Locales/Lizenzen, ggf. eigene Patchnote-Pfade, Testkategorien und Upload-Status. Nicht angelegtes CF-Projekt `null` blockiert öffentliche Veröffentlichung. Reports für Manifestabweichungen zwischen Repository und Katalog, doppelte Repo-/CF-/Laufzeitordner-Zuordnungen, falsche Versions-/TOC-Angaben, ungültige Flavors und zyklische Required Dependencies. Temporär fehlende Zuordnungen bleiben als nicht veröffentlicht markiert; Freigabe erst bei vollständig bestätigter 1:1-Zuordnung.

### 11.4 ZIP-Regeln und Veröffentlichung

```text
Next-2.0.0.zip          → QuestTargets/…     (bestehende CF-ID 1709717)
NextConnect-1.0.0.zip   → NextConnect/…
NextRestedXP-1.0.0.zip  → NextRestedXP/…
NextQuestie-1.0.0.zip   → NextQuestie/…
…
```

- **Genau ein zuständiger Laufzeitordner pro separat veröffentlichtem ZIP.** Keine Plugin-ZIPs mit mitgeliefertem `QuestTargets`- oder `NextConnect`-Ordner; kein überschneidender Installationspfad. App-Update/Deinstallation darf keine Dateien anderer CF-Projekte löschen oder ersetzen.
- Manifeste TOC/XML/Assets/Locales und Lizenz/NOTICE vollständig; ausschließlich für Laufzeit benötigte Dateien. Keine Dev-Tools, lokalen Secrets, `.git`/Cache/-Debugdateien oder fremde unautorisierte Addons. Quell-/Build-Historie und Integrität dokumentieren. Lua 5.1 kompatibel.
- **Cutover-Gate:** 2.0-GA-Core- und Connect-Manifeste dürfen keine ausgelagerten host-spezifischen Legacy-Adapter enthalten. Pre-2.0-Release enthält noch den bisherigen Funktionsumfang und die Ankündigung; Preview-/Fixtures für Migration sind erlaubt, aber nicht Bestandteil der produktiven 2.0-ZIPs. Veraltete Hostmodule beim regulären Ordner-Replace entfernen, nicht SavedVariables oder Nutzer-Makros.
- Endanwenderpakete mit Checksums, Artifaktnamen, zugehörigem GitHub-Repository, eindeutigem Commit/Tag, CF-Metadaten und nachvollziehbaren Release Notes. Build reproducible soweit möglich, Prüfung `SHA256SUMS.txt`; keine Überschreibung bereits veröffentlichter Versionen. Eigene CI-Matrix pro Produkt-Repository/Flavor/API-Vertrag und abgestimmte repo-übergreifende Matrix kompatibler Release-Artefakte. Projekt-IDs und Tokens niemals raten/loggen; Secrets nur in GitHub-Secrets. Veröffentliche erst mit tatsächlichem Release-Approval.
- Release-Reihenfolge bei neuer API: zuerst kompatibles Connect veröffentlichen (vor Core 2.0 muss es in der tatsächlichen CF-App verfügbar sein), dann anzuwendende `NEXT! → Connect` Required Relation auf das relevante 2.0-Paket festlegen und Core veröffentlichen, dann optionale kompatible Plugins. Die Beziehung nach Möglichkeit datei-/versionsbezogen korrekt setzen, damit ältere Core-Versionen nicht unbeabsichtigt als abhängig gelten. Fachlich neue Hostplugins müssen spätestens beim 2.0-Cutover verfügbar sein, soweit als Ersatz zugesagt; Veröffentlichung koordinieren und keine Lücken durch verzögerte Updates verschweigen. Installation und Update einschließlich Erwerb der neuen Connect-Pflichtabhängigkeit in der CF-App wirklich testen. Gemischte Versionsstände durch Handshake fail-safe: inkompatibler Core/Connect → Basispaar inaktiv; inkompatible Plugins → nur Plugin inaktiv.
- Bestehendes CF-Projekt, Downloads, Favoriten, URL-/Support-Historie und Installationsordner bleiben erhalten. Separate neue CurseForge-Projekte mit je eigenem GitHub-Repository erst nach jeweiligem MVP, mit eigener ehrlicher Beschreibung und relevanten Kategorien, Lizenz, Kompatibilitätsangaben, Required Relation und Links. Keine leeren Placeholder-Projekte, keine erzwungene Installation unwichtiger Erweiterungen.

### 11.5 Versionen, Tags und Kompatibilitätsmatrix

| Versionsebene | Beispiel | Bedeutung |
|---|---|---|
| Core Release | NEXT! 2.0.0 | Spieler-/Paketversion |
| Connect Release | NEXT! Connect 1.0.0 | Eigenständige Frameworkversion |
| Plugin Release | NEXT! for OpenXP 1.0.0 | Eigenständige Pluginversion |
| Core API | 1.0 | Major für breaking contract; Minor für additive Capabilities |
| Connect API | 1.0 | Plugin-API unabhängig von Releaseversion |
| Settings Schema | integer 1, 2, … | Explizite idempotente Datenmigration je Owner |

Vorgeschlagenes Tag-Schema pro eigenständigem Repository: `v2.0.0` im Core-Repository, `v1.0.0` im jeweiligen Connect-/Plugin-Repository (unabhängige SemVer-Historie). Gleichlautende Tags in verschiedenen Repositories sind eindeutig durch die vollständige Repo-/Tag-Kombination. CI prüft die eigene Repository-/CF-Projekt-Zuordnung und filtert die Tags exakt. Preview-/RC-/Hotfix-/Revision-Tagkonventionen je Repository validieren. Jeder Build und jedes Release referenziert Repository, Tag, Commit-SHA und Checksums. Repo-übergreifende API-Updates über verlinkte PRs, Versionen und getestete Kompatibilitätssets koordinieren; kein gemeinsamer Multi-Produkt-Commit und kein automatisches Publizieren anderer Produkte.

Dokumentierte Matrix enthält pro Release: Core-/Connect-/Plugin-Version, benötigte API Major/min Minor und Capabilities, unterstützte Flavors und getestete Builds, Host-Version/ABI/Capability, erwartetes Verhalten bei fehlender/inkompatibler Komponente. TOC allein kennt keine Semver-Verträge – preflight prüft sie vor Aktivierung. Zwischen kompatiblen Majors Additionen erlauben, keine ungeplanten Breaking Changes in Minor-Releases. Bei breaking Major neue Migration/Release Notes und Ko-Installationsmatrix, ggf. befristete Legacy-API bereitstellen. Produkt-Marketing darf Familie als NEXT! 2.0-Ökosystem bezeichnen, ohne alle Plugins künstlich auf 2.0.0 zu setzen.

### 11.6 Patchnotes, Übersetzungen und Support-Veröffentlichung

Jeweils eigene Repository-AGENTS, versionierte gemeinsame Patchnotes-Guide- und Addon-Gazette-Editor-Regeln befolgen. Jede Spieleränderung in passendem projektspezifischen Changelog (deutsche Quelle + vollständige unterstützte Lokalisierungen, gemäß bestehender Generatorprüfung); keine Ankündigung rein interner Refactorings als für Spieler sichtbare Features. `docs/curseforge/<version>.md` für Core erhalten; Connect-/Plugin-Release Notes in deren jeweiligen Repositories pflegen; zentraler Index verlinkt auf die Original-Releases. Gazette-Provider eindeutige Projekt-/Release-IDs, API-Kompatibilitäts-/Withdrawals-Verhalten beibehalten, keine doppelten Einträge. Keine bloßen GitHub-Commits als Spielerpatchnotes. Discord- und CF-Releaseworkflows produktspezifisch und nur autorisiert. Hinweise auf Migration/Installation und Inkompatibilität in den Notes zuerst, konkrete Anleitung mit geprüften Pfaden, tatsächlichen Funktionen und getesteten Flavors. Entwicklernotes können technische Details separat führen.

---

### 11.7 Verbindliches Bootstrap-Template je neuem Repository (ADR-11/12)

**A. Automatischer GitHub-Actions-CurseForge-Release mit Addon Gazette + BigWigs Packager**

Jedes neue Produkt-Repository (Connect, jedes offizielle Plugin und weitere separat veröffentlichte Addons) implementiert ab Anlage eine vollständige automatisierte Release-Pipeline. Die freigegebene offizielle [Gazette-BigWigs-Anleitung](https://github.com/simonjacknine/addongazette/blob/main/docs/BIGWIGS.md) und [Workflow-Vorlage](https://github.com/simonjacknine/addongazette/blob/main/docs/provider-bigwigs.yml) bilden die Grundlage. Die Vorlage erzeugt und prüft Artefakte, enthält aber noch keinen tatsächlichen CurseForge-Upload; dieser ist für jedes neue Repo zwingend zu ergänzen. Das vorhandene Core-Releaseverfahren bleibt bis zu einer separat getesteten, ausdrücklich freigegebenen Migration bestehen.

1. **Trigger und Sicherheitsgrenzen:** PR-/Branch-Checks ohne Publishing-Secrets. Geschützter, ausdrücklich autorisierter Release-Tag bzw. veröffentlichtes stabiles GitHub-Release löst automatische Pipeline aus; unpassende/draft/prerelease-Refs dürfen nicht versehentlich als stabil publizieren. Preview/RC/Hotfix-Kanäle explizit je Repo konfigurieren. Vertrauenswürdigen exakten Tag auschecken, volle Tag-Historie (`fetch-depth: 0`), verifizierte Produkt-/CF-ID und getrennte Build-/Publish-Jobs mit minimalen Berechtigungen und serialisiertem Release. Keine manuelle ZIP-Upload-Pflicht nach autorisiertem Release.
2. **Addon Gazette:** kuratiertes `CHANGELOG.md` (deutsche Quelle und unterstützte Übersetzungen), Editorregeln und Release Notes prüfen. `simonjacknine/addongazette` in allen Stufen an dieselbe freigegebene Version/Commit-SHA binden; aktuell dokumentiert `@stable`, für reproduzierbare Freigaben gepinnte Version bevorzugen. `mode: generate`, `source: changelog`, `packager: bigwigs`, korrekter Installationsordner als `addon-name`, `optional-dependency: 'true'`; `GazetteProvider.lua` genau einmal je ausgelieferter Flavor-TOC registrieren; stabile Release-IDs und exakte final aufgelöste TOC-Version; optionalen Gazette-Provider mit/ohne geladenes Gazette testen. Bei vorhandenen Providern Migration der IDs beachten; für NoLib/Flavorvarianten identische geprüfte Providerdaten. `mode: release-notes` für kuratierte GitHub-/CurseForge-Notes; falls `.pkgmeta` `manual-changelog` nutzt, selektierte Notes vor dem Paketbuild als `RELEASE.md` erzeugen und prüfen. Kein unbereinigter Git-Commit-Log als Spielerpatchnotes.
3. **BigWigs Packager:** versioniert/pinning nach geprüfter Vorlage, aktuell dokumentierte Version 2.7.0; `.pkgmeta` mit korrektem `package-as`, ggf. `move-folders`, Lizenz, Runtime-Allowlist/Ignore-Regeln, Produkt-/Hostrelations-Mapping und `plain-copy` für `GazetteProvider.lua`. Gazette-CurseForge-Slug `addon-gazette` als **Optional Dependency**, niemals Required; Core/Connect-/Host-Required-Relations gemäß Modulgraph. BigWigs mit `args: -d` ausführen, also **nur bauen**, noch nicht publizieren. Verifiziertes installiertes Root-Verzeichnis je Produkt, keine eingebetteten Basisaddons oder Dev-Tools.
4. **Gate vor jedem Upload:** Addon Gazette `mode: verify-zip`, `packager: bigwigs`, `archive: '.release/*.zip'` bzw. exakt konfigurierter Ausgabeordner, alle tatsächlichen Flavor-/Normal-/NoLib-ZIPs prüfen; korrekte TOC, Provider-Bytes, Version, Relationen und `archive-digests` (SHA-256). Zusätzlich vollständige Packaging-, Locale-, Lizenz-, API-/Compatibility- und Test-Gates aus diesem Konzept; keine überschriebenen Artefakte und keine Veröffentlichung bei Fehlern. Geprüfte ZIPs und Release Notes als CI-Artefakte bereitstellen.
5. **Automatischer Upload:** separater, produktspezifischer Upload-Job übernimmt exakt die bereits geprüften ZIP-Bytes und prüft die Digest-Zuordnung erneut; nutzt nur dort berechtigte CurseForge-Publishing-Secrets (z. B. `CF_API_TOKEN`) und korrekte CF-Projekt-/Game-Version-/Release-Type-Metadaten. Gazette-Relation aus dem Action-Output `curseforge-relation` in den separaten Uploader übernehmen (nicht nur `.pkgmeta` voraussetzen); übrige Required-/Optional-Relations korrekt weitergeben. Ein Upload pro vorgesehenem Artefakt/Ziel, Idempotenz und Upload-Reservierung. Kein zweiter BigWigs-Build nach Verifikation, kein ungeprüfter direkt publizierender Packager-Lauf. GitHub-Release-Artefakte, ausgewählte Spielerpatchnotes, Checksums und Upload-Ergebnis verknüpfen; keine Geheimnisse in Logs/Repo. [Vorbild für separaten Publisher](https://github.com/simonjacknine/addongazette/blob/main/.github/workflows/curseforge-publish.yml) je Produkt anpassen.
6. **Abnahme:** erfolgreicher Dry Run bzw. geprüfter Preview-Build, kontrollierter Test des automatischen Publish-Pfads vor erster öffentlicher Freigabe, fehlende/inkonsistente Daten blockieren Upload, Validierung von Gazette-Optionalrelation und Pflichtgraph, reale CF-Installation, Release-Tag/Commit-/CF-Datei-ID und Digests dokumentieren. Jede erstmalige öffentliche Freigabe bedarf der Produktentscheidung; danach autorisierte Tags/Releases lösen automatische Uploads aus. Keine Dummy-Releases allein zum Testen.

**B. Verbindlicher `AGENTS.md`-Standard für alle Entwicklungsumgebungen**

Jedes Produkt-Repository muss die folgende Regel in seine eigene `AGENTS.md` übernehmen und an die betroffenen Flavors/TOCs anpassen. Das bestehende NEXT!-Repository ersetzt seinen bisherigen Referenzindex-Workflow durch diesen Standard; zugehörige alte aktive Indexierungs-/Corpus-Konfigurationen, Skripte und Anweisungen gehören nicht ins Ziel-Repository. Keine neuen Repo- oder Runtime-Abhängigkeiten durch das MCP-Werkzeug.

- **WoWHated MCP** (Hated WoW MCP, Serverkennung `hated-wow-mcp`) ist verpflichtend und die primäre Quelle für WoW-API, Events, Enums/Constants, CVars, Blizzard-UI, Assets und Flavor-Differenzen. Jede Entwicklungsumgebung (lokal/Cloud, IDE/Codex/andere Coding-Agenten) muss vor relevanten Codeaufgaben einen funktionierenden MCP-Server bereitstellen. Einrichtung nach [offizieller WoWHated-MCP-Dokumentation](https://github.com/RdyGaming/hated-wow-mcp/blob/3429472dfe9ab6873560802c6d48a079c2b99abb/README.md#L145-L173); Codex-Beispiel `codex mcp add wow -- npx -y hated-wow-mcp` oder entsprechende `~/.codex/config.toml`-Konfiguration (bereits vorhandenen Alias weiterverwenden, keine Doppelregistrierung; unter Windows ggf. `cmd /c npx -y hated-wow-mcp`). Die Markdown-Regel allein installiert keinen Server. Keine geheimen lokalen Konfigurationen in öffentliche Repositories committen.
- **Preflight pro neuer Sitzung und relevantem Task:** Tools entdecken, `wow_data_status` bzw. `wow_api_stats` auf verfügbare und passende Clientdaten prüfen, relevante Flavor-Zuordnung verifizieren (`mainline`, `forever`, `mists`, `tbc`, `vanilla`, soweit unterstützt). Fehlende Verbindung als Blocker melden; keine betroffene WoW-Codeänderung ohne funktionierenden MCP-Check fortsetzen. Ist ein bestimmter Eintrag trotz funktionierendem Server nicht abgedeckt, passende native Clientquellen prüfen und verbleibende Unsicherheit ausdrücklich dokumentieren; keine Freigabe ungeprüften Verhaltens.
- **Vor dem Schreiben/Ändern:** `wow_api_search`, `wow_api_event_search`, `wow_api_type_search`, `wow_api_diff`, `wow_cvar_search` je nach betroffener Schnittstelle; `wow_ui_grep`, `wow_ui_read_file`, `wow_ui_mixin_search`, `wow_ui_template_search` für Frames/Layout/Secure UI; `wow_icon_search`, `wow_file_search`, `wow_atlas_search` für Assets je betroffenem Flavor. Lokale Quellverweise mit `rg`/direkter Repository-Lektüre und versionsgenauen, lizenzgeprüften Upstream-Quellen prüfen. Keine Retail-API-Annahmen für Forever/Classic; kein Kopieren unlizenzierter Fremdimplementierungen.
- **Vor Abschluss:** `wow_lua_lint` je geänderter Lua-Datei und betroffenem Flavor, `wow_xml_validate` für geänderte XML-Dateien, `wow_toc_validate` für geänderte TOCs/Runtime-Dateireferenzen; Repo-Tests, Regressionstests und jeweils notwendige Ingame-Tests zusätzlich. Prüfergebnis, Flavor/Build und Grenzen im PR dokumentieren. MCP-Indizes beweisen keine Live-Parität, Security oder Taint-Freiheit; keine Schreib-/Exporttools ohne Freigabe.
- **Release-Gate:** Jede betroffene Änderung belegt die durchgeführten MCP-Prüfungen. Fehlende Checks nicht als bestanden markieren; keine unbelegten Behauptungen oder kritischen unvalidierten Änderungen releasen. Neue Repos enthalten dieselbe verbindliche Regel; gemeinsame Vorlagen versionieren, Änderungen bei Bedarf synchronisieren.

---

## 12. Umsetzungsfahrplan und Migrationsentscheidung

### 12.1 Verbindlicher Big-Bang-Cutover mit Ankündigung in Pre-2.0 (ADR-10)

**Vom Projektinhaber festgelegt:** NEXT! 2.0 wird nicht ohne Connect funktionieren. Die externen Hostintegrationen werden beim Wechsel **abrupt** aus dem Hauptaddon entfernt und als separat installierbare Plugins bereitgestellt. Kein produktiver Legacy-Fallback und keine spätere Entscheidung über dessen Abschaltung. Ein Spieler mit bisher integrierten RestedXP-/Questie-/Rare- oder anderen Hostfunktionen muss nach dem Major-Update das entsprechende Plugin installieren, wenn er diese Funktion weiter verwenden möchte. Native Quest-/Master-/MyTargets-Funktionen bleiben mit NEXT! + Connect erhalten. Kein weiterer Plugin-Zwang.

1. **Vorankündigung in einer Pre-2.0-Version:** Mindestens ein tatsächlich ausgeliefertes Pre-2.0-Release (Ziel letzte 1.9.x-Version) trägt klare Ingame-/Addon-Gazette-/CF-Patchnotes und eine unmissverständliche Aktualisierungsmeldung mit Inhalt: NEXT! benötigt Connect ab 2.0; Auflistung der exakt entfernten Hostintegrationen, benötigte Plugins, Installationsweg, Daten-/Bindungserhalt und Rückrollhinweis. Vorversion weiterhin mit bisherigem Featureumfang. Nutzer sollen den Schnitt vor dem Update kennen. Keine Werbezwangs-Popups; Nutzerbestätigung oder Wegklicken gemäß bisherigem UX-Vertrag. Exakte Publikationsphase und Releasezeitpunkt nach erfolgreichem Beta-Gate festlegen.
2. **Connect vorbereiten:** Eigenständiges GitHub-Repository und CF-Projekt mit kompatiblem Release für alle unterstützten Core-Flavors, Repo-/Tag-/Commit-bezogenem Artefakt, überprüfter Required Relation und manuelle Anleitung. Nicht freigeben, bevor die App ein neues/bestehendes NEXT! 2.0 korrekt mit Connect installiert; fehlendes/deaktiviertes/inkompatibles Connect muss als Fail-safe ohne Targeting sichtbar sein.
3. **Plugin-Verfügbarkeit:** Nach der Vorankündigung und zum Cutover alle als Ersatz zugesagten Integrationen in getesteter Form auf die tatsächlichen Projektlinks verweisen. Wenn ein Plugin noch nicht bereit ist, die konkrete Funktionslücke und Flavor-/Hostgrenze vor dem Schnitt ausdrücklich ankündigen, Freigabe dafür einholen; keine unerwartete fehlende Ersatzintegration. Plugins werden nicht automatisch durch die Core/Connect-Dependency installiert.
4. **2.0-GA:** Connect zuerst, dann NEXT! mit Required Dependency, dann kompatible Plugin-Releases koordiniert bereitstellen. Entferne alle alten hostbezogenen Adapter, deren konkreten TOC-Host-Abhängigkeiten und Dispatchpfade aus Core. Connect enthält ausschließlich generische Services. Core und Connect ohne Plugins bilden die native Basis. Nicht installierte Hostplugins liefern keine Integration; ein inaktives historisches Binding darf nicht heimlich eine andere Quelle durchsuchen.
5. **Nach dem Cutover:** Nutzer kann die einzelnen Plugins freiwillig installieren. Settings und technisches Binding/Action-ID-Mapping bleiben vorhanden und werden bei Aktivierung des neuen Providers idempotent übernommen. Entfernte Plugins deaktivieren ihre Quellen; **kein Legacy-Fallback in 2.0**, auch wenn der Host weiterhin installiert ist. Rollback nur durch bewusstes Wiederherstellen eines dokumentierten kompatiblen früheren Paketsets. Eine frühere 1.9.x-Version bleibt als Rückrollmöglichkeit erhalten (vorher Save-Daten sichern).

### 12.2 Exklusive Übernahme und Datenerhalt

```text
Pre-2.0: bisherige Integrationen aktiv + Ankündigung des Cutovers
  → Daten-/Settings-/Macro-/Binding-Mapping inventarisiert und getestet
  → Spiel-Update / kompatibles Connect + NEXT! 2.0 (keine alten Hostadapter)
  → historischer Integrationsstatus als inaktiv/missing plugin erkannt
  → Nutzer installiert gewünschtes Plugin
  → API-/Host-/Settings-Handshake, Generation und Ownership prüfen
  → Plugin registriert Quelle, übernimmt frühere Einstellungen und Aktions-IDs
  → ACTIVE (alleiniger Provider) / bei Fehler INACTIVE oder QUARANTINED
```

- Alle alten technischen IDs und persönlichen Daten erhalten, alte Bindings nicht still löschen. Falls ein entsprechendes Plugin fehlt, Aktion sicher inaktiv und verständlich angezeigt; bestätigte Plugin-Aktivierung stellt das vorherige Verhalten soweit funktionsgleich wieder her.
- Entwicklung/Alpha darf den isolierten Übergang anhand Legacy- und Plugin-Fixtures prüfen. Registry muss schon dort Doppelaktivierung verhindern; in GA existieren keine produktiven Legacy-Hostadapter, selbst wenn ein Plugin fehlt. Keine alte `RestedXP`-/RareScanner-/other Hostfunktion in Core zurückschalten.
- Pluginregistrierung deklarativ, keine geschützte Aktion aus `RegisterPlugin`. Erst Host-/API-/Setting-/Capability- und logische Quell-ID prüfen. Übernahme der Einstellungen, Macroownership und Scope-Handles nur am sicheren Zeitpunkt; bei Lockdown pending, nach Kampf neu prüfen. Keine doppelte Verarbeitung, stale Snapshot/Row-ID invalidieren, Daten neu lesen. Migrationsstempel erst nach erfolgreicher Übernahme.
- Bei Pluginfehler oder absichtlichem Disable: betroffene Quelle entfernen, status/reason anzeigen, andere Plugins und native Basis bleiben nutzbar. Kein produktiver Fallback auf ausgelagerten Code. Ein kompletter Rollback auf die frühere Version geschieht nur über Release-/Paket-Rollback, nicht automatisch zur Laufzeit. Vorhandene Settings-/Macro- und persönliche Daten nicht destruktiv löschen.

### 12.3 Epics und Durchführung für Codex

Die folgenden Aufgaben sind der Implementierungs-Backlog; das übergeordnete 2.0-Issue verfolgt die Phasen. Einzelne Aufgaben werden im Zuge der Entwicklung als eigene Issues im jeweiligen Produkt-Repository konkretisiert und mit dem übergeordneten Issue im Core-Repository verlinkt. Jede Implementierungsphase wird als kleine PRs mit Tests, klaren Akzeptanzkriterien und dokumentierter Revision durchgeführt; `main` bleibt nach den vorhandenen Repo-Regeln geschützt. Codex darf keine Folgephase beginnen, wenn die Abnahmekriterien des vorherigen Gates nicht erfüllt sind. Neue oder geänderte Player-Features erst nach separater Entscheidung und Regressionstest.

| Epic | Aufgaben | Abnahme / Gate |
|---|---|---|
| E00 – Baseline | Aktuellen stabilen Stand/tag/ZIP/Checksums sichern; Modul-, Hook-, Settings-, Macro-/Bindings- und Hostinventar vollständig; aktuelle Test- und Performancebaseline; Quellen/Flavors/Tooling prüfen, WoWHated MCP in jeder Entwicklungsumgebung als Preflight verifizieren; nicht mehr verwendete Referenzindex-Tools entfernen. | Baseline reproduzierbar; aktuelle Release-Schnittstellen dokumentiert; bestehende Tests laufen (Abweichungen explizit dokumentieren). |
| E01 – Core-Entkopplung | `TargetEngine`/`TargetSources` intern extrahieren, RestedXP generische Ranking-/Sync-/Masterlogik migrieren, Main/Native Macro/UI/Diagnostics-abhängige Stellen auf interne Registry/Dispatch umstellen; Core-Actions/Overlay-Fabrik definieren. | Gleiche Kandidaten, Ranking, Makro-/Frame-/Binding-Verhalten, UI/Gameplay und Live-Clients gegenüber Baseline. Keine neue Integration nötig. |
| E02 – Öffentliche APIs | Core API v1, Connect-bootstrap/Engine-Handshake-Vertrag, Snapshot-/Validation-/Ownership-/Generation-Kontrakt, Capability, Invalidation/Scheduler, Events, Action/UI-Descriptors und Mock-Provider. Vertrag für eine ausdrücklich ausgelöste Navigation mit Karten-ID, normierten Koordinaten und Zielname festlegen. | Version-/Capability-Fehler, duplicate reg, valid empty, error/late load etc. isoliert geprüft. Connect kann ohne Core bootstrappen; Core-API setzt Connect-Vertrag voraus. |
| E03 – Connect Alpha | Framework, Plugin-Registry, Lifecycle, Bridge, gemeinsamer Settings-/Diagnose-/UI-Slot-Vertrag; eigenes GitHub-Repository mit TOC/Manifest, Addon-Gazette-/BigWigs-Release-Pipeline und verbindlichem MCP-`AGENTS.md`-Bootstrap, Integration Manager; `WAITING_CORE`, RegisterEngine und API-Capability-Gates; vollständiges Basispaar. | Connect-alone sicher inaktiv, NEXT! ohne Connect lädt nicht, Core+Connect-no-plugins / Dummy-Plugin, Incompatibility, Enable/Disable/Pending, missing Host, keine zyklische Dependency. Pakete konfliktfrei. |
| E04 – Pilot Plugins | OpenXP (oder nach Baseline einfachster verifizierter Guide-Provider) und ein geeigneter, geprüfter Tracker-Adapter für Overlay-Capability. Forevers tatsächliche Clients zuerst als Pilot; jede weitere unterstützte Plugin-Flavor dort testen, wo Host real verfügbar ist. | Zwei unterschiedliche Capability-Familien in je eigenem Pilotplugin-Repository, Settings-Migration 1.9.x→Plugin und Paket-Rollback, gleiche Bedienung mit Plugin, Host-Hooks/Rows, Profiling, Tests. Adapterstatus/Fehler nachvollziehbar. Kein RareScanner als erster Pilot wegen höherer UI-/DB-/Macro-Komplexität. |
| E05 – Guides | RestedXP, Polestar, FollowTheArrow, Guidelime sowie AdventureGuideForever/WoW-Pro und restliche Guidequellen einzeln migrieren; Prioritäts-/Fallback-/Masterkombinationen. Je veröffentlichtes Guideplugin eigenes GitHub-Repository. | Pro Quelle Paritätsfixtures, Host-API-Versionsmatrix, keine direkt verdrahteten Hostzugriffe im 2.0-Core; vorhandene Adapter nur in Pre-2.0-Version bis Cutover. |
| E06 – Tracker-Plugins | Questie, EllesmereUI, FlareUI, OneMoreQuest, DaylightUI, Queston; shared Overlay-Helfer, Verhalten bei Bewegung, Recycling und Combat; je veröffentlichtes Trackerplugin eigenes Repository. | Je Host nachgewiesene aktuelle Event-/Layoutbeobachtung, Scroll/Drag, Fokus/Tooltip/Action synchron, sichere Verbergung, keine Duplikate. |
| E07 – Rare und Farming | RareScanner/SilverDragon trennen, aktuelle Host-APIs und Rare-Kartenpfad abgesichert; ItemTree und Import/Makroownership; zusammengeführte Scope-Aktionen und Grenzen; je veröffentlichtes Rare-/Farming-Addon eigenes Repository. | Keine doppelten Rare-/Farm-Aktionen, bounded DB-Abfragen, Fehlerquarantäne und gezielte Rückfälle; alte Bindings/Modulemappings. |
| E08 – UI, Navigation und Feinschliff | Shortest Path Forever als eigenes Plugin für den Target Picker umsetzen. Bartender4-Brücke isolieren oder deren Wegfall vorab genehmigen lassen und ankündigen. Picker, Einstellungen, Übersetzungen, Tutorial, Gazette und Diagnose prüfen. | Native Bedienung ohne Host, Bartender4 gemäß A20, Navigation gemäß A28. Keine hostbezogenen Altadapter in 2.0. |
| E09 – Distribution Beta und Pre-2.0-Ankündigung | 1:1 GitHub-/CurseForge-Produktzuordnungen, eigene Produktmanifeste und automatische Addon-Gazette-/BigWigs-Packager-CurseForge-Release-Pipelines je neuem Repository, geprüfte MCP-`AGENTS.md`-Regeln, repo-übergreifende Contract-Tests und koordinierte Release- & Installationsmatrix, Migrations-/Upgrade-Notes, Entwickler-Dokumentation, versionsgeprüfte Preview-ZIPs; Pilotnutzer, Gate-Metriken. Tatsächlich ausgelieferte Pre-2.0-Version kündigt Pflicht-Connect, alle Entzüge und Ersatzplugins an. | Beta-Testmatrix inkl. realer CF-Fresh-/Update-Installation neuer Required Relation, inkompatibler Paketsets, manuellem Basispaar, dokumentiertem Cutover, Vorankündigung. |
| E10 – NEXT! 2.0 GA / Hard Cut | Bereitstellung Connect → NEXT! (Required Connect) → kompatible Plugins koordiniert. Alle ausgelagerten Legacy-Hostadapter aus Runtime entfernen; keine Bridge/Fallback in GA. | Ausgelieferte Pre-2.0-Ankündigung verifiziert, Connect verfügbar, Basispaar-only vollständig, Plugins gleichwertig soweit zugesagt, alle Releasegates/CF-Relationen und eigenständige Produkt-Repositories verifiziert, Macro- und Settings-Migration, Rückrollpaket. |
| E11 – Post-Cutover Stabilisierung | Stabilität, Adoption nur aus realen Daten, Daten-/Supportfeedback, unabhängige Plugin-Updates, Diagnose und Hotfixes. | Kein produktiver Legacy-Adapter vorhanden; kompatible Sets dokumentiert, Recovery/Support für fehlende Plugins und Connect, offene Fehler gezielt lösen. |
| E12 – Plattformausbau | Neues Plugin SDK, externe Entwickler gewinnen; `NEXT! for DungeonJournal`/Dungeons und Target Studio als getrennte Konzepte bei bestätigter Machbarkeit. | Keine unbelegte neue Featurezusage; separate Feature-Spezifikation und Tests pro Produkt. |

Vorgeschlagene Detailreihenfolge kann nach Baseline und Runtime-Erkenntnissen angepasst werden. Keine geschätzten Fristen als Versprechen. 2.0-Release-Termin erst aus bestandenen Gates statt beliebiger Deadline ableiten. Vor jedem Code-Task: `AGENTS.md` des jeweiligen Produkt-Repositories in seinem aktuellen Stand lesen, WoWHated MCP nach ADR-12 per Preflight prüfen und tatsächlich für relevante Aufgaben verwenden, benötigte Flavors und Regressionstests definieren.

### 12.4 Rollback und Incident-Management

- Baseline-ZIP, Checksums und letzte kompatible Core-/Connect-/Plugin-Kombinationen dokumentieren. Keine Überschreibung schon freigegebener Artifacts. Release/Version und Commit in Supportdiagnose.
- Wenn ein Plugin nach Hostupdate Probleme verursacht: ausgewählte Quelle isolieren/quarantänisieren/deaktivieren, nicht gesamtes NEXT! abschalten; kein Legacy-Fallback in 2.0. Releasefix nur für betroffenes Projekt, sofern Vertragskompatibilität reicht. Keine pauschale Deaktivierung aller Addons als Standard.
- Fehler nach gemischtem Update: API-/Capability-Gate verhindert Aktivierung, Nutzer erhält nachvollziehbare Version/Updatehinweise. Keine Kaskade weiterer Lua-/Taint-Fehler.
- Bei gravierenden Regressionen: Release stoppen, betroffene Veröffentlichung korrigieren (kompatibles Hotfix oder bekannte frühere Kombination), betroffene Flavors und Funktionen ehrlich kennzeichnen. Rollback-Anleitung: Spiel schließen, Settings/SavedVariables sichern, passende bekannte ZIPs installieren, Konfiguration/aktive Quellen/Bindungen prüfen; bestehende Profile nicht automatisch löschen. Kein Versprechen eines nahtlosen Downgrade, bevor Tests bestanden sind.
- Postmortem pro relevanter Störung: betroffener Host/API-/Flavor-/Pluginzustand, Ursache, Workaround, Regressionstest, benötigte Release-/Contract-Änderung, anonymisierte Diagnosedaten. Fehlerquoten nicht ohne tatsächliche Stichprobe ableiten.

---

## 13. Teststrategie, Akzeptanzkriterien und Release-Gates

### 13.1 Testpyramide & Referenzprüfungen

1. **Statische Prüfung:** Lua 5.1 (kein goto, `__pairs`, native bitwise Operations etc.), TOC/XML/Manifest/Loadorder, ID-/Version-/Dependency-Graph-Validation, keine invaliden File References. Lokalisierungen/Settingsschema vollständig. Untrusted Hostwerte/Name-Input validieren, keine breit verschluckten Fehler, nil-/Skalen-/UTF8-Guards.
2. **WoWHated MCP (verbindlich nach ADR-12):** Jede Entwicklungsumgebung stellt `hated-wow-mcp` bereit und prüft per `wow_data_status`/`wow_api_stats` die Verfügbarkeit passender Daten. Konkrete API-/Event-/Enum-/Flavor-Checks und native UI-Implementierung für veränderte Funktionen vor Codeänderung prüfen. Geänderte Lua/XML/TOC-Dateien in betroffenen Flavors linten/validieren nach Repo-AGENTS. Fehlende MCP-Verbindung blockiert relevante WoW-Codeänderungen; bei einzelnen nicht abgedeckten Daten passende native Clientquellen als dokumentierte Evidenz prüfen und Unsicherheit offenlegen. Keine Schreib-/Exporttools ohne Freigabe. Repo- und Live-Tests bleiben Pflicht.
3. **Unit-/Contract-Tests:** reine Daten-/Ranking-/Registry-Funktionen, API/Snapshots/Schema/Sources/Handle/Capability/Callback-Verträge, Legacy-Datenmigration, Hard-Cut-Manifestprüfung, Settings/Migration, Paketgraph. Provideroutput nicht durch Mock allein als Host-API-Beweis interpretieren.
4. **Regressionstest der bestehenden `pytest`-Suite** (insb. `test_quest_targets.py`, `test_master_activation.py`, `test_quest_targets_master_macro.py`, `test_quest_targets_taint.py`, `test_target_picker_ui.py`, `test_picker_model.py`, `test_picker_launchers.py`, `test_gamepad_picker.py`, `test_startup_refresh.py`, `test_shared_preferences.py`, `test_quest_targets_packages.py`, `test_feedback_diagnostics.py`, `test_zone_performance.py`, hostbezogene `test_quest_targets_*`/OpenXP/WoW-Pro-Tests, Gazette/Locale/Publishing-Tests). Bisherige Tests nicht abschwächen, um Refactoring schnell grün zu bekommen; echte Verhaltensänderung separat begründen.
5. **Integrations-/Lifecycle-Tests:** Core + Connect + echte oder realitätsnah gemockte Hostquellen, gemischte Versionen, `/reload`, Race-/Lifetime-/Combat-Szenarien, deaktivierte Plugins, Updates/Uninstall/Rollback.
6. **Live Tests:** alle fünf unterstützten Core-Flavors, Plugin je offiziell unterstütztem Flavor/Host mit passenden Builds. Forever-Pilot zuerst ist kein Ersatz für Retail/TBC/Mists/Classic. Taint, Macroeditor, sichere Frame-/UI-Nutzung, Capture der sichtbaren und tatsächlichen Ergebnisse. Wir unterscheiden getestete Szenarien von offenen, unbestätigten Fällen.
7. **Packaging und reale CurseForge App:** Testarchive (Alpha/Beta), transitive Installation und Versionsreihenfolge, existierende Nutzer, manuell, keine doppelte Ordnerownership; korrekte CF-Projekt-ID und GameVersion-Zuordnung, eigenständige GitHub-Repositories und Prüfung der Repository-/Tag-/Commit-/Artefakt-Zuordnung sowie repo-übergreifende Contract-/Kompatibilitätstests. Jede neue Produkt-Pipeline Gazette-Generierung, BigWigs `-d`, Gazette-ZIP-Verifikation und automatischen Upload der verifizierten Bytes einschließlich Optionalrelation und Fehlerblockierung nachweisen.

### 13.2 Konkrete Akzeptanzmatrix (Pflicht)

| ID | Szenario | Erwartung / Releasebeleg |
|---|---|---|
| A01 | NEXT! frisch installiert ohne Connect / Connect ohne NEXT! | Core wird bei fehlender Required Dependency nicht geladen; Connect bootstrapt allein sicher in `WAITING_CORE` ohne Targeting. Dokumentierte Installation beider Basisordner. Kein Ladezyklus. |
| A02 | Core + Connect, null Plugins | Master/Fokus/Picker/MyTargets und native Questauflösung funktionsfähig; QuestieDB optionale Datenfunktion je Flavor. Manager verfügbar, kein zusätzlicher Hostscan, kein Dauer-Ticker für nicht installierte Plugins. |
| A03 | Plugin ohne Core/Connect | WoW-Dependency verhindert Start bzw. sauberer API-Fail; nachvollziehbare Installationsanleitung/-status, keine Lua-Spam-/Core-Fehler. |
| A04 | Core + Connect + je ein kompatibles Plugin | Genau ein aktiver registrierter Provider, richtige Ziele/Host-UI; Core bedient Scope sicher und konsistent. |
| A05 | Viele kompatible Plugins gleichzeitig | Pro logischer Quelle ein Owner, keine doppelte Targetaggregation/Hook-/Frame-/Macro-/Tastenregistrierung; Prioritäts- und Fallbackparität. |
| A06 | Plugin geladen, Host fehlt/deaktiviert/LoD | WAITING/MISSING_HOST bzw. später READY; keine unbegründeten Fehler, kein ungültig leerer Cache, Core weiterhin nutzbar. |
| A07 | Hostversion/Flavor/API nicht kompatibel | Provider sicher inaktiv, status+reason, andere Quellen bleiben aktiv. Kein direkter Zugriff auf unbekannte API. |
| A08 | Gemischte Versionen/Update-Reihenfolge des Pflichtpaars und der Plugins | Connect/Core-Handshake verhindert inkompatiblen Dispatch; bei inkompatiblem Basispaar kein Targeting, nur betroffene inkompatible Plugins inaktiv wenn Basispaar kompatibel. Klare Update-/Rollbackanleitung. |
| A09 | Login, Reload, Late Load, Source Registration | Idempotente Registrierung, Generation-Guards, keine voreiligen Scans oder Macro-Writes, keine Legacy-Hostadapter in 2.0 Runtime; keine Provider-Doppelaktivierung in Ladephase. |
| A10 | Provider Update / Guide-/Quest-/Zonewechsel | Dirty-Revisions/Scheduler treffen richtige Quelle; korrekt Cache invalidiert, minimaler Refresh; bestehende Parität einschließlich gültig leer/Nil-Daten und verzögerter Questreads. |
| A11 | Fehlerhafte Kandidaten und Secret Values | Typ-/Readability-/Name-/Coord-Validation, Injection gesperrt, Kandidatenbegrenzung, keine unzulässigen Werte. Gleichnamige NPCs und unsichere Positionsdaten korrekt eingeschränkt. |
| A12 | Hostfehler / unerwartete Struktur / temporär fehlende Daten | Status statt leere Falscherfolge; eng begrenzter Zugriff, Retry/Quarantäne, Fehler betrifft nur diese Quelle; Core funktionsfähig. |
| A13 | Mehrfache Registration / doppelte logische ID / Third-Party Provider | Keine zwei aktiven Provider; Reject/Handoff/konfigurierte Arbitration, nachvollziehbarer Konflikt. |
| A14 | 1.9.x → Pre-2.0-Ankündigung → Hard Cut 2.0 | Vorversion kündigt Pflicht-Connect und entfernte Hostfeatures/benötigte Plugins ausdrücklich an. 2.0 nur mit Connect lauffähig; ohne jeweilige freiwillige Plugins entfallen Hostintegrationen wie angekündigt. Einstellungen, Tasten, UI-Basis, Makros, My Targets und Newsdaten bleiben erhalten. Kein Legacy-Fallback. |
| A15 | 1.9.x-Daten → 2.0 Plugin installieren, deaktivieren/reinstallieren | Eindeutige Eigentums-/Setting-Migration und alte IDs; kein zweiter Hook/Macro; bei fehlendem/deaktiviertem Plugin Integration inaktiv, bei Wiederinstallation Daten wiederverwenden. Kein Fallback auf Legacy-Code. |
| A16 | Alte SV fehlen, sind teilweise fehlerhaft, account/char, true/false/nil | Idempotente Migration mit korrektem Scope/Defaults, keine Daten-/Opt-in-Verluste, historischer Bestand lesbar und Rollback getestet. |
| A17 | Makroslots voll, eigenes/fremdes Makro gleichnamig, Löschen, Editor offen | Keine ownershipwidrige Änderung, keine doppelten/leeren Makros, sichere Retry/Readback, Editor-Schonung, gültiger Fallback. |
| A18 | Combat Lockdown, `/reload` im Kampf, Einsatz vorbereiteter Aktionen | Nur erlaubte vorbereitete Aktion; pending Änderung, sauberer Reconcile nach `PLAYER_REGEN_ENABLED`; keine unzulässige Macro-/Frame-/Binding-Änderung. |
| A19 | Tracker Scroll (Wheel, Scrollbar, Keyboard), Drag, Resize, Scale, Clip, Row Recycle | Position, Action, Focus und Tooltip im selben Frame synchron; Combat hide, nach Kampf neue Zuordnung, kein stale Klickziel. Nachweis vor & nach Timern. |
| A20 | Native & Bartender4-Actionbars, links/rechts/vertikal, aktuelle Bar Paging, Gamepad | Picker öffnet kontextgerecht wie beabsichtigt; vorhandene Tasten/Launcher, Fokus/Animations-/Layoutverhalten korrekt, keine taint-/stale Slot-Abweichung in getesteten Fällen. |
| A21 | RareScanner / SilverDragon simultan, ItemTree-Import | Core dedupliziert über Provenienz; mögliche Host-/UI-Konflikte kontrolliert, Macro-/Button-Ownership erhalten; begrenzte Host-DB-Zugriffe und Rückfall. |
| A22 | Ein-/Ausschalten, Settings, Lokalisierung, Tutorial, Feedback, Patchnotes/Gazette | Nutzerkonsistente UI, korrekte Live-Sprache und projektbezogene News, kein unvollständiges Locale-/Schema-/Gazette-Update. |
| A23 | before/after Core/Connect/Plugins Performance | Dokumentierte CPU-/RAM-/Refresh-/Frame-/Ticker-/Macro-Messung, definierte Regressionstoleranz, keine nicht erklärbare Verschlechterung; belastbare Messwerte pro Szenario. |
| A24 | Package build & CI / Graph | Ein Top-Level-Ordner, passende TOC/Bindings/Versionsstrings, Lizenz/NOTICE, alle Referenzen vorhanden; SHA stimmt, keine Dev-Dateien, kein Dependency-Kreis, korrekte CF-Flavors, eindeutige GitHub-Repo ↔ CF-Projekt ↔ Release-Tag/Commit ↔ ZIP-Root-Zuordnung sowie ausschließlich produktspezifische Publishing-Secrets; je neuem Repo Gazette-Provider/Versions-/Optionalrelation-Prüfung, BigWigs-Build ohne Upload, verifizierter Digest, automatisierter Upload nur exakt geprüfter Bytes; Fehlkonfiguration blockiert Upload. |
| A25 | Reale CF-Installation: NEXT! 2.0 oder Plugin, dazu manuelle ZIPs | Neue Required Relation NEXT!→Connect beim Fresh Install und Update vom alten NEXT! tatsächlich nachweisen; Connect vor Core verfügbar, Plugin→beide; manuell immer beide ZIPs. Keine automatische Plugin-Installation; keine überlappenden Ordner. |
| A26 | Deinstallation oder Rückversion / bereits alte SV | Versehentlich fehlendes Connect verhindert Core-Start; entfernte Hostplugins sicher inaktiv statt Legacy-Rückfall. Dokumentierte Anleitung zur bewussten Rückversion auf kompatibles Paketset; kein destruktives Löschen persönlicher Daten. |
| A27 | Externes Beispielplugin + API-Dokumentation | Ein Entwickler kann aus Template korrekt registrieren, invalidieren, diagnostizieren und deaktivieren; kein Zugriff auf private Tabellen/Secure Frames nötig. |
| A28 | Shortest Path Forever im Target Picker mit und ohne Plugin, bei fehlendem Host und mit laufender Route | Nur ein ausdrücklicher Umschalt-Klick außerhalb des Kampfes auf einen eindeutigen Questmob darf eine Route zum nächsten bekannten Spawnpunkt anfordern. Bei diesem Navigationsversuch darf auch bei Fehlern kein Zielmakro ausgelöst werden. Manuelle und fremde Routen bleiben auch pausiert erhalten. Keine Nachholung, kein Routenaufruf beim Gebietswechsel. Normaler Klick und natives Zielen funktionieren auch ohne Plugin. |

Performance, externe Host-APIs, Combatsicherheit und App-Installation sind ausdrücklich Release-Gates statt Versprechen. Dokumentiere gemessene Resultate mit konkreter Commit-/Flavor-/Hostversion und Testdaten. Kein Testname oder geplanter Fall wird als bestandener Live-Test ausgegeben.

### 13.3 Definition of Done je Implementierungs-PR

- Relevante ADR, Epic und Akzeptanz-ID(s) referenziert; Scope/Featureabsicht nachvollziehbar. Bei repo-übergreifenden Änderungen zugehörige Issues/PRs, kompatible API-/Release-Versionen, Tags/Commit-SHAs und Contract-Testresultate verlinkt.
- Aktuelle Repo-AGENTS-Regeln eingehalten; funktionierender WoWHated MCP und relevante API-/UI-/Lint-/Validierungsprüfungen mit Flavor/Build und Grenzen belegt. Fehlende MCP-Verbindung blockiert relevante Änderungen.
- Keine neue umgekehrte Dependency, kein Direktzugriff auf private andere Addon-Namespace/SV, nicht geprüfte externe API behandelt.
- Regression + neue gezielte Tests; wenn Live-Client nicht verfügbar, offen als ungetestet markieren und Release-Gate nicht fälschlich abhaken.
- Validierte Änderungen an TOC/XML/Manifests, Assets, Locales, Schema, Changelog/Release Notes und Gazette-Daten soweit betroffen.
- Ownership-/Lifecycle-/Combat-/Macro-/Error- und Performance-Regeln überprüft, stale callbacks und Cleanup abgedeckt.
- Keine Secrets oder sensible Logs; Lizenz und Attribution bei fremden Bestandteilen geprüft.
- Build- und Testresultate, bekannte Flaws/Abweichungen und Rollback klar dokumentiert. Keine Main-/Release-Aktion gegen die Nutzerfreigabe oder Protected-Branch-Regeln.

### 13.4 Go/No-Go für öffentliche 2.0

Go nur wenn: nachweislich ausgelieferte Pre-2.0-Ankündigung des Hard Cuts, Core+Connect ohne Plugins mit nativer Basisparität, Connect allein sicher inaktiv, kein Core-Start ohne Connect, ausgewählte veröffentlichungsreife Plugins mit zugesagter Hostparität und angekündigte bekannte Funktionslücken, keine ausgelagerten Legacy-Adapter im 2.0-Runtimepaket, funktionsfähige Settings-/Makro-Konformität, tatsächliche unterstützte Client-/Hostmatrix, bestätigte 1:1-Zuordnung jedes veröffentlichten Addons zu eigenem GitHub-Repository und getestete repo-übergreifende Kompatibilität, bestandene automatische Gazette-/BigWigs-Release-Gates für sämtliche neuen Produkt-Repositories, nachgewiesene MCP-Prüfungen nach ADR-12, Sicherheits-/Taint-Testfälle, reale CF-Neu-/Upgrade-Installation der neuen Pflichtabhängigkeit sowie Paket-Rollback nachgewiesen sind. Keine ungelösten kritischen Startup-, Datenverlust-, Provider-Ownership- oder Protected-Action-Fehler. Alle übrigen bekannten Einschränkungen stehen verständlich in Release Notes und Plugin-Kompatibilitätsseite. Ausnahmen nur mit expliziter Produktentscheidung und begründetem Risiko.

---

## 14. Entwickler-Ökosystem, Marketing und Support

### 14.1 Öffentliches Plugin SDK (nach API-Freeze)

- Einsteiger-Guide „Build your first NEXT! integration“, 5–10-Minuten-Quickstart als Ziel (erst bei tatsächlichem Onboarding testen, nicht versprechen), dokumentierte Installations-/TOC-/Manifestbeispiele, vollständiger API- und Datenvertrag mit `ready/empty/error`, Versionen/Capabilities, Host-Lifecycle, settings scopes, Security/Combat-Regeln, Testmatrix und Support.
- Templates: minimaler Guide-TargetSource; Tracker-Overlay mit deklarativem UI-Slot und sicheren Lifecycle-Hooks; Rare-/Farming-Source; optional reine UI-Bridge. Beispielplugin (kleine Originalimplementierung), Mock-Host-/Engine-Tests und Contract-Test-Vorlage. Keine fremden Addon-Inhalte ohne Berechtigung kopieren.
- Externer Entwickler kann ein eigenes `NEXT! for <Host>` Plugin veröffentlichen (Pflicht: NEXT! und Connect) **oder** optionale Connect-Anbindung im Hostaddon anbieten. Wenn die eigentliche Hostsoftware selbst ohne NEXT! funktionieren soll, Feature-Detection/optionale Anbindung bei Late Load und erfolgreichem Engine-Handshake; fehlendes Connect/Core darf übrige Hostfunktionen nicht blockieren. Keine zyklischen TOC-Abhängigkeiten. Core-Direkt-API für Anbieter ohne aktive Connect-Adapterdienste dokumentieren (Core selbst benötigt zwingend Connect).
- Host-Plugin darf offizielle Integration nicht still überschreiben. Stabile eindeutige Developer-ID, logische Quellenkonflikte im Manager anzeigen; User entscheidet/definierter Ownership-Policy. Katalogeintrag freiwillig nach Prüfung kompatibler Vertragsversion, Maintainer und Hostidentität; eigene CF-Links und Status. Externe Projekte nicht automatisch als offiziell oder sicher markieren.
- API-Änderungen in versionierten Entwicklernotes, Deprecation-Fenster und Kompatibilitätsmatrix kommunizieren. Contract-Tests als Teil jedes offiziellen Release und in SDK verfügbar. Dokumentation je API-Version und minimaler getesteter Release.

### 14.2 Produktfamilie auf CurseForge

Positionierung (Entwürfe, nicht veröffentlichen ohne Freigabe):

- **NEXT!** — Smart Targeting / gemeinsame Engine, benötigt ab 2.0 zwingend NEXT! Connect. Native Questziele und eigene Ziellisten mit Basispaar, weitere Hostintegrationen nur mit jeweiligem Plugin.
- **NEXT! Connect** — zwingendes Integrationsframework, zentrale Registry, gemeinsame Pluginverwaltung und erweiterbare SDK-Services. Lädt vor NEXT!, wartet ohne Engine ohne Targeting. Keine konkreten Hostadapter.
- **NEXT! for <Host>** — eigenständiges, kleines freiwilliges Plugin für einen konkreten Host. Benötigt NEXT! und NEXT! Connect, aktiven Host in kompatibler Version. Konkrete belegbare Funktionen und aktuelle Flavors; Hostrelation/Installation klar erklären.

Connect und bestehende NEXT!-Projektbeschreibung verlinken passende veröffentlichte Plugins; Plugins verlinken Core, Connect, Host und Dokumentation. CF-Required-Relations nur für technisch notwendige Projekte. Community-Kooperation: Hostentwickler nach öffentlicher Schnittstelle/offiziellen Integrationsmöglichkeiten fragen, Transparenz zur jackNine-Rolle, kein Spam oder vorausgesetztes Promotionversprechen. Eigene Projekte erst nach funktionalem MVP und belegter Nutzerrelevanz freischalten. Einheitliche visuelle Familie (eigenes Design, Hostname und klare Abhängigkeitsangabe), keine unberechtigte Übernahme von Hostlogos/Grafiken. Eigene Release-, Issue-Tracker- und Supportpfade pro Addon-Repository mit konsistenten Produkt-/Provider-/Flavor-Labels. Übergeordnetes 2.0-Issue und Ökosystem-Index zentral in `simonjacknine/next`; betroffene Issues und PRs repositoryübergreifend verlinken. Gemeinsamer Discord und gemeinsame FAQ. Bestehende Produktbeschreibung beschreibt den tatsächlichen Übergang und nicht vorschnell den Endzustand.

### 14.3 Support, Diagnose und Erfolgsmessung

Support-Diagnose (lokal/opt-in) erweitert vorhandenen NEXT!-Feedbacksnapshot um Produkt-/API-Versionen, Flavor/Build, Plugin- und Host-Versionen, Provider-Owner (`native`/`plugin`/`external`; `legacy` nur für Pre-2.0-Diagnose), Aktivstatus/reason, letzte valide Revision, begrenzte Kandidaten-/Error-Zähler, Pending-Combat-/Macro-Ownership-Status und genaue kompatible Pakete. Keine personenbezogenen Daten oder vollständigen SavedVariables zur Standarddiagnose. Historischen Diagnose-/Feedbacklink weiter unterstützen, Datenformat versionieren, auf älteren Nutzerreports korrekt reagieren.

Messung anhand tatsächlicher, verifizierbarer Werte: Anteil gemeldeter provider-spezifischer vs. Core-Fehler, Zeit zur Fehlerbehebung, unabhängige Plugin-Releasezyklen, Tests/Regressionen, fehlgeschlagene Installationen, freiwillige Integrationen Dritter, echte Nutzer-/Community-Rückmeldungen. Getrennte Projekt-Downloads nicht addieren und als Nutzerzahl ausgeben. Keine Aussagen zu mehr CF-Punkten oder Reichweite ohne belastbare Quellen; keine künstliche Download-/Reward-Manipulation. Strategischer Gewinn ist gemeinsame Engine, kohärente Wartung, Fehlereingrenzung und realer eigener Spielermehrwert.

---

## 15. Risiken, offene Entscheidungen und Quellen
16. Abschluss und nächster konkreter Entwicklungsschritt

### 15.1 Risikoregister

| Risiko | Eintritt/Auswirkung (qualitativ) | Gegenmaßnahme |
|---|---|---|
| Bestandsnutzer verlieren Hostfunktionen ohne Plugin | Gewollter Major-Schnitt nach Ankündigung / hoher Kommunikationsbedarf | ADR-10: Pre-2.0-Ankündigung, echte Plugin-Verfügbarkeit soweit zugesagt, Required-Connect-Installations-/Updatetests, nichtdestruktive Datenmigration, klare Hinweise/Recovery; kein Legacy-Fallback. Gates A14–A16. |
| Doppelte Zielkandidaten, Hooks, Makros oder UI | Mittel / hoch | Eindeutige logische IDs, aktive Owner/Generation, gemeinsamer Registry-/Scheduler-/Action-Vertrag, Handoff-/Obsolete-Callback-Tests. |
| Breaking Host-/WoW-API, RareScanner-DB-Änderung | Hoch / hoch | Host-/Flavor-Capabilities, defensive Adapter, Quarantäne, bounded Abfragen, unabhängige Plugin-Hotfixes, keine Sandbox-Garantie. |
| Inkompatible gemischte Paketversionen | Hoch / hoch | Connect-first-Release, API-/Capability-Handshake des Pflichtpaars, Updatefolge testen; inkompatibles Core/Connect sicher inaktiv, inkompatible Plugins einzeln isolieren. |
| Taint / geschützte Action-/Binding-/Overlayfehler | Mittel–hoch / sehr hoch | Core-only secure Ownership, Row/Combat/Editor/Actual-client-Matrix, AGENTS-Regeln; keine unbelegte Taint-Free-Garantie. |
| Settings/Bindungs-/Macro-Datenverlust oder Rollbackproblem | Mittel / sehr hoch | unveränderte Ordner und IDs, explizite schema-/Scope-Migration, nichtdestruktive Projections, fixtures, Restore-Anleitung. |
| Zu viele Projekte erhöhen Wartungs-/Supportaufwand | Hoch / mittel–hoch | Versionierte gemeinsame Packager-/CI-Vorlagen und SDK-Verträge, produktspezifische Repositories mit verlinkten Issues/PRs, abgestimmte Contract-/Integrationstests und Release-Sets, gemeinsamer Discord, reale MVPs statt leerer Projekte. Expliziter Mehraufwand für Repo-Pflege und Versionskoordination. |
| Connect ohne ausreichenden eigenen Nutzen | Mittel / mittel | echte gemeinsame Services (Registry, Lifecycle, Settings, Diagnose, Helper), null Plugins ohne zusätzliche Verarbeitung, Core API direkt für schlanke Anbieter. |
| Build-/CF-Paketkollision oder falsche Abhängigkeiten | Mittel / hoch | ein eindeutiger Ordner pro ZIP, Manifestprüfung, reale CF-Installations-/Updatetests, saubere DAG. |
| Leistungsverschlechterung trotz Modulsplit | Mittel / hoch | Baseline- und Budgetmessung; keine zusätzlichen Dauerloops/Allokationen, zentrale Cache-Invalidation, nachvollziehbare Perf-Gates. |
| Falsche Produkt-/Kompatibilitätsversprechen | Mittel / hoch | Primärquellen, echte Testprotokolle, bestätigte Versionen/Flavors, Grenzen und offene Fälle angeben. |
| SDK/Open-Plugins missbrauchen Verträge oder Hostprivat-API | Mittel / hoch | deklarative, limitierte API, Validator, Fehlerisolierung, Source-ID/Ownership, keine fremden User-/Frame-/Macro-Intrusives; Drittanbieter nicht automatisch vertrauenswürdig. |
| Lizenz-/Redistributionsprobleme | Mittel / hoch | Core-Lizenz/Lib-Notices, Host-Lizenzen und API-Rechte vor Übernahme prüfen, keine fremde Software/assets ohne Erlaubnis paketieren. |

### 15.2 Entscheidungsliste vor Implementierung/Release

| Thema | Status | Empfohlener Entscheidungszeitpunkt |
|---|---|---|
| Zielarchitektur Connect als Foundation ← Required von NEXT! ← optionale Plugins (benötigen beide) | **Vom Nutzer bestätigt, korrigiert** | Festgelegt für NEXT! 2.0, ohne zirkuläre TOC-/CF-Dependency. |
| NEXT! benötigt Connect zwingend; unveränderte technische Identität | **Vom Nutzer bestätigt** | Core `QuestTargets`; Connect bootstrapt zuerst und wartet auf registrierte Engine; beide notwendig für Targeting. |
| Eigenständige GitHub-Repositories je CurseForge-Addon (G5/ADR-07) | **Vom Nutzer bestätigt**: 1:1-Zuordnung, kein Monorepository. | Verbindliches Ziel für jedes veröffentlichte Produkt; konkrete Repo-Namen sind Vorschläge, Anlage durch Projektinhaber. |
| Automatische Gazette-/BigWigs-CurseForge-Pipeline und verbindlicher WoWHated MCP | **Vom Nutzer bestätigt** (ADR-11/12). | Ab Repository-Anlage; tatsächliche MCP-Erreichbarkeit und automatische Upload-Pipeline vor erster Releasefreigabe prüfen. |
| Endgültige Namen/Ordner/CF-Slugs, Marken-/Host-Namensregeln | Vorschlag, CF-IDs/Slugs noch nicht vorhanden | Vor Anlegen erster separater Produkte. |
| API-Signaturen/Capabilities/SDK-Versionen | Entwurf mit verbindlichen Zuständigkeitsgrenzen | API-Review/Freigabe in E02/E03. |
| Pilotadapter und Reihenfolge | OpenXP + passender geprüfter Tracker empfohlen | Nach Baseline-/Host-Risikoanalyse (E00). |
| Auslagerung Bartender4 | Plugin-Brücke vorgeschlagen; Altpfad entfällt mit 2.0, ggf. Funktionslücke wie für andere Hostadapter ankündigen | E08 mit Baselineparität und tatsächlichem Nutzen. |
| Host-CF-Relation / TOC-Required vs Optional je Plugin | Grundregel festgelegt, pro Host prüfen | Vor Pluginrelease/CF-Metadaten. |
| Settings-Verantwortung je Key, RareScanner/SilverDragon und Account-/Char-Scope | Mapping beginnen, detailliertes schema pro Modul noch auszuarbeiten | E00/E01/E04 vor Migration. |
| Performancegrenzen, Quarantäne-/Backoff-Budgets | Keine unbelegten Zahlen angenommen | E00 messen, E02/E03 festlegen. |
| Zeitpunkt/Freigabe Legacy-Endzustand | **Vom Nutzer bestätigt:** Pre-2.0-Ankündigung; abruptes Entfernen beim 2.0-GA-Cutover, kein Legacy-Fallback. | E09/E10; nach nachgewiesener Ankündigung und geprüfter Pflichtinstallation/Cutover. E11 ist Stabilisierung, keine ausstehende Legacy-Entscheidung. |
| DungeonJournal/Raid- oder erweiterte Target-Studio-Features | Zukunft; konkrete API/Actions nicht verifiziert | Eigenes Konzept/Task nach Plattformstabilität. |
| Github-/CF-Publishing und endgültige Releasefreigabe | Nicht erteilt durch Konzept | E09/E10; tatsächliche autorisierte Releaseentscheidung. |

### 15.3 Quellen zum Analysestand

**Referenzmodell und Addon-Distribution**

- [Addon Gazette: BigWigs-Integration](https://github.com/simonjacknine/addongazette/blob/main/docs/BIGWIGS.md), [Workflow-Vorlage](https://github.com/simonjacknine/addongazette/blob/main/docs/provider-bigwigs.yml), [Gazette CurseForge-Publish-Workflow](https://github.com/simonjacknine/addongazette/blob/main/.github/workflows/curseforge-publish.yml).

- [BagBrother – Beschreibung](https://www.curseforge.com/wow/addons/bagbrother), [Bagnon – Beschreibung](https://www.curseforge.com/wow/addons/bagnon), [Bagnon – Required Dependencies](https://www.curseforge.com/wow/addons/bagnon/relations/dependencies)
- [CurseForge File and Project Types / Default Relations](https://support.curseforge.com/support/solutions/articles/9000197242), [Creating and Submitting a Project / Required Dependency](https://support.curseforge.com/support/solutions/articles/9000197241-creating-and-submitting-a-project) – genaues App-Verhalten, transitive Installation und Updates praktisch verifizieren.
- [WoW TOC Format](https://warcraft.wiki.gg/wiki/TOC_format), [WoW AddOn Loading Process](https://warcraft.wiki.gg/wiki/UI_code_load_order), [Creating AddOn Dependencies](https://addonstudio.org/wiki/WoW:Creating_AddOn_dependencies) – Flavorabweichungen mit passenden Client-/WoW-API-Referenzen prüfen.

**NEXT!-Originalquellen (read-only via ChatGPT GitHub Connector überprüft; statische Analyse)**

- [Repository auf analysiertem Commit](https://github.com/simonjacknine/next/tree/bc716bed15835a7fc07e332dd49103edff8afa6d), [Release v1.9.18](https://github.com/simonjacknine/next/releases/tag/v1.9.18), [CurseForge NEXT!](https://www.curseforge.com/wow/addons/next)
- [Core README](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/README.md), [QuestTargets.toc](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/QuestTargets.toc), [Bindings.xml](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/Bindings.xml)
- [Main.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/Main.lua), [RestedXP.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/RestedXP.lua), [Core.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/Core.lua), [Resolvers.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/Resolvers.lua)
- [Master.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/Master.lua), [MasterMacro.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/MasterMacro.lua), [Preferences.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/Preferences.lua), [TrackerOverlay.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/TrackerOverlay.lua), [RareScanner.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/RareScanner.lua), [PickerLaunchers.lua](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/QuestTargets/PickerLaunchers.lua), [Issue #41](https://github.com/simonjacknine/next/issues/41)
- [AGENTS.md](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/AGENTS.md), [tools/client-versions.json](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/tools/client-versions.json), [tools/curseforge.json](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/tools/curseforge.json), [Packaging](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/tools/package_quest_targets.ps1), [CF Publish](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/tools/publish_curseforge.py), [Testverzeichnis](https://github.com/simonjacknine/next/tree/bc716bed15835a7fc07e332dd49103edff8afa6d/tests), [Patch Notes Guide](https://github.com/simonjacknine/next/blob/bc716bed15835a7fc07e332dd49103edff8afa6d/docs/patch-notes-guide.md)
- Projektinterne JackNine-Marketingregeln: Produktwahrheit, tatsächliche Versionen/Quellen, offener Communitybezug, Fremdlizenzen, keine autonomen Posts. Nicht öffentliche Informationen nur zur Planung und nicht zur externen Veröffentlichung.

---

## 16. Abschluss: Der nächste konkrete Entwicklungsschritt

**E00 und E01 beginnen: den heutigen vollständigen NEXT!-Funktionsstand als Baseline sichern und die generische Ranking-/Targeting- und Aktionslogik zunächst innerhalb des bestehenden Addons aus RestedXP/Main/Master/MasterMacro entkoppeln.** Darauf bauen Core-API, Connect und die Pilotplugins auf. Keine sofortige Dateiauslagerung oder öffentliche rechtzeitige Ankündigung eines nicht getesteten Features.

Das Masterkonzept definiert den Umfang und klare Verantwortlichkeiten für das spätere Refactoring. Der bestätigte Kern ist die Drei-Ebenen-Hierarchie mit verpflichtendem Connect für NEXT!, angekündigtem Hard Cut der Hostadapter in 2.0 und eigenem GitHub-Repository je veröffentlichtem CurseForge-Addon, obligatorischer Gazette-/BigWigs-Release-Automation für neue Repos und verbindlichem WoWHated MCP in jeder Entwicklungsumgebung (G5/G9/G10, ADR-01/02/03/07/10/11/12). Die API-Verträge, Namen, Reihenfolge und Migration sind konkrete Entwürfe mit dokumentierten offenen Entscheidungen. Erst die Umsetzung, automatisierten Tests, tatsächlichen Client-/Host-Überprüfungen und CF-Installation können die endgültige technische Machbarkeit und Featureparität belegen.
