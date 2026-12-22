# Questie-Tracker-Optionen

Die Anzeige unserer Questie-Tracker-Buttons ist wieder schaltbar. Standard ist
aktiv; ein gespeichertes `false` bleibt beim Login erhalten. Die Einstellung
beeinflusst weder den Masterbutton noch die native Questliste oder RestedXP.
Beim Abschalten werden außerhalb des Kampfes unsere Buttons ausgeblendet und
ihre Makroattribute geleert. Die Änderung wirkt ohne Reload.

`questieTrackerOffset` steuert den horizontalen Abstand von −240 bis 240.
Standard ist 35 für neue Einstellungen. Positive Werte vergrößern den Abstand
nach links, negative Werte verschieben die Buttons nach rechts. Die sichere
Verankerung bleibt an `UIParent`. Der gewählte Abstand neben der Questzeile
bleibt auch beim Scrollen erhalten.

## Sichtbarer Bereich ab 1.9.18

Next! misst einmal pro Aktualisierung die Ober- und Unterkante des Scrollfensters
und begrenzt sie auf den Bildschirm. Die Größe des Plus-/Minus-Buttons und die
effektive Skalierung von Questie bestimmen die Größe von Symbol und Fokusring.
Nur vollständig passende Symbole werden angezeigt. Am oberen Rand darf Next!
den Versatz des Plus-/Minus-Buttons um einen Pixel ausgleichen, wenn der
Questtitel selbst noch sichtbar ist. Ohne Scrollfenster bleibt es bei der
bisherigen Grundgröße von 22 Pixeln mit angepasster Skalierung.

Questie verwendet Blizzards `ScrollFrameTemplate`. Das Mausrad bewegt den
Inhalt über `ScrollUtil.InitScrollFrameWithScrollBar`. Next! beobachtet
`OnVerticalScroll` per `HookScript` und aktualisiert seine Buttons direkt
im selben Aufruf. Es übernimmt den tatsächlichen Versatz, auch bei schnellen
Richtungswechseln. Hat WoW den Inhalt bereits verschoben, wird der Weg
kein zweites Mal addiert. Der Vergleich toleriert Rundungsfehler bis zu
0,001 UI-Einheiten.

Bei `OnSizeChanged`, `OnHide` und `OnShow` prüft Next! die sichtbaren Zeilen
sofort. Passt ein Symbol nicht mehr ins Fenster, verschwinden auch seine
Klickfläche, sein Fokusring und sein Tooltip. Next! entfernt dabei das Makro.
Bleibt die Quest derselben Zeile zugeordnet, kann Next! das Makro beim
Verschieben weiterverwenden. Vor einem Klick prüft es Quest-ID und Position erneut.

Questie kann die Höhe des Trackers mehrfach ändern, bevor alle Zeilen stehen
(`QuestieTracker.lua`, Zeilen 1205–1243 in Questie 12.21.0). Deshalb prüft
Next! das aktuelle Fenster im nächsten Frame noch einmal. Mehrere Änderungen
teilen sich diese Nachprüfung. Rückrufe eines ersetzten Fensters bleiben ohne Wirkung.

Im Kampf blendet der sichere Zustandswechsel die Buttons aus. Erst nach
Kampfende wird die Zuordnung neu berechnet.

Native Optionen in allen fünf Flavors sowie der Canvas-Fallback enthalten beide
Steuerelemente. Ohne geladenes Questie ist die Option deaktiviert; der Abstandsregler
ist zusätzlich bei ausgeschalteten Buttons deaktiviert.

Für [#134](https://github.com/simonjacknine/next/issues/134) war das lokale
XERJ-Programm unter Linux nicht verfügbar. Der Abgleich erfolgte mit `rg`,
Hated WoW MCP und [Questie 12.21.0](https://github.com/Questie/Questie/releases/tag/bundle/v12.21.0%2Bv1.1.15).
In `Modules/Tracker` zeigen `TrackerQuestFrame.lua` und `QuestieTracker.lua` die
getrennten Höhen von Scrollfenster und Inhalt. `LinePool/TrackerLinePool.lua`,
`LinePool/LineBuilder.lua` und `LinePool/ExpandQuestButton.lua` belegen
Elternframes, Position und Größe. Im Spiel bleiben das Scrollen einer langen
Liste, Größenänderungen mit und ohne Gebietsüberschriften sowie der Wechsel
in und aus dem Kampf zu prüfen.
