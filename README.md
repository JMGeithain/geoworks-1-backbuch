# Backbuch 1.4.2 für GeoWorks 1

Ein deutsches Backbuch für GeoWorks 1.2.8: 42 eingebaute Rezepte,
Einkaufsliste mit Druckdatei und eigene Rezepte in einer mitwachsenden
Datendatei. Alle Texte in der Systemschrift Berkeley (Font-ID 0202h).

## Auslieferungsdatei

- `fertig/backbuch.geo` — **62.680 Byte**, Token `G1BB`, Langname „Backbuch“
- SHA256: `5619d450c5e3d576c3e1f2d084691099ff52481c0ebeb030f6a934687cd7021a`

## Installation

1. `backbuch.geo` in den Ordner `GEOWORKS\WORLD` kopieren und eine
   vorhandene 1.0/1.1/1.2/1.3 damit ersetzen (unter DOS `BACKBUCH.GEO`).
   Vorhandene `BACKBUCH.DAT`/`EINKAUF.DAT` in
   `GEOWORKS\DOCUMENT\BACKBUCH` bleiben erhalten und werden weiter
   benutzt. Eine separate Hilfedatei gibt es nicht zu kopieren:
   GeoWorks 1.2.8 hat kein Hilfedatei-System (kein GenHelpControl,
   das ist PC/GEOS 2.0); der Hilfetext steckt in der `.GEO` selbst,
   wie bei den 1.2-Originalen AMATEUR/UKI/CLOCK.
2. Im GeoManager den Ordner `WORLD` öffnen und das Backbuch-Icon
   (aufgeschlagenes Buch mit Torte) doppelt anklicken.
3. Mehr ist nicht nötig: Beim ersten Speichern legt die App den Ordner
   `GEOWORKS\DOCUMENT\BACKBUCH` und ihre Datendateien selbst an.

## Dateien der App

| Datei | Ort | Zweck |
|---|---|---|
| `BACKBUCH.GEO` | `GEOWORKS\WORLD` | die App |
| `BACKBUCH.DAT` | `GEOWORKS\DOCUMENT\BACKBUCH` | eigene Rezepte, wächst mit jedem Rezept |
| `EINKAUF.DAT` | `GEOWORKS\DOCUMENT\BACKBUCH` | Einkaufsliste, bleibt nach Neustart erhalten |
| `EINKAUF.TXT` | `GEOWORKS\DOCUMENT\BACKBUCH` | Druckdatei der Einkaufsliste |
| `BACKBUCH.SIK` / `EINKAUF.SIK` | wie oben | Sicherung einer beschädigten Datendatei, falls nötig |

Eine Start-Datendatei wird nicht gebraucht und ist deshalb nicht im Paket.

## Inhalt

42 eigene, klassische Rezepte, je 6 in sieben Kategorien:

- Kuchen
- Torten
- Plätzchen
- Kekse
- Pfefferkuchen (Lebkuchen)
- Muffins & Blechkuchen
- Brot & Brötchen

Jedes Rezept mit Portionen/Stückzahl, Zeit, Schwierigkeit, Formgröße,
Temperatur (Ober-/Unterhitze und ggf. Umluft), Backzeit, vollständigen
Zutaten und nummerierter Anleitung von der Vorbereitung über das Backen
bis zum Abkühlen und Fertigstellen.

## Bedienung

- **Übersicht:** links Kategorie wählen (auch „Eigene“), rechts Rezept
  anklicken, zweiter Klick oder Eingabe öffnet es. Einfach lostippen
  sucht in Titel, Zutaten und Kategorie; auch „Kaese“ findet „Käse“.
  Esc leert die Suche, Tab wechselt die Kategorie.
- **Rezept:** Pfeile hoch/runter und Bild ab blättern, Leertaste blättert
  eine Seite vor, Klick in die obere/untere Texthälfte blättert
  zurück/vor, Pfeile links/rechts zeigen das vorige/nächste Rezept,
  Esc geht zurück.
