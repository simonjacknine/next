# Next – Patchnotes

Spielerchronik ab der ersten belegten Veröffentlichung. Die neueste Version steht oben. Historische Angaben zu Downloads und QuestieDB gelten jeweils für die genannte Version.

[English](docs/changelog/enUS.md) · [Español (España)](docs/changelog/esES.md) · [Français](docs/changelog/frFR.md) · [Türkçe](docs/changelog/trTR.md) · [简体中文](docs/changelog/zhCN.md) · [Português (Brasil)](docs/changelog/ptBR.md) · [Italiano](docs/changelog/itIT.md) · [한국어](docs/changelog/koKR.md) · [日本語](docs/changelog/jaJP.md) · [繁體中文](docs/changelog/zhTW.md) · [Русский](docs/changelog/ruRU.md) · [Español (Latinoamérica)](docs/changelog/esMX.md)

## 2.0.0 – Vorschau

### Next! 2.0
- Installiere und aktiviere **Next!** und **Next! Connect** gemeinsam. Wähle nur die **Next! for …**-Plugins für Addons aus, die du mit Next! nutzen möchtest. <!-- gazette:important -->
- Das Willkommensfenster erscheint einmal pro Account. Mit **/qt 2.0** siehst du deine installierten Addons und welche optionalen Plugins noch fehlen. <!-- gazette:added -->
- Die **Ankündigung zu 2.0** kannst du im Willkommensfenster nachlesen. <!-- gazette:added -->

### Einstellungen
- Im **Gamepad-Modus** ersetzen **Schieberegler** die Auswahlmenüs, die deine Eingaben in den Einstellungen blockieren konnten. <!-- gazette:fixed -->

### Datenschutz
- Beim Schließen von **Diagnose kopieren** wird der Bericht im Fenster gelöscht. Die Markierungsoptionen erklären, was deine Gruppe sehen kann. <!-- gazette:changed -->

## 1.9.22 – 28.12.2026

### Zielsuche
- Nach einem Fehlversuch berücksichtigen der **Master-Button**, sein Tastenkürzel und das **Next!-Makro** ein Quest- oder Guide-Ziel erneut, sobald sein Namensbalken erscheint. Beim Weiterlaufen bleiben die übrigen Ziele in der Suche. <!-- gazette:fixed -->

## 1.9.21 – 27.12.2026

### Zielsuche
- Findet Next! beim Laufen kein Ziel, prüft es beim nächsten Versuch weitere Quest- und Guide-Ziele. Der **Master-Button**, sein Tastenkürzel und das **Next!-Makro** teilen sich den Suchfortschritt auch ohne **Meine Ziele**. <!-- gazette:fixed -->

### WoW Forever
- Fehlt **QuestieDB**, zeigt Next! beim Einloggen einen eigenen Hinweis. Im **Gamepad-Modus** schließt er sich, sobald du losläufst. <!-- gazette:fixed -->

## 1.9.20 – 24.12.2026

### Meine Ziele
- Wenn du **Meine Ziele** in die Suche einbeziehst, kannst du gespeicherte freundliche NPCs mit dem **Master-Button**, seinem Tastenkürzel oder dem **Next!-Makro** erneut anvisieren. <!-- gazette:fixed -->
- Wenn ein Klick nicht für alle Ziele reicht, gibt der **Master-Button** Questzielen Vorrang vor gespeicherten Zielen. Möchtest du nur deine eigene Liste durchsuchen, aktiviere unter **Buttons & Leiste** den Button **Meine Ziele**. <!-- gazette:fixed -->
- Findet Next! beim Laufen kein Ziel, durchsucht es beim nächsten Klick die übrigen Namen in der Liste. <!-- gazette:fixed -->

## 1.9.19 – 23.12.2026

### Zielauswahl
- **Neu – Routen in WoW Forever.** Mit **Shortest Path Forever** und **QuestieDB** kannst du dir außerhalb des Kampfes per **Umschalt + Linksklick** auf ein Questziel oder einen Eintrag unter **Meine Ziele** den Weg zum nächsten bekannten Spawnpunkt zeigen lassen. Ist nur einer bekannt, geht das auch über Kontinente hinweg. Der Tooltip zeigt beide Klickaktionen. <!-- gazette:added -->
- **Neu – Öffnungsrichtung.** An waagerechten Leisten kannst du die Zielauswahl **nach unten** öffnen. An senkrechten Leisten wählst du **links** oder **rechts** oder lässt Next! die Seite mit mehr Platz wählen. Der **Pfeil** zeigt auch am Bildschirmrand, auf welcher Seite sich die Auswahl öffnet. Das funktioniert auch mit **Bartender4**. <!-- gazette:added -->
- Unter **Meine Ziele** kannst du jetzt auch freundliche NPCs speichern und anvisieren, ohne sie anzugreifen. <!-- gazette:added -->
- Bei geschlossener **Zielauswahl** aktualisiert Next! beim Laufen nur die Reihenfolge der Ziele. Neue Wegpunkte lösen keine erneute Questabfrage aus, solange der Questfokus gleich bleibt. <!-- gazette:changed -->

### Questie
- Beim Verschieben des Questie-Trackers bleiben die **Next!-Symbole** neben ihren Quests. Beim Verkleinern verschwinden sie schon während des Ziehens, sobald sie nicht mehr in den Rahmen passen. <!-- gazette:fixed -->

## 1.9.18 – 22.12.2026

### Questie
- Die **Next!-Symbole** passen sich der Größe der Questie-Schaltflächen an und folgen den Quests beim Scrollen. Wenn du den Tracker verkleinerst oder ausblendest, verschwinden Symbole außerhalb des sichtbaren Bereichs sofort. <!-- gazette:fixed -->

### Feedback
- **Diagnose kopieren** markiert die Daten fürs Feedbackformular. Kopiere sie mit **Strg+C** oder **Cmd+C**. Für den Support kannst du den **Vollbericht** auswählen. <!-- gazette:fixed -->

## 1.9.17 – 21.12.2026

### RareScanner
- In WoW Forever nutzt die **Gebietssuche** jetzt auch RareScanner-Symbole auf der Weltkarte. So kann Next! nahe Rares beim Anvisieren bevorzugen. <!-- gazette:changed -->
- Entfernst du eine Markierung, fällt das Ziel sofort aus der Suche nach markierten Rares. Die Gebietssuche merkt sich die bekannten Fundorte, bis du dich ausloggst oder die Oberfläche neu lädst. <!-- gazette:changed -->

### WoW-Pro
- Wenn Next! den aktuellen Schritt deines Guides nicht lesen kann, zeigt der **Master-Button** WoW-Pro vorübergehend nicht mehr als aktiv an. <!-- gazette:fixed -->

## 1.9.16 – 20.12.2026

