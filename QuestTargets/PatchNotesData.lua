-- Generated from CHANGELOG.md and docs/changelog/*.md by tools/update_patch_notes.ps1.
local _, NS = ...
NS.PatchNotesData = {
    deDE = {
        { version = "1.9.24", date = "Vorschau", sections = {
                { title = "Datenschutz", items = {
                    "Beim Schließen von **Diagnose kopieren** wird der Bericht im Fenster gelöscht. Die Markierungsoptionen erklären, was deine Gruppe sehen kann.",
                }},
            }},
        { version = "1.9.23", date = "30.12.2026", sections = {
                { title = "Ankündigung zu Next! 2.0", items = {
                    "**Letztes Update der Reihe 1.x.** Heute musst du nichts ändern. Die Ankündigung erscheint einmal pro Account beim Login, auch bei abgeschalteten automatischen Patchnotes.",
                    "Mit **/qt 2.0** und **Was brauche ich für 2.0?** siehst du, welche optionalen Plugins zu deinen aktiven Addons passen. Ab dem nächsten Update brauchst du **Next! und Next! Connect**.",
                }},
                { title = "Einstellungen", items = {
                    "Im **Gamepad-Modus** ersetzen **Schieberegler** die Auswahlmenüs, die deine Eingaben in den Einstellungen blockieren konnten.",
                }},
            }},
        { version = "1.9.22", date = "28.12.2026", sections = {
                { title = "Zielsuche", items = {
                    "Nach einem Fehlversuch berücksichtigen der **Master-Button**, sein Tastenkürzel und das **Next!-Makro** ein Quest- oder Guide-Ziel erneut, sobald sein Namensbalken erscheint. Beim Weiterlaufen bleiben die übrigen Ziele in der Suche.",
                }},
            }},
        { version = "1.9.21", date = "27.12.2026", sections = {
                { title = "Zielsuche", items = {
                    "Findet Next! beim Laufen kein Ziel, prüft es beim nächsten Versuch weitere Quest- und Guide-Ziele. Der **Master-Button**, sein Tastenkürzel und das **Next!-Makro** teilen sich den Suchfortschritt auch ohne **Meine Ziele**.",
                }},
                { title = "WoW Forever", items = {
                    "Fehlt **QuestieDB**, zeigt Next! beim Einloggen einen eigenen Hinweis. Im **Gamepad-Modus** schließt er sich, sobald du losläufst.",
                }},
            }},
        { version = "1.9.20", date = "24.12.2026", sections = {
                { title = "Meine Ziele", items = {
                    "Wenn du **Meine Ziele** in die Suche einbeziehst, kannst du gespeicherte freundliche NPCs mit dem **Master-Button**, seinem Tastenkürzel oder dem **Next!-Makro** erneut anvisieren.",
                    "Wenn ein Klick nicht für alle Ziele reicht, gibt der **Master-Button** Questzielen Vorrang vor gespeicherten Zielen. Möchtest du nur deine eigene Liste durchsuchen, aktiviere unter **Buttons & Leiste** den Button **Meine Ziele**.",
                    "Findet Next! beim Laufen kein Ziel, durchsucht es beim nächsten Klick die übrigen Namen in der Liste.",
                }},
            }},
        { version = "1.9.19", date = "23.12.2026", sections = {
                { title = "Zielauswahl", items = {
                    "**Neu – Routen in WoW Forever.** Mit **Shortest Path Forever** und **QuestieDB** kannst du dir außerhalb des Kampfes per **Umschalt + Linksklick** auf ein Questziel oder einen Eintrag unter **Meine Ziele** den Weg zum nächsten bekannten Spawnpunkt zeigen lassen. Ist nur einer bekannt, geht das auch über Kontinente hinweg. Der Tooltip zeigt beide Klickaktionen.",
                    "**Neu – Öffnungsrichtung.** An waagerechten Leisten kannst du die Zielauswahl **nach unten** öffnen. An senkrechten Leisten wählst du **links** oder **rechts** oder lässt Next! die Seite mit mehr Platz wählen. Der **Pfeil** zeigt auch am Bildschirmrand, auf welcher Seite sich die Auswahl öffnet. Das funktioniert auch mit **Bartender4**.",
                    "Unter **Meine Ziele** kannst du jetzt auch freundliche NPCs speichern und anvisieren, ohne sie anzugreifen.",
                    "Bei geschlossener **Zielauswahl** aktualisiert Next! beim Laufen nur die Reihenfolge der Ziele. Neue Wegpunkte lösen keine erneute Questabfrage aus, solange der Questfokus gleich bleibt.",
                }},
                { title = "Questie", items = {
                    "Beim Verschieben des Questie-Trackers bleiben die **Next!-Symbole** neben ihren Quests. Beim Verkleinern verschwinden sie schon während des Ziehens, sobald sie nicht mehr in den Rahmen passen.",
                }},
            }},
        { version = "1.9.18", date = "22.12.2026", sections = {
                { title = "Questie", items = {
                    "Die **Next!-Symbole** passen sich der Größe der Questie-Schaltflächen an und folgen den Quests beim Scrollen. Wenn du den Tracker verkleinerst oder ausblendest, verschwinden Symbole außerhalb des sichtbaren Bereichs sofort.",
                }},
                { title = "Feedback", items = {
                    "**Diagnose kopieren** markiert die Daten fürs Feedbackformular. Kopiere sie mit **Strg+C** oder **Cmd+C**. Für den Support kannst du den **Vollbericht** auswählen.",
                }},
            }},
        { version = "1.9.17", date = "21.12.2026", sections = {
                { title = "RareScanner", items = {
                    "In WoW Forever nutzt die **Gebietssuche** jetzt auch RareScanner-Symbole auf der Weltkarte. So kann Next! nahe Rares beim Anvisieren bevorzugen.",
                    "Entfernst du eine Markierung, fällt das Ziel sofort aus der Suche nach markierten Rares. Die Gebietssuche merkt sich die bekannten Fundorte, bis du dich ausloggst oder die Oberfläche neu lädst.",
                }},
                { title = "WoW-Pro", items = {
                    "Wenn Next! den aktuellen Schritt deines Guides nicht lesen kann, zeigt der **Master-Button** WoW-Pro vorübergehend nicht mehr als aktiv an.",
                }},
            }},
        { version = "1.9.16", date = "20.12.2026", sections = {
                { title = "RareScanner", items = {
                    "Die **Rare-Zielsuche** funktioniert in WoW Forever wieder mit RareScanner 1.60.1.24. Next! verwendet Markierungen und QuestieDB für die Entfernung, ohne beim Gebietswechsel Spawnflächen zu zeichnen. Deine gespeicherte Einstellung gilt wieder.",
                }},
                { title = "WoW-Pro", items = {
                    "**Neu – WoW Forever.** Der Masterbutton, sein Hotkey und das Next!-Makro berücksichtigen das aktuelle Levelziel, wenn QuestieDB es erkennt. Du kannst **WoW-Pro-Zielen folgen** in den Modulen ausschalten.",
                }},
                { title = "OpenXP", items = {
                    "**Neu – WoW Forever.** Der Masterbutton, sein Hotkey und das Next!-Makro berücksichtigen die Ziele von OpenXP ab Version 2.1.3. Pausierst du den Guide, fallen seine Ziele weg. Unter Module kannst du **OpenXP-Zielen folgen** ausschalten.",
                }},
                { title = "Patchnotes-Fenster", items = {
                    "**Neu** – Klick auf die Frage unter der aktuellen Version, um zu erfahren, wo du die Patchnotes weiterer Add-ons findest.",
                }},
            }},
        { version = "1.9.15", date = "19.12.2026", sections = {
                { title = "RareScanner", items = {
                    "Bei RareScanner-Versionen mit der neuen Anzeige für Spawngebiete (ab 1.60.1.24) ist **Rare-Zielsuche aktivieren** in WoW Forever vorübergehend ausgeschaltet und gesperrt. Das soll Hänger beim Gebietswechsel vermeiden. Deine Einstellung bleibt gespeichert.",
                }},
            }},
        { version = "1.9.14", date = "19.12.2026", sections = {
                { title = "Leistung", items = {
                    "Next! berechnet beim Wechsel der Zone oder Unterzone weniger Ziele neu. Fehlen in QuestieDB Spawnpunkte, prüft Next! gezielt die betroffenen Gegner erneut.",
                }},
            }},
        { version = "1.9.13", date = "16.12.2026", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Aktualisiere **QuestieDB** separat auf **1.1.15**, damit Next! für **Der Status der Minen** (Quest 92745) beide korrigierten Ziele anzeigen kann.",
                }},
            }},
        { version = "1.9.12", date = "16.12.2026", sections = {
                { title = "Makros", items = {
                    "Das **Next!-Makro** auf der Aktionsleiste kommt jetzt ohne **/run** aus. Du musst dafür Blizzards Skriptwarnung nicht mehr bestätigen.",
                }},
            }},
        { version = "1.9.11", date = "15.12.2026", sections = {
                { title = "Gamepad · WoW Forever", items = {
                    "Das **Next!-Makro** erfasst per Gamepad wieder Quest-NPCs, wenn du sie direkt ansiehst und ihre Namensplaketten ausgeblendet sind.",
                }},
            }},
        { version = "1.9.10", date = "15.12.2026", sections = {
                { title = "Gamepad · WoW Forever", items = {
                    "**Neu** – Das **Next!-Intro** unterstützt jetzt Gamepads. Starte **/qt intro** und lass dir von Mrrml zeigen, wie du Next! per Taste oder Makro nutzt und die Zielauswahl öffnest.",
                }},
                { title = "Makros", items = {
                    "Außerhalb des Kampfes prüfen das **Next!-Makro**, der Masterbutton und sein Tastenkürzel die Ziele in derselben Reihenfolge. Findest du kein Ziel, kannst du mit jeder der drei Varianten an derselben Stelle weitersuchen.",
                }},
            }},
        { version = "1.9.9", date = "14.12.2026", sections = {
                { title = "Makros", items = {
                    "Die Makros von **Next!** aktualisieren ihre Ziele weiter, wenn WoW ein Makro nach einer Änderung kurzzeitig nicht unter seinem Namen findet.",
                    "Nach **/qt macro off** und **/qt macro** funktioniert das Makro auch dann wieder, wenn WoW die Änderung verzögert bestätigt und dein Ziel gleich bleibt.",
                }},
                { title = "Zielsuche", items = {
                    "Fehlen noch Gebietsnamen, bleiben mögliche lokale Questziele vorerst in der Suche. Next! prüft die Gebiete erneut und entfernt bestätigte auswärtige Ziele aus der lokalen Suche.",
                }},
                { title = "Addon Gazette", items = {
                    "In **Addon Gazette 1.1.1** kannst du die Patchnotes von Next! nach den neuen Kategorien filtern. Neu importierte Einträge zeigen in jeder Sprache das richtige Veröffentlichungsdatum.",
                }},
            }},
        { version = "1.9.8", date = "13.12.2026", sections = {
                { title = "Makros", items = {
                    "**Meine Ziele**, **ItemTree** und **Next! Rares** aktualisieren ihre Makros auch bei verzögerter Bestätigung durch WoW. Bei langen Listen läuft die Suche nach einem Fehlschlag weiter, auch wenn ein Name zu lang ist.",
                    "**Makros zurücksetzen** zeigt im Chat getrennt an, welche Makros erstellt wurden und welche noch auf Bestätigung warten.",
                }},
                { title = "Zielsuche", items = {
                    "Lädt eine Quest kurzzeitig nicht, bleiben **Fokus**, gelernte Namen und die letzten bekannten Ziele erhalten.",
                    "Nach einem Gebietswechsel bleiben auswärtige Ziele in der Übersicht, ohne die lokale Suche zu stören. Fehlende Ortsdaten werden erneut abgefragt.",
                    "**ItemTree** erkennt gleiche Namen auch bei unterschiedlicher Großschreibung von Umlauten und kyrillischen Buchstaben.",
                }},
                { title = "Quest-Tracker", items = {
                    "Fehler einer **Questtracker-Integration** unterbrechen die Aktualisierung deiner Makros nicht mehr.",
                    "Bei Bewegung und unverändertem Questlog aktualisiert Next! ausgeblendete Listen und Namensplaketten seltener.",
                }},
                { title = "Patchnotes", items = {
                    "Ziehe das **Patchnotes-Fenster** an der Titelleiste. Es bleibt offen, wenn du die Optionen schließt. Mit **X** schließt du die Patchnotes.",
                }},
            }},
        { version = "1.9.7", date = "12.12.2026", sections = {
                { title = "Makros", items = {
                    "**Neu – Zielauswahl per Makro.** Mit **/qt picker** öffnest du die Liste außerhalb des Kampfes. Im Kampf kannst du den Hotkey **Zielauswahl öffnen** nutzen.",
                    "Nach **/reload** und bei Queständerungen aktualisiert Next! dein **Aktionsleistenmakro** auch dann, wenn WoW den Makrotext verzögert lädt oder anzeigt.",
                }},
                { title = "Zielsuche", items = {
                    "Bei langen Listen verdrängen Einträge aus **Meine Ziele** keine Questziele mehr aus dem ersten Suchversuch des Hauptbuttons. Ein gefundener Abgabe-NPC bleibt ausgewählt.",
                    "Wenn du Questziele und persönliche Ziele gemeinsam suchst, setzt der Hauptbutton die Suche nach ein paar Schritten fort, solange die Reihenfolge gleich bleibt. Doppelte Namen ändern die Priorität der Questziele nicht mehr.",
                }},
                { title = "RareScanner", items = {
                    "Die **Gebietssuche** fragt fehlende Spawnpunkte nach wenigen Sekunden erneut ab. Wenn die Gebietsliste nicht geladen werden kann, kannst du weiterhin manuell markierte Rares anvisieren.",
                    "Die Namen **markierter Rares** stehen sofort zur Auswahl. Next! lädt ihre Spawnpunkte in kleinen Gruppen nach.",
                }},
                { title = "Quest-Tracker", items = {
                    "Sobald du die fokussierte Quest abgeben kannst, wählt **Fokus-Quest anvisieren** auch ohne aktive Queston-Forever-Integration den passenden Abgabe-NPC aus, sofern Next! ihn ermitteln kann.",
                    "Wenn du in **/qt intro** nur Hotkeys oder das Makro wählst, bleiben deine Einstellungen für die **Quest-Tracker-Buttons** unverändert.",
                }},
                { title = "Bedienung und Diagnose", items = {
                    "Die **Zielleiste** behält ihre letzte Position, wenn du sie loslässt, während die Oberfläche noch lädt.",
                    "Die **Zielauswahl** kann sich nach dem Kampf schließen, sobald Next! dasselbe Ziel als gültig bestätigt. Du kannst das Tutorial auch vor dem Öffnen der Zielauswahl beenden.",
                    "Next! warnt dich, wenn eine **Controller-Taste** nach dem Zuweisen nicht aktiv ist. Mit **/qt debug** prüfst du die Belegungen für die Zielauswahl und den Hauptbutton.",
                    "Der experimentelle Befehl **/qt macro position** wurde entfernt. Next! erfasst dafür keine Tastendrücke mehr.",
                    "**Diagnose kopieren** unterscheidet deaktivierte Tracker von im Kampf ausgeblendeten Buttons. Lokale Fehlerberichte verfallen nach sieben Tagen oder bei einem Wechsel des WoW-Builds.",
                    "**Neu – Addon Gazette 1.0.** Das Archiv zeigt die Patchnotes in deiner Next!-Sprache. Ab 1.9.7 kannst du die Änderungen nach Typ filtern.",
                }},
            }},
        { version = "1.9.6", date = "11.12.2026", sections = {
                { title = "Makros", items = {
                    "**Makros zurücksetzen** nennt neu erstellte Makros im Chat.",
                    "Next! wartet mit automatischen Makroänderungen, solange das **Makrofenster** geöffnet ist. So bleibt dein Entwurf beim Bearbeiten erhalten. Bei manuellen Makroänderungen weist dich Next! darauf hin, das Fenster zuerst zu schließen.",
                    "Sind alle **Charaktermakroplätze** belegt, holt Next! die Einrichtung nach, sobald ein Platz frei ist. Ein WoW-Dialog zeigt dir, wo du fehlende Makros in den Next!-Optionen anlegen kannst. Das Makro **My Targets** wird beim ersten gespeicherten Ziel angelegt.",
                    "Bei Platzmangel zeigt **Makros zurücksetzen**, wie viele Charaktermakroplätze du noch freigeben musst.",
                }},
                { title = "Zielauswahl", items = {
                    "Der **Pfeil am Next!-Makro** auf Blizzards Aktionsleisten wird im Kampf ausgeblendet und erscheint danach wieder am aktuellen Makroplatz. Die Tastenkombination für die Zielauswahl funktioniert auch im Kampf.",
                }},
                { title = "Quest-Tracker", items = {
                    "Ausdrücklich aktivierte **Quest-Tracker-Integrationen** zeigen ihre Kompassbuttons auch im Modus **Nur Hotkey**.",
                    "Die **Kompassbuttons im Questie-Tracker** verschwinden im Kampf. Danach erscheinen sie wieder neben den aktuell sichtbaren Quests.",
                }},
                { title = "Anmeldung", items = {
                    "Next! liest das Questlog erst nach der Anmeldung. Bei der Ersteinrichtung bleibt der **Masterbutton** verborgen, bis du im Tutorial eine Anzeige wählst oder die Einladung schließt.",
                }},
                { title = "Zielleiste und Questfenster", items = {
                    "Das **Leistenschloss** prüft die Mausposition nur bei gedrückter Umschalttaste. Das **Questfenster** prüft sie nur, wenn es sichtbar und der Transparenzmodus aktiv ist.",
                }},
            }},
        { version = "1.9.5", date = "11.12.2026", sections = {
                { title = "Makros", items = {
                    "Beim Einloggen und nach einem Charakterwechsel wartet Next! mit dem Schreiben seiner **Charaktermakros**, bis WoW den Eintritt in die Spielwelt und das Laden der Blizzard-Einstellungen gemeldet hat.",
                }},
                { title = "Kompatibilität", items = {
                    "Next! unterstützt **QuestieDB 1.1.13**. Ältere kompatible Versionen können weiterverwendet werden.",
                }},
            }},
        { version = "1.9.4", date = "09.12.2026", sections = {
                { title = "Sprachen", items = {
                    "**Neu – Sieben zusätzliche Sprachen.** Next! ist jetzt auch auf **Brasilianisch-Portugiesisch, Italienisch, Koreanisch, Japanisch, traditionellem Chinesisch (Taiwan), Russisch und lateinamerikanischem Spanisch** verfügbar. Standardmäßig folgt Next! der Sprache von WoW. Unter **Einstellungen → Allgemein → Sprache** kannst du sie ändern.",
                }},
                { title = "Aktionsleistenmakro", items = {
                    "Der **Zielauswahl-Pfeil** erscheint auch am **Next!**-Makro auf einer **Bartender4**-Aktionsleiste.",
                }},
            }},
        { version = "1.9.3", date = "07.12.2026", sections = {
                { title = "Aktionsleistenmakro", items = {
                    "Ein bereits benutztes **Next!**-Makro steht in **/qt intro** wieder ohne Zurücksetzen zur Verfügung. Sein Aktionsleistenplatz bleibt erhalten.",
                }},
                { title = "Queston Forever", items = {
                    "**Neu – Queston-Forever-Integration.** Ab Queston Forever 0.9.11 erscheint in beiden Tracker-Layouts ein Kompass neben unterstützten Quests. Linksklick visiert den Mob oder Abgabe-NPC an, Rechtsklick setzt den Questfokus. Im Kampf wird der Kompass ausgeblendet.",
                }},
                { title = "Einstellungen", items = {
                    "**Neu – Charakterübergreifende Einstellungen.** Next! teilt deine Einstellungen mit allen Charakteren desselben WoW-Kontos und Clients. Nach dem Update kannst du die Einstellungen eines Charakters übernehmen oder dies später mit **/qt share** nachholen. **Meine Ziele**, Charaktermakros und Tastenbelegungen behalten ihre bisherige Zuordnung.",
                }},
                { title = "Meine Ziele", items = {
                    "**Neu – Mehrere Ziele importieren.** Über **Ziel per Namen → Liste hinzufügen** kannst du mehrere Mobnamen einfügen, einen pro Zeile. Neue Namen werden in der eingegebenen Reihenfolge angehängt.",
                    "**Neu – Mobnamen-Vorschläge.** Bei der Eingabe eines einzelnen Mobnamens schlägt **Meine Ziele** bis zu fünf passende Namen aus QuestieDB in alphabetischer Reihenfolge vor. Klicke einen Vorschlag an, um den Namen zu übernehmen.",
                    "**Neu – Gespeicherte Ziele im Tooltip.** Der Tooltip des Buttons **Meine Ziele** zeigt die gespeicherten Mobnamen.",
                }},
                { title = "Feedback", items = {
                    "**Neu – Diagnose kopieren.** Mit **Diagnose kopieren** kannst du Versionen, Einstellungen und den aktuellen Zielstatus für eine Fehlermeldung kopieren.",
                    "**Diagnose kopieren** verwendet ein WoW-kompatibles Format, damit beim Kopieren alle Felder erhalten bleiben.",
                }},
                { title = "Target Tracker", items = {
                    "In **Alle Ziele** stehen **Meine Ziele** oben, danach die aktuelle Zone und die übrigen Zonen. Der Hinweis beim Import mehrerer Mobnamen bleibt sichtbar.",
                }},
            }},
        { version = "1.9.2", date = "07.12.2026", sections = {
                { title = "RareScanner", items = {
                    "**Alle Rares im Gebiet suchen** füllt die Liste am Rare-Button mit RareScanner Forever 1.60.1.18 wieder, auch bei geschlossener Weltkarte.",
                }},
            }},
        { version = "1.9.1", date = "04.12.2026", sections = {
                { title = "Zielauswahl (Target Picker)", items = {
                    "**Neu – Zielauswahl.** Öffne sie per Tastenkürzel am Mauszeiger oder über den goldenen Dreifachpfeil am Masterbutton oder am **Next!**-Makro auf einer Blizzard-Aktionsleiste.",
                    "Klicke eine Quest deines Gebiets an, um ein passendes Ziel anzuvisieren. Klappe die Quest für einzelne Mobs auf, suche nach Namen oder aktiviere **Andere Gebiete einbeziehen**.",
                    "Die Liste aktualisiert sich außerhalb des Kampfes. Bei einem gültigen Treffer schließt sie sich, bei keinem Treffer oder einem bereits von anderen Spielern beanspruchten Mob bleibt sie offen. Im Kampf kannst du Ziele auf der vorbereiteten Seite wählen. Suche, Bearbeitung, Seitenwechsel und automatisches Schließen warten bis nach dem Kampf.",
                    "Unter **Buttons & Leiste → Zielauswahl** kannst du beide Pfeile und das Schließen bei Außenklick einzeln ausschalten. Alle drei Optionen sind standardmäßig aktiv.",
                    "**Behoben.** WoW Forever zeigt das Questlog-Ausrufezeichen im Picker wieder an. Der Makropfeil erscheint auch, wenn WoW beim Einloggen eine frühere Fassung des Next!-Makros lädt.",
                }},
                { title = "Meine Ziele", items = {
                    "**Neu – Persönliche Zielliste.** Speichere Mobs per Namen, über das goldene Plus oder per Tastenkürzel für dein aktuelles Ziel. Das rote × entfernt einen Eintrag. **Alle Module durchsuchen** berücksichtigt die Liste standardmäßig.",
                    "**Neu – Zielbutton und Makro.** Visiere gespeicherte Mobs über den optionalen Button oder das Charaktermakro **My Targets** an. Unter **Zielmarkierung → Meine Ziele** ist dein bevorzugtes Schlachtzugszeichen voreingestellt.",
                }},
                { title = "Klassischer Target Tracker", items = {
                    "**Neu – Gebietsfilter.** Klicke auf das Spurensuchsymbol, um nur nahe Questziele zu sehen. Der Questfortschritt steht rechts in der Zeile. **Alle ein- und ausklappen** erfasst auch **Meine Ziele**.",
                }},
                { title = "Next!-Intro", items = {
                    "**Neu – Übungsquests zur Zielauswahl.** Mit **/qt intro** übst du bei Mrrml die Zielauswahl und probierst einen Schlachtzugsmarker oder auf unterstützten Clients einen Ping aus. Nur der Weg **Masterbutton** blendet die Standardbuttons deiner aktiven Module ein.",
                }},
                { title = "Zielleiste", items = {
                    "**Neu – Drei Trennlinien-Stile.** Wähle **Windrose** (Standard), **Messingstift** oder **Bronzekette**. Das bisherige Design heißt **Vanilla**.",
                    "**Geänderte Standardwerte.** Der Button-Abstand beträgt **10 px**, Hintergrund und Bronzerahmen sind eingeschaltet. Trennlinien sind weiterhin standardmäßig sichtbar. Gespeicherte Einstellungen bleiben erhalten.",
                }},
                { title = "DaylightUI", items = {
                    "**Neu – DaylightUI-Integration.** Der Quest-Tracker von DaylightUI ab 2.6.1 zeigt auf WoW Forever Next!-Zielbuttons für unterstützte Quests. Linksklick visiert ein Ziel an, Rechtsklick fokussiert die Quest. Die Option findest du unter **Buttons & Leiste**.",
                }},
                { title = "WoW Forever", items = {
                    "**Behoben.** Auf dem koreanischen WoW-Forever-Client verwendet **Ping** wieder den nativen Ziel-Ping.",
                }},
            }},
        { version = "1.9.0", date = "03.12.2026", sections = {
                { title = "Aktionsleistenmakros", items = {
                    "**Neu auf allen unterstützten WoW-Clients.** Next! legt pro Charakter **Next!** für den Masterbutton an. Bei aktiver Integration kommen **ItemTree Mobs** und **Next! Rares** für RareScanner oder SilverDragon dazu. Zieh die Makros aus **/macro** auf die Aktionsleiste.",
                    "Unter **Buttons & Leiste → Anzeige → Makros zurücksetzen** kannst du die Next!-Makros wiederherstellen.",
                }},
                { title = "Next! Intro", items = {
                    "Mrrml zeigt dir im **Next!-Intro**, wie du das neue Makro auf deine Aktionsleiste ziehst. Öffne das Intro mit **/qt intro**.",
                }},
                { title = "Adventure Guide Forever", items = {
                    "**Neu: Adventure Guide Forever.** Aktiviere **Alle Module durchsuchen**, damit Next! die Ziele des aktuellen Guide-Schritts anvisiert. Für Questgeber und Abgabe-NPCs wird QuestieDB für Forever benötigt.",
                }},
                { title = "Target Tracker", items = {
                    "Suche Quests nach Mobnamen oder blende den **Target Tracker** per Hotkey ein und aus. Next! übernimmt auch die im WoW-Questtracker fokussierte Quest.",
                }},
                { title = "Optionen und Anzeige", items = {
                    "**Anzeige** und **Module** haben eigene Abschnitte. Nach **Standardeinstellungen** zeigt die geöffnete Next!-Optionsseite die zurückgesetzten Werte sofort an.",
                }},
                { title = "EllesmereUI", items = {
                    "**EllesmereUI-Tracker:** Klappst du im Custom Quest Tracker Quests oder Zonen ein, verschwinden die Next-Zielbuttons sofort statt erst nach kurzer Verzögerung.",
                }},
                { title = "Retail", items = {
                    "Retail-Kompatibilität für WoW 12.1.7 aktualisiert.",
                }},
            }},
        { version = "1.8.7", date = "30.11.2026", sections = {
                { title = "Guidelime", items = {
                    "**Neu: Guidelime-Integration auf WoW Forever.** Der Masterbutton und sein Hotkey durchsuchen jetzt auch Guidelimes aktive Quest-NPCs und Mobs. Aktiviere dazu die Zielbuttons in Guidelime. Die Integration findest du unter **Buttons & Leiste**.",
                }},
                { title = "RareScanner", items = {
                    "**RareScanner auf Retail und Classic.** Der violette Zielbutton wird bei geladenem RareScanner jetzt auch auf Retail, Classic Era, Burning Crusade Classic und Mists of Pandaria Classic automatisch angeboten. Er sucht markierte Rares oder bekannte Rares in der Zone.",
                }},
                { title = "OneMoreQuest", items = {
                    "**Neu: OneMoreQuest-Integration.** Auf WoW Forever erscheint bei passenden Quests ein Next!-Kompass im Tracker von OneMoreQuest ab 0.17.0. Linksklick visiert ein Questziel an, Rechtsklick setzt den Questfokus. Unter **Buttons & Leiste** kannst du die Integration ausschalten. Im Kampf werden die Buttons ausgeblendet.",
                }},
            }},
        { version = "1.8.6", date = "30.11.2026", sections = {
                { title = "Questliste", items = {
                    "**Nach Zone gruppieren** zeigt die aktuelle Zone zuerst. **−** klappt alle sichtbaren Zonen ein, **+** klappt sie wieder aus. Unter **Hoher Kontrast** stellst du die Deckkraft hinter Questtexten und Zonenüberschriften ein.",
                    "Die Questliste nutzt auf Forever die native Suche und Scrollleiste. Im Transparenzmodus bleiben Suche, Filter und Zonenschalter nach dem Überfahren noch zwei Sekunden sichtbar, genau wie das Auge. Questziele tragen das Kompasssymbol des Masterbuttons.",
                    "Die Questliste heißt **Next!**. Das Zahnrad sitzt neben dem Auge, und **Feedback** findest du in den Optionen.",
                    "Die **Questliste** zählt Mobs in der aktuellen Zone und bekannte Mobs außerhalb getrennt. Im Tooltip stehen die Namen der entfernten Mobs. Sind keine Mobs bekannt, erscheint ein roter Hinweis.",
                }},
                { title = "Einführung", items = {
                    "**Next! Intro** beginnt beim ersten Start und über **/qt intro** mit einer kurzen Abfrage. Wähle **Ja, zeig’s mir**, um Mrrml zu treffen.",
                    "Nach Mrrmls Übungsquest kannst du einen **Raid-Marker** oder auf unterstützten Clients einen **Ping** an dir selbst ausprobieren. Deine Wahl gilt danach für den Masterbutton und die Questliste.",
                    "Mrrml räumt den Übungsmarker am Ende des Intros wieder auf.",
                }},
                { title = "Optionen", items = {
                    "Neue und geänderte Einstellungen leuchten in WoW Forever mit **NEW** auf. Auch neben **Next** in der Addon-Liste erscheint der Hinweis, bis du die Änderungen gesehen hast.",
                }},
            }},
        { version = "1.8.5", date = "28.11.2026", sections = {
                { title = "Einführung", items = {
                    "**Next Intro:** Mrrml hilft neuen Spielern beim Einstieg in Next. Öffne das Intro unter **Next > Allgemein > Einführung > Starten** in den Addon-Optionen oder mit **/qt intro**.",
                }},
            }},
        { version = "1.8.4", date = "27.11.2026", sections = {
                { title = "SilverDragon", items = {
                    "**Neu: SilverDragon-Unterstützung!** Der violette Rare-Button und sein Hotkey visieren den auf der Weltkarte fokussierten SilverDragon-Rare an. **Alle Rares im Gebiet suchen** ist standardmäßig an und durchsucht die bekannten Rares der aktuellen Zone. Wenn beide Addons verfügbar sind, hat RareScanner Vorrang. Der Button erscheint automatisch, sobald eines der beiden Addons verfügbar ist.",
                }},
                { title = "Patchnotes", items = {
                    "Ein Zwerg und ein Murloc begrüßen dich mit Sprechblasen im Patchnotes-Fenster.",
                    "**Neue Patchnotes beim Start anzeigen** ist standardmäßig aus. Du kannst die Option unten im Patchnotes-Fenster aktivieren.",
                }},
                { title = "Standardeinstellungen", items = {
                    "**Automatische Modulauswahl:** Sobald ein kompatibles Addon geladen ist, aktiviert Next dessen Integration und zeigt die zugehörigen Zielbuttons an. Manuell ausgeschaltete Module bleiben aus.",
                    "Das Questfenster startet ausgeschaltet. Modulsuche, Trennlinien, Button-Tooltips und das Stummschalten des Abwahl-Sounds sind aktiv. Der Leistenabstand beträgt 0 px. Der Rare-Button verwendet Ping auf unterstützten Clients.",
                    "Der **Standardwerte**-Button in den Next-Optionen auf Forever setzt nur Next-Optionen zurück.",
                }},
            }},
        { version = "1.8.3", date = "26.11.2026", sections = {
                { title = "FlareUI", items = {
                    "**Neu: FlareUI ist jetzt integriert!** Aktiviere unter **Buttons & Leiste** die **FlareUI-Integration**, um neben unterstützten Quests im FlareUI-Tracker einen Next-Zielbutton anzuzeigen. Linksklick visiert ein Ziel an, Rechtsklick setzt den Questfokus. Benötigt FlareUI 7.0.17 oder neuer auf Forever. Im Kampf werden die Buttons ausgeblendet.",
                }},
                { title = "Questliste", items = {
                    "**Questbuttons:** Ein weiteres Klicken behält ein lebendes Ziel der ausgewählten Quest bei. Das gilt für die Next-Questliste und die Buttons in Questie, EllesmereUI und FlareUI.",
                }},
                { title = "ItemTree", items = {
                    "Der **ItemTree-Button** zeigt im Tooltip alle aktuell importierten Mobnamen an.",
                }},
                { title = "Zielleiste", items = {
                    "Die **Tooltips der Zielleiste** beginnen jetzt mit **Next**. Der Masterbutton erklärt kürzer, welche Ziele er sucht und wie sich die Leiste verschieben lässt.",
                }},
            }},
        { version = "1.8.2", date = "25.11.2026", sections = {
                { title = "Follow The Arrow", items = {
                    "**Neu: Follow The Arrow ist jetzt integriert!** Aktiviere unter **Buttons & Leiste** die Option **Follow-The-Arrow-Guideziele verwenden**. Der Masterbutton übernimmt dann die Ziele des aktuellen Guide-Schritts aus **FTA Target**. Das funktioniert auch ohne QuestieDB. Das Makro muss in Follow The Arrow aktiviert sein. Die aktuelle Retail-Ausgabe von Follow The Arrow stellt es nicht bereit.",
                    paragraph = "Danke an **EscapeKeyEscapee** für den Vorschlag, Follow The Arrow zu unterstützen!",
                }},
                { title = "Polestar", items = {
                    "Der **Masterbutton** versucht zuerst das aktuelle Polestar-Ziel, wenn QuestieDB fehlt und RestedXP keine Ziele liefert.",
                    "Wer nur Polestar als Guide verwendet, bekommt beim Einloggen keinen Hinweis auf fehlendes QuestieDB.",
                    "Der **Masterbutton** berücksichtigt jetzt auch Gegner, die Polestar als Quellen für Sammelziele oder Ziele für den Einsatz eines Questgegenstands vorgibt.",
                    "Wenn du Polestar ohne QuestieDB verwendest, erklärt das Questfenster, wie du die Polestar-Suche in Next einschaltest.",
                }},
                { title = "RareScanner", items = {
                    "Der **RareScanner-Button** berücksichtigt jetzt die Einstellung **Button-Tooltips anzeigen**.",
                    "Ist nur ein Rare in der Liste, verwirft der violette Button tote Ziele bei jeder Markierungseinstellung.",
                    "Die **Zonensuche** lädt Fundorte in kleinen Gruppen. Die Zielnamen stehen sofort zur Suche bereit.",
                }},
                { title = "Performance", items = {
                    "Namensplaketten lösen keine vollständige Questlog-Aktualisierung mehr aus. Die Zielleiste und Tracker-Buttons sparen Arbeit, wenn Ziele und Einstellungen gleich bleiben.",
                }},
            }},
        { version = "1.8.1", date = "24.11.2026", sections = {
                { title = "Addon-Name", items = {
                    "**Next** ist ab Version 1.8.1 der Name des Addons. Deine Einstellungen und Tastenkürzel werden beim Update übernommen.",
                }},
            }},
        { version = "1.8.0", date = "24.11.2026", sections = {
                { title = "Massive Verbesserungen", items = {
                    "**Gemeinsame Zielsuche** – Der Masterbutton durchsucht Questlog, RestedXP, Polestar, ItemTree und RareScanner gemeinsam, sofern die jeweilige Integration aktiv ist. Bei jedem Klick außerhalb des Kampfes kommen Ziele mit näheren bekannten Koordinaten zuerst, auch Abgabe-NPCs. Der blaue Button sucht nur RestedXP-Guideziele.",
                    "**Alle Module durchsuchen** ist direkt unter **Masterbutton anzeigen** zu finden und standardmäßig aktiv. Schalte die Option aus, um mit dem Masterbutton nur Ziele aus dem Questlog zu suchen.",
                    "**RareScanner-Button** – Aktualisiert die Entfernungsreihenfolge auch bei bereits anvisiertem Rare und prüft lesbare nahe Namensplaketten vor der nächsten Makroseite. Auch im Stand wird der nächste Rare bei jedem Klick erneut geprüft, sofern neben ihm noch ein weiterer Name ins Makro passt.",
                }},
                { title = "Zielmarker", items = {
                    "**Markierung pro Button:** Wähle unter **Zielmarkierung** für jeden Zielbutton zwischen **Schlachtzugszeichen** und **Keine Markierung**. In WoW Forever und Retail steht auch **Ping** zur Auswahl. Ob du Pings im Chat siehst, stellst du in den WoW-Optionen ein.",
                    paragraph = "Danke an **Caedis** für die Idee, gefundene Ziele zu pingen!",
                }},
                { title = "Optionen", items = {
                    "Die nativen Optionen sind jetzt in **Quest Targets** und **Buttons & Leiste** gegliedert. **Patchnotes** und **Feedback** stehen unter **Allgemein**. Abhängige Optionen sind eingerückt und lassen sich einstellen, wenn die zugehörige Funktion verfügbar und aktiviert ist.",
                    "Mit **Leistenhintergrund anzeigen** unter **Aussehen & Position** kannst du einen dunklen WoW-Hintergrund für die Buttonleiste einschalten. Der Bronzerahmen ist etwas dicker.",
                }},
                { title = "Bekannte Probleme", items = {
                    "**Bekanntes Problem im deutschen Forever-Client** – Manche NPCs haben je nach Geschlecht unterschiedliche Namen. QuestieDB liefert pro NPC nur eine Namensform. Fehlt die im Spiel angezeigte Form, kann der Masterbutton den NPC bei der Namenssuche überspringen, etwa „Diebin der Wüstenläufer“.",
                }},
            }},
        { version = "1.7.5", date = "22.11.2026", sections = {
                { title = "Polestar", items = {
                    "**Polestar-Guideziele:** In WoW Forever kannst du mit installiertem Polestar unter **Buttons → Zielleiste → Polestar-Guideziele verwenden** die standardmäßig ausgeschaltete Option aktivieren. Der Masterbutton sucht benannte offene Ziele des angezeigten Guide-Schritts; ohne Ziele übernimmt die Questsuche. Änderungen werden nach dem Kampf angewendet. Ist auch RestedXP aktiv und verfügbar, hat es Vorrang.",
                    "Bei Sammelzielen durchsucht der Masterbutton auch alternative NPC-Quellen. Ein bereits anvisierter, passender freundlicher NPC bleibt beim erneuten Klick ausgewählt.",
                    paragraph = "Danke an **postblink** für die Polestar-Integration!",
                }},
            }},
        { version = "1.7.4", date = "21.11.2026", sections = {
                { title = "Questliste", items = {
                    "Die **Questliste** gruppiert Quests alphabetisch nach den Gebieten aus dem Questlog. Klicke außerhalb des Kampfes auf eine Gebietsüberschrift, um die Gruppe ein- oder auszuklappen. Die Auswahl wird pro Charakter gespeichert.",
                }},
                { title = "Zielleiste", items = {
                    "**Position der Buttonleiste sperren** verhindert versehentliches Verschieben beim Rechtsziehen. Aktiviere die Sperre unter **Buttons → Zielleiste** oder halte außerhalb des Kampfes **Umschalt** über die Leiste und klicke auf das Schloss oben links.",
                    paragraph = "Danke an **virtual_pip** für die Idee auf CurseForge!",
                }},
                { title = "Patchnotes-Fenster", items = {
                    "Aktiviere **Künftige Patchnotes ausblenden** unten rechts, um das automatische Öffnen bei Updates zu überspringen. Unter **Optionen → AddOns → Quest Targets → Patchnotes** kannst du das Fenster weiterhin öffnen und die Einstellung zurücknehmen.",
                }},
                { title = "Feedback", items = {
                    "Die **Scan-Anleitung** steht über dem QR-Code und der Hinweis zum Kopieren direkt über dem URL-Feld.",
                }},
            }},
        { version = "1.7.3", date = "20.11.2026", sections = {
                { title = "Optionen", items = {
                    "Fehler in Blizzards **Kontaktoptionen** behoben.",
                }},
            }},
        { version = "1.7.2", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**Nächste Rares zuerst:** Der violette Button sortiert markierte Rares und die Gebietsliste nach der Entfernung zum nächsten bekannten RareScanner-Spawnpunkt. So landen nahe Rares früher im Suchmakro.",
                }},
                { title = "Zielleiste", items = {
                    "**Aktuelle Position bei jedem Klick:** Für die Suche nach Entfernung lesen die Zielbuttons deine Position außerhalb des Kampfes erst beim Klick oder Hotkey ein. Hast du dich bewegt, startet die Suche oben in der aktualisierten Liste. Bleibst du stehen, prüfen weitere Klicks die nächsten Namen.",
                }},
            }},
        { version = "1.7.1", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**Ziel behalten:** Ein lebender Rare aus der Suchliste bleibt ausgewählt, wenn du den violetten Button erneut anklickst oder seinen Hotkey drückst.",
                }},
                { title = "Zielleiste", items = {
                    "**Getrennte Zielsuche:** Der rote Hauptbutton sucht Questziele und bei aktiver RestedXP-Integration auch Ziele des aktuellen Guide-Schritts. Der blaue RestedXP-, gelbe ItemTree- und violette RareScanner-Button suchen jeweils in ihrer eigenen Liste.",
                }},
            }},
        { version = "1.7.0", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**WoW Forever:** Die Zielsuche benötigt das Addon RareScanner. Sie funktioniert außerhalb des Kampfes und innerhalb von WoWs Zielreichweite.",
                    "**Weltkarte:** Markiere Rare-NPCs per Linksklick. Klicke den violetten **RareScanner Button** in der Zielleiste an, um alle markierten Seltenen zu suchen. Der Tooltip zeigt die Suchliste.",
                    "**RareScanner-Makro:** Je nach Namenslänge passen in der Regel **2–4 Rare-Mobs pro Klick** ins Makro. Sind mehr Rares in der Suchliste, klicke erneut, um die nächsten zu prüfen.",
                    "**Show RareScanner Button:** Unter **Buttons → Zielleiste** kannst du den standardmäßig sichtbaren Kompass ausblenden. Ohne Suchziele ist er grau. Im Kampf bleibt er sichtbar und die Suche ist gesperrt.",
                    "**RareScanner-Rares anvisieren:** Unter **Tastenkürzel** kannst du zwei Tasten für den violetten Button belegen. Die Tasten lösen dieselbe Suche aus wie ein Linksklick.",
                    "**Alle Rares im Gebiet suchen:** Aktiviere die Option unter **Buttons → Zielleiste**, damit der RareScanner Button alle Rare-NPCs aus RareScanners Liste für dein aktuelles Gebiet sucht, auch ohne Markierung. Die Liste wechselt mit dem Gebiet und berücksichtigt auch Rares im aktuellen Dungeon, wenn RareScanner sie kennt. Standardmäßig ist die Option aus.",
                    "**Minimap:** Linksklick auf das RareScanner-Symbol eines Seltenen sucht diesen Gegner. Der **Radarimpuls** bestätigt den Klick. Fängt die Minimap den ersten Klick ab, startet der nächste Klick den Zielversuch.",
                }},
                { title = "Zielleiste", items = {
                    "**Zielleiste:** Unter **Buttons → Zielleiste** stellst du die **Button-Anordnung** auf horizontal oder vertikal und den **Button-Abstand** auf 0–32 px. Mit **Bronzerahmen anzeigen** erhält die gesamte Leiste einen gemeinsamen Bronzerahmen mit abgeschrägten Ecken im Stil der FlareUI-Einheitenfenster. Standardmäßig ist die Leiste horizontal, mit 4 px Abstand und ausgeschaltetem Rahmen.",
                    "**Trennlinien anzeigen:** Schalte die gold-silbernen Linien mit Sternen unabhängig vom Bronzerahmen ein oder aus. Die Linien drehen sich bei vertikaler Anordnung mit.",
                    "**Moderner Quest-Kompass:** Der klassische Textbutton und seine Optionen für Breite, Höhe und Schriftzug entfallen. Beim Update wechselt ein klassischer Button automatisch zum Kompass. Die Position bleibt gespeichert, die Größe stellst du unter **Buttons → Zielleiste → Buttongröße** ein.",
                }},
                { title = "Patchnotes-Fenster", items = {
                    "**Patchnotes:** Beim ersten Login mit einer neuen Version öffnet sich die Chronik einmal pro Account und bleibt offen, bis du sie schließt. Du findest sie unter **Optionen → AddOns → Quest Targets → Patchnotes**. Die Chronik folgt deiner gewählten Addon-Sprache.",
                }},
            }},
        { version = "1.6.1", date = "15.11.2026", sections = {
                { title = "Neu", items = {
                    "**EllesmereUI:** Auf Forever gibt es Zielbuttons am Custom Quest Tracker. Linksklick sucht ein Ziel, Rechtsklick setzt den Questfokus.",
                    "**Feedback:** Der Dialog zeigt einen QR-Code für das Formular.",
                }},
                { title = "Verbessert", items = {
                    "Maustasten, Mausrad und Tastenkombinationen lassen sich überall im Spielfenster als Ziel-Hotkey erfassen.",
                    "Questie und EllesmereUI haben getrennte Abstandsregler. Ihre Optionen stehen unter „Buttons“.",
                    "Der Ton beim Abwählen eines Ziels lässt sich optional dämpfen.",
                }},
            }},
        { version = "1.6.0", date = "10.11.2026", sections = {
                { title = "Neu", items = {
                    "**ItemTree-Integration:** Installiere und aktiviere ItemTree separat. Öffne bei einer Zutat die Ansicht **Quellen**, klappe bei Bedarf **Mehr anzeigen** auf und klicke **Mobs übernehmen**. Quest Targets übernimmt die Gegner, die die Zutat fallen lassen.",
                    "**ItemTree-Zielsuche:** Aktiviere unter **Buttons → ItemTree-Button anzeigen** den gelben Kompass oder belege unter **Hotkeys → ItemTree-Mobs anvisieren** eine Taste. Wenn ein Klick nichts findet, klick erneut, um weitere Namen zu prüfen.",
                    "**Aktionsleisten-Makro:** Beim Import legt Quest Targets nach Möglichkeit das Charaktermakro **ItemTree Mobs** an. Du kannst es aus dem Makrofenster in die Aktionsleiste ziehen. Der Zielbutton und sein Hotkey funktionieren auch ohne freien Makroplatz.",
                    "Die **Zielleiste** zeigt den roten Masterbutton, den blauen RestedXP-Button und den gelben ItemTree-Button.",
                }},
                { title = "Verbessert", items = {
                    "Die drei Buttons lassen sich gemeinsam verschieben und skalieren. Du wählst, welche sichtbar sind.",
                    "Die ItemTree-Suche bevorzugt Ziele in deiner Zone und berücksichtigt bekannte Spawnpunkte.",
                }},
            }},
        { version = "1.5.1", date = "03.11.2026", sections = {
                { title = "Neu", items = {
                    "Das Questfenster lässt sich an der **unteren rechten Ecke** vergrößern. Größe und Position bleiben gespeichert.",
                    "Questies Zielbuttons lassen sich abschalten und ihr Abstand lässt sich einstellen.",
                }},
                { title = "Verbessert", items = {
                    "Der **Minimap-Button** funktioniert besser mit Addons, die Minimap-Buttons sammeln.",
                    "Die installierte Version steht in den Optionen. Neue Einstellungen starten mit dem Kompass als Masterbutton.",
                }},
            }},
        { version = "1.5.0", date = "03.11.2026", sections = {
                { title = "Verbessert", items = {
                    "Ein gemeinsamer Download unterstützt Classic Era, Burning Crusade Classic, Mists of Pandaria Classic, Forever und Retail.",
                    "Quest Targets wählt die Questdaten für deinen Client. QuestieDB wird auf den Clients, die es brauchen, separat installiert.",
                }},
            }},
        { version = "1.4.2", date = "03.11.2026", sections = {
                { title = "Verbessert", items = {
                    "**QuestieDB** ist ein eigener Download und kann unabhängig aktualisiert werden. Für Retail ist es nicht erforderlich.",
                }},
            }},
        { version = "1.4.1", date = "02.11.2026", sections = {
                { title = "Verbessert", items = {
                    "Master und Fokus stehen mit beiden Belegungsplätzen in WoWs Tastenbelegung. Bei einer bereits belegten Taste fragt Quest Targets vor dem Überschreiben nach.",
                    "Quest Targets erscheint direkt nach dem Login in den AddOn-Optionen. Regler für die jeweils andere Button-Optik sind ausgegraut.",
                }},
                { title = "Behoben", items = {
                    "Änderungen und Löschungen in WoWs Tastenbelegung bleiben nach einem Neuladen erhalten.",
                    "Rechtsklick öffnet das Questlog nur außerhalb des Kampfes. Karten- und Zielzuordnungen wurden zuverlässiger.",
                }},
            }},
        { version = "1.4.0", date = "30.10.2026", sections = {
                { title = "Neu", items = {
                    "Master und Fokus haben jeweils zwei Hotkey-Plätze für Tastatur und unterstützte Controller.",
                }},
                { title = "Verbessert", items = {
                    "Eine Belegung lässt sich ändern oder löschen, ohne die zweite zu verlieren. Escape bricht die Eingabe ab.",
                }},
            }},
        { version = "1.3.0", date = "29.10.2026", sections = {
                { title = "Verbessert", items = {
                    "Die neue Masterbutton-Positionierung und QuestieDB 1.0.9 aus 1.2.9 wurden als Version 1.3.0 zusammen veröffentlicht.",
                }},
            }},
        { version = "1.2.9", date = "28.10.2026", sections = {
                { title = "Neu", items = {
                    "**Masterbutton verschieben** zeigt einen Ziehgriff in den Einstellungen. „Fertig“ speichert, Escape bricht ab und „Zurücksetzen“ zeigt die Standardposition.",
                }},
                { title = "Verbessert", items = {
                    "Die Classic- und Forever-Pakete enthielten die zu ihrem Client passende QuestieDB 1.0.9.",
                }},
            }},
        { version = "1.2.8", date = "16.10.2026", sections = {
                { title = "Behoben", items = {
                    "QuestieDB 1.0.6 in den damaligen Paketen stellte die Kompatibilität mit Questie 12.1.0 wieder her.",
                }},
            }},
        { version = "1.2.7", date = "15.10.2026", sections = {
                { title = "Neu", items = {
                    "Mit **/qt debug** siehst du Informationen zur letzten Zielsuche.",
                }},
                { title = "Behoben", items = {
                    "WoWs **Aktionsleiste** bleibt nach dem Ändern der Addon-Optionen bedienbar.",
                }},
            }},
        { version = "1.2.6", date = "12.10.2026", sections = {
                { title = "Behoben", items = {
                    "Master- und RestedXP-Button bleiben bedienbar, wenn die Liste der passenden Questziele während eines Guide-Schritts kleiner oder leer wird.",
                }},
            }},
        { version = "1.2.5", date = "09.10.2026", sections = {
                { title = "Neu", items = {
                    "Rechtsklick auf ein Quest-Symbol in Quest Targets oder Questie setzt den Fokus. Ein eigener Hotkey sucht nur Ziele für diese Quest.",
                    "Kompakte native Optionen mit direkt bearbeitbarem Masterbutton-Text.",
                }},
                { title = "Verbessert", items = {
                    "Questies Zielbuttons erscheinen automatisch. RestedXP berücksichtigt die aktuell offenen Ziele des Guide-Schritts.",
                    "Questfenster, Scrollen und Ziehen wurden zuverlässiger. Erledigte Ziele bleiben nicht in der Suche hängen.",
                }},
            }},
        { version = "1.2.4", date = "04.10.2026", sections = {
                { title = "Verbessert", items = {
                    "Wenn RestedXP kein passendes Ziel liefert, kann die Suche zu offenen Quests zurückkehren.",
                    "Ein gültiges Ziel bleibt bei weiteren Klicks ausgewählt, solange keine sichtbare passende Alternative gefunden wird.",
                }},
            }},
        { version = "1.2.3", date = "03.10.2026", sections = {
                { title = "Neu", items = {
                    "RestedXP kann ausdrücklich genannte Questgeber schon vor der Questannahme als Ziele anbieten.",
                    "Unterstützung für Burning Crusade Classic und Mists of Pandaria Classic.",
                }},
                { title = "Verbessert", items = {
                    "Quest Targets steht in der AddOn-Liste unter „Quests“. Auf Classic Era zeigen Questies Zielbuttons den Kompass.",
                }},
            }},
        { version = "1.2.2", date = "03.10.2026", sections = {
                { title = "Neu", items = {
                    "Die optionale RestedXP-Integration sucht nach passenden Zielen im aktiven Guide-Schritt. Ein Zielbutton erscheint bei RestedXP.",
                }},
            }},
        { version = "1.2.1", date = "02.10.2026", sections = {
                { title = "Neu", items = {
                    "Optionaler Zielbutton neben jeder Quest in Questies Tracker.",
                }},
                { title = "Verbessert", items = {
                    "Neue Forever-Schnittstellenversion, überarbeitete Masterbutton-Größe und ein WoW-Rahmen für den Minimap-Button.",
                    "Im transparenten Questfenster erscheinen Ziehhilfe und Umschalter bei Mausberührung. Einstellungen und Feedback stehen nebeneinander.",
                }},
            }},
        { version = "1.2.0", date = "30.09.2026", sections = {
                { title = "Neu", items = {
                    "**Retail 12.1** wird unterstützt. Dafür liest Quest Targets das laufende Questlog und sichtbare Namensplaketten ohne QuestieDB.",
                }},
                { title = "Behoben", items = {
                    "Wenn das Questlog nicht gelesen werden kann, erscheint ein Hinweis statt einer scheinbar leeren Liste.",
                }},
            }},
        { version = "1.1.0", date = "28.09.2026", sections = {
                { title = "Neu", items = {
                    "Die **transparente Ansicht** lässt nur die Questliste stehen. Das Auge am Fenster schaltet die Ansicht um und blendet sich nach kurzer Zeit aus.",
                }},
                { title = "Verbessert", items = {
                    "Schließen-Button und Scrollleiste wurden an das neue Layout angepasst.",
                }},
            }},
        { version = "1.0.22", date = "28.09.2026", sections = {
                { title = "Verbessert", items = {
                    "Die Datenanbindung an QuestieDB wurde aktualisiert. Die öffentliche Addon-Datei nutzte weiterhin den passenden separaten Datenanbieter.",
                }},
            }},
        { version = "1.0.16", date = "27.09.2026", sections = {
                { title = "Neu", items = {
                    "Der **Feedbackbutton** öffnet einen kopierbaren Link für Fehlerberichte und Wünsche. Dafür ist kein GitHub-Konto nötig.",
                }},
            }},
        { version = "1.0.15", date = "27.09.2026", sections = {
                { title = "Verbessert", items = {
                    "**Mausrad und Scrollleiste** ersetzen die Seitenpfeile. Ein Regler in den Optionen ändert die Fenstergröße.",
                    "Tooltips wurden vereinfacht, Hotkeys bekamen einen eigenen Bereich und alle sechs Sprachen wurden aktualisiert.",
                }},
            }},
        { version = "1.0.13", date = "25.09.2026", sections = {
                { title = "Verbessert", items = {
                    "Fehlt QuestieDB, verweist der Hinweis auf das passende Paket für Classic Era oder Forever. Der Link lässt sich im Fenster zum Kopieren auswählen.",
                }},
            }},
        { version = "1.0.12", date = "25.09.2026", sections = {
                { title = "Neu", items = {
                    "Unterstützung für **WoW Classic Era** 1.15.9 neben der Forever-Beta.",
                }},
                { title = "Behoben", items = {
                    "Classic-Quests, Verfolgung, Abschluss und Rechtsklick ins Questlog werden korrekt gelesen. Classic-Spawnkoordinaten bleiben unverändert.",
                }},
            }},
        { version = "1.0.11", date = "25.09.2026", sections = {
                { title = "Neu", items = {
                    "Erste belegte Version für die Forever-Beta. Ein Button pro Quest und ein **Masterbutton** suchen nach offenen Questmobs oder abgabebereiten NPCs.",
                    "QuestieDB ergänzt Ziele aus Killquests, gemeinsame Killziele und Gegner, die benötigte Gegenstände fallen lassen. Lesbare Namensplaketten können weitere passende Ziele liefern.",
                    "Die Questliste zeigt den Fortschritt, filtert verfolgte Quests und öffnet mit Rechtsklick das Questlog. /qt öffnet und schließt das Fenster.",
                    "Zielmarkierung, Hotkey, Tooltips und sechs Sprachen lassen sich in den WoW-Optionen einstellen.",
                    "Der Quest-Kompass erscheint an der Minimap und kann als beweglicher Masterbutton genutzt werden. Die klassische Variante kann einen eigenen Text anzeigen.",
                }},
            }},
    },
    enUS = {
        { version = "1.9.24", date = "Preview", sections = {
                { title = "Privacy", items = {
                    "Closing **Copy diagnostics** clears the report from the window. Marking options now explain what your group can see.",
                }},
            }},
        { version = "1.9.23", date = "Dec 30, 2026", sections = {
                { title = "Next! 2.0 announcement", items = {
                    "**Last 1.x update.** Nothing changes today. The login announcement appears once per account, even with automatic patch notes off.",
                    "Use **/qt 2.0** and **What will I need for 2.0?** to see which optional plugins match your active addons. The next update requires **Next! and Next! Connect**.",
                }},
                { title = "Settings", items = {
                    "In **gamepad mode**, use **sliders** to change options. This avoids opening a menu that could block input.",
                }},
            }},
        { version = "1.9.22", date = "Dec 28, 2026", sections = {
                { title = "Target search", items = {
                    "If a search misses a quest or guide target, the **Master button**, its keybind and the **Next! macro** try it again when its nameplate appears. They keep working through the other targets as you move.",
                }},
            }},
        { version = "1.9.21", date = "Dec 27, 2026", sections = {
                { title = "Target search", items = {
                    "If a search misses while you’re moving, Next! tries more quest and guide targets on your next press. The **Master button**, its keybind and the **Next! macro** share your progress even when **My Targets** adds no names.",
                }},
                { title = "WoW Forever", items = {
                    "If **QuestieDB** is missing, Next! shows its own notice when you log in. In **gamepad mode**, the notice closes as soon as you start moving.",
                }},
            }},
        { version = "1.9.20", date = "Dec 24, 2026", sections = {
                { title = "My Targets", items = {
                    "When you include **My Targets** in your search, you can select saved friendly NPCs again with the **Master button**, its keybind or the **Next! macro**.",
                    "If one press can’t cover the whole list, the **Master button** gives quest targets priority over saved targets. To search only your saved targets, enable the **My Targets** button under **Buttons & Bar**.",
                    "If a search misses while you’re moving, the next press continues through the remaining names in long lists.",
                }},
            }},
        { version = "1.9.19", date = "Dec 23, 2026", sections = {
                { title = "Target picker", items = {
                    "**New – Directions in WoW Forever.** With **Shortest Path Forever** and **QuestieDB** enabled, **Shift + left-click** a quest target or a name in **My Targets** outside combat. You’ll get directions to the nearest known spawn, even across continents if there’s only one. The tooltip shows both click actions.",
                    "**New – Opening direction.** Open the picker **below** a horizontal bar. For vertical bars, choose **left** or **right**, or let Next! pick the side with more room. The **arrow** moves to the opening side of the button, even when the picker switches sides near the screen edge. This also works with **Bartender4**.",
                    "You can now save and select friendly NPCs in **My Targets** without attacking them.",
                    "When the **target picker** is closed, moving only updates the target order. Waypoint changes no longer trigger a quest log scan if the focused quest stays the same.",
                }},
                { title = "Questie", items = {
                    "**Next! icons** stay beside their quests as you move the Questie tracker. When you drag the frame to make it smaller, icons disappear as soon as they no longer fit.",
                }},
            }},
        { version = "1.9.18", date = "Dec 22, 2026", sections = {
                { title = "Questie", items = {
                    "**Next! icons** match the size of Questie’s buttons and move with each quest as you scroll. When you shrink or hide the tracker, icons that no longer fit disappear immediately.",
                }},
                { title = "Feedback", items = {
                    "**Copy diagnostics** selects the text for the feedback form. Press **Ctrl+C** or **Cmd+C** to copy it. Choose **Full report** for support.",
                }},
            }},
        { version = "1.9.17", date = "Dec 21, 2026", sections = {
                { title = "RareScanner", items = {
                    "On WoW Forever, **zone search** now uses RareScanner icons on the world map to help Next! target nearby rares first.",
                    "Removing a mark immediately takes that rare out of marked-only searches. Zone search remembers its known locations until you log out or reload your UI.",
                }},
                { title = "WoW-Pro", items = {
                    "If Next! can’t read your current guide step, the **master button** temporarily stops listing WoW-Pro as active.",
                }},
            }},
        { version = "1.9.16", date = "Dec 20, 2026", sections = {
                { title = "RareScanner", items = {
                    "**Rare targeting** works again with RareScanner 1.60.1.24 on WoW Forever. Next! uses marked locations and QuestieDB to rank targets by distance without drawing spawn areas when you change zones. Your saved setting applies again.",
                }},
                { title = "WoW-Pro", items = {
                    "**New – WoW Forever.** The master button, its hotkey and the Next! macro include the active leveling target when QuestieDB recognizes it. You can turn off **Follow WoW-Pro targets** under Modules.",
                }},
                { title = "OpenXP", items = {
                    "**New – WoW Forever.** The master button, its hotkey and the Next! macro now include targets from OpenXP 2.1.3 or later. Pausing the guide removes its targets. You can turn off **Follow OpenXP targets** under Modules.",
                }},
                { title = "Patch Notes", items = {
                    "**New** – Click the question below the latest release to find out where to read updates for other add-ons.",
                }},
            }},
        { version = "1.9.15", date = "Dec 19, 2026", sections = {
                { title = "RareScanner", items = {
                    "In WoW Forever, Next! temporarily turns off and locks **Enable rare targeting** when RareScanner uses the spawn area display introduced in 1.60.1.24. This helps prevent freezes when changing zones. Your preference is preserved.",
                }},
            }},
        { version = "1.9.14", date = "Dec 19, 2026", sections = {
                { title = "Performance", items = {
                    "Next! recalculates fewer targets when you change zones or subzones. When QuestieDB lacks spawn locations, Next! retries only the affected NPCs.",
                }},
            }},
        { version = "1.9.13", date = "Dec 16, 2026", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Update **QuestieDB** separately to **1.1.15** so Next! can show both corrected objectives for **The State of the Mines** (quest 92745).",
                }},
            }},
        { version = "1.9.12", date = "Dec 16, 2026", sections = {
                { title = "Macros", items = {
                    "The **Next! macro** on your action bar no longer uses **/run**. You can use it without accepting Blizzard’s script warning.",
                }},
            }},
        { version = "1.9.11", date = "Dec 15, 2026", sections = {
                { title = "Gamepad · WoW Forever", items = {
                    "With a gamepad, the **Next! macro** can again target quest NPCs you’re facing even when their nameplates are hidden.",
                }},
            }},
        { version = "1.9.10", date = "Dec 15, 2026", sections = {
                { title = "Gamepad · WoW Forever", items = {
                    "**New** – The **Next! intro** now supports gamepads. Run **/qt intro** and Mrrml will show you how to use Next! with a button or macro and open the target picker.",
                }},
                { title = "Macros", items = {
                    "Out of combat, the **Next! macro**, master button and its keybind check targets in the same order. If a search misses, you can switch between all three and pick up where you left off.",
                }},
            }},
        { version = "1.9.9", date = "Dec 14, 2026", sections = {
                { title = "Macros", items = {
                    "**Next!** macros keep updating their targets if WoW briefly loses track of a macro by name after an edit.",
                    "Using **/qt macro off** followed by **/qt macro** restores targeting even if WoW confirms the change late and your target stays the same.",
                }},
                { title = "Targeting", items = {
                    "When area names are missing, possible local quest targets stay in the search. Next! checks again and removes confirmed out-of-area targets from local searches.",
                }},
                { title = "Addon Gazette", items = {
                    "In **Addon Gazette 1.1.1**, you can filter Next! patch notes by the new categories. Newly imported entries show the correct release date in every language.",
                }},
            }},
        { version = "1.9.8", date = "Dec 13, 2026", sections = {
                { title = "Macros", items = {
                    "**My Targets**, **ItemTree** and **Next! Rares** keep their macros up to date even when WoW takes longer to confirm a change. After a miss, the search continues past names that are too long to fit.",
                    "**Reset macros** now lists created macros and macros awaiting confirmation separately in chat.",
                }},
                { title = "Targeting", items = {
                    "If a quest takes time to load, its **focus**, learned names and last known targets are preserved.",
                    "After you change zones, targets elsewhere stay in the overview and out of local searches. Next! retries missing location data.",
                    "**ItemTree** recognizes duplicate names even when accented or Cyrillic letters differ in case.",
                }},
                { title = "Quest Tracker", items = {
                    "A **quest tracker integration** error no longer interrupts macro updates.",
                    "Next! does less work on hidden lists and nameplates while you move or the quest log stays unchanged.",
                }},
                { title = "Patch Notes", items = {
                    "Drag the **Patch Notes** window by its title bar. It stays open when you close Options. Click **X** to close the notes.",
                }},
            }},
        { version = "1.9.7", date = "Dec 12, 2026", sections = {
                { title = "Macros", items = {
                    "**New – Target picker macro.** Use **/qt picker** to open the list outside combat. In combat, use the **Open target picker** hotkey.",
                    "After **/reload**, Next! updates your existing **action bar macro** even if WoW takes longer to load the macro data. If WoW takes time to show the new text, the macro still updates as your quests change.",
                }},
                { title = "Targeting", items = {
                    "With long lists, **My Targets** no longer pushes quest targets out of the Master button’s first search. A turn-in NPC found during that search stays selected.",
                    "When searching quests and personal targets together, the Master button continues where it left off after short moves if the order stays the same. Duplicate names no longer change quest priority.",
                }},
                { title = "RareScanner", items = {
                    "**Zone search** retries missing spawn locations after a few seconds. If the zone list fails to load, you can still target manually marked rares.",
                    "You can select **marked rares** immediately while Next! loads their spawn locations in small batches.",
                }},
                { title = "Quest Tracker", items = {
                    "When your focused quest is ready to turn in, **Target focused quest** now targets its turn-in NPC if Next! can identify it, even without the Queston Forever integration.",
                    "Choosing hotkeys only or the macro in **/qt intro** now leaves your **quest tracker button** settings unchanged.",
                }},
                { title = "Controls and diagnostics", items = {
                    "The **target bar** keeps its last position if the interface is still loading when you stop dragging it.",
                    "The **target picker** can now close after combat if Next! confirms that the same target is still eligible. You can also exit the tutorial before the picker opens.",
                    "Next! warns you when a **controller button** is inactive after assignment. Use **/qt debug** to check the picker and Master bindings.",
                    "The experimental **/qt macro position** command no longer listens for keyboard input.",
                    "**Copy diagnostics** distinguishes disabled trackers from buttons hidden during combat. Local error reports expire after seven days or when the WoW build changes.",
                    "**New – Addon Gazette 1.0.** The archive shows patch notes in the language you chose for Next! You can filter changes by type starting with 1.9.7.",
                }},
            }},
        { version = "1.9.6", date = "Dec 11, 2026", sections = {
                { title = "Macros", items = {
                    "**Reset macros** lists newly created macros in chat.",
                    "Next! waits to update its macros while the **macro window** is open, so you can keep editing your draft. Manual macro actions now remind you to close the editor first.",
                    "If all **character macro slots** are full, Next! resumes setup when a slot opens. A WoW dialog shows where to create missing macros in Next! settings. The **My Targets** macro is created when you save your first target.",
                    "When space is limited, **Reset macros** shows how many more character macro slots to free.",
                }},
                { title = "Target picker", items = {
                    "The **Next! macro arrow** on Blizzard action bars hides during combat and returns to the current macro slot afterward. The target picker keybind still works in combat.",
                }},
                { title = "Quest Tracker", items = {
                    "Explicitly enabled **quest tracker integrations** show their compasses in **Hotkey only** mode.",
                    "**Questie tracker compasses** hide during combat. After combat, they reappear beside the quests currently shown.",
                }},
                { title = "Login", items = {
                    "Next! reads the quest log after login. During first-time setup, the **Master Button** stays hidden until you choose a display option in the tutorial or dismiss the invitation.",
                }},
                { title = "Target bar and quest window", items = {
                    "The **bar lock** checks the cursor only while Shift is held. The **quest window** checks it only while visible with transparency enabled.",
                }},
            }},
        { version = "1.9.5", date = "Dec 11, 2026", sections = {
                { title = "Macros", items = {
                    "At login and after switching characters, Next! waits for WoW to report both world entry and the loading of Blizzard settings before writing its **character macros**.",
                }},
                { title = "Compatibility", items = {
                    "Next! supports **QuestieDB 1.1.13**. You can continue using an older compatible version.",
                }},
            }},
        { version = "1.9.4", date = "Dec 9, 2026", sections = {
                { title = "Languages", items = {
                    "**New – Seven additional languages.** Next! is now available in **Brazilian Portuguese, Italian, Korean, Japanese, Traditional Chinese (Taiwan), Russian and Latin American Spanish**. Next! uses your WoW language by default. Change it under **Settings → General → Language**.",
                }},
                { title = "Action Bar Macro", items = {
                    "The **Target Picker arrow** now also appears on the **Next!** macro on **Bartender4** action bars.",
                }},
            }},
        { version = "1.9.3", date = "Dec 7, 2026", sections = {
                { title = "Action Bar Macro", items = {
                    "A previously used **Next!** macro is available again in **/qt intro** without a reset. It stays in the same action bar slot.",
                }},
                { title = "Queston Forever", items = {
                    "**New – Queston Forever integration.** With Queston Forever 0.9.11 or later, both tracker layouts show a compass beside supported quests. Left-click to target the mob or turn-in NPC, right-click to focus the quest. The compass hides in combat.",
                }},
                { title = "Settings", items = {
                    "**New – Shared character settings.** Next! shares preferences across characters on the same WoW account and client. After updating, choose which character’s settings to use, or come back with **/qt share**. **My Targets**, character macros and keybindings keep their existing assignments.",
                }},
                { title = "My Targets", items = {
                    "**New – Bulk target import.** Under **Add to My Targets by name → Add list**, paste one mob name per line. New names are appended in the order entered.",
                    "**New – Mob name suggestions.** When you type a single mob name, **My Targets** suggests up to five names from QuestieDB that start with your text, in alphabetical order. Click a suggestion to fill in the name.",
                    "**New – Saved targets in the tooltip.** The **My Targets** button tooltip lists your saved mobs.",
                }},
                { title = "Feedback", items = {
                    "**New – Copy Diagnostics.** Choose **Copy diagnostics** to copy versions, settings and targeting state for a bug report.",
                    "**Copy Diagnostics** uses a WoW-compatible format so all fields survive copying.",
                }},
                { title = "Target Tracker", items = {
                    "**All Targets** shows **My Targets** first, followed by the current zone and the other zones. The bulk import instructions stay visible.",
                }},
            }},
        { version = "1.9.2", date = "Dec 7, 2026", sections = {
                { title = "RareScanner", items = {
                    "**Scan all rares in zone** fills the Rare button’s list again with RareScanner Forever 1.60.1.18, even when the world map is closed.",
                }},
            }},
        { version = "1.9.1", date = "Dec 4, 2026", sections = {
                { title = "Target Picker", items = {
                    "**New – Target Picker.** Open it at your cursor with a keybind, or click the three gold chevrons on the master button or the **Next!** macro on a Blizzard action bar.",
                    "Click a quest in your area to target a matching mob. Expand a quest to pick an individual mob, search by name, or turn on **Include other areas**.",
                    "The list updates outside combat. It closes on a valid target and stays open if there is no match or another player has tagged the mob. In combat you can select targets from the prepared page. Search, editing, page changes and automatic closing resume after combat.",
                    "Under **Buttons & Bar → Target picker**, you can turn off either arrow or outside-click dismissal independently. All three options are on by default.",
                    "**Fixed.** The Quest Log exclamation mark is visible again on WoW Forever. The macro arrow also appears if WoW loads an earlier version of the Next! macro at login.",
                }},
                { title = "My Targets", items = {
                    "**New – Personal target list.** Save mobs by name, with the gold plus, or with a keybind for your current target. Click the red × to remove an entry. **Search all modules** includes the list by default.",
                    "**New – Target button and macro.** Use the optional button or the **My Targets** character macro to target saved mobs. **Target Markers → My Targets** uses your preferred raid marker by default.",
                }},
                { title = "Classic Target Tracker", items = {
                    "**New – Nearby quest filter.** Click the tracking icon to show only nearby quest targets. Quest progress appears on the right of each row. **Collapse/expand all** also includes **My Targets**.",
                }},
                { title = "Next! Intro", items = {
                    "**New – Target Picker practice quests.** Type **/qt intro** to practice picking a target with Mrrml, then try a raid marker or, on supported clients, a ping. Only the **Master button** route shows the default buttons for your active modules.",
                }},
                { title = "Targeting bar", items = {
                    "**New – Three divider styles.** Choose **Compass rose** (default), **Brass pin** or **Bronze chain**. The original design is available as **Vanilla**.",
                    "**Updated defaults.** Button spacing is **10 px**, and the background and bronze border are on. Dividers remain on by default. Your saved settings carry over.",
                }},
                { title = "DaylightUI", items = {
                    "**New – DaylightUI integration.** On WoW Forever, DaylightUI 2.6.1 or later shows Next! compasses beside supported tracked quests. Left-click to target a mob or right-click to focus the quest. Find the integration under **Buttons & Bar**.",
                }},
                { title = "WoW Forever", items = {
                    "**Fixed.** **Ping** now uses the native target ping on the Korean WoW Forever client.",
                }},
            }},
        { version = "1.9.0", date = "Dec 3, 2026", sections = {
                { title = "Action Bar Macros", items = {
                    "**New on all supported WoW clients.** Next! creates the **Next!** master macro per character, plus **ItemTree Mobs** and **Next! Rares** for enabled ItemTree, RareScanner, or SilverDragon integrations. Drag the macros from **/macro** to your action bar.",
                    "Restore your Next! macros under **Buttons & Bar → Display → Reset macros**.",
                }},
                { title = "Next! Intro", items = {
                    "Mrrml shows you how to drag the new macro onto your action bar. Open **Next! Intro** with **/qt intro**.",
                }},
                { title = "Adventure Guide Forever", items = {
                    "**New: Adventure Guide Forever support.** Enable **Search all modules** to include targets from the current guide step. Quest givers and turn-ins require QuestieDB for Forever.",
                }},
                { title = "Target Tracker", items = {
                    "Find quests by mob name or show and hide **Target Tracker** with a keybind. Next! also follows the quest you focus in WoW’s tracker.",
                }},
                { title = "Options and Display", items = {
                    "**Display** and **Modules** have their own sections. Clicking **Defaults** updates the open Next! options page immediately.",
                }},
                { title = "EllesmereUI", items = {
                    "**EllesmereUI tracker:** Next target buttons now disappear immediately when you collapse quests or zones in the Custom Quest Tracker, instead of after a short delay.",
                }},
                { title = "Retail", items = {
                    "Updated Retail compatibility for WoW 12.1.7.",
                }},
            }},
        { version = "1.8.7", date = "Nov 30, 2026", sections = {
                { title = "Guidelime", items = {
                    "**New: Guidelime support on WoW Forever!** The master button and its hotkey now also search Guidelime’s active quest NPCs and mobs. Enable target buttons in Guidelime. The integration is available under **Buttons & Bar**.",
                }},
                { title = "RareScanner", items = {
                    "**RareScanner on Retail and Classic.** The purple targeting button is now available automatically when RareScanner loads on Retail, Classic Era, Burning Crusade Classic, and Mists of Pandaria Classic. It searches marked rares or known rares in the zone.",
                }},
                { title = "OneMoreQuest", items = {
                    "**New: OneMoreQuest support!** On WoW Forever, Next! adds a compass beside eligible quests in OneMoreQuest 0.17.0 or later. Left-click to target or right-click to focus the quest. Turn it off under **Buttons & Bar**. The buttons hide in combat.",
                }},
            }},
        { version = "1.8.6", date = "Nov 30, 2026", sections = {
                { title = "Quest tracker", items = {
                    "**Group by zone** puts your current zone first. Use **−** to collapse all visible zones and **+** to expand them. Under **High contrast**, adjust the opacity behind quest text and zone headings.",
                    "On Forever, the quest tracker uses the native search box and scrollbar. In transparency mode, search, filter and zone controls stay visible for two seconds after you move away, just like the eye icon. Quest targets use the master button’s compass.",
                    "The quest list is titled **Next!**. Settings are next to the eye icon, and **Feedback** is in the options.",
                    "The **quest list** counts mobs in the current zone and known mobs elsewhere separately. Hover over the quest to see the names of mobs outside the zone. A red warning appears when no mobs are known.",
                }},
                { title = "Getting started", items = {
                    "**Next! Intro** asks whether you want a quick tour on first launch and when you type **/qt intro**. Choose **Yes, show me** to meet Mrrml.",
                    "After Mrrml’s practice quest, try a **Raid Marker** or, on supported clients, a **Ping** on yourself. Your choice applies to the master button and quest list.",
                    "Mrrml removes the practice marker at the end of the intro.",
                }},
                { title = "Options", items = {
                    "New and changed options in WoW Forever glow with a **NEW** label. The AddOns list also highlights **Next** until you’ve seen the changes.",
                }},
            }},
        { version = "1.8.5", date = "Nov 28, 2026", sections = {
                { title = "Getting started", items = {
                    "**Next Intro:** Mrrml helps new players get started with Next. In the addon options, go to **Next > General > Introduction > Start**, or type **/qt intro**.",
                }},
            }},
        { version = "1.8.4", date = "Nov 27, 2026", sections = {
                { title = "SilverDragon", items = {
                    "**New: SilverDragon support!** The purple rare button and its hotkey target the rare you focus on SilverDragon’s world map. **Scan all rares in zone** is on by default and searches known rares in your current zone. RareScanner takes priority when both addons are available. The button appears automatically when either addon is available.",
                }},
                { title = "Patch notes", items = {
                    "A dwarf and a murloc greet you with speech bubbles in the Patch Notes window.",
                    "**Show new patch notes on startup** is off by default. You can enable it at the bottom of the Patch Notes window.",
                }},
                { title = "Default settings", items = {
                    "**Automatic module activation:** When a compatible addon loads, Next enables its integration and shows its targeting buttons. Modules you turn off stay off.",
                    "The quest window starts off. Module search, dividers, button tooltips and muting the target-clearing sound start on. Bar spacing is 0 px. The rare button uses Ping on supported clients.",
                    "The **Defaults** button in Next’s options on Forever resets only Next options.",
                }},
            }},
        { version = "1.8.3", date = "Nov 26, 2026", sections = {
                { title = "FlareUI", items = {
                    "**New: FlareUI support!** Enable **FlareUI integration** under **Buttons & Bar** to show a Next targeting button beside supported quests in FlareUI’s tracker. Left-click to target and right-click to focus the quest. Requires FlareUI 7.0.17 or later on Forever. Buttons hide in combat.",
                }},
                { title = "Quest list", items = {
                    "**Quest buttons:** Clicking again keeps a living target for that quest selected. This applies to the Next quest list and the buttons in Questie, EllesmereUI and FlareUI.",
                }},
                { title = "ItemTree", items = {
                    "The **ItemTree button** tooltip lists all currently imported mobs.",
                }},
                { title = "Targeting bar", items = {
                    "**Targeting bar** tooltip titles now start with **Next**. The master button makes it clearer what it searches and how to move the bar.",
                }},
            }},
        { version = "1.8.2", date = "Nov 25, 2026", sections = {
                { title = "Follow The Arrow", items = {
                    "**New: Follow The Arrow support!** Under **Buttons & Bar**, enable **Follow The Arrow guide targets**. The master button uses the current guide step’s targets from **FTA Target**, including without QuestieDB. Enable the macro in Follow The Arrow. The current Retail version of Follow The Arrow does not provide it.",
                    paragraph = "Thanks to **EscapeKeyEscapee** for suggesting Follow The Arrow support!",
                }},
                { title = "Polestar", items = {
                    "The **Master Button** tries the current Polestar target first when QuestieDB is absent and RestedXP provides no targets.",
                    "If Polestar is your only guide addon, the missing QuestieDB popup no longer appears at login.",
                    "The **Master Button** now includes creatures Polestar lists for collecting items or using a quest item.",
                    "When you use Polestar without QuestieDB, the quest window shows how to enable Polestar targeting in Next.",
                }},
                { title = "RareScanner", items = {
                    "The **RareScanner button** now respects **Show button tooltips**.",
                    "With a single rare in the list, the purple button clears dead targets with every marking setting.",
                    "**Zone search** loads spawn locations in small batches. Target names are available immediately.",
                }},
                { title = "Performance", items = {
                    "Nameplate changes no longer reload the entire quest log. The targeting bar and tracker buttons do less work when targets and settings stay the same.",
                }},
            }},
        { version = "1.8.1", date = "Nov 24, 2026", sections = {
                { title = "Addon name", items = {
                    "**Next** is the addon's name starting with version 1.8.1. Your settings and keybinds carry over when you update.",
                }},
            }},
        { version = "1.8.0", date = "Nov 24, 2026", sections = {
                { title = "Massive Improvements", items = {
                    "**Combined targeting** — The master button searches the quest log and enabled RestedXP, Polestar, ItemTree and RareScanner sources together. Each click out of combat prioritizes targets with nearer known coordinates, including turn-in NPCs. The blue button searches only RestedXP guide targets.",
                    "**Search all modules** appears under **Show master button** and is on by default. Turn it off to limit the master button to quest log targets.",
                    "**RareScanner button** — Updates distance order even with a rare selected and checks nearby readable nameplates before the next macro page. Even while standing still, each click can retry the nearest rare when there is room for another name in the macro.",
                }},
                { title = "Target markers", items = {
                    "**Marking per button:** Under **Target markers**, choose **Raid marker** or **No marking** for each targeting button. On WoW Forever and Retail, you can also choose **Ping**. WoW’s ping settings control whether you see pings in chat.",
                    paragraph = "Thanks to **Caedis** for suggesting target pings!",
                }},
                { title = "Options", items = {
                    "Native options are now grouped under **Quest Targets** and **Buttons & Bar**. Open **Patch Notes** or **Feedback** under **General**. Indented options become available when their parent feature is enabled and available.",
                    "Enable **Show bar background** under **Appearance & Position** to add a dark WoW background behind the targeting bar. The bronze border is slightly thicker.",
                }},
                { title = "Known Issues", items = {
                    "**Known issue on the German WoW Forever client** — Some NPCs have different names depending on their gender. QuestieDB supplies one name per NPC. If the in-game variant is missing, the master button may skip that NPC in name searches, as with “Diebin der Wüstenläufer”.",
                }},
            }},
        { version = "1.7.5", date = "Nov 22, 2026", sections = {
                { title = "Polestar", items = {
                    "**Polestar guide targets:** On WoW Forever, with Polestar installed, enable the normally disabled **Buttons → Targeting bar → Follow Polestar guide targets** option. The master button searches named open goals in the displayed guide step; without targets it falls back to quest search. Changes apply after combat. If RestedXP is also enabled and available, it takes precedence.",
                    "For collection goals, the master button also searches alternate NPC sources. Clicking again keeps a valid friendly NPC selected.",
                    paragraph = "Thanks to **postblink** for the Polestar integration!",
                }},
            }},
        { version = "1.7.4", date = "Nov 21, 2026", sections = {
                { title = "Quest list", items = {
                    "The **quest list** groups quests alphabetically by the zones in your quest log. Click a zone heading out of combat to collapse or expand it. Your choices are saved per character.",
                }},
                { title = "Targeting bar", items = {
                    "**Lock button bar position** prevents accidental movement when right-dragging. Enable it under **Buttons → Targeting bar**, or hold **Shift** over the bar outside combat and click the lock in its top-left corner.",
                    paragraph = "Thanks to **virtual_pip** for suggesting this on CurseForge!",
                }},
                { title = "Patch Notes window", items = {
                    "Check **Don't show next Patch Notes** in the bottom-right corner to skip automatic opening after updates. Open **Options → AddOns → Quest Targets → Patch Notes** to read the notes or re-enable automatic opening.",
                }},
                { title = "Feedback", items = {
                    "**Scanning instructions** appear above the QR code, and the copy instructions appear directly above the URL field.",
                }},
            }},
        { version = "1.7.3", date = "Nov 20, 2026", sections = {
                { title = "Options", items = {
                    "Fixed an error in Blizzard's **Social settings**.",
                }},
            }},
        { version = "1.7.2", date = "Nov 19, 2026", sections = {
                { title = "RareScanner", items = {
                    "**Nearest rares first:** The purple button orders marked rares and the zone list by distance to the nearest known RareScanner spawn point, so nearby rares are checked sooner.",
                }},
                { title = "Targeting bar", items = {
                    "**Current position on every click:** Out of combat, targeting buttons read your position for distance-based searches only when you click or press a hotkey. If you've moved, the search starts at the top of the updated list. If you stay in place, further clicks check the next names.",
                }},
            }},
        { version = "1.7.1", date = "Nov 19, 2026", sections = {
                { title = "RareScanner", items = {
                    "**Keep your target:** A living rare on the search list stays selected when you click the purple button again or press its hotkey.",
                }},
                { title = "Targeting bar", items = {
                    "**Separate target searches:** The red master button looks for quest targets and adds targets from the active RestedXP guide step when enabled. The blue RestedXP, yellow ItemTree and purple RareScanner buttons each search their own list.",
                }},
            }},
        { version = "1.7.0", date = "Nov 19, 2026", sections = {
                { title = "RareScanner", items = {
                    "**WoW Forever:** Targeting requires the RareScanner addon. It works out of combat and within WoW’s targeting range.",
                    "**World map:** Left-click rare NPCs to mark them. Click the purple **RareScanner Button** on the targeting bar to search for all marked rares. The tooltip lists the targets.",
                    "**RareScanner macro:** Depending on name length, the macro usually fits **2–4 rare mobs per click**. If the list has more rares, click again to check the next ones.",
                    "**Show RareScanner Button:** You can hide the compass under **Buttons → Targeting bar**. It is shown by default and grayed out when it has no targets to search for. It stays visible in combat, with targeting disabled.",
                    "**Target RareScanner rares:** Under **Hotkeys**, you can assign two keys to the purple button. Each key press searches like a left-click.",
                    "**Search all rares in the zone:** Enable this under **Buttons → Targeting bar** to search for every rare NPC RareScanner lists in your current zone, including unmarked ones. The list updates as you change zones and includes rares in your current dungeon when RareScanner has data for it. Off by default.",
                    "**Minimap:** Left-click a rare's RareScanner icon to look for that NPC. A **radar pulse** confirms the click. If the minimap handles the first click, click again to attempt targeting.",
                }},
                { title = "Targeting bar", items = {
                    "**Targeting bar:** Under **Buttons → Targeting bar**, set **Button layout** to horizontal or vertical and **Button spacing** to 0–32 px. Turn on **Show bronze border** for one chamfered bronze frame around the entire bar inspired by FlareUI's unit frames. Defaults are horizontal, 4 px spacing and border off.",
                    "**Show dividers:** Toggle the gold-to-silver dividers with star tips independently of the bronze border. The dividers rotate when the bar is vertical.",
                    "**Modern quest compass:** The classic text button and its width, height and text options have been removed. If you used the classic button, the update switches it to the compass at your saved position. Adjust its size under **Buttons → Targeting bar → Button size**.",
                }},
                { title = "Patch Notes window", items = {
                    "**Patch Notes:** On your first login with a new version, the history opens once per account and stays open until you close it. Find it under **Options → AddOns → Quest Targets → Patch Notes**. The notes follow your chosen addon language.",
                }},
            }},
        { version = "1.6.1", date = "Nov 15, 2026", sections = {
                { title = "New", items = {
                    "**EllesmereUI:** Quest Targets adds buttons to the Custom Quest Tracker on Forever. Left-click to search for a target or right-click to focus the quest.",
                    "**Feedback:** The dialog provides a QR code for the feedback form.",
                }},
                { title = "Improved", items = {
                    "Assign mouse buttons, the mouse wheel, and key combinations as targeting shortcuts anywhere in the game window.",
                    "Questie and EllesmereUI have separate spacing controls under **Buttons**.",
                    "You can mute the sound that plays when a target is cleared.",
                }},
            }},
        { version = "1.6.0", date = "Nov 10, 2026", sections = {
                { title = "New", items = {
                    "**ItemTree integration:** Install and enable ItemTree separately. Open an ingredient’s **Sources** view, expand **Show more** if needed, and click **Import mobs**. Quest Targets imports the mobs that drop that ingredient.",
                    "**ItemTree targeting:** Enable the yellow compass under **Buttons → Show ItemTree button** or assign a key under **Hotkeys → Target ItemTree mobs**. If a click finds nothing, click again to check more names.",
                    "**Action bar macro:** When possible, importing creates the character macro **ItemTree Mobs**. Drag it from the macro window to your action bar. The targeting button and its hotkey work without a free macro slot.",
                    "The **targeting bar** holds the red Master button, the blue RestedXP button, and the yellow ItemTree button.",
                }},
                { title = "Improved", items = {
                    "Move and resize the three buttons together, and choose which ones to show.",
                    "ItemTree searches prioritize targets in your zone and use known spawn points when available.",
                }},
            }},
        { version = "1.5.1", date = "Nov 3, 2026", sections = {
                { title = "New", items = {
                    "Drag the **bottom-right corner** to resize the quest window. Its size and position are saved.",
                    "Turn off Questie’s target buttons or adjust their spacing.",
                }},
                { title = "Improved", items = {
                    "The **minimap button** works better with addons that collect minimap buttons.",
                    "The options show the installed version. New settings use the compass as the Master button.",
                }},
            }},
        { version = "1.5.0", date = "Nov 3, 2026", sections = {
                { title = "Improved", items = {
                    "One download supports Classic Era, Burning Crusade Classic, Mists of Pandaria Classic, Forever, and Retail.",
                    "Quest Targets selects the quest data for your client. Install QuestieDB separately on clients that need it.",
                }},
            }},
        { version = "1.4.2", date = "Nov 3, 2026", sections = {
                { title = "Improved", items = {
                    "**QuestieDB** is a separate download and can be updated on its own. Retail does not require it.",
                }},
            }},
        { version = "1.4.1", date = "Nov 2, 2026", sections = {
                { title = "Improved", items = {
                    "Master and Focus now have both slots in WoW’s keybindings menu. Quest Targets asks before replacing a key that is already assigned.",
                    "Quest Targets appears in AddOn options immediately after login. Controls for the other button style are grayed out.",
                }},
                { title = "Fixed", items = {
                    "Changes and cleared bindings in WoW’s keybindings menu persist after reloading.",
                    "Right-click opens the quest log only out of combat. Map and target matching is more reliable.",
                }},
            }},
        { version = "1.4.0", date = "Oct 30, 2026", sections = {
                { title = "New", items = {
                    "Master and Focus each have two binding slots for keyboard keys and supported controllers.",
                }},
                { title = "Improved", items = {
                    "Change or clear one binding while keeping the other. Press Escape to cancel assignment.",
                }},
            }},
        { version = "1.3.0", date = "Oct 29, 2026", sections = {
                { title = "Improved", items = {
                    "Version 1.3.0 publishes the Master button positioning controls and QuestieDB 1.0.9 together as introduced in 1.2.9.",
                }},
            }},
        { version = "1.2.9", date = "Oct 28, 2026", sections = {
                { title = "New", items = {
                    "**Move master button** adds a drag handle in Settings. Choose Done to save, press Escape to cancel, or choose Reset position to preview the default.",
                }},
                { title = "Improved", items = {
                    "Classic and Forever packages included the matching QuestieDB 1.0.9 for each client.",
                }},
            }},
        { version = "1.2.8", date = "Oct 16, 2026", sections = {
                { title = "Fixed", items = {
                    "Bundling QuestieDB 1.0.6 restored compatibility with Questie 12.1.0.",
                }},
            }},
        { version = "1.2.7", date = "Oct 15, 2026", sections = {
                { title = "New", items = {
                    "Use **/qt debug** to see details about the last target search.",
                }},
                { title = "Fixed", items = {
                    "WoW’s **action bar** stays usable after changing the addon options.",
                }},
            }},
        { version = "1.2.6", date = "Oct 12, 2026", sections = {
                { title = "Fixed", items = {
                    "The Master and RestedXP buttons keep working when the list of quest targets shrinks or becomes empty during a guide step.",
                }},
            }},
        { version = "1.2.5", date = "Oct 9, 2026", sections = {
                { title = "New", items = {
                    "Right-click a quest icon in Quest Targets or Questie to focus it. A separate hotkey searches only for targets for that quest.",
                    "Compact native options let you edit the Master button text directly.",
                }},
                { title = "Improved", items = {
                    "Questie’s target buttons appear automatically. RestedXP uses the remaining targets in the active guide step.",
                    "The quest window, scrolling, and dragging are more reliable. Finished objectives are removed from searches.",
                }},
            }},
        { version = "1.2.4", date = "Oct 4, 2026", sections = {
                { title = "Improved", items = {
                    "If RestedXP has no matching target, the search can fall back to open quests.",
                    "Repeated clicks keep a valid target selected while no matching alternative is visible.",
                }},
            }},
        { version = "1.2.3", date = "Oct 3, 2026", sections = {
                { title = "New", items = {
                    "RestedXP can look for explicitly named quest givers before you accept their quests.",
                    "Added support for Burning Crusade Classic and Mists of Pandaria Classic.",
                }},
                { title = "Improved", items = {
                    "Quest Targets appears under Quests in the AddOn list. Questie’s target buttons show the compass on Classic Era.",
                }},
            }},
        { version = "1.2.2", date = "Oct 3, 2026", sections = {
                { title = "New", items = {
                    "The optional RestedXP integration searches the current guide step. A Quest Targets button appears beside RestedXP.",
                }},
            }},
        { version = "1.2.1", date = "Oct 2, 2026", sections = {
                { title = "New", items = {
                    "An optional target button appears next to each quest in Questie’s tracker.",
                }},
                { title = "Improved", items = {
                    "Updated support for the Forever interface, adjusted Master button sizing, and added a native border to the minimap button.",
                    "In the transparent quest window, hovering shows the drag handle and the toggle. Settings and Feedback appear side by side.",
                }},
            }},
        { version = "1.2.0", date = "Sep 30, 2026", sections = {
                { title = "New", items = {
                    "**Retail 12.1** is supported. Quest Targets reads the live quest log and visible nameplates without QuestieDB.",
                }},
                { title = "Fixed", items = {
                    "If the quest log cannot be read, the window shows a message instead of an apparently empty list.",
                }},
            }},
        { version = "1.1.0", date = "Sep 28, 2026", sections = {
                { title = "New", items = {
                    "**Transparent mode** shows only the quest list. Use the eye icon to toggle the view. The icon fades after a moment.",
                }},
                { title = "Improved", items = {
                    "The close button and scrollbar fit the new layout.",
                }},
            }},
        { version = "1.0.22", date = "Sep 28, 2026", sections = {
                { title = "Improved", items = {
                    "Updated QuestieDB integration. The public addon download still used the appropriate separately installed provider.",
                }},
            }},
        { version = "1.0.16", date = "Sep 27, 2026", sections = {
                { title = "New", items = {
                    "The **Feedback button** opens a copyable link for bug reports and suggestions. No GitHub account is needed.",
                }},
            }},
        { version = "1.0.15", date = "Sep 27, 2026", sections = {
                { title = "Improved", items = {
                    "**Mouse wheel scrolling and a scrollbar** replace the page arrows. Resize the quest window with a slider in Settings.",
                    "Tooltips are simpler, hotkeys have their own section, and text is updated in all six languages.",
                }},
            }},
        { version = "1.0.13", date = "Sep 25, 2026", sections = {
                { title = "Improved", items = {
                    "If QuestieDB is missing, the message points to the right package for Classic Era or Forever. Select the link in the dialog to copy it.",
                }},
            }},
        { version = "1.0.12", date = "Sep 25, 2026", sections = {
                { title = "New", items = {
                    "Added **WoW Classic Era** 1.15.9 support alongside the Forever beta.",
                }},
                { title = "Fixed", items = {
                    "Classic quest reading, tracking, completion, and right-click access to the quest log work correctly. Classic spawn coordinates are preserved.",
                }},
            }},
        { version = "1.0.11", date = "Sep 25, 2026", sections = {
                { title = "New", items = {
                    "First documented Forever beta version. A button per quest and a **Master button** search for active quest mobs or NPCs ready for turn-in.",
                    "QuestieDB adds kill quest targets, shared kill targets, and enemies that drop required items. Readable nameplates can provide more matching targets.",
                    "The quest list shows progress, filters tracked quests, and opens the quest log with a right-click. /qt toggles the window.",
                    "Configure target marking, hotkeys, tooltips, and six languages in the WoW options.",
                    "The quest compass appears on the minimap and can serve as a movable Master button. The classic button supports custom text.",
                }},
            }},
    },
    esES = {
        { version = "1.9.24", date = "Vista previa", sections = {
                { title = "Privacidad", items = {
                    "Al cerrar **Copiar diagnóstico**, se borra el informe de la ventana. Las opciones de marcado explican qué puede ver tu grupo.",
                }},
            }},
        { version = "1.9.23", date = "30 de diciembre de 2026", sections = {
                { title = "Anuncio de Next! 2.0", items = {
                    "**Última actualización de la serie 1.x.** Hoy no tienes que cambiar nada. El anuncio aparece una vez por cuenta aunque desactives las notas automáticas.",
                    "Abre **/qt 2.0** y consulta tu lista personalizada de plugins opcionales. En la próxima actualización necesitarás **Next! y Next! Connect**.",
                }},
                { title = "Ajustes", items = {
                    "En el **modo mando**, usa los **deslizadores** para cambiar los ajustes. Así evitas abrir un menú que podía bloquear los controles.",
                }},
            }},
        { version = "1.9.22", date = "28 de diciembre de 2026", sections = {
                { title = "Búsqueda de objetivos", items = {
                    "Si la búsqueda no encuentra un objetivo de misión o de guía, el **botón principal**, su atajo de teclado y la **macro de Next!** vuelven a intentarlo cuando aparece su placa de nombre. La búsqueda continúa con los demás objetivos mientras te mueves.",
                }},
            }},
        { version = "1.9.21", date = "27 de diciembre de 2026", sections = {
                { title = "Búsqueda de objetivos", items = {
                    "Si Next! no encuentra un objetivo mientras te mueves, probará otros objetivos de misiones y guías en el siguiente intento. El **botón principal**, su atajo de teclado y la **macro de Next!** comparten el progreso incluso cuando **Mis objetivos** no aporta nombres.",
                }},
                { title = "WoW Forever", items = {
                    "Si falta **QuestieDB**, Next! muestra su propio aviso al iniciar sesión. En **modo mando**, el aviso se cierra en cuanto empiezas a moverte.",
                }},
            }},
        { version = "1.9.20", date = "24 de diciembre de 2026", sections = {
                { title = "Mis objetivos", items = {
                    "Si incluyes **Mis objetivos** en la búsqueda, puedes volver a seleccionar a los PNJ amistosos guardados con el **botón principal**, su atajo de teclado o la **macro de Next!**.",
                    "Si una pulsación no basta para revisar toda la lista, el **botón principal** da prioridad a los objetivos de misión sobre los guardados. Para buscar solo en tu lista, activa el botón **Mis objetivos** en **Botones y barra**.",
                    "Si no encuentras un objetivo mientras te mueves, la siguiente pulsación continúa la búsqueda con los nombres restantes de la lista.",
                }},
            }},
        { version = "1.9.19", date = "23 de diciembre de 2026", sections = {
                { title = "Seleccionar objetivo", items = {
                    "**Nuevo – Rutas en WoW Forever.** Con **Shortest Path Forever** y **QuestieDB** activos, usa **Mayús + clic izquierdo** fuera de combate sobre un objetivo de misión o un nombre de **Mis objetivos**. Verás la ruta al punto de aparición conocido más cercano, incluso en otro continente si solo se conoce uno. La descripción muestra ambas acciones.",
                    "**Nuevo – Dirección de apertura.** Puedes abrir el selector **debajo** de una barra horizontal. En las barras verticales, elige **izquierda** o **derecha**, o deja que Next! elija el lado con más espacio. La **flecha** aparece en el lado del botón donde se abre el selector y cambia de lado con él junto al borde de la pantalla. También funciona con **Bartender4**.",
                    "Ahora puedes guardar y seleccionar PNJ amistosos en **Mis objetivos** sin atacarlos.",
                    "Con el **selector de objetivos** cerrado, al moverte solo cambia el orden de los objetivos. Los cambios de punto de ruta ya no hacen que se vuelva a leer el registro de misiones si la misión enfocada sigue siendo la misma.",
                }},
                { title = "Questie", items = {
                    "Los **iconos de Next!** permanecen junto a sus misiones al mover el rastreador de Questie. Si arrastras el borde para reducirlo, los iconos desaparecen en cuanto dejan de caber.",
                }},
            }},
        { version = "1.9.18", date = "22 de diciembre de 2026", sections = {
                { title = "Questie", items = {
                    "Los **iconos de Next!** se ajustan al tamaño de los botones de Questie y se mueven con las misiones al desplazarte por la lista. Al reducir u ocultar el rastreador, los iconos que quedan fuera de la zona visible desaparecen al instante.",
                }},
                { title = "Comentarios", items = {
                    "**Copiar diagnóstico** selecciona el texto para el formulario de comentarios. Cópialo con **Ctrl+C** o **Cmd+C**. Para el soporte técnico, elige **Todo**.",
                }},
            }},
        { version = "1.9.17", date = "21 de diciembre de 2026", sections = {
                { title = "RareScanner", items = {
                    "En WoW Forever, la **búsqueda de zona** también usa los iconos de RareScanner del mapa del mundo para dar prioridad a los raros más cercanos.",
                    "Si quitas una marca, ese raro deja de aparecer al buscar solo los marcados. La búsqueda de zona recuerda sus ubicaciones conocidas hasta que cierres sesión o recargues la interfaz.",
                }},
                { title = "WoW-Pro", items = {
                    "Si Next! no puede leer el paso actual de tu guía, el **botón maestro** deja de mostrar WoW-Pro como activo hasta que pueda volver a leerlo.",
                }},
            }},
        { version = "1.9.16", date = "20 de diciembre de 2026", sections = {
                { title = "RareScanner", items = {
                    "La **búsqueda de raros** vuelve a funcionar con RareScanner 1.60.1.24 en WoW Forever. Next! usa las marcas y QuestieDB para ordenar los objetivos por distancia sin dibujar áreas de aparición al cambiar de zona. Se vuelve a aplicar tu preferencia guardada.",
                }},
                { title = "WoW-Pro", items = {
                    "**Nuevo – WoW Forever.** El botón principal, su atajo y la macro de Next! incluyen el objetivo actual de la guía de leveo si QuestieDB lo reconoce. Puedes desactivar **Seguir los objetivos de WoW-Pro** en Módulos.",
                }},
                { title = "OpenXP", items = {
                    "**Nuevo – WoW Forever.** El botón principal, su atajo y la macro de Next! incluyen los objetivos de OpenXP 2.1.3 o posterior. Al pausar la guía se retiran sus objetivos. Puedes desactivar **Seguir los objetivos de OpenXP** en Módulos.",
                }},
                { title = "Notas del parche", items = {
                    "**Nuevo** – Haz clic en la pregunta bajo la última versión para saber dónde leer las novedades de otros addons.",
                }},
            }},
        { version = "1.9.15", date = "19 de diciembre de 2026", sections = {
                { title = "RareScanner", items = {
                    "En WoW Forever, Next! desactiva y bloquea temporalmente **Activar búsqueda de raros** cuando RareScanner usa las zonas de aparición introducidas en la versión 1.60.1.24. Esto ayuda a evitar bloqueos al cambiar de zona. Se conserva tu preferencia.",
                }},
            }},
        { version = "1.9.14", date = "19 de diciembre de 2026", sections = {
                { title = "Rendimiento", items = {
                    "Next! recalcula menos objetivos al cambiar de zona o subzona. Si faltan puntos de aparición en QuestieDB, solo vuelve a consultar los PNJ afectados.",
                }},
            }},
        { version = "1.9.13", date = "16 de diciembre de 2026", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Actualiza **QuestieDB** por separado a la versión **1.1.15** para que Next! pueda mostrar los dos objetivos corregidos de la misión 92745.",
                }},
            }},
        { version = "1.9.12", date = "16 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "La **macro de Next!** de la barra de acción ya no usa **/run**. Puedes usarla sin aceptar la advertencia de Blizzard sobre scripts.",
                }},
            }},
        { version = "1.9.11", date = "15 de diciembre de 2026", sections = {
                { title = "Mando · WoW Forever", items = {
                    "Al usar la **macro de Next!** con el mando, vuelves a poder seleccionar al PNJ de misión que tienes delante aunque las placas de nombre estén ocultas.",
                }},
            }},
        { version = "1.9.10", date = "15 de diciembre de 2026", sections = {
                { title = "Mando · WoW Forever", items = {
                    "**Nuevo** – La **introducción de Next!** ya es compatible con mandos. Escribe **/qt intro** y Mrrml te enseñará a usar Next! con un botón o una macro y a abrir el selector de objetivos.",
                }},
                { title = "Macros", items = {
                    "Fuera de combate, la **macro de Next!**, el botón principal y su atajo de teclado buscan objetivos en el mismo orden. Si no encuentras ninguno, puedes continuar la búsqueda con cualquiera de los tres.",
                }},
            }},
        { version = "1.9.9", date = "14 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "Las macros de **Next!** siguen actualizando sus objetivos si WoW tarda en encontrar una macro por su nombre tras un cambio.",
                    "Al usar **/qt macro off** y luego **/qt macro**, la macro vuelve a funcionar aunque WoW tarde en confirmar el cambio y el objetivo siga siendo el mismo.",
                }},
                { title = "Selección de objetivos", items = {
                    "Si faltan nombres de zonas, la búsqueda local mantiene los posibles objetivos de misión de la zona. Next! vuelve a comprobarlos y excluye los que están en otras zonas.",
                }},
                { title = "Addon Gazette", items = {
                    "En **Addon Gazette 1.1.1** puedes filtrar las notas de parche de Next! por las nuevas categorías. Las entradas recién importadas muestran la fecha de publicación correcta en todos los idiomas.",
                }},
            }},
        { version = "1.9.8", date = "13 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "**Mis objetivos**, **ItemTree** y **Next! Rares** actualizan sus macros aunque WoW tarde en confirmar los cambios. Si la búsqueda falla, continúa aunque un nombre sea demasiado largo.",
                    "**Restablecer macros** muestra por separado en el chat las macros creadas y las pendientes de confirmación.",
                }},
                { title = "Selección de objetivos", items = {
                    "Si una misión tarda en cargar, conserva el **foco**, los nombres aprendidos y los últimos objetivos conocidos.",
                    "Al cambiar de zona, los objetivos de otras zonas siguen en la lista, pero se excluyen de la búsqueda local. Next! vuelve a consultar las ubicaciones que faltan.",
                    "**ItemTree** reconoce nombres duplicados aunque cambien las mayúsculas de las letras acentuadas o cirílicas.",
                }},
                { title = "Seguimiento de misiones", items = {
                    "Un error de integración del **seguimiento de misiones** ya no interrumpe la actualización de las macros.",
                    "Next! actualiza con menos frecuencia las listas ocultas y las placas de nombre al moverte o si el registro de misiones no cambia.",
                }},
                { title = "Notas del parche", items = {
                    "Arrastra la ventana de **Notas del parche** por la barra de título. Seguirá abierta al cerrar las opciones. Pulsa **X** para cerrarla.",
                }},
            }},
        { version = "1.9.7", date = "12 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "**Nuevo – Macro del selector de objetivos.** Usa **/qt picker** para abrir la lista fuera de combate. En combate, usa el atajo **Abrir selector de objetivos**.",
                    "Tras usar **/reload**, Next! actualiza la **macro de la barra de acción** aunque WoW tarde en cargar los datos de las macros. Si WoW tarda en mostrar el texto nuevo, la macro se sigue actualizando cuando cambian tus misiones.",
                }},
                { title = "Selección de objetivos", items = {
                    "En listas largas, **Mis objetivos** ya no desplaza a los objetivos de misión de la primera búsqueda del botón principal. Si se encuentra al PNJ de entrega, se mantiene seleccionado.",
                    "Al buscar objetivos personales y de misión a la vez, el botón principal continúa la búsqueda tras unos pasos si el orden sigue igual. Los nombres repetidos ya no alteran la prioridad de los objetivos de misión.",
                }},
                { title = "RareScanner", items = {
                    "La **búsqueda por zona** vuelve a consultar los puntos de aparición que faltan tras unos segundos. Si no se carga la lista de la zona, puedes seguir seleccionando a los raros marcados manualmente.",
                    "Puedes seleccionar al instante las **criaturas poco comunes marcadas** mientras Next! carga sus puntos de aparición en pequeños grupos.",
                }},
                { title = "Seguimiento de misiones", items = {
                    "Cuando puedas entregar la misión enfocada, **Apuntar a misión enfocada** seleccionará al PNJ de entrega si Next! puede identificarlo, incluso sin la integración con Queston Forever.",
                    "Si eliges solo teclas rápidas o la macro en **/qt intro**, se conservan los ajustes de los **botones del seguimiento de misiones**.",
                }},
                { title = "Controles y diagnóstico", items = {
                    "La **barra de objetivos** conserva su última posición si la sueltas mientras se carga la interfaz.",
                    "El **selector de objetivos** puede cerrarse tras el combate si Next! confirma que el mismo objetivo sigue siendo válido. También puedes salir del tutorial antes de abrir el selector.",
                    "Next! te avisa si un **botón del mando** queda inactivo tras asignarlo. Usa **/qt debug** para comprobar los atajos del selector y del botón principal.",
                    "Se ha retirado el comando experimental **/qt macro position** y ya no se escuchan pulsaciones para esta prueba.",
                    "El **diagnóstico** distingue los rastreadores desactivados de los botones ocultos en combate. Los informes locales caducan a los siete días o al cambiar la compilación de WoW.",
                    "**Nuevo – Addon Gazette 1.0.** El archivo muestra las notas del parche en el idioma que elegiste en Next! A partir de la versión 1.9.7 puedes filtrar los cambios por tipo.",
                }},
            }},
        { version = "1.9.6", date = "11 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "**Restablecer macros** muestra en el chat las macros recién creadas.",
                    "Next! aplaza las actualizaciones de sus macros mientras la **ventana de macros** está abierta para que puedas seguir editando tu borrador. Al modificar macros manualmente, Next! te recuerda que cierres primero el editor.",
                    "Si todas las **casillas de macros de personaje** están ocupadas, Next! reanuda la configuración cuando se libera una. Un aviso de WoW indica dónde crear las macros que faltan en las opciones de Next!. La macro **My Targets** se crea al guardar el primer objetivo.",
                    "Si falta espacio, al restablecer las macros verás cuántas casillas de macros de personaje más debes liberar.",
                }},
                { title = "Selector de objetivos", items = {
                    "La **flecha de la macro de Next!** en las barras de acción de Blizzard se oculta en combate y vuelve después a la casilla actual de la macro. El atajo del selector de objetivos sigue funcionando en combate.",
                }},
                { title = "Seguimiento de misiones", items = {
                    "Las **integraciones con rastreadores de misiones** que actives muestran sus brújulas también en el modo **Solo atajo**.",
                    "Las **brújulas del seguimiento de Questie** se ocultan durante el combate. Al terminar, vuelven a aparecer junto a las misiones visibles.",
                }},
                { title = "Inicio de sesión", items = {
                    "Next! lee el registro de misiones después de iniciar sesión. En la configuración inicial, el **botón principal** permanece oculto hasta que eliges cómo mostrarlo en el tutorial o cierras la invitación.",
                }},
                { title = "Barra de objetivos y ventana de misiones", items = {
                    "El **candado de la barra** comprueba la posición del cursor solo mientras mantienes pulsada Mayús. La **ventana de misiones** solo la comprueba cuando está visible y la transparencia está activada.",
                }},
            }},
        { version = "1.9.5", date = "11 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "Al iniciar sesión o cambiar de personaje, Next! espera a que WoW confirme la entrada al mundo y la carga de los ajustes de Blizzard antes de escribir sus **macros de personaje**.",
                }},
                { title = "Compatibilidad", items = {
                    "Next! es compatible con **QuestieDB 1.1.13**. Puedes seguir usando una versión anterior compatible.",
                }},
            }},
        { version = "1.9.4", date = "9 de diciembre de 2026", sections = {
                { title = "Idiomas", items = {
                    "**Novedad – Siete idiomas adicionales.** Next! ya está disponible en **portugués de Brasil, italiano, coreano, japonés, chino tradicional (Taiwán), ruso y español de Latinoamérica**. De forma predeterminada usa el idioma de WoW. Puedes cambiarlo en **Configuración → General → Idioma**.",
                }},
                { title = "Macro de la barra de acción", items = {
                    "La **flecha del selector de objetivos** también aparece en la macro **Next!** de las barras de acción de **Bartender4**.",
                }},
            }},
        { version = "1.9.3", date = "7 de diciembre de 2026", sections = {
                { title = "Macro de la barra de acción", items = {
                    "Las macros de **Next!** que ya hayas usado vuelven a estar disponibles en **/qt intro** sin restablecerlas. Conservan su ranura en la barra de acción.",
                }},
                { title = "Queston Forever", items = {
                    "**Nuevo: integración con Queston Forever.** Con Queston Forever 0.9.11 o posterior, ambos diseños muestran una brújula junto a las misiones compatibles. Clic izquierdo para seleccionar al enemigo o al PNJ de entrega y derecho para enfocar la misión. La brújula se oculta en combate.",
                }},
                { title = "Ajustes", items = {
                    "**Nuevo: ajustes compartidos entre personajes.** Next! comparte los ajustes entre los personajes de la misma cuenta y cliente de WoW. Tras actualizar, elige los ajustes de un personaje o vuelve más tarde con **/qt share**. **Mis objetivos**, las macros de personaje y los atajos conservan su asignación.",
                }},
                { title = "Mis objetivos", items = {
                    "**Nuevo: importación múltiple de objetivos.** En **Añadir por nombre a Mis objetivos → Añadir lista**, pega un nombre de criatura por línea. Los nombres nuevos se añaden al final en ese orden.",
                    "**Nuevo: sugerencias de nombres de criaturas.** Al escribir un nombre en **Mis objetivos**, verás hasta cinco nombres de QuestieDB que empiezan por ese texto, en orden alfabético. Haz clic en uno para completar el nombre.",
                    "**Nuevo: objetivos guardados en la descripción.** La descripción del botón **Mis objetivos** muestra las criaturas guardadas.",
                }},
                { title = "Comentarios", items = {
                    "**Nuevo: copiar diagnóstico.** Pulsa **Copiar diagnóstico** para copiar las versiones, los ajustes y el estado de selección de objetivos para un informe de error.",
                    "**Copiar diagnóstico** utiliza un formato compatible con WoW para conservar todos los campos al copiar.",
                }},
                { title = "Target Tracker", items = {
                    "**Todos los objetivos** muestra primero **Mis objetivos**, luego la zona actual y las demás zonas. Las instrucciones de importación múltiple quedan visibles.",
                }},
            }},
        { version = "1.9.2", date = "7 de diciembre de 2026", sections = {
                { title = "RareScanner", items = {
                    "**Buscar todos los raros de la zona** vuelve a llenar la lista del botón de raros con RareScanner Forever 1.60.1.18, incluso con el mapa del mundo cerrado.",
                }},
            }},
        { version = "1.9.1", date = "4 de diciembre de 2026", sections = {
                { title = "Selector de objetivos", items = {
                    "**Nuevo – Selector de objetivos.** Ábrelo junto al cursor con un atajo o pulsa las tres flechas doradas del botón principal o de la macro **Next!** en una barra de acción de Blizzard.",
                    "Haz clic en una misión de tu zona para seleccionar una criatura que cuente para ella. Despliega la misión para elegir una criatura concreta, busca por nombre o activa **Incluir otras zonas**.",
                    "La lista se actualiza fuera de combate. Se cierra al encontrar un objetivo válido y sigue abierta si no hay coincidencias o si otro jugador ya ha reclamado la criatura. En combate puedes elegir objetivos de la página preparada. La búsqueda, la edición, los cambios de página y el cierre automático se reanudan al salir del combate.",
                    "En **Botones y barra → Seleccionar objetivo** puedes desactivar por separado cada flecha y el cierre al hacer clic fuera. Las tres opciones están activadas por defecto.",
                    "**Corregido.** En WoW Forever vuelve a verse la exclamación del registro de misiones. La flecha de la macro también aparece si WoW carga una versión anterior de la macro Next! al iniciar sesión.",
                }},
                { title = "Mis objetivos", items = {
                    "**Nuevo – Lista personal de objetivos.** Guarda criaturas por nombre, con el signo + dorado o con un atajo para guardar tu objetivo actual. La × roja elimina una entrada. **Buscar en todos los módulos** incluye la lista por defecto.",
                    "**Nuevo – Botón y macro de objetivos.** Selecciona criaturas guardadas con el botón opcional o la macro de personaje **My Targets**. En **Marcadores → Mis objetivos** se usa por defecto tu marcador de banda preferido.",
                }},
                { title = "Target Tracker clásico", items = {
                    "**Nuevo – Filtro de proximidad.** Pulsa el icono de rastreo para ver solo objetivos de misión cercanos. El progreso de cada misión aparece a la derecha. Contraer o expandir todo también incluye **Mis objetivos**.",
                }},
                { title = "Introducción de Next!", items = {
                    "**Nuevo – Misiones de práctica del selector.** Escribe **/qt intro** para practicar la selección de objetivos con Mrrml y probar un marcador de banda o, en los clientes compatibles, una señal. Solo la opción **Botón maestro** muestra los botones predeterminados de tus módulos activos.",
                }},
                { title = "Barra de objetivos", items = {
                    "**Nuevo – Tres estilos de separador.** Elige **Rosa de los vientos** (predeterminado), **Pasador de latón** o **Cadena de bronce**. El diseño original se llama **Vanilla**.",
                    "**Valores predeterminados actualizados.** La separación entre botones es de **10 px** y el fondo y el borde de bronce están activados. Los separadores siguen visibles por defecto. Se conservan tus ajustes guardados.",
                }},
                { title = "DaylightUI", items = {
                    "**Nuevo – integración con DaylightUI.** En WoW Forever, DaylightUI 2.6.1 o posterior muestra una brújula de Next! junto a las misiones compatibles. Clic izquierdo para seleccionar una criatura y clic derecho para enfocar la misión. La opción está en **Botones y barra**.",
                }},
                { title = "WoW Forever", items = {
                    "**Corregido.** **Señal** vuelve a usar la señal nativa de objetivo en el cliente coreano de WoW Forever.",
                }},
            }},
        { version = "1.9.0", date = "3 de diciembre de 2026", sections = {
                { title = "Macros de la barra de acción", items = {
                    "**Novedad en todos los clientes de WoW compatibles.** Next! crea la macro principal **Next!** por personaje y añade **ItemTree Mobs** y **Next! Rares** cuando las integraciones de ItemTree, RareScanner o SilverDragon están activadas. Arrástralas desde **/macro** a la barra de acción.",
                    "Restaura las macros de Next! en **Botones y barra → Pantalla → Restablecer macros**.",
                }},
                { title = "Introducción de Next!", items = {
                    "Mrrml te enseña a arrastrar la nueva macro a la barra de acción. Abre la **introducción de Next!** con **/qt intro**.",
                }},
                { title = "Adventure Guide Forever", items = {
                    "**Nuevo: compatibilidad con Adventure Guide Forever.** Activa **Buscar en todos los módulos** para incluir los objetivos del paso actual. Los PNJ que dan o reciben misiones requieren QuestieDB para Forever.",
                }},
                { title = "Target Tracker", items = {
                    "Busca misiones por nombre de criatura o muestra y oculta **Target Tracker** con un atajo. Next! también sigue la misión enfocada en el rastreador de WoW.",
                }},
                { title = "Opciones y pantalla", items = {
                    "**Pantalla** y **Módulos** tienen apartados propios. Al restablecer los valores predeterminados, las opciones abiertas de Next! se actualizan de inmediato.",
                }},
                { title = "EllesmereUI", items = {
                    "**Rastreador de EllesmereUI:** Al plegar misiones o zonas en el Custom Quest Tracker, los botones de objetivo de Next desaparecen al instante en lugar de tras un breve retraso.",
                }},
                { title = "Retail", items = {
                    "Compatibilidad con Retail actualizada para WoW 12.1.7.",
                }},
            }},
        { version = "1.8.7", date = "30 de noviembre de 2026", sections = {
                { title = "Guidelime", items = {
                    "**Nuevo: compatibilidad con Guidelime en WoW Forever.** El botón principal y su atajo también buscan los PNJ y enemigos activos de Guidelime. Activa los botones de objetivo en Guidelime. La integración está en **Botones y barra**.",
                }},
                { title = "RareScanner", items = {
                    "**RareScanner en Retail y Classic.** El botón morado ahora está disponible automáticamente al cargar RareScanner en Retail, Classic Era, Burning Crusade Classic y Mists of Pandaria Classic. Busca objetivos raros marcados o conocidos en la zona.",
                }},
                { title = "OneMoreQuest", items = {
                    "**Nuevo: integración con OneMoreQuest.** En WoW Forever, Next! añade una brújula junto a las misiones compatibles de OneMoreQuest 0.17.0 o posterior. Haz clic izquierdo para seleccionar un objetivo o derecho para enfocar la misión. Desactívala en **Botones y barra**. Los botones se ocultan en combate.",
                }},
            }},
        { version = "1.8.6", date = "30 de noviembre de 2026", sections = {
                { title = "Lista de misiones", items = {
                    "**Agrupar por zona** muestra primero tu zona actual. Usa **−** para contraer todas las zonas visibles y **+** para expandirlas. En **Alto contraste**, ajusta la opacidad del fondo del texto de las misiones y de las zonas.",
                    "En Forever, el buscador y la barra de desplazamiento son nativos. En modo transparente, la búsqueda, el filtro y el control de zonas siguen visibles dos segundos al alejar el cursor, igual que el icono del ojo. Los objetivos usan la brújula del botón principal.",
                    "La lista de misiones se llama **Next!**. Los ajustes están junto al icono del ojo y **Comentarios** está en las opciones.",
                    "La **lista de misiones** cuenta por separado los enemigos de la zona actual y los conocidos de otras zonas. Pasa el cursor sobre la misión para ver los nombres de los enemigos de fuera. Si no se conoce ninguno, aparece un aviso rojo.",
                }},
                { title = "Primeros pasos", items = {
                    "**Intro de Next!** te pregunta si quieres un recorrido breve al iniciar por primera vez o al escribir **/qt intro**. Elige **Sí, enséñame** para conocer a Mrrml.",
                    "Después de la misión de práctica de Mrrml, prueba un **marcador de banda** o, en clientes compatibles, una **señal** sobre ti. Tu elección se aplica al botón principal y a la lista de misiones.",
                    "Mrrml retira el marcador de práctica al final de la introducción.",
                }},
                { title = "Opciones", items = {
                    "Las opciones nuevas o modificadas de WoW Forever llevan un aviso luminoso **NEW**. También aparece junto a **Next** en la lista de addons hasta que veas los cambios.",
                }},
            }},
        { version = "1.8.5", date = "28 de noviembre de 2026", sections = {
                { title = "Primeros pasos", items = {
                    "**Intro de Next:** Mrrml ayuda a los nuevos jugadores a empezar con Next. Abre **Next > General > Introducción > Iniciar** en las opciones de addons o escribe **/qt intro**.",
                }},
            }},
        { version = "1.8.4", date = "27 de noviembre de 2026", sections = {
                { title = "SilverDragon", items = {
                    "**¡Nuevo: compatibilidad con SilverDragon!** El botón morado y su atajo seleccionan el raro que enfoques en el mapa de SilverDragon. **Buscar todos los raros de la zona** está activada por defecto y busca los raros conocidos de tu zona. RareScanner tiene prioridad si ambos addons están disponibles. El botón aparece automáticamente cuando hay un complemento compatible disponible.",
                }},
                { title = "Notas del parche", items = {
                    "Un enano y un múrloc te dan la bienvenida con bocadillos en la ventana de notas del parche.",
                    "**Mostrar las nuevas notas del parche al iniciar** está desactivado por defecto. Puedes activarlo al pie de la ventana de notas.",
                }},
                { title = "Ajustes predeterminados", items = {
                    "**Activación automática de módulos:** Cuando se carga un addon compatible, Next activa su integración y muestra sus botones de objetivo. Los módulos que desactives seguirán desactivados.",
                    "La ventana de misiones empieza desactivada. La búsqueda en módulos, los separadores, las descripciones y el silencio al quitar un objetivo empiezan activados. El espacio es de 0 px. El botón de raros usa avisos en clientes compatibles.",
                    "El botón de valores predeterminados de Next en Forever solo restablece las opciones de Next.",
                }},
            }},
        { version = "1.8.3", date = "26 nov 2026", sections = {
                { title = "FlareUI", items = {
                    "**¡Nuevo: compatibilidad con FlareUI!** Activa **Integración con FlareUI** en **Botones y barra** para mostrar un botón de Next junto a las misiones compatibles en el rastreador de FlareUI. Haz clic izquierdo para seleccionar un objetivo y derecho para enfocar la misión. Requiere FlareUI 7.0.17 o posterior en Forever. Los botones se ocultan en combate.",
                }},
                { title = "Lista de misiones", items = {
                    "**Botones de misión:** Otro clic mantiene seleccionado un objetivo vivo de esa misión. Se aplica a la lista de Next y a los botones de Questie, EllesmereUI y FlareUI.",
                }},
                { title = "ItemTree", items = {
                    "La descripción del **botón de ItemTree** muestra todos los enemigos importados actualmente.",
                }},
                { title = "Barra de objetivos", items = {
                    "Los títulos de la **barra de objetivos** empiezan por **Next**. El botón maestro explica qué busca y cómo mover la barra.",
                }},
            }},
        { version = "1.8.2", date = "25 nov 2026", sections = {
                { title = "Follow The Arrow", items = {
                    "**Novedad: integración con Follow The Arrow.** En **Botones y barra**, activa **Seguir objetivos de Follow The Arrow**. El botón principal usa los objetivos del paso actual de la macro **FTA Target**, incluso sin QuestieDB. Activa la macro en Follow The Arrow. La versión Retail actual de Follow The Arrow no la incluye.",
                    paragraph = "¡Gracias a **EscapeKeyEscapee** por sugerir la integración con Follow The Arrow!",
                }},
                { title = "Polestar", items = {
                    "El **botón principal** intenta seleccionar primero el objetivo actual de Polestar si falta QuestieDB y RestedXP no aporta objetivos.",
                    "Si Polestar es tu único addon de guías, al iniciar sesión ya no aparece el aviso de que falta QuestieDB.",
                    "El **botón principal** incluye ahora a las criaturas que Polestar indica para recoger o usar objetos de misión.",
                    "Si usas Polestar sin QuestieDB, la ventana de misiones indica cómo activar la búsqueda de Polestar en Next.",
                }},
                { title = "RareScanner", items = {
                    "El **botón de RareScanner** ahora respeta la opción **Mostrar descripciones de botones**.",
                    "Si solo hay un raro en la lista, el botón morado deselecciona los objetivos muertos con cualquier ajuste de marcado.",
                    "La **búsqueda por zona** carga los puntos de aparición en pequeños grupos. Los nombres están disponibles de inmediato.",
                }},
                { title = "Rendimiento", items = {
                    "Los cambios en las placas de nombre ya no recargan todo el registro de misiones. La barra de objetivos y los botones del rastreador hacen menos trabajo cuando los objetivos y los ajustes no cambian.",
                }},
            }},
        { version = "1.8.1", date = "24 nov 2026", sections = {
                { title = "Nombre del addon", items = {
                    "**Next** es el nombre del addon a partir de la versión 1.8.1. Al actualizar, se conservan tus ajustes y atajos de teclado.",
                }},
            }},
        { version = "1.8.0", date = "24 nov 2026", sections = {
                { title = "Grandes mejoras", items = {
                    "**Búsqueda combinada** — El botón principal busca en el registro de misiones y en las fuentes activadas de RestedXP, Polestar, ItemTree y RareScanner. Cada clic fuera de combate prioriza los objetivos con coordenadas conocidas más cercanas, incluidos los PNJ de entrega. El botón azul solo busca objetivos de RestedXP.",
                    "**Buscar en todos los módulos** aparece debajo de **Mostrar botón principal** y está activada de forma predeterminada. Desactívala para que el botón principal solo busque objetivos del registro de misiones.",
                    "**Botón de RareScanner** — Actualiza el orden por distancia aunque haya un raro seleccionado y comprueba las placas cercanas legibles antes de la siguiente página de la macro. Incluso sin moverte, cada clic puede volver a buscar al raro más cercano si queda espacio para otro nombre en la macro.",
                }},
                { title = "Marcas de objetivo", items = {
                    "**Marcado por botón:** En **Marcadores**, elige **Marca de banda** o **Sin marca** para cada botón de selección de objetivos. En WoW Forever y Retail también puedes elegir **Aviso**. Las opciones de WoW controlan si ves los avisos en el chat.",
                    paragraph = "¡Gracias a **Caedis** por sugerir los pings para los objetivos!",
                }},
                { title = "Opciones", items = {
                    "Las opciones nativas se agrupan en **Quest Targets** y **Botones y barra**. Abre **Notas del parche** o **Comentarios** en **General**. Las opciones indentadas se habilitan cuando su función está disponible y activada.",
                    "Activa **Mostrar fondo de la barra** en **Aspecto y posición** para añadir un fondo oscuro de WoW detrás de la barra. El borde de bronce es un poco más grueso.",
                }},
                { title = "Problemas conocidos", items = {
                    "**Problema conocido en el cliente alemán de WoW Forever** — Algunos PNJ tienen nombres distintos según su género. QuestieDB proporciona una variante por PNJ. Si falta la forma del juego, el botón principal puede omitir al PNJ al buscar por nombre, como ocurre con «Diebin der Wüstenläufer».",
                }},
            }},
        { version = "1.7.5", date = "22 nov. 2026", sections = {
                { title = "Polestar", items = {
                    "**Objetivos de Polestar:** En WoW Forever, con Polestar instalado, activa **Botones → Barra de objetivos → Seguir objetivos de Polestar**, desactivado por defecto. El botón maestro busca objetivos abiertos con nombre del paso mostrado; si no hay ninguno, busca objetivos de misión. Los cambios se aplican después del combate. Si RestedXP también está activado y disponible, tiene prioridad.",
                    "Para los objetivos de recolección, el botón maestro también busca fuentes PNJ alternativas. Si ya tienes seleccionado un PNJ amistoso válido, vuelve a hacer clic para conservarlo como objetivo.",
                    paragraph = "¡Gracias a **postblink** por la integración con Polestar!",
                }},
            }},
        { version = "1.7.4", date = "21 nov. 2026", sections = {
                { title = "Lista de misiones", items = {
                    "La **lista de misiones** agrupa las misiones por las zonas del registro en orden alfabético. Fuera de combate, haz clic en una zona para plegarla o desplegarla. La selección se guarda por personaje.",
                }},
                { title = "Barra de objetivos", items = {
                    "**Bloquear la posición de la barra** evita que se mueva por accidente al arrastrar con el botón derecho. Activa la opción en **Botones → Barra de objetivos** o mantén pulsada **Mayús** sobre la barra fuera de combate y haz clic en el candado de arriba a la izquierda.",
                    paragraph = "¡Gracias a **virtual_pip** por la sugerencia en CurseForge!",
                }},
                { title = "Ventana de notas del parche", items = {
                    "Marca **No mostrar las próximas notas** abajo a la derecha para omitir la apertura automática tras las actualizaciones. Abre **Opciones → AddOns → Quest Targets → Notas del parche** para leerlas o volver a activar su apertura automática.",
                }},
                { title = "Comentarios", items = {
                    "Las **instrucciones de escaneo** aparecen encima del código QR y las de copia justo encima del campo de la URL.",
                }},
            }},
        { version = "1.7.3", date = "20.11.2026", sections = {
                { title = "Opciones", items = {
                    "Corregido un error en los **ajustes sociales** de Blizzard.",
                }},
            }},
        { version = "1.7.2", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**Primero los raros más cercanos:** El botón morado ordena los raros marcados y los de la zona por distancia a su punto de aparición conocido más cercano en RareScanner.",
                }},
                { title = "Barra de objetivos", items = {
                    "**Posición actual con cada clic:** Fuera de combate, los botones de objetivos solo leen tu posición para las búsquedas por distancia al hacer clic o pulsar su atajo. Si te has movido, la búsqueda empieza al principio de la lista actualizada. Si te quedas en el sitio, los siguientes clics comprueban más nombres.",
                }},
            }},
        { version = "1.7.1", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**Conservar el objetivo:** Un raro vivo de la lista sigue seleccionado si vuelves a pulsar el botón morado o su tecla rápida.",
                }},
                { title = "Barra de objetivos", items = {
                    "**Búsquedas independientes:** El botón principal rojo busca objetivos de misión y, si RestedXP está activado en Quest Targets, también los del paso actual de la guía. Los botones azul de RestedXP, amarillo de ItemTree y morado de RareScanner buscan en sus propias listas.",
                }},
            }},
        { version = "1.7.0", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**WoW Forever:** La búsqueda requiere el addon RareScanner. Funciona fuera de combate y dentro del alcance de selección de WoW.",
                    "**Mapa del mundo:** Haz clic izquierdo en un PNJ raro para marcarlo. Pulsa el **Botón de RareScanner** morado en la barra de objetivos para buscar todos los raros marcados. El cuadro de información muestra la lista.",
                    "**Macro de RareScanner:** Según la longitud de los nombres, suelen caber **2–4 enemigos raros por clic** en la macro. Si hay más en la lista, pulsa de nuevo para buscar los siguientes.",
                    "**Mostrar botón de RareScanner:** Puedes ocultar la brújula en **Botones → Barra de objetivos**. Se muestra por defecto y aparece en gris cuando no hay objetivos que buscar. Sigue visible en combate, con la búsqueda desactivada.",
                    "**Apuntar a raros de RareScanner:** En **Teclas rápidas**, puedes asignar dos teclas al botón morado. Cada pulsación busca igual que un clic izquierdo.",
                    "**Buscar todos los raros de la zona:** Activa esta opción en **Botones → Barra de objetivos** para buscar todos los PNJ raros que RareScanner lista en tu zona actual, incluidos los que no están marcados. La lista se actualiza al cambiar de zona e incluye los raros de la mazmorra actual si RareScanner tiene datos de ella. Desactivada por defecto.",
                    "**Minimapa:** Haz clic izquierdo en el icono de RareScanner de un raro para buscarlo. Un **pulso de radar** confirma el clic. Si el minimapa gestiona el primer clic, vuelve a pulsar para intentar seleccionar al raro.",
                }},
                { title = "Barra de objetivos", items = {
                    "**Barra de objetivos:** En **Botones → Barra de objetivos**, elige la **Disposición de botones** horizontal o vertical y ajusta la **Separación de botones** entre 0 y 32 px. Activa **Mostrar borde de bronce** para rodear toda la barra con un único borde de bronce con esquinas biseladas inspirado en los marcos de unidad de FlareUI. Por defecto, la barra es horizontal, con 4 px de separación y el borde desactivado.",
                    "**Mostrar separadores:** Activa o desactiva las líneas de oro a plata con estrellas independientemente del borde de bronce. Giran cuando la barra es vertical.",
                    "**Brújula de misiones moderna:** Se han eliminado el botón clásico de texto y sus opciones de anchura, altura y texto. Al actualizar, el botón clásico se convierte en una brújula en la posición guardada. Ajusta su tamaño en **Botones → Barra de objetivos → Tamaño del botón**.",
                }},
                { title = "Ventana de notas del parche", items = {
                    "**Notas del parche:** El historial se abre una vez por cuenta al iniciar sesión por primera vez con una nueva versión y permanece abierto hasta que lo cierres. Puedes abrirlo desde **Opciones → AddOns → Quest Targets → Notas del parche**. Usa el idioma elegido para el addon.",
                }},
            }},
        { version = "1.6.1", date = "15.11.2026", sections = {
                { title = "Novedades", items = {
                    "**EllesmereUI:** En Forever, Quest Targets añade botones al Custom Quest Tracker. Haz clic izquierdo para buscar un objetivo o clic derecho para enfocar la misión.",
                    "**Comentarios:** La ventana muestra un código QR para abrir el formulario.",
                }},
                { title = "Mejoras", items = {
                    "Asigna botones del ratón, la rueda o combinaciones de teclas como atajos de selección desde cualquier parte de la ventana del juego.",
                    "Questie y EllesmereUI tienen controles de separación independientes en **Botones**.",
                    "Puedes silenciar el sonido al deseleccionar un objetivo.",
                }},
            }},
        { version = "1.6.0", date = "10.11.2026", sections = {
                { title = "Novedades", items = {
                    "**Integración con ItemTree:** Instala y activa ItemTree por separado. Abre la vista **Sources** de un ingrediente, despliega **Show more** si hace falta y pulsa **Import mobs**. Quest Targets importa los enemigos que sueltan ese ingrediente.",
                    "**Selección de objetivos de ItemTree:** Activa la brújula amarilla en **Botones → Mostrar botón de ItemTree** o asigna una tecla a **Target ItemTree mobs** en los atajos. Si no encuentras un objetivo, pulsa de nuevo para comprobar más nombres.",
                    "**Macro de la barra de acción:** Si es posible, la importación crea la macro de personaje **ItemTree Mobs**. Arrástrala desde la ventana de macros a la barra de acción. El botón y su atajo funcionan aunque no quede espacio para macros.",
                    "La **barra de objetivos** incluye el botón principal rojo, el botón azul de RestedXP y el amarillo de ItemTree.",
                }},
                { title = "Mejoras", items = {
                    "Mueve y cambia el tamaño de los tres botones juntos y elige cuáles se muestran.",
                    "La búsqueda de ItemTree prioriza objetivos de tu zona y toma en cuenta los puntos de aparición conocidos.",
                }},
            }},
        { version = "1.5.1", date = "03.11.2026", sections = {
                { title = "Novedades", items = {
                    "Arrastra la **esquina inferior derecha** para cambiar el tamaño de la ventana de misiones. Se guardan el tamaño y la posición.",
                    "Puedes ocultar los botones de objetivos de Questie o ajustar su separación.",
                }},
                { title = "Mejoras", items = {
                    "El **botón del minimapa** funciona mejor con addons que agrupan estos botones.",
                    "Las opciones muestran la versión instalada. La brújula es el botón principal por defecto en configuraciones nuevas.",
                }},
            }},
        { version = "1.5.0", date = "03.11.2026", sections = {
                { title = "Mejoras", items = {
                    "Una sola descarga sirve para Classic Era, Burning Crusade Classic, Mists of Pandaria Classic, Forever y Retail.",
                    "Quest Targets selecciona los datos de misión para tu cliente. Instala QuestieDB por separado si tu cliente lo necesita.",
                }},
            }},
        { version = "1.4.2", date = "03.11.2026", sections = {
                { title = "Mejoras", items = {
                    "**QuestieDB** se descarga y actualiza por separado. Retail no lo requiere.",
                }},
            }},
        { version = "1.4.1", date = "02.11.2026", sections = {
                { title = "Mejoras", items = {
                    "El botón principal y el de enfoque tienen ambos espacios en las asignaciones de teclas de WoW. Quest Targets pide confirmación antes de reemplazar una tecla ya asignada.",
                    "Quest Targets aparece en las opciones de AddOns al iniciar sesión. Los controles del estilo de botón que no está en uso aparecen en gris.",
                }},
                { title = "Correcciones", items = {
                    "Los cambios y las asignaciones eliminadas en WoW se conservan al recargar la interfaz.",
                    "El clic derecho abre el registro de misiones solo fuera de combate. Las asociaciones de mapas y objetivos son más fiables.",
                }},
            }},
        { version = "1.4.0", date = "30.10.2026", sections = {
                { title = "Novedades", items = {
                    "El botón principal y el de enfoque tienen dos asignaciones cada uno para teclado y mandos compatibles.",
                }},
                { title = "Mejoras", items = {
                    "Puedes cambiar o borrar una asignación sin perder la otra. Pulsa Escape para cancelar la asignación.",
                }},
            }},
        { version = "1.3.0", date = "29.10.2026", sections = {
                { title = "Mejoras", items = {
                    "La versión 1.3.0 reúne el ajuste de posición del botón principal y QuestieDB 1.0.9 introducidos en 1.2.9.",
                }},
            }},
        { version = "1.2.9", date = "28.10.2026", sections = {
                { title = "Novedades", items = {
                    "**Mover el botón principal** añade un asa en las opciones. Confirma para guardar, pulsa Escape para cancelar o restablece la posición para ver dónde queda por defecto.",
                }},
                { title = "Mejoras", items = {
                    "Los paquetes de Classic y Forever incluían QuestieDB 1.0.9 para cada cliente.",
                }},
            }},
        { version = "1.2.8", date = "16.10.2026", sections = {
                { title = "Correcciones", items = {
                    "QuestieDB 1.0.6 incluido en los paquetes restauró la compatibilidad con Questie 12.1.0.",
                }},
            }},
        { version = "1.2.7", date = "15.10.2026", sections = {
                { title = "Novedades", items = {
                    "Usa **/qt debug** para ver información de la última búsqueda.",
                }},
                { title = "Correcciones", items = {
                    "La **barra de acción** de WoW sigue funcionando tras cambiar las opciones del addon.",
                }},
            }},
        { version = "1.2.6", date = "12.10.2026", sections = {
                { title = "Correcciones", items = {
                    "Los botones principal y de RestedXP siguen funcionando si la lista de objetivos se reduce o queda vacía durante un paso de la guía.",
                }},
            }},
        { version = "1.2.5", date = "09.10.2026", sections = {
                { title = "Novedades", items = {
                    "Haz clic derecho en un icono de misión en Quest Targets o Questie para enfocarla. Un atajo propio busca solo objetivos de esa misión.",
                    "Las opciones nativas y compactas permiten editar directamente el texto del botón principal.",
                }},
                { title = "Mejoras", items = {
                    "Los botones de Questie aparecen automáticamente. RestedXP usa los objetivos pendientes del paso actual.",
                    "La ventana de misiones, el desplazamiento y el arrastre son más fiables. Los objetivos completados se retiran de la búsqueda.",
                }},
            }},
        { version = "1.2.4", date = "04.10.2026", sections = {
                { title = "Mejoras", items = {
                    "Si RestedXP no tiene un objetivo válido, la búsqueda puede volver a las misiones pendientes.",
                    "Los clics repetidos mantienen el objetivo válido mientras no aparezca una alternativa compatible.",
                }},
            }},
        { version = "1.2.3", date = "03.10.2026", sections = {
                { title = "Novedades", items = {
                    "RestedXP puede buscar a los PNJ mencionados por nombre antes de que aceptes sus misiones.",
                    "Se añade compatibilidad con Burning Crusade Classic y Mists of Pandaria Classic.",
                }},
                { title = "Mejoras", items = {
                    "Quest Targets aparece en la categoría Misiones de la lista de AddOns. En Classic Era, los botones de Questie muestran la brújula.",
                }},
            }},
        { version = "1.2.2", date = "03.10.2026", sections = {
                { title = "Novedades", items = {
                    "La integración opcional de RestedXP busca objetivos del paso actual. Aparece un botón de Quest Targets junto a RestedXP.",
                }},
            }},
        { version = "1.2.1", date = "02.10.2026", sections = {
                { title = "Novedades", items = {
                    "Hay un botón de objetivo opcional junto a cada misión del rastreador de Questie.",
                }},
                { title = "Mejoras", items = {
                    "Se actualiza la compatibilidad con la interfaz de Forever, el tamaño del botón principal y el marco nativo del botón del minimapa.",
                    "Al pasar el ratón por la ventana transparente aparecen el asa y el interruptor. Las opciones y los comentarios quedan uno junto al otro.",
                }},
            }},
        { version = "1.2.0", date = "30.09.2026", sections = {
                { title = "Novedades", items = {
                    "Compatible con **Retail 12.1**. Quest Targets lee el registro de misiones y las placas de nombre visibles sin QuestieDB.",
                }},
                { title = "Correcciones", items = {
                    "Si no se puede leer el registro, la ventana muestra un aviso en lugar de una lista aparentemente vacía.",
                }},
            }},
        { version = "1.1.0", date = "28.09.2026", sections = {
                { title = "Novedades", items = {
                    "El **modo transparente** deja visible solo la lista de misiones. Usa el ojo para cambiar de vista. El icono se oculta al cabo de un momento.",
                }},
                { title = "Mejoras", items = {
                    "El botón de cierre y la barra de desplazamiento se adaptan al nuevo diseño.",
                }},
            }},
        { version = "1.0.22", date = "28.09.2026", sections = {
                { title = "Mejoras", items = {
                    "Se actualizó la integración con QuestieDB. La descarga pública del addon seguía usando el proveedor adecuado instalado por separado.",
                }},
            }},
        { version = "1.0.16", date = "27.09.2026", sections = {
                { title = "Novedades", items = {
                    "El **botón de comentarios** abre un enlace copiable para enviar errores o sugerencias. No necesitas una cuenta de GitHub.",
                }},
            }},
        { version = "1.0.15", date = "27.09.2026", sections = {
                { title = "Mejoras", items = {
                    "La **rueda del ratón y la barra de desplazamiento** sustituyen las flechas de página. Un control deslizante ajusta el tamaño de la ventana.",
                    "Se simplificaron los cuadros de información, los atajos tienen su propia sección y se actualizaron los textos de los seis idiomas.",
                }},
            }},
        { version = "1.0.13", date = "25.09.2026", sections = {
                { title = "Mejoras", items = {
                    "Si falta QuestieDB, el aviso indica el paquete adecuado para Classic Era o Forever. Selecciona el enlace en la ventana para copiarlo.",
                }},
            }},
        { version = "1.0.12", date = "25.09.2026", sections = {
                { title = "Novedades", items = {
                    "Compatible con **WoW Classic Era** 1.15.9, además de la beta de Forever.",
                }},
                { title = "Correcciones", items = {
                    "La lectura, el seguimiento y el estado de las misiones de Classic funcionan correctamente, al igual que el clic derecho para abrir el registro. Se conservan las coordenadas de aparición de Classic.",
                }},
            }},
        { version = "1.0.11", date = "25.09.2026", sections = {
                { title = "Novedades", items = {
                    "Primera versión documentada para la beta de Forever. Un botón por misión y un **botón principal** buscan enemigos para misiones activas o PNJ listos para recibir una entrega.",
                    "QuestieDB aporta enemigos para misiones de eliminación, objetivos compartidos y enemigos que sueltan objetos requeridos. Las placas de nombre legibles pueden aportar más objetivos.",
                    "La lista muestra el progreso, filtra las misiones seguidas y abre el registro con clic derecho. /qt abre o cierra la ventana.",
                    "Configura marcas, atajos, cuadros de información y seis idiomas desde las opciones de WoW.",
                    "La brújula aparece en el minimapa y puede actuar como botón principal móvil. El estilo clásico admite texto personalizado.",
                }},
            }},
    },
    frFR = {
        { version = "1.9.24", date = "Aperçu", sections = {
                { title = "Confidentialité", items = {
                    "Fermer **Copier le diagnostic** efface le rapport de la fenêtre. Les options de marquage indiquent ce que voit votre groupe.",
                }},
            }},
        { version = "1.9.23", date = "30 décembre 2026", sections = {
                { title = "Annonce de Next! 2.0", items = {
                    "**Dernière mise à jour de la série 1.x.** Rien à changer aujourd’hui. L’annonce apparaît une fois par compte même si les notes automatiques sont désactivées.",
                    "Ouvrez **/qt 2.0** pour consulter votre liste personnalisée de plugins facultatifs. La prochaine mise à jour nécessitera **Next! et Next! Connect**.",
                }},
                { title = "Options", items = {
                    "En **mode manette**, utilisez les **curseurs** pour modifier vos réglages. Vous évitez ainsi d’ouvrir un menu qui pouvait bloquer les commandes.",
                }},
            }},
        { version = "1.9.22", date = "28 décembre 2026", sections = {
                { title = "Recherche de cibles", items = {
                    "Si la recherche échoue, le **bouton principal**, son raccourci et la **macro Next!** réessaient de cibler la créature ou le PNJ de votre quête ou de votre guide dès que sa barre de nom apparaît. La recherche se poursuit parmi les autres cibles pendant vos déplacements.",
                }},
            }},
        { version = "1.9.21", date = "27 décembre 2026", sections = {
                { title = "Recherche de cibles", items = {
                    "Si Next! ne trouve pas de cible pendant que vous vous déplacez, la tentative suivante essaie d’autres cibles de quêtes et de guides. Le **bouton principal**, son raccourci et la **macro Next!** partagent la progression de la recherche même si **Mes cibles** n’ajoute aucun nom.",
                }},
                { title = "WoW Forever", items = {
                    "Si **QuestieDB** est absent, Next! affiche son propre message à la connexion. En **mode manette**, le message disparaît dès que tu te déplaces.",
                }},
            }},
        { version = "1.9.20", date = "24 décembre 2026", sections = {
                { title = "Mes cibles", items = {
                    "Si vous incluez **Mes cibles** dans la recherche, vous pouvez à nouveau cibler les PNJ amicaux enregistrés avec le **bouton principal**, son raccourci ou la **macro Next!**.",
                    "Si un clic ne suffit pas pour parcourir toute la liste, le **bouton principal** donne la priorité aux cibles de quête sur les cibles enregistrées. Pour limiter la recherche à votre liste, activez le bouton **Mes cibles** dans **Boutons et barre**.",
                    "Si la recherche échoue en cours de déplacement, la prochaine pression poursuit la recherche parmi les noms restants, même dans une longue liste.",
                }},
            }},
        { version = "1.9.19", date = "23 décembre 2026", sections = {
                { title = "Sélection de cibles", items = {
                    "**Nouveau – Itinéraires dans WoW Forever.** Avec **Shortest Path Forever** et **QuestieDB** activés, faites **Maj + clic gauche** hors combat sur une cible de quête ou un nom dans **Mes cibles**. Vous obtiendrez un itinéraire vers le point d’apparition connu le plus proche, même sur un autre continent s’il n’y en a qu’un. L’infobulle indique les deux actions.",
                    "**Nouveau – Sens d’ouverture.** Ouvrez le sélecteur **sous** une barre horizontale. Pour une barre verticale, choisissez la **gauche** ou la **droite**, ou laissez Next! choisir le côté le plus dégagé. La **flèche** se place du côté où le sélecteur s’ouvre et le suit s’il change de côté au bord de l’écran. Cela fonctionne aussi avec **Bartender4**.",
                    "Vous pouvez désormais enregistrer et cibler des PNJ amicaux dans **Mes cibles** sans les attaquer.",
                    "Lorsque le **sélecteur de cibles** est fermé, vos déplacements mettent uniquement à jour l’ordre des cibles. Les changements de point de passage ne déclenchent plus de lecture du journal de quêtes si la quête suivie reste la même.",
                }},
                { title = "Questie", items = {
                    "Les **icônes de Next!** restent à côté de leurs quêtes quand vous déplacez le suivi de Questie. Si vous faites glisser le bord pour réduire la fenêtre, les icônes disparaissent dès qu’elles ne tiennent plus dans le cadre.",
                }},
            }},
        { version = "1.9.18", date = "22 décembre 2026", sections = {
                { title = "Questie", items = {
                    "Les **icônes de Next!** s’adaptent à la taille des boutons de Questie et suivent les quêtes pendant le défilement. Quand vous réduisez ou masquez le suivi des quêtes, les icônes hors de la zone visible disparaissent aussitôt.",
                }},
                { title = "Avis", items = {
                    "**Copier le diagnostic** sélectionne le texte pour le formulaire. Copiez-le avec **Ctrl+C** ou **Cmd+C**. Pour l’assistance, choisissez **Rapport complet**.",
                }},
            }},
        { version = "1.9.17", date = "21 décembre 2026", sections = {
                { title = "RareScanner", items = {
                    "Sur WoW Forever, la **recherche par zone** utilise aussi les icônes de RareScanner sur la carte du monde pour cibler en priorité les rares proches de vous.",
                    "Si vous retirez un marqueur, le rare disparaît aussitôt de la recherche limitée aux rares marqués. La recherche par zone garde ses emplacements en mémoire jusqu’à votre déconnexion ou au rechargement de l’interface.",
                }},
                { title = "WoW-Pro", items = {
                    "Si Next! ne peut pas lire l’étape actuelle de votre guide, le **bouton principal** cesse temporairement d’afficher WoW-Pro parmi les modules actifs.",
                }},
            }},
        { version = "1.9.16", date = "20 décembre 2026", sections = {
                { title = "RareScanner", items = {
                    "Le **ciblage des rares** fonctionne à nouveau avec RareScanner 1.60.1.24 dans WoW Forever. Next! utilise les repères et QuestieDB pour trier les cibles par distance sans tracer les zones d’apparition lors des changements de zone. Votre réglage enregistré s’applique à nouveau.",
                }},
                { title = "WoW-Pro", items = {
                    "**Nouveau – WoW Forever.** Le bouton principal, son raccourci et la macro Next! incluent la cible du guide de progression en cours si QuestieDB la reconnaît. Vous pouvez désactiver **Suivre les cibles de WoW-Pro** dans Modules.",
                }},
                { title = "OpenXP", items = {
                    "**Nouveau – WoW Forever.** Le bouton principal, son raccourci et la macro Next! incluent les cibles d’OpenXP à partir de la version 2.1.3. Mettre le guide en pause retire ses cibles. Vous pouvez désactiver **Suivre les cibles d’OpenXP** dans Modules.",
                }},
                { title = "Notes de mise à jour", items = {
                    "**Nouveau** – Cliquez sur la question sous la dernière version pour savoir où lire les nouveautés d’autres addons.",
                }},
            }},
        { version = "1.9.15", date = "19 décembre 2026", sections = {
                { title = "RareScanner", items = {
                    "Dans WoW Forever, Next! désactive et verrouille temporairement **Activer le ciblage des rares** lorsque RareScanner utilise les zones d’apparition introduites en version 1.60.1.24. Cela permet de limiter les blocages lors des changements de zone. Votre réglage reste enregistré.",
                }},
            }},
        { version = "1.9.14", date = "19 décembre 2026", sections = {
                { title = "Performances", items = {
                    "Next! recalcule moins de cibles lors des changements de zone ou de sous-zone. Si des points d’apparition manquent dans QuestieDB, seuls les PNJ concernés sont vérifiés à nouveau.",
                }},
            }},
        { version = "1.9.13", date = "16 décembre 2026", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Mettez **QuestieDB** à jour séparément vers la version **1.1.15** pour que Next! puisse afficher les deux objectifs corrigés de la quête 92745.",
                }},
            }},
        { version = "1.9.12", date = "16 décembre 2026", sections = {
                { title = "Macros", items = {
                    "La **macro Next!** de votre barre d’action n’utilise plus **/run**. Vous pouvez l’utiliser sans valider l’avertissement de Blizzard sur les scripts.",
                }},
            }},
        { version = "1.9.11", date = "15 décembre 2026", sections = {
                { title = "Manette · WoW Forever", items = {
                    "Avec la **macro Next!** à la manette, vous pouvez de nouveau cibler un PNJ de quête que vous regardez, même si les barres de nom sont masquées.",
                }},
            }},
        { version = "1.9.10", date = "15 décembre 2026", sections = {
                { title = "Manette · WoW Forever", items = {
                    "**Nouveau** – Tu peux désormais suivre **l’introduction de Next!** à la manette. Tape **/qt intro** et Mrrml te montrera comment utiliser Next! avec un bouton ou une macro et ouvrir la sélection de cibles.",
                }},
                { title = "Macros", items = {
                    "Hors combat, la **macro Next!**, le bouton principal et son raccourci clavier recherchent les cibles dans le même ordre. Si la recherche échoue, vous pouvez la reprendre là où elle s’est arrêtée avec l’une des trois commandes.",
                }},
            }},
        { version = "1.9.9", date = "14 décembre 2026", sections = {
                { title = "Macros", items = {
                    "Les macros de **Next!** continuent de mettre à jour leurs cibles même si WoW ne retrouve pas tout de suite une macro par son nom après une modification.",
                    "Après **/qt macro off** puis **/qt macro**, la macro fonctionne à nouveau même si WoW confirme la modification en retard et que la cible reste la même.",
                }},
                { title = "Ciblage", items = {
                    "Si des noms de zones manquent, la recherche locale conserve les cibles de quête susceptibles de se trouver à proximité. Next! vérifie à nouveau les zones et exclut les cibles situées ailleurs.",
                }},
                { title = "Addon Gazette", items = {
                    "Dans **Addon Gazette 1.1.1**, vous pouvez filtrer les notes de mise à jour de Next! par nouvelle catégorie. Les entrées nouvellement importées affichent la bonne date de publication dans toutes les langues.",
                }},
            }},
        { version = "1.9.8", date = "13 décembre 2026", sections = {
                { title = "Macros", items = {
                    "**Mes cibles**, **ItemTree** et **Next! Rares** mettent leurs macros à jour même si WoW tarde à confirmer les modifications. Après un échec, la recherche passe les noms trop longs.",
                    "**Réinitialiser les macros** distingue dans la discussion les macros créées de celles en attente de confirmation.",
                }},
                { title = "Ciblage", items = {
                    "Si une quête tarde à charger, son **focus**, les noms appris et les dernières cibles connues sont conservés.",
                    "Après un changement de zone, les cibles éloignées restent dans la liste et sont exclues de la recherche locale. Next! redemande les emplacements manquants.",
                    "**ItemTree** reconnaît les doublons malgré les différences de casse des lettres accentuées ou cyrilliques.",
                }},
                { title = "Suivi des quêtes", items = {
                    "Une erreur d’intégration du **suivi de quêtes** n’interrompt plus la mise à jour des macros.",
                    "Next! actualise moins souvent les listes masquées et les barres de nom quand tu te déplaces ou si le journal de quêtes reste inchangé.",
                }},
                { title = "Notes de mise à jour", items = {
                    "Déplacez la fenêtre des **Notes de mise à jour** en faisant glisser sa barre de titre. Elle reste ouverte quand vous fermez les options. Cliquez sur **X** pour la fermer.",
                }},
            }},
        { version = "1.9.7", date = "12 décembre 2026", sections = {
                { title = "Macros", items = {
                    "**Nouveau – Macro de sélection de cibles.** Utilisez **/qt picker** pour ouvrir la liste hors combat. En combat, utilisez le raccourci de sélection de cibles.",
                    "Après **/reload**, Next! met à jour la **macro de la barre d’action** même si WoW tarde à charger les données des macros. Si WoW tarde à afficher le nouveau texte, la macro continue de suivre les changements de tes quêtes.",
                }},
                { title = "Ciblage", items = {
                    "Avec une longue liste, les entrées de **Mes cibles** ne prennent plus la place des objectifs de quête lors de la première recherche du bouton principal. Le PNJ de remise de quête trouvé reste ciblé.",
                    "Quand la recherche inclut tes cibles personnelles et tes objectifs de quête, le bouton principal reprend la recherche après quelques pas si l’ordre reste le même. Les doublons ne modifient plus la priorité des objectifs de quête.",
                }},
                { title = "RareScanner", items = {
                    "La **recherche par zone** réessaie de récupérer les points d’apparition manquants après quelques secondes. Si la liste de la zone ne se charge pas, vous pouvez toujours cibler les rares marqués manuellement.",
                    "Tu peux cibler immédiatement les **rares marqués** pendant que Next! charge leurs points d’apparition par petits groupes.",
                }},
                { title = "Suivi des quêtes", items = {
                    "Une fois la quête prête à être rendue, **Cibler la quête ciblée** sélectionne le PNJ à qui la rendre si Next! peut l’identifier, même sans l’intégration de Queston Forever.",
                    "Choisir les raccourcis seuls ou la macro dans **/qt intro** conserve vos réglages des **boutons de suivi des quêtes**.",
                }},
                { title = "Commandes et diagnostic", items = {
                    "La **barre de ciblage** conserve sa dernière position si vous la relâchez pendant le chargement de l’interface.",
                    "Le **sélecteur de cibles** peut se fermer après le combat si Next! confirme que la même cible reste valide. Vous pouvez aussi quitter le tutoriel avant l’ouverture du sélecteur.",
                    "Next! vous avertit si un **bouton de manette** reste inactif après son attribution. Utilisez **/qt debug** pour vérifier les raccourcis du sélecteur et du bouton principal.",
                    "La commande expérimentale **/qt macro position** a été retirée. Next! ne surveille plus les frappes pour ce test.",
                    "Le **diagnostic** distingue les suivis désactivés des boutons masqués en combat. Les rapports locaux expirent après sept jours ou lors d’un changement de build de WoW.",
                    "**Nouveau – Addon Gazette 1.0.** Les archives affichent les notes de mise à jour dans la langue choisie pour Next! À partir de la version 1.9.7, vous pouvez filtrer les changements par type.",
                }},
            }},
        { version = "1.9.6", date = "11 décembre 2026", sections = {
                { title = "Macros", items = {
                    "**Réinitialiser les macros** indique dans le chat quelles macros ont été créées.",
                    "Next! reporte la mise à jour de ses macros tant que la **fenêtre des macros** est ouverte. Vous pouvez ainsi continuer à modifier votre brouillon. Lors d’une modification manuelle, Next! vous rappelle de fermer d’abord l’éditeur de macros.",
                    "Si tous les **emplacements de macros de personnage** sont occupés, Next! reprend la configuration dès qu’une place se libère. Une fenêtre de WoW indique où créer les macros manquantes dans les options de Next!. La macro **My Targets** est créée quand vous enregistrez votre première cible.",
                    "Si la place manque, la réinitialisation indique combien d’emplacements de macros de personnage il reste à libérer.",
                }},
                { title = "Sélecteur de cibles", items = {
                    "La **flèche de la macro Next!** sur les barres d’action de Blizzard se masque en combat et réapparaît ensuite à l’emplacement actuel de la macro. Le raccourci du sélecteur de cibles reste disponible en combat.",
                }},
                { title = "Suivi des quêtes", items = {
                    "Les **intégrations de suivi des quêtes** que tu actives affichent leurs boussoles même en mode **Raccourci seul**.",
                    "Les **boussoles du suivi Questie** se masquent en combat. Elles réapparaissent ensuite à côté des quêtes actuellement visibles.",
                }},
                { title = "Connexion", items = {
                    "Next! lit le journal de quêtes après la connexion. Lors de la première configuration, le **bouton principal** reste masqué jusqu’au choix du mode d’affichage dans le tutoriel ou à la fermeture de l’invitation.",
                }},
                { title = "Barre de cibles et fenêtre des quêtes", items = {
                    "Le **cadenas de la barre** vérifie la position du pointeur uniquement lorsque la touche Maj est enfoncée. La **fenêtre des quêtes** la vérifie uniquement quand elle est visible et que la transparence est activée.",
                }},
            }},
        { version = "1.9.5", date = "11 décembre 2026", sections = {
                { title = "Macros", items = {
                    "À la connexion ou après un changement de personnage, Next! attend que WoW signale l’entrée dans le monde et le chargement des paramètres Blizzard avant d’écrire ses **macros de personnage**.",
                }},
                { title = "Compatibilité", items = {
                    "Next! prend en charge **QuestieDB 1.1.13**. Vous pouvez continuer à utiliser une version antérieure compatible.",
                }},
            }},
        { version = "1.9.4", date = "9 décembre 2026", sections = {
                { title = "Langues", items = {
                    "**Nouveau – Sept langues supplémentaires.** Next! est désormais disponible en **portugais brésilien, italien, coréen, japonais, chinois traditionnel (Taïwan), russe et espagnol d’Amérique latine**. Par défaut, Next! utilise la langue de WoW. Tu peux la modifier dans **Paramètres → Général → Langue**.",
                }},
                { title = "Macro de barre d’action", items = {
                    "La **flèche de sélection de cibles** apparaît aussi sur la macro **Next!** des barres d’action de **Bartender4**.",
                }},
            }},
        { version = "1.9.3", date = "7 décembre 2026", sections = {
                { title = "Macro de barre d’action", items = {
                    "Une macro **Next!** déjà utilisée est de nouveau disponible dans **/qt intro** sans réinitialisation. Elle conserve son emplacement dans la barre d’action.",
                }},
                { title = "Queston Forever", items = {
                    "**Nouveau : intégration de Queston Forever.** Avec Queston Forever 0.9.11 ou plus récent, une boussole apparaît près des quêtes compatibles dans les deux dispositions. Clic gauche pour cibler la créature ou le PNJ de remise, clic droit pour suivre la quête. La boussole se masque en combat.",
                }},
                { title = "Réglages", items = {
                    "**Nouveau : réglages partagés entre personnages.** Next! partage les réglages entre les personnages du même compte et du même client WoW. Après la mise à jour, choisis les réglages d’un personnage ou reviens plus tard avec **/qt share**. **Mes cibles**, les macros de personnage et les raccourcis conservent leurs affectations.",
                }},
                { title = "Mes cibles", items = {
                    "**Nouveau : import groupé de cibles.** Dans **Ajouter une cible par nom à Mes cibles → Ajouter une liste**, collez un nom de créature par ligne. Les nouveaux noms sont ajoutés à la fin dans cet ordre.",
                    "**Nouveau : suggestions de noms de créatures.** Quand vous saisissez un nom dans **Mes cibles**, jusqu’à cinq noms de QuestieDB commençant par ce texte apparaissent par ordre alphabétique. Cliquez sur une suggestion pour compléter le nom.",
                    "**Nouveau : cibles enregistrées dans l’infobulle.** L’infobulle du bouton **Mes cibles** affiche les créatures enregistrées.",
                }},
                { title = "Avis", items = {
                    "**Nouveau : copier le diagnostic.** Choisissez **Copier le diagnostic** pour copier les versions, les réglages et l’état du ciblage pour un rapport de bug.",
                    "**Copier le diagnostic** utilise un format compatible avec WoW pour conserver tous les champs lors de la copie.",
                }},
                { title = "Target Tracker", items = {
                    "**Toutes les cibles** affiche **Mes cibles**, puis la zone actuelle et les autres zones. Les instructions d’import groupé restent visibles.",
                }},
            }},
        { version = "1.9.2", date = "7 décembre 2026", sections = {
                { title = "RareScanner", items = {
                    "**Rechercher les rares de la zone** remplit de nouveau la liste du bouton des rares avec RareScanner Forever 1.60.1.18, même lorsque la carte du monde est fermée.",
                }},
            }},
        { version = "1.9.1", date = "4 décembre 2026", sections = {
                { title = "Sélection de cibles", items = {
                    "**Nouveau – Sélection de cibles.** Ouvrez-la à l’emplacement du curseur avec un raccourci, ou cliquez sur les trois chevrons dorés du bouton principal ou de la macro **Next!** sur une barre d’action Blizzard.",
                    "Cliquez sur une quête de votre zone pour cibler une créature correspondante. Dépliez la quête pour choisir une créature précise, cherchez par nom ou activez **Inclure les autres zones**.",
                    "La liste se met à jour hors combat. Elle se ferme si la cible est valide et reste ouverte si la recherche échoue ou si un autre joueur a déjà engagé la créature. En combat, vous pouvez cibler les créatures de la page préparée. La recherche, les modifications, les changements de page et la fermeture automatique reprennent après le combat.",
                    "Dans **Boutons et barre → Sélection de cibles**, vous pouvez désactiver séparément chaque flèche et la fermeture par clic extérieur. Ces trois options sont activées par défaut.",
                    "**Corrigé.** Le point d’exclamation du journal des quêtes s’affiche à nouveau sur WoW Forever. La flèche apparaît aussi si WoW charge une ancienne version de la macro Next! à la connexion.",
                }},
                { title = "Mes cibles", items = {
                    "**Nouveau – Liste de cibles personnelle.** Enregistrez une créature par son nom, avec le + doré ou avec le raccourci qui enregistre votre cible actuelle. La croix rouge × retire une entrée. **Rechercher dans tous les modules** inclut cette liste par défaut.",
                    "**Nouveau – Bouton et macro de ciblage.** Ciblez les créatures enregistrées avec le bouton facultatif ou la macro de personnage **My Targets**. **Marquage → Mes cibles** utilise par défaut votre marqueur de raid préféré.",
                }},
                { title = "Target Tracker classique", items = {
                    "**Nouveau – Filtre de proximité.** Cliquez sur l’icône de pistage pour n’afficher que les cibles de quête proches. La progression de chaque quête apparaît à droite. Tout replier ou déplier s’applique aussi à **Mes cibles**.",
                }},
                { title = "Introduction de Next!", items = {
                    "**Nouveau – Quêtes d’entraînement à la sélection de cibles.** Avec **/qt intro**, Mrrml vous fait essayer la sélection de cibles, puis un marqueur de raid ou, sur les clients compatibles, un ping. Seul le parcours **Bouton principal** affiche les boutons par défaut de vos modules actifs.",
                }},
                { title = "Barre de ciblage", items = {
                    "**Nouveau – Trois styles de séparateur.** Choisissez **Rose des vents** (par défaut), **Tige en laiton** ou **Chaîne de bronze**. Le style d’origine s’appelle **Vanilla**.",
                    "**Réglages par défaut modifiés.** L’espacement des boutons passe à **10 px**. Le fond et la bordure de bronze sont activés. Les séparateurs restent visibles par défaut. Vos réglages enregistrés sont conservés.",
                }},
                { title = "DaylightUI", items = {
                    "**Nouveau – intégration DaylightUI.** Sur WoW Forever, DaylightUI 2.6.1 ou ultérieur affiche une boussole Next! à côté des quêtes compatibles. Clic gauche pour cibler une créature, clic droit pour mettre la quête en suivi prioritaire. L’option se trouve dans **Boutons et barre**.",
                }},
                { title = "WoW Forever", items = {
                    "**Corrigé.** Le **signal** utilise de nouveau le signal de cible natif sur le client coréen de WoW Forever.",
                }},
            }},
        { version = "1.9.0", date = "3 décembre 2026", sections = {
                { title = "Macros de barre d’action", items = {
                    "**Nouveau sur tous les clients WoW pris en charge.** Next! crée la macro principale **Next!** par personnage et ajoute **ItemTree Mobs** et **Next! Rares** pour les intégrations actives d’ItemTree, de RareScanner ou de SilverDragon. Glisse les macros de **/macro** vers ta barre d’action.",
                    "Rétablis les macros de Next! dans **Boutons et barre → Affichage → Réinitialiser les macros**.",
                }},
                { title = "Introduction de Next!", items = {
                    "Mrrml te montre comment glisser la nouvelle macro dans ta barre d’action. Ouvre l’**introduction de Next!** avec **/qt intro**.",
                }},
                { title = "Adventure Guide Forever", items = {
                    "**Nouveau : prise en charge d’Adventure Guide Forever.** Active **Rechercher dans tous les modules** pour inclure les cibles de l’étape actuelle. Les PNJ de début et de fin de quête nécessitent QuestieDB pour Forever.",
                }},
                { title = "Target Tracker", items = {
                    "Recherche les quêtes par nom de créature ou affiche et masque **Target Tracker** avec un raccourci. Next! suit aussi la quête mise en suivi prioritaire dans WoW.",
                }},
                { title = "Options et affichage", items = {
                    "**Affichage** et **Modules** ont leurs propres sections. La restauration des réglages par défaut actualise aussitôt la page d’options ouverte.",
                }},
                { title = "EllesmereUI", items = {
                    "**Suivi d’EllesmereUI :** Quand tu replies des quêtes ou des zones dans le Custom Quest Tracker, les boutons de ciblage de Next disparaissent immédiatement au lieu d’après un court délai.",
                }},
                { title = "Retail", items = {
                    "Compatibilité Retail mise à jour pour WoW 12.1.7.",
                }},
            }},
        { version = "1.8.7", date = "30 novembre 2026", sections = {
                { title = "Guidelime", items = {
                    "**Nouveau : intégration Guidelime sur WoW Forever.** Le bouton principal et son raccourci recherchent aussi les PNJ et les créatures des étapes actives de Guidelime. Activez les boutons de ciblage dans Guidelime. L’intégration est disponible dans **Boutons et barre**.",
                }},
                { title = "RareScanner", items = {
                    "**RareScanner sur Retail et Classic.** Le bouton violet devient automatiquement disponible quand RareScanner se charge sur Retail, Classic Era, Burning Crusade Classic et Mists of Pandaria Classic. Il recherche les créatures rares marquées ou connues dans la zone.",
                }},
                { title = "OneMoreQuest", items = {
                    "**Nouveau : intégration OneMoreQuest.** Sur WoW Forever, Next! ajoute une boussole aux quêtes compatibles dans OneMoreQuest 0.17.0 ou ultérieur. Clique gauche pour cibler ou droit pour mettre la quête en surbrillance. Désactive l’intégration dans **Boutons et barre**. Les boutons sont masqués en combat.",
                }},
            }},
        { version = "1.8.6", date = "30 novembre 2026", sections = {
                { title = "Suivi des quêtes", items = {
                    "**Grouper par zone** place la zone actuelle en premier. **−** replie les zones visibles et **+** les déplie. Sous **Contraste élevé**, règle l’opacité du fond des quêtes et des titres de zone.",
                    "Sur Forever, la recherche et la barre de défilement sont natives. En mode transparent, la recherche, le filtre et le bouton des zones restent visibles deux secondes après le survol, comme l’icône en forme d’œil. Les cibles utilisent la boussole du bouton principal.",
                    "La liste des quêtes s’appelle **Next!**. Les réglages se trouvent à côté de l’œil et les **Avis** dans les options.",
                    "La **liste des quêtes** compte séparément les monstres de la zone actuelle et les monstres connus ailleurs. Survole la quête pour voir les noms des monstres hors zone. Un avertissement rouge apparaît si aucun monstre n’est connu.",
                }},
                { title = "Prise en main", items = {
                    "**L’introduction à Next!** propose une courte visite au premier lancement et via **/qt intro**. Choisis **Oui, montre-moi** pour rencontrer Mrrml.",
                    "Après la quête d’entraînement de Mrrml, essaie sur toi une **icône de raid** ou, sur les clients compatibles, un **ping**. Ton choix s’applique au bouton principal et à la liste des quêtes.",
                    "Mrrml retire la marque d’entraînement à la fin de l’introduction.",
                }},
                { title = "Options", items = {
                    "Dans WoW Forever, les réglages nouveaux ou modifiés portent un badge lumineux **NEW**. Le badge apparaît également à côté de **Next** dans la liste des addons jusqu’à ce que tu voies les changements.",
                }},
            }},
        { version = "1.8.5", date = "28 novembre 2026", sections = {
                { title = "Prise en main", items = {
                    "**Introduction à Next**. Mrrml aide les nouveaux joueurs à prendre Next en main. Dans les options d’addons, ouvre **Next > Général > Introduction > Démarrer** ou saisis **/qt intro**.",
                }},
            }},
        { version = "1.8.4", date = "27 novembre 2026", sections = {
                { title = "SilverDragon", items = {
                    "**Nouveau : prise en charge de SilverDragon !** Le bouton violet et son raccourci ciblent le rare focalisé sur la carte de SilverDragon. L’option **Rechercher les rares de la zone** est activée par défaut et recherche les rares connus de la zone actuelle. RareScanner est prioritaire si les deux addons sont disponibles. Le bouton apparaît automatiquement dès qu’un de ces addons est disponible.",
                }},
                { title = "Notes de mise à jour", items = {
                    "Un nain et un murloc t’accueillent avec des bulles dans la fenêtre des notes de mise à jour.",
                    "**Afficher les nouvelles notes au démarrage** est désactivé par défaut. Activez cette option en bas de la fenêtre des notes.",
                }},
                { title = "Réglages par défaut", items = {
                    "**Activation automatique des modules**. Quand un addon compatible se charge, Next active son intégration et affiche ses boutons de ciblage. Les modules que tu désactives restent désactivés.",
                    "La fenêtre des quêtes est désactivée par défaut. La recherche dans les modules, les séparateurs, les infobulles et la coupure du son de perte de cible sont activés. L’espacement est de 0 px. Le bouton des rares émet un signal sur les clients compatibles.",
                    "Sur Forever, le bouton des valeurs par défaut de Next réinitialise uniquement les options de Next.",
                }},
            }},
        { version = "1.8.3", date = "26 nov. 2026", sections = {
                { title = "FlareUI", items = {
                    "**Nouveau : prise en charge de FlareUI !** Activez **Intégration FlareUI** dans **Boutons et barre** pour afficher un bouton Next à côté des quêtes prises en charge dans le suivi de FlareUI. Le clic gauche cible et le clic droit met la quête en surbrillance. Nécessite FlareUI 7.0.17 ou ultérieur sur Forever. Les boutons sont masqués en combat.",
                }},
                { title = "Liste des quêtes", items = {
                    "**Boutons de quête :** Un nouveau clic conserve la cible vivante de la quête. Cela s’applique à la liste de Next et aux boutons de Questie, EllesmereUI et FlareUI.",
                }},
                { title = "ItemTree", items = {
                    "L’infobulle du **bouton ItemTree** affiche tous les ennemis actuellement importés.",
                }},
                { title = "Barre de ciblage", items = {
                    "Les titres des infobulles de la **barre de ciblage** commencent par **Next**. Le bouton principal indique quelles cibles il cherche et comment déplacer la barre.",
                }},
            }},
        { version = "1.8.2", date = "25 nov. 2026", sections = {
                { title = "Follow The Arrow", items = {
                    "**Nouveau : intégration de Follow The Arrow !** Dans **Boutons et barre**, activez **Suivre les cibles de Follow The Arrow**. Le bouton principal utilise les cibles de l’étape actuelle via **FTA Target**, même sans QuestieDB. Activez la macro dans Follow The Arrow. La version Retail actuelle de Follow The Arrow ne la fournit pas.",
                    paragraph = "Merci à **EscapeKeyEscapee** d’avoir suggéré la prise en charge de Follow The Arrow !",
                }},
                { title = "Polestar", items = {
                    "Le **bouton principal** essaie d’abord la cible actuelle de Polestar lorsque QuestieDB est absent et que RestedXP ne fournit aucune cible.",
                    "Si Polestar est votre seul addon de guide, l’alerte signalant l’absence de QuestieDB ne s’affiche plus à la connexion.",
                    "Le **bouton principal** inclut désormais les créatures indiquées par Polestar pour collecter des objets ou utiliser un objet de quête.",
                    "Avec Polestar sans QuestieDB, la fenêtre de quête indique comment activer le ciblage Polestar dans Next.",
                }},
                { title = "RareScanner", items = {
                    "Le **bouton RareScanner** respecte désormais l’option **Afficher les infobulles des boutons**.",
                    "Avec un seul rare dans la liste, le bouton violet écarte les cibles mortes quel que soit le réglage de marquage.",
                    "La **recherche par zone** charge les points d’apparition par petits lots. Les noms des cibles sont disponibles immédiatement.",
                }},
                { title = "Performances", items = {
                    "Les changements de barres d’info ne rechargent plus tout le journal. La barre de ciblage et les boutons de suivi font moins de calculs quand les cibles et les réglages restent identiques.",
                }},
            }},
        { version = "1.8.1", date = "24 nov. 2026", sections = {
                { title = "Nom de l’addon", items = {
                    "**Next** est le nom de l’addon à partir de la version 1.8.1. Vos réglages et raccourcis sont conservés lors de la mise à jour.",
                }},
            }},
        { version = "1.8.0", date = "24 nov. 2026", sections = {
                { title = "Améliorations majeures", items = {
                    "**Recherche combinée** — Le bouton principal recherche dans le journal de quêtes et les sources activées RestedXP, Polestar, ItemTree et RareScanner. Chaque clic hors combat donne la priorité aux cibles proches aux coordonnées connues, y compris les PNJ de remise de quête. Le bouton bleu recherche uniquement les objectifs de RestedXP.",
                    "**Rechercher dans tous les modules** est activé par défaut sous **Afficher le bouton principal**. Désactivez cette option pour limiter le bouton principal aux cibles du journal de quêtes.",
                    "**Bouton RareScanner** — Actualise l’ordre par distance même lorsqu’un rare est ciblé et vérifie les plaques de nom proches et lisibles avant de poursuivre la recherche par macro. Même immobile, chaque clic peut rechercher de nouveau le rare le plus proche si la macro peut aussi contenir un autre nom.",
                }},
                { title = "Marqueurs de cible", items = {
                    "**Marquage par bouton :** Sous **Marquage**, choisissez **Marqueur de raid** ou **Aucun marquage** pour chaque bouton de ciblage. Dans WoW Forever et Retail, **Signal** est aussi disponible. Les options de WoW déterminent si les signaux apparaissent dans votre discussion.",
                    paragraph = "Merci à **Caedis** pour l’idée des pings sur les cibles !",
                }},
                { title = "Options", items = {
                    "Les options natives sont regroupées sous **Quest Targets** et **Boutons et barre**. Ouvrez les **Notes de mise à jour** ou les **Avis** sous **Général**. Les options en retrait sont accessibles lorsque la fonction associée est disponible et activée.",
                    "Activez **Afficher le fond de la barre** sous **Apparence et position** pour afficher un fond sombre de WoW derrière la barre. Le cadre en bronze est légèrement plus épais.",
                }},
                { title = "Problèmes connus", items = {
                    "**Problème connu sur le client allemand de WoW Forever** — Certains PNJ portent un nom différent selon leur genre. QuestieDB fournit une seule forme par PNJ. Si la forme affichée en jeu manque, le bouton principal peut ignorer le PNJ lors d'une recherche par nom, comme pour « Diebin der Wüstenläufer ».",
                }},
            }},
        { version = "1.7.5", date = "22 nov. 2026", sections = {
                { title = "Polestar", items = {
                    "**Cibles Polestar :** Sur WoW Forever, avec Polestar installé, activez **Boutons → Barre de ciblage → Suivre les cibles Polestar**, désactivé par défaut. Le bouton principal recherche les objectifs ouverts nommés de l’étape affichée ; à défaut, elle recherche les objectifs de quête. Les changements s’appliquent après le combat. Si RestedXP est aussi activé et disponible, il est prioritaire.",
                    "Pour les objectifs de collecte, le bouton principal recherche aussi les PNJ qui constituent des sources alternatives. Un nouveau clic conserve le PNJ amical valide déjà ciblé.",
                    paragraph = "Merci à **postblink** pour l’intégration de Polestar !",
                }},
            }},
        { version = "1.7.4", date = "21 nov. 2026", sections = {
                { title = "Liste des quêtes", items = {
                    "La **liste des quêtes** classe les quêtes par zone du journal, dans l’ordre alphabétique. Hors combat, cliquez sur une zone pour la replier ou la déplier. Vos choix sont enregistrés par personnage.",
                }},
                { title = "Barre de ciblage", items = {
                    "**Verrouiller la position de la barre** évite de la déplacer par erreur avec le bouton droit. Activez cette option dans **Boutons → Barre de ciblage** ou maintenez **Maj** sur la barre hors combat et cliquez sur le cadenas en haut à gauche.",
                    paragraph = "Merci à **virtual_pip** pour cette idée proposée sur CurseForge !",
                }},
                { title = "Fenêtre des notes de mise à jour", items = {
                    "Cochez **Masquer les prochaines notes** en bas à droite pour désactiver leur ouverture automatique après les mises à jour. Ouvrez **Options → AddOns → Quest Targets → Notes de mise à jour** pour les consulter ou réactiver leur ouverture automatique.",
                }},
                { title = "Avis", items = {
                    "Les **instructions de lecture** apparaissent au-dessus du code QR et les instructions de copie juste au-dessus du champ de l’URL.",
                }},
            }},
        { version = "1.7.3", date = "20.11.2026", sections = {
                { title = "Options", items = {
                    "Correction d’une erreur dans les **options sociales** de Blizzard.",
                }},
            }},
        { version = "1.7.2", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**Rares les plus proches en premier :** Le bouton violet trie les rares marqués et ceux de la zone selon la distance à leur point d’apparition connu le plus proche dans RareScanner.",
                }},
                { title = "Barre de ciblage", items = {
                    "**Position actuelle à chaque clic :** Hors combat, les boutons de ciblage relèvent ta position pour les recherches par distance uniquement lors d’un clic ou de l’utilisation d’un raccourci. Si tu as bougé, la recherche reprend au début de la liste actualisée. Si tu restes sur place, les clics suivants vérifient les noms suivants.",
                }},
            }},
        { version = "1.7.1", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**Conserver la cible :** Un rare vivant de la liste reste ciblé lorsque tu cliques de nouveau sur le bouton violet ou utilises son raccourci.",
                }},
                { title = "Barre de ciblage", items = {
                    "**Recherches séparées :** Le bouton principal rouge recherche les cibles de quête et, si l’intégration RestedXP est active, celles de l’étape actuelle du guide. Les boutons bleu de RestedXP, jaune d’ItemTree et violet de RareScanner utilisent chacun leur propre liste.",
                }},
            }},
        { version = "1.7.0", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**WoW Forever :** Le ciblage nécessite l’addon RareScanner. Il fonctionne hors combat et à portée de ciblage.",
                    "**Carte du monde :** Clique gauche sur un PNJ rare pour le marquer. Clique sur le **Bouton RareScanner** violet de la barre de ciblage pour rechercher tous les rares marqués. L’infobulle affiche la liste.",
                    "**Macro RareScanner :** Selon la longueur des noms, la macro peut rechercher **2 à 4 créatures rares par clic** en général. Si la liste en contient davantage, clique de nouveau pour rechercher les suivantes.",
                    "**Afficher le bouton RareScanner :** Tu peux masquer la boussole sous **Boutons → Barre de ciblage**. Elle est visible par défaut et grisée lorsqu’aucune cible ne peut être recherchée. Elle reste visible en combat et la recherche est désactivée.",
                    "**Cibler les rares de RareScanner :** Attribue deux touches au bouton violet sous **Raccourcis clavier**. Chaque pression lance la même recherche qu’un clic gauche.",
                    "**Rechercher tous les rares de la zone :** Active cette option sous **Boutons → Barre de ciblage** pour rechercher tous les PNJ rares répertoriés par RareScanner dans ta zone actuelle, y compris ceux qui ne sont pas marqués. La liste se met à jour quand tu changes de zone et inclut les rares du donjon actuel si RareScanner dispose de ces données. L’option est désactivée par défaut.",
                    "**Minicarte :** Clique gauche sur l’icône RareScanner d’un rare pour le rechercher. Une **impulsion radar** confirme le clic. Si la minicarte intercepte le premier clic, clique de nouveau pour tenter le ciblage.",
                }},
                { title = "Barre de ciblage", items = {
                    "**Barre de ciblage :** Sous **Boutons → Barre de ciblage**, règle la **Disposition des boutons** sur horizontale ou verticale et l’**Espacement des boutons** entre 0 et 32 px. Active **Afficher la bordure bronze** pour entourer toute la barre d’une bordure bronze aux angles biseautés inspirée des cadres d’unité de FlareUI. Par défaut, la barre est horizontale, avec un espacement de 4 px et sans bordure.",
                    "**Afficher les séparateurs :** Affiche ou masque les lignes dégradées de l’or à l’argent et leurs étoiles indépendamment de la bordure bronze. Elles pivotent lorsque la barre est verticale.",
                    "**Boussole de quête moderne :** Le bouton texte classique et ses options de largeur, de hauteur et de texte sont supprimés. La mise à jour remplace le bouton classique par la boussole à la position enregistrée. Règle sa taille sous **Boutons → Barre de ciblage → Taille du bouton**.",
                }},
                { title = "Fenêtre des notes de mise à jour", items = {
                    "**Notes de mise à jour :** L’historique s’ouvre une fois par compte à la première connexion avec une nouvelle version et reste ouvert jusqu’à ce que tu le fermes. Retrouve-le sous **Options → AddOns → Quest Targets → Notes de mise à jour**. Il suit la langue de l’addon.",
                }},
            }},
        { version = "1.6.1", date = "15.11.2026", sections = {
                { title = "Nouveautés", items = {
                    "**EllesmereUI :** Sur Forever, des boutons de ciblage s’ajoutent au Custom Quest Tracker. Clique gauche pour rechercher une cible ou clique droit pour mettre la quête en focus.",
                    "**Commentaires :** La fenêtre affiche un code QR pour ouvrir le formulaire.",
                }},
                { title = "Améliorations", items = {
                    "Associe un bouton de souris, la molette ou une combinaison de touches à un raccourci de ciblage depuis n’importe où dans la fenêtre de jeu.",
                    "Questie et EllesmereUI disposent de réglages d’espacement distincts sous **Boutons**.",
                    "Tu peux couper le son joué lorsque la cible est désélectionnée.",
                }},
            }},
        { version = "1.6.0", date = "10.11.2026", sections = {
                { title = "Nouveautés", items = {
                    "**Intégration d’ItemTree :** Installe et active ItemTree séparément. Ouvre la vue **Sources** d’un ingrédient, déplie **Show more** au besoin et clique sur **Import mobs**. Quest Targets importe les ennemis qui fournissent cet ingrédient.",
                    "**Ciblage ItemTree :** Active la boussole jaune sous **Boutons → Afficher le bouton ItemTree** ou attribue un raccourci à **Target ItemTree mobs**. Si le clic ne trouve aucune cible, clique de nouveau pour essayer d’autres noms.",
                    "**Macro de barre d’action :** Si un emplacement est disponible, l’importation crée la macro de personnage **ItemTree Mobs**. Fais-la glisser de la fenêtre des macros vers la barre d’action. Le bouton et son raccourci fonctionnent même sans emplacement de macro libre.",
                    "La **barre de ciblage** accueille le bouton principal rouge, le bouton bleu de RestedXP et le bouton jaune d’ItemTree.",
                }},
                { title = "Améliorations", items = {
                    "Déplace et redimensionne les trois boutons ensemble et choisis lesquels afficher.",
                    "ItemTree privilégie les cibles de ta zone et tient compte des points d’apparition connus.",
                }},
            }},
        { version = "1.5.1", date = "03.11.2026", sections = {
                { title = "Nouveautés", items = {
                    "Fais glisser le **coin inférieur droit** pour redimensionner la fenêtre des quêtes. Sa taille et sa position sont enregistrées.",
                    "Désactive les boutons de ciblage de Questie ou ajuste leur espacement.",
                }},
                { title = "Améliorations", items = {
                    "Le **bouton de minicarte** est mieux pris en charge par les addons qui regroupent les boutons de minicarte.",
                    "Les options affichent la version installée. La boussole devient le bouton principal par défaut dans les nouvelles configurations.",
                }},
            }},
        { version = "1.5.0", date = "03.11.2026", sections = {
                { title = "Améliorations", items = {
                    "Un téléchargement prend en charge Classic Era, Burning Crusade Classic, Mists of Pandaria Classic, Forever et Retail.",
                    "Quest Targets choisit les données de quête adaptées à ton client. Installe QuestieDB séparément si nécessaire.",
                }},
            }},
        { version = "1.4.2", date = "03.11.2026", sections = {
                { title = "Améliorations", items = {
                    "**QuestieDB** se télécharge et se met à jour séparément. Retail n’en a pas besoin.",
                }},
            }},
        { version = "1.4.1", date = "02.11.2026", sections = {
                { title = "Améliorations", items = {
                    "Les deux emplacements des raccourcis du bouton principal et du focus apparaissent dans les raccourcis de WoW. Quest Targets demande confirmation avant de réattribuer une touche.",
                    "Quest Targets apparaît dans les options des addons dès la connexion. Les réglages réservés à l’autre style de bouton sont grisés.",
                }},
                { title = "Corrections", items = {
                    "Les changements et suppressions dans les raccourcis de WoW sont conservés après un rechargement.",
                    "Le clic droit ouvre le journal des quêtes uniquement hors combat. Les associations entre cartes et cibles sont plus fiables.",
                }},
            }},
        { version = "1.4.0", date = "30.10.2026", sections = {
                { title = "Nouveautés", items = {
                    "Le bouton principal et le focus disposent chacun de deux raccourcis pour clavier et manettes compatibles.",
                }},
                { title = "Améliorations", items = {
                    "Modifie ou efface un raccourci sans perdre l’autre. Échap annule l’attribution.",
                }},
            }},
        { version = "1.3.0", date = "29.10.2026", sections = {
                { title = "Améliorations", items = {
                    "La version 1.3.0 publie ensemble le déplacement du bouton principal et QuestieDB 1.0.9 introduits en 1.2.9.",
                }},
            }},
        { version = "1.2.9", date = "28.10.2026", sections = {
                { title = "Nouveautés", items = {
                    "**Déplacer le bouton principal** ajoute une poignée dans les options. Confirme pour enregistrer, appuie sur Échap pour annuler ou réinitialise la position pour voir l’emplacement par défaut.",
                }},
                { title = "Améliorations", items = {
                    "Les paquets Classic et Forever incluaient la version de QuestieDB 1.0.9 adaptée à leur client.",
                }},
            }},
        { version = "1.2.8", date = "16.10.2026", sections = {
                { title = "Corrections", items = {
                    "QuestieDB 1.0.6, inclus dans les paquets, rétablit la compatibilité avec Questie 12.1.0.",
                }},
            }},
        { version = "1.2.7", date = "15.10.2026", sections = {
                { title = "Nouveautés", items = {
                    "Utilise **/qt debug** pour voir les détails de la dernière recherche de cible.",
                }},
                { title = "Corrections", items = {
                    "La **barre d’action** de WoW reste utilisable après avoir modifié les options de l’addon.",
                }},
            }},
        { version = "1.2.6", date = "12.10.2026", sections = {
                { title = "Corrections", items = {
                    "Les boutons principal et RestedXP fonctionnent encore si la liste des cibles rétrécit ou se vide pendant une étape du guide.",
                }},
            }},
        { version = "1.2.5", date = "09.10.2026", sections = {
                { title = "Nouveautés", items = {
                    "Clique droit sur une icône de quête dans Quest Targets ou Questie pour la mettre en focus. Un raccourci dédié cherche les cibles de cette seule quête.",
                    "Les options natives et compactes permettent de modifier directement le texte du bouton principal.",
                }},
                { title = "Améliorations", items = {
                    "Les boutons de Questie s’affichent automatiquement. RestedXP utilise les objectifs encore ouverts de l’étape actuelle.",
                    "La fenêtre de quêtes, le défilement et le déplacement sont plus fiables. Les objectifs terminés sont retirés des recherches.",
                }},
            }},
        { version = "1.2.4", date = "04.10.2026", sections = {
                { title = "Améliorations", items = {
                    "Si RestedXP ne fournit pas de cible valide, la recherche peut revenir aux quêtes en cours.",
                    "Les clics successifs conservent une cible valide tant qu’aucune autre cible correspondante n’est visible.",
                }},
            }},
        { version = "1.2.3", date = "03.10.2026", sections = {
                { title = "Nouveautés", items = {
                    "RestedXP peut chercher les donneurs de quête nommés explicitement avant que tu acceptes leur quête.",
                    "Prise en charge de Burning Crusade Classic et de Mists of Pandaria Classic.",
                }},
                { title = "Améliorations", items = {
                    "Quest Targets apparaît dans la catégorie Quêtes de la liste des addons. Sur Classic Era, les boutons de Questie affichent la boussole.",
                }},
            }},
        { version = "1.2.2", date = "03.10.2026", sections = {
                { title = "Nouveautés", items = {
                    "L’intégration facultative de RestedXP cherche les cibles dans l’étape active du guide. Un bouton Quest Targets apparaît auprès de RestedXP.",
                }},
            }},
        { version = "1.2.1", date = "02.10.2026", sections = {
                { title = "Nouveautés", items = {
                    "Un bouton de ciblage facultatif apparaît à côté de chaque quête dans le suivi de Questie.",
                }},
                { title = "Améliorations", items = {
                    "La prise en charge de l’interface de Forever a été mise à jour, la taille du bouton principal ajustée et le bouton de minicarte doté d’un cadre natif.",
                    "Dans la fenêtre transparente, le survol affiche la poignée et le bouton de bascule. Les options et les commentaires sont côte à côte.",
                }},
            }},
        { version = "1.2.0", date = "30.09.2026", sections = {
                { title = "Nouveautés", items = {
                    "**Retail 12.1** est pris en charge. Quest Targets lit le journal de quêtes et les barres d’info visibles sans QuestieDB.",
                }},
                { title = "Corrections", items = {
                    "Si le journal ne peut pas être lu, un message apparaît à la place d’une liste apparemment vide.",
                }},
            }},
        { version = "1.1.0", date = "28.09.2026", sections = {
                { title = "Nouveautés", items = {
                    "Le **mode transparent** n’affiche que la liste des quêtes. L’icône en forme d’œil change la vue et disparaît après un court instant.",
                }},
                { title = "Améliorations", items = {
                    "Le bouton de fermeture et la barre de défilement s’adaptent à la nouvelle disposition.",
                }},
            }},
        { version = "1.0.22", date = "28.09.2026", sections = {
                { title = "Améliorations", items = {
                    "L’intégration de QuestieDB a été mise à jour. Le téléchargement public utilisait toujours le fournisseur compatible installé séparément.",
                }},
            }},
        { version = "1.0.16", date = "27.09.2026", sections = {
                { title = "Nouveautés", items = {
                    "Le **bouton Commentaires** ouvre un lien à copier pour envoyer des rapports de bugs ou des suggestions. Aucun compte GitHub n’est nécessaire.",
                }},
            }},
        { version = "1.0.15", date = "27.09.2026", sections = {
                { title = "Améliorations", items = {
                    "La **molette et la barre de défilement** remplacent les flèches de page. Un curseur dans les options règle la taille de la fenêtre.",
                    "Les infobulles sont plus simples, les raccourcis ont leur propre section et les textes des six langues ont été mis à jour.",
                }},
            }},
        { version = "1.0.13", date = "25.09.2026", sections = {
                { title = "Améliorations", items = {
                    "Si QuestieDB manque, le message indique le bon paquet pour Classic Era ou Forever. Sélectionne le lien dans la fenêtre pour le copier.",
                }},
            }},
        { version = "1.0.12", date = "25.09.2026", sections = {
                { title = "Nouveautés", items = {
                    "Prise en charge de **WoW Classic Era** 1.15.9 en plus de la bêta de Forever.",
                }},
                { title = "Corrections", items = {
                    "Les quêtes Classic, leur suivi et leur achèvement sont correctement lus. Le clic droit ouvre le journal et les coordonnées d’apparition Classic sont conservées.",
                }},
            }},
        { version = "1.0.11", date = "25.09.2026", sections = {
                { title = "Nouveautés", items = {
                    "Première version documentée pour la bêta de Forever. Un bouton par quête et un **bouton principal** recherchent les ennemis des quêtes actives ou les PNJ prêts à recevoir une quête.",
                    "QuestieDB ajoute les cibles à éliminer, les cibles communes et les ennemis qui fournissent les objets requis. Les barres d’info lisibles peuvent fournir d’autres cibles.",
                    "La liste affiche la progression, filtre les quêtes suivies et ouvre le journal par clic droit. /qt ouvre ou ferme la fenêtre.",
                    "Configure les marqueurs, raccourcis, infobulles et les six langues dans les options de WoW.",
                    "La boussole apparaît sur la minicarte et peut servir de bouton principal déplaçable. Le style classique prend en charge un texte personnalisé.",
                }},
            }},
    },
    trTR = {
        { version = "1.9.24", date = "Önizleme", sections = {
                { title = "Gizlilik", items = {
                    "**Tanılamayı kopyala** penceresini kapatınca rapor pencereden silinir. İşaretleme seçenekleri grubunun ne görebileceğini açıklar.",
                }},
            }},
        { version = "1.9.23", date = "30 Aralık 2026", sections = {
                { title = "Next! 2.0 duyurusu", items = {
                    "**Son 1.x güncellemesi.** Bugün değişiklik gerekmiyor. Otomatik notlar kapalı olsa da duyuru hesap başına bir kez gösterilir.",
                    "Etkin eklentilerine uygun modülleri **/qt 2.0** ile kontrol et. Sonraki güncellemede **Next! ve Next! Connect** gerekli.",
                }},
                { title = "Ayarlar", items = {
                    "**Oyun kumandası modunda** ayarları **kaydırıcılarla** değiştirebilirsin. Böylece kontrolleri engelleyebilen menü açılmaz.",
                }},
            }},
        { version = "1.9.22", date = "28 Aralık 2026", sections = {
                { title = "Hedef arama", items = {
                    "Bir görev veya rehber hedefi bulunamazsa **ana düğme**, kısayol tuşu ve **Next! makrosu** hedefin isim plakası göründüğünde tekrar dener. Hareket ederken diğer hedefleri aramaya devam eder.",
                }},
            }},
        { version = "1.9.21", date = "27 Aralık 2026", sections = {
                { title = "Hedef arama", items = {
                    "Hareket ederken Next! hedef bulamazsa bir sonraki basışta diğer görev ve rehber hedeflerini dener. **Hedeflerim** listesinden yeni ad eklenmese bile **ana düğme**, kısayol tuşu ve **Next! makrosu** aynı aramayı kaldığı yerden sürdürür.",
                }},
                { title = "WoW Forever", items = {
                    "**QuestieDB** yoksa Next! oyuna girdiğinde kendi uyarısını gösterir. **Oyun kumandası modunda** hareket etmeye başladığında uyarı kapanır.",
                }},
            }},
        { version = "1.9.20", date = "24 Aralık 2026", sections = {
                { title = "Hedeflerim", items = {
                    "**Hedeflerim** listesini aramaya dahil ettiğinde, kaydettiğin dost NPC’leri **ana düğmeyle**, kısayol tuşuyla veya **Next! makrosuyla** tekrar hedefleyebilirsin.",
                    "Tek basışta tüm liste taranamıyorsa **ana düğme** önce görev hedeflerini, ardından kayıtlı hedefleri arar. Yalnızca kendi listende arama yapmak için **Düğmeler ve çubuk** bölümünde **Hedeflerim** düğmesini etkinleştir.",
                    "Hareket ederken hedef bulunamazsa bir sonraki basışta arama uzun listelerde de kalan adlarla devam eder.",
                }},
            }},
        { version = "1.9.19", date = "23 Aralık 2026", sections = {
                { title = "Hedef seçimi", items = {
                    "**Yeni – WoW Forever’da yol tarifi.** **Shortest Path Forever** ve **QuestieDB** etkinken savaş dışında bir görev hedefine veya **Hedeflerim** listesindeki bir isme **Shift + sol tık** ile tıkla. Bilinen en yakın doğma noktasına giden rotayı görürsün. Bilinen tek bir nokta varsa başka bir kıtada olsa bile yol tarifi alabilirsin. İpucu iki tıklama işlemini de gösterir.",
                    "**Yeni – Açılma yönü.** Hedef seçimini yatay çubuğun **altında** açabilirsin. Dikey çubuklarda **solu** veya **sağı** seçebilir ya da daha geniş tarafı Next! uygulamasının seçmesine izin verebilirsin. **Ok**, düğmenin hedef seçiminin açıldığı kenarında görünür ve ekran kenarında pencereyle birlikte yön değiştirir. Bu özellik **Bartender4** ile de çalışır.",
                    "Artık **Hedeflerim** bölümünde dost NPC’leri kaydedebilir ve onlara saldırmadan onları hedefleyebilirsin.",
                    "**Hedef seçici** kapalıyken hareket ettiğinde yalnızca hedeflerin sırası güncellenir. Odaklanılan görev aynı kaldığı sürece yol noktası değişiklikleri görev günlüğünün tekrar okunmasına neden olmaz.",
                }},
                { title = "Questie", items = {
                    "Questie görev takipçisini taşırken **Next! simgeleri** ilgili görevlerin yanında kalıyor. Takipçiyi küçültmek için kenarını sürüklerken çerçeveye artık sığmayan simgeler hemen kayboluyor.",
                }},
            }},
        { version = "1.9.18", date = "22 Aralık 2026", sections = {
                { title = "Questie", items = {
                    "**Next! simgeleri** Questie düğmelerinin boyutuna uyum sağlıyor ve listeyi kaydırırken görevlerle birlikte hareket ediyor. Görev takipçisini küçülttüğünde veya gizlediğinde görünür alanın dışında kalan simgeler hemen kayboluyor.",
                }},
                { title = "Geri bildirim", items = {
                    "**Tanı verilerini kopyala** geri bildirim formu için metni seçer. **Ctrl+C** veya **Cmd+C** ile kopyala. Destek için **Tam rapor** seçeneğini kullan.",
                }},
            }},
        { version = "1.9.17", date = "21 Aralık 2026", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever’da **bölge araması**, yakınındaki nadir yaratıklara öncelik vermek için artık dünya haritasındaki RareScanner simgelerini de kullanır.",
                    "İşareti kaldırdığında yaratık, yalnızca işaretli olanları aradığında artık görünmez. Bölge araması, oturumu kapatana veya arayüzü yeniden yükleyene kadar bilinen konumları hatırlar.",
                }},
                { title = "WoW-Pro", items = {
                    "Next! rehberindeki geçerli adımı okuyamazsa **ana düğme** bir süreliğine WoW-Pro’yu etkin modüller arasında göstermez.",
                }},
            }},
        { version = "1.9.16", date = "20 Aralık 2026", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever’da **nadir hedefleme** RareScanner 1.60.1.24 ile yeniden çalışıyor. Next! bölge değişiminde doğma alanlarını çizmeden, işaretler ve QuestieDB ile hedefleri mesafeye göre sıralıyor. Kayıtlı ayarınız yeniden geçerli.",
                }},
                { title = "WoW-Pro", items = {
                    "**Yeni – WoW Forever.** Ana düğme, kısayolu ve Next! makrosu, QuestieDB tanırsa seviye rehberinin geçerli hedefini aramaya ekler. Modüller bölümünde **WoW-Pro hedeflerini takip et** seçeneğini kapatabilirsin.",
                }},
                { title = "OpenXP", items = {
                    "**Yeni – WoW Forever.** Ana düğme, kısayolu ve Next! makrosu OpenXP 2.1.3 ve sonraki sürümlerin hedeflerini de arar. Rehberi duraklattığında hedefleri kaldırılır. Modüller bölümünde **OpenXP hedeflerini takip et** seçeneğini kapatabilirsin.",
                }},
                { title = "Yama notları", items = {
                    "**Yeni** – Diğer eklentilerin güncelleme notlarını nerede okuyabileceğini öğrenmek için son sürümün altındaki soruya tıkla.",
                }},
            }},
        { version = "1.9.15", date = "19 Aralık 2026", sections = {
                { title = "RareScanner", items = {
                    "RareScanner 1.60.1.24 ile gelen doğma alanlarını kullandığında Next!, bölge değişimlerindeki donmaları önlemeye yardımcı olmak için WoW Forever’da **Nadir hedeflemeyi etkinleştir** seçeneğini geçici olarak kapatıp kilitler. Ayarınız korunur.",
                }},
            }},
        { version = "1.9.14", date = "19 Aralık 2026", sections = {
                { title = "Performans", items = {
                    "Next! bölge veya alt bölge değiştirirken daha az hedefi yeniden hesaplar. QuestieDB’de doğma noktaları eksikse yalnızca ilgili NPC’leri tekrar kontrol eder.",
                }},
            }},
        { version = "1.9.13", date = "16 Aralık 2026", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Next! eklentisinin 92745 numaralı görevin düzeltilen iki hedefini de gösterebilmesi için **QuestieDB** eklentisini ayrıca **1.1.15** sürümüne güncelleyin.",
                }},
            }},
        { version = "1.9.12", date = "16 Aralık 2026", sections = {
                { title = "Makrolar", items = {
                    "Eylem çubuğundaki **Next! makrosu** artık **/run** komutunu kullanmıyor. Makroyu kullanmak için Blizzard’ın betik uyarısını onaylaman gerekmiyor.",
                }},
            }},
        { version = "1.9.11", date = "15 Aralık 2026", sections = {
                { title = "Oyun kumandası · WoW Forever", items = {
                    "Oyun kumandasıyla **Next! makrosunu** kullandığında, isim plakaları gizli olsa bile doğrudan baktığın görev NPC’sini yeniden hedefleyebilirsin.",
                }},
            }},
        { version = "1.9.10", date = "15 Aralık 2026", sections = {
                { title = "Oyun kumandası · WoW Forever", items = {
                    "**Yeni** – **Next! tanıtımı** artık oyun kumandasını destekliyor. **/qt intro** yaz, Mrrml sana Next!’i bir tuşla veya makroyla nasıl kullanacağını ve hedef seçiciyi nasıl açacağını göstersin.",
                }},
                { title = "Makrolar", items = {
                    "Çatışma dışında **Next! makrosu**, ana düğme ve ona atanmış kısayol hedefleri aynı sırayla arar. Hedef bulamazsan aramaya üç yöntemden herhangi biriyle kaldığın yerden devam edebilirsin.",
                }},
            }},
        { version = "1.9.9", date = "14 Aralık 2026", sections = {
                { title = "Makrolar", items = {
                    "WoW bir değişiklikten sonra makroyu kısa süreliğine adıyla bulamasa bile **Next!** makroları hedeflerini güncellemeye devam eder.",
                    "**/qt macro off** ve ardından **/qt macro** komutlarını kullandığında, WoW değişikliği geç onaylasa ve hedefin aynı kalsa bile makro yeniden çalışır.",
                }},
                { title = "Hedef arama", items = {
                    "Bölge adları eksikse bulunduğun bölgede olabilecek görev hedefleri aramada kalır. Next! bölgeleri tekrar kontrol eder ve başka bölgelerde olduğu doğrulanan hedefleri yerel aramadan çıkarır.",
                }},
                { title = "Addon Gazette", items = {
                    "**Addon Gazette 1.1.1** ile Next! yama notlarını yeni kategorilere göre filtreleyebilirsin. Yeni içe aktarılan kayıtlar tüm dillerde doğru yayın tarihini gösterir.",
                }},
            }},
        { version = "1.9.8", date = "13 Aralık 2026", sections = {
                { title = "Makrolar", items = {
                    "**Hedeflerim**, **ItemTree** ve **Next! Rares**, WoW değişiklikleri geç onaylasa bile makrolarını günceller. Hedef bulunamadığında arama, sığmayan uzun adları atlayarak devam eder.",
                    "**Makroları sıfırla**, oluşturulan makroları ve onay bekleyenleri sohbette ayrı ayrı gösterir.",
                }},
                { title = "Hedef arama", items = {
                    "Bir görev geç yüklenirse **odak**, öğrenilen adlar ve bilinen son hedefler korunur.",
                    "Bölge değiştirdiğinde diğer bölgelerdeki hedefler listede kalır ve yerel aramanın dışında tutulur. Next! eksik konum bilgilerini yeniden sorgular.",
                    "**ItemTree**, aksanlı ve Kiril harflerinin büyük veya küçük yazılmasına bakmadan yinelenen adları tanır.",
                }},
                { title = "Görev takipçisi", items = {
                    "**Görev takipçisi** entegrasyonundaki bir hata artık makro güncellemelerini kesintiye uğratmaz.",
                    "Hareket ederken veya görev günlüğü değişmediğinde Next! gizli listeleri ve isim plakalarını daha seyrek günceller.",
                }},
                { title = "Yama Notları", items = {
                    "**Yama Notları** penceresini başlık çubuğundan sürükleyebilirsin. Seçenekleri kapattığında pencere açık kalır. Kapatmak için **X** düğmesine tıkla.",
                }},
            }},
        { version = "1.9.7", date = "12 Aralık 2026", sections = {
                { title = "Makrolar", items = {
                    "**Yeni – Hedef seçici makrosu.** Savaş dışında listeyi açmak için **/qt picker** komutunu kullan. Savaşta hedef seçici kısayolunu kullan.",
                    "**/reload** sonrasında WoW makro verilerini geç yüklese bile Next! **eylem çubuğundaki makroyu** günceller. WoW yeni metni geç gösterse bile görevlerin değiştikçe makro güncellenmeye devam eder.",
                }},
                { title = "Hedef arama", items = {
                    "Liste uzunsa **Hedeflerim** kayıtları artık ana düğmenin ilk aramasında görev hedeflerinin yerini almıyor. Bulunan görev teslim NPC’si seçili kalıyor.",
                    "Kişisel hedeflerle görev hedeflerini birlikte ararken sıralama değişmezse ana düğme birkaç adım sonra aramaya kaldığı yerden devam eder. Yinelenen adlar artık görev hedeflerinin önceliğini değiştirmez.",
                }},
                { title = "RareScanner", items = {
                    "**Bölge araması** eksik doğma noktalarını birkaç saniye sonra yeniden sorgular. Bölge listesi yüklenemezse elle işaretlediğin nadir yaratıkları hedeflemeye devam edebilirsin.",
                    "Next! doğma noktalarını küçük gruplar hâlinde yüklerken **işaretli nadir yaratıkları** hemen seçebilirsin.",
                }},
                { title = "Görev takipçisi", items = {
                    "Odaklandığın görev teslime hazır olduğunda **Odak görevi hedefle** kısayolu, Queston Forever entegrasyonu etkin olmasa da Next! görev teslim NPC’sini belirleyebiliyorsa onu hedefler.",
                    "**/qt intro** içinde yalnızca kısayol tuşlarını veya makroyu seçtiğinde **görev takipçisi düğmelerinin** ayarları artık değişmez.",
                }},
                { title = "Kontroller ve tanılama", items = {
                    "Arayüz yüklenirken **hedef çubuğunu** bırakırsan çubuk son konumunu korur.",
                    "Next! aynı hedefin hâlâ geçerli olduğunu doğrularsa **hedef seçici** savaş sonrasında kapanabilir. Seçici açılmadan da eğitimden çıkabilirsin.",
                    "Atadığın **oyun kumandası tuşu** etkin değilse Next! seni uyarır. Hedef seçici ve ana düğme atamalarını **/qt debug** ile kontrol edebilirsin.",
                    "Deneysel **/qt macro position** komutu kaldırıldı. Next! artık bu deneme için tuşları dinlemiyor.",
                    "**Tanılama** verileri devre dışı izleyicilerle savaşta gizlenen düğmeleri ayırt eder. Yerel hata raporları yedi gün sonra veya WoW derlemesi değiştiğinde silinir.",
                    "**Yeni – Addon Gazette 1.0.** Arşiv, yama notlarını Next! için seçtiğin dilde gösterir. 1.9.7 sürümünden itibaren değişiklikleri türe göre filtreleyebilirsin.",
                }},
            }},
        { version = "1.9.6", date = "11 Aralık 2026", sections = {
                { title = "Makrolar", items = {
                    "**Makroları sıfırla** yeni oluşturulan makroları sohbette listeler.",
                    "**Makro penceresi** açıkken Next! kendi makrolarını güncellemeyi erteler. Böylece taslağınızı düzenlemeye devam edebilirsiniz. Makroları elle değiştirirken Next! önce düzenleyiciyi kapatmanı hatırlatır.",
                    "Tüm **karakter makrosu yuvaları** doluysa bir yuva boşaldığında Next! kuruluma devam eder. Bir WoW penceresi, eksik makroları Next! ayarlarında nereden oluşturabileceğini gösterir. İlk hedefinizi kaydettiğinizde **My Targets** makrosu oluşturulur.",
                    "Yer yetersizse makroları sıfırlarken kaç karakter makrosu yuvası daha boşaltman gerektiğini görebilirsin.",
                }},
                { title = "Hedef seçici", items = {
                    "Blizzard eylem çubuklarındaki **Next! makro oku** savaşta gizlenir ve savaş bitince makronun bulunduğu yuvada yeniden görünür. Hedef seçicinin kısayolu savaşta da çalışır.",
                }},
                { title = "Görev takipçisi", items = {
                    "Etkinleştirdiğin **görev takipçisi entegrasyonları**, **Yalnızca kısayol** modunda da pusulalarını gösterir.",
                    "**Questie görev takibindeki pusulalar** savaş sırasında gizlenir. Savaştan sonra o anda görünen görevlerin yanında yeniden belirir.",
                }},
                { title = "Oyuna giriş", items = {
                    "Next! görev günlüğünü oyuna girdikten sonra okur. İlk kurulumda **ana düğme**, eğitimde bir görünüm seçeneği belirleyene veya daveti kapatana kadar gizli kalır.",
                }},
                { title = "Hedef çubuğu ve görev penceresi", items = {
                    "**Çubuk kilidi** imlecin konumunu yalnızca Shift basılıyken kontrol eder. **Görev penceresi** ise yalnızca görünürken ve saydamlık açıkken kontrol eder.",
                }},
            }},
        { version = "1.9.5", date = "11 Aralık 2026", sections = {
                { title = "Makrolar", items = {
                    "Oturum açtığınızda veya karakter değiştirdiğinizde Next!, kendi **karakter makrolarını** yazmadan önce WoW’un dünyaya girişi ve Blizzard ayarlarının yüklendiğini bildirmesini bekler.",
                }},
                { title = "Uyumluluk", items = {
                    "Next!, **QuestieDB 1.1.13** sürümünü destekler. Uyumlu eski bir sürümü kullanmaya devam edebilirsiniz.",
                }},
            }},
        { version = "1.9.4", date = "9 Aralık 2026", sections = {
                { title = "Diller", items = {
                    "**Yeni – Yedi ek dil.** Next! artık **Brezilya Portekizcesi, İtalyanca, Korece, Japonca, Geleneksel Çince (Tayvan), Rusça ve Latin Amerika İspanyolcası** olarak da kullanılabilir. Varsayılan olarak WoW dilini kullanır. Dili **Ayarlar → Genel → Dil** bölümünden değiştirebilirsin.",
                }},
                { title = "Eylem çubuğu makrosu", items = {
                    "**Hedef seçici oku** artık **Bartender4** eylem çubuklarındaki **Next!** makrosunda da görünür.",
                }},
            }},
        { version = "1.9.3", date = "7 Aralık 2026", sections = {
                { title = "Eylem Çubuğu Makrosu", items = {
                    "Daha önce kullanılan **Next!** makrosu sıfırlama gerektirmeden **/qt intro** içinde tekrar kullanılabilir. Eylem çubuğundaki yuvasını korur.",
                }},
                { title = "Queston Forever", items = {
                    "**Yeni – Queston Forever entegrasyonu.** Queston Forever 0.9.11 ve sonrasında her iki takip düzeninde de desteklenen görevlerin yanında pusula görünür. Yaratığı veya teslim NPC’sini hedeflemek için sol, göreve odaklanmak için sağ tıkla. Pusula savaşta gizlenir.",
                }},
                { title = "Ayarlar", items = {
                    "**Yeni – Karakterler arası ortak ayarlar.** Next! ayarları aynı WoW hesabındaki ve istemcisindeki karakterler arasında paylaşılır. Güncellemeden sonra bir karakterin ayarlarını seçebilir veya daha sonra **/qt share** ile geri dönebilirsin. **Hedeflerim**, karakter makroları ve tuş atamaları mevcut düzenini korur.",
                }},
                { title = "Hedeflerim", items = {
                    "**Yeni – Toplu hedef içe aktarma.** **Hedeflerim listesine adıyla ekle → Liste ekle** altında her satıra bir yaratık adı yapıştır. Yeni adlar girdiğin sırayla listenin sonuna eklenir.",
                    "**Yeni – Yaratık adı önerileri.** **Hedeflerim** bölümünde bir yaratık adı yazarken QuestieDB’den yazdığın metinle başlayan en fazla beş ad alfabetik sırayla gösterilir. Adı alana aktarmak için bir öneriye tıkla.",
                    "**Yeni – Araç ipucunda kayıtlı hedefler.** **Hedeflerim** düğmesinin araç ipucu kayıtlı yaratıkları listeler.",
                }},
                { title = "Geri bildirim", items = {
                    "**Yeni – Tanılamayı kopyalama.** Bir hata raporu için sürümleri, ayarları ve hedefleme durumunu kopyalamak üzere **Tanı verilerini kopyala** seçeneğini kullan.",
                    "**Tanılamayı kopyala**, kopyalama sırasında tüm alanları korumak için WoW uyumlu bir biçim kullanır.",
                }},
                { title = "Target Tracker", items = {
                    "**Tüm hedefler** önce **Hedeflerim** bölümünü, ardından geçerli bölgeyi ve diğer bölgeleri gösterir. Toplu içe aktarma yönergesi görünür kalır.",
                }},
            }},
        { version = "1.9.2", date = "7 Aralık 2026", sections = {
                { title = "RareScanner", items = {
                    "**Bölgedeki tüm nadirleri ara** seçeneği, dünya haritası kapalıyken bile RareScanner Forever 1.60.1.18 ile nadir düğmesinin listesini yeniden doldurur.",
                }},
            }},
        { version = "1.9.1", date = "4 Aralık 2026", sections = {
                { title = "Hedef seçimi", items = {
                    "**Yeni – Hedef seçici.** Seçiciyi kısayolla imlecin yanında açabilir veya ana düğmedeki ya da Blizzard eylem çubuğuna yerleştirdiğin **Next!** makrosundaki üç altın oka tıklayabilirsin.",
                    "Bölgendeki bir göreve tıklayarak uygun bir yaratığı hedefle. Tek bir yaratık seçmek için görevi genişlet, ada göre ara ya da **Diğer bölgeleri dahil et** seçeneğini aç.",
                    "Liste savaş dışında güncellenir. Geçerli bir hedef bulunduğunda kapanır. Hedef bulunamazsa veya yaratığı başka bir oyuncu sahiplendiyse açık kalır. Savaşta hazır sayfadan hedef seçebilirsin. Arama, düzenleme, sayfa değiştirme ve otomatik kapanma savaş bitince yeniden kullanılabilir.",
                    "**Düğmeler ve çubuk → Hedef seçimi** altında iki oku ve dışarı tıklayınca kapanmayı ayrı ayrı kapatabilirsin. Üçü de varsayılan olarak açıktır.",
                    "**Düzeltildi.** WoW Forever’da görev günlüğünün ünlem işareti yeniden görünüyor. WoW girişte Next! makrosunun önceki bir sürümünü yüklediğinde de makronun oku görünüyor.",
                }},
                { title = "Hedeflerim", items = {
                    "**Yeni – Kişisel hedef listesi.** Yaratıkları adlarıyla, altın renkli + simgesiyle veya mevcut hedefini kaydeden kısayolla listeye ekle. Kırmızı × kaydı siler. **Tüm modülleri ara** varsayılan olarak bu listeyi de tarar.",
                    "**Yeni – Hedef düğmesi ve makrosu.** Kayıtlı yaratıkları isteğe bağlı düğmeyle veya karaktere özel **My Targets** makrosuyla hedefle. **Hedef işaretleri → Hedeflerim** varsayılan olarak tercih ettiğin baskın işaretini kullanır.",
                }},
                { title = "Klasik Target Tracker", items = {
                    "**Yeni – Yakındaki hedefler filtresi.** Yalnızca yakındaki görev hedeflerini görmek için takip simgesine tıkla. Görev ilerlemesi her satırın sağında görünür. Tümünü daraltma veya genişletme işlemi **Hedeflerim** listesini de kapsar.",
                }},
                { title = "Next! tanıtımı", items = {
                    "**Yeni – Hedef seçimi alıştırmaları.** **/qt intro** ile Mrrml eşliğinde bir hedef seçmeyi, ardından bir baskın işareti koymayı veya desteklenen istemcilerde ping göndermeyi dene. Etkin modüllerinin varsayılan düğmeleri yalnızca **Ana düğme** yolunu seçtiğinde görünür.",
                }},
                { title = "Hedef çubuğu", items = {
                    "**Yeni – Üç ayırıcı stili.** **Pusula gülü** (varsayılan), **Pirinç pim** veya **Bronz zincir** arasından seçim yap. Önceki tasarımı **Vanilla** adıyla bulabilirsin.",
                    "**Varsayılan ayarlar güncellendi.** Düğme aralığı **10 px** oldu. Arka plan ve bronz kenarlık varsayılan olarak açık. Ayırıcılar da varsayılan olarak görünmeye devam eder. Kayıtlı ayarların korunur.",
                }},
                { title = "DaylightUI", items = {
                    "**Yeni – DaylightUI entegrasyonu.** WoW Forever’da DaylightUI 2.6.1 ve sonrasında desteklenen görevlerin yanında Next! pusulası görünür. Sol tık yaratığı hedefler, sağ tık göreve odaklanır. Seçenek **Düğmeler ve çubuk** bölümündedir.",
                }},
                { title = "WoW Forever", items = {
                    "**Düzeltildi.** **Ping**, Korece WoW Forever istemcisinde yeniden oyunun hedef pingini kullanıyor.",
                }},
            }},
        { version = "1.9.0", date = "3 Aralık 2026", sections = {
                { title = "Eylem çubuğu makroları", items = {
                    "**Desteklenen tüm WoW istemcilerinde yeni.** Next!, her karakter için ana **Next!** makrosunu oluşturur. ItemTree, RareScanner veya SilverDragon entegrasyonları etkinse **ItemTree Mobs** ve **Next! Rares** de eklenir. Makroları **/macro** penceresinden eylem çubuğuna sürükle.",
                    "Next! makrolarını **Düğmeler ve çubuk → Görünüm → Makroları sıfırla** yolundan geri yükle.",
                }},
                { title = "Next! tanıtımı", items = {
                    "Mrrml yeni makroyu eylem çubuğuna sürüklemeyi gösterir. **Next! tanıtımını** **/qt intro** ile aç.",
                }},
                { title = "Adventure Guide Forever", items = {
                    "**Yeni: Adventure Guide Forever desteği.** Geçerli rehber adımındaki hedefleri eklemek için **Tüm modüllerde ara** seçeneğini aç. Görev veren ve teslim alan NPC’ler için Forever sürümüne uygun QuestieDB gerekir.",
                }},
                { title = "Target Tracker", items = {
                    "Görevleri yaratık adına göre ara veya bir kısayolla **Target Tracker**’ı açıp kapat. Next!, WoW takipçisinde odaklandığın görevi de izler.",
                }},
                { title = "Seçenekler ve görünüm", items = {
                    "**Görünüm** ve **Modüller** ayrı bölümlerde. Varsayılanlar geri yüklendiğinde açık Next! seçenekleri hemen güncellenir.",
                }},
                { title = "EllesmereUI", items = {
                    "**EllesmereUI takipçisi:** Custom Quest Tracker’da görevleri veya bölgeleri daralttığında Next hedef düğmeleri kısa bir gecikme yerine hemen kaybolur.",
                }},
                { title = "Retail", items = {
                    "Retail uyumluluğu WoW 12.1.7 için güncellendi.",
                }},
            }},
        { version = "1.8.7", date = "30 Kasım 2026", sections = {
                { title = "Guidelime", items = {
                    "**Yeni: WoW Forever’da Guidelime desteği.** Ana düğme ve kısayolu artık Guidelime’ın etkin adımlarındaki NPC’leri ve yaratıkları da arıyor. Guidelime’da hedef düğmelerini aç. Entegrasyon **Düğmeler ve çubuk** bölümünde bulunur.",
                }},
                { title = "RareScanner", items = {
                    "**Retail ve Classic’te RareScanner.** RareScanner yüklendiğinde mor hedefleme düğmesi artık Retail, Classic Era, Burning Crusade Classic ve Mists of Pandaria Classic’te otomatik olarak kullanılabilir. İşaretli nadirleri veya bölgedeki bilinen nadirleri arar.",
                }},
                { title = "OneMoreQuest", items = {
                    "**Yeni: OneMoreQuest desteği.** WoW Forever’da Next!, OneMoreQuest 0.17.0 ve üstünde uygun görevlerin yanına pusula ekler. Hedef için sol, göreve odaklanmak için sağ tıkla. Entegrasyonu **Düğmeler ve çubuk** bölümünde kapatabilirsin. Düğmeler savaşta gizlenir.",
                }},
            }},
        { version = "1.8.6", date = "30 Kasım 2026", sections = {
                { title = "Görev takipçisi", items = {
                    "**Bölgeye göre grupla** bulunduğun bölgeyi en üste alır. **−** görünür bölgeleri daraltır, **+** genişletir. **Yüksek kontrast** altında görev metninin ve bölge başlıklarının arkasındaki alanların opaklığını ayarla.",
                    "Forever’da yerleşik arama kutusu ve kaydırma çubuğu kullanılır. Saydam modda arama, filtre ve bölge denetimi, göz simgesi gibi imleci çekince iki saniye daha görünür kalır. Görev hedefleri ana düğmenin pusulasını kullanır.",
                    "Görev listesinin başlığı **Next!**. Ayarlar göz simgesinin yanında, **Geri bildirim** ise seçeneklerde.",
                    "**Görev listesi**, mevcut bölgedeki yaratıkları ve diğer bölgelerdeki bilinen yaratıkları ayrı ayrı sayar. Bölge dışındaki yaratıkların adlarını görmek için görevin üzerine gel. Bilinen yaratık yoksa kırmızı bir uyarı görünür.",
                }},
                { title = "Başlangıç", items = {
                    "**Next! Tanıtımı**, ilk açılışta veya **/qt intro** yazdığında kısa bir tur isteyip istemediğini sorar. Mrrml ile tanışmak için **Evet, göster** seçeneğini kullan.",
                    "Mrrml’in alıştırma görevinden sonra kendinde bir **baskın işareti** veya desteklenen istemcilerde bir **ping** dene. Seçimin ana düğme ve görev listesi için geçerlidir.",
                    "Mrrml tanıtım sonunda alıştırma işaretini kaldırır.",
                }},
                { title = "Seçenekler", items = {
                    "WoW Forever’da yeni ve değişen seçenekler **NEW** etiketiyle parlar. Değişiklikleri görene kadar eklenti listesinde de **Next** yanında gösterilir.",
                }},
            }},
        { version = "1.8.5", date = "28 Kasım 2026", sections = {
                { title = "Başlangıç", items = {
                    "**Next Tanıtımı:** Mrrml, yeni oyuncuların Next’i kullanmaya başlamasına yardım eder. Eklenti seçeneklerinden **Next > Genel > Tanıtım > Başlat** yolunu izle veya **/qt intro** yaz.",
                }},
            }},
        { version = "1.8.4", date = "27 Kasım 2026", sections = {
                { title = "SilverDragon", items = {
                    "**Yeni: SilverDragon desteği!** Mor düğme ve kısayolu SilverDragon dünya haritasında odaklandığın nadiri hedefler. **Bölgedeki tüm nadirleri ara** varsayılan olarak açıktır ve bulunduğun bölgedeki bilinen nadirleri arar. İki eklenti de kullanılabiliyorsa RareScanner önceliklidir. Bu eklentilerden biri kullanılabilir olduğunda düğme otomatik görünür.",
                }},
                { title = "Yama notları", items = {
                    "Yama Notları penceresinde bir cüce ve bir murloc seni konuşma balonlarıyla karşılıyor.",
                    "**Yeni yama notlarını başlangıçta göster** varsayılan olarak kapalıdır. Yama notları penceresinin altından açabilirsin.",
                }},
                { title = "Varsayılan ayarlar", items = {
                    "**Otomatik modül etkinleştirme:** Uyumlu bir eklenti yüklendiğinde Next entegrasyonu etkinleştirir ve hedef düğmelerini gösterir. Kapattığın modüller kapalı kalır.",
                    "Görev penceresi kapalı başlar. Modül araması, ayırıcılar, düğme ipuçları ve hedef bırakma sesini susturma açıktır. Düğme aralığı 0 px olur. Nadir hedef düğmesi destekleyen istemcilerde sinyal gönderir.",
                    "Forever’da Next’in varsayılanlar düğmesi yalnızca Next seçeneklerini sıfırlar.",
                }},
            }},
        { version = "1.8.3", date = "26 Kas 2026", sections = {
                { title = "FlareUI", items = {
                    "**Yeni: FlareUI desteği!** FlareUI takipçisindeki desteklenen görevlerin yanında bir Next hedef düğmesi göstermek için **Düğmeler ve Çubuk** bölümünde **FlareUI entegrasyonu** seçeneğini açın. Hedef için sol, göreve odaklanmak için sağ tıklayın. Forever’da FlareUI 7.0.17 veya üstü gerekir. Düğmeler savaşta gizlenir.",
                }},
                { title = "Görev listesi", items = {
                    "**Görev düğmeleri:** Tekrar tıklamak görevin canlı hedefini seçili tutar. Bu, Next görev listesiyle Questie, EllesmereUI ve FlareUI düğmeleri için geçerlidir.",
                }},
                { title = "ItemTree", items = {
                    "**ItemTree düğmesinin** ipucu, içe aktarılan tüm yaratıkları listeler.",
                }},
                { title = "Hedef çubuğu", items = {
                    "**Hedef çubuğu** ipucu başlıkları artık **Next** ile başlıyor. Ana düğme hangi hedefleri aradığını ve çubuğun nasıl taşınacağını açıklıyor.",
                }},
            }},
        { version = "1.8.2", date = "25 Kas 2026", sections = {
                { title = "Follow The Arrow", items = {
                    "**Yeni: Follow The Arrow desteği!** **Düğmeler ve çubuk** altında **Follow The Arrow hedeflerini izle** seçeneğini aç. Ana düğme, QuestieDB olmasa bile **FTA Target** içindeki geçerli rehber adımının hedeflerini kullanır. Makroyu Follow The Arrow’da aç. Follow The Arrow’un güncel Retail sürümü bu makroyu sağlamıyor.",
                    paragraph = "Follow The Arrow desteğini öneren **EscapeKeyEscapee**’ye teşekkürler!",
                }},
                { title = "Polestar", items = {
                    "QuestieDB yoksa ve RestedXP hedef sağlamıyorsa **ana düğme** önce Polestar’ın geçerli hedefini dener.",
                    "Tek rehber eklentin Polestar ise girişte QuestieDB eksik uyarısı artık gösterilmez.",
                    "**Ana düğme** artık Polestar’ın eşya toplamak veya görev eşyası kullanmak için gösterdiği yaratıkları da arar.",
                    "QuestieDB olmadan Polestar kullanıyorsan görev penceresi Next’te Polestar hedeflemesini nasıl açacağını gösterir.",
                }},
                { title = "RareScanner", items = {
                    "**RareScanner düğmesi** artık **Düğme ipuçlarını göster** ayarına uyar.",
                    "Listede tek bir nadir yaratık varsa mor düğme, işaretleme ayarından bağımsız olarak ölü hedefi bırakır.",
                    "**Bölge araması** doğma noktalarını küçük gruplar hâlinde yükler. Hedef adları hemen kullanılabilir.",
                }},
                { title = "Performans", items = {
                    "İsim plakası değişiklikleri artık görev günlüğünün tamamını yeniden yüklemez. Hedefler ve ayarlar aynı kaldığında hedef çubuğu ve takip düğmeleri daha az işlem yapar.",
                }},
            }},
        { version = "1.8.1", date = "24 Kas 2026", sections = {
                { title = "Eklenti adı", items = {
                    "**Next**, 1.8.1 sürümünden itibaren eklentinin adıdır. Güncelleme sırasında ayarların ve tuş atamaların korunur.",
                }},
            }},
        { version = "1.8.0", date = "24 Kas 2026", sections = {
                { title = "Büyük iyileştirmeler", items = {
                    "**Birleşik hedef araması** — Ana düğme görev günlüğünü ve açık RestedXP, Polestar, ItemTree ve RareScanner kaynaklarını birlikte arar. Savaş dışında her tıklama, görev teslim NPC’leri dahil koordinatları bilinen yakın hedeflere öncelik verir. Mavi düğme yalnızca RestedXP rehber hedeflerini arar.",
                    "**Tüm modülleri ara** seçeneği **Ana düğmeyi göster** altında varsayılan olarak açıktır. Ana düğmeyi görev günlüğü hedefleriyle sınırlamak için kapatın.",
                    "**RareScanner düğmesi** — Bir nadir hedefliyken de mesafe sırasını günceller ve sonraki makro sayfasından önce yakındaki okunabilir isim plakalarını kontrol eder. Hareketsizken bile makroya bir ad daha sığıyorsa her tıklama en yakın nadir hedefi yeniden dener.",
                }},
                { title = "Hedef işaretleri", items = {
                    "**Düğme başına işaretleme:** **Hedef işaretleri** altında her hedefleme düğmesi için **Baskın işareti** veya **İşaretleme yok** seçeneğini belirle. WoW Forever ve Retail’de **Sinyal** de seçilebilir. Sinyallerin sohbetinde görünmesini WoW ayarlarından kontrol edebilirsin.",
                    paragraph = "Hedeflere ping atma fikri için **Caedis**’e teşekkürler!",
                }},
                { title = "Seçenekler", items = {
                    "Yerleşik ayarlar **Quest Targets** ve **Düğmeler ve çubuk** altında gruplandı. **Yama Notları** ve **Geri bildirim** artık **Genel** altında. Girintili ayarlar, bağlı oldukları özellik kullanılabilir ve açık olduğunda etkinleşir.",
                    "Çubuğun arkasına koyu bir WoW arka planı eklemek için **Görünüm ve Konum** altında **Çubuk arka planını göster** seçeneğini açın. Bronz çerçeve biraz daha kalın.",
                }},
                { title = "Bilinen sorunlar", items = {
                    "**Almanca WoW Forever istemcisinde bilinen sorun** — Bazı NPC'lerin adı cinsiyete göre değişir. QuestieDB her NPC için tek bir ad biçimi sunar. Oyunda görünen ad eksikse ana düğme, “Diebin der Wüstenläufer” örneğinde olduğu gibi, ada göre aramada NPC'yi atlayabilir.",
                }},
            }},
        { version = "1.7.5", date = "22 Kas 2026", sections = {
                { title = "Polestar", items = {
                    "**Polestar rehber hedefleri:** WoW Forever'da Polestar yüklüyken varsayılan olarak kapalı **Düğmeler → Hedef çubuğu → Polestar hedeflerini izle** seçeneğini açın. Ana düğme, görüntülenen rehber adımındaki adlı açık hedefleri arar; hedef yoksa görev aramasına döner. Değişiklikler çatışmadan sonra uygulanır. RestedXP de açık ve kullanılabilir olduğunda önceliklidir.",
                    "Toplama hedeflerinde ana düğme alternatif NPC kaynaklarını da arar. Geçerli bir dost NPC zaten hedefteyse tekrar tıklamak onu hedefte tutar.",
                    paragraph = "Polestar entegrasyonu için **postblink**’e teşekkürler!",
                }},
            }},
        { version = "1.7.4", date = "21 Kas 2026", sections = {
                { title = "Görev listesi", items = {
                    "**Görev listesi**, görevleri günlüğündeki bölgelere göre alfabetik olarak gruplar. Savaş dışında bölge başlığına tıklayarak grubu daraltabilir veya genişletebilirsin. Seçimlerin karakter başına kaydedilir.",
                }},
                { title = "Hedef çubuğu", items = {
                    "**Düğme çubuğunun konumunu kilitle** seçeneği, sağ tuşla sürüklerken çubuğun yanlışlıkla taşınmasını önler. **Düğmeler → Hedef çubuğu** altında açabilir veya savaş dışında çubuğun üzerinde **Shift** tuşunu basılı tutup sol üstteki kilide tıklayabilirsin.",
                    paragraph = "CurseForge’daki önerisi için **virtual_pip**’e teşekkürler!",
                }},
                { title = "Yama notları penceresi", items = {
                    "Güncellemelerden sonra pencerenin kendiliğinden açılmasını durdurmak için sağ alttaki **Sonraki yama notlarını gösterme** kutusunu işaretle. Notları okumak veya otomatik açılmayı yeniden etkinleştirmek için **Seçenekler → Eklentiler → Quest Targets → Yama Notları** bölümünü aç.",
                }},
                { title = "Geri bildirim", items = {
                    "**Tarama talimatları** QR kodunun üzerinde, kopyalama talimatları ise adres alanının hemen üzerinde görünür.",
                }},
            }},
        { version = "1.7.3", date = "20.11.2026", sections = {
                { title = "Seçenekler", items = {
                    "Blizzard’ın **sosyal ayarlarındaki** bir hata düzeltildi.",
                }},
            }},
        { version = "1.7.2", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**En yakın nadirler önce:** Mor düğme, işaretli nadirleri ve bölge listesini RareScanner’daki en yakın bilinen ortaya çıkma noktasının uzaklığına göre sıralar.",
                }},
                { title = "Hedef çubuğu", items = {
                    "**Her tıklamada güncel konum:** Savaş dışında hedef düğmeleri, mesafeye göre arama yapmak için konumunu yalnızca tıkladığında veya kısayola bastığında okur. Hareket ettiysen arama güncellenen listenin başından başlar. Yerinde durursan sonraki tıklamalar sıradaki isimleri arar.",
                }},
            }},
        { version = "1.7.1", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**Hedefi koru:** Mor düğmeye yeniden tıkladığında veya kısayoluna bastığında arama listesindeki canlı nadir yaratık hedefte kalır.",
                }},
                { title = "Hedef çubuğu", items = {
                    "**Ayrı hedef aramaları:** Kırmızı ana düğme görev hedeflerini ve RestedXP entegrasyonu açıksa etkin rehber adımının hedeflerini arar. Mavi RestedXP, sarı ItemTree ve mor RareScanner düğmeleri kendi listelerinde arama yapar.",
                }},
            }},
        { version = "1.7.0", date = "19.11.2026", sections = {
                { title = "RareScanner", items = {
                    "**WoW Forever:** Hedefleme için RareScanner eklentisi gerekir. Arama savaş dışında ve WoW’un hedefleme menzili içinde çalışır.",
                    "**Dünya haritası:** Nadir bir NPC’yi işaretlemek için sol tıkla. Tüm işaretli nadir yaratıkları aramak için hedef çubuğundaki mor **RareScanner Düğmesi**ne tıkla. Bilgi kutusunda hedef listesi yer alır.",
                    "**RareScanner makrosu:** Adların uzunluğuna bağlı olarak makroya genellikle **tıklama başına 2–4 nadir yaratık** sığar. Listede daha fazlası varsa sıradakileri aramak için tekrar tıkla.",
                    "**RareScanner düğmesini göster:** Pusulayı **Düğmeler → Hedef çubuğu** bölümünden gizleyebilirsin. Varsayılan olarak görünür ve aranacak hedef olmadığında gri olur. Savaşta görünür kalır ve arama devre dışıdır.",
                    "**RareScanner nadirlerini hedefle:** **Kısayol tuşları** bölümünden mor düğmeye iki tuş atayabilirsin. Her basış sol tık gibi arama yapar.",
                    "**Bölgedeki tüm nadir yaratıkları ara:** RareScanner’ın bulunduğun bölge için listelediği işaretli ve işaretsiz tüm nadir yaratıkları aramak için **Düğmeler → Hedef çubuğu** bölümündeki bu seçeneği aç. Bölge değiştiğinde liste güncellenir ve RareScanner’da kayıtlıysa bulunduğun zindandaki nadir yaratıkları da içerir. Seçenek varsayılan olarak kapalıdır.",
                    "**Mini harita:** Bir nadir yaratığı aramak için RareScanner simgesine sol tıkla. Bir **radar dalgası** tıklamayı doğrular. İlk tıklamayı mini harita alırsa hedeflemeyi denemek için tekrar tıkla.",
                }},
                { title = "Hedef çubuğu", items = {
                    "**Hedef çubuğu:** **Düğmeler → Hedef çubuğu** altında **Düğme düzeni**ni yatay veya dikey seç, **Düğme aralığı**nı 0–32 piksel arasında ayarla. Tüm çubuğu FlareUI birim çerçevelerinden esinlenen köşeleri kırpılmış tek bir bronz kenarlıkla çevrelemek için **Bronz çerçeveyi göster** seçeneğini aç. Varsayılan düzen yataydır, aralık 4 pikseldir ve çerçeve kapalıdır.",
                    "**Ayırıcıları göster:** Yıldız uçlu altın-gümüş çizgileri bronz çerçeveden bağımsız olarak açıp kapat. Çubuk dikey olduğunda çizgiler de döner.",
                    "**Modern görev pusulası:** Klasik yazılı düğme ve genişlik, yükseklik ve yazı seçenekleri kaldırıldı. Güncellemeyle klasik düğmenin yerini kayıtlı konumda pusula alır. Boyutu **Düğmeler → Hedef çubuğu → Düğme boyutu** bölümünden ayarlayabilirsin.",
                }},
                { title = "Yama notları penceresi", items = {
                    "**Yama Notları:** Yeni sürümle ilk girişte geçmiş hesap başına bir kez açılır ve sen kapatana kadar açık kalır. **Seçenekler → AddOns → Quest Targets → Yama Notları** bölümünden açabilirsin. Notlar eklenti için seçtiğin dili kullanır.",
                }},
            }},
        { version = "1.6.1", date = "15.11.2026", sections = {
                { title = "Yenilikler", items = {
                    "**EllesmereUI:** Forever’da Custom Quest Tracker’a hedefleme düğmeleri eklenir. Hedef aramak için sol, göreve odaklanmak için sağ tıkla.",
                    "**Geri bildirim:** Penceredeki QR kodla geri bildirim formunu açabilirsin.",
                }},
                { title = "İyileştirmeler", items = {
                    "Fare düğmelerini, tekerleği ve tuş kombinasyonlarını oyun penceresinin herhangi bir yerinden hedef kısayolu olarak ata.",
                    "Questie ve EllesmereUI için ayrı aralık ayarları **Düğmeler** bölümünde yer alır.",
                    "Hedef seçimi kaldırıldığında çalan sesi kapatabilirsin.",
                }},
            }},
        { version = "1.6.0", date = "10.11.2026", sections = {
                { title = "Yenilikler", items = {
                    "**ItemTree entegrasyonu:** ItemTree’yi ayrı kur ve etkinleştir. Bir malzemenin **Sources** görünümünü aç, gerekirse **Show more** listesini genişlet ve **Import mobs** düğmesine tıkla. Quest Targets, o malzemeyi düşüren düşmanları içe aktarır.",
                    "**ItemTree hedefleme:** **Düğmeler → ItemTree düğmesini göster** ile sarı pusulayı aç veya kısayollarda **Target ItemTree mobs** için bir tuş ata. Tıklama hedef bulmazsa diğer adları denemek için tekrar tıkla.",
                    "**Eylem çubuğu makrosu:** İçe aktarma, mümkünse **ItemTree Mobs** adlı karakter makrosunu oluşturur. Makro penceresinden eylem çubuğuna sürükle. Hedef düğmesi ve kısayolu boş makro yuvası olmadan da çalışır.",
                    "**Hedef çubuğunda** kırmızı ana düğme, mavi RestedXP düğmesi ve sarı ItemTree düğmesi yer alır.",
                }},
                { title = "İyileştirmeler", items = {
                    "Üç düğmeyi birlikte taşıyabilir, yeniden boyutlandırabilir ve hangilerinin görüneceğini seçebilirsin.",
                    "ItemTree araması bulunduğun bölgedeki hedeflere öncelik verir ve bilinen ortaya çıkma noktalarını kullanır.",
                }},
            }},
        { version = "1.5.1", date = "03.11.2026", sections = {
                { title = "Yenilikler", items = {
                    "Görev penceresini yeniden boyutlandırmak için **sağ alt köşeyi** sürükle. Boyut ve konum kaydedilir.",
                    "Questie’nin hedefleme düğmelerini kapatabilir veya aralıklarını ayarlayabilirsin.",
                }},
                { title = "İyileştirmeler", items = {
                    "**Mini harita düğmesi**, mini harita düğmelerini bir araya toplayan eklentilerle daha iyi çalışır.",
                    "Ayarlar yüklü sürümü gösterir. Yeni ayarlarda ana düğme olarak pusula kullanılır.",
                }},
            }},
        { version = "1.5.0", date = "03.11.2026", sections = {
                { title = "İyileştirmeler", items = {
                    "Tek indirme Classic Era, Burning Crusade Classic, Mists of Pandaria Classic, Forever ve Retail’i destekler.",
                    "Quest Targets, istemcine uygun görev verilerini seçer. Gereken istemcilerde QuestieDB’yi ayrı kur.",
                }},
            }},
        { version = "1.4.2", date = "03.11.2026", sections = {
                { title = "İyileştirmeler", items = {
                    "**QuestieDB** ayrı indirilir ve güncellenebilir. Retail’de gerekli değildir.",
                }},
            }},
        { version = "1.4.1", date = "02.11.2026", sections = {
                { title = "İyileştirmeler", items = {
                    "WoW’un tuş atamalarında ana düğme ve odak için iki yuva da yer alır. Quest Targets, atanmış bir tuşu değiştirmeden önce onay ister.",
                    "Quest Targets, girişten hemen sonra eklenti seçeneklerinde görünür. Diğer düğme stiline ait ayarlar gri gösterilir.",
                }},
                { title = "Düzeltmeler", items = {
                    "WoW’un tuş atamalarındaki değişiklikler ve silinen atamalar arayüz yeniden yüklendiğinde korunur.",
                    "Sağ tıklama görev günlüğünü yalnızca savaş dışında açar. Harita ve hedef eşleştirmeleri daha güvenilirdir.",
                }},
            }},
        { version = "1.4.0", date = "30.10.2026", sections = {
                { title = "Yenilikler", items = {
                    "Ana düğme ve odak, klavye ve desteklenen oyun kumandaları için ikişer kısayol yuvasına sahiptir.",
                }},
                { title = "İyileştirmeler", items = {
                    "Diğer kısayolu koruyarak bir atamayı değiştir veya sil. Atamayı iptal etmek için Escape’e bas.",
                }},
            }},
        { version = "1.3.0", date = "29.10.2026", sections = {
                { title = "İyileştirmeler", items = {
                    "1.3.0 sürümü, 1.2.9’da sunulan ana düğme konum ayarlarını ve QuestieDB 1.0.9’u bir arada yayımlar.",
                }},
            }},
        { version = "1.2.9", date = "28.10.2026", sections = {
                { title = "Yenilikler", items = {
                    "**Ana düğmeyi taşı** ayarlara bir sürükleme tutamacı ekler. Kaydetmek için onayla, iptal etmek için Escape’e bas veya varsayılan konumu görmek için konumu sıfırla.",
                }},
                { title = "İyileştirmeler", items = {
                    "Classic ve Forever paketleri her istemciye uygun QuestieDB 1.0.9’u içeriyordu.",
                }},
            }},
        { version = "1.2.8", date = "16.10.2026", sections = {
                { title = "Düzeltmeler", items = {
                    "Paketlerdeki QuestieDB 1.0.6, Questie 12.1.0 ile uyumluluğu geri getirdi.",
                }},
            }},
        { version = "1.2.7", date = "15.10.2026", sections = {
                { title = "Yenilikler", items = {
                    "Son hedef aramasının ayrıntılarını **/qt debug** ile gör.",
                }},
                { title = "Düzeltmeler", items = {
                    "Eklenti seçenekleri değiştirildikten sonra WoW’un **eylem çubuğu** kullanılabilir kalır.",
                }},
            }},
        { version = "1.2.6", date = "12.10.2026", sections = {
                { title = "Düzeltmeler", items = {
                    "Bir rehber adımı sırasında görev hedeflerinin listesi kısalsa veya boşalsa da ana düğme ve RestedXP düğmesi çalışır.",
                }},
            }},
        { version = "1.2.5", date = "09.10.2026", sections = {
                { title = "Yenilikler", items = {
                    "Quest Targets veya Questie’de bir görev simgesine sağ tıklayarak göreve odaklan. Ayrı bir kısayol yalnızca o görevin hedeflerini arar.",
                    "Kompakt WoW seçeneklerinden ana düğmenin metnini doğrudan değiştirebilirsin.",
                }},
                { title = "İyileştirmeler", items = {
                    "Questie hedefleme düğmeleri otomatik görünür. RestedXP geçerli rehber adımının açık hedeflerini kullanır.",
                    "Görev penceresi, kaydırma ve sürükleme daha güvenilirdir. Tamamlanan hedefler aramadan çıkarılır.",
                }},
            }},
        { version = "1.2.4", date = "04.10.2026", sections = {
                { title = "İyileştirmeler", items = {
                    "RestedXP uygun bir hedef sağlamazsa arama açık görevlere dönebilir.",
                    "Uygun başka bir hedef görünmüyorsa tekrar tıklamak geçerli hedefi korur.",
                }},
            }},
        { version = "1.2.3", date = "03.10.2026", sections = {
                { title = "Yenilikler", items = {
                    "RestedXP, görevlerini kabul etmeden önce adı açıkça belirtilen görev veren NPC’leri arayabilir.",
                    "Burning Crusade Classic ve Mists of Pandaria Classic desteği eklendi.",
                }},
                { title = "İyileştirmeler", items = {
                    "Quest Targets, eklenti listesinde görevler kategorisinde yer alır. Classic Era’da Questie hedefleme düğmeleri pusula simgesini gösterir.",
                }},
            }},
        { version = "1.2.2", date = "03.10.2026", sections = {
                { title = "Yenilikler", items = {
                    "İsteğe bağlı RestedXP entegrasyonu etkin rehber adımındaki hedefleri arar. RestedXP’nin yanında bir Quest Targets düğmesi görünür.",
                }},
            }},
        { version = "1.2.1", date = "02.10.2026", sections = {
                { title = "Yenilikler", items = {
                    "Questie takipçisinde her görevin yanına isteğe bağlı bir hedefleme düğmesi eklendi.",
                }},
                { title = "İyileştirmeler", items = {
                    "Forever arayüz desteği güncellendi, ana düğmenin boyutu ayarlandı ve mini harita düğmesi WoW çerçevesini kullanmaya başladı.",
                    "Şeffaf görev penceresinin üzerine gelince sürükleme tutamacı ve görünüm düğmesi belirir. Ayarlar ve geri bildirim yan yanadır.",
                }},
            }},
        { version = "1.2.0", date = "30.09.2026", sections = {
                { title = "Yenilikler", items = {
                    "**Retail 12.1** desteklenir. Quest Targets, görev günlüğünü ve görünür isim plakalarını QuestieDB olmadan okur.",
                }},
                { title = "Düzeltmeler", items = {
                    "Görev günlüğü okunamazsa pencere boş görünmek yerine bir uyarı gösterir.",
                }},
            }},
        { version = "1.1.0", date = "28.09.2026", sections = {
                { title = "Yenilikler", items = {
                    "**Şeffaf görünüm** yalnızca görev listesini gösterir. Görünümü göz simgesiyle değiştir. Simge kısa süre sonra kaybolur.",
                }},
                { title = "İyileştirmeler", items = {
                    "Kapatma düğmesi ve kaydırma çubuğu yeni düzene uyarlandı.",
                }},
            }},
        { version = "1.0.22", date = "28.09.2026", sections = {
                { title = "İyileştirmeler", items = {
                    "QuestieDB bağlantısı güncellendi. Herkese açık eklenti paketi, ayrı kurulan uygun veri sağlayıcısını kullanmaya devam etti.",
                }},
            }},
        { version = "1.0.16", date = "27.09.2026", sections = {
                { title = "Yenilikler", items = {
                    "**Geri bildirim düğmesi** hata bildirmek veya öneri göndermek için kopyalanabilir bir bağlantı açar. GitHub hesabı gerekmez.",
                }},
            }},
        { version = "1.0.15", date = "27.09.2026", sections = {
                { title = "İyileştirmeler", items = {
                    "Sayfa oklarının yerine **fare tekerleği ve kaydırma çubuğu** kullanılır. Ayarlardaki kaydırıcıyla görev penceresinin boyutunu değiştir.",
                    "Bilgi kutuları sadeleştirildi, kısayollara ayrı bölüm eklendi ve altı dildeki metinler güncellendi.",
                }},
            }},
        { version = "1.0.13", date = "25.09.2026", sections = {
                { title = "İyileştirmeler", items = {
                    "QuestieDB eksikse uyarı, Classic Era veya Forever için doğru paketi gösterir. Kopyalamak için penceredeki bağlantıyı seç.",
                }},
            }},
        { version = "1.0.12", date = "25.09.2026", sections = {
                { title = "Yenilikler", items = {
                    "Forever beta sürümünün yanı sıra **WoW Classic Era** 1.15.9 desteği eklendi.",
                }},
                { title = "Düzeltmeler", items = {
                    "Classic görevleri, takibi ve tamamlanma durumu doğru okunur. Sağ tıklama görev günlüğünü açar ve Classic ortaya çıkma koordinatları korunur.",
                }},
            }},
        { version = "1.0.11", date = "25.09.2026", sections = {
                { title = "Yenilikler", items = {
                    "Forever beta için belgelenen ilk sürüm. Her görev için bir düğme ve bir **ana düğme**, açık görevlerdeki düşmanları veya görevi teslim alacak NPC’leri arar.",
                    "QuestieDB; öldürme görevlerinin hedeflerini, ortak öldürme hedeflerini ve gerekli eşyaları düşüren düşmanları ekler. Okunabilir isim plakaları başka uygun hedefler sağlayabilir.",
                    "Görev listesi ilerlemeyi gösterir, takip edilen görevleri filtreler ve sağ tıklamayla görev günlüğünü açar. /qt pencereyi açar veya kapatır.",
                    "İşaretleri, kısayolları, bilgi kutularını ve altı dil seçeneğini WoW ayarlarından düzenle.",
                    "Görev pusulası mini haritada görünür ve taşınabilir ana düğme olarak kullanılabilir. Klasik düğmenin metni değiştirilebilir.",
                }},
            }},
    },
    zhCN = {
        { version = "1.9.24", date = "预览", sections = {
                { title = "隐私", items = {
                    "关闭**复制诊断信息**窗口后，窗口中的报告会被清空。标记选项现已说明队友可以看到哪些内容。",
                }},
            }},
        { version = "1.9.23", date = "2026年12月30日", sections = {
                { title = "Next! 2.0 公告", items = {
                    "**1.x 系列最后一次更新。** 今天无需任何更改。即使关闭自动更新说明，每个账号也会在登录时看到一次公告。",
                    "输入 **/qt 2.0** 查看与你已启用插件匹配的可选模块清单。下次更新需要同时安装 **Next! 和 Next! Connect**。",
                }},
                { title = "设置", items = {
                    "在**手柄模式**下，使用**滑块**调整设置，避免打开可能导致操作受阻的菜单。",
                }},
            }},
        { version = "1.9.22", date = "2026年12月28日", sections = {
                { title = "目标搜索", items = {
                    "如果没能选中任务或指南目标，**主按钮**、对应的快捷键和 **Next! 宏**会在该目标的姓名板出现时再次尝试。移动时仍会继续搜索其他目标。",
                }},
            }},
        { version = "1.9.21", date = "2026年12月27日", sections = {
                { title = "目标搜索", items = {
                    "移动时如果没有找到目标，下次按键时 Next! 会继续尝试其他任务和指南目标。即使**我的目标**没有添加任何名称，**主按钮**、对应的快捷键和 **Next! 宏**也会共享搜索进度。",
                }},
                { title = "WoW Forever", items = {
                    "如果缺少 **QuestieDB**，Next! 会在登录时显示自己的提示窗口。在**手柄模式**下，开始移动时窗口会自动关闭。",
                }},
            }},
        { version = "1.9.20", date = "2026年12月24日", sections = {
                { title = "我的目标", items = {
                    "将**我的目标**纳入搜索后，你可以用**主按钮**、对应的快捷键或 **Next! 宏**再次选中已保存的友方 NPC。",
                    "如果按一次无法搜索完整个列表，**主按钮**会先查找任务目标，再查找已保存的目标。要只搜索自己的列表，请在**按钮与按钮栏**中启用**我的目标**按钮。",
                    "移动时若未找到目标，下次按键会继续搜索长列表中剩余的名字。",
                }},
            }},
        { version = "1.9.19", date = "2026年12月23日", sections = {
                { title = "选择目标", items = {
                    "**新增 – WoW Forever 路线导航。** 启用 **Shortest Path Forever** 和 **QuestieDB** 后，在非战斗状态下**按住 Shift 并单击左键**选择任务目标或**我的目标**中的名字，即可导航至最近的已知刷新点。如果只知道一个刷新点，即使它位于其他大陆，也可以导航。鼠标提示会显示两种点击操作。",
                    "**新增 – 展开方向。** 横向动作条可选择**向下**展开目标选择器。纵向动作条可选择**向左**或**向右**展开，也可让 Next! 自动选择空间较大的一侧。**箭头**会显示在按钮朝向展开方向的一侧，选择器在屏幕边缘换边时，箭头也会跟着移动。**Bartender4** 同样适用。",
                    "现在可以在**我的目标**中保存并选中友方 NPC，不会对其发起攻击。",
                    "关闭**目标选择器**后，移动时只更新目标顺序。如果当前关注的任务没有变化，更新路径点时不再重新读取任务日志。",
                }},
                { title = "Questie", items = {
                    "移动 Questie 任务追踪框时，**Next! 图标**会跟随对应的任务一起移动。拖动边框缩小窗口时，放不下的图标会立即隐藏，无需松开鼠标。",
                }},
            }},
        { version = "1.9.18", date = "2026年12月22日", sections = {
                { title = "Questie", items = {
                    "**Next! 图标**会随 Questie 按钮的大小调整，滚动列表时会与任务同步移动。缩小或隐藏任务追踪框时，超出显示范围的图标会立即消失。",
                }},
                { title = "反馈", items = {
                    "**复制诊断信息**会选中用于反馈表单的文本。按 **Ctrl+C** 或 **Cmd+C** 复制。联系技术支持时请选择**完整报告**。",
                }},
            }},
        { version = "1.9.17", date = "2026年12月21日", sections = {
                { title = "RareScanner", items = {
                    "在 WoW Forever 中，**区域搜索**现在也会参考世界地图上的 RareScanner 图标，优先选中离你较近的稀有怪。",
                    "移除标记后，只搜索已标记的稀有怪时就不会再选中它。区域搜索会记住它的已知位置，直到你退出登录或重新加载界面。",
                }},
                { title = "WoW-Pro", items = {
                    "如果 Next! 无法读取当前的指南步骤，**主按钮**的提示就会暂时从启用的模块列表中隐藏 WoW-Pro。",
                }},
            }},
        { version = "1.9.16", date = "2026年12月20日", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever 中的**稀有怪目标搜索**已恢复对 RareScanner 1.60.1.24的支持。Next! 使用标记位置和 QuestieDB 按距离排列目标，切换区域时无需绘制刷新区域。你保存的设置会重新生效。",
                }},
                { title = "WoW-Pro", items = {
                    "**新增 – WoW Forever。** 如果 QuestieDB 能识别升级指南当前的目标，主按钮、对应的快捷键和 Next! 宏都会将其纳入搜索。可在模块中关闭**跟随 WoW-Pro 目标**。",
                }},
                { title = "OpenXP", items = {
                    "**新增 – WoW Forever。** 主按钮、对应的快捷键和 Next! 宏会搜索 OpenXP 2.1.3 或更高版本提供的目标。暂停指南后，这些目标会从搜索中移除。可在模块中关闭**跟随 OpenXP 目标**。",
                }},
                { title = "更新说明", items = {
                    "**新增** – 点击最新版本下方的问题，了解在哪里可以查看其他插件的更新说明。",
                }},
            }},
        { version = "1.9.15", date = "2026年12月19日", sections = {
                { title = "RareScanner", items = {
                    "在 WoW Forever 中，如果 RareScanner 使用 1.60.1.24 版引入的刷新区域显示功能，Next! 会暂时关闭并锁定“**启用稀有怪目标搜索**”，以减少切换区域时的卡顿。你的设置会保留。",
                }},
            }},
        { version = "1.9.14", date = "2026年12月19日", sections = {
                { title = "性能", items = {
                    "切换区域或子区域时，Next! 需要重新计算的目标更少。若 QuestieDB 缺少刷新点信息，Next! 只会重新查询受影响的 NPC。",
                }},
            }},
        { version = "1.9.13", date = "2026年12月16日", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "请单独将 **QuestieDB** 更新至 **1.1.15**，以便 Next! 显示任务 92745 修正后的两个目标。",
                }},
            }},
        { version = "1.9.12", date = "2026年12月16日", sections = {
                { title = "宏", items = {
                    "动作条上的 **Next! 宏**不再使用 **/run**。使用该宏时无需再确认暴雪的脚本警告。",
                }},
            }},
        { version = "1.9.11", date = "2026年12月15日", sections = {
                { title = "手柄 · WoW Forever", items = {
                    "使用手柄触发 **Next! 宏**时，即使隐藏了姓名板，也能再次选中你正面对的任务 NPC。",
                }},
            }},
        { version = "1.9.10", date = "2026年12月15日", sections = {
                { title = "手柄 · WoW Forever", items = {
                    "**新增** – **Next! 新手教程**现已支持手柄。输入 **/qt intro**，Mrrml 会教你如何通过按键或宏使用 Next!，以及如何打开目标选择器。",
                }},
                { title = "宏", items = {
                    "非战斗状态下，**Next! 宏**、主按钮和对应的快捷键会按相同顺序搜索目标。如果没有找到目标，可以用这三种方式中的任意一种接着搜索。",
                }},
            }},
        { version = "1.9.9", date = "2026年12月14日", sections = {
                { title = "宏", items = {
                    "修改宏后，即使 WoW 暂时无法按名称找到该宏，**Next!** 的宏也会继续更新目标。",
                    "先输入 **/qt macro off**，再输入 **/qt macro**，即使 WoW 延迟确认更改且目标未变，宏也能恢复工作。",
                }},
                { title = "目标搜索", items = {
                    "区域名称尚未加载时，本地搜索会暂时保留可能位于当前区域的任务目标。Next! 会重新检查，并从本地搜索中移除确认位于其他区域的目标。",
                }},
                { title = "Addon Gazette", items = {
                    "在 **Addon Gazette 1.1.1** 中，你可以按新类别筛选 Next! 的更新说明。新导入的条目会在所有语言下显示正确的发布日期。",
                }},
            }},
        { version = "1.9.8", date = "2026年12月13日", sections = {
                { title = "宏", items = {
                    "即使 WoW 延迟确认更改，**我的目标**、**ItemTree** 和 **Next! Rares** 的宏也会持续更新。未找到目标时，搜索会跳过过长的名称并继续。",
                    "**重置宏**后，聊天窗口会分别列出已创建和等待确认的宏。",
                }},
                { title = "目标搜索", items = {
                    "任务加载延迟时，会保留**焦点**、已记住的名称和上次确认的目标。",
                    "切换区域后，其他区域的目标仍会显示在总览中，但不会参与本地搜索。Next! 会重新请求缺失的位置信息。",
                    "**ItemTree** 能识别仅在带重音字母或西里尔字母大小写上有差异的重复名称。",
                }},
                { title = "任务追踪器", items = {
                    "**任务追踪器**集成出错时，宏仍会更新。",
                    "移动或任务日志未发生变化时，Next! 减少了对隐藏列表和姓名板的不必要刷新。",
                }},
                { title = "更新说明", items = {
                    "拖动标题栏即可移动**更新说明**窗口。关闭选项后，窗口仍会保持打开。点击 **X** 即可关闭。",
                }},
            }},
        { version = "1.9.7", date = "2026年12月12日", sections = {
                { title = "宏", items = {
                    "**新增 – 目标选择器宏。** 非战斗状态下可用 **/qt picker** 打开列表。战斗中请使用打开目标选择器的快捷键。",
                    "使用 **/reload** 后，即使魔兽世界延迟加载宏数据，Next! 也会更新**动作条上已有的宏**。即使 WoW 延迟显示新文本，宏也会继续随任务变化而更新。",
                }},
                { title = "目标搜索", items = {
                    "列表较长时，**我的目标**中的条目不再挤占主按钮首次搜索中的任务目标。找到交任务的 NPC 后会保持选中。",
                    "同时搜索任务目标和个人目标时，只要顺序不变，移动几步后主按钮就会从上次的位置继续搜索。重复的名字不再影响任务目标的优先级。",
                }},
                { title = "RareScanner", items = {
                    "**区域搜索**会在几秒后重新获取缺失的刷新点。如果区域列表加载失败，你仍可选中手动标记的稀有怪。",
                    "可以立即选取**已标记的稀有怪**，Next! 会分批加载它们的刷新点。",
                }},
                { title = "任务追踪器", items = {
                    "焦点任务可以交付后，即使未启用 Queston Forever 集成，只要 Next! 能识别交任务的 NPC，按下 **选定焦点任务目标** 快捷键即可选中该 NPC。",
                    "在 **/qt intro** 中选择仅使用快捷键或宏时，**任务追踪器按钮**的设置将保持不变。",
                }},
                { title = "操作与诊断", items = {
                    "界面尚未加载完毕时松开**目标栏**，目标栏会保留上次的位置。",
                    "脱离战斗后，如果 Next! 确认同一目标仍然有效，**目标选择器**就能自动关闭。现在也可以在选择器打开前退出教程。",
                    "若绑定的**手柄按键**未生效，Next! 会发出提示。可使用 **/qt debug** 检查目标选择器和主按钮的按键绑定。",
                    "已移除实验性命令 **/qt macro position**，Next! 不再为该测试监听按键。",
                    "**诊断信息**可以区分已禁用的追踪器与战斗中隐藏的按钮。本地错误报告会在七天后或 WoW 客户端版本号变更时清除。",
                    "**新增 – Addon Gazette 1.0。** 归档中的更新说明会使用你在 Next! 中选择的语言。从 1.9.7 版起，你可以按类型筛选改动。",
                }},
            }},
        { version = "1.9.6", date = "2026年12月11日", sections = {
                { title = "宏", items = {
                    "使用**重置宏**后，聊天窗口会列出新建的宏。",
                    "打开**宏窗口**时，Next! 会暂缓更新自己的宏，让你可以继续编辑尚未保存的内容。 手动修改宏时，Next! 会提醒你先关闭宏编辑器。",
                    "如果**角色专用宏栏位**已满，Next! 会在有空位时继续设置。WoW 会弹出提示，告诉你如何在 Next! 设置中创建缺少的宏。保存第一个目标时会创建 **My Targets** 宏。",
                    "栏位不足时，重置宏会显示还需腾出多少个角色专用宏栏位。",
                }},
                { title = "目标选择器", items = {
                    "战斗期间，暴雪动作条上的 **Next! 宏箭头**会隐藏，脱离战斗后会重新显示在宏当前所在的位置。目标选择器的快捷键在战斗中仍可使用。",
                }},
                { title = "任务追踪器", items = {
                    "已启用的**任务追踪器集成**在**只用快捷键**模式下也会显示罗盘。",
                    "战斗中会隐藏 **Questie 任务追踪器中的指南针按钮**。战斗结束后，按钮会重新出现在当前可见的任务旁。",
                }},
                { title = "登录", items = {
                    "Next! 会在登录后读取任务日志。首次设置时，**主按钮**会保持隐藏，直到你在教程中选择显示方式或关闭邀请。",
                }},
                { title = "目标栏和任务窗口", items = {
                    "**目标栏锁**仅在按住 Shift 时检查鼠标位置。**任务窗口**仅在窗口可见且已启用透明模式时检查鼠标位置。",
                }},
            }},
        { version = "1.9.5", date = "2026年12月11日", sections = {
                { title = "宏", items = {
                    "登录或切换角色时，Next! 会等到 WoW 确认已进入游戏世界且暴雪设置已加载，再写入自己的**角色专用宏**。",
                }},
                { title = "兼容性", items = {
                    "Next! 支持 **QuestieDB 1.1.13**，也可以继续使用兼容的旧版本。",
                }},
            }},
        { version = "1.9.4", date = "2026年12月9日", sections = {
                { title = "语言", items = {
                    "**新增：七种界面语言。** Next! 现已支持**巴西葡萄牙语、意大利语、韩语、日语、繁体中文（台湾）、俄语和拉丁美洲西班牙语**。默认使用魔兽世界的语言，也可在**设置 → 常规 → 语言**中更改。",
                }},
                { title = "动作条宏", items = {
                    "**目标选择器箭头**现在也会显示在 **Bartender4** 动作条的 **Next!** 宏上。",
                }},
            }},
        { version = "1.9.3", date = "2026年12月7日", sections = {
                { title = "动作条宏", items = {
                    "用过的 **Next!** 宏无需重置即可在 **/qt intro** 中再次使用，并保留原有的动作条栏位。",
                }},
                { title = "Queston Forever", items = {
                    "**新增 Queston Forever 集成。** 在 Queston Forever 0.9.11 及更高版本中，两种追踪布局都会在支持的任务旁显示罗盘。左键选中任务怪物或交任务的 NPC，右键聚焦任务。战斗中隐藏罗盘。",
                }},
                { title = "设置", items = {
                    "**新增角色共享设置。** 同一魔兽账号和客户端上的角色共用 Next! 设置。更新后可选择采用某个角色的设置，也可稍后输入 **/qt share** 再选择。**我的目标**、角色宏和按键绑定保留各自原有的配置。",
                }},
                { title = "我的目标", items = {
                    "**新增批量导入目标。** 在**按名称添加到“我的目标” → 添加列表**中粘贴怪物名称，每行一个。新名称会按输入顺序追加到列表末尾。",
                    "**新增怪物名称建议。** 在**我的目标**中输入单个怪物名称时，最多会按字母顺序显示五个以输入内容开头的 QuestieDB 名称。点击建议即可填入名称。",
                    "**新增提示中的已保存目标列表。** **我的目标**按钮的提示会列出已保存的怪物。",
                }},
                { title = "反馈", items = {
                    "**新增复制诊断信息。** 选择**复制诊断信息**即可复制版本、设置和选取目标的状态，用于报告问题。",
                    "**复制诊断信息**使用与 WoW 兼容的格式，复制时可保留所有字段。",
                }},
                { title = "Target Tracker", items = {
                    "**全部目标**先显示**我的目标**，再显示当前区域和其他区域。批量导入提示保持可见。",
                }},
            }},
        { version = "1.9.2", date = "2026年12月7日", sections = {
                { title = "RareScanner", items = {
                    "使用 RareScanner Forever 1.60.1.18 时，**搜索区域内所有稀有怪**可再次填充稀有怪按钮的列表，即使世界地图已关闭。",
                }},
            }},
        { version = "1.9.1", date = "2026年12月4日", sections = {
                { title = "目标选择器", items = {
                    "**新增目标选择器。** 按快捷键即可在鼠标指针旁打开，也可以点击主按钮或暴雪动作条上 **Next!** 宏的金色三重箭头。",
                    "点击当前区域的任务即可选中符合条件的怪物。展开任务可选择具体怪物，也可以按名称搜索，或开启**包括其他区域**扩大范围。",
                    "列表会在非战斗状态下刷新。选中有效目标后会自动关闭。若未找到目标，或怪物的击杀归属已被其他玩家取得，列表会保持打开。战斗中可从已准备好的页面选择目标，搜索、编辑、翻页和自动关闭会在战斗结束后恢复。",
                    "在**按钮与按钮栏 → 选择目标**中，可分别关闭两个箭头和点击外部自动关闭的功能。三项默认都开启。",
                    "**修复。** WoW Forever 上的任务日志感叹号可以正常显示。即使登录时 WoW 加载了之前的 Next! 宏版本，宏上的箭头也会显示。",
                }},
                { title = "我的目标", items = {
                    "**新增个人目标列表。** 可按名称保存怪物、点击金色加号添加，或用快捷键保存当前目标。点击红色 × 即可移除条目。**搜索所有模块**默认也会搜索此列表。",
                    "**新增目标按钮和宏。** 可用独立按钮或角色专用宏 **My Targets** 选中已保存的怪物。**目标标记 → 我的目标**默认使用你偏好的团队标记。",
                }},
                { title = "经典 Target Tracker", items = {
                    "**新增附近任务目标筛选。** 点击追踪图标即可只显示附近的任务目标。每项任务的进度显示在行末。全部折叠或展开时也会包含**我的目标**。",
                }},
                { title = "Next! 入门介绍", items = {
                    "**新增目标选择器练习任务。** 输入 **/qt intro**，跟着 Mrrml 练习选择目标，再试用团队标记。支持信号的客户端也可以试用信号。只有选择**主按钮**时才会显示已启用模块的默认按钮。",
                }},
                { title = "目标栏", items = {
                    "**新增三种分隔线样式。** 可选**罗盘玫瑰**（默认）、**黄铜针**或**青铜链**。原有样式保留为 **Vanilla**。",
                    "**默认设置调整。** 按钮间距改为 **10 像素**，背景和青铜边框默认开启。分隔线仍默认显示。已有设置会保留。",
                }},
                { title = "DaylightUI", items = {
                    "**新增 DaylightUI 集成。** 在 WoW Forever 上，DaylightUI 2.6.1 或更新版本会在支持的任务旁显示 Next! 罗盘。左键选定怪物，右键聚焦任务。可在**按钮与按钮栏**中设置。",
                }},
                { title = "WoW Forever", items = {
                    "**修复。** **标点**现可在韩语版 WoW Forever 客户端使用原生目标标点。",
                }},
            }},
        { version = "1.9.0", date = "2026年12月3日", sections = {
                { title = "动作条宏", items = {
                    "**所有受支持的 WoW 客户端现已可用。** Next! 会为每个角色创建主宏 **Next!**。启用 ItemTree、RareScanner 或 SilverDragon 集成后，还会创建对应的 **ItemTree Mobs** 和 **Next! Rares**。从 **/macro** 将宏拖到动作条上即可使用。",
                    "在 **按钮与按钮栏 → 显示 → 重置宏** 中恢复 Next! 宏。",
                }},
                { title = "Next! 入门", items = {
                    "Mrrml 会演示如何把新宏拖到动作条上。输入 **/qt intro** 打开 **Next! 入门**。",
                }},
                { title = "Adventure Guide Forever", items = {
                    "**新增 Adventure Guide Forever 支持。** 开启**搜索所有模块**以搜索当前指南步骤的目标。任务给予者和交付目标需要 Forever 版 QuestieDB。",
                }},
                { title = "Target Tracker", items = {
                    "按怪物名称搜索任务，或使用快捷键显示和隐藏 **Target Tracker**。Next! 也会同步你在魔兽世界任务追踪器中聚焦的任务。",
                }},
                { title = "选项和显示", items = {
                    "**显示**和**模块**设有独立分区。恢复默认设置后，打开的 Next! 选项会立即刷新。",
                }},
                { title = "EllesmereUI", items = {
                    "**EllesmereUI 追踪器：** 在 Custom Quest Tracker 中折叠任务或区域时，Next 的目标按钮会立即消失，而不再短暂延迟。",
                }},
                { title = "Retail", items = {
                    "更新了对正式服 WoW 12.1.7 的兼容性。",
                }},
            }},
        { version = "1.8.7", date = "2026年11月30日", sections = {
                { title = "Guidelime", items = {
                    "**新增 WoW Forever 的 Guidelime 支持。** 主按钮及其快捷键现在也会搜索 Guidelime 当前步骤中的任务 NPC 和怪物。请在 Guidelime 中启用目标按钮。集成选项位于**按钮与按钮栏**。",
                }},
                { title = "RareScanner", items = {
                    "**正式服与经典怀旧服的 RareScanner 支持。** 在正式服、经典旧世、燃烧的远征怀旧服和熊猫人之谜怀旧服中，RareScanner 加载后会自动提供紫色目标按钮，用于搜索已标记的稀有怪或区域内已知的稀有怪。",
                }},
                { title = "OneMoreQuest", items = {
                    "**新增 OneMoreQuest 支持。** 在 WoW Forever 中，Next! 会在 OneMoreQuest 0.17.0 或更新版本的任务追踪器里为符合条件的任务显示罗盘。左键选中目标，右键聚焦任务。可在**按钮与按钮栏**中关闭集成。战斗中按钮会隐藏。",
                }},
            }},
        { version = "1.8.6", date = "2026年11月30日", sections = {
                { title = "任务追踪器", items = {
                    "**按区域分组**会优先显示当前区域。用 **−** 折叠所有可见区域，用 **+** 展开。在**高对比度**选项下可以调整任务文字和区域标题底板的不透明度。",
                    "Forever 使用原生搜索框和滚动条。在透明模式下，移开鼠标后，搜索、筛选和区域按钮会与眼睛图标一样再显示两秒。任务目标使用主按钮的罗盘图标。",
                    "任务列表标题为 **Next!**。设置按钮位于眼睛图标旁，**反馈**位于选项中。",
                    "**任务列表**分别统计当前区域的怪物和已知的区外怪物。鼠标悬停在任务上可查看区外怪物的名称。没有已知怪物时会显示红色提示。",
                }},
                { title = "入门", items = {
                    "首次启动或输入 **/qt intro** 时，**Next! 入门引导**会询问你是否需要简短介绍。选择**好，教教我**即可见到 Mrrml。",
                    "完成 Mrrml 的练习任务后，可以给自己试用**团队标记**，也可以在支持的客户端试用**信号**。你的选择会应用到主按钮和任务列表。",
                    "Mrrml 会在入门引导结束时移除练习标记。",
                }},
                { title = "选项", items = {
                    "在 WoW Forever 中，新增或改动的选项会显示发光的 **NEW** 标签。插件列表中的 **Next** 旁也会显示标签，直到你查看这些改动。",
                }},
            }},
        { version = "1.8.5", date = "2026年11月28日", sections = {
                { title = "入门", items = {
                    "**Next 入门引导**。Mrrml 帮助新玩家上手 Next。在插件选项中选择 **Next > 通用 > 入门引导 > 开始**，或输入 **/qt intro**。",
                }},
            }},
        { version = "1.8.4", date = "2026年11月27日", sections = {
                { title = "SilverDragon", items = {
                    "**新增 SilverDragon 支持！** 紫色按钮及其快捷键可选中你在 SilverDragon 世界地图上聚焦的稀有怪。**搜索区域内所有稀有怪**默认开启，会搜索当前区域的已知稀有怪。两个插件均可用时优先使用 RareScanner。 任一插件可用时，按钮会自动显示。",
                }},
                { title = "更新说明", items = {
                    "矮人和鱼人会在更新说明窗口里用对话气泡和你打招呼。",
                    "**启动时显示新的更新说明**默认关闭。你可以在更新说明窗口底部开启。",
                }},
                { title = "默认设置", items = {
                    "**自动启用模块**。兼容插件加载后，Next 会启用对应的集成并显示其目标按钮。手动关闭的模块会保持关闭。",
                    "任务窗口默认关闭。模块搜索、分隔线、按钮提示与取消目标音效静音默认开启。按钮间距为 0 像素。稀有怪按钮会在支持的客户端发送信号。",
                    "在 Forever 中，Next 的默认值按钮只重置 Next 选项。",
                }},
            }},
        { version = "1.8.3", date = "2026 年 11 月 26 日", sections = {
                { title = "FlareUI", items = {
                    "**新增：支持 FlareUI！** 在**按钮与按钮栏**中启用 **FlareUI 集成**，即可在 FlareUI 追踪器中受支持的任务旁显示 Next 目标按钮。左键选中目标，右键聚焦任务。需要在 Forever 中使用 FlareUI 7.0.17 或更新版本。战斗中隐藏按钮。",
                }},
                { title = "任务列表", items = {
                    "**任务按钮：** 再次点击会保留当前选中的存活任务目标。适用于 Next 任务列表，以及 Questie、EllesmereUI 和 FlareUI 中的按钮。",
                }},
                { title = "ItemTree", items = {
                    "**ItemTree 按钮**的鼠标提示会列出当前导入的所有怪物。",
                }},
                { title = "目标按钮栏", items = {
                    "**目标按钮栏**提示的标题现在均以 **Next** 开头。主按钮说明了搜索范围和移动按钮栏的方法。",
                }},
            }},
        { version = "1.8.2", date = "2026 年 11 月 25 日", sections = {
                { title = "Follow The Arrow", items = {
                    "**新功能：现已支持 Follow The Arrow！** 在**按钮与栏**中启用**跟随 Follow The Arrow 指南目标**。主按钮会读取 **FTA Target** 中当前指南步骤的目标，无需 QuestieDB。 请在 Follow The Arrow 中启用此宏。Follow The Arrow 的当前正式服版本不提供此宏。",
                    paragraph = "感谢 **EscapeKeyEscapee** 提议支持 Follow The Arrow！",
                }},
                { title = "Polestar", items = {
                    "未安装 QuestieDB 且 RestedXP 未提供目标时，**主按钮**会优先尝试选中 Polestar 的当前目标。",
                    "仅使用 Polestar 作为指南插件时，登录不再弹出缺少 QuestieDB 的提示。",
                    "**主按钮**现在也会搜索 Polestar 为收集物品或使用任务物品而指定的生物。",
                    "未安装 QuestieDB 时，任务窗口会提示如何在 Next 中启用 Polestar 目标搜索。",
                }},
                { title = "RareScanner", items = {
                    "**RareScanner 按钮**现在遵循**显示按钮提示**设置。",
                    "列表中只有一个稀有怪时，无论标记设置如何，紫色按钮都会清除已死亡的目标。",
                    "**区域搜索**会分批加载刷新点。目标名称可立即用于搜索。",
                }},
                { title = "性能", items = {
                    "姓名板变化不再触发整个任务日志的刷新。目标栏和任务追踪按钮会减少对未变化目标和设置的重复处理。",
                }},
            }},
        { version = "1.8.1", date = "2026 年 11 月 24 日", sections = {
                { title = "插件名称", items = {
                    "从 1.8.1 版起，插件更名为 **Next**。更新时会保留你的设置和按键绑定。",
                }},
            }},
        { version = "1.8.0", date = "2026 年 11 月 24 日", sections = {
                { title = "重大改进", items = {
                    "**合并目标搜索** — 主按钮同时搜索任务日志及已启用的 RestedXP、Polestar、ItemTree 和 RareScanner 来源。脱战后每次点击都会优先搜索坐标已知的附近目标，包括交任务的 NPC。蓝色按钮仅搜索 RestedXP 指南目标。",
                    "**搜索所有模块** 位于 **显示主按钮** 下方，默认启用。关闭后主按钮仅搜索任务日志目标。",
                    "**RareScanner 按钮** — 已选中稀有怪时也会更新距离排序，并在尝试下一组宏目标前检查附近可读取的姓名板。 即使站着不动，只要宏还能容纳另一个名字，每次点击也能重试最近的稀有怪。",
                }},
                { title = "目标标记", items = {
                    "**按按钮设置标记方式：** 在**目标标记**中，为每个目标按钮选择**团队标记**或**不标记**。WoW Forever 和正式服还可以选择**信号**。是否在聊天中显示信号由魔兽世界选项控制。",
                    paragraph = "感谢 **Caedis** 提出为目标添加信号提示的建议！",
                }},
                { title = "选项", items = {
                    "原生选项现在分为 **Quest Targets** 和**按钮与按钮栏**。可在**常规**中打开**更新说明**或**反馈**。缩进的选项在上级功能可用且启用后才能调整。",
                    "在**外观与位置**中启用**显示栏背景**，可在目标栏后显示魔兽世界的深色背景。 青铜边框略微加粗。",
                }},
                { title = "已知问题", items = {
                    "**WoW Forever 德语客户端的已知问题**：部分 NPC 的名称会因性别而异。QuestieDB 每个 NPC 只提供一种名称。如果缺少游戏中显示的名称，主按钮按名称搜索时可能会跳过该 NPC，例如“Diebin der Wüstenläufer”。",
                }},
            }},
        { version = "1.7.5", date = "2026年11月22日", sections = {
                { title = "Polestar", items = {
                    "**Polestar 指南目标：** 在 WoW Forever 中安装 Polestar 后，可在**按钮 → 目标按钮栏 → 跟随 Polestar 指南目标**启用默认关闭的选项。主按钮会搜索当前显示步骤中有名称的未完成目标；没有目标时会回退到任务搜索。战斗中的更改会在战斗结束后应用。如果同时启用且可使用 RestedXP，则优先使用 RestedXP。",
                    "对于收集目标，主按钮也会搜索备选 NPC 来源。再次点击时，已选中的有效友方 NPC 会保持为目标。",
                    paragraph = "感谢 **postblink** 提供 Polestar 集成！",
                }},
            }},
        { version = "1.7.4", date = "2026年11月21日", sections = {
                { title = "任务列表", items = {
                    "**任务列表**按任务日志中的区域名称排序并分组。非战斗状态下，点击区域标题可折叠或展开分组。设置按角色保存。",
                }},
                { title = "目标按钮栏", items = {
                    "**锁定按钮栏位置**可防止右键拖动时误移按钮栏。在**按钮 → 目标按钮栏**中启用此选项，或在非战斗状态下将鼠标移到按钮栏上，按住 **Shift** 并点击左上角的锁。",
                    paragraph = "感谢 **virtual_pip** 在 CurseForge 上提出这个建议！",
                }},
                { title = "更新说明窗口", items = {
                    "勾选右下角的**不再自动显示更新说明**，更新后就不会自动打开窗口。你可以在**选项 → 插件 → Quest Targets → 更新说明**中手动查看或恢复自动打开。",
                }},
                { title = "反馈", items = {
                    "**扫码说明**位于二维码上方，复制说明位于网址输入框正上方。",
                }},
            }},
        { version = "1.7.3", date = "2026年11月20日", sections = {
                { title = "选项", items = {
                    "修复了暴雪**社交设置**中的一个错误。",
                }},
            }},
        { version = "1.7.2", date = "2026年11月19日", sections = {
                { title = "RareScanner", items = {
                    "**优先搜索附近的稀有怪：** 紫色按钮会按 RareScanner 已知的最近刷新点距离，对已标记稀有怪和当前区域列表排序。",
                }},
                { title = "目标按钮栏", items = {
                    "**每次点击都读取当前位置：** 在战斗之外，只有点击目标按钮或按下快捷键时，才会读取你的位置并按距离搜索。如果你移动过，搜索会从更新后的列表开头开始。留在原地时，再次点击会继续搜索后续的名字。",
                }},
            }},
        { version = "1.7.1", date = "2026年11月19日", sections = {
                { title = "RareScanner", items = {
                    "**保留目标：** 再次点击紫色按钮或按下其快捷键时，已选中的存活稀有怪只要仍在搜索列表中，就会保持选中。",
                }},
                { title = "目标按钮栏", items = {
                    "**独立搜索：** 红色主按钮搜索任务目标，启用 RestedXP 集成后也会搜索当前指南步骤的目标。蓝色 RestedXP、黄色 ItemTree 和紫色 RareScanner 按钮各自使用自己的搜索列表。",
                }},
            }},
        { version = "1.7.0", date = "2026年11月19日", sections = {
                { title = "RareScanner", items = {
                    "**WoW Forever：** 搜索功能需要启用 RareScanner 插件。它仅在非战斗状态下可用，并受 WoW 的选定目标距离限制。",
                    "**世界地图：** 左键点击稀有 NPC 进行标记，再点击目标按钮栏中紫色的 **RareScanner 按钮**，即可搜索所有已标记的稀有怪。鼠标提示会列出目标。",
                    "**RareScanner 宏：** 根据名字的长度，宏通常**每次点击可搜索 2–4 只稀有怪**。如果列表中还有其他稀有怪，请再次点击以继续搜索。",
                    "**显示 RareScanner 按钮：** 可在 **按钮 → 目标按钮栏** 设置中隐藏罗盘。按钮默认显示，没有可搜索的目标时会变灰。战斗中按钮保持可见，搜索功能暂时停用。",
                    "**选定 RareScanner 稀有怪：** 在 **快捷键** 中可为紫色按钮设置两个按键。每次按键的效果与左键点击相同。",
                    "**搜索当前区域的所有稀有怪：** 在 **按钮 → 目标按钮栏** 设置中启用后，可搜索 RareScanner 在当前区域列出的所有稀有怪，包括未标记的稀有怪。切换区域时列表会更新，并包含 RareScanner 已收录的当前地下城稀有怪。此选项默认关闭。",
                    "**小地图：** 左键点击稀有怪的 RareScanner 图标即可搜索它。**雷达波纹**表示已收到点击。如果第一次点击被小地图处理，再点一次即可尝试选定目标。",
                }},
                { title = "目标按钮栏", items = {
                    "**目标按钮栏：** 在 **按钮 → 目标按钮栏** 设置中，可以将 **按钮排列** 设为横向或纵向，并将 **按钮间距** 调整为 0–32 像素。启用 **显示青铜边框** 后，整条按钮栏会显示一圈参考 FlareUI 单位框体样式的斜角青铜边框。默认横向排列，间距为 4 像素，边框关闭。",
                    "**显示分隔线：** 可独立于青铜边框开启或关闭带星形端点的金银渐变分隔线。按钮栏纵向排列时，分隔线会随之旋转。",
                    "**现代任务罗盘：** 经典文字按钮及其宽度、高度和文字设置已移除。更新后，经典按钮会在原位置自动切换为罗盘。可在 **按钮 → 目标按钮栏 → 按钮大小** 中调整大小。",
                }},
                { title = "更新说明窗口", items = {
                    "**更新说明：** 首次登录新版本时，每个账号会自动打开一次版本记录，窗口会保持打开，直到你关闭它。也可通过 **选项 → 插件 → Quest Targets → 更新说明** 随时打开。内容使用插件当前选定的语言。",
                }},
            }},
        { version = "1.6.1", date = "2026年11月15日", sections = {
                { title = "新增", items = {
                    "**EllesmereUI：** 在 Forever 上，Custom Quest Tracker 会显示目标按钮。左键搜索目标，右键聚焦任务。",
                    "**反馈：** 在反馈窗口中扫描二维码即可打开表单。",
                }},
                { title = "改进", items = {
                    "在游戏窗口内任意位置，都可以用鼠标按键、滚轮或组合键设置目标快捷键。",
                    "Questie 和 EllesmereUI 的按钮间距可分别在 **按钮** 设置中调整。",
                    "取消选定目标时播放的声音可以静音。",
                }},
            }},
        { version = "1.6.0", date = "2026年11月10日", sections = {
                { title = "新增", items = {
                    "**ItemTree 集成：** 单独安装并启用 ItemTree。打开材料的 **Sources** 视图，必要时展开 **Show more**，再点击 **Import mobs**。Quest Targets 会导入掉落该材料的敌人。",
                    "**ItemTree 目标搜索：** 在 **按钮 → 显示 ItemTree 按钮** 中启用黄色罗盘，或在快捷键设置中为 **Target ItemTree mobs** 绑定按键。如果未找到目标，再点一次可尝试搜索其他名字。",
                    "**动作条宏：** 如果有空闲宏槽位，导入时会创建角色宏 **ItemTree Mobs**。可将它从宏窗口拖到动作条。没有空闲宏槽位时，目标按钮和快捷键仍可使用。",
                    "**目标按钮栏**包括红色主按钮、蓝色 RestedXP 按钮和黄色 ItemTree 按钮。",
                }},
                { title = "改进", items = {
                    "三个按钮可一起移动和缩放，也可单独选择显示哪些按钮。",
                    "ItemTree 搜索会优先考虑当前区域内的目标，并参考已知刷新点。",
                }},
            }},
        { version = "1.5.1", date = "2026年11月3日", sections = {
                { title = "新增", items = {
                    "拖动任务窗口的 **右下角** 可调整大小。窗口大小和位置会保存。",
                    "可以关闭 Questie 的目标按钮或调整它们的间距。",
                }},
                { title = "改进", items = {
                    "**小地图按钮**与收纳小地图按钮的插件兼容得更好。",
                    "选项中会显示已安装的版本。新配置默认使用罗盘作为主按钮。",
                }},
            }},
        { version = "1.5.0", date = "2026年11月3日", sections = {
                { title = "改进", items = {
                    "同一个下载包支持 Classic Era、燃烧的远征怀旧服、熊猫人之谜怀旧服、Forever 和正式服。",
                    "Quest Targets 会为当前客户端选择对应的任务数据。需要 QuestieDB 的客户端须单独安装它。",
                }},
            }},
        { version = "1.4.2", date = "2026年11月3日", sections = {
                { title = "改进", items = {
                    "**QuestieDB** 可以单独下载和更新。正式服不需要它。",
                }},
            }},
        { version = "1.4.1", date = "2026年11月2日", sections = {
                { title = "改进", items = {
                    "WoW 的按键设置中，主按钮和焦点操作均显示两个快捷键槽位。覆盖已绑定的按键前会先询问确认。",
                    "登录后即可在插件选项中找到 Quest Targets。当前按钮样式不适用的控件会变灰。",
                }},
                { title = "修复", items = {
                    "在 WoW 按键设置中修改或清除的绑定，重载界面后仍会保留。",
                    "右键点击仅在非战斗状态下打开任务日志。地图和目标匹配更可靠。",
                }},
            }},
        { version = "1.4.0", date = "2026年10月30日", sections = {
                { title = "新增", items = {
                    "主按钮和焦点操作各有两个快捷键槽位，支持键盘和兼容手柄。",
                }},
                { title = "改进", items = {
                    "修改或清除一个绑定时会保留另一个。按 Esc 取消绑定操作。",
                }},
            }},
        { version = "1.3.0", date = "2026年10月29日", sections = {
                { title = "改进", items = {
                    "1.3.0 一并发布了在 1.2.9 中加入的主按钮位置设置和 QuestieDB 1.0.9。",
                }},
            }},
        { version = "1.2.9", date = "2026年10月28日", sections = {
                { title = "新增", items = {
                    "在选项中选择 **移动主按钮** 可显示拖拽手柄。确认后保存，按 Esc 取消，或重置以预览默认位置。",
                }},
                { title = "改进", items = {
                    "Classic 和 Forever 安装包当时包含各自对应的 QuestieDB 1.0.9。",
                }},
            }},
        { version = "1.2.8", date = "2026年10月16日", sections = {
                { title = "修复", items = {
                    "随安装包提供的 QuestieDB 1.0.6 恢复了与 Questie 12.1.0 的兼容性。",
                }},
            }},
        { version = "1.2.7", date = "2026年10月15日", sections = {
                { title = "新增", items = {
                    "使用 **/qt debug** 查看上一次目标搜索的详情。",
                }},
                { title = "修复", items = {
                    "更改插件选项后，WoW 的 **动作条**仍可正常使用。",
                }},
            }},
        { version = "1.2.6", date = "2026年10月12日", sections = {
                { title = "修复", items = {
                    "指南步骤中的任务目标列表缩短或变空时，主按钮和 RestedXP 按钮仍可使用。",
                }},
            }},
        { version = "1.2.5", date = "2026年10月9日", sections = {
                { title = "新增", items = {
                    "在 Quest Targets 或 Questie 中右键点击任务图标可聚焦任务。专用快捷键只搜索该任务的目标。",
                    "精简的原生选项支持直接编辑主按钮文字。",
                }},
                { title = "改进", items = {
                    "Questie 的目标按钮会自动显示。RestedXP 使用当前指南步骤尚未完成的目标。",
                    "任务窗口、滚动和拖拽更可靠。已完成的目标会从搜索列表中移除。",
                }},
            }},
        { version = "1.2.4", date = "2026年10月4日", sections = {
                { title = "改进", items = {
                    "如果 RestedXP 没有合适的目标，搜索可以切换到未完成的任务。",
                    "只要没有可见的合适替代目标，重复点击就会保留当前有效目标。",
                }},
            }},
        { version = "1.2.3", date = "2026年10月3日", sections = {
                { title = "新增", items = {
                    "RestedXP 可以在接任务前搜索指南中明确点名的任务发布者。",
                    "新增对燃烧的远征怀旧服和熊猫人之谜怀旧服的支持。",
                }},
                { title = "改进", items = {
                    "Quest Targets 位于插件列表中的任务类别。在 Classic Era 上，Questie 的目标按钮使用罗盘图标。",
                }},
            }},
        { version = "1.2.2", date = "2026年10月3日", sections = {
                { title = "新增", items = {
                    "可选的 RestedXP 集成会搜索当前指南步骤的目标。RestedXP 旁会出现 Quest Targets 按钮。",
                }},
            }},
        { version = "1.2.1", date = "2026年10月2日", sections = {
                { title = "新增", items = {
                    "Questie 任务追踪器中的每个任务旁可显示一个目标按钮。",
                }},
                { title = "改进", items = {
                    "更新了 Forever 界面支持和主按钮大小，并为小地图按钮加入 WoW 原生边框。",
                    "鼠标悬停在透明任务窗口上时会显示拖动手柄和切换开关。选项与反馈按钮并排显示。",
                }},
            }},
        { version = "1.2.0", date = "2026年9月30日", sections = {
                { title = "新增", items = {
                    "支持 **正式服 12.1**。Quest Targets 可直接读取当前任务日志和可见姓名板，无需 QuestieDB。",
                }},
                { title = "修复", items = {
                    "无法读取任务日志时会显示提示，避免窗口看起来只是一个空列表。",
                }},
            }},
        { version = "1.1.0", date = "2026年9月28日", sections = {
                { title = "新增", items = {
                    "**透明模式**只显示任务列表。点击眼睛图标即可切换，图标会在片刻后消失。",
                }},
                { title = "改进", items = {
                    "关闭按钮和滚动条已适配新布局。",
                }},
            }},
        { version = "1.0.22", date = "2026年9月28日", sections = {
                { title = "改进", items = {
                    "更新了 QuestieDB 数据接入。公开下载的插件仍使用另行安装的对应数据插件。",
                }},
            }},
        { version = "1.0.16", date = "2026年9月27日", sections = {
                { title = "新增", items = {
                    "**反馈按钮**会打开一个可复制的链接，用于提交错误报告或建议，无需 GitHub 账号。",
                }},
            }},
        { version = "1.0.15", date = "2026年9月27日", sections = {
                { title = "改进", items = {
                    "**鼠标滚轮和滚动条**取代翻页箭头。可用选项中的滑块调整任务窗口大小。",
                    "简化了鼠标提示，为快捷键添加独立区域，并更新了六种语言的文字。",
                }},
            }},
        { version = "1.0.13", date = "2026年9月25日", sections = {
                { title = "改进", items = {
                    "缺少 QuestieDB 时，提示会指向适用于 Classic Era 或 Forever 的安装包。可在窗口中选中链接进行复制。",
                }},
            }},
        { version = "1.0.12", date = "2026年9月25日", sections = {
                { title = "新增", items = {
                    "在 Forever 测试版之外，新增对 **WoW Classic Era** 1.15.9 的支持。",
                }},
                { title = "修复", items = {
                    "能够正确读取 Classic 任务、追踪和完成状态，并通过右键打开任务日志。保留 Classic 的刷新坐标。",
                }},
            }},
        { version = "1.0.11", date = "2026年9月25日", sections = {
                { title = "新增", items = {
                    "这是有记录的首个 Forever 测试版。每个任务的按钮与 **主按钮**可查找未完成任务所需的怪物或可交任务的 NPC。",
                    "QuestieDB 可补充击杀任务目标、共用击杀目标和掉落所需物品的敌人。可读取的姓名板也能提供更多匹配目标。",
                    "任务列表显示进度，可筛选追踪中的任务，右键打开任务日志。/qt 可打开或关闭窗口。",
                    "可在 WoW 选项中设置目标标记、快捷键、鼠标提示和六种语言。",
                    "任务罗盘会显示在小地图上，也可作为可移动的主按钮使用。经典样式支持自定义按钮文字。",
                }},
            }},
    },
    ptBR = {
        { version = "1.9.24", date = "Prévia", sections = {
                { title = "Privacidade", items = {
                    "Fechar **Copiar diagnóstico** limpa o relatório da janela. As opções de marcação explicam o que seu grupo pode ver.",
                }},
            }},
        { version = "1.9.23", date = "30 de dezembro de 2026", sections = {
                { title = "Aviso sobre o Next! 2.0", items = {
                    "**Última atualização da série 1.x.** Nada muda hoje. O anúncio aparece uma vez por conta, mesmo com as notas automáticas desativadas.",
                    "Use **/qt 2.0** para consultar os plugins opcionais dos seus addons ativos. Na próxima atualização, você precisará de **Next! e Next! Connect**.",
                }},
                { title = "Configurações", items = {
                    "No **modo de controle**, use as **barras deslizantes** para ajustar as opções. Assim você evita abrir um menu que podia bloquear os comandos.",
                }},
            }},
        { version = "1.9.22", date = "28 de dezembro de 2026", sections = {
                { title = "Busca de alvos", items = {
                    "Se a busca não encontrar um alvo de missão ou guia, o **botão principal**, o atalho dele e a **macro do Next!** tentam de novo quando a placa de identificação do alvo aparece. A busca pelos outros alvos continua enquanto você se move.",
                }},
            }},
        { version = "1.9.21", date = "27 de dezembro de 2026", sections = {
                { title = "Busca de alvos", items = {
                    "Se o Next! não encontrar um alvo enquanto você se move, a próxima tentativa procura outros alvos de missões e guias. O **botão principal**, o atalho dele e a **macro do Next!** compartilham o progresso da busca mesmo quando **Meus alvos** não acrescenta nomes.",
                }},
                { title = "WoW Forever", items = {
                    "Se o **QuestieDB** estiver ausente, o Next! exibe um aviso próprio ao entrar no jogo. No **modo de controle**, o aviso se fecha assim que você começa a se mover.",
                }},
            }},
        { version = "1.9.20", date = "24 de dezembro de 2026", sections = {
                { title = "Meus alvos", items = {
                    "Ao incluir **Meus alvos** na busca, você pode voltar a selecionar PNJs amigáveis salvos com o **botão principal**, o atalho dele ou a **macro do Next!**.",
                    "Se um toque não for suficiente para percorrer a lista, o **botão principal** dá prioridade aos alvos de missão sobre os alvos salvos. Para buscar apenas na sua lista, ative o botão **Meus alvos** em **Botões e barra**.",
                    "Se nenhum alvo for encontrado enquanto você se move, o próximo toque continua a busca pelos nomes restantes, mesmo em listas longas.",
                }},
            }},
        { version = "1.9.19", date = "23 de dezembro de 2026", sections = {
                { title = "Seletor de alvos", items = {
                    "**Novo – Rotas no WoW Forever.** Com **Shortest Path Forever** e **QuestieDB** ativos, use **Shift + clique esquerdo** fora de combate em um alvo de missão ou em um nome de **Meus alvos**. Você verá a rota até o local de surgimento conhecido mais próximo, mesmo em outro continente se só houver um. A dica mostra as duas ações.",
                    "**Novo – Direção de abertura.** Você pode abrir o seletor **abaixo** de uma barra horizontal. Em barras verticais, escolha **esquerda** ou **direita** ou deixe o Next! escolher o lado com mais espaço. A **seta** fica no lado do botão em que o seletor se abre e acompanha a mudança de lado na borda da tela. Também funciona com o **Bartender4**.",
                    "Agora você pode salvar e selecionar PNJs amigáveis em **Meus alvos** sem atacá-los.",
                    "Com o **seletor de alvos** fechado, mover-se só atualiza a ordem dos alvos. Se a missão em foco continuar a mesma, mudanças de ponto de passagem não provocam mais uma nova leitura do registro de missões.",
                }},
                { title = "Questie", items = {
                    "Os **ícones do Next!** ficam ao lado das respectivas missões quando você move o rastreador do Questie. Ao arrastar a borda para diminuir o rastreador, os ícones somem assim que deixam de caber.",
                }},
            }},
        { version = "1.9.18", date = "22 de dezembro de 2026", sections = {
                { title = "Questie", items = {
                    "Os **ícones do Next!** se ajustam ao tamanho dos botões do Questie e acompanham as missões ao rolar a lista. Ao reduzir ou ocultar o rastreador, os ícones que ficam fora da área visível desaparecem na hora.",
                }},
                { title = "Feedback", items = {
                    "**Copiar diagnóstico** seleciona o texto para o formulário de feedback. Copie com **Ctrl+C** ou **Cmd+C**. Para o suporte, escolha **Relatório completo**.",
                }},
            }},
        { version = "1.9.17", date = "21 de dezembro de 2026", sections = {
                { title = "RareScanner", items = {
                    "No WoW Forever, a **busca por zona** também usa os ícones do RareScanner no mapa-múndi para dar prioridade aos raros mais próximos de você.",
                    "Ao remover uma marcação, o raro sai imediatamente da busca exclusiva por raros marcados. A busca por zona lembra os locais conhecidos até você se desconectar ou recarregar a interface.",
                }},
                { title = "WoW-Pro", items = {
                    "Se o Next! não conseguir ler a etapa atual do guia, o **botão principal** deixa de exibir o WoW-Pro entre os módulos ativos até que a leitura volte a funcionar.",
                }},
            }},
        { version = "1.9.16", date = "20 de dezembro de 2026", sections = {
                { title = "RareScanner", items = {
                    "A **seleção de alvos raros** voltou a funcionar com o RareScanner 1.60.1.24 no WoW Forever. O Next! usa as marcações e o QuestieDB para ordenar os alvos por distância sem desenhar áreas de surgimento ao mudar de zona. Sua preferência salva volta a valer.",
                }},
                { title = "WoW-Pro", items = {
                    "**Novo – WoW Forever.** O botão principal, seu atalho e a macro do Next! incluem o alvo atual do guia de nivelamento quando o QuestieDB o identifica. Você pode desativar **Seguir alvos do WoW-Pro** em Módulos.",
                }},
                { title = "OpenXP", items = {
                    "**Novo – WoW Forever.** O botão principal, seu atalho e a macro do Next! incluem os alvos do OpenXP 2.1.3 ou posterior. Pausar o guia remove seus alvos. Você pode desativar **Seguir alvos do OpenXP** em Módulos.",
                }},
                { title = "Notas de atualização", items = {
                    "**Novo** – Clique na pergunta abaixo da versão mais recente para saber onde ler as novidades de outros addons.",
                }},
            }},
        { version = "1.9.15", date = "19 de dezembro de 2026", sections = {
                { title = "RareScanner", items = {
                    "No WoW Forever, o Next! desativa e bloqueia temporariamente a opção **Ativar seleção de alvos raros** quando o RareScanner usa as áreas de surgimento introduzidas na versão 1.60.1.24. Isso ajuda a evitar travamentos ao mudar de zona. Sua preferência continua salva.",
                }},
            }},
        { version = "1.9.14", date = "19 de dezembro de 2026", sections = {
                { title = "Desempenho", items = {
                    "O Next! recalcula menos alvos ao mudar de zona ou subzona. Se faltarem pontos de surgimento no QuestieDB, apenas os PNJs afetados serão consultados novamente.",
                }},
            }},
        { version = "1.9.13", date = "16 de dezembro de 2026", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Atualize o **QuestieDB** separadamente para a versão **1.1.15** para que o Next! possa mostrar os dois objetivos corrigidos da missão 92745.",
                }},
            }},
        { version = "1.9.12", date = "16 de dezembro de 2026", sections = {
                { title = "Macros", items = {
                    "A **macro do Next!** na barra de ações não usa mais **/run**. Você pode usá-la sem aceitar o aviso da Blizzard sobre scripts.",
                }},
            }},
        { version = "1.9.11", date = "15 de dezembro de 2026", sections = {
                { title = "Controle · WoW Forever", items = {
                    "Com a **macro do Next!** no controle, você volta a poder selecionar o PNJ de missão para o qual está olhando, mesmo com as placas de identificação ocultas.",
                }},
            }},
        { version = "1.9.10", date = "15 de dezembro de 2026", sections = {
                { title = "Controle · WoW Forever", items = {
                    "**Novo** – A **introdução do Next!** agora é compatível com controles. Digite **/qt intro** e Mrrml vai mostrar como usar o Next! com um botão ou uma macro e abrir o seletor de alvos.",
                }},
                { title = "Macros", items = {
                    "Fora de combate, a **macro do Next!**, o botão principal e o atalho dele procuram alvos na mesma ordem. Se nenhum alvo for encontrado, você pode retomar a busca de onde parou com qualquer uma das três opções.",
                }},
            }},
        { version = "1.9.9", date = "14 de dezembro de 2026", sections = {
                { title = "Macros", items = {
                    "As macros do **Next!** continuam atualizando os alvos mesmo que o WoW demore a encontrar uma macro pelo nome após uma alteração.",
                    "Ao usar **/qt macro off** e depois **/qt macro**, a macro volta a funcionar mesmo que o WoW demore a confirmar a alteração e o alvo continue o mesmo.",
                }},
                { title = "Busca de alvos", items = {
                    "Se faltarem nomes de áreas, a busca local mantém os alvos de missão que podem estar na área atual. O Next! verifica as áreas novamente e exclui da busca local os alvos confirmados em outras áreas.",
                }},
                { title = "Addon Gazette", items = {
                    "No **Addon Gazette 1.1.1**, você pode filtrar as notas de atualização do Next! pelas novas categorias. As entradas recém-importadas mostram a data de lançamento correta em todos os idiomas.",
                }},
            }},
        { version = "1.9.8", date = "13 de dezembro de 2026", sections = {
                { title = "Macros", items = {
                    "**Meus alvos**, **ItemTree** e **Next! Rares** atualizam as macros mesmo quando o WoW demora para confirmar as mudanças. Após uma tentativa sem sucesso, a busca pula nomes longos demais.",
                    "**Restaurar macros** mostra separadamente no bate-papo as macros criadas e as que aguardam confirmação.",
                }},
                { title = "Busca de alvos", items = {
                    "Se uma missão demorar para carregar, o **foco**, os nomes aprendidos e os últimos alvos conhecidos serão mantidos.",
                    "Ao mudar de área, os alvos de outras áreas continuam na lista e ficam fora da busca local. O Next! consulta novamente os locais que faltam.",
                    "O **ItemTree** reconhece nomes duplicados mesmo com diferenças entre maiúsculas e minúsculas em letras acentuadas ou cirílicas.",
                }},
                { title = "Rastreador de missões", items = {
                    "Erros na integração do **rastreador de missões** não interrompem mais as atualizações de macros.",
                    "O Next! atualiza as listas ocultas e as placas de identificação com menos frequência durante o movimento ou quando o registro de missões permanece igual.",
                }},
                { title = "Notas da atualização", items = {
                    "Arraste a janela de **Notas da atualização** pela barra de título. Ela continua aberta quando você fecha as opções. Clique no **X** para fechá-la.",
                }},
            }},
        { version = "1.9.7", date = "12 de dezembro de 2026", sections = {
                { title = "Macros", items = {
                    "**Novo – Macro do seletor de alvos.** Use **/qt picker** para abrir a lista fora de combate. Em combate, use o atalho do seletor de alvos.",
                    "Após **/reload**, o Next! atualiza a **macro na barra de ações** mesmo que o WoW demore para carregar os dados das macros. Se o WoW demorar para exibir o novo texto, a macro continuará sendo atualizada conforme as missões mudarem.",
                }},
                { title = "Busca de alvos", items = {
                    "Em listas longas, os nomes em **Meus alvos** não ocupam mais o lugar dos objetivos de missão na primeira busca do botão principal. O PNJ de entrega encontrado permanece selecionado.",
                    "Ao buscar alvos pessoais e objetivos de missão juntos, o botão principal retoma a busca após alguns passos se a ordem continuar igual. Nomes repetidos não alteram mais a prioridade dos objetivos de missão.",
                }},
                { title = "RareScanner", items = {
                    "A **busca por zona** tenta obter novamente os pontos de surgimento ausentes após alguns segundos. Se a lista da zona não carregar, você ainda pode selecionar os raros marcados manualmente.",
                    "Você pode selecionar os **raros marcados** imediatamente enquanto o Next! carrega os pontos de surgimento em pequenos grupos.",
                }},
                { title = "Rastreador de missões", items = {
                    "Quando a missão em foco estiver pronta para entrega, **Selecionar alvo da missão em foco** selecionará o PNJ de entrega se o Next! conseguir identificá-lo, mesmo sem a integração com o Queston Forever.",
                    "Ao escolher apenas teclas de atalho ou a macro em **/qt intro**, suas configurações dos **botões do rastreador de missões** são mantidas.",
                }},
                { title = "Controles e diagnóstico", items = {
                    "A **barra de alvos** mantém a última posição se você a soltar enquanto a interface carrega.",
                    "O **seletor de alvos** pode fechar após o combate se o Next! confirmar que o mesmo alvo continua válido. Também é possível sair do tutorial antes de abrir o seletor.",
                    "O Next! avisa se um **botão do controle** ficar inativo após a atribuição. Use **/qt debug** para conferir os atalhos do seletor e do botão principal.",
                    "O comando experimental **/qt macro position** foi removido. O Next! não monitora mais o teclado para esse teste.",
                    "O **diagnóstico** diferencia rastreadores desativados de botões ocultos em combate. Os relatórios locais expiram após sete dias ou quando a compilação do WoW muda.",
                    "**Novidade – Addon Gazette 1.0.** O arquivo exibe as notas de atualização no idioma que você escolheu no Next! A partir da versão 1.9.7, você pode filtrar as mudanças por tipo.",
                }},
            }},
        { version = "1.9.6", date = "11 de dezembro de 2026", sections = {
                { title = "Macros", items = {
                    "**Restaurar macros** lista no bate-papo as macros que foram criadas.",
                    "O Next! adia a atualização das próprias macros enquanto a **janela de macros** está aberta, para você continuar editando seu rascunho. Ao alterar macros manualmente, o Next! lembra você de fechar o editor primeiro.",
                    "Se todos os **espaços de macros do personagem** estiverem ocupados, o Next! retoma a configuração quando um deles fica livre. Uma janela do WoW indica onde criar as macros que faltam nas opções do Next!. A macro **My Targets** é criada quando você salva o primeiro alvo.",
                    "Se faltar espaço, ao redefinir as macros você verá quantos espaços de macro de personagem ainda precisa liberar.",
                }},
                { title = "Seletor de alvos", items = {
                    "A **seta da macro do Next!** nas barras de ação da Blizzard fica oculta durante o combate e depois reaparece no espaço atual da macro. O atalho do seletor de alvos continua funcionando em combate.",
                }},
                { title = "Rastreador de missões", items = {
                    "As **integrações com rastreadores de missões** que você ativar exibem as bússolas também no modo **Só usar um atalho**.",
                    "As **bússolas do rastreador do Questie** ficam ocultas durante o combate. Ao sair de combate, elas reaparecem ao lado das missões visíveis.",
                }},
                { title = "Login", items = {
                    "O Next! lê o registro de missões após o login. Na configuração inicial, o **botão principal** fica oculto até você escolher uma opção de exibição no tutorial ou fechar o convite.",
                }},
                { title = "Barra de alvos e janela de missões", items = {
                    "O **cadeado da barra** verifica o cursor apenas enquanto a tecla Shift está pressionada. A **janela de missões** só o verifica quando está visível e a transparência está ativada.",
                }},
            }},
        { version = "1.9.5", date = "11 de dezembro de 2026", sections = {
                { title = "Macros", items = {
                    "Ao entrar no jogo ou trocar de personagem, o Next! espera o WoW confirmar a entrada no mundo e o carregamento das configurações da Blizzard antes de gravar suas **macros de personagem**.",
                }},
                { title = "Compatibilidade", items = {
                    "O Next! é compatível com o **QuestieDB 1.1.13**. Você pode continuar usando uma versão anterior compatível.",
                }},
            }},
        { version = "1.9.4", date = "9 de dezembro de 2026", sections = {
                { title = "Idiomas", items = {
                    "**Novo – Sete idiomas adicionais.** O Next! agora está disponível em **português (Brasil), italiano, coreano, japonês, chinês tradicional (Taiwan), russo e espanhol latino-americano**. Por padrão, o Next! usa o idioma do WoW. Para escolher outro, vá a **Configurações → Geral → Idioma**.",
                }},
                { title = "Macro da barra de ações", items = {
                    "A **seta do seletor de alvos** agora também aparece na macro **Next!** nas barras de ações do **Bartender4**.",
                }},
            }},
    },
    itIT = {
        { version = "1.9.24", date = "Anteprima", sections = {
                { title = "Privacy", items = {
                    "Quando chiudi **Copia diagnostica**, il rapporto viene cancellato dalla finestra. Le opzioni di contrassegno spiegano cosa vede il gruppo.",
                }},
            }},
        { version = "1.9.23", date = "30 dicembre 2026", sections = {
                { title = "Annuncio di Next! 2.0", items = {
                    "**Ultimo aggiornamento della serie 1.x.** Oggi non cambia nulla. L’annuncio appare una volta per account anche se le note automatiche sono disattivate.",
                    "Usa **/qt 2.0** per vedere i plugin facoltativi per i tuoi addon attivi. Dal prossimo aggiornamento serviranno **Next! e Next! Connect**.",
                }},
                { title = "Impostazioni", items = {
                    "In **modalità controller**, usa i **cursori** per modificare le opzioni. In questo modo eviti di aprire un menu che poteva bloccare i comandi.",
                }},
            }},
        { version = "1.9.22", date = "28 dicembre 2026", sections = {
                { title = "Ricerca dei bersagli", items = {
                    "Se la ricerca non trova un bersaglio di una missione o di una guida, il **pulsante principale**, la sua scorciatoia e la **macro di Next!** riprovano quando compare la sua barra del nome. La ricerca degli altri bersagli continua mentre ti muovi.",
                }},
            }},
        { version = "1.9.21", date = "27 dicembre 2026", sections = {
                { title = "Ricerca dei bersagli", items = {
                    "Se Next! non trova un bersaglio mentre ti muovi, al tentativo successivo cerca altri bersagli di missioni e guide. Il **pulsante principale**, la sua scorciatoia e la **macro di Next!** condividono i progressi della ricerca anche se **I miei bersagli** non aggiunge nomi.",
                }},
                { title = "WoW Forever", items = {
                    "Se manca **QuestieDB**, Next! mostra un proprio avviso quando accedi al gioco. In **modalità gamepad**, l’avviso si chiude appena inizi a muoverti.",
                }},
            }},
        { version = "1.9.20", date = "24 dicembre 2026", sections = {
                { title = "I miei bersagli", items = {
                    "Se includi **I miei bersagli** nella ricerca, puoi selezionare di nuovo i PNG amichevoli salvati con il **pulsante principale**, la sua scorciatoia o la **macro di Next!**.",
                    "Se una pressione non basta per scorrere tutta la lista, il **pulsante principale** dà la precedenza ai bersagli delle missioni rispetto a quelli salvati. Per cercare solo nella tua lista, attiva il pulsante **I miei bersagli** in **Pulsanti e barra**.",
                    "Se non trovi un bersaglio mentre ti muovi, alla pressione successiva la ricerca prosegue con i nomi rimanenti anche nelle liste lunghe.",
                }},
            }},
        { version = "1.9.19", date = "23 dicembre 2026", sections = {
                { title = "Selettore dei bersagli", items = {
                    "**Novità – Percorsi in WoW Forever.** Con **Shortest Path Forever** e **QuestieDB** attivi, usa **Maiusc + clic sinistro** fuori dal combattimento su un bersaglio di missione o un nome in **I miei bersagli**. Vedrai il percorso verso il punto di comparsa noto più vicino, anche su un altro continente se se ne conosce uno solo. Il suggerimento mostra entrambe le azioni.",
                    "**Novità – Direzione di apertura.** Puoi aprire il selettore **sotto** una barra orizzontale. Per le barre verticali scegli **sinistra** o **destra**, oppure lascia che Next! scelga il lato con più spazio. La **freccia** compare sul lato del pulsante in cui si apre il selettore e lo segue quando cambia lato al bordo dello schermo. Funziona anche con **Bartender4**.",
                    "Ora puoi salvare e selezionare PNG amichevoli in **I miei bersagli** senza attaccarli.",
                    "Con il **selettore dei bersagli** chiuso, il movimento aggiorna solo l’ordine dei bersagli. Se la missione selezionata resta la stessa, i cambi di punto di passaggio non fanno più rileggere il registro delle missioni.",
                }},
                { title = "Questie", items = {
                    "Le **icone di Next!** restano accanto alle rispettive missioni quando sposti il pannello di Questie. Se trascini il bordo per rimpicciolirlo, le icone scompaiono appena non c’è più spazio per mostrarle per intero.",
                }},
            }},
        { version = "1.9.18", date = "22 dicembre 2026", sections = {
                { title = "Questie", items = {
                    "Le **icone di Next!** si adattano alle dimensioni dei pulsanti di Questie e seguono le missioni mentre scorri la lista. Quando riduci o nascondi il pannello, le icone fuori dall’area visibile scompaiono subito.",
                }},
                { title = "Feedback", items = {
                    "**Copia diagnostica** seleziona il testo per il modulo di feedback. Copialo con **Ctrl+C** o **Cmd+C**. Per l’assistenza scegli **Rapporto completo**.",
                }},
            }},
        { version = "1.9.17", date = "21 dicembre 2026", sections = {
                { title = "RareScanner", items = {
                    "Su WoW Forever, la **ricerca per zona** usa anche le icone di RareScanner sulla mappa del mondo per dare la precedenza ai rari più vicini.",
                    "Se rimuovi un contrassegno, il raro scompare subito dalla ricerca limitata ai rari contrassegnati. La ricerca per zona ricorda le sue posizioni note finché non ti disconnetti o ricarichi l’interfaccia.",
                }},
                { title = "WoW-Pro", items = {
                    "Se Next! non riesce a leggere il passaggio attuale della guida, il **pulsante principale** smette temporaneamente di mostrare WoW-Pro tra i moduli attivi.",
                }},
            }},
        { version = "1.9.16", date = "20 dicembre 2026", sections = {
                { title = "RareScanner", items = {
                    "La **selezione delle creature rare** funziona di nuovo con RareScanner 1.60.1.24 in WoW Forever. Next! usa i punti contrassegnati e QuestieDB per ordinare i bersagli per distanza senza disegnare le aree di comparsa al cambio di zona. La preferenza salvata è di nuovo attiva.",
                }},
                { title = "WoW-Pro", items = {
                    "**Novità – WoW Forever.** Il pulsante principale, la sua scorciatoia e la macro di Next! includono il bersaglio attuale della guida di avanzamento se QuestieDB lo riconosce. Puoi disattivare **Segui i bersagli di WoW-Pro** in Moduli.",
                }},
                { title = "OpenXP", items = {
                    "**Novità – WoW Forever.** Il pulsante principale, la sua scorciatoia e la macro di Next! includono i bersagli di OpenXP dalla versione 2.1.3. Se metti in pausa la guida, i suoi bersagli vengono rimossi. Puoi disattivare **Segui i bersagli di OpenXP** in Moduli.",
                }},
                { title = "Note di aggiornamento", items = {
                    "**Novità** – Clicca sulla domanda sotto l’ultima versione per scoprire dove leggere le novità degli altri addon.",
                }},
            }},
        { version = "1.9.15", date = "19 dicembre 2026", sections = {
                { title = "RareScanner", items = {
                    "In WoW Forever, Next! disattiva e blocca temporaneamente **Abilita la selezione delle creature rare** quando RareScanner usa le aree di comparsa introdotte nella versione 1.60.1.24. Questo aiuta a evitare blocchi durante i cambi di zona. La tua preferenza resta salvata.",
                }},
            }},
        { version = "1.9.14", date = "19 dicembre 2026", sections = {
                { title = "Prestazioni", items = {
                    "Next! ricalcola meno bersagli quando cambi zona o sottozona. Se in QuestieDB mancano i punti di comparsa, ricontrolla solo i PNG interessati.",
                }},
            }},
        { version = "1.9.13", date = "16 dicembre 2026", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Aggiorna **QuestieDB** separatamente alla versione **1.1.15** per consentire a Next! di mostrare entrambi gli obiettivi corretti della missione 92745.",
                }},
            }},
        { version = "1.9.12", date = "16 dicembre 2026", sections = {
                { title = "Macro", items = {
                    "La **macro di Next!** sulla barra delle azioni non usa più **/run**. Puoi usarla senza confermare l’avviso di Blizzard sugli script.",
                }},
            }},
        { version = "1.9.11", date = "15 dicembre 2026", sections = {
                { title = "Controller · WoW Forever", items = {
                    "Con la **macro di Next!** sul controller puoi di nuovo selezionare il PNG di missione che stai guardando, anche con le barre dei nomi nascoste.",
                }},
            }},
        { version = "1.9.10", date = "15 dicembre 2026", sections = {
                { title = "Controller · WoW Forever", items = {
                    "**Novità** – L’**introduzione di Next!** ora supporta il controller. Digita **/qt intro** e Mrrml ti mostrerà come usare Next! con un pulsante o una macro e come aprire il selettore dei bersagli.",
                }},
                { title = "Macro", items = {
                    "Fuori dal combattimento, la **macro di Next!**, il pulsante principale e il suo tasto di scelta rapida cercano i bersagli nello stesso ordine. Se la ricerca non trova bersagli, puoi riprenderla con uno qualsiasi dei tre comandi.",
                }},
            }},
        { version = "1.9.9", date = "14 dicembre 2026", sections = {
                { title = "Macro", items = {
                    "Le macro di **Next!** continuano ad aggiornare i bersagli anche se, dopo una modifica, WoW non trova subito una macro per nome.",
                    "Dopo **/qt macro off** e **/qt macro**, la macro riprende a funzionare anche se WoW conferma la modifica in ritardo e il bersaglio rimane lo stesso.",
                }},
                { title = "Ricerca dei bersagli", items = {
                    "Se mancano i nomi di alcune zone, la ricerca locale mantiene i bersagli delle missioni che potrebbero trovarsi nella zona attuale. Next! ricontrolla le zone ed esclude dalla ricerca locale i bersagli confermati altrove.",
                }},
                { title = "Addon Gazette", items = {
                    "In **Addon Gazette 1.1.1** puoi filtrare le note di aggiornamento di Next! per le nuove categorie. Le voci appena importate mostrano la data di pubblicazione corretta in tutte le lingue.",
                }},
            }},
        { version = "1.9.8", date = "13 dicembre 2026", sections = {
                { title = "Macro", items = {
                    "**I miei bersagli**, **ItemTree** e **Next! Rares** aggiornano le macro anche se WoW tarda a confermare le modifiche. Dopo un tentativo fallito, la ricerca salta i nomi troppo lunghi.",
                    "**Ripristina le macro** elenca separatamente in chat le macro create e quelle in attesa di conferma.",
                }},
                { title = "Ricerca dei bersagli", items = {
                    "Se una missione tarda a caricarsi, mantiene il **focus**, i nomi appresi e gli ultimi bersagli noti.",
                    "Quando cambi zona, i bersagli delle altre zone restano in elenco e sono esclusi dalla ricerca locale. Next! riprova a ottenere le posizioni mancanti.",
                    "**ItemTree** riconosce i duplicati anche se cambia la maiuscola di una lettera accentata o cirillica.",
                }},
                { title = "Tracker delle missioni", items = {
                    "Un errore di integrazione del **tracciamento delle missioni** non interrompe più gli aggiornamenti delle macro.",
                    "Next! aggiorna meno spesso gli elenchi nascosti e le barre dei nomi quando ti muovi o il registro delle missioni rimane invariato.",
                }},
                { title = "Note di aggiornamento", items = {
                    "Trascina la finestra delle **Note di aggiornamento** dalla barra del titolo. Rimane aperta quando chiudi le opzioni. Fai clic sulla **X** per chiuderla.",
                }},
            }},
        { version = "1.9.7", date = "12 dicembre 2026", sections = {
                { title = "Macro", items = {
                    "**Novità – Macro del selettore dei bersagli.** Usa **/qt picker** per aprire la lista fuori dal combattimento. In combattimento usa la scorciatoia del selettore.",
                    "Dopo **/reload**, Next! aggiorna la **macro sulla barra delle azioni** anche se WoW impiega più tempo a caricare i dati delle macro. Se WoW tarda a mostrare il nuovo testo, la macro continua ad aggiornarsi quando cambiano le missioni.",
                }},
                { title = "Ricerca dei bersagli", items = {
                    "Negli elenchi lunghi, le voci di **I miei bersagli** non sostituiscono più gli obiettivi delle missioni nella prima ricerca del pulsante principale. Il PNG di consegna trovato resta selezionato.",
                    "Quando cerchi insieme bersagli personali e obiettivi delle missioni, il pulsante principale riprende la ricerca dopo pochi passi se l’ordine resta invariato. I nomi duplicati non cambiano più la priorità degli obiettivi delle missioni.",
                }},
                { title = "RareScanner", items = {
                    "La **ricerca nella zona** riprova a recuperare i punti di comparsa mancanti dopo pochi secondi. Se l’elenco della zona non si carica, puoi comunque selezionare le creature rare contrassegnate manualmente.",
                    "Puoi selezionare subito i **rari contrassegnati** mentre Next! carica i loro punti di comparsa a piccoli gruppi.",
                }},
                { title = "Tracker delle missioni", items = {
                    "Quando puoi consegnare la missione in evidenza, **Seleziona il bersaglio della missione in evidenza** seleziona il PNG a cui consegnarla se Next! riesce a identificarlo, anche senza l’integrazione con Queston Forever.",
                    "Se scegli solo i tasti rapidi o la macro in **/qt intro**, le impostazioni dei **pulsanti del tracker delle missioni** restano invariate.",
                }},
                { title = "Comandi e diagnostica", items = {
                    "La **barra dei bersagli** mantiene l’ultima posizione se la rilasci mentre l’interfaccia si sta caricando.",
                    "Il **selettore bersagli** può chiudersi dopo il combattimento se Next! conferma che lo stesso bersaglio è ancora valido. Puoi anche uscire dal tutorial prima di aprire il selettore.",
                    "Next! ti avvisa se un **tasto del controller** resta inattivo dopo l’assegnazione. Usa **/qt debug** per controllare i tasti del selettore e del pulsante principale.",
                    "Il comando sperimentale **/qt macro position** è stato rimosso. Next! non rileva più la pressione dei tasti per questa prova.",
                    "La **diagnostica** distingue i tracker disattivati dai pulsanti nascosti in combattimento. I rapporti locali scadono dopo sette giorni o al cambio della build di WoW.",
                    "**Novità – Addon Gazette 1.0.** L’archivio mostra le note della patch nella lingua scelta per Next! Dalla versione 1.9.7 puoi filtrare le modifiche per tipo.",
                }},
            }},
        { version = "1.9.6", date = "11 dicembre 2026", sections = {
                { title = "Macro", items = {
                    "**Ripristina le macro** elenca nella chat le macro appena create.",
                    "Next! rimanda gli aggiornamenti delle proprie macro mentre la **finestra delle macro** è aperta, così puoi continuare a modificare la tua bozza. Quando modifichi le macro manualmente, Next! ti ricorda di chiudere prima l’editor.",
                    "Se tutti gli **slot delle macro del personaggio** sono occupati, Next! riprende la configurazione quando se ne libera uno. Una finestra di WoW indica dove creare le macro mancanti nelle opzioni di Next!. La macro **My Targets** viene creata al salvataggio del primo bersaglio.",
                    "Se lo spazio è insufficiente, il ripristino indica quanti altri slot delle macro del personaggio devi liberare.",
                }},
                { title = "Selettore bersagli", items = {
                    "La **freccia della macro di Next!** sulle barre delle azioni di Blizzard si nasconde in combattimento e ricompare nello slot attuale della macro al termine dello scontro. La scorciatoia del selettore bersagli funziona anche in combattimento.",
                }},
                { title = "Tracker delle missioni", items = {
                    "Le **integrazioni con i tracker delle missioni** che attivi mostrano le bussole anche in modalità **Solo scorciatoia**.",
                    "Le **bussole del tracciatore di Questie** si nascondono durante il combattimento. Al termine riappaiono accanto alle missioni visibili.",
                }},
                { title = "Accesso", items = {
                    "Next! legge il registro delle missioni dopo l’accesso. Alla prima configurazione il **pulsante principale** resta nascosto finché non scegli una modalità di visualizzazione nel tutorial o chiudi l’invito.",
                }},
                { title = "Barra dei bersagli e finestra delle missioni", items = {
                    "Il **lucchetto della barra** controlla il cursore solo mentre tieni premuto Maiusc. La **finestra delle missioni** lo controlla solo quando è visibile e la trasparenza è attiva.",
                }},
            }},
        { version = "1.9.5", date = "11 dicembre 2026", sections = {
                { title = "Macro", items = {
                    "Al login o dopo un cambio di personaggio, Next! attende che WoW segnali l’ingresso nel mondo e il caricamento delle impostazioni Blizzard prima di scrivere le proprie **macro del personaggio**.",
                }},
                { title = "Compatibilità", items = {
                    "Next! supporta **QuestieDB 1.1.13**. Puoi continuare a usare una versione precedente compatibile.",
                }},
            }},
        { version = "1.9.4", date = "9 dicembre 2026", sections = {
                { title = "Lingue", items = {
                    "**Novità – Sette lingue aggiuntive.** Next! è ora disponibile in **portoghese brasiliano, italiano, coreano, giapponese, cinese tradizionale (Taiwan), russo e spagnolo latinoamericano**. Per impostazione predefinita usa la lingua di WoW. Puoi cambiarla in **Impostazioni → Generale → Lingua**.",
                }},
                { title = "Macro della barra delle azioni", items = {
                    "La **freccia del selettore dei bersagli** ora appare anche sulla macro **Next!** nelle barre delle azioni di **Bartender4**.",
                }},
            }},
    },
    koKR = {
        { version = "1.9.24", date = "미리 보기", sections = {
                { title = "개인정보 보호", items = {
                    "**진단 정보 복사** 창을 닫으면 창의 보고서가 지워집니다. 징표 옵션에 파티원에게 보이는 정보가 표시됩니다.",
                }},
            }},
        { version = "1.9.23", date = "2026년 12월 30일", sections = {
                { title = "Next! 2.0 공지", items = {
                    "**1.x 마지막 업데이트입니다.** 지금은 변경할 필요가 없습니다. 자동 패치 노트를 꺼도 계정당 한 번 공지가 표시됩니다.",
                    "**/qt 2.0**으로 활성 애드온에 맞는 선택 플러그인을 확인하세요. 다음 업데이트부터 **Next!와 Next! Connect**가 필요합니다.",
                }},
                { title = "설정", items = {
                    "**게임패드 모드**에서는 **슬라이더**로 설정을 변경하세요. 입력을 막을 수 있는 메뉴가 열리지 않습니다.",
                }},
            }},
        { version = "1.9.22", date = "2026년 12월 28일", sections = {
                { title = "대상 검색", items = {
                    "퀘스트나 가이드 대상을 찾지 못한 경우, 대상의 이름표가 나타나면 **기본 버튼**, 해당 단축키, **Next! 매크로**로 다시 선택을 시도합니다. 이동 중에도 나머지 대상을 계속 검색합니다.",
                }},
            }},
        { version = "1.9.21", date = "2026년 12월 27일", sections = {
                { title = "대상 검색", items = {
                    "이동 중에 대상을 찾지 못하면 다음에 누를 때 다른 퀘스트 및 가이드 대상을 검색합니다. **내 대상**에서 추가한 이름이 없어도 **기본 버튼**, 해당 단축키, **Next! 매크로**가 검색 진행 상황을 공유합니다.",
                }},
                { title = "WoW Forever", items = {
                    "**QuestieDB**가 없으면 로그인할 때 Next! 자체 안내가 표시됩니다. **게임패드 모드**에서는 이동을 시작하면 안내가 자동으로 닫힙니다.",
                }},
            }},
        { version = "1.9.20", date = "2026년 12월 24일", sections = {
                { title = "내 대상", items = {
                    "검색에 **내 대상**을 포함하면 **기본 버튼**이나 해당 단축키, **Next! 매크로**로 저장한 우호적인 NPC를 다시 선택할 수 있습니다.",
                    "한 번에 목록 전체를 검색할 수 없으면 **기본 버튼**은 저장한 대상보다 퀘스트 대상을 먼저 찾습니다. 저장한 대상만 검색하려면 **버튼 및 단축바**에서 **내 대상** 버튼을 켜세요.",
                    "이동 중 대상을 찾지 못하면 다음에 버튼을 눌렀을 때 긴 목록에서도 남은 이름을 이어서 검색합니다.",
                }},
            }},
        { version = "1.9.19", date = "2026년 12월 23일", sections = {
                { title = "대상 선택", items = {
                    "**신규 – WoW Forever 길 안내.** **Shortest Path Forever**와 **QuestieDB**를 활성화한 상태에서 전투 중이 아닐 때 퀘스트 대상이나 **내 대상**의 이름을 **Shift + 왼쪽 클릭**하면 알려진 출현 지점 중 가장 가까운 곳으로 안내합니다. 알려진 지점이 하나뿐이라면 다른 대륙에 있어도 안내할 수 있습니다. 툴팁에 두 가지 클릭 동작이 표시됩니다.",
                    "**신규 – 열리는 방향.** 가로 행동 단축바에서는 대상 선택 창이 **아래쪽**으로 열리도록 설정할 수 있습니다. 세로 단축바에서는 **왼쪽**이나 **오른쪽**을 선택하거나 Next!가 공간이 더 넓은 쪽을 고르도록 둘 수 있습니다. **화살표**는 버튼에서 창이 열리는 쪽에 표시되며 화면 가장자리에서 창이 반대쪽으로 열리면 함께 이동합니다. **Bartender4**에서도 작동합니다.",
                    "이제 **내 대상**에 우호적인 NPC도 저장할 수 있습니다. 해당 NPC를 선택해도 공격을 시작하지 않습니다.",
                    "**대상 선택 창**이 닫혀 있을 때 이동하면 대상 순서만 갱신됩니다. 주시 중인 퀘스트가 그대로라면 경유지가 바뀌어도 퀘스트 목록을 다시 읽지 않습니다.",
                }},
                { title = "Questie", items = {
                    "Questie 퀘스트 추적 창을 옮겨도 **Next! 아이콘**이 각 퀘스트 옆에 그대로 표시됩니다. 창 가장자리를 끌어 크기를 줄이면 창 안에 다 들어가지 않는 아이콘은 마우스 버튼을 놓기 전에도 바로 사라집니다.",
                }},
            }},
        { version = "1.9.18", date = "2026년 12월 22일", sections = {
                { title = "Questie", items = {
                    "**Next! 아이콘**이 Questie 버튼 크기에 맞춰 조정되고, 목록을 스크롤하면 퀘스트와 함께 움직입니다. 퀘스트 추적 창을 줄이거나 숨기면 표시 영역을 벗어난 아이콘이 즉시 사라집니다.",
                }},
                { title = "의견 보내기", items = {
                    "**진단 정보 복사**를 누르면 의견 양식에 넣을 텍스트가 선택됩니다. **Ctrl+C** 또는 **Cmd+C**로 복사하세요. 기술 지원을 받으려면 **전체 보고서**를 선택하세요.",
                }},
            }},
        { version = "1.9.17", date = "2026년 12월 21일", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever의 **지역 검색**에서 세계 지도의 RareScanner 아이콘도 참고해 가까운 희귀 몬스터를 먼저 대상으로 선택합니다.",
                    "표시를 해제한 몬스터는 표시된 희귀 몬스터만 검색할 때 즉시 제외됩니다. 지역 검색에서는 로그아웃하거나 인터페이스를 다시 불러올 때까지 알려진 위치를 기억합니다.",
                }},
                { title = "WoW-Pro", items = {
                    "Next!가 현재 가이드 단계를 읽을 수 없으면 **메인 버튼**의 툴팁에서 WoW-Pro가 활성 모듈 목록에 일시적으로 표시되지 않습니다.",
                }},
            }},
        { version = "1.9.16", date = "2026년 12월 20일", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever에서 RareScanner 1.60.1.24와 함께 **희귀 몬스터 대상 지정**을 다시 사용할 수 있습니다. Next!는 지역 이동 시 생성 지역을 그리지 않고 표시된 위치와 QuestieDB를 사용해 거리순으로 대상을 정렬합니다. 저장한 설정이 다시 적용됩니다.",
                }},
                { title = "WoW-Pro", items = {
                    "**신규 – WoW Forever.** QuestieDB가 현재 레벨링 가이드의 대상을 식별하면 주 버튼, 단축키 및 Next! 매크로가 해당 대상을 검색합니다. 모듈에서 **WoW-Pro 대상 따라가기** 옵션을 끌 수 있습니다.",
                }},
                { title = "OpenXP", items = {
                    "**신규 – WoW Forever.** 주 버튼, 단축키 및 Next! 매크로가 OpenXP 2.1.3 이상의 대상도 검색합니다. 가이드를 일시 정지하면 해당 대상이 검색에서 제외됩니다. 모듈에서 **OpenXP 대상 따라가기** 옵션을 끌 수 있습니다.",
                }},
                { title = "패치 노트", items = {
                    "**신규** – 최신 버전 아래의 질문을 클릭하면 다른 애드온의 업데이트 소식을 어디에서 읽을 수 있는지 확인할 수 있습니다.",
                }},
            }},
        { version = "1.9.15", date = "2026년 12월 19일", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever에서 RareScanner가 1.60.1.24에 추가된 생성 지역 표시 기능을 사용하면 지역 이동 시 멈춤 현상을 줄이기 위해 Next!가 **희귀 몬스터 대상 지정 활성화** 옵션을 일시적으로 끄고 잠급니다. 기존 설정은 유지됩니다.",
                }},
            }},
        { version = "1.9.14", date = "2026년 12월 19일", sections = {
                { title = "성능", items = {
                    "지역이나 하위 지역을 이동할 때 Next!가 다시 계산하는 대상 수가 줄었습니다. QuestieDB에 생성 위치 정보가 없으면 해당 NPC만 다시 확인합니다.",
                }},
            }},
        { version = "1.9.13", date = "2026년 12월 16일", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Next!에서 퀘스트 92745의 수정된 목표 두 개를 모두 보려면 **QuestieDB**를 별도로 **1.1.15** 버전으로 업데이트하세요.",
                }},
            }},
        { version = "1.9.12", date = "2026년 12월 16일", sections = {
                { title = "매크로", items = {
                    "행동 단축바의 **Next! 매크로**는 더 이상 **/run** 명령어를 사용하지 않습니다. 블리자드의 스크립트 경고에 동의하지 않아도 매크로를 사용할 수 있습니다.",
                }},
            }},
        { version = "1.9.11", date = "2026년 12월 15일", sections = {
                { title = "게임패드 · WoW Forever", items = {
                    "이름표가 숨겨져 있어도 게임패드에서 **Next! 매크로**를 사용하면 정면에 있는 퀘스트 NPC를 다시 대상으로 지정할 수 있습니다.",
                }},
            }},
        { version = "1.9.10", date = "2026년 12월 15일", sections = {
                { title = "게임패드 · WoW Forever", items = {
                    "**신규** – 이제 **Next! 튜토리얼**을 게임패드로 진행할 수 있습니다. **/qt intro**를 입력하면 Mrrml이 버튼이나 매크로로 Next!를 사용하는 방법과 대상 선택 창을 여는 방법을 알려 줍니다.",
                }},
                { title = "매크로", items = {
                    "전투 중이 아닐 때 **Next! 매크로**, 기본 버튼, 해당 단축키가 같은 순서로 대상을 찾습니다. 대상을 찾지 못하면 세 가지 방법 중 어느 것으로든 이어서 검색할 수 있습니다.",
                }},
            }},
        { version = "1.9.9", date = "2026년 12월 14일", sections = {
                { title = "매크로", items = {
                    "매크로를 수정한 뒤 WoW에서 잠시 이름으로 매크로를 찾지 못해도 **Next!** 매크로는 계속 대상을 갱신합니다.",
                    "**/qt macro off**를 입력한 다음 **/qt macro**를 입력하면 WoW의 변경 확인이 늦어지고 대상이 그대로여도 매크로가 다시 작동합니다.",
                }},
                { title = "대상 검색", items = {
                    "지역 이름이 아직 로드되지 않은 경우 현재 지역에 있을 수 있는 퀘스트 대상은 검색에 남습니다. Next!가 지역을 다시 확인하고 다른 지역에 있는 것으로 확인된 대상을 현재 지역 검색에서 제외합니다.",
                }},
                { title = "Addon Gazette", items = {
                    "**Addon Gazette 1.1.1**에서 새로운 분류로 Next! 패치 노트를 필터링할 수 있습니다. 새로 가져온 항목은 모든 언어에서 올바른 출시일을 표시합니다.",
                }},
            }},
        { version = "1.9.8", date = "2026년 12월 13일", sections = {
                { title = "매크로", items = {
                    "WoW의 변경 확인이 늦어져도 **내 대상**, **ItemTree**, **Next! Rares** 매크로가 계속 갱신됩니다. 대상을 찾지 못하면 너무 긴 이름을 건너뛰고 검색을 이어갑니다.",
                    "**매크로 초기화**를 누르면 생성된 매크로와 확인 대기 중인 매크로가 대화창에 따로 표시됩니다.",
                }},
                { title = "대상 검색", items = {
                    "퀘스트 로딩이 늦어져도 **집중 대상** 설정과 기억한 이름, 마지막으로 확인된 대상이 유지됩니다.",
                    "지역을 옮기면 다른 지역의 대상은 목록에 남지만 현재 지역 검색에서는 제외됩니다. 누락된 위치 정보는 다시 요청합니다.",
                    "**ItemTree**가 악센트가 있는 문자나 키릴 문자의 대소문자가 달라도 중복된 이름을 인식합니다.",
                }},
                { title = "퀘스트 추적기", items = {
                    "**퀘스트 추적기** 연동 오류가 발생해도 매크로 갱신이 중단되지 않습니다.",
                    "이동 중이거나 퀘스트 목록에 변화가 없을 때 숨겨진 목록과 이름표의 불필요한 갱신을 줄였습니다.",
                }},
                { title = "패치 노트", items = {
                    "제목 표시줄을 드래그해 **패치 노트** 창을 옮길 수 있습니다. 설정을 닫아도 창은 그대로 열려 있습니다. **X**를 클릭하면 닫힙니다.",
                }},
            }},
        { version = "1.9.7", date = "2026년 12월 12일", sections = {
                { title = "매크로", items = {
                    "**신규 – 대상 선택기 매크로.** 전투 중이 아닐 때 **/qt picker** 명령어로 목록을 열 수 있습니다. 전투 중에는 대상 선택기 단축키를 사용하세요.",
                    "**/reload** 후 WoW에서 매크로 데이터를 늦게 불러와도 Next!이 **행동 단축바에 등록된 매크로**를 업데이트합니다. WoW에서 새 문구가 늦게 표시되어도 퀘스트 변경 사항이 매크로에 계속 반영됩니다.",
                }},
                { title = "대상 검색", items = {
                    "목록이 길어도 주 버튼으로 처음 검색할 때 **내 대상** 항목 때문에 퀘스트 대상이 제외되지 않습니다. 퀘스트 완료 NPC를 찾으면 선택이 유지됩니다.",
                    "퀘스트 대상과 개인 대상을 함께 검색할 때 순서가 그대로라면 몇 걸음 이동해도 주 버튼으로 이전 검색을 이어갈 수 있습니다. 중복된 이름이 퀘스트 대상의 우선순위에 영향을 주지 않습니다.",
                }},
                { title = "RareScanner", items = {
                    "**지역 검색** 시 누락된 출현 위치를 몇 초 후에 다시 확인합니다. 지역 목록을 불러오지 못해도 직접 표시한 희귀 몬스터를 계속 대상으로 지정할 수 있습니다.",
                    "**표시한 희귀 몬스터**는 바로 선택할 수 있습니다. Next!가 생성 위치를 조금씩 불러옵니다.",
                }},
                { title = "퀘스트 추적기", items = {
                    "Queston Forever 연동을 사용하지 않아도 초점을 맞춘 퀘스트를 완료하고 보고할 때 Next!가 보고할 NPC를 확인할 수 있으면 **초점을 맞춘 퀘스트의 대상 지정** 단축키로 해당 NPC를 선택할 수 있습니다.",
                    "**/qt intro**에서 단축키 전용 또는 매크로를 선택해도 **퀘스트 추적기 버튼** 설정이 유지됩니다.",
                }},
                { title = "조작 및 진단", items = {
                    "인터페이스가 로딩 중일 때 **대상 바**를 놓아도 마지막 위치가 유지됩니다.",
                    "전투가 끝나고 Next!가 같은 대상이 여전히 유효함을 확인하면 **대상 선택기**가 닫힐 수 있습니다. 선택기를 열기 전에도 튜토리얼을 종료할 수 있습니다.",
                    "**컨트롤러 버튼**이 지정 후에도 작동하지 않으면 Next!이 알려 줍니다. **/qt debug** 명령어로 대상 선택기와 주 버튼의 단축키를 확인하세요.",
                    "실험용 **/qt macro position** 명령어가 제거되어 더 이상 이 테스트를 위해 키 입력을 감지하지 않습니다.",
                    "**진단 정보**에서 비활성화된 추적기와 전투 중 숨겨진 버튼을 구별합니다. 로컬 오류 보고서는 7일이 지나거나 WoW 빌드가 바뀌면 삭제됩니다.",
                    "**신규 – Addon Gazette 1.0.** 보관함에서 Next!에 설정한 언어로 패치 노트를 볼 수 있습니다. 1.9.7 버전부터 변경 사항을 유형별로 필터링할 수 있습니다.",
                }},
            }},
        { version = "1.9.6", date = "2026년 12월 11일", sections = {
                { title = "매크로", items = {
                    "**매크로 초기화**를 하면 새로 생성된 매크로 이름이 채팅에 표시됩니다.",
                    "**매크로 창**이 열려 있는 동안 Next!가 자체 매크로 업데이트를 미루므로 작성 중인 내용을 잃지 않고 계속 편집할 수 있습니다. 매크로를 직접 변경할 때는 편집기를 먼저 닫으라는 안내가 표시됩니다.",
                    "**캐릭터 전용 매크로 칸**이 모두 찼다면 빈칸이 생길 때 Next!가 설정을 재개합니다. WoW 알림 창에서 Next! 설정의 어느 항목으로 누락된 매크로를 만들 수 있는지 안내합니다. 첫 대상을 저장하면 **My Targets** 매크로가 생성됩니다.",
                    "공간이 부족하면 매크로 초기화 시 캐릭터 전용 매크로 칸을 몇 개 더 비워야 하는지 표시합니다.",
                }},
                { title = "대상 선택기", items = {
                    "전투 중에는 블리자드 행동 단축바의 **Next! 매크로 화살표**가 숨겨지고 전투가 끝나면 현재 매크로가 있는 칸에 다시 표시됩니다. 대상 선택기 단축키는 전투 중에도 사용할 수 있습니다.",
                }},
                { title = "퀘스트 추적기", items = {
                    "켜 둔 **퀘스트 추적기 연동**의 나침반은 **단축키만 사용** 모드에서도 표시됩니다.",
                    "전투 중에는 **Questie 추적기의 나침반 버튼**이 숨겨집니다. 전투가 끝나면 현재 표시된 퀘스트 옆에 다시 나타납니다.",
                }},
                { title = "로그인", items = {
                    "Next!는 로그인 후에 퀘스트 목록을 읽습니다. 처음 설정할 때는 튜토리얼에서 표시 방식을 선택하거나 초대를 닫을 때까지 **마스터 버튼**이 숨겨집니다.",
                }},
                { title = "대상 바 및 퀘스트 창", items = {
                    "**대상 바 자물쇠**는 Shift 키를 누르고 있을 때만 커서 위치를 확인합니다. **퀘스트 창**은 투명 모드로 표시되는 동안에만 커서 위치를 확인합니다.",
                }},
            }},
        { version = "1.9.5", date = "2026년 12월 11일", sections = {
                { title = "매크로", items = {
                    "로그인하거나 캐릭터를 전환하면 Next!는 WoW가 게임 세계 진입과 블리자드 설정 로드 완료를 모두 알린 뒤에 자체 **캐릭터 전용 매크로**를 저장합니다.",
                }},
                { title = "호환성", items = {
                    "Next!가 **QuestieDB 1.1.13**를 지원합니다. 호환되는 이전 버전도 계속 사용할 수 있습니다.",
                }},
            }},
        { version = "1.9.4", date = "2026년 12월 9일", sections = {
                { title = "언어", items = {
                    "**신규 – 7개 언어 추가.** Next!에 **포르투갈어(브라질), 이탈리아어, 한국어, 일본어, 중국어 번체(대만), 러시아어, 라틴 아메리카 스페인어**가 추가되었습니다. 기본적으로 WoW 언어를 사용하며, **설정 → 일반 → 언어**에서 변경할 수 있습니다.",
                }},
                { title = "행동 단축바 매크로", items = {
                    "이제 **Bartender4** 행동 단축바의 **Next!** 매크로에도 **대상 선택 화살표**가 표시됩니다.",
                }},
            }},
    },
    jaJP = {
        { version = "1.9.24", date = "プレビュー", sections = {
                { title = "プライバシー", items = {
                    "**診断情報のコピー**を閉じると、ウィンドウ内のレポートが消去されます。マークの設定でグループに何が見えるか確認できます。",
                }},
            }},
        { version = "1.9.23", date = "2026年12月30日", sections = {
                { title = "Next! 2.0 のお知らせ", items = {
                    "**1.x 最後の更新です。** 今は変更不要です。自動パッチノートがオフでもアカウントごとに一度だけお知らせが表示されます。",
                    "**/qt 2.0** で有効なアドオン用の任意プラグインを確認できます。次の更新から **Next! と Next! Connect** が必要です。",
                }},
                { title = "設定", items = {
                    "**ゲームパッドモード**では、**スライダー**で設定を変更できます。操作を妨げることがあったメニューは開きません。",
                }},
            }},
        { version = "1.9.22", date = "2026年12月28日", sections = {
                { title = "ターゲット検索", items = {
                    "クエストやガイドの対象が見つからなかった場合、そのネームプレートが表示されると、**メインボタン**、そのショートカットキー、**Next! マクロ**で再びその対象を探します。移動中もほかの対象の検索は続きます。",
                }},
            }},
        { version = "1.9.21", date = "2026年12月27日", sections = {
                { title = "ターゲット検索", items = {
                    "移動中にターゲットが見つからなかった場合、次に押すと別のクエストやガイドの対象も検索します。**マイターゲット**から名前が追加されていなくても、**メインボタン**、そのショートカットキー、**Next! マクロ**で検索の進み具合を共有します。",
                }},
                { title = "WoW Forever", items = {
                    "**QuestieDB** が見つからない場合、ログイン時に Next! 独自のお知らせが表示されます。**ゲームパッドモード**では、移動を始めると自動的に閉じます。",
                }},
            }},
        { version = "1.9.20", date = "2026年12月24日", sections = {
                { title = "マイターゲット", items = {
                    "**マイターゲット**を検索対象に含めると、保存した友好的な NPC を**メインボタン**、そのショートカットキー、または **Next! マクロ**で再び選択できます。",
                    "1 回でリスト全体を検索できない場合、**メインボタン**は保存したターゲットよりもクエスト対象を優先します。保存したターゲットだけを検索するには、**ボタンとバー**で**マイターゲット**ボタンを有効にしてください。",
                    "移動中に対象が見つからなかった場合は、リストが長くても次にボタンを押すと残りの名前から検索を続けます。",
                }},
            }},
        { version = "1.9.19", date = "2026年12月23日", sections = {
                { title = "ターゲット選択", items = {
                    "**新機能 – WoW Forever のルート案内。** **Shortest Path Forever** と **QuestieDB** を有効にし、戦闘中以外にクエスト対象または**マイターゲット**の名前を **Shift + 左クリック**すると、既知の出現地点のうち最も近い場所まで案内します。既知の出現地点が1か所だけなら、別の大陸にあっても案内できます。ツールチップに両方のクリック操作が表示されます。",
                    "**新機能 – 開く方向。** 横向きのバーでは、ターゲット選択を**下**に開くように設定できます。縦向きの場合は**左**か**右**を選ぶか、空きの広い側を Next! に選ばせることができます。**矢印**はボタンの開く側に表示され、画面の端でウィンドウが反対側に開くと矢印も移動します。**Bartender4** にも対応しています。",
                    "**マイターゲット**に友好的な NPC も保存できるようになりました。選択しても攻撃は始まりません。",
                    "**ターゲット選択**を閉じた状態で移動すると、対象の順序だけが更新されます。注目しているクエストが同じなら、経由地点が変わってもクエストログを読み直しません。",
                }},
                { title = "Questie", items = {
                    "Questie のトラッカーを移動しても、**Next! のアイコン**は各クエストの横に表示されます。枠をドラッグして縮めると、収まらなくなったアイコンはドラッグ中でもすぐに消えます。",
                }},
            }},
        { version = "1.9.18", date = "2026年12月22日", sections = {
                { title = "Questie", items = {
                    "**Next! のアイコン**が Questie のボタンに合わせて拡大・縮小し、スクロールするとクエストと一緒に移動します。トラッカーを縮小したり非表示にしたりすると、表示範囲に収まらないアイコンはすぐに消えます。",
                }},
                { title = "フィードバック", items = {
                    "**診断情報をコピー**を押すと、フィードバックフォーム用のテキストが選択されます。**Ctrl+C** または **Cmd+C** でコピーしてください。サポートには**完全なレポート**を選びます。",
                }},
            }},
        { version = "1.9.17", date = "2026年12月21日", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever の**ゾーン検索**で、ワールドマップ上の RareScanner アイコンも参考にして、近くのレアモブを優先してターゲットにするようになりました。",
                    "マークを外すと、マークしたレアモブだけを探すときにすぐに対象から外れます。ゾーン検索では、ログアウトするか UI を再読み込みするまで、判明している出現地点を記憶します。",
                }},
                { title = "WoW-Pro", items = {
                    "Next! がガイドの現在のステップを読み取れない間は、**メインボタン**のツールチップにある有効なモジュールの一覧から WoW-Pro が一時的に消えます。",
                }},
            }},
        { version = "1.9.16", date = "2026年12月20日", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever で RareScanner 1.60.1.24 と併用して**レアモブのターゲット選択**が再び使えるようになりました。Next! はエリア移動時に出現範囲を描画せず、マークした位置と QuestieDB を使ってターゲットを距離順に並べます。保存した設定が再び適用されます。",
                }},
                { title = "WoW-Pro", items = {
                    "**新機能 – WoW Forever。** QuestieDB がレベル上げガイドの現在のターゲットを識別すると、メインボタン、ショートカットキー、Next! マクロの検索対象に加わります。モジュールで **WoW-Pro のターゲットを追跡** をオフにできます。",
                }},
                { title = "OpenXP", items = {
                    "**新機能 – WoW Forever。** メインボタン、ショートカットキー、Next! マクロが OpenXP 2.1.3 以降のターゲットも検索します。ガイドを一時停止すると、そのターゲットは検索から外れます。モジュールで **OpenXP のターゲットを追跡** をオフにできます。",
                }},
                { title = "パッチノート", items = {
                    "**新機能** – 最新バージョンの下にある質問をクリックすると、ほかのアドオンの更新情報を読む方法が表示されます。",
                }},
            }},
        { version = "1.9.15", date = "2026年12月19日", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever で RareScanner が 1.60.1.24 で追加された出現エリア表示を使用する場合、エリア移動時のフリーズを防ぐため、Next! は「**レアモブのターゲット選択を有効にする**」を一時的にオフにしてロックします。設定は保持されます。",
                }},
            }},
        { version = "1.9.14", date = "2026年12月19日", sections = {
                { title = "パフォーマンス", items = {
                    "ゾーンやサブゾーンを移動した際に、Next! が再計算するターゲットの数を減らしました。QuestieDB に出現地点の情報がない場合は、該当する NPC だけを再確認します。",
                }},
            }},
        { version = "1.9.13", date = "2026年12月16日", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "クエスト 92745 の修正された 2 つの目標を Next! で表示するには、**QuestieDB** を別途 **1.1.15** に更新してください。",
                }},
            }},
        { version = "1.9.12", date = "2026年12月16日", sections = {
                { title = "マクロ", items = {
                    "アクションバーの **Next! マクロ**から **/run** を削除しました。Blizzard のスクリプト警告に同意せずにマクロを使えます。",
                }},
            }},
        { version = "1.9.11", date = "2026年12月15日", sections = {
                { title = "ゲームパッド · WoW Forever", items = {
                    "ゲームパッドで **Next! マクロ**を使うと、ネームプレートを非表示にしていても、正面のクエスト NPC を再びターゲットにできます。",
                }},
            }},
        { version = "1.9.10", date = "2026年12月15日", sections = {
                { title = "ゲームパッド · WoW Forever", items = {
                    "**新機能** – **Next! のチュートリアル**がゲームパッドに対応しました。**/qt intro** を入力すると、Mrrml がボタンやマクロで Next! を使う方法とターゲット選択の開き方を案内します。",
                }},
                { title = "マクロ", items = {
                    "戦闘中以外は、**Next! マクロ**、メインボタン、割り当てたキーのどれを使っても同じ順序でターゲットを探します。見つからなかった場合は、どの方法でも続きから探せます。",
                }},
            }},
        { version = "1.9.9", date = "2026年12月14日", sections = {
                { title = "マクロ", items = {
                    "マクロの編集後に WoW が一時的に名前でマクロを見つけられなくても、**Next!** のマクロはターゲットの更新を続けます。",
                    "**/qt macro off** に続けて **/qt macro** を入力すると、WoW の変更確認が遅れても、ターゲットを変えずにマクロを再び使えます。",
                }},
                { title = "ターゲット検索", items = {
                    "エリア名が未取得の場合、現在のエリアにいる可能性があるクエスト対象は検索に残ります。Next! がエリアを再確認し、別のエリアにいると判明した対象を現在のエリアの検索から除外します。",
                }},
                { title = "Addon Gazette", items = {
                    "**Addon Gazette 1.1.1** では、Next! のパッチノートを新しいカテゴリーで絞り込めます。新たに取り込んだ項目には、どの言語でも正しいリリース日が表示されます。",
                }},
            }},
        { version = "1.9.8", date = "2026年12月13日", sections = {
                { title = "マクロ", items = {
                    "WoWの変更確認が遅れても、**マイターゲット**、**ItemTree**、**Next! Rares** のマクロが更新されます。対象が見つからなかった場合は長すぎる名前を飛ばして検索を続けます。",
                    "**マクロをリセット**すると、作成済みのマクロと確認待ちのマクロがチャットに分けて表示されます。",
                }},
                { title = "ターゲット検索", items = {
                    "クエストの読み込みが遅れても、**フォーカス**、記憶した名前、最後に確認したターゲットが維持されます。",
                    "エリアを移動しても他のエリアのターゲットは一覧に残り、現在地の検索からは除外されます。取得できなかった位置情報は再度問い合わせます。",
                    "**ItemTree** はアクセント付きの文字やキリル文字の大文字と小文字が異なる場合も、名前の重複を認識します。",
                }},
                { title = "クエストトラッカー", items = {
                    "**クエストトラッカー**の連携でエラーが発生してもマクロの更新は続きます。",
                    "移動中やクエストログに変更がないとき、非表示のリストとネームプレートの不要な更新を減らしました。",
                }},
                { title = "パッチノート", items = {
                    "タイトルバーをドラッグして**パッチノート**のウィンドウを移動できます。オプションを閉じても表示されたままです。閉じるには **X** をクリックしてください。",
                }},
            }},
        { version = "1.9.7", date = "2026年12月12日", sections = {
                { title = "マクロ", items = {
                    "**新機能 – ターゲット選択マクロ。** 戦闘外では **/qt picker** で一覧を開けます。戦闘中はターゲット選択のホットキーを使用してください。",
                    "**/reload** 後に WoW のマクロデータの読み込みが遅れても、Next! は**アクションバーに配置済みのマクロ**を更新します。WoW で新しいテキストの表示が遅れても、クエストの変化に合わせてマクロが更新されます。",
                }},
                { title = "ターゲット検索", items = {
                    "リストが長くても、メインボタンで最初に検索する際に**マイターゲット**の項目がクエスト対象を押し出さなくなりました。見つかったクエスト報告先の NPC は選択されたままになります。",
                    "クエスト対象と個人のターゲットを一緒に検索する際、順序が変わらなければ、数歩移動してもメインボタンで前回の続きから検索できます。名前が重複してもクエスト対象の優先順位は変わりません。",
                }},
                { title = "RareScanner", items = {
                    "**ゾーン検索**で取得できなかった出現地点は、数秒後に再取得を試みます。ゾーンの一覧を読み込めない場合でも、手動でマークしたレアモブをターゲットにできます。",
                    "**マークしたレア**はすぐに選択できます。Next! は出現地点を少しずつ読み込みます。",
                }},
                { title = "クエストトラッカー", items = {
                    "フォーカス中のクエストが報告可能になると、Queston Forever との連携が無効でも、Next! が報告先の NPC を特定できれば、**フォーカス中のクエストのターゲットを選択** でその NPC を選択できます。",
                    "**/qt intro** でホットキーのみ、またはマクロを選んでも、**クエストトラッカーのボタン**の設定が変わらなくなりました。",
                }},
                { title = "操作と診断", items = {
                    "画面の読み込み中に **ターゲットバー** を離しても、最後の位置が保持されます。",
                    "戦闘終了後に Next! が同じターゲットを有効と確認すると、**ターゲット選択** 画面が閉じます。画面が開く前でもチュートリアルを終了できます。",
                    "割り当てた**コントローラーのボタン**が有効にならない場合は Next! が通知します。**/qt debug** でターゲット選択とメインボタンのキー設定を確認できます。",
                    "実験用コマンド **/qt macro position** を廃止し、このテストのためのキー入力監視を終了しました。",
                    "**診断情報** で無効なトラッカーと戦闘中に非表示になるボタンを区別できます。ローカルのエラー報告は 7 日後または WoW のビルド変更時に削除されます。",
                    "**新機能 – Addon Gazette 1.0。** アーカイブでは Next! で選択した言語でパッチノートを表示します。バージョン 1.9.7 以降の変更点は種類別に絞り込めます。",
                }},
            }},
        { version = "1.9.6", date = "2026年12月11日", sections = {
                { title = "マクロ", items = {
                    "**マクロをリセット**すると、新しく作成されたマクロの名前がチャットに表示されます。",
                    "**マクロウィンドウ**を開いている間、Next! は自身のマクロの更新を保留します。編集中の内容を保持したまま作業を続けられます。 手動でマクロを変更するときは、先にエディターを閉じるよう案内が表示されます。",
                    "**キャラクター専用マクロの枠**がいっぱいの場合、空きができると Next! が設定を再開します。WoW のダイアログで、Next! の設定から不足しているマクロを作成する手順を案内します。最初のターゲットを保存すると **My Targets** マクロが作成されます。",
                    "空きが足りない場合、マクロのリセット時にキャラクター専用マクロ枠をあといくつ空ける必要があるか表示します。",
                }},
                { title = "ターゲット選択", items = {
                    "Blizzard のアクションバーでは、戦闘中は **Next! マクロの矢印**が非表示になり、戦闘後にマクロのあるスロットに再表示されます。ターゲット選択のキーバインドは戦闘中も使えます。",
                }},
                { title = "クエストトラッカー", items = {
                    "有効にした**クエストトラッカー連携**のコンパスは、**ショートカットキーのみ**でも表示されます。",
                    "戦闘中は **Questie トラッカーのコンパスボタン**が非表示になります。戦闘終了後、その時点で表示されているクエストの横に再び表示されます。",
                }},
                { title = "ログイン", items = {
                    "Next! はログイン後にクエストログを読み込みます。初期設定中は、チュートリアルで表示方法を選ぶか案内を閉じるまで、**マスターボタン**は表示されません。",
                }},
                { title = "ターゲットバーとクエストウィンドウ", items = {
                    "**バーのロック**は Shift キーを押している間だけカーソル位置を確認します。**クエストウィンドウ**は透明モードで表示されている間だけ確認します。",
                }},
            }},
        { version = "1.9.5", date = "2026年12月11日", sections = {
                { title = "マクロ", items = {
                    "ログイン時やキャラクター切り替え時には、WoW がワールドへの入場と Blizzard 設定の読み込みを通知してから、Next! が自身の**キャラクター専用マクロ**を書き込みます。",
                }},
                { title = "互換性", items = {
                    "Next! は **QuestieDB 1.1.13** に対応しました。互換性のある旧バージョンも引き続き使用できます。",
                }},
            }},
        { version = "1.9.4", date = "2026年12月9日", sections = {
                { title = "言語", items = {
                    "**新機能 – 7 言語に追加対応。** Next! が **ブラジルポルトガル語、イタリア語、韓国語、日本語、中国語（繁体字・台湾）、ロシア語、スペイン語（ラテンアメリカ）** に対応しました。初期設定では WoW の表示言語を使います。変更するには **設定 → 一般 → 言語** を開いてください。",
                }},
                { title = "アクションバーのマクロ", items = {
                    "**Bartender4** のアクションバーに置いた **Next!** マクロにも、**ターゲット選択の矢印**が表示されます。",
                }},
            }},
    },
    zhTW = {
        { version = "1.9.24", date = "預覽", sections = {
                { title = "隱私權", items = {
                    "關閉**複製診斷資訊**視窗後，視窗內的報告會清空。標記選項會說明隊友能看到哪些內容。",
                }},
            }},
        { version = "1.9.23", date = "2026年12月30日", sections = {
                { title = "Next! 2.0 公告", items = {
                    "**1.x 系列最後一次更新。** 今天無需變更。即使關閉自動更新說明，每個帳號登入時也會看到一次公告。",
                    "輸入 **/qt 2.0** 查看適合已啟用插件的選用模組。下次更新需安裝 **Next! 和 Next! Connect**。",
                }},
                { title = "設定", items = {
                    "在**控制器模式**下，使用**滑桿**調整設定，避免開啟可能導致操作受阻的選單。",
                }},
            }},
        { version = "1.9.22", date = "2026年12月28日", sections = {
                { title = "目標搜尋", items = {
                    "如果未能選取任務或指南目標，**主按鈕**、對應的快捷鍵和 **Next! 巨集**會在該目標的名條出現時再次嘗試。移動時仍會繼續搜尋其他目標。",
                }},
            }},
        { version = "1.9.21", date = "2026年12月27日", sections = {
                { title = "目標搜尋", items = {
                    "移動時如果沒有找到目標，下次按鍵時 Next! 會繼續嘗試其他任務和指南目標。即使**我的目標**沒有新增任何名稱，**主按鈕**、對應的快捷鍵和 **Next! 巨集**也會共用搜尋進度。",
                }},
                { title = "WoW Forever", items = {
                    "如果缺少 **QuestieDB**，Next! 會在登入時顯示自己的提示視窗。在**控制器模式**下，開始移動時視窗會自動關閉。",
                }},
            }},
        { version = "1.9.20", date = "2026年12月24日", sections = {
                { title = "我的目標", items = {
                    "將**我的目標**納入搜尋後，你可以用**主按鈕**、對應的快捷鍵或 **Next! 巨集**再次選取已儲存的友方 NPC。",
                    "如果按一次無法搜尋整份清單，**主按鈕**會優先搜尋任務目標，再搜尋已儲存的目標。若只想搜尋自己的清單，請在**按鈕與目標列**中啟用**我的目標**按鈕。",
                    "移動時若找不到目標，下次按鍵會繼續搜尋清單中剩餘的名稱，即使清單很長也不會從頭開始。",
                }},
            }},
        { version = "1.9.19", date = "2026年12月23日", sections = {
                { title = "目標選擇器", items = {
                    "**新增 – WoW Forever 路線導航。** 啟用 **Shortest Path Forever** 和 **QuestieDB** 後，在非戰鬥狀態下**按住 Shift 並按滑鼠左鍵**點選任務目標或**我的目標**中的名稱，即可導航至最近的已知重生點。如果只有一個已知重生點，即使位於其他大陸，也可以導航。工具提示會顯示兩種點擊操作。",
                    "**新增 – 展開方向。** 水平快捷列可選擇**向下**展開目標選擇器。垂直快捷列可選擇**向左**或**向右**展開，也可以讓 Next! 自動選擇空間較大的一側。**箭頭**會顯示在按鈕朝向展開方向的一側，選擇器在螢幕邊緣換邊時，箭頭也會跟著移動。**Bartender4** 同樣適用。",
                    "現在可以在**我的目標**中儲存並選取友方 NPC，不會對其發動攻擊。",
                    "關閉**目標選擇器**後，移動時只會更新目標順序。若目前關注的任務沒有改變，更新路徑點時不再重新讀取任務日誌。",
                }},
                { title = "Questie", items = {
                    "移動 Questie 任務追蹤框時，**Next! 圖示**會跟著對應的任務一起移動。拖曳邊框縮小視窗時，放不下的圖示會立即隱藏，無須放開滑鼠按鍵。",
                }},
            }},
        { version = "1.9.18", date = "2026年12月22日", sections = {
                { title = "Questie", items = {
                    "**Next! 圖示**會配合 Questie 按鈕的大小調整，捲動清單時會與任務同步移動。縮小或隱藏任務追蹤框時，超出顯示範圍的圖示會立即消失。",
                }},
                { title = "意見回饋", items = {
                    "**複製診斷資訊**會選取回饋表單所需的文字。按 **Ctrl+C** 或 **Cmd+C** 複製。聯絡技術支援時請選擇**完整報告**。",
                }},
            }},
        { version = "1.9.17", date = "2026年12月21日", sections = {
                { title = "RareScanner", items = {
                    "在 WoW Forever 中，**區域搜尋**現在也會參考世界地圖上的 RareScanner 圖示，優先選取離你較近的稀有怪。",
                    "移除標記後，只搜尋已標記的稀有怪時就不會再選取牠。區域搜尋會記住牠的已知位置，直到你登出或重新載入介面。",
                }},
                { title = "WoW-Pro", items = {
                    "如果 Next! 無法讀取目前的指南步驟，**主按鈕**的提示就會暫時從啟用中的模組清單隱藏 WoW-Pro。",
                }},
            }},
        { version = "1.9.16", date = "2026年12月20日", sections = {
                { title = "RareScanner", items = {
                    "WoW Forever 的**稀有怪物選取**功能已恢復支援 RareScanner 1.60.1.24。Next! 使用標記位置和 QuestieDB 依距離排列目標，切換區域時無需繪製重生區域。你儲存的設定會重新生效。",
                }},
                { title = "WoW-Pro", items = {
                    "**新增 – WoW Forever。** 若 QuestieDB 能辨識練等指南目前的目標，主按鈕、對應的快捷鍵和 Next! 巨集都會將其納入搜尋。可在模組中關閉**跟隨 WoW-Pro 目標**。",
                }},
                { title = "OpenXP", items = {
                    "**新增 – WoW Forever。** 主按鈕、對應的快捷鍵和 Next! 巨集會搜尋 OpenXP 2.1.3 或更新版本提供的目標。暫停指南後，這些目標會從搜尋中移除。可在模組中關閉**跟隨 OpenXP 目標**。",
                }},
                { title = "更新說明", items = {
                    "**新增** – 點選最新版本下方的問題，了解哪裡可以閱讀其他插件的更新說明。",
                }},
            }},
        { version = "1.9.15", date = "2026年12月19日", sections = {
                { title = "RareScanner", items = {
                    "在 WoW Forever 中，若 RareScanner 使用 1.60.1.24 版新增的重生區域顯示功能，Next! 會暫時關閉並鎖定「**啟用稀有怪物選取**」，以減少切換區域時的卡頓。你的設定會保留。",
                }},
            }},
        { version = "1.9.14", date = "2026年12月19日", sections = {
                { title = "效能", items = {
                    "切換區域或子區域時，Next! 需要重新計算的目標更少。若 QuestieDB 缺少重生點資訊，Next! 只會重新查詢受影響的 NPC。",
                }},
            }},
        { version = "1.9.13", date = "2026年12月16日", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "請將 **QuestieDB** 單獨更新至 **1.1.15**，讓 Next! 顯示任務 92745 修正後的兩個目標。",
                }},
            }},
        { version = "1.9.12", date = "2026年12月16日", sections = {
                { title = "巨集", items = {
                    "快捷列上的 **Next! 巨集**不再使用 **/run**。使用這個巨集時無須再確認暴雪的指令碼警告。",
                }},
            }},
        { version = "1.9.11", date = "2026年12月15日", sections = {
                { title = "控制器 · WoW Forever", items = {
                    "使用控制器觸發 **Next! 巨集**時，即使隱藏了名條，也能再次選取你正面對的任務 NPC。",
                }},
            }},
        { version = "1.9.10", date = "2026年12月15日", sections = {
                { title = "控制器 · WoW Forever", items = {
                    "**新增** – **Next! 新手教學**現在支援遊戲手把。輸入 **/qt intro**，Mrrml 會教你如何透過按鍵或巨集使用 Next!，以及如何開啟目標選擇器。",
                }},
                { title = "巨集", items = {
                    "非戰鬥狀態下，**Next! 巨集**、主按鈕和對應的快捷鍵會依相同順序搜尋目標。如果找不到目標，可以用這三種方式中的任一種接續搜尋。",
                }},
            }},
        { version = "1.9.9", date = "2026年12月14日", sections = {
                { title = "巨集", items = {
                    "編輯巨集後，即使 WoW 暫時無法依名稱找到該巨集，**Next!** 的巨集仍會持續更新目標。",
                    "先輸入 **/qt macro off**，再輸入 **/qt macro**，即使 WoW 延遲確認變更且目標未變，巨集也能恢復運作。",
                }},
                { title = "目標搜尋", items = {
                    "區域名稱尚未載入時，搜尋會暫時保留可能位於目前區域的任務目標。Next! 會重新檢查，並從目前區域的搜尋結果中移除確認位於其他區域的目標。",
                }},
                { title = "Addon Gazette", items = {
                    "在 **Addon Gazette 1.1.1** 中，你可以依照新類別篩選 Next! 的更新說明。新匯入的項目會在所有語言下顯示正確的發布日期。",
                }},
            }},
        { version = "1.9.8", date = "2026年12月13日", sections = {
                { title = "巨集", items = {
                    "即使 WoW 延遲確認變更，**我的目標**、**ItemTree** 和 **Next! Rares** 的巨集仍會更新。找不到目標時，搜尋會略過太長的名稱並繼續。",
                    "**重設巨集**後，聊天視窗會分別列出已建立及等待確認的巨集。",
                }},
                { title = "目標搜尋", items = {
                    "任務載入延遲時，會保留**焦點**、已記住的名稱和上次確認的目標。",
                    "切換區域後，其他區域的目標仍會顯示在總覽中，但不會納入目前區域的搜尋。Next! 會重新取得缺少的位置資訊。",
                    "**ItemTree** 能辨識只有重音字母或西里爾字母大小寫不同的重複名稱。",
                }},
                { title = "任務追蹤器", items = {
                    "**任務追蹤器**整合發生錯誤時，巨集仍會更新。",
                    "移動或任務紀錄沒有變化時，Next! 減少了隱藏清單及名條不必要的更新。",
                }},
                { title = "更新說明", items = {
                    "拖曳標題列即可移動**更新說明**視窗。關閉選項後，視窗仍會保持開啟。按一下 **X** 即可關閉。",
                }},
            }},
        { version = "1.9.7", date = "2026年12月12日", sections = {
                { title = "巨集", items = {
                    "**新增 – 目標選擇器巨集。** 非戰鬥狀態下可用 **/qt picker** 開啟清單。戰鬥中請使用開啟目標選擇器的快捷鍵。",
                    "使用 **/reload** 後，即使魔獸世界延遲載入巨集資料，Next! 也會更新**快捷列上已有的巨集**。即使 WoW 延遲顯示新文字，巨集仍會隨任務變化而更新。",
                }},
                { title = "目標搜尋", items = {
                    "清單較長時，**我的目標**中的項目不再排擠主按鈕首次搜尋中的任務目標。找到交任務的 NPC 後會保持選取。",
                    "同時搜尋任務目標與個人目標時，只要順序不變，移動幾步後主按鈕就會接續上次的搜尋。重複的名稱不再影響任務目標的優先順序。",
                }},
                { title = "RareScanner", items = {
                    "**區域搜尋**會在幾秒後重新取得缺少的重生點。即使無法載入區域清單，仍可選取手動標記的稀有怪物為目標。",
                    "可以立即選取**已標記的稀有怪**，Next! 會分批載入牠們的重生點。",
                }},
                { title = "任務追蹤器", items = {
                    "焦點任務可交付後，即使未啟用 Queston Forever 整合，只要 Next! 能辨識交付任務的 NPC，按下 **選取焦點任務的目標** 快捷鍵即可選取該 NPC。",
                    "在 **/qt intro** 中選擇僅使用快捷鍵或巨集時，**任務追蹤器按鈕**的設定會維持不變。",
                }},
                { title = "操作與診斷", items = {
                    "介面仍在載入時放開**目標列**，目標列會保留上次的位置。",
                    "脫離戰鬥後，若 Next! 確認同一目標仍然有效，**目標選擇器**就會關閉。現在也可以在開啟選擇器之前離開教學。",
                    "若指定的**控制器按鍵**未生效，Next! 會顯示提示。可使用 **/qt debug** 檢查目標選擇器與主按鈕的按鍵設定。",
                    "已移除實驗性指令 **/qt macro position**，Next! 不再為此測試監聽按鍵。",
                    "**診斷資訊**可以區分已停用的追蹤器與戰鬥中隱藏的按鈕。本機錯誤報告會在七天後或 WoW 用戶端組建變更時清除。",
                    "**新增 – Addon Gazette 1.0。** 封存區會以你在 Next! 中選擇的語言顯示更新說明。從 1.9.7 版起，你可以依類型篩選變更。",
                }},
            }},
        { version = "1.9.6", date = "2026年12月11日", sections = {
                { title = "巨集", items = {
                    "使用**重設巨集**後，聊天視窗會列出新建立的巨集。",
                    "開啟**巨集視窗**時，Next! 會暫緩更新自己的巨集，讓你可以繼續編輯尚未儲存的內容。 手動修改巨集時，Next! 會提醒你先關閉巨集編輯器。",
                    "如果**角色專用巨集欄位**已滿，Next! 會在有空位時繼續設定。WoW 會顯示提示，告訴你如何在 Next! 選項中建立缺少的巨集。儲存第一個目標時會建立 **My Targets** 巨集。",
                    "欄位不足時，重設巨集會顯示還需騰出多少個角色專用巨集欄位。",
                }},
                { title = "目標選擇器", items = {
                    "戰鬥期間，暴雪快捷列上的 **Next! 巨集箭頭**會隱藏，脫離戰鬥後會重新顯示在巨集目前所在的位置。目標選擇器的快捷鍵在戰鬥中仍可使用。",
                }},
                { title = "任務追蹤器", items = {
                    "已啟用的**任務追蹤器整合**在**只用快捷鍵**模式下也會顯示羅盤。",
                    "戰鬥中會隱藏 **Questie 任務追蹤器的指南針按鈕**。戰鬥結束後，按鈕會重新出現在目前可見的任務旁。",
                }},
                { title = "登入", items = {
                    "Next! 會在登入後讀取任務日誌。首次設定時，**主按鈕**會保持隱藏，直到你在教學中選擇顯示方式或關閉邀請。",
                }},
                { title = "目標列與任務視窗", items = {
                    "**目標列鎖頭**只在按住 Shift 時檢查游標位置。**任務視窗**只在視窗可見且已啟用透明模式時檢查游標位置。",
                }},
            }},
        { version = "1.9.5", date = "2026年12月11日", sections = {
                { title = "巨集", items = {
                    "登入或切換角色時，Next! 會等到 WoW 確認已進入遊戲世界且暴雪設定已載入，再寫入自己的**角色專用巨集**。",
                }},
                { title = "相容性", items = {
                    "Next! 支援 **QuestieDB 1.1.13**，也可以繼續使用相容的舊版本。",
                }},
            }},
        { version = "1.9.4", date = "2026年12月9日", sections = {
                { title = "語言", items = {
                    "**新增：七種介面語言。** Next! 現已支援**巴西葡萄牙文、義大利文、韓文、日文、繁體中文（台灣）、俄文及拉丁美洲西班牙文**。預設使用《魔獸世界》的語言，可在**設定 → 一般 → 語言**中另選語言。",
                }},
                { title = "快捷列巨集", items = {
                    "**Bartender4** 快捷列上的 **Next!** 巨集現在也會顯示**目標選擇器箭頭**。",
                }},
            }},
    },
    ruRU = {
        { version = "1.9.24", date = "Предварительный обзор", sections = {
                { title = "Конфиденциальность", items = {
                    "При закрытии окна **Копировать диагностику** отчёт из него удаляется. В настройках меток указано, что видит группа.",
                }},
            }},
        { version = "1.9.23", date = "30 декабря 2026 г.", sections = {
                { title = "Анонс Next! 2.0", items = {
                    "**Последнее обновление ветки 1.x.** Сегодня ничего менять не нужно. Объявление появится один раз на учётную запись, даже если автопоказ описаний обновлений отключён.",
                    "Введите **/qt 2.0**, чтобы увидеть список плагинов для ваших активных аддонов. Со следующего обновления нужны **Next! и Next! Connect**.",
                }},
                { title = "Настройки", items = {
                    "В **режиме геймпада** меняй настройки с помощью **ползунков**. Так не откроется меню, которое могло блокировать управление.",
                }},
            }},
        { version = "1.9.22", date = "28 декабря 2026 г.", sections = {
                { title = "Поиск целей", items = {
                    "Если цель задания или путеводителя не нашлась, **главная кнопка**, её клавиша и **макрос Next!** повторят попытку, когда появится индикатор имени цели. Во время движения поиск остальных целей продолжится.",
                }},
            }},
        { version = "1.9.21", date = "27 декабря 2026 г.", sections = {
                { title = "Поиск целей", items = {
                    "Если во время движения Next! не нашёл цель, при следующем нажатии он проверит другие цели заданий и путеводителей. **Главная кнопка**, её клавиша и **макрос Next!** продолжают один и тот же поиск, даже если список **«Мои цели»** не добавил имён.",
                }},
                { title = "WoW Forever", items = {
                    "Если **QuestieDB** отсутствует, при входе в игру Next! показывает собственное уведомление. В **режиме геймпада** оно закрывается, как только персонаж начинает двигаться.",
                }},
            }},
        { version = "1.9.20", date = "24 декабря 2026 г.", sections = {
                { title = "Мои цели", items = {
                    "Если включить список **«Мои цели»** в поиск, сохранённых дружественных NPC можно повторно выбрать **главной кнопкой**, назначенной ей клавишей или **макросом Next!**.",
                    "Если за одно нажатие не удаётся проверить весь список, **главная кнопка** отдаёт приоритет целям заданий перед сохранёнными целями. Чтобы искать только в своём списке, включите кнопку **«Мои цели»** в разделе **«Кнопки и панель»**.",
                    "Если во время движения цель не найдена, при следующем нажатии поиск продолжится по оставшимся именам даже в длинном списке.",
                }},
            }},
        { version = "1.9.19", date = "23 декабря 2026 г.", sections = {
                { title = "Выбор цели", items = {
                    "**Новое – Маршруты в WoW Forever.** Включите **Shortest Path Forever** и **QuestieDB**. Вне боя **щёлкните левой кнопкой мыши с зажатой Shift** по цели задания или имени в разделе **Мои цели**. Вы увидите маршрут к ближайшей известной точке появления. Если известна только одна точка, она может быть и на другом континенте. В подсказке указаны оба действия.",
                    "**Новое – Направление открытия.** Окно выбора цели можно открывать **под** горизонтальной панелью. Для вертикальных панелей выберите **слева** или **справа** либо позвольте Next! выбрать сторону, где больше места. **Стрелка** на кнопке появляется со стороны открытия окна и меняет сторону вместе с ним у края экрана. Это работает и с **Bartender4**.",
                    "Теперь в **Мои цели** можно добавлять дружественных неигровых персонажей и выбирать их без атаки.",
                    "Если **окно выбора цели** закрыто, при движении обновляется только порядок целей. Смена путевой точки больше не вызывает повторное чтение журнала заданий, пока выбранное задание остаётся прежним.",
                }},
                { title = "Questie", items = {
                    "При перемещении окна отслеживания Questie **значки Next!** остаются рядом со своими заданиями. Когда вы тянете за край окна, чтобы уменьшить его, значки исчезают, как только перестают помещаться целиком.",
                }},
            }},
        { version = "1.9.18", date = "22 декабря 2026 г.", sections = {
                { title = "Questie", items = {
                    "**Значки Next!** подстраиваются под размер кнопок Questie и при прокрутке перемещаются вместе с заданиями. Если уменьшить или скрыть окно отслеживания заданий, значки за пределами видимой области сразу исчезнут.",
                }},
                { title = "Обратная связь", items = {
                    "Кнопка **Копировать данные диагностики** выделяет текст для формы обратной связи. Скопируйте его с помощью **Ctrl+C** или **Cmd+C**. Для поддержки выберите **Полный отчёт**.",
                }},
            }},
        { version = "1.9.17", date = "21 декабря 2026 г.", sections = {
                { title = "RareScanner", items = {
                    "В WoW Forever **поиск по зоне** теперь учитывает значки RareScanner на карте мира, чтобы в первую очередь выбирать ближайших редких существ.",
                    "Если снять метку, существо сразу исчезнет из поиска по меткам. Поиск по зоне запомнит известные места его появления до выхода из игры или перезагрузки интерфейса.",
                }},
                { title = "WoW-Pro", items = {
                    "Если Next! не удаётся прочитать текущий шаг руководства, подсказка **главной кнопки** временно перестаёт показывать WoW-Pro в списке активных модулей.",
                }},
            }},
        { version = "1.9.16", date = "20 декабря 2026 г.", sections = {
                { title = "RareScanner", items = {
                    "**Выбор редких существ** в WoW Forever снова работает с RareScanner 1.60.1.24. Next! сортирует цели по расстоянию с помощью отметок и QuestieDB и не рисует области появления при смене зоны. Сохранённая настройка снова действует.",
                }},
                { title = "WoW-Pro", items = {
                    "**Новое – WoW Forever.** Главная кнопка, её горячая клавиша и макрос Next! учитывают текущую цель руководства по прокачке, если её распознаёт QuestieDB. В разделе модулей можно отключить **Следовать целям WoW-Pro**.",
                }},
                { title = "OpenXP", items = {
                    "**Новое – WoW Forever.** Главная кнопка, её горячая клавиша и макрос Next! учитывают цели OpenXP версии 2.1.3 и выше. При приостановке руководства его цели исключаются из поиска. В разделе модулей можно отключить **Следовать целям OpenXP**.",
                }},
                { title = "Описание обновлений", items = {
                    "**Новое** – Нажмите на вопрос под последней версией, чтобы узнать, где читать об обновлениях других аддонов.",
                }},
            }},
        { version = "1.9.15", date = "19 декабря 2026 г.", sections = {
                { title = "RareScanner", items = {
                    "В WoW Forever Next! временно отключает и блокирует настройку **Включить выбор редких существ**, если RareScanner использует отображение областей появления из версии 1.60.1.24. Это помогает избежать зависаний при смене зоны. Ваш выбор сохраняется.",
                }},
            }},
        { version = "1.9.14", date = "19 декабря 2026 г.", sections = {
                { title = "Производительность", items = {
                    "При смене зоны или подзоны Next! пересчитывает меньше целей. Если в QuestieDB нет данных о точках появления, Next! повторно проверяет только соответствующих НИП.",
                }},
            }},
        { version = "1.9.13", date = "16 декабря 2026 г.", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Отдельно обновите **QuestieDB** до версии **1.1.15**, чтобы Next! мог показать обе исправленные цели задания 92745.",
                }},
            }},
        { version = "1.9.12", date = "16 декабря 2026 г.", sections = {
                { title = "Макросы", items = {
                    "**Макрос Next!** на панели команд больше не использует **/run**. Теперь для его запуска не нужно подтверждать предупреждение Blizzard о скриптах.",
                }},
            }},
        { version = "1.9.11", date = "15 декабря 2026 г.", sections = {
                { title = "Геймпад · WoW Forever", items = {
                    "Теперь **макрос Next!** при игре с геймпадом снова выбирает в цель персонажа задания, на которого вы смотрите, даже если индикаторы здоровья скрыты.",
                }},
            }},
        { version = "1.9.10", date = "15 декабря 2026 г.", sections = {
                { title = "Геймпад · WoW Forever", items = {
                    "**Новое** – **Обучение Next!** теперь можно пройти с геймпадом. Введи **/qt intro**, и Мррмл покажет, как использовать Next! с помощью кнопки или макроса и открывать окно выбора цели.",
                }},
                { title = "Макросы", items = {
                    "Вне боя **макрос Next!**, основная кнопка и назначенная ей клавиша ищут цели в одном порядке. Если цель не найдена, продолжить поиск с того же места можно любым из трёх способов.",
                }},
            }},
        { version = "1.9.9", date = "14 декабря 2026 г.", sections = {
                { title = "Макросы", items = {
                    "Макросы **Next!** продолжают обновлять цели, даже если после изменения WoW некоторое время не находит макрос по имени.",
                    "После команд **/qt macro off** и **/qt macro** макрос снова работает, даже если WoW подтверждает изменение с задержкой, а цель остаётся прежней.",
                }},
                { title = "Поиск целей", items = {
                    "Если названия зон ещё не загрузились, в поиске остаются цели заданий, которые могут находиться в текущей зоне. Next! повторно проверяет зоны и исключает из местного поиска цели, которые точно находятся в других зонах.",
                }},
                { title = "Addon Gazette", items = {
                    "В **Addon Gazette 1.1.1** можно фильтровать описания обновлений Next! по новым категориям. Для новых импортированных записей на всех языках отображается правильная дата выпуска.",
                }},
            }},
        { version = "1.9.8", date = "13 декабря 2026 г.", sections = {
                { title = "Макросы", items = {
                    "**Мои цели**, **ItemTree** и **Next! Rares** обновляют макросы, даже если WoW подтверждает изменения с задержкой. После неудачной попытки поиск пропускает слишком длинные имена.",
                    "Команда **Сбросить макросы** выводит в чат отдельные списки созданных макросов и тех, для которых ещё нет подтверждения.",
                }},
                { title = "Поиск целей", items = {
                    "Если задание загружается с задержкой, сохраняются **фокус**, запомненные имена и последние известные цели.",
                    "При смене зоны цели из других зон остаются в списке, но исключаются из местного поиска. Next! повторно запрашивает недостающие данные о местоположении.",
                    "**ItemTree** распознаёт повторяющиеся имена независимо от регистра кириллицы и латинских букв с диакритическими знаками.",
                }},
                { title = "Трекер заданий", items = {
                    "Ошибка интеграции с **трекером заданий** больше не мешает обновлению макросов.",
                    "При движении или неизменном журнале заданий Next! реже обновляет скрытые списки и индикаторы имён.",
                }},
                { title = "Список изменений", items = {
                    "Перетащите окно **Список изменений** за строку заголовка. Оно останется открытым после закрытия настроек. Чтобы закрыть окно, нажмите **X**.",
                }},
            }},
        { version = "1.9.7", date = "12 декабря 2026 г.", sections = {
                { title = "Макросы", items = {
                    "**Новое – Макрос выбора цели.** Вне боя список открывается командой **/qt picker**. В бою используйте назначенную клавишу выбора цели.",
                    "После **/reload** Next! обновляет **макрос на панели команд**, даже если WoW загружает данные макросов с задержкой. Даже если WoW показывает новый текст с задержкой, макрос продолжает обновляться при изменении заданий.",
                }},
                { title = "Поиск целей", items = {
                    "В длинных списках записи из списка **Мои цели** больше не вытесняют цели заданий при первом поиске основной кнопкой. Найденный персонаж для сдачи задания остаётся выбранным.",
                    "При совместном поиске личных целей и целей заданий главная кнопка продолжает поиск после нескольких шагов, если порядок не изменился. Повторяющиеся имена больше не влияют на приоритет целей заданий.",
                }},
                { title = "RareScanner", items = {
                    "**Поиск в зоне** повторно запрашивает недостающие точки появления через несколько секунд. Если список зоны не загрузился, вы по-прежнему можете брать в цель редких существ, отмеченных вручную.",
                    "**Отмеченных редких существ** можно выбрать сразу. Next! загружает точки их появления небольшими группами.",
                }},
                { title = "Трекер заданий", items = {
                    "Когда приоритетное задание можно сдать, команда **Выбрать цель приоритетного задания** выбирает в цель нужного персонажа, если Next! удалось его определить. Это работает и без интеграции с Queston Forever.",
                    "Выбор режима «Только горячие клавиши» или макроса в **/qt intro** больше не меняет настройки **кнопок трекера заданий**.",
                }},
                { title = "Управление и диагностика", items = {
                    "Если отпустить **панель целей** во время загрузки интерфейса, она сохранит последнюю позицию.",
                    "После боя окно **выбора цели** закроется, если Next! подтвердит, что та же цель всё ещё подходит. Обучение можно завершить и до открытия окна.",
                    "Next! предупредит, если назначенная **кнопка геймпада** не активна. Проверьте назначения для выбора цели и основной кнопки командой **/qt debug**.",
                    "Экспериментальная команда **/qt macro position** удалена. Next! больше не отслеживает нажатия клавиш для этого теста.",
                    "**Диагностика** отличает отключённые трекеры от кнопок, скрытых в бою. Локальные отчёты об ошибках удаляются через семь дней или при смене сборки WoW.",
                    "**Новое – Addon Gazette 1.0.** В архиве описания обновлений отображаются на языке, выбранном в Next! Начиная с версии 1.9.7 изменения можно фильтровать по типу.",
                }},
            }},
        { version = "1.9.6", date = "11 декабря 2026 г.", sections = {
                { title = "Макросы", items = {
                    "При нажатии **Сбросить макросы** в чате отображаются названия вновь созданных макросов.",
                    "Пока открыто **окно макросов**, Next! откладывает обновление своих макросов, и вы можете продолжать редактировать черновик. При ручном изменении макросов Next! напоминает, что сначала нужно закрыть редактор.",
                    "Если все **ячейки макросов персонажа** заняты, Next! продолжит настройку, когда освободится ячейка. Окно WoW подскажет, где в настройках Next! можно создать недостающие макросы. Макрос **My Targets** создаётся при сохранении первой цели.",
                    "Если места мало, при сбросе макросов вы увидите, сколько ещё ячеек макросов персонажа нужно освободить.",
                }},
                { title = "Выбор цели", items = {
                    "В бою **стрелка макроса Next!** на панелях команд Blizzard скрывается. После боя она снова появляется в текущей ячейке макроса. Клавиша выбора цели работает и в бою.",
                }},
                { title = "Трекер заданий", items = {
                    "У включённых **интеграций с трекерами заданий** компасы видны и в режиме **Только клавишей**.",
                    "**Компасы в трекере Questie** скрываются во время боя. После боя они снова появляются рядом с заданиями, которые сейчас видны в трекере.",
                }},
                { title = "Вход в игру", items = {
                    "Next! читает журнал заданий после входа в игру. При первой настройке **главная кнопка** скрыта, пока вы не выберете режим отображения в обучении или не закроете приглашение.",
                }},
                { title = "Панель целей и окно заданий", items = {
                    "**Замок панели** проверяет положение курсора только при нажатой клавише Shift. **Окно заданий** проверяет его только тогда, когда окно видно и включена прозрачность.",
                }},
            }},
        { version = "1.9.5", date = "11 декабря 2026 г.", sections = {
                { title = "Макросы", items = {
                    "При входе в игру или смене персонажа Next! записывает свои **макросы персонажа** после того, как WoW сообщит о входе в мир и загрузке настроек Blizzard.",
                }},
                { title = "Совместимость", items = {
                    "Next! поддерживает **QuestieDB 1.1.13**. Можно продолжать использовать совместимую версию более раннего выпуска.",
                }},
            }},
        { version = "1.9.4", date = "9 декабря 2026 г.", sections = {
                { title = "Языки", items = {
                    "**Новое – Семь дополнительных языков.** В Next! добавлены **бразильский португальский, итальянский, корейский, японский, традиционный китайский (Тайвань), русский и латиноамериканский испанский**. По умолчанию Next! использует язык WoW. Выбрать другой можно в разделе **Настройки → Общие → Язык**.",
                }},
                { title = "Макрос на панели команд", items = {
                    "**Стрелка выбора цели** теперь отображается и у макроса **Next!** на панелях команд **Bartender4**.",
                }},
            }},
    },
    esMX = {
        { version = "1.9.24", date = "Vista previa", sections = {
                { title = "Privacidad", items = {
                    "Al cerrar **Copiar diagnóstico**, se borra el informe de la ventana. Las opciones de marcado explican qué puede ver tu grupo.",
                }},
            }},
        { version = "1.9.23", date = "30 de diciembre de 2026", sections = {
                { title = "Anuncio de Next! 2.0", items = {
                    "**Última actualización de la serie 1.x.** Hoy no tienes que cambiar nada. El anuncio aparece una vez por cuenta aunque desactives las notas automáticas.",
                    "Abre **/qt 2.0** y consulta tu lista personalizada de plugins opcionales. En la próxima actualización necesitarás **Next! y Next! Connect**.",
                }},
                { title = "Opciones", items = {
                    "En el **modo de control**, usa los **deslizadores** para cambiar las opciones. Así evitas abrir un menú que podía bloquear los controles.",
                }},
            }},
        { version = "1.9.22", date = "28 de diciembre de 2026", sections = {
                { title = "Búsqueda de objetivos", items = {
                    "Si la búsqueda no encuentra un objetivo de misión o de guía, el **botón principal**, su atajo de teclado y la **macro de Next!** vuelven a intentarlo cuando aparece su placa de nombre. La búsqueda continúa con los demás objetivos mientras te mueves.",
                }},
            }},
        { version = "1.9.21", date = "27 de diciembre de 2026", sections = {
                { title = "Búsqueda de objetivos", items = {
                    "Si Next! no encuentra un objetivo mientras te mueves, probará otros objetivos de misiones y guías en el siguiente intento. El **botón principal**, su atajo de teclado y la **macro de Next!** comparten el progreso incluso cuando **Mis objetivos** no aporta nombres.",
                }},
                { title = "WoW Forever", items = {
                    "Si falta **QuestieDB**, Next! muestra su propio aviso al iniciar sesión. En **modo de control**, el aviso se cierra en cuanto empiezas a moverte.",
                }},
            }},
        { version = "1.9.20", date = "24 de diciembre de 2026", sections = {
                { title = "Mis objetivos", items = {
                    "Si incluyes **Mis objetivos** en la búsqueda, puedes volver a seleccionar a los PNJ amistosos guardados con el **botón principal**, su atajo de teclado o la **macro de Next!**.",
                    "Si una pulsación no basta para revisar toda la lista, el **botón principal** da prioridad a los objetivos de misión sobre los guardados. Para buscar solo en tu lista, activa el botón **Mis objetivos** en **Botones y barra**.",
                    "Si no encuentras un objetivo mientras te mueves, la siguiente pulsación continúa la búsqueda con los nombres restantes de la lista.",
                }},
            }},
        { version = "1.9.19", date = "23 de diciembre de 2026", sections = {
                { title = "Selector de objetivos", items = {
                    "**Nuevo – Rutas en WoW Forever.** Con **Shortest Path Forever** y **QuestieDB** activos, usa **Mayús + clic izquierdo** fuera de combate sobre un objetivo de misión o un nombre de **Mis objetivos**. Verás la ruta al punto de aparición conocido más cercano, incluso en otro continente si solo se conoce uno. La descripción muestra ambas acciones.",
                    "**Nuevo – Dirección de apertura.** Puedes abrir el selector **debajo** de una barra horizontal. En las barras verticales, elige **izquierda** o **derecha**, o deja que Next! elija el lado con más espacio. La **flecha** aparece en el lado del botón donde se abre el selector y cambia de lado con él cerca del borde de la pantalla. También funciona con **Bartender4**.",
                    "Ahora puedes guardar y seleccionar PNJ amistosos en **Mis objetivos** sin atacarlos.",
                    "Con el **selector de objetivos** cerrado, al moverte solo cambia el orden de los objetivos. Los cambios de punto de ruta ya no hacen que se vuelva a leer el registro de misiones si la misión enfocada sigue siendo la misma.",
                }},
                { title = "Questie", items = {
                    "Los **íconos de Next!** se quedan junto a sus misiones al mover el rastreador de Questie. Si arrastras el borde para hacerlo más pequeño, los íconos desaparecen en cuanto dejan de caber.",
                }},
            }},
        { version = "1.9.18", date = "22 de diciembre de 2026", sections = {
                { title = "Questie", items = {
                    "Los **íconos de Next!** se ajustan al tamaño de los botones de Questie y se mueven con las misiones al desplazarte por la lista. Al reducir u ocultar el rastreador, los íconos que quedan fuera del área visible desaparecen de inmediato.",
                }},
                { title = "Comentarios", items = {
                    "**Copiar diagnóstico** selecciona el texto para el formulario de comentarios. Cópialo con **Ctrl+C** o **Cmd+C**. Para soporte técnico, elige **Todo**.",
                }},
            }},
        { version = "1.9.17", date = "21 de diciembre de 2026", sections = {
                { title = "RareScanner", items = {
                    "En WoW Forever, la **búsqueda de zona** también usa los íconos de RareScanner del mapa del mundo para dar prioridad a las criaturas raras más cercanas.",
                    "Si quitas una marca, esa criatura deja de aparecer al buscar solo las marcadas. La búsqueda de zona recuerda sus ubicaciones conocidas hasta que cierres sesión o recargues la interfaz.",
                }},
                { title = "WoW-Pro", items = {
                    "Si Next! no puede leer el paso actual de tu guía, el **botón maestro** deja de mostrar WoW-Pro como activo hasta que pueda volver a leerlo.",
                }},
            }},
        { version = "1.9.16", date = "20 de diciembre de 2026", sections = {
                { title = "RareScanner", items = {
                    "La **búsqueda de criaturas raras** vuelve a funcionar con RareScanner 1.60.1.24 en WoW Forever. Next! usa las marcas y QuestieDB para ordenar los objetivos por distancia sin dibujar áreas de aparición al cambiar de zona. Se vuelve a aplicar tu configuración guardada.",
                }},
                { title = "WoW-Pro", items = {
                    "**Nuevo – WoW Forever.** El botón principal, su atajo y la macro de Next! incluyen el objetivo actual de la guía de subida de nivel si QuestieDB lo reconoce. Puedes desactivar **Seguir los objetivos de WoW-Pro** en Módulos.",
                }},
                { title = "OpenXP", items = {
                    "**Nuevo – WoW Forever.** El botón principal, su atajo y la macro de Next! incluyen los objetivos de OpenXP 2.1.3 o posterior. Al pausar la guía se quitan sus objetivos. Puedes desactivar **Seguir los objetivos de OpenXP** en Módulos.",
                }},
                { title = "Notas del parche", items = {
                    "**Nuevo** – Haz clic en la pregunta debajo de la versión más reciente para saber dónde leer las novedades de otros complementos.",
                }},
            }},
        { version = "1.9.15", date = "19 de diciembre de 2026", sections = {
                { title = "RareScanner", items = {
                    "En WoW Forever, Next! desactiva y bloquea temporalmente **Activar la búsqueda de criaturas raras** cuando RareScanner usa las áreas de aparición introducidas en la versión 1.60.1.24. Esto ayuda a evitar bloqueos al cambiar de zona. Se conserva tu configuración.",
                }},
            }},
        { version = "1.9.14", date = "19 de diciembre de 2026", sections = {
                { title = "Rendimiento", items = {
                    "Next! recalcula menos objetivos al cambiar de zona o subzona. Si faltan puntos de aparición en QuestieDB, solo vuelve a consultar los PNJ afectados.",
                }},
            }},
        { version = "1.9.13", date = "16 de diciembre de 2026", sections = {
                { title = "WoW Forever 1.60.1.71427", items = {
                    "Actualiza **QuestieDB** por separado a la versión **1.1.15** para que Next! pueda mostrar los dos objetivos corregidos de la misión 92745.",
                }},
            }},
        { version = "1.9.12", date = "16 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "La **macro de Next!** de la barra de acción ya no usa **/run**. Puedes usarla sin aceptar la advertencia de Blizzard sobre scripts.",
                }},
            }},
        { version = "1.9.11", date = "15 de diciembre de 2026", sections = {
                { title = "Control · WoW Forever", items = {
                    "Al usar la **macro de Next!** con el control, puedes volver a seleccionar al PNJ de misión que tienes enfrente aunque las placas de nombre estén ocultas.",
                }},
            }},
        { version = "1.9.10", date = "15 de diciembre de 2026", sections = {
                { title = "Control · WoW Forever", items = {
                    "**Nuevo** – La **introducción de Next!** ahora es compatible con controles. Escribe **/qt intro** y Mrrml te mostrará cómo usar Next! con un botón o una macro y abrir el selector de objetivos.",
                }},
                { title = "Macros", items = {
                    "Fuera de combate, la **macro de Next!**, el botón principal y su atajo de teclado buscan objetivos en el mismo orden. Si no encuentras ninguno, puedes continuar la búsqueda con cualquiera de los tres.",
                }},
            }},
        { version = "1.9.9", date = "14 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "Las macros de **Next!** siguen actualizando sus objetivos si WoW tarda en encontrar una macro por su nombre tras un cambio.",
                    "Al usar **/qt macro off** y luego **/qt macro**, la macro vuelve a funcionar aunque WoW tarde en confirmar el cambio y el objetivo siga siendo el mismo.",
                }},
                { title = "Selección de objetivos", items = {
                    "Si faltan nombres de zonas, la búsqueda local mantiene los posibles objetivos de misión de la zona. Next! vuelve a comprobarlos y excluye los que están en otras zonas.",
                }},
                { title = "Addon Gazette", items = {
                    "En **Addon Gazette 1.1.1** puedes filtrar las notas del parche de Next! por las nuevas categorías. Las entradas recién importadas muestran la fecha de lanzamiento correcta en todos los idiomas.",
                }},
            }},
        { version = "1.9.8", date = "13 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "**Mis objetivos**, **ItemTree** y **Next! Rares** actualizan sus macros aunque WoW tarde en confirmar los cambios. Si la búsqueda falla, continúa aunque un nombre sea demasiado largo.",
                    "**Restablecer macros** muestra por separado en el chat las macros creadas y las pendientes de confirmación.",
                }},
                { title = "Selección de objetivos", items = {
                    "Si una misión tarda en cargar, conserva el **foco**, los nombres aprendidos y los últimos objetivos conocidos.",
                    "Al cambiar de zona, los objetivos de otras zonas siguen en la lista, pero se excluyen de la búsqueda local. Next! vuelve a consultar las ubicaciones que faltan.",
                    "**ItemTree** reconoce nombres duplicados aunque cambien las mayúsculas de las letras acentuadas o cirílicas.",
                }},
                { title = "Seguimiento de misiones", items = {
                    "Un error de integración del **seguimiento de misiones** ya no interrumpe la actualización de las macros.",
                    "Next! actualiza con menos frecuencia las listas ocultas y las placas de nombre al moverte o si el registro de misiones no cambia.",
                }},
                { title = "Notas del parche", items = {
                    "Arrastra la ventana de **Notas del parche** desde la barra de título. Seguirá abierta al cerrar las opciones. Haz clic en **X** para cerrarla.",
                }},
            }},
        { version = "1.9.7", date = "12 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "**Nuevo – Macro del selector de objetivos.** Usa **/qt picker** para abrir la lista fuera de combate. En combate, usa el atajo para abrir el selector de objetivos.",
                    "Después de usar **/reload**, Next! actualiza la **macro de la barra de acción** aunque WoW tarde en cargar los datos de las macros. Si WoW tarda en mostrar el texto nuevo, la macro se sigue actualizando cuando cambian tus misiones.",
                }},
                { title = "Selección de objetivos", items = {
                    "En listas largas, **Mis objetivos** ya no desplaza a los objetivos de misión de la primera búsqueda del botón principal. Si se encuentra al PNJ de entrega, se mantiene seleccionado.",
                    "Al buscar objetivos personales y de misión a la vez, el botón principal continúa la búsqueda tras unos pasos si el orden sigue igual. Los nombres repetidos ya no alteran la prioridad de los objetivos de misión.",
                }},
                { title = "RareScanner", items = {
                    "La **búsqueda por zona** vuelve a consultar los puntos de aparición faltantes después de unos segundos. Si no se carga la lista de la zona, puedes seguir seleccionando a las criaturas raras marcadas manualmente.",
                    "Puedes seleccionar al instante las **criaturas poco comunes marcadas** mientras Next! carga sus puntos de aparición en pequeños grupos.",
                }},
                { title = "Seguimiento de misiones", items = {
                    "Cuando puedas entregar la misión enfocada, **Seleccionar objetivo de la misión enfocada** seleccionará al PNJ de entrega si Next! puede identificarlo, incluso sin la integración con Queston Forever.",
                    "Si eliges solo atajos de teclado o la macro en **/qt intro**, se conservan los ajustes de los **botones del seguimiento de misiones**.",
                }},
                { title = "Controles y diagnóstico", items = {
                    "La **barra de objetivos** conserva su última posición si la sueltas mientras se carga la interfaz.",
                    "El **selector de objetivos** puede cerrarse tras el combate si Next! confirma que el mismo objetivo sigue siendo válido. También puedes salir del tutorial antes de abrir el selector.",
                    "Next! te avisa si un **botón del control** queda inactivo después de asignarlo. Usa **/qt debug** para revisar los atajos del selector y del botón principal.",
                    "Se ha retirado el comando experimental **/qt macro position** y ya no se escuchan pulsaciones para esta prueba.",
                    "El **diagnóstico** distingue los rastreadores desactivados de los botones ocultos en combate. Los informes locales caducan a los siete días o al cambiar la compilación de WoW.",
                    "**Nuevo – Addon Gazette 1.0.** El archivo muestra las notas del parche en el idioma que elegiste en Next! A partir de la versión 1.9.7 puedes filtrar los cambios por tipo.",
                }},
            }},
        { version = "1.9.6", date = "11 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "**Restablecer macros** muestra en el chat las macros que se acaban de crear.",
                    "Next! aplaza las actualizaciones de sus macros mientras la **ventana de macros** está abierta para que puedas seguir editando tu borrador. Al modificar macros manualmente, Next! te recuerda que cierres primero el editor.",
                    "Si todos los **espacios para macros de personaje** están ocupados, Next! retoma la configuración cuando se libera uno. Un aviso de WoW indica dónde crear las macros faltantes en las opciones de Next!. La macro **My Targets** se crea al guardar el primer objetivo.",
                    "Si falta espacio, al restablecer las macros verás cuántos espacios de macros de personaje más debes liberar.",
                }},
                { title = "Selector de objetivos", items = {
                    "La **flecha de la macro de Next!** en las barras de acción de Blizzard se oculta en combate y después vuelve a la casilla actual de la macro. El atajo del selector de objetivos sigue funcionando en combate.",
                }},
                { title = "Seguimiento de misiones", items = {
                    "Las **integraciones con rastreadores de misiones** que actives también muestran sus brújulas en el modo **Solo atajo**.",
                    "Las **brújulas del rastreador de Questie** se ocultan durante el combate. Al terminar, vuelven a aparecer junto a las misiones visibles.",
                }},
                { title = "Inicio de sesión", items = {
                    "Next! lee el registro de misiones después de iniciar sesión. En la configuración inicial, el **botón principal** permanece oculto hasta que eliges cómo mostrarlo en el tutorial o cierras la invitación.",
                }},
                { title = "Barra de objetivos y ventana de misiones", items = {
                    "El **candado de la barra** comprueba la posición del cursor solo mientras mantienes presionada Mayús. La **ventana de misiones** solo la comprueba cuando está visible y la transparencia está activada.",
                }},
            }},
        { version = "1.9.5", date = "11 de diciembre de 2026", sections = {
                { title = "Macros", items = {
                    "Al iniciar sesión o cambiar de personaje, Next! espera a que WoW confirme la entrada al mundo y la carga de los ajustes de Blizzard antes de escribir sus **macros de personaje**.",
                }},
                { title = "Compatibilidad", items = {
                    "Next! es compatible con **QuestieDB 1.1.13**. Puedes seguir usando una versión anterior compatible.",
                }},
            }},
        { version = "1.9.4", date = "9 de diciembre de 2026", sections = {
                { title = "Idiomas", items = {
                    "**Nuevo – Siete idiomas adicionales.** Next! ya está disponible en **portugués de Brasil, italiano, coreano, japonés, chino tradicional (Taiwán), ruso y español de Latinoamérica**. De forma predeterminada, Next! usa el idioma de WoW. Puedes elegir otro en **Configuración → General → Idioma**.",
                }},
                { title = "Macro de la barra de acción", items = {
                    "La **flecha del selector de objetivos** también aparece en la macro **Next!** de las barras de acción de **Bartender4**.",
                }},
            }},
    },
}

NS.GazetteReleases = {
    ["1.9.24"] = {types={{"changed"}}},
    ["1.9.23"] = {date="2026-12-30", types={{"added", "important"}, {"fixed"}}},
    ["1.9.22"] = {date="2026-12-28", types={{"fixed"}}},
    ["1.9.21"] = {date="2026-12-27", types={{"fixed"}, {"fixed"}}},
    ["1.9.20"] = {date="2026-12-24", types={{"fixed", "fixed", "fixed"}}},
    ["1.9.19"] = {date="2026-12-23", types={{"added", "added", "added", "changed"}, {"fixed"}}},
    ["1.9.18"] = {date="2026-12-22", types={{"fixed"}, {"fixed"}}},
    ["1.9.17"] = {date="2026-12-21", types={{"changed", "changed"}, {"fixed"}}},
    ["1.9.16"] = {date="2026-12-20", types={{"fixed"}, {"added"}, {"added"}, {"added"}}},
    ["1.9.15"] = {date="2026-12-19", types={{"important"}}},
    ["1.9.14"] = {date="2026-12-19", types={{"fixed"}}},
    ["1.9.13"] = {date="2026-12-16", types={{"important"}}},
    ["1.9.12"] = {date="2026-12-16", types={{"fixed"}}},
    ["1.9.11"] = {date="2026-12-15", types={{"fixed"}}},
    ["1.9.10"] = {date="2026-12-15", types={{"added"}, {"changed"}}},
    ["1.9.9"] = {date="2026-12-14", types={{"fixed", "fixed"}, {"fixed"}, {"changed"}}},
    ["1.9.8"] = {date="2026-12-13", types={{"fixed", "changed"}, {"fixed", "fixed", "fixed"}, {"fixed", "changed"}, {"changed"}}},
    ["1.9.7"] = {date="2026-12-12", types={{"added", "fixed"}, {"fixed", "fixed"}, {"fixed", "changed"}, {"fixed", "fixed"}, {"fixed", "fixed", "changed", "important", "changed", "added"}}},
    ["1.9.6"] = {date="2026-12-11"},
    ["1.9.5"] = {date="2026-12-11"},
    ["1.9.4"] = {date="2026-12-09"},
    ["1.9.3"] = {date="2026-12-07"},
    ["1.9.2"] = {date="2026-12-07"},
    ["1.9.1"] = {date="2026-12-04"},
    ["1.9.0"] = {date="2026-12-03"},
    ["1.8.7"] = {date="2026-11-30"},
    ["1.8.6"] = {date="2026-11-30"},
    ["1.8.5"] = {date="2026-11-28"},
    ["1.8.4"] = {date="2026-11-27"},
    ["1.8.3"] = {date="2026-11-26"},
    ["1.8.2"] = {date="2026-11-25"},
    ["1.8.1"] = {date="2026-11-24"},
    ["1.8.0"] = {date="2026-11-24"},
    ["1.7.5"] = {date="2026-11-22"},
    ["1.7.4"] = {date="2026-11-21"},
    ["1.7.3"] = {date="2026-11-20"},
    ["1.7.2"] = {date="2026-11-19"},
    ["1.7.1"] = {date="2026-11-19"},
    ["1.7.0"] = {date="2026-11-19"},
    ["1.6.1"] = {date="2026-11-15"},
    ["1.6.0"] = {date="2026-11-10"},
    ["1.5.1"] = {date="2026-11-03"},
    ["1.5.0"] = {date="2026-11-03"},
    ["1.4.2"] = {date="2026-11-03"},
    ["1.4.1"] = {date="2026-11-02"},
    ["1.4.0"] = {date="2026-10-30"},
    ["1.3.0"] = {date="2026-10-29"},
    ["1.2.9"] = {date="2026-10-28"},
    ["1.2.8"] = {date="2026-10-16"},
    ["1.2.7"] = {date="2026-10-15"},
    ["1.2.6"] = {date="2026-10-12"},
    ["1.2.5"] = {date="2026-10-09"},
    ["1.2.4"] = {date="2026-10-04"},
    ["1.2.3"] = {date="2026-10-03"},
    ["1.2.2"] = {date="2026-10-03"},
    ["1.2.1"] = {date="2026-10-02"},
    ["1.2.0"] = {date="2026-09-30"},
    ["1.1.0"] = {date="2026-09-28"},
    ["1.0.22"] = {date="2026-09-28"},
    ["1.0.16"] = {date="2026-09-27"},
    ["1.0.15"] = {date="2026-09-27"},
    ["1.0.13"] = {date="2026-09-25"},
    ["1.0.12"] = {date="2026-09-25"},
    ["1.0.11"] = {date="2026-09-25"},
}

-- Reuse entries published before these translations were added.
local historySources = {
    ptBR = {locale = "enUS", translated = 21},
    itIT = {locale = "enUS", translated = 21},
    koKR = {locale = "enUS", translated = 21},
    jaJP = {locale = "enUS", translated = 21},
    zhTW = {locale = "enUS", translated = 21},
    ruRU = {locale = "enUS", translated = 21},
    esMX = {locale = "esES", translated = 21},
}
for locale, fallback in pairs(historySources) do
    local history = NS.PatchNotesData[fallback.locale]
    for index = fallback.translated + 1, #history do
        history[index].locale = fallback.locale
        table.insert(NS.PatchNotesData[locale], history[index])
    end
end
