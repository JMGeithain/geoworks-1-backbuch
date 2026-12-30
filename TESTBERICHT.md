# Testbericht Backbuch 1.0

Stand: 16. Dezember 2026. Geprüft in Basebox mit GeoWorks 1.2.8
deutsch (800×600, 16 Farben) und per Host-Tests. **Nicht** auf
Johannes' System bestätigt, **nichts auf GitHub hochgeladen**.

## Auslieferungsdatei

- `backbuch.geo`, **49.552 Byte**, Token `G1BB`, Langname „Backbuch“
- SHA256 `d45767f0ec0471d8945ce64aae28bb2b8ccf193649f0f8fd9fa07ddf9fb2cc13`
- Die in Basebox getestete Datei in `WORLD\BACKBUCH.GEO` ist
  hashgleich mit dem Build und mit der Datei im ZIP (geprüft).
- Startgröße 640×460, Maximalgröße 2048×1536, Berkeley (0202h).

## Host-Tests

`python3 tests/test_backbuch.py` — **686 Prüfungen bestanden**:

- 7 Kategorien × 6 = 42 Rezepte, eindeutige Titel, alle Pflichtfelder,
  Temperatur mit °C, ≥ 5 Zutaten, 6–12 Schritte, Abschnitte vorhanden.
- LZ77-Roundtrip, Rohstrom 53.373 Byte, komprimiert 20.439 Byte,
  CRC16 `0xb054`, Index-Offsets/-Längen und `recipe_data` exakt.
- `BACKBUCH.DAT`: Anlegen, Wachsen (1 Rezept 89 Byte → 2 Rezepte
  162 Byte im Format-Spiegel), Wiederladen, beschädigte Dateien
  (Kopf, abgeschnitten, CRC-Fehler, Rest-Byte) erkannt.
- `EINKAUF.DAT`: Roundtrip inkl. Abhaken, beschädigte Dateien erkannt.
- Mengenlogik-Spiegel: `250`, `1,5`, `1/2`, `1 1/2`, Bereich `2-3`
  bewusst nicht rechenbar, halb/doppelt, Zusammenführen
  (250 g + 200 g Mehl = 450 g), keine exakten Duplikate.
- Druckdatei: CRLF, CP850-Umlaute, `[ ]`/`[x]`, Kopf mit Datum;
  die in Basebox erzeugte `EINKAUF.TXT` gleich mitgeprüft.
- Quelle: Berkeley-Font-ID, keine TODO/FIXME-Platzhalter,
  Projektname/Token, Icon-Raster 64×40.

## In Basebox geprüft (GeoWorks 1.2.8 deutsch)

- Icon im GeoManager in `WORLD` sichtbar (Buch mit Torte), Start per
  Doppelklick, Startansicht mit Kategorien, Liste, Suche, sechs
  Schaltflächen, Berkeley und Umlaute korrekt.
- Suche „Kaese“ findet Käsekuchen und Käse-Sahne-Torte; Suche nach
  eigenem Rezept („Testkekse“) findet es.
- Rezeptansicht mit Meta-Zeilen, Zutaten (inkl. Zwischenüberschriften),
  nummerierter Anleitung, Gradzeichen; Scrollen per Pfeil runter/hoch,
  Leertaste (Seite vor) und Bild ab.
- Zutatenwahl: einzelne Zutat abwählen, Menge 1x → 2x, Übernehmen;
  verdoppelte Mengen korrekt (z. B. 150 g Butter → 300 g), abgewählte
  Zutat fehlt, Status zählt die übernommenen Zutaten.
- Einkaufsliste: eigener Eintrag, Zusammenführen (300 g + 100 g
  Zucker = 400 g), Abhaken per Klick, Löschen, Druckdatei schreiben.
  `EINKAUF.TXT` auf dem Host geprüft: Datum 16.12.2026, `[x]`/`[ ]`,
  CP850-Umlaute, CRLF.
- Eigenes Rezept 1 angelegt und gespeichert: Ordner
  `DOCUMENT\BACKBUCH` und `BACKBUCH.DAT` (255 Byte) entstanden,
  Rezept sofort geöffnet, Kategorie/Titel/Zutaten/Schritte korrekt.
