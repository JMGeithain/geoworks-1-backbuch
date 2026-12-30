# Testanleitung Backbuch 1.4.2

Bitte auf deinem System mit GeoWorks 1.2.8 deutsch prüfen.
Datei: `backbuch.geo` (62.680 Byte, Token `G1BB`) nach `GEOWORKS\WORLD`
kopieren, im GeoManager per Icon (Buch mit Torte) starten.

## Grundlegendes

1. Startet die App, ist das Icon im GeoManager klar erkennbar?
2. Übersicht: Kategorien links, Rezeptliste rechts, Suche unten,
   Berkeley-Schrift, Umlaute korrekt?
3. Kategorie „Pfefferkuchen“ anklicken, ein Rezept öffnen.
   Zutaten und nummerierte Anleitung vollständig lesbar?
4. Blättern: Pfeile hoch/runter, Leertaste, Bild ab, Klick in obere/
   untere Texthälfte, Pfeile links/rechts für voriges/nächstes Rezept,
   Esc zurück. Bitte auch **Bild auf** prüfen: In Basebox blieb diese
   Taste wirkungslos (das GenView verbraucht sie), Pfeil hoch und
   Maus gehen dort.
5. Suche: „Kaese“ tippen (muss Käsekuchen und Käse-Sahne-Torte finden),
   danach mit ä/ö/ü/ß direkt tippen, Esc leert die Suche.
   Keine doppelten Zeichen beim Tippen?
6. **Stopp-Punkt zuerst:** Fenster maximieren. Füllt die Ansicht
   Breite und Höhe randfüllend (kein leerer Rand, Knöpfe unten),
   wird die Schrift ab großer Fläche größer (Berkeley 18 Punkt),
   Kategorie-/Rezept-/Editor-Spalten am rechten Ende, nichts
   abgeschnitten oder überlagert? Kategorie und Rezept maximiert
   öffnen, „Neu“ (Editor) maximiert ansehen. Danach wiederherstellen
   und klein ziehen: alles lesbar und bedienbar? Bei einem Fehler
   hier stoppen und Screenshot schicken, Rest erst danach.

## Einkaufsliste und Drucken

7. Rezept öffnen, Knopf „Zutaten“, eine Zutat abwählen, Menge
   über Backbuch-Menü „Menge wechseln“ auf doppelt,
   „Übernehmen (Zutatenwahl)“ im Backbuch-Menü. Mengen verdoppelt, abgewählte Zutat fehlt?
8. Eigenen Eintrag eintippen (gern mit Umlauten), Eingabe.
   Gleichen Eintrag mit Menge noch einmal: Wird zusammengezählt?
9. Eintrag abhaken (Leertaste/Klick), „Einkauf aufräumen“ im
   Backbuch-Menü, einen Eintrag
   löschen. App schließen und neu starten: Liste noch da?
10. Datei und Druckdatei schreiben: Liegt `EINKAUF.TXT` in
    `GEOWORKS\DOCUMENT\BACKBUCH`? Im GeoManager doppelt anklicken
    (Notizblock) und/oder in GeoWrite öffnen und wirklich ausdrucken.
    Umlaute, Datum und `[ ]`/`[x]` auf dem Ausdruck korrekt?
    Das ist der Punkt, den nur dein Drucker beweisen kann.

## Eigene Rezepte (mitwachsende Datei)

11. „Neu“: eigenes Rezept mit Umlauten anlegen (Kategorie, Titel,
    Portionen/Zeit, Form/Temperatur/Backzeit, Zutaten zeilenweise,
    Anleitung schrittweise), speichern.
12. Zweites eigenes Rezept anlegen. Danach im GeoManager prüfen:
    `DOCUMENT\BACKBUCH\BACKBUCH.DAT` ist gewachsen?
13. App schließen, neu starten: Beide Rezepte unter „Eigene“ und in
    ihrer Kategorie wieder da, mit „(eigen)“ markiert, per Suche
    findbar, Zutaten in die Einkaufsliste übernehmbar?
14. Ein eigenes Rezept ändern und speichern, eines löschen
    (Rückfrage mit Ja/Nein). Eingebaute Rezepte lassen sich nicht
    ändern/löschen (Fehlermeldung statt Absturz)?

## Fehlerfälle

15. Optional: `BACKBUCH.DAT` umbenennen/sichern und eine kaputte
    Datei gleichen Namens hinlegen. App muss starten, den Schaden
    offen melden und beim nächsten Speichern die kaputte Datei als
    `BACKBUCH.SIK` sichern statt sie still zu überschreiben.

## Rückmeldung

Bitte kurz melden, was geht und was nicht (gern mit Screenshot).
Erst nach deiner Bestätigung lade ich etwas auf GitHub hoch.

Neu in 1.4 bitte besonders prüfen: Geht beim Start nichts
mehr übereinander? „Muffins & Blechkuchen“ muss vollständig
links der senkrechten Trennlinie stehen (auch maximiert und
im kleinen Fenster) und bei „Eigene (n)“ dürfen Klammern und
Ziffer nicht überlappen. Ebenso im Editor „Neu“: Alle
Zeichenzähler „(0/63)“, „(0/95)“, „(0/127)“, „(0/1215)“
und maximiert „(0/2079)“ müssen sauber lesbar sein, auch
nach dem Eintippen (z. B. „(10/63)“), und bei Suche,
Einkaufsliste und Zutatenwahl darf nichts übereinander
stehen. Schriftgröße ist wie in 1.3
unverändert. Infobox ist unverändert, nur Version 1.4.
Seit 1.2: Datei-Menü enthält „Info über Backbuch“ vor
Verlassen; Infobox zeigt Logo, Version 1.4 und Copyright und
schließt mit Esc und mit OK. Die Knopfleiste unten besteht
aus echten Knöpfen im UI-Stil (Zurück, Öffnen, Zutaten,
Einkauf, Neu, Ändern, Löschen, Hilfe); modus-spezifische
Aktionen stehen im Backbuch-Menü (Übernehmen/Alle/Keine/Menge,
Einkauf aufräumen/leeren, Rezept speichern, Kategorie,
Nächstes Feld, Feld leeren, Abbrechen, Rückfrage Ja/Nein).
Hilfe-Menü enthält nur noch die Hilfe.
BACKBUCH.GEO nach GEOWORKS\WORLD ersetzen, vorhandene Daten in
DOCUMENT\BACKBUCH bleiben. F1 steht im Hilfe-Menue, loeste in
Basebox nichts aus - bitte auf dem eigenen System pruefen.