### RareScanner
- Die **Rare-Zielsuche** funktioniert in WoW Forever wieder mit RareScanner 1.60.1.24. Next! verwendet Markierungen und QuestieDB für die Entfernung, ohne beim Gebietswechsel Spawnflächen zu zeichnen. Deine gespeicherte Einstellung gilt wieder. <!-- gazette:fixed -->

### WoW-Pro
- **Neu – WoW Forever.** Der Masterbutton, sein Hotkey und das Next!-Makro berücksichtigen das aktuelle Levelziel, wenn QuestieDB es erkennt. Du kannst **WoW-Pro-Zielen folgen** in den Modulen ausschalten. <!-- gazette:added -->

### OpenXP
- **Neu – WoW Forever.** Der Masterbutton, sein Hotkey und das Next!-Makro berücksichtigen die Ziele von OpenXP ab Version 2.1.3. Pausierst du den Guide, fallen seine Ziele weg. Unter Module kannst du **OpenXP-Zielen folgen** ausschalten. <!-- gazette:added -->

### Patchnotes-Fenster
- **Neu** – Klick auf die Frage unter der aktuellen Version, um zu erfahren, wo du die Patchnotes weiterer Add-ons findest. <!-- gazette:added -->

## 1.9.15 – 19.12.2026

### RareScanner
- Bei RareScanner-Versionen mit der neuen Anzeige für Spawngebiete (ab 1.60.1.24) ist **Rare-Zielsuche aktivieren** in WoW Forever vorübergehend ausgeschaltet und gesperrt. Das soll Hänger beim Gebietswechsel vermeiden. Deine Einstellung bleibt gespeichert. <!-- gazette:important -->

## 1.9.14 – 19.12.2026

### Leistung
- Next! berechnet beim Wechsel der Zone oder Unterzone weniger Ziele neu. Fehlen in QuestieDB Spawnpunkte, prüft Next! gezielt die betroffenen Gegner erneut. <!-- gazette:fixed -->

## 1.9.13 – 16.12.2026

### WoW Forever 1.60.1.71427
- Aktualisiere **QuestieDB** separat auf **1.1.15**, damit Next! für **Der Status der Minen** (Quest 92745) beide korrigierten Ziele anzeigen kann. <!-- gazette:important -->

## 1.9.12 – 16.12.2026

### Makros
- Das **Next!-Makro** auf der Aktionsleiste kommt jetzt ohne **/run** aus. Du musst dafür Blizzards Skriptwarnung nicht mehr bestätigen. <!-- gazette:fixed -->

## 1.9.11 – 15.12.2026

### Gamepad · WoW Forever
- Das **Next!-Makro** erfasst per Gamepad wieder Quest-NPCs, wenn du sie direkt ansiehst und ihre Namensplaketten ausgeblendet sind. <!-- gazette:fixed -->

## 1.9.10 – 15.12.2026

### Gamepad · WoW Forever
- **Neu** – Das **Next!-Intro** unterstützt jetzt Gamepads. Starte **/qt intro** und lass dir von Mrrml zeigen, wie du Next! per Taste oder Makro nutzt und die Zielauswahl öffnest. <!-- gazette:added -->

### Makros
- Außerhalb des Kampfes prüfen das **Next!-Makro**, der Masterbutton und sein Tastenkürzel die Ziele in derselben Reihenfolge. Findest du kein Ziel, kannst du mit jeder der drei Varianten an derselben Stelle weitersuchen. <!-- gazette:changed -->

## 1.9.9 – 14.12.2026

### Makros
- Die Makros von **Next!** aktualisieren ihre Ziele weiter, wenn WoW ein Makro nach einer Änderung kurzzeitig nicht unter seinem Namen findet. <!-- gazette:fixed -->
- Nach **/qt macro off** und **/qt macro** funktioniert das Makro auch dann wieder, wenn WoW die Änderung verzögert bestätigt und dein Ziel gleich bleibt. <!-- gazette:fixed -->

### Zielsuche
- Fehlen noch Gebietsnamen, bleiben mögliche lokale Questziele vorerst in der Suche. Next! prüft die Gebiete erneut und entfernt bestätigte auswärtige Ziele aus der lokalen Suche. <!-- gazette:fixed -->

### Addon Gazette
- In **Addon Gazette 1.1.1** kannst du die Patchnotes von Next! nach den neuen Kategorien filtern. Neu importierte Einträge zeigen in jeder Sprache das richtige Veröffentlichungsdatum. <!-- gazette:changed -->

## 1.9.8 – 13.12.2026

### Makros
- **Meine Ziele**, **ItemTree** und **Next! Rares** aktualisieren ihre Makros auch bei verzögerter Bestätigung durch WoW. Bei langen Listen läuft die Suche nach einem Fehlschlag weiter, auch wenn ein Name zu lang ist. <!-- gazette:fixed -->
- **Makros zurücksetzen** zeigt im Chat getrennt an, welche Makros erstellt wurden und welche noch auf Bestätigung warten. <!-- gazette:changed -->

### Zielsuche
- Lädt eine Quest kurzzeitig nicht, bleiben **Fokus**, gelernte Namen und die letzten bekannten Ziele erhalten. <!-- gazette:fixed -->
- Nach einem Gebietswechsel bleiben auswärtige Ziele in der Übersicht, ohne die lokale Suche zu stören. Fehlende Ortsdaten werden erneut abgefragt. <!-- gazette:fixed -->
- **ItemTree** erkennt gleiche Namen auch bei unterschiedlicher Großschreibung von Umlauten und kyrillischen Buchstaben. <!-- gazette:fixed -->

### Quest-Tracker
- Fehler einer **Questtracker-Integration** unterbrechen die Aktualisierung deiner Makros nicht mehr. <!-- gazette:fixed -->
- Bei Bewegung und unverändertem Questlog aktualisiert Next! ausgeblendete Listen und Namensplaketten seltener. <!-- gazette:changed -->

### Patchnotes
- Ziehe das **Patchnotes-Fenster** an der Titelleiste. Es bleibt offen, wenn du die Optionen schließt. Mit **X** schließt du die Patchnotes. <!-- gazette:changed -->

## 1.9.7 – 12.12.2026

### Makros
- **Neu – Zielauswahl per Makro.** Mit **/qt picker** öffnest du die Liste außerhalb des Kampfes. Im Kampf kannst du den Hotkey **Zielauswahl öffnen** nutzen. <!-- gazette:added -->
- Nach **/reload** und bei Queständerungen aktualisiert Next! dein **Aktionsleistenmakro** auch dann, wenn WoW den Makrotext verzögert lädt oder anzeigt. <!-- gazette:fixed -->