- Eigenes Rezept 2 (Kategorie Kekse) angelegt: `BACKBUCH.DAT` wuchs
  auf 462 Byte. Zutaten des eigenen Rezepts in die Einkaufsliste
  übernommen und Druckdatei geschrieben.
- GeoWorks-Neustart: Eigene (2) wieder da, Kategorie „Eigene“ zeigt
  beide mit „(eigen)“, Einkaufsliste mit allen Einträgen erhalten.
- Eigenes Rezept geändert (Titel „Testkekse 2“, Datei 464 Byte) und
  danach mit Rückfrage gelöscht (Eigene 1, Datei 255 Byte).
- Hilfeansicht mit Leertaste durchgeblättert (Einkaufsliste, Drucken,
  Eigene Rezepte, Tasten), Esc zurück.
- Beschädigte `BACKBUCH.DAT`/`EINKAUF.DAT`: App startet, meldet
  „BACKBUCH.DAT ist beschädigt – eigene Rezepte nicht geladen.“,
  eingebaute Rezepte normal nutzbar, Eigene (0).
- Fenster vergrößern per Ziehen gesehen (größere Liste); die App
  zeichnet aus echten Fenster-/Schriftmaßen neu.

## Gefundene und behobene Fehler während des Tests

- Segmentregister-Reihenfolge in Suche/Rezeptkopie/Umbenennen
  (Suche fand anfangs nichts).
- Bild ab ließ das Fenster weiß werden: Das GenView scrollt selbst
  und verbraucht die Taste. Die App zeichnet jetzt relativ zum
  sichtbaren Ausschnitt (`GrGetWinBounds`-Ursprung, Maus ebenso
  zurückgerechnet) und übersetzt die Ausschnitt-Verschiebung in
  Seitenblättern. Bild ab blättert jetzt.
- Zähler/Bytezahlen wurden durch `mul` (DX:AX) gelöscht
  (Übernahme-Zählung, Einkaufslisten-Kopf, Laden) — behoben.
- Editor-Tippen ging verloren (Zeichen wurde von `field_len`
  überschrieben) — behoben.
- Fehlendes LF vor `#Zutaten` bei eigenen Rezepten — behoben.
- Leere Endzeile erzeugte einen leeren Schritt — behoben.
- `validate_own` fehlte ein `pop si`: Neustart mit eigenen Rezepten
  stürzte mit „bad handle“ ab — behoben und Neustart danach geprüft.
- Leertaste in der Hilfe blätterte nicht — behoben.
- Beschädigte Datendateien wurden still leer gezeigt — werden jetzt
  beim Start offen gemeldet und beim Speichern als `.SIK` gesichert.

## Ehrliche Grenzen / nur auf Johannes' System prüfbar

- **Kein direkter Druckknopf.** Das SDK dokumentiert keine
  Spooler-/Drucker-API für GeoWorks 1.2.8 (Recherche in
  `RECHERCHE-DRUCK-BASEBOX.md`). Geliefert wird die Druckdatei
  `EINKAUF.TXT`; Ausdruck über Notizblock/GeoWrite mit dem
  eingestellten Drucker. Echter Ausdruck nur bei Johannes prüfbar.
- **Bild auf** blieb in Basebox wirkungslos (GenView verbraucht die
  Taste, Ausschnitt ändert sich nicht); Pfeil hoch, Leertaste,
  Bild ab und Maus blättern. Auf echter Tastatur bitte bestätigen.
- Echtes Maximieren und sehr kleines Fenster ließen sich mit dem
  Testhelfer nicht zuverlässig auslösen (Ziehen vergrößerte das
  Fenster; Klicks auf die Fensterknöpfe minimierten). Bitte auf
  Johannes' System prüfen.
- Umlaut-Tippen (ä/ö/ü/ß) konnte der Testhelfer wegen
  QWERTZ-/Shift-Abbildung nicht zuverlässig senden; Anzeige und
  Suche mit ausgeschriebenen Umlauten sind geprüft, direktes Tippen
  bitte bestätigen. Entprellung: Doppelbuchstaben und Satzzeichen
  in Suche/Einkauf/Editor ohne Doppelzeichen gesehen.
- Basebox-Screenshots vertauschen Rot/Blau; Farben bitte am echten
  System beurteilen. 16 Farben sind der normale Modus, eine eigene
  Echtfarben-Fassung gibt es wie bei den anderen GeoWorks-1-Apps nicht.
