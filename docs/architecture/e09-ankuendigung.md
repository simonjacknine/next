# Next! 2.0 · Einmalige Vorankündigung beim Login

[Roadmap #156](https://github.com/simonjacknine/next/issues/156) · [Interaktiver Fensterentwurf](e09-login.html) · [Installationsmatrix](e09.md) · [Projektübersicht](e09-curseforge.md)

Die letzte **1.9.23-Vorschau** läuft mit den bisherigen Integrationen. Die **2.0.0-alpha.13** enthält ein [eigenes Willkommensfenster](#willkommen-in-20) und die Starthilfe für fehlendes Connect. Die beiden Pakete sind getrennte Teststände. Die Webseite zeigt Beispielprofile in Deutsch und Englisch. Das Addon hat 13 Sprachen und ermittelt das Profil lokal.

## Deutsch · Ankündigung

**Wichtige Ankündigung**

### Next! 2.0 erscheint mit dem nächsten Update

Vielen Dank, dass du Next! nutzt und uns hilfst, es weiter zu verbessern.

Next! unterstützt **20 weitere Addons**. Nach einem RareScanner-Update kam es bei einigen Spielern zu kurzen Freezes beim Zonenwechsel – um nur eine Integration zu reparieren, musste bisher immer das gesamte Next! aktualisiert werden.

Mit Next! 2.0 ziehen diese Integrationen in eigene, optionale Plugins um. So lassen sie sich unabhängig und sicher aktualisieren. QuestieDB und Addon Gazette funktionieren weiterhin direkt eingebaut.

Ab Version 2.0 arbeiten **Next! und Next! Connect** als Paar zusammen (Addon-Manager laden es meist automatisch mit; bei manueller Installation kommt einfach der Ordner NextConnect dazu). Alle Plugins sind optional – du installierst nur, was du wirklich nutzt.

| Erforderlich (Basis-Paar) |   | Beispiel · Questie |
| :---: | :---: | :---: |
| Next! **+** Next! Connect | ← | Next! for Questie |
| Targeting · Plugin-Brücke | | |

Heute musst du nichts ändern. Deine Einstellungen, Ziele, Tastenbelegungen und Makros bleiben erhalten.

**Was brauche ich für 2.0?** · **Verstanden**

### Persönliche Checkliste

**Was brauche ich für 2.0?** aktualisiert die Liste für den gerade eingeloggten Charakter. Die Markierungen zeigen den erkannten Stand. Ein Klick installiert keine Addons.

| Bereich | Anzeige bei Questie und RareScanner |
| --- | --- |
| Immer erforderlich | [x] Next! · [ ] Next! Connect |
| Optional | [ ] Next! for Questie · [ ] Next! for RareScanner |
| Direkt unterstützt | QuestieDB und Addon Gazette, sofern erkannt |

Nutzt du **CurseForge, WowUp oder Wago**? Beim Update auf 2.0 sollte Next! Connect automatisch mitinstalliert werden. Bei manueller Installation lädst du Next!, Next! Connect und die gewünschten Plugins aus der Liste herunter.

- Das Fenster prüft ausschließlich die bekannten Addon-Ordner. Ein laufendes Addon hat für das Beispiel Vorrang vor einem aktivierten, noch ungeladenen Addon. Die Abfrage der Aktivierung bezieht sich auf den Spieler über dessen GUID, wie in Blizzards `Blizzard_AddOnList/AddonList.lua`. Weder die GUID noch die Liste werden gespeichert.
- `RXPGuides` steht für RestedXP, `EllesmereUIQuestTracker` für EllesmereUI. `WoWPro` und `WoWPro_Leveling` teilen einen Eintrag. Dasselbe gilt für `DaylightUI` und `DaylightUI_Quests`.
- Ohne passende Addons zeigt das Fenster „Für dein Setup keine Plugins nötig!“. Bei fehlender Erkennung dient RestedXP als Beispiel. Die Checkliste benennt eine fehlgeschlagene Erkennung ausdrücklich.
- Beim ersten Schließen erscheint einmal **[Next!] Vorbereitung auf 2.0 – mit /qt 2.0 kannst du deine persönliche Addon-Checkliste jederzeit wieder öffnen.**.

## So bleibt der Login angenehm

- **Einmal automatisch** für die gesamte Umstellung, auch bei abgeschalteten automatischen Patchnotes. Der Hinweis gilt für alle Charaktere, die dieselben accountweiten SavedVariables dieses WoW-Clients lesen. Keine Synchronisation zwischen Installationen oder Spielvarianten versprechen. Die Aktivierung gehört allein in die dafür vorgesehene 1.9.x-Vorabversion. Das Ausführen der 2.0-Alpha darf die Meldung weder auslösen noch als gelesen markieren.
- **Ruhiger Zeitpunkt.** Nach Login, geladenen Variablen und Betreten der Welt kurz warten. Bei Kampf, Ladebildschirm, laufendem Tutorial, Datenbankhinweis oder Profilfrage auf das nächste sichere Ereignis beziehungsweise das Schließen des betreffenden Fensters warten. 1,5 Sekunden nach dem Login startet die erste Prüfung. Nur solange der Hinweis aussteht, prüft zusätzlich der vorhandene Sekundentakt von Next!, ob die Eingabe oder der Dialog beendet ist. Keine konkurrierenden automatischen Patchnotes in diesem Login. Manuell bleiben sie erreichbar. Nie eine laufende Eingabe unterbrechen.
- **Sofort weiterspielen.** Kein abgedunkelter Vollbildschirm, kein Ton, keine Zeitvorgabe, kein Pflichtklick durch weitere Seiten. Das verschiebbare Fenster lässt sich über „Verstanden“ oder „Schließen“, X, Escape oder die Gamepad-Zurücktaste schließen. Es fängt Eingaben nur innerhalb seiner Fläche ab. „Zurück“ in den Details führt zur Hauptansicht.
- **Bewusst geschlossen.** Nur diese Schließaktionen setzen die eigene Kampagnenkennung `QuestTargetsNewsDB.connectNoticeSeen` auf `pre2-connect-v1`. Charakterwechsel, Sprachwechsel, Folgepatch und `/reload` lösen danach keine erneute automatische Anzeige aus. Ein programmgesteuertes Verbergen zählt nicht als Bestätigung. Bei Kampfbeginn sofort verbergen, danach die zuletzt offene Seite ohne erneute Animation wiederherstellen. Bei Abbruch vor dem ersten Lesen bleibt die Mitteilung ausstehend.
- **Nachlesen.** Mit `/qt 2.0` oder über „Patchnotes“ und „Ankündigung zu Next! 2.0“ lässt sich der Hinweis erneut öffnen. Die Rückkehr zu den Patchnotes behält deren Position. Keine Änderung an `showAutomatic`, Tutorialfortschritt oder gespeicherten Ziel-, Makro- und Profileinstellungen.
- **Lesbarkeit.** Drei gleich große dunkle Felder, ein Plus für das Basispaar und ein Pfeil vom Beispiel zu Connect. Die einleitende Animation dauert zwei Sekunden. Reduzierte Bewegung, kein passendes Plugin und manuelles Öffnen überspringen sie. Die Schaltflächen bleiben beim Scrollen erreichbar.

## English · Announcement

**Important announcement**

### Next! 2.0 is coming in the next update

Thank you for using Next! and helping us improve it.

Next! works with **20 other addons**. Recently, a RareScanner update caused zone-change freezes for some players—and fixing a single integration meant updating all of Next!.

With Next! 2.0, integrations move into separate, optional plugins so each one can be updated on its own. QuestieDB and Addon Gazette will continue to work built-in.

Starting with 2.0, install both **Next! and Next! Connect** (addon managers usually grab it automatically; manual users just add the NextConnect folder). All plugins are optional—only install the ones for addons you actually use.

| Required (Core Pair) |   | Example · Questie |
| :---: | :---: | :---: |
| Next! **+** Next! Connect | ← | Next! for Questie |
| Targeting · Plugin Bridge | | |

No changes needed today. Your settings, targets, keybinds and macros stay in place.

**What will I need for 2.0?** · **Got it**

### Personal checklist

Using **CurseForge, WowUp, or Wago**? Next! Connect should install automatically when you update to 2.0. Manual users, download Next! + Next! Connect + any plugins listed above that you want to use.

**[Next!] Preparing for 2.0 — type /qt 2.0 anytime to view your personal 2.0 addon checklist.**

## Willkommen in 2.0

**Beim ersten erfolgreichen Login mit Next! 2.0 und Next! Connect** erscheint ein eigenes Fenster. Es erklärt, dass die gewohnte Zielauswahl mit beiden Addons funktioniert. Für die Anbindung anderer Addons gibt es jetzt eigene optionale Plugins. QuestieDB und Addon Gazette bleiben direkt unterstützt. Über `/nextconnect` verwalten Spieler ihre Plugins. `/qt 2.0` öffnet die Meldung erneut.

- „Ankündigung zu 2.0 verpasst?“ öffnet unten links die archivierte Ankündigung aus 1.9.23. Die Grafik verwendet die bereits ermittelte Addon-Liste. „Zurück“, X, Escape und die Gamepad-Zurücktaste führen zur selben Seite der Liste zurück. Das Nachlesen ändert weder den Lesestatus der Begrüßung noch den der Vorankündigung.
- Das Fenster funktioniert auch nach einem direkten Update von 1.9.22, nach gelesener Vorankündigung und mit abgeschalteten automatischen Patchnotes. Der erfolgreiche Start setzt weder `connectNoticeSeen` noch `seenVersion`.
- Nach Login, geladenen Variablen und Betreten der Welt wartet das Fenster auf einen freien Moment. Tutorial, Profilfrage, Datenbankhinweis, Texteingabe und Patchnotes haben Vorrang. Kampf und Ladebildschirm unterbrechen das Fenster. Der vorhandene Sekundentakt greift nur ein, solange die Anzeige noch aussteht.
- Erst „Verstanden“, X, Escape oder die Gamepad-Zurücktaste in der Hauptansicht speichern die Version in `QuestTargetsNewsDB.connectWelcomeSeen`. Das gilt für alle Charaktere mit denselben accountweiten Daten. Das Fenster ersetzt die automatischen Patchnotes dieser Version. Spätere Updates beachten wieder die normale Einstellung.
- Connect liefert über den beim Handshake übergebenen internen Leser `GetIntegrationInventory()` beim Öffnen die installierten unterstützten Addons. WoW meldet über `C_AddOns.DoesAddOnExist` auch deaktivierte Addons. Für den Aktivierungsstatus eines Plugins prüft Connect gegebenenfalls `C_AddOns.GetAddOnEnableState` mit der aktuellen Spieler-GUID. Die Liste und die GUID werden nicht gespeichert.
- Die Tabelle zeigt Addon, exakten Paketnamen und Status. Fehlende Plugins stehen oben. Mausrad oder Pfeile blättern durch jeweils sechs Zeilen. Die Anzeige liest keine externen Addon-Daten beim Blättern. Sie öffnet keine Links, kopiert nichts und ändert keine Einstellungen.
- „Aktiv“ setzt eine aktive Integration voraus. „Installiert“ bestätigt nur, dass das Plugin vorhanden ist. Bei „Deaktiviert“ ist es in Connect oder für den Charakter ausgeschaltet. „Integriert“ kennzeichnet QuestieDB und Addon Gazette.
- „Fehlt“ erscheint bei bestätigtem Fehlen auf einem unterstützten Client. Die [Client-Matrix](e09-clients.md) bestimmt die Verfügbarkeit für jedes Plugin. Auf anderen Clients erscheint bei fehlendem Plugin „Nicht verfügbar“. Bei unklarer Installation erscheint „Unbekannt“. Ein älteres Connect ohne die Listenfunktion erhält einen Aktualisierungshinweis.
- Die Stummschaltung von Chathinweisen bleibt wirksam. In der Bestandsliste sind auch diese Addons sichtbar.
- Nur das modulare Paket lädt `ConnectAnnouncement.lua` und `ConnectWelcome.lua` nach `ConnectRequired.lua`. Fehlt Connect, bleibt die Willkommensmeldung bis zum erfolgreichen Start ausstehend.

### Prüfgrundlage

Lua-5.1-Simulation mit den gepackten Addons auf den Interfaces 11509, 16001, 20506, 50504 und 120107. WoWHated MCP bestätigt die nativen Fenstervorlagen und Ereignisse. Blizzards `Blizzard_StaticPopup/StaticPopup.lua` enthält `StaticPopup_IsAnyDialogShown` in allen fünf UI-Quellen. Vier API-Indizes melden die globale Funktion als unbekannt. Das Fenster prüft ihre Verfügbarkeit zur Laufzeit. Die Indizes sind teils älter als die Client-Pins. TBC teilt den Classic-API-Index. Die tatsächliche Darstellung und Eingabesteuerung bleiben im Client zu prüfen.

## Getrennte Prüfung der 2.0-Alpha

1. **Nur Next!** Beim Login erscheint einmal eine Hilfe im Spiel und im Chat. `/qt` öffnet die Hilfe wieder. Ohne erfolgreichen Connect-Start bleiben Makros und gespeicherte Einstellungen unberührt.
2. **Next! Connect deaktiviert** Die Schaltfläche aktiviert Connect nur für den aktuellen Charakter. Das Spiel lädt die Oberfläche erst nach bestätigter Aktivierung neu. Bei fehlender API oder nicht lesbarer Spielerkennung bleibt die manuelle Hilfe. Für inkompatible Versionen erscheint ein Aktualisierungshinweis.
3. **Beide aktiv** Der normale Start und die gewohnte Zielauswahl funktionieren ohne optionale Plugins. Die neue Meldung erklärt den Wechsel und zeigt den Status der Plugins zu installierten Addons. Zusätzlich zeigt Connect einmal pro Account und fehlendem Plugin einen Chat-Hinweis. Die [Client-Matrix](e09-clients.md) legt fest, welche Plugins der jeweilige Client anbietet. `/nextconnect mute Questie` unterdrückt den Hinweis für Questie. `/nextconnect unmute Questie` erlaubt wieder einen Hinweis beim nächsten Login. Vorhandene deaktivierte Plugins lösen keine Downloadempfehlung aus.
4. **Rückwechsel** In einer Testkopie auf 1.9.23 zurückwechseln. Eigene Ziele, persönliche Makros, Tasten, gemeinsame Einstellungen und den Lesestatus auf zwei Charakteren vergleichen.

## Vor einer Veröffentlichung

- Die [CurseForge-Projekte](e09-curseforge.md) anlegen und die bestätigte Projekt-ID und den Slug von Connect eintragen. Das 2.0-Uploadskript setzt die Pflichtbeziehung und verweigert ohne gültige Angaben den Upload. Nur die Diagnose-Alpha nutzt `OptionalDeps: NextConnect, QuestieDB`. Die [reguläre 2.0-TOC](e09-installation.md) verlangt NextConnect bereits vor dem Start des Core. Die Installationshilfe muss daher auch außerhalb des Spiels verfügbar sein.
- In Wago die entsprechende Pflichtbeziehung am Projekt eintragen. Neuinstallation und Update von 1.x auf 2.0 in CurseForge, WowUp und Wago tatsächlich prüfen. Die automatische Installation ist noch offen.
- Das Starter-ZIP auf GitHub neben den Einzelpaketen bereitstellen. Für den Einzelupload an CurseForge nur das geprüfte Core-ZIP verwenden.
- Die Aussagen zu automatischen Downloads und die unterstützten Spielversionen vor Freigabe mit den Plattformen abgleichen. Eine Ingame-Abnahme und die Veröffentlichung stehen aus.