### Zielsuche
- Bei langen Listen verdrängen Einträge aus **Meine Ziele** keine Questziele mehr aus dem ersten Suchversuch des Hauptbuttons. Ein gefundener Abgabe-NPC bleibt ausgewählt. <!-- gazette:fixed -->
- Wenn du Questziele und persönliche Ziele gemeinsam suchst, setzt der Hauptbutton die Suche nach ein paar Schritten fort, solange die Reihenfolge gleich bleibt. Doppelte Namen ändern die Priorität der Questziele nicht mehr. <!-- gazette:fixed -->

### RareScanner
- Die **Gebietssuche** fragt fehlende Spawnpunkte nach wenigen Sekunden erneut ab. Wenn die Gebietsliste nicht geladen werden kann, kannst du weiterhin manuell markierte Rares anvisieren. <!-- gazette:fixed -->
- Die Namen **markierter Rares** stehen sofort zur Auswahl. Next! lädt ihre Spawnpunkte in kleinen Gruppen nach. <!-- gazette:changed -->

### Quest-Tracker
- Sobald du die fokussierte Quest abgeben kannst, wählt **Fokus-Quest anvisieren** auch ohne aktive Queston-Forever-Integration den passenden Abgabe-NPC aus, sofern Next! ihn ermitteln kann. <!-- gazette:fixed -->
- Wenn du in **/qt intro** nur Hotkeys oder das Makro wählst, bleiben deine Einstellungen für die **Quest-Tracker-Buttons** unverändert. <!-- gazette:fixed -->

### Bedienung und Diagnose
- Die **Zielleiste** behält ihre letzte Position, wenn du sie loslässt, während die Oberfläche noch lädt. <!-- gazette:fixed -->
- Die **Zielauswahl** kann sich nach dem Kampf schließen, sobald Next! dasselbe Ziel als gültig bestätigt. Du kannst das Tutorial auch vor dem Öffnen der Zielauswahl beenden. <!-- gazette:fixed -->
- Next! warnt dich, wenn eine **Controller-Taste** nach dem Zuweisen nicht aktiv ist. Mit **/qt debug** prüfst du die Belegungen für die Zielauswahl und den Hauptbutton. <!-- gazette:changed -->
- Der experimentelle Befehl **/qt macro position** wurde entfernt. Next! erfasst dafür keine Tastendrücke mehr. <!-- gazette:important -->
- **Diagnose kopieren** unterscheidet deaktivierte Tracker von im Kampf ausgeblendeten Buttons. Lokale Fehlerberichte verfallen nach sieben Tagen oder bei einem Wechsel des WoW-Builds. <!-- gazette:changed -->
- **Neu – Addon Gazette 1.0.** Das Archiv zeigt die Patchnotes in deiner Next!-Sprache. Ab 1.9.7 kannst du die Änderungen nach Typ filtern. <!-- gazette:added -->

## 1.9.6 – 11.12.2026

### Makros
- **Makros zurücksetzen** nennt neu erstellte Makros im Chat.
- Next! wartet mit automatischen Makroänderungen, solange das **Makrofenster** geöffnet ist. So bleibt dein Entwurf beim Bearbeiten erhalten. Bei manuellen Makroänderungen weist dich Next! darauf hin, das Fenster zuerst zu schließen.
- Sind alle **Charaktermakroplätze** belegt, holt Next! die Einrichtung nach, sobald ein Platz frei ist. Ein WoW-Dialog zeigt dir, wo du fehlende Makros in den Next!-Optionen anlegen kannst. Das Makro **My Targets** wird beim ersten gespeicherten Ziel angelegt.
- Bei Platzmangel zeigt **Makros zurücksetzen**, wie viele Charaktermakroplätze du noch freigeben musst.

### Zielauswahl
- Der **Pfeil am Next!-Makro** auf Blizzards Aktionsleisten wird im Kampf ausgeblendet und erscheint danach wieder am aktuellen Makroplatz. Die Tastenkombination für die Zielauswahl funktioniert auch im Kampf.

### Quest-Tracker
- Ausdrücklich aktivierte **Quest-Tracker-Integrationen** zeigen ihre Kompassbuttons auch im Modus **Nur Hotkey**.
- Die **Kompassbuttons im Questie-Tracker** verschwinden im Kampf. Danach erscheinen sie wieder neben den aktuell sichtbaren Quests.

### Anmeldung
- Next! liest das Questlog erst nach der Anmeldung. Bei der Ersteinrichtung bleibt der **Masterbutton** verborgen, bis du im Tutorial eine Anzeige wählst oder die Einladung schließt.

### Zielleiste und Questfenster
- Das **Leistenschloss** prüft die Mausposition nur bei gedrückter Umschalttaste. Das **Questfenster** prüft sie nur, wenn es sichtbar und der Transparenzmodus aktiv ist.

## 1.9.5 – 11.12.2026

### Makros
- Beim Einloggen und nach einem Charakterwechsel wartet Next! mit dem Schreiben seiner **Charaktermakros**, bis WoW den Eintritt in die Spielwelt und das Laden der Blizzard-Einstellungen gemeldet hat.

### Kompatibilität
- Next! unterstützt **QuestieDB 1.1.13**. Ältere kompatible Versionen können weiterverwendet werden.

## 1.9.4 – 09.12.2026

### Sprachen
- **Neu – Sieben zusätzliche Sprachen.** Next! ist jetzt auch auf **Brasilianisch-Portugiesisch, Italienisch, Koreanisch, Japanisch, traditionellem Chinesisch (Taiwan), Russisch und lateinamerikanischem Spanisch** verfügbar. Standardmäßig folgt Next! der Sprache von WoW. Unter **Einstellungen → Allgemein → Sprache** kannst du sie ändern.

### Aktionsleistenmakro
- Der **Zielauswahl-Pfeil** erscheint auch am **Next!**-Makro auf einer **Bartender4**-Aktionsleiste.

## 1.9.3 – 07.12.2026

### Aktionsleistenmakro
- Ein bereits benutztes **Next!**-Makro steht in **/qt intro** wieder ohne Zurücksetzen zur Verfügung. Sein Aktionsleistenplatz bleibt erhalten.

### Queston Forever
- **Neu – Queston-Forever-Integration.** Ab Queston Forever 0.9.11 erscheint in beiden Tracker-Layouts ein Kompass neben unterstützten Quests. Linksklick visiert den Mob oder Abgabe-NPC an, Rechtsklick setzt den Questfokus. Im Kampf wird der Kompass ausgeblendet.

### Einstellungen
- **Neu – Charakterübergreifende Einstellungen.** Next! teilt deine Einstellungen mit allen Charakteren desselben WoW-Kontos und Clients. Nach dem Update kannst du die Einstellungen eines Charakters übernehmen oder dies später mit **/qt share** nachholen. **Meine Ziele**, Charaktermakros und Tastenbelegungen behalten ihre bisherige Zuordnung.