- Stress an den Obergrenzen (40 eigene Rezepte, 128 Einträge) ist
  per Format-/Logiktests und Zähl-/Meldecode abgesichert, aber nicht
  vollständig in der GUI durchgespielt.

## Vorschau

`vorschau/01-uebersicht.png` bis `07-icon.png`: Übersicht, Rezept,
Einkaufsliste, eigenes Rezept im Editor, Icon im GeoManager,
größeres Fenster, Icon-Entwurf. Screenshots aus der laufenden App;
Rot/Blau ist in Basebox-Aufnahmen vertauscht.

## Version 1.1 (16. Dezember 2026)

`fertig/backbuch.geo` 56.768 Byte, SHA256 `5456946cb2c8e2b7d8cf7537ef5eec17f84f133172c2e559ad2f36b6b972cff4`,
hashgleich mit der in Basebox (GeoWorks 1.2.8 deutsch) getesteten
Datei in `testdrive/dosdrive/GEOWORKS/WORLD/BACKBUCH.GEO`.
Host-Tests: 686 Prüfungen bestanden.

Echt systemeigen: GenPrimary mit Menüleiste (Datei/Hilfe als
GenInteraction-Menüs mit GenTrigger-Einträgen, Verlassen F3 an die
Application), GenView mit echten Bildlaufleisten (Attribute
0xF830/0x8080, Dokumentgröße per Nachricht 0x421F), Hilfefenster als
GenTextDisplay-Dialog mit eigener Bildlaufleiste und Seite
hoch/runter, Info als GenSummons mit eigener GenView. Kein
GenMenu/GenHelpControl in 1.2.8 belegt; Hilfe als eingebettetes
Fenster wie AMATEUR/UKI/CLOCK, keine externe Hilfedatei.

In Basebox geprüft: Start per GeoManager-Icon, Datei-Menü
aufgeklappt und alle Punkte ausgeführt (Rezept öffnen, Neues
eigenes Rezept, Ändern/Löschen mit Rückfrage, Einkaufsliste,
Druckdatei schreiben inkl. EINKAUF.TXT auf dem Host und
Zusammenzählen 80 g + 200 g Zucker = 280 g, Verlassen), Hilfe-Menü,
Hilfefenster blättern (Seite runter) und Esc, Info-Dialog OK,
Rollbalken ziehen in Liste und Rezept, Bild ab und Bild auf in
Liste und Rezept ohne Layout-Schrumpfen und ohne
Überlagerungs-Spuren, Suche "kaese" findet Käse-Rezepte,
Zutatenwahl und Übernehmen, eigenes Rezept angelegt
(BACKBUCH.DAT 255 -> 373 Byte, eigene Rezepte: 2) und wieder
gelöscht (255 Byte), 1.0-Daten (Eigene (1)) werden gelesen,
Maximieren füllt den Bildschirm, Editor im kleinen Fenster
kompakt bedienbar.

Gefundene und behobene Fehler: ST_W wurde aus zerstörtem AX
gerechnet (Fensterbreite minus Origin-y, Layout schrumpfte beim
Scrollen); Dokumentbreite/-höhe nie unter 640/460 melden, sonst
passt die View ihre Größe an und schrumpft; Primary braucht die
Tetris-/Net-Hinweise, sonst ändert die View bei jeder
Dokumentgrößen-Meldung ihre Geometrie (Suche machte das Fenster
riesig grau); PDF-Dateimenü-Weg (leerer Moniker) ohne PrintControl
riesig grau, Net-Weg mit eigenem "Datei"-Moniker geht;
MSG_GEN_VIEW_SET_ORIGIN-Kandidat 0x4212 wirkt in 1.2.8 nicht,
Scroll-Sync läuft über Origin aus GrGetWinBounds plus
Vollbild-Neuzeichnen nach Origin-Wechsel gegen Spuren.

Grenzen: F1 löste in Basebox nichts aus (Accelerator steht im
Menü), echter Ausdruck, CUA-Stil, Farben (Basebox-Screenshots
vertauschen Rot/Blau) und Umlaut-Tastatur bleiben Johannes' Retest.
Kochbuch 1.1 ist separat gebaut; die hier gefundenen
Scroll-/Geometrie-Erkenntnisse sind dorthin übertragbar.

## Version 1.2 (16.12.2026)

