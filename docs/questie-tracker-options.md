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
Questtitel selbst noch sichtbar ist. Ältere Layouts ohne Scrollfenster
verwenden eine Grundgröße von 22 Pixeln mit angepasster Skalierung.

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

## Verschieben und Verkleinern ab 1.9.19 (Vorschau)

Beim Verkleinern bewegt sich der äußere Rahmen bereits, während die Liste
noch ihre alte Höhe hat. In [Questie 12.21.0](https://github.com/Questie/Questie/blob/0ad55d74bb72e85d2711c8aa8b2291d40352a25e/Modules/Tracker/TrackerBaseFrame.lua#L403-L517)
und [12.22.0](https://github.com/Questie/Questie/blob/4375f4d92fd2db4dee054a405e7bbacddce66195/Modules/Tracker/TrackerBaseFrame.lua#L403-L517)
übernimmt Questie die neuen Maße im Abstand von 120 ms. Next! begrenzt die
Symbole zusätzlich auf die Ober- und Unterkante von `Questie_BaseFrame`.
Fehlt das Scrollfenster einer bekannten Liste beim Neuaufbau, bleiben
ihre Buttons bis zur nächsten gültigen Messung ausgeblendet.

Beim Ziehen meldet Questie den Beginn und das Ende am äußeren Rahmen.
Nur während `isMoving` oder `isSizing` aktiv ist, prüft Next! die Position
in jedem Bild auf einem eigenen Frame. Questies kurze Unterbrechungen
beim Anpassen der Größe beenden den Abgleich nicht. Beim Loslassen prüft
Next! die letzte Position sofort und im folgenden Bild. Bei Abbruch,
Ausblenden oder Abschalten endet der Abgleich.

Im Kampf pausiert der Abgleich. Ziehst du den Tracker nach Kampfende
mit gedrückter Maustaste weiter, folgen die Symbole wieder ab dem ersten
Bild. Das gilt auch beim Verkleinern. Hast du die Maustaste im Kampf
losgelassen, genügt die einmalige Aktualisierung bei Kampfende.

## Prüfung von [#134](https://github.com/simonjacknine/next/issues/134)

In der Lua-Simulation mit 25 Quests schrumpfte der Rahmen von 300 auf
120 UI-Einheiten. Vor Questies nächster Aktualisierung ragten in 1.9.18
sechs von neun Symbolen über die Unterkante. Mit der Änderung blieben in
beiden Questie-Versionen nur die drei passenden Symbole sichtbar. Die
Simulation verwendete Questies Größen- und Ziehfunktionen mit nachgebildeten
WoW-Fenstern, Eingaben und Timern.

Im Spiel mit einer langen Liste schnell verkleinern, kurz gedrückt halten
und loslassen. Die unterste Zeile beim Ziehen und nach dem Loslassen
prüfen. Mit und ohne Kopfzeile wiederholen, dann den Tracker verschieben,
scrollen und den Wechsel in und aus dem Kampf testen. Dabei einmal die
Maustaste bis nach Kampfende gedrückt halten und einmal im Kampf loslassen.

## Verfügbarkeit und Quellen

Native Optionen in allen fünf Flavors sowie der Canvas-Fallback enthalten beide
Steuerelemente. Ohne geladenes Questie ist die Option deaktiviert; der Abstandsregler
ist zusätzlich bei ausgeschalteten Buttons deaktiviert.

Für #134 war das lokale XERJ-Programm unter Linux nicht verfügbar. Der
Abgleich erfolgte mit `rg`, Hated WoW MCP und den oben verlinkten Questie-Versionen.
In `Modules/Tracker` zeigen `TrackerQuestFrame.lua` und `QuestieTracker.lua` die
getrennten Höhen von Scrollfenster und Inhalt. `LinePool/TrackerLinePool.lua`,
`LinePool/LineBuilder.lua` und `LinePool/ExpandQuestButton.lua` belegen
Elternframes, Position und Größe.