### Meine Ziele
- **Neu – Mehrere Ziele importieren.** Über **Ziel per Namen → Liste hinzufügen** kannst du mehrere Mobnamen einfügen, einen pro Zeile. Neue Namen werden in der eingegebenen Reihenfolge angehängt.
- **Neu – Mobnamen-Vorschläge.** Bei der Eingabe eines einzelnen Mobnamens schlägt **Meine Ziele** bis zu fünf passende Namen aus QuestieDB in alphabetischer Reihenfolge vor. Klicke einen Vorschlag an, um den Namen zu übernehmen.
- **Neu – Gespeicherte Ziele im Tooltip.** Der Tooltip des Buttons **Meine Ziele** zeigt die gespeicherten Mobnamen.

### Feedback
- **Neu – Diagnose kopieren.** Mit **Diagnose kopieren** kannst du Versionen, Einstellungen und den aktuellen Zielstatus für eine Fehlermeldung kopieren.
- **Diagnose kopieren** verwendet ein WoW-kompatibles Format, damit beim Kopieren alle Felder erhalten bleiben.

### Target Tracker
- In **Alle Ziele** stehen **Meine Ziele** oben, danach die aktuelle Zone und die übrigen Zonen. Der Hinweis beim Import mehrerer Mobnamen bleibt sichtbar.

## 1.9.2 – 07.12.2026

### RareScanner
- **Alle Rares im Gebiet suchen** füllt die Liste am Rare-Button mit RareScanner Forever 1.60.1.18 wieder, auch bei geschlossener Weltkarte.

## 1.9.1 – 04.12.2026

### Zielauswahl (Target Picker)
- **Neu – Zielauswahl.** Öffne sie per Tastenkürzel am Mauszeiger oder über den goldenen Dreifachpfeil am Masterbutton oder am **Next!**-Makro auf einer Blizzard-Aktionsleiste.
- Klicke eine Quest deines Gebiets an, um ein passendes Ziel anzuvisieren. Klappe die Quest für einzelne Mobs auf, suche nach Namen oder aktiviere **Andere Gebiete einbeziehen**.
- Die Liste aktualisiert sich außerhalb des Kampfes. Bei einem gültigen Treffer schließt sie sich, bei keinem Treffer oder einem bereits von anderen Spielern beanspruchten Mob bleibt sie offen. Im Kampf kannst du Ziele auf der vorbereiteten Seite wählen. Suche, Bearbeitung, Seitenwechsel und automatisches Schließen warten bis nach dem Kampf.
- Unter **Buttons & Leiste → Zielauswahl** kannst du beide Pfeile und das Schließen bei Außenklick einzeln ausschalten. Alle drei Optionen sind standardmäßig aktiv.
- **Behoben.** WoW Forever zeigt das Questlog-Ausrufezeichen im Picker wieder an. Der Makropfeil erscheint auch, wenn WoW beim Einloggen eine frühere Fassung des Next!-Makros lädt.

### Meine Ziele
- **Neu – Persönliche Zielliste.** Speichere Mobs per Namen, über das goldene Plus oder per Tastenkürzel für dein aktuelles Ziel. Das rote × entfernt einen Eintrag. **Alle Module durchsuchen** berücksichtigt die Liste standardmäßig.
- **Neu – Zielbutton und Makro.** Visiere gespeicherte Mobs über den optionalen Button oder das Charaktermakro **My Targets** an. Unter **Zielmarkierung → Meine Ziele** ist dein bevorzugtes Schlachtzugszeichen voreingestellt.

### Klassischer Target Tracker
- **Neu – Gebietsfilter.** Klicke auf das Spurensuchsymbol, um nur nahe Questziele zu sehen. Der Questfortschritt steht rechts in der Zeile. **Alle ein- und ausklappen** erfasst auch **Meine Ziele**.

### Next!-Intro
- **Neu – Übungsquests zur Zielauswahl.** Mit **/qt intro** übst du bei Mrrml die Zielauswahl und probierst einen Schlachtzugsmarker oder auf unterstützten Clients einen Ping aus. Nur der Weg **Masterbutton** blendet die Standardbuttons deiner aktiven Module ein.

### Zielleiste
- **Neu – Drei Trennlinien-Stile.** Wähle **Windrose** (Standard), **Messingstift** oder **Bronzekette**. Das bisherige Design heißt **Vanilla**.
- **Geänderte Standardwerte.** Der Button-Abstand beträgt **10 px**, Hintergrund und Bronzerahmen sind eingeschaltet. Trennlinien sind weiterhin standardmäßig sichtbar. Gespeicherte Einstellungen bleiben erhalten.

### DaylightUI
- **Neu – DaylightUI-Integration.** Der Quest-Tracker von DaylightUI ab 2.6.1 zeigt auf WoW Forever Next!-Zielbuttons für unterstützte Quests. Linksklick visiert ein Ziel an, Rechtsklick fokussiert die Quest. Die Option findest du unter **Buttons & Leiste**.

### WoW Forever
- **Behoben.** Auf dem koreanischen WoW-Forever-Client verwendet **Ping** wieder den nativen Ziel-Ping.

## 1.9.0 – 03.12.2026

### Aktionsleistenmakros
- **Neu auf allen unterstützten WoW-Clients.** Next! legt pro Charakter **Next!** für den Masterbutton an. Bei aktiver Integration kommen **ItemTree Mobs** und **Next! Rares** für RareScanner oder SilverDragon dazu. Zieh die Makros aus **/macro** auf die Aktionsleiste.
- Unter **Buttons & Leiste → Anzeige → Makros zurücksetzen** kannst du die Next!-Makros wiederherstellen.

### Next! Intro
- Mrrml zeigt dir im **Next!-Intro**, wie du das neue Makro auf deine Aktionsleiste ziehst. Öffne das Intro mit **/qt intro**.

### Adventure Guide Forever
- **Neu: Adventure Guide Forever.** Aktiviere **Alle Module durchsuchen**, damit Next! die Ziele des aktuellen Guide-Schritts anvisiert. Für Questgeber und Abgabe-NPCs wird QuestieDB für Forever benötigt.

### Target Tracker
- Suche Quests nach Mobnamen oder blende den **Target Tracker** per Hotkey ein und aus. Next! übernimmt auch die im WoW-Questtracker fokussierte Quest.

### Optionen und Anzeige
- **Anzeige** und **Module** haben eigene Abschnitte. Nach **Standardeinstellungen** zeigt die geöffnete Next!-Optionsseite die zurückgesetzten Werte sofort an.

### EllesmereUI
- **EllesmereUI-Tracker:** Klappst du im Custom Quest Tracker Quests oder Zonen ein, verschwinden die Next-Zielbuttons sofort statt erst nach kurzer Verzögerung.