Johannes bestätigte 1.1 („wunderbar, es läuft“) und beauftragte den
Umbau wie im neuen Kochbuch: Infobox mit Logo und Esc, Info im
Datei-Menü, alle Knöpfe als echte PC/GEOS-Knöpfe.

- `fertig/backbuch.geo` 62.228 Byte, Token `G1BB`, SHA256
  `96a473baf24ca650f6d1d9730c2b446ead6263a31382ee7b9b721a83bea69d5f`,
  hashgleich Basebox-getestet und im ZIP. Nach `GEOWORKS\WORLD`
  ersetzen, Daten in `DOCUMENT\BACKBUCH` bleiben (1.0/1.1-kompatibel).
- Infobox wie PDF-Betrachter: Titel „Backbuch“, „Version 1.2 für
  GeoWorks Ensemble 1.*“, JME-Logo 72×72 (`logo.inc` byteidentisch
  zum PDF-Betrachter), Beschreibung, „2026 © by Möllerjaner /
  Johannes Möller, Syhra“. „Info über Backbuch“ steht im Datei-Menü
  vor Verlassen; Hilfe-Menü enthält nur die Hilfe.
- Echte Knopfleiste (GenTrigger) unter der View: Zurück, Öffnen,
  Zutaten, Einkauf, Neu, Ändern, Löschen, Hilfe. Keine selbst
  gezeichneten Rechtecke mehr. Modus-spezifische Aktionen im neuen
  Backbuch-Menü, weil ein Beschriftungswechsel je Modus per
  MSG_GEN_USE_VIS_MONIKER in GeoWorks 1 nicht belegt möglich ist
  (Kochbuch 1.2; ein eigener Sync-Versuch per ObjMessage blieb in
  Basebox hängen und wurde entfernt).
- Host-Tests: 697 Prüfungen bestanden.
- Basebox GeoWorks 1.2.8 deutsch, eigene Testkopie: Start per
  Icon, Übersicht mit Knopfleiste, Datei-Menü mit Info aufgeklappt
  fotografiert, Info geöffnet (Logo), Esc schließt, erneut
  geöffnet, OK schließt; Öffnen/Zutaten/Übernehmen in Einkaufsliste
  mit Zusammenzählen, Hilfe-Knopf und Esc, Zurück, Suche „kaese“,
  Neu-Editor mit Speichern über Backbuch-Menü (BACKBUCH.DAT
  255 → 389 Byte), Neustart mit „Eigene (2)“, Druckdatei
  EINKAUF.TXT auf dem Host geprüft, Löschen-Rückfrage mit
  Nein und Ja über das Backbuch-Menü, Verlassen per F3.
- Grenzen: F1 löste in Basebox weiterhin nichts aus; echtes
  Maximieren/kleines Fenster, Umlaut-Tastatur, echter Ausdruck
  und Farben/UI-Stil bleiben Johannes' Retest. Nichts hochgeladen;
  GitHub-Update (gegenüber 1.1 Head `d8e4522`) ist vorbereitet.

## Version 1.3 (16.12.2026)

Johannes bestätigte 1.2 auf seinem System, meldete aber: „die
Schrift ist etwas zu groß“. Die Infobox lobte er („das
info-Menü ist super!“) – sie bleibt unverändert, nur die
Versionsnummer ist angepasst. Keine Funktionsänderung.

- Inhaltsschrift (Berkeley 0202h) eine Stufe kleiner:
  10/11/12/14 statt 11/12/14/15 Punkt je Fensterbreite
  (<360 / 360–519 / 520–899 / ≥900). Bei Johannes' Fenstergröße
  und im Startfenster 14 → 12, maximiert 15 → 14. Titel
  (BODY+5), Rezepttitel (BODY+4) und Zwischenköpfe (BODY+1)
  schrumpfen relativ mit. Hilfe: Text 12 → 11, Überschrift
  14 → 12, Titel 18 → 16. Menü-/Knopftexte sind Systemschrift
  des UI-Stils und unverändert; Infobox fest 18/12/10/12 wie 1.2.
- Layout rechnet aus BODYFS (Zeilenhöhe BODY+5, sichtbare
  Zeilen, Umbruch, Klickziele, Dokumentgröße). Zwei
  Halbzeilen-Fehler behoben, die mit kleinerer Schrift sichtbar
  wurden: Inhaltsunterkante aufs Zeilenraster gezogen und
  Reservezeile im Rezept nur bei gebrochener Scrollposition.