- **Einkaufsliste:** Im Rezept „Zutaten“ drücken, Zutaten abhaken,
  Menge halb/einfach/doppelt wählen (Backbuch-Menü: Menge wechseln), „Übernehmen (Zutatenwahl)“ im Backbuch-Menü oder Knopf „Zutaten“. Gleiche Zutaten
  werden zusammengezählt (250 g Mehl + 200 g Mehl = 450 g Mehl).
  Eigene Einträge unten eintippen und Eingabe drücken. Leertaste oder
  Klick aufs Kästchen hakt ab, „Einkauf aufräumen“ im Backbuch-Menü entfernt Abgehaktes,
  „Einkauf leeren“ löscht nach Rückfrage alles. Die Liste bleibt nach dem
  Neustart erhalten (`EINKAUF.DAT`).
- **Drucken:** Datei und Druckdatei schreiben schreibt `EINKAUF.TXT` (mit Datum und
  `[ ]`/`[x]`-Kästchen, CP850-Umlaute) nach `DOCUMENT\BACKBUCH`.
  Diese Datei im GeoManager doppelt anklicken (Notizblock) oder in
  GeoWrite öffnen und dort über Datei/Drucken ausdrucken; so druckt
  der eingestellte GeoWorks-Drucker mit Treiber. Einen direkten
  Druckknopf gibt es ehrlich gesagt nicht: Das SDK dokumentiert keine
  Spooler-/Drucker-API für GeoWorks 1.2.8, und ein Direktdruck auf
  `PRN`/`LPT1` wäre ohne Treiber, ohne Druckerauswahl und mit
  Blockier-Risiko keine zuverlässige Lösung (siehe
  `RECHERCHE-DRUCK-BASEBOX.md`).
- **Eigene Rezepte:** „Neu“ legt ein Rezept an: Kategorie mit den
  Pfeilen oder der Schaltfläche wählen, Titel, Portionen/Zeit, Form/
  Temperatur/Backzeit, Zutaten (eine je Zeile) und Anleitung (ein
  Schritt je Zeile) eintragen, Tab geht weiter, „Rezept speichern“ im Backbuch-Menü schreibt
  in `BACKBUCH.DAT`. Die Datei wächst mit jedem Rezept und bleibt nach
  dem Neustart erhalten. Eigene Rezepte stehen unter „Eigene“ und in
  ihrer Kategorie, sind mit „(eigen)“ markiert, lassen sich suchen,
  öffnen, ändern, löschen und ihre Zutaten in die Einkaufsliste
  übernehmen.
- **Menüs und Knöpfe:** Echtes PC/GEOS-Fenster mit Menüleiste und
  echter Knopfleiste unter der View (Zurück, Öffnen, Zutaten,
  Einkauf, Neu, Ändern, Löschen, Hilfe — GenTrigger im UI-Stil,
  keine selbst gezeichneten Rechtecke). Datei: Rezept öffnen,
  Neues eigenes Rezept, Eigenes Rezept ändern/löschen,
  Einkaufsliste, Druckdatei schreiben, Info über Backbuch,
  Verlassen (F3). Backbuch: modus-spezifische Aktionen
  (Übernehmen/Alle/Keine/Menge, Einkauf aufräumen/leeren,
  Rezept speichern, Kategorie, Nächstes Feld, Feld leeren,
  Abbrechen, Rückfrage Ja/Nein), weil sich Knopf-Beschriftungen
  in GeoWorks 1 nicht belegt je Modus wechseln lassen
  (Kochbuch-1.2-Muster). Hilfe: Hilfe zum Backbuch.
- **Info:** Infobox wie bei Johannes' anderen GeoWorks-1-Programmen
  (PDF-Betrachter-Muster): Titel, „Version 1.4.2 für GeoWorks
  Ensemble 1.*“, JME-Logo, Beschreibung, „2026 © by Möllerjaner /
  Johannes Möller, Syhra“, mit Esc oder OK-Knopf zu schließen.
- **Rollbalken:** Echte GenView-Bildlaufleisten rechts und unten in
  Liste, Rezept, Einkaufsliste und Zutatenwahl: Daumen ziehen,
  Seitenklick, Pfeile und Bild auf/ab blättern.