### Retail
- Retail-Kompatibilität für WoW 12.1.7 aktualisiert.

## 1.8.7 – 30.11.2026

### Guidelime
- **Neu: Guidelime-Integration auf WoW Forever.** Der Masterbutton und sein Hotkey durchsuchen jetzt auch Guidelimes aktive Quest-NPCs und Mobs. Aktiviere dazu die Zielbuttons in Guidelime. Die Integration findest du unter **Buttons & Leiste**.

### RareScanner
- **RareScanner auf Retail und Classic.** Der violette Zielbutton wird bei geladenem RareScanner jetzt auch auf Retail, Classic Era, Burning Crusade Classic und Mists of Pandaria Classic automatisch angeboten. Er sucht markierte Rares oder bekannte Rares in der Zone.

### OneMoreQuest
- **Neu: OneMoreQuest-Integration.** Auf WoW Forever erscheint bei passenden Quests ein Next!-Kompass im Tracker von OneMoreQuest ab 0.17.0. Linksklick visiert ein Questziel an, Rechtsklick setzt den Questfokus. Unter **Buttons & Leiste** kannst du die Integration ausschalten. Im Kampf werden die Buttons ausgeblendet.

## 1.8.6 – 30.11.2026

### Questliste
- **Nach Zone gruppieren** zeigt die aktuelle Zone zuerst. **−** klappt alle sichtbaren Zonen ein, **+** klappt sie wieder aus. Unter **Hoher Kontrast** stellst du die Deckkraft hinter Questtexten und Zonenüberschriften ein.
- Die Questliste nutzt auf Forever die native Suche und Scrollleiste. Im Transparenzmodus bleiben Suche, Filter und Zonenschalter nach dem Überfahren noch zwei Sekunden sichtbar, genau wie das Auge. Questziele tragen das Kompasssymbol des Masterbuttons.
- Die Questliste heißt **Next!**. Das Zahnrad sitzt neben dem Auge, und **Feedback** findest du in den Optionen.
- Die **Questliste** zählt Mobs in der aktuellen Zone und bekannte Mobs außerhalb getrennt. Im Tooltip stehen die Namen der entfernten Mobs. Sind keine Mobs bekannt, erscheint ein roter Hinweis.

### Einführung
- **Next! Intro** beginnt beim ersten Start und über **/qt intro** mit einer kurzen Abfrage. Wähle **Ja, zeig’s mir**, um Mrrml zu treffen.

- Nach Mrrmls Übungsquest kannst du einen **Raid-Marker** oder auf unterstützten Clients einen **Ping** an dir selbst ausprobieren. Deine Wahl gilt danach für den Masterbutton und die Questliste.

- Mrrml räumt den Übungsmarker am Ende des Intros wieder auf.

### Optionen
- Neue und geänderte Einstellungen leuchten in WoW Forever mit **NEW** auf. Auch neben **Next** in der Addon-Liste erscheint der Hinweis, bis du die Änderungen gesehen hast.

## 1.8.5 – 28.11.2026

### Einführung
- **Next Intro:** Mrrml hilft neuen Spielern beim Einstieg in Next. Öffne das Intro unter **Next > Allgemein > Einführung > Starten** in den Addon-Optionen oder mit **/qt intro**.

## 1.8.4 – 27.11.2026

### SilverDragon
- **Neu: SilverDragon-Unterstützung!** Der violette Rare-Button und sein Hotkey visieren den auf der Weltkarte fokussierten SilverDragon-Rare an. **Alle Rares im Gebiet suchen** ist standardmäßig an und durchsucht die bekannten Rares der aktuellen Zone. Wenn beide Addons verfügbar sind, hat RareScanner Vorrang. Der Button erscheint automatisch, sobald eines der beiden Addons verfügbar ist.

### Patchnotes
- Ein Zwerg und ein Murloc begrüßen dich mit Sprechblasen im Patchnotes-Fenster.
- **Neue Patchnotes beim Start anzeigen** ist standardmäßig aus. Du kannst die Option unten im Patchnotes-Fenster aktivieren.

### Standardeinstellungen
- **Automatische Modulauswahl:** Sobald ein kompatibles Addon geladen ist, aktiviert Next dessen Integration und zeigt die zugehörigen Zielbuttons an. Manuell ausgeschaltete Module bleiben aus.
- Das Questfenster startet ausgeschaltet. Modulsuche, Trennlinien, Button-Tooltips und das Stummschalten des Abwahl-Sounds sind aktiv. Der Leistenabstand beträgt 0 px. Der Rare-Button verwendet Ping auf unterstützten Clients.
- Der **Standardwerte**-Button in den Next-Optionen auf Forever setzt nur Next-Optionen zurück.

## 1.8.3 – 26.11.2026

### FlareUI
- **Neu: FlareUI ist jetzt integriert!** Aktiviere unter **Buttons & Leiste** die **FlareUI-Integration**, um neben unterstützten Quests im FlareUI-Tracker einen Next-Zielbutton anzuzeigen. Linksklick visiert ein Ziel an, Rechtsklick setzt den Questfokus. Benötigt FlareUI 7.0.17 oder neuer auf Forever. Im Kampf werden die Buttons ausgeblendet.

### Questliste
- **Questbuttons:** Ein weiteres Klicken behält ein lebendes Ziel der ausgewählten Quest bei. Das gilt für die Next-Questliste und die Buttons in Questie, EllesmereUI und FlareUI.

### ItemTree
- Der **ItemTree-Button** zeigt im Tooltip alle aktuell importierten Mobnamen an.

### Zielleiste
- Die **Tooltips der Zielleiste** beginnen jetzt mit **Next**. Der Masterbutton erklärt kürzer, welche Ziele er sucht und wie sich die Leiste verschieben lässt.

## 1.8.2 – 25.11.2026

### Follow The Arrow
- **Neu: Follow The Arrow ist jetzt integriert!** Aktiviere unter **Buttons & Leiste** die Option **Follow-The-Arrow-Guideziele verwenden**. Der Masterbutton übernimmt dann die Ziele des aktuellen Guide-Schritts aus **FTA Target**. Das funktioniert auch ohne QuestieDB. Das Makro muss in Follow The Arrow aktiviert sein. Die aktuelle Retail-Ausgabe von Follow The Arrow stellt es nicht bereit.

Danke an **EscapeKeyEscapee** für den Vorschlag, Follow The Arrow zu unterstützen!

### Polestar
- Der **Masterbutton** versucht zuerst das aktuelle Polestar-Ziel, wenn QuestieDB fehlt und RestedXP keine Ziele liefert.
- Wer nur Polestar als Guide verwendet, bekommt beim Einloggen keinen Hinweis auf fehlendes QuestieDB.
- Der **Masterbutton** berücksichtigt jetzt auch Gegner, die Polestar als Quellen für Sammelziele oder Ziele für den Einsatz eines Questgegenstands vorgibt.
- Wenn du Polestar ohne QuestieDB verwendest, erklärt das Questfenster, wie du die Polestar-Suche in Next einschaltest.