- `fertig/backbuch.geo` 62.244 Byte, Token `G1BB`, SHA256
  `b7d63298366f97c127600933a30a9ae80a7632b71983777a7f21722cc3a504ff`,
  hashgleich Basebox-getestet und im ZIP. Nach `GEOWORKS\WORLD`
  über 1.2 kopieren, Daten in `DOCUMENT\BACKBUCH` bleiben.
- Host-Tests: 709 Prüfungen bestanden (inkl. Schriftskala,
  Hilfe-Größen, Infobox unverändert, Version 1.3).
- Basebox GeoWorks 1.2.8 deutsch, eigene Testkopie: Start per
  Icon, Übersicht (12 statt 11 Rezepte sichtbar), Suche „kaese“
  findet Käsekuchen/Käse-Sahne-Torte, Esc leert, Rezept öffnen,
  Bild ab/auf, Zutatenwahl, Einkaufsliste, Editor „Neu“, Hilfe
  im Systemfenster, Datei-Menü mit Info, Infobox „Version 1.3“
  mit Logo und Esc, maximiert (24 Rezepte sichtbar), Verlassen
  per F3. Vorschau neu: Übersicht, Rezept, Einkaufsliste,
  Editor, maximiert, Datei-Menü, Hilfe, Info.
- Grenzen: „*“ ließ sich in Basebox wegen Tastaturlayout nicht
  tippen (auf Johannes' System in 1.2 als „Keine Treffer“
  belegt, Suchlogik unverändert); Fenster kleiner ziehen war
  in Basebox nicht zuverlässig greifbar (Normalfenster und
  maximiert geprüft); F1 weiterhin wirkungslos in Basebox.
  Schriftgröße, F1, kleines Fenster, Umlaut-Tastatur, Ausdruck
  und Farben/UI-Stil bleiben Johannes' Retest. Nichts
  hochgeladen; GitHub-Update gegenüber 1.2 Head `fad81bc`
  ist vorbereitet (Manifest).

## Version 1.4 (17.12.2026)

Johannes bestätigte 1.3 auf seinem System (Schrift passt),
meldete aber: „Allerdings beim Start geht sie noch
übereinander.“ Sichtbar ragte „Muffins & Blechkuchen“ über
die senkrechte Trennlinie in die Rezeptspalte, und bei
„Eigene (0)“ überlappten Klammern/Ziffer. Keine
Funktionsänderung, keine Schriftgrößenänderung (weiter
Berkeley 10/11/12/14), Infobox unverändert außer Version 1.4,
Datenformate unverändert kompatibel.

Ursache (im Code verifiziert): `draw_list` setzte die
Kategoriespalte fest auf 30 % der Fensterbreite (min. 120,
max. 220), Kategorien bei x=14, Trennlinie CATW+12, Rezepte
CATW+18, Auswahlbalken x=8 Breite CATW, kein Clipping. Bei
Fensterbreite knapp über 520 (BODYFS 12) war CATW nur 156,
Trennlinie bei 168, die echte Berkeley-Breite von „Muffins &
Blechkuchen“ aber ca. 183 (Johannes-Screenshot), während
`text_width_cs` (Prozenttabellen + 25 % Korrektur) nur ca.
151 schätzt. „Eigene (n)“ wurde als `text_str` plus einzelne
`text_char`/`text_num` mit diesen zu kleinen Schätzvorschüben
gezeichnet, daher die überlappenden Klammern. Die
Erstzeichnung war nicht die Ursache: `draw_all` liest die
echten WinBounds und setzt BODYFS vor `draw_list`.