- **Hilfe:** Hilfe-Menü oder Hilfe-Knopf öffnet das echte
  System-Hilfefenster (GenTextDisplay mit eigener Bildlaufleiste,
  Seite hoch/runter, Schließen/Esc). F1 steht im Menü, löste in
  Basebox aber nichts aus; bitte auf dem eigenen System prüfen.

## Grenzen (werden gezählt und gemeldet, nichts geht still verloren)

- Höchstens **40 eigene Rezepte**, zusammen etwa **16 KB** Datensatzdaten;
  ein einzelnes Rezept höchstens etwa **3.500 Zeichen**.
- Einkaufsliste höchstens **128 Einträge**, je höchstens 62 Zeichen.
- Zutatenwahl zeigt höchstens die ersten 40 Zutaten eines Rezepts.
- Mengenbereiche wie „2–3 Äpfel“ werden beim Halbieren/Verdoppeln
  bewusst unverändert übernommen statt falsch gerechnet.
- Beschädigte Datendateien werden beim Start offen gemeldet und beim
  nächsten Speichern als `.SIK` gesichert statt still überschrieben.

## Quellcode und Bau

- `backbuch.nasm` — App (deutsche Kommentare zu den Programmschritten)
- `rezepte.json` — die 42 Rezepte; `tools/gen_rezepte.py` erzeugt
  daraus `rezepte.inc` (ein gemeinsamer LZ77-Strom, 53.373 Byte roh,
  20.439 Byte komprimiert, CRC16 `0xb054`)
- `tools/gen_strings.py` erzeugt `strings.inc`; `logo.inc` ist
  Johannes' JME-Logo (72×72, exakt aus dem PDF-Betrachter)
- `icon.txt` — Icon-Raster 64×40; der SDK-Builder erzeugt daraus alle
  sechs Farb-/Mono-Varianten
- `tools/postbuild.pl` baut nach dem SDK-Build den nativen
  Objektbaum (Menüs, Knopfleiste, Hilfefenster, Info-Dialog, GenView mit echten
  Rollbalken) in Ressource 3; `tools/help_de.txt` ist der Hilfetext,
  `tools/gen_helptext.py` erzeugt daraus die Text-Chunks
- Bau: `sh build.sh` (SDK `../pcgeos-1-sdk-v2`, danach Postbuild)
- Host-Tests: `python3 tests/test_backbuch.py` (815 Prüfungen)

## Stand