### RareScanner
- Der **RareScanner-Button** berücksichtigt jetzt die Einstellung **Button-Tooltips anzeigen**.
- Ist nur ein Rare in der Liste, verwirft der violette Button tote Ziele bei jeder Markierungseinstellung.
- Die **Zonensuche** lädt Fundorte in kleinen Gruppen. Die Zielnamen stehen sofort zur Suche bereit.

### Performance
- Namensplaketten lösen keine vollständige Questlog-Aktualisierung mehr aus. Die Zielleiste und Tracker-Buttons sparen Arbeit, wenn Ziele und Einstellungen gleich bleiben.

## 1.8.1 – 24.11.2026

### Addon-Name
- **Next** ist ab Version 1.8.1 der Name des Addons. Deine Einstellungen und Tastenkürzel werden beim Update übernommen.

## 1.8.0 – 24.11.2026

### Massive Verbesserungen
- **Gemeinsame Zielsuche** – Der Masterbutton durchsucht Questlog, RestedXP, Polestar, ItemTree und RareScanner gemeinsam, sofern die jeweilige Integration aktiv ist. Bei jedem Klick außerhalb des Kampfes kommen Ziele mit näheren bekannten Koordinaten zuerst, auch Abgabe-NPCs. Der blaue Button sucht nur RestedXP-Guideziele.
- **Alle Module durchsuchen** ist direkt unter **Masterbutton anzeigen** zu finden und standardmäßig aktiv. Schalte die Option aus, um mit dem Masterbutton nur Ziele aus dem Questlog zu suchen.
- **RareScanner-Button** – Aktualisiert die Entfernungsreihenfolge auch bei bereits anvisiertem Rare und prüft lesbare nahe Namensplaketten vor der nächsten Makroseite. Auch im Stand wird der nächste Rare bei jedem Klick erneut geprüft, sofern neben ihm noch ein weiterer Name ins Makro passt.

### Zielmarker
- **Markierung pro Button:** Wähle unter **Zielmarkierung** für jeden Zielbutton zwischen **Schlachtzugszeichen** und **Keine Markierung**. In WoW Forever und Retail steht auch **Ping** zur Auswahl. Ob du Pings im Chat siehst, stellst du in den WoW-Optionen ein.

Danke an **Caedis** für die Idee, gefundene Ziele zu pingen!

### Optionen
- Die nativen Optionen sind jetzt in **Quest Targets** und **Buttons & Leiste** gegliedert. **Patchnotes** und **Feedback** stehen unter **Allgemein**. Abhängige Optionen sind eingerückt und lassen sich einstellen, wenn die zugehörige Funktion verfügbar und aktiviert ist.
- Mit **Leistenhintergrund anzeigen** unter **Aussehen & Position** kannst du einen dunklen WoW-Hintergrund für die Buttonleiste einschalten. Der Bronzerahmen ist etwas dicker.

### Bekannte Probleme
- **Bekanntes Problem im deutschen Forever-Client** – Manche NPCs haben je nach Geschlecht unterschiedliche Namen. QuestieDB liefert pro NPC nur eine Namensform. Fehlt die im Spiel angezeigte Form, kann der Masterbutton den NPC bei der Namenssuche überspringen, etwa „Diebin der Wüstenläufer“.

## 1.7.5 – 22.11.2026

### Polestar
- **Polestar-Guideziele:** In WoW Forever kannst du mit installiertem Polestar unter **Buttons → Zielleiste → Polestar-Guideziele verwenden** die standardmäßig ausgeschaltete Option aktivieren. Der Masterbutton sucht benannte offene Ziele des angezeigten Guide-Schritts; ohne Ziele übernimmt die Questsuche. Änderungen werden nach dem Kampf angewendet. Ist auch RestedXP aktiv und verfügbar, hat es Vorrang.
- Bei Sammelzielen durchsucht der Masterbutton auch alternative NPC-Quellen. Ein bereits anvisierter, passender freundlicher NPC bleibt beim erneuten Klick ausgewählt.

Danke an **postblink** für die Polestar-Integration!

## 1.7.4 – 21.11.2026

### Questliste
- Die **Questliste** gruppiert Quests alphabetisch nach den Gebieten aus dem Questlog. Klicke außerhalb des Kampfes auf eine Gebietsüberschrift, um die Gruppe ein- oder auszuklappen. Die Auswahl wird pro Charakter gespeichert.

### Zielleiste
- **Position der Buttonleiste sperren** verhindert versehentliches Verschieben beim Rechtsziehen. Aktiviere die Sperre unter **Buttons → Zielleiste** oder halte außerhalb des Kampfes **Umschalt** über die Leiste und klicke auf das Schloss oben links.

Danke an **virtual_pip** für die Idee auf CurseForge!

### Patchnotes-Fenster
- Aktiviere **Künftige Patchnotes ausblenden** unten rechts, um das automatische Öffnen bei Updates zu überspringen. Unter **Optionen → AddOns → Quest Targets → Patchnotes** kannst du das Fenster weiterhin öffnen und die Einstellung zurücknehmen.

### Feedback
- Die **Scan-Anleitung** steht über dem QR-Code und der Hinweis zum Kopieren direkt über dem URL-Feld.

## 1.7.3 – 20.11.2026

### Optionen
- Fehler in Blizzards **Kontaktoptionen** behoben.

## 1.7.2 – 19.11.2026

### RareScanner
- **Nächste Rares zuerst:** Der violette Button sortiert markierte Rares und die Gebietsliste nach der Entfernung zum nächsten bekannten RareScanner-Spawnpunkt. So landen nahe Rares früher im Suchmakro.

### Zielleiste
- **Aktuelle Position bei jedem Klick:** Für die Suche nach Entfernung lesen die Zielbuttons deine Position außerhalb des Kampfes erst beim Klick oder Hotkey ein. Hast du dich bewegt, startet die Suche oben in der aktualisierten Liste. Bleibst du stehen, prüfen weitere Klicks die nächsten Namen.

## 1.7.1 – 19.11.2026

### RareScanner
- **Ziel behalten:** Ein lebender Rare aus der Suchliste bleibt ausgewählt, wenn du den violetten Button erneut anklickst oder seinen Hotkey drückst.

### Zielleiste
- **Getrennte Zielsuche:** Der rote Hauptbutton sucht Questziele und bei aktiver RestedXP-Integration auch Ziele des aktuellen Guide-Schritts. Der blaue RestedXP-, gelbe ItemTree- und violette RareScanner-Button suchen jeweils in ihrer eigenen Liste.