Korrektur: Mindest-CATW wird bei aktueller BODYFS aus der
kalibrierten echten Breite der längsten Kategorie
(`cat_filter_6`) abgeleitet: Schätzbreite × 183/151
(`calib_width`) + 18. Mindestbreiten je BODYFS:
10 → 171, 11 → 186, 12 → 201, 13 → 218, 14 → 233; der Text
(x=14) endet damit 16 Einheiten vor der Trennlinie
(CATW+12) und mit 12 Luft im Auswahlbalken (x=8, Breite
CATW). Weiße Überlagerung (bis CATW+18), Rezept-x (CATW+18)
und Mausgrenze (`start_select`: CATW+12) rechnen alle aus
ST_CATW und bleiben konsistent. „Eigene (n)“ wird komplett
in SCR_LINE zusammengesetzt (dort in `draw_list` frei, die
Rezepte nutzen SCR_IDS) und mit einem einzigen GrDrawText
(`text_bufz`) gezeichnet. Nur bei extrem schmalem Fenster
wird CATW auf W−90 gedeckelt (Rezeptspalte behält Platz)
und `draw_cat_label` kürzt die Beschriftung sauber vor der
Trennlinie statt zu überlagern; das greift erst unter ca.
261 Ansichtsbreite (BODYFS 10), Start-/Normal-/Maximalfenster
passen vollständig.

Ergänzung vor dem Upload (ebenfalls 1.4): Im ersten
1.4-Testbericht fiel auf, dass die Editor-Zeichenzähler
(z. B. „(0/63)“) noch dieselbe Schätzvorschub-Überlappung
zeigten. Daraufhin wurden alle mehrteilig gezeichneten
Texte im ganzen Programm auditiert. Kernursache: Die
Zeichen-Primitive `text_str`, `text_buf` und `text_char`
rückten `ST_TX` nur um die geschätzte Breite vor
(Prozenttabellen + 25 %), die Berkeley um den Faktor
183/151 unterschätzt; jeder folgende Textteil auf
derselben Zeile überlappte. Korrektur je Fundstelle:
(1) Alle drei Primitive rechnen den Cursorvorschub jetzt
mit `calib_width` (betrifft Editor-Kategorie
„< Kategorie >“, Feldtext+Cursor „_“, „Suche: “+Suchtext+
Cursor, „Neu: “+Eingabetext+Cursor, Kästchen+Text in
Einkaufsliste und Zutatenwahl, „Für: “+Rezepttitel,
Listentitel+„(eigen)“, Kategorie+„(eigen)“ in der
Rezeptansicht). (2) Die Editor-Zähler „(n/max)“ werden
zusätzlich einteilig in SCR_LINE zusammengesetzt
(`buf_num`) und mit einem GrDrawText gezeichnet, weil
Ziffern und „/“ in Berkeley echt breiter sind als selbst
die kalibrierte Einzelzeichen-Schätzung (in Basebox
zuerst nur kalibriert geprüft: „/“ überlappte weiter;
einteilig sauber). Die stückweise Zahlenroutine
`text_num` wurde entfernt. (3) Status- und
Rückfragetexte waren schon in SCR_STATUS zusammengesetzt
und einteilig, Rezeptzeilen ebenso über `emit_line`;
keine Änderung nötig. (4) Breitenvergleiche mit
Schätzbreite wurden kalibriert: „Backbuch“ rechtsbündig
in der Titelzeile, Rezepttitel-Schriftanpassung,
Kürzungen in Zutatenwahl (W−80) und Editor (W−44, beide
Feldarten). (5) Umbruch-Kapazität `px_to_cap` Faktor
68 → 65, damit Zeilen nicht in die Rollbalken-Reserve
ragen. Infobox unverändert (jede Zeile einzeln zentriert,
kein mehrteiliges Überlappen; von Johannes gelobt).

- `fertig/backbuch.geo` 62.536 Byte, Token `G1BB`, SHA256
  `1e30281f8d5db8b578f2ce784107d51161eec3879351fe0b2d2a81b723a8a56a`,
  hashgleich mit der in Basebox getesteten Datei in
  `testdrive/dosdrive/GEOWORKS/WORLD/BACKBUCH.GEO` und im ZIP.
  Nach `GEOWORKS\WORLD` über 1.3 kopieren, Daten in
  `DOCUMENT\BACKBUCH` bleiben.
- Host-Tests: 815 Prüfungen bestanden (neu: kalibrierte
  Mindest-CATW je BODYFS 10/11/12/14, längste Kategorie und
  „Eigene (0)/(1)/(40)“ vor der Trennlinie, Fenster-Matrix
  inkl. Deckel/Kürzung bei W=200, einteilige
  Eigene-Zeichnung, Version 1.4, Schriftskala unverändert;
  Ergänzung: kalibrierter Cursorvorschub in allen drei
  Primitiven, mindestens 12 kalibrierte Breitenstellen,
  `px_to_cap`-Faktor 65, einteiliger Editor-Zähler über
  `buf_num`, keine stückweise Zahlenroutine, maximaler
  Zähler „(2079/2079)“ passt ab x=W−110, kalibrierter
  Vorschub für alle mehrteiligen Vorsätze).