Version 1.4 ist in Basebox mit GeoWorks 1.2.8 deutsch geprüft
(siehe `TESTBERICHT.md`). Johannes bestätigte 1.3 auf seinem
System (Schriftgröße passt), meldete aber: „Allerdings beim
Start geht sie noch übereinander“ — „Muffins & Blechkuchen“
ragte über die senkrechte Trennlinie in die Rezeptspalte und
bei „Eigene (0)“ überlappten Klammern/Ziffer. Ursache: Die
Kategoriespalte war fest 30 % der Fensterbreite (min. 120,
max. 220) und die Berkeley-Breite wurde unterschätzt
(geschätzt 151 statt ca. 183 bei 12 Punkt), und „Eigene (n)“
wurde stückweise mit geschätzten Cursorvorschüben gezeichnet.
Neu in 1.4, ohne Funktionsänderung und ohne Schriftgrößen-
änderung (weiter Berkeley 10/11/12/14): Die Spaltenbreite
wird aus der kalibrierten echten Breite der längsten
Kategorie bei aktueller Schrift abgeleitet (Mindestbreite
171/186/201/233 je BODYFS 10/11/12/14, Text endet 16
Einheiten vor der Trennlinie; Auswahlbalken, weiße
Überlagerung, Trennlinie, Rezeptspalte und Mausgrenze
rechnen alle aus demselben Maß). „Eigene (n)“ wird als eine
Zeile zusammengesetzt und in einem Zug gezeichnet, für 0,
ein- und zweistellig (40) geprüft. Nur in einem extrem
schmalen Fenster (Ansichtsbreite unter ca. 261), in dem die
Spalte geometrisch nicht mehr passt, wird die längste
Beschriftung sauber vor der Trennlinie gekürzt statt zu
überlagern; Start-, Normal- und Maximalfenster passen
vollständig. Ergänzung vor dem Upload (ebenfalls 1.4): Alle
mehrteilig gezeichneten Texte wurden auditiert. Die
Zeichen-Primitive (`text_str`/`text_buf`/`text_char`) rücken
den Cursor jetzt um die kalibrierte echte Breite vor statt
um die Schätzung (betrifft u. a. Kästchen+Text in Einkauf/
Zutatenwahl, „Suche: “+Text+Cursor, „Neu: “+Cursor,
„Für: “+Titel, „< Kategorie >“, Feldtext+Cursor,
Titel+„(eigen)“, Kategorie+„(eigen)“); Status- und
Rückfragetexte waren schon einteilig zusammengesetzt. Die
Editor-Zeichenzähler „(n/max)“ werden wie „Eigene (n)“ als
eine Zeile in SCR_LINE zusammengesetzt und in einem Zug
gezeichnet, weil Ziffern und „/“ in Berkeley echt breiter
sind als selbst die kalibrierte Einzelzeichen-Schätzung.
Auch Breitenvergleiche (Titelzeile rechts, Rezepttitel,
Kürzungen in Zutatenwahl/Editor) und die Umbruch-
Kapazität rechnen kalibriert. Die Infobox ist unverändert,
nur Version 1.4.
1.3 liegt im öffentlichen GitHub-Repository
`geoworks-1-backbuch` (34 Dateien, Head `d53b6f7`); das
1.4-Update ist vorbereitet, der Upload erfolgt durch den
Haupt-Agenten. Johannes' Retest der 1.4 (Startansicht und Editor-Zähler
ohne Überlagerung, maximiert/klein, F1, Ausdruck,
Farben/UI-Stil)
steht aus.

## Vorschau

![Übersicht mit Menüleiste](vorschau/01-uebersicht.png)
![Datei-Menü](vorschau/08-dateimenue.png)
![Hilfe im Systemfenster](vorschau/09-hilfe.png)
![Rezept mit Rollbalken](vorschau/02-rezept.png)
![Maximiert](vorschau/06-groesseres-fenster.png)
![Info](vorschau/10-info.png)
![Maximiert 1.4.2](vorschau/11-maximiert-142.png)
![Großbild 18 Punkt, Probe](vorschau/12-grossbild-18pt-probe.png)

Neu in 1.4.1: Infobox nennt die KI-Hilfe: „Programmiert mit Hilfe von KI (Muse, ChatGPT und Claude)“ (10 pt, Box 420×270, sonst wie 1.4).

Neu in 1.4.2: Bildschirmfüllend/randfüllend wie Kochbuch 1.4.3.
Die Haupt-View hat die Expand-Bevorzugung 0x8000 (Uki-Muster,
Feld 0x2A=7) statt fester 640×460, feste große Dokumentgrenzen
10000×10000 statt Rückkopplung mit der sichtbaren Größe und die
Knopfleiste Expand-Breite. Maximiert füllen Ansicht und Inhalt
jetzt das Fenster, Knöpfe unten. Ab 920×540 Ansicht Berkeley
18 statt 14 Punkt (größte Bitmap-Stufe); Kategoriespalte,
Rezept-, Editor- und Zähler-Spalten wandern mit der Fensterbreite
ans rechte Ende. Start- und kleine Fenster wie 1.4.1, Infobox
unverändert, nur „Version 1.4.2“. Ehrliche Grenze: In Basebox
(800×600) bleibt die Ansicht unter 920×540, die 18-Punkt-Stufe
wurde dort mit einer Probevariante (Schwelle nur für den Test
gesenkt, nicht ausgeliefert) geprüft; Johannes' große Fläche
entscheidet die echte Großbild-Ansicht. Johannes bestätigte 1.4.2
auf seinem System („Alles bestens“), danach hochgeladen.