## 1.7.0 – 19.11.2026

### RareScanner
- **WoW Forever:** Die Zielsuche benötigt das Addon RareScanner. Sie funktioniert außerhalb des Kampfes und innerhalb von WoWs Zielreichweite.
- **Weltkarte:** Markiere Rare-NPCs per Linksklick. Klicke den violetten **RareScanner Button** in der Zielleiste an, um alle markierten Seltenen zu suchen. Der Tooltip zeigt die Suchliste.
- **RareScanner-Makro:** Je nach Namenslänge passen in der Regel **2–4 Rare-Mobs pro Klick** ins Makro. Sind mehr Rares in der Suchliste, klicke erneut, um die nächsten zu prüfen.
- **Show RareScanner Button:** Unter **Buttons → Zielleiste** kannst du den standardmäßig sichtbaren Kompass ausblenden. Ohne Suchziele ist er grau. Im Kampf bleibt er sichtbar und die Suche ist gesperrt.
- **RareScanner-Rares anvisieren:** Unter **Tastenkürzel** kannst du zwei Tasten für den violetten Button belegen. Die Tasten lösen dieselbe Suche aus wie ein Linksklick.
- **Alle Rares im Gebiet suchen:** Aktiviere die Option unter **Buttons → Zielleiste**, damit der RareScanner Button alle Rare-NPCs aus RareScanners Liste für dein aktuelles Gebiet sucht, auch ohne Markierung. Die Liste wechselt mit dem Gebiet und berücksichtigt auch Rares im aktuellen Dungeon, wenn RareScanner sie kennt. Standardmäßig ist die Option aus.
- **Minimap:** Linksklick auf das RareScanner-Symbol eines Seltenen sucht diesen Gegner. Der **Radarimpuls** bestätigt den Klick. Fängt die Minimap den ersten Klick ab, startet der nächste Klick den Zielversuch.

### Zielleiste
- **Zielleiste:** Unter **Buttons → Zielleiste** stellst du die **Button-Anordnung** auf horizontal oder vertikal und den **Button-Abstand** auf 0–32 px. Mit **Bronzerahmen anzeigen** erhält die gesamte Leiste einen gemeinsamen Bronzerahmen mit abgeschrägten Ecken im Stil der FlareUI-Einheitenfenster. Standardmäßig ist die Leiste horizontal, mit 4 px Abstand und ausgeschaltetem Rahmen.
- **Trennlinien anzeigen:** Schalte die gold-silbernen Linien mit Sternen unabhängig vom Bronzerahmen ein oder aus. Die Linien drehen sich bei vertikaler Anordnung mit.
- **Moderner Quest-Kompass:** Der klassische Textbutton und seine Optionen für Breite, Höhe und Schriftzug entfallen. Beim Update wechselt ein klassischer Button automatisch zum Kompass. Die Position bleibt gespeichert, die Größe stellst du unter **Buttons → Zielleiste → Buttongröße** ein.

### Patchnotes-Fenster
- **Patchnotes:** Beim ersten Login mit einer neuen Version öffnet sich die Chronik einmal pro Account und bleibt offen, bis du sie schließt. Du findest sie unter **Optionen → AddOns → Quest Targets → Patchnotes**. Die Chronik folgt deiner gewählten Addon-Sprache.

## 1.6.1 – 15.11.2026

### Neu
- **EllesmereUI:** Auf Forever gibt es Zielbuttons am Custom Quest Tracker. Linksklick sucht ein Ziel, Rechtsklick setzt den Questfokus.
- **Feedback:** Der Dialog zeigt einen QR-Code für das Formular.

### Verbessert
- Maustasten, Mausrad und Tastenkombinationen lassen sich überall im Spielfenster als Ziel-Hotkey erfassen.
- Questie und EllesmereUI haben getrennte Abstandsregler. Ihre Optionen stehen unter „Buttons“.
- Der Ton beim Abwählen eines Ziels lässt sich optional dämpfen.

## 1.6.0 – 10.11.2026

### Neu
- **ItemTree-Integration:** Installiere und aktiviere ItemTree separat. Öffne bei einer Zutat die Ansicht **Quellen**, klappe bei Bedarf **Mehr anzeigen** auf und klicke **Mobs übernehmen**. Quest Targets übernimmt die Gegner, die die Zutat fallen lassen.
- **ItemTree-Zielsuche:** Aktiviere unter **Buttons → ItemTree-Button anzeigen** den gelben Kompass oder belege unter **Hotkeys → ItemTree-Mobs anvisieren** eine Taste. Wenn ein Klick nichts findet, klick erneut, um weitere Namen zu prüfen.
- **Aktionsleisten-Makro:** Beim Import legt Quest Targets nach Möglichkeit das Charaktermakro **ItemTree Mobs** an. Du kannst es aus dem Makrofenster in die Aktionsleiste ziehen. Der Zielbutton und sein Hotkey funktionieren auch ohne freien Makroplatz.
- Die **Zielleiste** zeigt den roten Masterbutton, den blauen RestedXP-Button und den gelben ItemTree-Button.

### Verbessert
- Die drei Buttons lassen sich gemeinsam verschieben und skalieren. Du wählst, welche sichtbar sind.
- Die ItemTree-Suche bevorzugt Ziele in deiner Zone und berücksichtigt bekannte Spawnpunkte.

## 1.5.1 – 03.11.2026

### Neu
- Das Questfenster lässt sich an der **unteren rechten Ecke** vergrößern. Größe und Position bleiben gespeichert.
- Questies Zielbuttons lassen sich abschalten und ihr Abstand lässt sich einstellen.

### Verbessert
- Der **Minimap-Button** funktioniert besser mit Addons, die Minimap-Buttons sammeln.
- Die installierte Version steht in den Optionen. Neue Einstellungen starten mit dem Kompass als Masterbutton.

## 1.5.0 – 03.11.2026

### Verbessert
- Ein gemeinsamer Download unterstützt Classic Era, Burning Crusade Classic, Mists of Pandaria Classic, Forever und Retail.
- Quest Targets wählt die Questdaten für deinen Client. QuestieDB wird auf den Clients, die es brauchen, separat installiert.

## 1.4.2 – 03.11.2026

### Verbessert
- **QuestieDB** ist ein eigener Download und kann unabhängig aktualisiert werden. Für Retail ist es nicht erforderlich.

## 1.4.1 – 02.11.2026

### Verbessert
- Master und Fokus stehen mit beiden Belegungsplätzen in WoWs Tastenbelegung. Bei einer bereits belegten Taste fragt Quest Targets vor dem Überschreiben nach.
- Quest Targets erscheint direkt nach dem Login in den AddOn-Optionen. Regler für die jeweils andere Button-Optik sind ausgegraut.