- Basebox GeoWorks 1.2.8 deutsch, eigene Testkopie und eigene
  Instanz (Display :96, weil :99 durch eine andere
  Basebox-Instanz belegt war; gleiche Geometrie 1024×768,
  Fenster 800×600). Screenshots `testdrive/shots/14-*.png`:
  Kaltstart per GeoManager-Icon, erste Ansicht sofort vor
  jedem Klick (`14-01-kaltstart.png`: „Muffins & Blechkuchen“
  endet bei x=280, Trennlinie x=316, Rezepte x=322,
  „Eigene (1)“ ohne Überlappung); Suche „xyzqq“ → „Keine
  Treffer“ rechts der Linie, Esc leert („*“ wird im
  Basebox-Tastaturlayout zu „8“, Grenze wie 1.3); Kategorie
  „Muffins & Blechkuchen“ per Maus gewählt (Auswahlbalken
  enthält die ganze Beschriftung), Rezept geöffnet,
  Zutatenwahl, Übernehmen in Einkaufsliste, Editor „Neu“ und
  zurück, Hilfe im Systemfenster und Esc, Datei-Menü mit
  Info, Infobox „Version 1.4“ mit Logo, Esc schließt, erneut
  geöffnet, OK schließt; maximiert per Titelbalken-Doppelklick
  (BODYFS 12, Johannes-ähnlich: Kategorie endet x=363,
  Trennlinie x=396, Rezepte x=403, „Eigene (1)“ sauber),
  zurück normal; Verlassen per F3 und Neustart per Icon
  (wieder saubere Startansicht, Eigene (1)). Zusätzlich mit
  Testdaten in der eigenen Testkopie: „Eigene (0)“ ohne
  Datendatei und „Eigene (40)“ mit 40 Datensätzen, normal und
  maximiert, beide ohne Überlappung; Originaldaten danach
  wiederhergestellt. Vorschau neu aus laufender 1.4:
  Übersicht, maximiert, Datei-Menü, Info.
- Basebox-Matrix der Ergänzung (endgültige 1.4,
  Screenshots `testdrive/shots/14e-*.png`, eigene Instanz
  Display :96): Kaltstart per Icon (`14e-22`, „Muffins &
  Blechkuchen“ vor der Linie, „Eigene (1)“, „Suche: _“
  sauber), Editor „Neu“ normal (`14e-23`, Zähler
  „(0/63)“, „(0/95)“, „(0/127)“, „(0/1215)“ ohne
  Überlappung, „< Kuchen >“ sauber) und maximiert
  (`14e-24`, alle fünf Zähler inkl. „(0/2079)“ sichtbar
  und sauber); eigenes Rezept eingetippt (`14e-26`,
  Zähler „(10/63)“/„(20/95)“/„(32/127)“/„(30/1215)“/
  „(37/2079)“, Cursor nach Feldtext ohne Überlappung),
  gespeichert (BACKBUCH.DAT 255 → 416 Byte, Rezeptansicht
  „Kekse (eigen)“ sauber, `14e-28c`), geändert
  (Titel „Testkuchen2“, 417 Byte, `14e-29c`/`14e-30`);
  Zutatenwahl („Für: Testkuchen2“, Kästchen+Text sauber,
  `14e-31b`), Übernehmen in Einkaufsliste (Kästchen+Text,
  „Neu: _“, Status einteilig, `14e-33`, EINKAUF.DAT
  458 → 480 Byte); Übersicht maximiert („Eigene (2)“,
  Titel+„(eigen)“ sauber, `14e-34b`), Suche „kaese“
  findet Käse-Rezepte („Suche: kaese _“ sauber,
  `14e-35e`), Esc leert; Hilfe über Hilfe-Menü und Esc
  (`14e-36c`), Info über Datei-Menü („Version 1.4“,
  Logo, `14e-37b`), Esc schließt; zurück normal
  (`14e-38`), Verlassen (Alt+F4) und Neustart per Icon
  (Eigene (2) bleibt, `14e-40`). Testdaten danach auf
  den Ausgangsstand zurückgesetzt. Vorschau neu aus
  laufender endgültiger 1.4: Übersicht (01), Editor (04),
  maximiert (06).
