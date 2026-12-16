# Backbuch 1.3 für GeoWorks 1

Ein deutsches Backbuch für GeoWorks 1.2.8: 42 eingebaute Rezepte,
Einkaufsliste mit Druckdatei und eigene Rezepte in einer mitwachsenden
Datendatei. Alle Texte in der Systemschrift Berkeley (Font-ID 0202h).

## Auslieferungsdatei

- `fertig/backbuch.geo` — **62.244 Byte**, Token `G1BB`, Langname „Backbuch“
- SHA256: `b7d63298366f97c127600933a30a9ae80a7632b71983777a7f21722cc3a504ff`

## Installation

1. `backbuch.geo` in den Ordner `GEOWORKS\WORLD` kopieren und eine
   vorhandene 1.0/1.1/1.2 damit ersetzen (unter DOS `BACKBUCH.GEO`).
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
  (PDF-Betrachter-Muster): Titel, „Version 1.3 für GeoWorks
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
- Host-Tests: `python3 tests/test_backbuch.py` (709 Prüfungen)

## Stand

Version 1.3 ist in Basebox mit GeoWorks 1.2.8 deutsch geprüft
(siehe `TESTBERICHT.md`). Neu in 1.3: Die Inhaltsschrift
(Kategorien, Rezeptliste und -text, Einkaufsliste, Editor,
Hilfe, Suche) ist eine Stufe kleiner als in 1.2
(Berkeley 10/11/12/14 statt 11/12/14/15 Punkt je Fensterbreite),
weil Johannes sie etwas zu groß fand; dadurch sind mehr Zeilen
sichtbar. Die Infobox ist unverändert (Johannes: „das
info-Menü ist super!“), nur die Versionsnummer ist angepasst.
Johannes hat 1.1 und 1.2 auf seinem System bestätigt. 1.2 liegt
im öffentlichen GitHub-Repository `geoworks-1-backbuch`
(34 Dateien, Head `fad81bc`); das 1.3-Update ist vorbereitet,
der Upload erfolgt durch den Haupt-Agenten. Sein Retest der
1.3 (Schriftgröße, u. a. F1, maximiert/klein, Umlaut-Tastatur,
echter Ausdruck, Farben/UI-Stil) steht aus.

## Vorschau

![Übersicht mit Menüleiste](vorschau/01-uebersicht.png)
![Datei-Menü](vorschau/08-dateimenue.png)
![Hilfe im Systemfenster](vorschau/09-hilfe.png)
![Rezept mit Rollbalken](vorschau/02-rezept.png)
![Maximiert](vorschau/06-groesseres-fenster.png)
![Info](vorschau/10-info.png)