### Behoben
- Änderungen und Löschungen in WoWs Tastenbelegung bleiben nach einem Neuladen erhalten.
- Rechtsklick öffnet das Questlog nur außerhalb des Kampfes. Karten- und Zielzuordnungen wurden zuverlässiger.

## 1.4.0 – 30.10.2026

### Neu
- Master und Fokus haben jeweils zwei Hotkey-Plätze für Tastatur und unterstützte Controller.

### Verbessert
- Eine Belegung lässt sich ändern oder löschen, ohne die zweite zu verlieren. Escape bricht die Eingabe ab.

## 1.3.0 – 29.10.2026

### Verbessert
- Die neue Masterbutton-Positionierung und QuestieDB 1.0.9 aus 1.2.9 wurden als Version 1.3.0 zusammen veröffentlicht.

## 1.2.9 – 28.10.2026

### Neu
- **Masterbutton verschieben** zeigt einen Ziehgriff in den Einstellungen. „Fertig“ speichert, Escape bricht ab und „Zurücksetzen“ zeigt die Standardposition.

### Verbessert
- Die Classic- und Forever-Pakete enthielten die zu ihrem Client passende QuestieDB 1.0.9.

## 1.2.8 – 16.10.2026

### Behoben
- QuestieDB 1.0.6 in den damaligen Paketen stellte die Kompatibilität mit Questie 12.1.0 wieder her.

## 1.2.7 – 15.10.2026

### Neu
- Mit **/qt debug** siehst du Informationen zur letzten Zielsuche.

### Behoben
- WoWs **Aktionsleiste** bleibt nach dem Ändern der Addon-Optionen bedienbar.

## 1.2.6 – 12.10.2026

### Behoben
- Master- und RestedXP-Button bleiben bedienbar, wenn die Liste der passenden Questziele während eines Guide-Schritts kleiner oder leer wird.

## 1.2.5 – 09.10.2026

### Neu
- Rechtsklick auf ein Quest-Symbol in Quest Targets oder Questie setzt den Fokus. Ein eigener Hotkey sucht nur Ziele für diese Quest.
- Kompakte native Optionen mit direkt bearbeitbarem Masterbutton-Text.

### Verbessert
- Questies Zielbuttons erscheinen automatisch. RestedXP berücksichtigt die aktuell offenen Ziele des Guide-Schritts.
- Questfenster, Scrollen und Ziehen wurden zuverlässiger. Erledigte Ziele bleiben nicht in der Suche hängen.

## 1.2.4 – 04.10.2026

### Verbessert
- Wenn RestedXP kein passendes Ziel liefert, kann die Suche zu offenen Quests zurückkehren.
- Ein gültiges Ziel bleibt bei weiteren Klicks ausgewählt, solange keine sichtbare passende Alternative gefunden wird.

## 1.2.3 – 03.10.2026

### Neu
- RestedXP kann ausdrücklich genannte Questgeber schon vor der Questannahme als Ziele anbieten.
- Unterstützung für Burning Crusade Classic und Mists of Pandaria Classic.

### Verbessert
- Quest Targets steht in der AddOn-Liste unter „Quests“. Auf Classic Era zeigen Questies Zielbuttons den Kompass.

## 1.2.2 – 03.10.2026

### Neu
- Die optionale RestedXP-Integration sucht nach passenden Zielen im aktiven Guide-Schritt. Ein Zielbutton erscheint bei RestedXP.

## 1.2.1 – 02.10.2026

### Neu
- Optionaler Zielbutton neben jeder Quest in Questies Tracker.

### Verbessert
- Neue Forever-Schnittstellenversion, überarbeitete Masterbutton-Größe und ein WoW-Rahmen für den Minimap-Button.
- Im transparenten Questfenster erscheinen Ziehhilfe und Umschalter bei Mausberührung. Einstellungen und Feedback stehen nebeneinander.

## 1.2.0 – 30.09.2026

### Neu
- **Retail 12.1** wird unterstützt. Dafür liest Quest Targets das laufende Questlog und sichtbare Namensplaketten ohne QuestieDB.

### Behoben
- Wenn das Questlog nicht gelesen werden kann, erscheint ein Hinweis statt einer scheinbar leeren Liste.

## 1.1.0 – 28.09.2026

### Neu
- Die **transparente Ansicht** lässt nur die Questliste stehen. Das Auge am Fenster schaltet die Ansicht um und blendet sich nach kurzer Zeit aus.

### Verbessert
- Schließen-Button und Scrollleiste wurden an das neue Layout angepasst.

## 1.0.22 – 28.09.2026

### Verbessert
- Die Datenanbindung an QuestieDB wurde aktualisiert. Die öffentliche Addon-Datei nutzte weiterhin den passenden separaten Datenanbieter.

## 1.0.16 – 27.09.2026

### Neu
- Der **Feedbackbutton** öffnet einen kopierbaren Link für Fehlerberichte und Wünsche. Dafür ist kein GitHub-Konto nötig.

## 1.0.15 – 27.09.2026

### Verbessert
- **Mausrad und Scrollleiste** ersetzen die Seitenpfeile. Ein Regler in den Optionen ändert die Fenstergröße.
- Tooltips wurden vereinfacht, Hotkeys bekamen einen eigenen Bereich und alle sechs Sprachen wurden aktualisiert.

## 1.0.13 – 25.09.2026

### Verbessert
- Fehlt QuestieDB, verweist der Hinweis auf das passende Paket für Classic Era oder Forever. Der Link lässt sich im Fenster zum Kopieren auswählen.

## 1.0.12 – 25.09.2026

### Neu
- Unterstützung für **WoW Classic Era** 1.15.9 neben der Forever-Beta.

### Behoben
- Classic-Quests, Verfolgung, Abschluss und Rechtsklick ins Questlog werden korrekt gelesen. Classic-Spawnkoordinaten bleiben unverändert.

## 1.0.11 – 25.09.2026

### Neu
- Erste belegte Version für die Forever-Beta. Ein Button pro Quest und ein **Masterbutton** suchen nach offenen Questmobs oder abgabebereiten NPCs.
- QuestieDB ergänzt Ziele aus Killquests, gemeinsame Killziele und Gegner, die benötigte Gegenstände fallen lassen. Lesbare Namensplaketten können weitere passende Ziele liefern.
- Die Questliste zeigt den Fortschritt, filtert verfolgte Quests und öffnet mit Rechtsklick das Questlog. /qt öffnet und schließt das Fenster.
- Zielmarkierung, Hotkey, Tooltips und sechs Sprachen lassen sich in den WoW-Optionen einstellen.
- Der Quest-Kompass erscheint an der Minimap und kann als beweglicher Masterbutton genutzt werden. Die klassische Variante kann einen eigenen Text anzeigen.