- Grenzen: Fenster kleiner ziehen war in Basebox nicht
  zuverlässig greifbar (Normalfenster und maximiert geprüft;
  sehr schmales Fenster ist per Host-Matrix und Kürzungscode
  abgesichert, aber nicht in der GUI fotografiert; in einem
  extrem schmalen Editorfenster könnten lange
  Feldbezeichnungen theoretisch bis an den fest bei W−110
  beginnenden Zähler ragen, Normal-/Startfenster und
  maximiert sind geprüft). F1 weiterhin wirkungslos in
  Basebox, „*“ nicht tippbar. Schrift, F1, kleines
  Fenster, Umlaut-Tastatur, Ausdruck und Farben/UI-Stil
  bleiben Johannes' Retest. Nichts hochgeladen;
  GitHub-Update gegenüber 1.3 Head `d53b6f7` ist vorbereitet
  (Manifest).

## Version 1.4.1 (28.12.2026)

- Infobox: „Programmiert mit Hilfe von KI (Muse, ChatGPT und Claude)“ (10 pt, fester Anfang 39, Box 420×270 statt 420×252), sonst wie 1.4.
- `fertig/backbuch.geo` 62.632 Byte. Basebox GeoWorks 1.2.8, 640×480: Info-Screenshot, ESC, erneut, OK (siehe Batch-G1-Bericht).

## Version 1.4.2 (30.12.2026)

- Bildschirmfüllend/randfüllend wie Kochbuch 1.4.3: Haupt-View
  Expand-Bevorzugung 0x8000 (Uki-Muster, Feld 0x2A=7, Feld
  0x42=0x22) statt fest 640×460, feste Dokumentgrenzen
  10000×10000 statt Rückkopplung, Knopfleiste Expand-Breite
  0x4014. Sync-Top ans Inhaltsende geklemmt (doc_totals), damit
  der Balken nicht ins Leere scrollt.
- Ab 920×540 Ansicht Berkeley 18 statt 14 Punkt; Titel,
  Rezepttitel, Zwischenkopf und Fehlertext bei 18 gedeckelt,
  Editor-Zähler und Beschriftungsvorschub bei 18 angepasst.
  Kategoriespalte über kalibriertes Mindestmass, übrige Spalten
  rechnen aus ST_W ans rechte Fensterende.
- `fertig/backbuch.geo` 62.680 Byte, SHA256 `5619d450c5e3d576c3e1f2d084691099ff52481c0ebeb030f6a934687cd7021a`,
  hashgleich mit der in Basebox getesteten `WORLD/BACKBUCH.GEO`.
  Remote-Basis vor dem Bau geprüft: GitHub
  JMGeithain/geoworks-1-backbuch Head `6b9a9e4` (1.4), lokal
  1.4.1 liegt davor, keine Divergenz. Nichts hochgeladen.
- Basebox GeoWorks 1.2.8 deutsch, SVGA 800×600, eigene Kopie,
  selbst angesehen: Start (unverändert), Alt+F10 maximiert
  Ansicht füllt Breite und Höhe, Suche unten, Knöpfe am unteren
  Rand, Kategorie (Plätzchen) und Rezept maximiert, Einkauf,
  Editor „Neu“ maximiert (Felder/Zähler rechts), Zurück,
  Datei-Menü, Info „Version 1.4.2“ mit exakter KI-Zeile und
  Logo, ESC schließt nur Info, erneut öffnen, OK schließt,
  keine Schraffur, Wiederherstellen per Knopf. Vorschau
  `vorschau/11-maximiert-142.png`, `vorschau/10-info.png`.
- Ehrliche Grenze: 800×600 bleibt unter 920×540, Berkeley
  18 Punkt greift erst auf Johannes' großer Fläche. Geprüft
  wurde sie mit einer Probevariante (gleicher Code, Schwellen
  nur für den Test gesenkt, nicht ausgeliefert): Liste, Rezept
  und Editor in 18 Punkt ohne Überlauf oder Überlagerung,
  `vorschau/12-grossbild-18pt-probe.png`. Retest maximiert auf
  Johannes' System entscheidet.
