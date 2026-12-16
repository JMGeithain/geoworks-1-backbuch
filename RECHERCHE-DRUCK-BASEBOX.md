# Recherche: Drucken aus GeoWorks-1-App „Backbuch“ + Basebox-Testharness

Stand: 16. Dezember 2026. Nur Recherche, keine App gebaut, nichts hochgeladen.
Belege bevorzugt lokal (SDK, Schwester-Apps, Testinstallation); Web nur ergänzend.

## Kurzfazit

1. **Echter Druckknopf über Spooler: mit dem vorliegenden SDK nicht belegt machbar.**
   Das SDK dokumentiert **keine** Spooler-/Drucker-API, keine Ordinale, keine
   Strukturen, kein Beispiel. Ensemble 1.2.8 hat zwar Spooler + Druckertreiber
   (GeoWrite druckt darüber), aber der Aufrufweg aus einer eigenen 1.x-App ist
   im SDK ausdrücklich nur als zu untersuchende Kategorie benannt.
2. **Empfehlung: Druckdatei `EINKAUF.TXT` schreiben** (DOS INT 21h, wie GeoBibel
   liest) nach `GEOWORKS\DOCUMENT\` (ggf. Unterordner), **dort per GeoManager
   öffnen** – in der Testinstallation ist `*.TXT` auf den Notizblock
   (`NPAD`/NOTEPAD) gemappt, **nicht** auf GeoWrite – und von dort drucken,
   **sofern** Notepad in 1.2.8 einen Druckbefehl hat (in Basebox zu verifizieren,
   siehe §1.5). Alternativ in GeoWrite importieren/öffnen und dort drucken.
   Der Knopf in Backbuch heißt dann ehrlich z. B. „Einkaufsliste als
   EINKAUF.TXT speichern“, nicht „Drucken“.
3. **Direkt auf PRN/LPT1 per DOS schreiben: technisch plausibel, aber riskant**
   und nicht empfohlen als Hauptweg (Blockieren bei fehlendem/offline Drucker,
   Umgehung von Spooler/Treiber/Auswahl, Umlaut-Kodierung, kein Feedback).
   Nur als ausdrücklich gewünschte Zusatzoption nach Test auf Johannes' Hardware.
4. **Basebox-Harness ist vollständig wiederverwendbar vorhanden:**
   `~/workspace/net-test/` (GeoWorks-1.2.8-Installation als gemounteter Ordner,
   `start-basebox.sh`, `basebox.conf`, `ui.sh`) plus neuerer Python/XTest-Helfer
   in den FreeGEOS-testdrive-Ordnern. Dateien kommen per Host-`cp` in den
   Mount-Ordner hinein und genauso wieder heraus – kein Image nötig.

---

## 1) Drucken aus einer GeoWorks-1-App

### 1.1 Was das SDK hergibt – keine Druck-API

- `~/workspace/pcgeos-1-sdk-v2/include/ensemble12/` enthält nur
  `abi.inc`, `abi.def`, `abi.h`, `API-DE.md`, `API-EN.md`, `README.md`
  (kein `ensemble12.inc` im SDK; die Schwester-Apps inkludieren eine vom
  SDK-Build bereitgestellte `ensemble12.inc`, z. B.
  `~/workspace/geoworks-geobibel/geobibel.nasm:50` `%include "ensemble12.inc"`).
- `API-EN.md` dokumentiert **32 Kernel-Aufrufe** (Kernel 622.3 / UI 693.0):
  Speicher, Objekt-Nachrichten, Grafik (`GrDrawText` 330, `GrSetFont` 366 …),
  und Dateien: `FileSetCurrentPath` 51, `FileOpen` 52, `FileCreate` 53,
  `FileClose` 54, `FileRead` 58, `FileWrite` 59, `FilePos` 60
  (`API-EN.md:219-271`, Konstanten in `abi.inc:37-43`).
  **Kein** `Spool*`, `Print*`, `GrCreateState`-für-Drucker o. ä.
  Grep über `docs/`, `include/`, `examples/` nach
  `print|spool|prn|lpt|druck` liefert nur zwei substanzielle Treffer:
  - `docs/en/api-reference.md:43`: Kategorie „Printing/drivers – Device
    support, imaging, job lifecycle and driver CPU requirements“ mit Verweis
    nur auf „Target inventory and Testing“ – also **offene Kategorie, keine API**.
  - `docs/en/native-applications.md:69`: Das Hello-Beispiel hat ausdrücklich
    „no … printing path. Add those as explicit features with their own target
    contracts and tests.“
- `docs/en/api-reference.md:5-11,32-33` warnt: belegter Ausschnitt, keine
  erfundene vollständige Deklarationsliste; unbekannte Ordinale bleiben
  unbekannt; Werte aus anderen Releases (2.0/FreeGEOS) nicht als 1.x-geprüft
  übernehmen. Die FreeGEOS-Doku (2.0-Basis,
  https://bluewaysw.github.io/pcgeos/Concepts/carch.html §3.6.7) beschreibt
  zwar allgemein: Spooler verwaltet Druck für alle Apps, eigene Threads,
  Warteschlange je Drucker, Standard-Druckdialog, Ausgabe in Spool-Datei
  statt Bildschirm – das ist **Konzeptwissen aus 2.0, kein 1.2.8-Aufrufvertrag**
  (keine Ordinale/Strukturen für 1.x ableitbar, ohne Binäranalyse von
  `SPOOL.GEO`/`WRITE.GEO` + eigenem Testprogramm).
- **Schwester-Apps:** Grep in `geoworks-geobibel`, `geoworks-clock`,
  `geoworks-geowecker`, `geoworks-1-net-game` nach Druck/Spool/PRN/LPT:
  **kein Druckcode** (nur „Druck“ = Tastendruck, `icon.txt`). Keine Vorlage.

### 1.2 Druckweg in Ensemble 1.2.8 grundsätzlich (Testinstallation)

Belege aus `~/workspace/net-test/dosdrive/GEOWORKS/` (deutsche 1.2.8-Kopie,
`VERSION.TXT`: „GeoWorks Ensemble (TM) … Version 1.2“):

- `SYSTEM/SPOOL.GEO` (43.480 Byte) + leerer Ordner `SYSTEM/SPOOL/` –
  der Spooler als Systemgeode; `SYSTEM/GER_SPOO.000` (deutsche Ressourcen).
- Druckertreiber in `SYSTEM/`: u. a. `EPSON9.GEO`, `EPSON24.GEO`,
  `DESKJET.GEO`, `LASERJET.GEO`, `LASERPLS.GEO`, `CANON48.GEO`, `NEC24.GEO`,
  `OKI9.GEO`, `STAR9.GEO`, `PSCRIPT.GEO`, dazu Port-Treiber `PARALLEL.GEO`,
  `SERIAL.GEO`.
- `GEOS.INI:116ff` `[printer]`: konfigurierte Drucker, z. B.
  „HP LaserJet II Kompatible … an LPT1“, „HP PostScript Cartridge … an LPT2“,
  `numberOfPrinters = 2`, je Drucker eigene Sektion mit `port = LPT1/LPT2`.
  (Das ist der Zustand dieser Testkopie, nicht zwingend Johannes' System.)
- GeoWrite = `WORLD/WRITE.GEO`, Notizblock = `WORLD/NOTEPAD.GEO`.
  Dass GeoWrite über Spooler/Treiber druckt, ist der normale Ensemble-Weg
  (WYSIWYG, skalierbare Fonts; 1.2 warb mit >300 weiteren Druckern inkl.
  PostScript – zeitgenössische Meldung:
  http://cd.textfiles.com/californiacollect/his019/geowrk12.txt).
  **Wie** WRITE.GEO den Spooler aufruft (Ordinale, Job-Struktur, GState auf
  Spool-Datei), ist lokal nicht dokumentiert und wurde hier nicht per
  Disassembly untersucht – das wäre ein eigenes Reverse-Engineering-Projekt
  mit hohem Fehlerrisiko (falsche Struktur = Absturz/Hänger, vgl. bisherige
  Erfahrungen mit nicht belegten Aufrufen).
- DOS-Ebene daneben: `PRINTFIL.BAT` („Druckt Dateien … `type %1 > %2 prn`“)
  und `PRINFO.BAT` (`… > %1 prn`) zeigen, dass **außerhalb** von GEOS schlicht
  auf `PRN` geschrieben wurde. Das ist kein GEOS-Druckweg, sondern DOS-Textdruck
  ohne Treiber/Formatierung.

### 1.3 PRN/LPT1 per DOS INT 21h aus der GEOS-App – plausibel, aber riskant

**Plausibel, weil DOS-INT-21h aus GEOS-Apps hier bereits bewiesen ist:**

- GeoBibel liest `BIBEL.DAT` komplett per DOS: Öffnen `AH=3Dh`
  (`geobibel.nasm:436`), Lesen `AH=3Fh` (`:595`), Schließen `AH=3Eh` (`:451`),
  Begründung `geobibel.nasm:26-31,370-375`: GEOS-`FileOpen` erzeugte auf
  Johannes' System einen Systemdialog, `FileRead/FilePos` stürzten bei großer
  Dateiposition mit Division durch 0 im Kernel ab; „DOS-Lesen ist dagegen
  bewiesen.“ Uhr/GeoWecker nutzen `INT 21h AH=2Ah/2Ch` für Datum/Zeit
  (`geoworks-clock/clock.nasm:402,408`).
- Schreiben wäre symmetrisch: `AH=3Ch` (create/truncate) bzw. `AH=5Bh`,
  `AH=40h` (write, BX=Handle, CX=Bytes, DS:DX=Puffer), `AH=3Eh` (close) –
  für eine **Datei** der naheliegende, testbare Weg (siehe §1.4).
  Für `PRN`/`LPT1` als Dateiname gilt DOS-seitig dasselbe Handle-Modell.

**Riskant, weil:**

1. **Blockieren/Hängen:** Ist kein Drucker angeschlossen, offline, Papier leer
   oder LPT1 in Basebox/auf moderner Hardware gar nicht vorhanden, kann der
   DOS-Schreibaufruf lange blockieren oder einen DOS-„Abort, Retry, Fail?“-
   Fehlerpfad auslösen – mitten in der GEOS-Eventschleife, ohne Abbrechen-Knopf,
   ggf. mit eingefrorenem System. In Basebox gibt es standardmäßig **keinen**
   echten LPT-Drucker (in `basebox.conf` ist keiner konfiguriert), d. h. dieser
   Weg ist hier praktisch **nicht testbar**; erster echter Test wäre auf
   Johannes' System – genau das Muster, das vermieden werden soll.
2. **Spooler/Treiber umgangen:** Keine Druckerauswahl aus `GEOS.INI`
   (LPT1 vs. LPT2, PostScript vs. Epson), keine Warteschlange, keine
   Seitenformatierung, kein WYSIWYG/Berkeley. Rohtext an einen
   PostScript-/GDI-ähnlichen Drucker ergibt nichts Lesbares; an einen
   ESC/P-/PCL-Drucker nur dessen eingebauten Zeichensatz.
3. **Umlaut-Kodierung:** GEOS-Text ist MacRoman-artig
   (ä=8Ah ö=9Ah ü=9Fh Ä=80h Ö=85h Ü=86h ß=A7h, `geobibel.nasm:8-9`).
   DOS-Textdateien/Drucker erwarten CP437/CP850
   (ä=84h ö=94h ü=81h Ä=8Eh Ö=99h Ü=9Ah ß=E1h – so liegen z. B.
   `GEOWORKS/TEXT1.TXT`, `LICENSE.TXT`, `DOCUMENT/LIEDER/LIED.TXT` vor).
   Ohne Umkodierungstabelle kommen falsche Zeichen; mit Tabelle hängt das
   Ergebnis immer noch von der Codepage-Einstellung des Druckers ab.
4. **Kein Feedback:** Erfolg/Fehler nur über Carry/AX; ob Papier herauskam,
   weiß die App nicht. Formfeed (`0Ch`) und Zeilenenden (`CRLF`) müsste die
   App selbst setzen; zu lange Zeilen schneidet/umbricht der Drucker.
5. **Nicht belegt:** Kein Schwester-App-Beispiel schreibt per DOS (nur Lesen
   + Uhrzeit). Schreibpfad (auch in Datei) ist daher neu zu testen –
   bei Datei in Basebox gefahrlos möglich, bei PRN nicht (Punkt 1).

Fazit PRN: Als **einziger** Druckweg ungeeignet. Höchstens später als
optionale, klar beschriftete Zusatzfunktion („Rohtext an LPT1 senden“)
nach Johannes' ausdrücklichem Wunsch + Test an seinem Drucker.

### 1.4 Druckdatei `EINKAUF.TXT` – der empfohlene Weg

- **Schreiben:** Per DOS INT 21h (`AH=3Ch/40h/3Eh`) – oder, falls man den
  GEOS-Weg erneut prüfen will, `FileCreate` 53 / `FileWrite` 59
  (`API-EN.md:235-265`), aber GeoBibels Erfahrung spricht für DOS
  (kein Systemdialog, kein Kernel-Absturzpfad; kleine Datei, kein Seek nötig).
  Fehler (Carry, kurze Schreibmenge CX< Soll) in der App anzeigen.
- **Ablageort:** `C:\GEOWORKS\DOCUMENT\EINKAUF.TXT` – DOCUMENT ist der
  Dokumentenordner (dort liegen in der Testkopie u. a. `NOTIZ.TXT`,
  `BILDSCHI.TXT`; GeoBibel nutzt analog `DOCUMENT\BIBEL\BIBEL.DAT`,
  App selbst in `WORLD`). Absoluter Pfad zuerst, wie GeoBibel
  (`geobibel.nasm:370-375`); Laufwerk nicht hart auf C: annehmen, wenn
  vermeidbar – GeoBibel-`path_table` als Vorlage ansehen. Optional
  Unterordner `DOCUMENT\BACKBUCH\`, dann muss die App ihn ggf. anlegen
  (`AH=39h` mkdir, Fehler „existiert schon“ tolerieren) – einfacher und
  für den Nutzer auffindbarer ist direkt `DOCUMENT\EINKAUF.TXT`.
  8.3-Name `EINKAUF.TXT` ist DOS-sicher.
- **Inhalt/Kodierung:** Reiner Text, `CRLF`-Zeilenenden (wie `TEXT1.TXT`),
  Zeilen ≤ ~72 Zeichen selbst umbrechen, Umlaute nach **CP850** umkodieren
  (Tabelle oben), keine GEOS-MacRoman-Bytes und keine Steuerzeichen außer
  Tab sparsam. Damit ist die Datei in Notepad, GeoWrite-Import, DOS-`TYPE`
  und auf dem Host gleichermaßen lesbar. (Falls der Basebox-Test in §1.5
  zeigt, dass Notepad CP850-Umlaute falsch zeigt, Kodierung anpassen –
  das ist vor Auslieferung zu prüfen, nicht zu raten.)
- **Öffnen/Drucken durch den Nutzer:** GeoManager → DOCUMENT →
  Doppelklick auf `EINKAUF.TXT`. Zuordnung in der Testkopie,
  `GEOS.INI:74-85` `[fileManager] filenameTokens`:
  `*.TXT = "FILE",0,"NPAD",0` (ebenso `*.DOC`, `*.HLP`) – **TXT öffnet den
  Notizblock (NOTEPAD), nicht GeoWrite.** `dosAssociations`
  (`GEOS.INI:92`, `*.TXT = C:\SW60\WRITER.EXE`) betrifft nur den DOS-Raum.
  Ob Johannes' Installation dieselbe Zuordnung hat, ist nicht garantiert;
  die Anleitung sollte daher beide Wege nennen: Doppelklick (Notizblock)
  **oder** GeoWrite öffnen und Datei importieren/öffnen, dann dort
  Datei → Drucken (Spooler/Treiber/Auswahl wie gewohnt).

### 1.5 Offene Punkte, die vor dem Bau in Basebox zu verifizieren sind

1. Hat NOTEPAD in 1.2.8 einen Druckbefehl (Menü Datei → Drucken) und druckt
   er über den Spooler? (In Basebox ohne Drucker: Dialog erscheint?
   Spool-Datei in `SYSTEM/SPOOL/`? Fehlermeldung?)
2. Zeigt Notepad eine CP850-`EINKAUF.TXT` mit Umlauten korrekt an?
   Testdatei mit ä ö ü Ä Ö Ü ß in `dosdrive/GEOWORKS/DOCUMENT/` legen,
   per GeoManager doppelklicken, Screenshot.
3. Kann GeoWrite 1.2.8 eine `.TXT` öffnen/importieren (Datei → Öffnen/
   Import, `SYSTEM/IMPORT.GEO` existiert) und mit welcher Kodierung?
4. Schreibtest der App selbst: `EINKAUF.TXT` erzeugen, GEOS beenden,
   Datei auf dem Host lesen/prüfen (§2.5) – inkl. Überschreiben einer
   vorhandenen Datei und Fehlerfall (z. B. DOCUMENT schreibgeschützt
   ist in Basebox schwer zu simulieren; mindestens Carry-Pfad im Code).

### 1.6 Empfehlung (ehrlich)

- **Kein „Drucken“-Knopf, der Spooler-Druck verspricht** – dafür fehlt jede
  belegte 1.x-API; ein geratener Spooler-Aufruf riskiert Absturz/Hänger auf
  Johannes' System.
- **Knopf „Einkaufsliste speichern (EINKAUF.TXT)“** + kurze Anleitung im
  Info-Dialog/README: „Die Liste liegt danach in GEOWORKS\DOCUMENT\
  EINKAUF.TXT. Im GeoManager doppelklicken (Notizblock) oder in GeoWrite
  öffnen und dort drucken.“ Das nutzt den echten Spooler/Treiber von
  GeoWrite/Notepad, ist in Basebox vollständig testbar und funktioniert
  auch ohne angeschlossenen Drucker (Datei bleibt erhalten).
- PRN-Direktdruck nur auf ausdrücklichen Wunsch als Zusatz, mit Warnhinweis
  und Hardware-Test durch Johannes.

---

## 2) Basebox-Testharness

### 2.1 Wo liegt was

| Zweck | Pfad |
|---|---|
| Basebox-Binary (Linux) | `~/workspace/basebox/ENSEMBLE/BASEBOX/BLD301/binl64/basebox` (Release-ZIP daneben: `~/workspace/basebox/pcgeos-basebox.zip`, 32.966.683 Byte) |
| GeoWorks-1.2.8-Testinstallation | `~/workspace/net-test/dosdrive/GEOWORKS/` (wird als `C:` gemountet, also `C:\GEOWORKS\…`) |
| Apps | `~/workspace/net-test/dosdrive/GEOWORKS/WORLD/` (u. a. `WRITE.GEO`, `NOTEPAD.GEO`, `NET.GEO`, `NETGAME.GEO`, `PDFVIEW.GEO`, `UHR.GEO`) |
| Dokumente/Daten | `~/workspace/net-test/dosdrive/GEOWORKS/DOCUMENT/` (u. a. `NOTIZ.TXT`, `BIBEL`-Daten lt. GeoBibel-Bericht) |
| System/Treiber/Spooler | `~/workspace/net-test/dosdrive/GEOWORKS/SYSTEM/` (`SPOOL.GEO`, Druckertreiber, `UI.GEO`, `MOTIF.GEO`) |
| Startskript + Konfig + UI-Helfer | `~/workspace/net-test/start-basebox.sh`, `basebox.conf`, `ui.sh` (älter: `start.sh`/`dosbox.conf` für DOSBox) |
| Screenshots Net-Test | `~/workspace/net-test/shots/*.png` (127+ Bilder, `01-boot.png` … `127-final-max.png`) |
| Neuerer UI-Helfer (Python/XTest) | `~/workspace/freegeos-ti84/testdrive/ui.py`, gleiches Muster in `freegeos-geodrum/testdrive/ui.py`, `freegeos-geoweihnacht/testdrive/` usw. |
| FreeGEOS-Testinstallationen | `~/workspace/freegeos-*/testdrive/ENSEMBLE/` mit eigener `basebox.conf` (Mount = testdrive-Ordner, `cd ENSEMBLE`, `GO.BAT`) – **nicht** mit der 1.2.8-Installation verwechseln |

Hinweise: `~/memory/topics/net.md:8` (Net 1.4 in Basebox, GeoWorks 1.2.8,
deutsch+englisch geprüft), `geoworks-geobibel/TESTBERICHT.md:50-54`
(DOSBox, SVGA, 60.000 Cycles, Xvfb, `G1BIBEL.GEO` in `WORLD`,
`BIBEL.DAT` in `DOCUMENT\BIBEL`, Screenshot je Schritt),
`pcgeos-1-sdk-v2/docs/de/ui-and-graphics.md:122-126` (Basebox =
`bluewaysw/pcgeos-basebox`, DOSBox-Staging-Variante, gleiche Konfig wie
DOSBox, Binary-Pfad wie oben). In `geoworks-geobibel/tools/` gibt es
**keine** Basebox-Skripte (nur Daten-/Icon-/Vorschau-Werkzeuge).

### 2.2 Start (Headless/Xvfb)

Xvfb läuft bereits: `Xvfb :99 -screen 0 1024x768x24` (Prozess vorhanden,
`/tmp/.X11-unix/X99`). Falls nicht:

```sh
Xvfb :99 -screen 0 1024x768x24 >~/workspace/net-test/xvfb.log 2>&1 &
```

`~/workspace/net-test/start-basebox.sh` (vollständig, wiederverwendbar):

```sh
#!/bin/sh
pkill -x dosbox 2>/dev/null; pkill -x basebox 2>/dev/null; sleep 1
cd ~/workspace/net-test
DISPLAY=:99 nohup ~/workspace/basebox/ENSEMBLE/BASEBOX/BLD301/binl64/basebox -conf basebox.conf >basebox.log 2>&1 &
sleep 18
DISPLAY=:99 xdotool search --name "DOSBox|basebox|BaseBox" windowmove 0 0 windowfocus 2>/dev/null
sleep 1
DISPLAY=:99 xdotool key Return
sleep 8
~/workspace/net-test/ui.sh shot $1
```

Aufruf z. B. `~/workspace/net-test/start-basebox.sh 01-desktop`
(Screenshot nach `shots/01-desktop.png`). Das `Return` nach 18 s bestätigt
offenbar einen Start-/Hinweisdialog; danach 8 s bis zum Desktop.

`~/workspace/net-test/basebox.conf` (Kern):

```ini
[sdl]
fullscreen = false
windowresolution = 800x600
output = texture
autolock = true
[dosbox]
machine = svga_s3
memsize = 16
[cpu]
core = dynamic
cycles = max
[dos]
xms = true
ems = true
umb = true
[autoexec]
mount c /home/hatch/workspace/net-test/dosdrive
c:
cd GEOWORKS
GEOS
```

`GEOS` = `GEOWORKS/GEOS.BAT` → `KERNEL %1 %2 %3 %4`.
**Achtung aktuell:** `xdotool` und ImageMagick-`import` sind in dieser
Umgebung **nicht (mehr) installiert** (`which xdotool import` leer) –
`start-basebox.sh`/`ui.sh` würden an diesen Stellen fehlschlagen.
Der Python-Helfer (§2.4) braucht sie nicht. Vor Wiederverwendung prüfen:
`which xdotool import Xvfb` bzw. gleich den Python-Weg nehmen.
Fensterposition/-größe: net-test verschiebt das Fenster nach (0,0),
800×600; die FreeGEOS-`ui.py` rechnen mit Fenster bei (112,84) auf
1024×768 – **Koordinaten nur zusammen mit dem jeweiligen Helfer verwenden**,
nicht mischen. Rot/Blau sind in Basebox-Aufnahmen vertauscht (bekannt aus
GeoDrum/Ti84-Berichten) – Farben nicht nach Screenshot beurteilen.

### 2.3 Dateien hineinbringen

Kein Disk-Image: `mount c …/net-test/dosdrive` macht den Host-Ordner
direkt zu `C:`. Also einfach kopieren (GEOS vorher sauber beenden bzw.
Basebox stoppen, damit keine offene Datei/kein Cache dazwischenkommt;
SDK-Anleitung `docs/en/native-applications.md` „Exit GEOS cleanly to DOS
before copying files into the test installation“):

```sh
cp ~/workspace/geoworks-1-backbuch/backbuch.geo \
   ~/workspace/net-test/dosdrive/GEOWORKS/WORLD/BACKBUCH.GEO
# Daten/Dokumente analog:
#   …/dosdrive/GEOWORKS/DOCUMENT/…   (= C:\GEOWORKS\DOCUMENT\…)
```

Dateinamen 8.3/Großschreibung beachten. Danach Basebox neu starten
(§2.2), App per GeoManager-Icon in WORLD doppelklicken.

### 2.4 Screenshot, Tastatur, Maus

**Alt (net-test, braucht xdotool + import):** `~/workspace/net-test/ui.sh`

```sh
~/workspace/net-test/ui.sh shot 10-start      # import -window root shots/10-start.png
~/workspace/net-test/ui.sh click X Y          # Maus relativ ab Ecke (0,0), autolock 1:1
~/workspace/net-test/ui.sh dbl X Y
~/workspace/net-test/ui.sh drag X1 Y1 X2 Y2
~/workspace/net-test/ui.sh move X Y
~/workspace/net-test/ui.sh key Return         # xdotool key …
```

**Neu (empfohlen, Python + XTest, keine xdotool/import nötig):**
`~/workspace/freegeos-ti84/testdrive/ui.py` (Abhängigkeiten: `python-xlib`
+ Pillow unter `/tmp/pylibs`, Display `:99`, Bildschirm 1024×768,
Basebox-Fenster 800×600 bei (112,84), DOS-Maus X 1:1, Y ca. 0,5 →
im Skript umgerechnet: erst Ecke (0,0) anfahren, dann relativ).

```sh
python3 ~/workspace/freegeos-ti84/testdrive/ui.py shot /tmp/shot.png
python3 ~/workspace/freegeos-ti84/testdrive/ui.py click X Y
python3 ~/workspace/freegeos-ti84/testdrive/ui.py dbl X Y
python3 ~/workspace/freegeos-ti84/testdrive/ui.py move X Y
python3 ~/workspace/freegeos-ti84/testdrive/ui.py key Return
python3 ~/workspace/freegeos-ti84/testdrive/ui.py key Escape
python3 ~/workspace/freegeos-ti84/testdrive/ui.py key Alt_L+f   # Kombinationen mit +
```

Tasten: `Return, space, Escape, Tab, Up/Down/Left/Right, F1–F6, F11,
BackSpace, Prior/Next, Alt_L, Control_L`, Einzelzeichen direkt.
Für Backbuch ggf. eigene Kopie des Helfers in den Testordner legen und
Fensterposition einmal per Screenshot verifizieren, statt Koordinaten zu raten.
Ablaufmuster aus den bisherigen Tests: starten → Screenshot Desktop →
Icon doppelklicken → Screenshot App (klein) → maximieren → Screenshot →
Bedienung per click/key → Screenshot je Schritt → schließen/Wiederöffnen.

### 2.5 Dateien wieder auslesen (z. B. `EINKAUF.TXT`, `.DAT`)

Weil `C:` ein Host-Ordner ist, liegt alles Geschriebene sofort auf dem Host
– **kein Image-Export nötig**. Sicherer Ablauf: in der App speichern,
GEOS sauber beenden (oder Basebox stoppen: `pkill -x basebox`), dann:

```sh
ls -l ~/workspace/net-test/dosdrive/GEOWORKS/DOCUMENT/EINKAUF.TXT
cat   ~/workspace/net-test/dosdrive/GEOWORKS/DOCUMENT/EINKAUF.TXT
python3 -c "d=open('/home/hatch/workspace/net-test/dosdrive/GEOWORKS/DOCUMENT/EINKAUF.TXT','rb').read(); print(len(d), d[:200])"
sha256sum ~/workspace/net-test/dosdrive/GEOWORKS/WORLD/BACKBUCH.GEO  # Hash gegen Build prüfen
```

So lassen sich Inhalt, CRLF, CP850-Umlaute und Überschreibverhalten direkt
asserten (Host-Test), zusätzlich zum Screenshot der App. Umgekehrt kann
eine vorbereitete `EINKAUF.TXT` vor dem Start in `DOCUMENT/` gelegt werden,
um Notepad-/GeoWrite-Öffnen zu testen (§1.5), ohne dass Backbuch schon läuft.

### 2.6 Nicht auffindbar / ehrliche Lücken

- Kein fertiges „Backbuch-Testskript“ und kein allgemeines
  GeoWorks-1-Testframework; net-test + ui.py sind die wiederverwendbaren Teile.
- Kein konfigurierter Drucker in Basebox (`basebox.conf` ohne
  `[printer]`/LPT-Umleitung) – echter Ausdruck ist hier nicht testbar,
  nur Dialog/Spool-Datei/Fehlerverhalten.
- `xdotool`/`import` aktuell nicht installiert (s. §2.2); Xvfb :99 läuft.
- Ob NOTEPAD 1.2.8 drucken kann und wie GeoWrite TXT importiert, ist aus
  den Dateien allein nicht belegbar – Basebox-Test nötig (§1.5).
- Englische 1.2.8-Installation: Net wurde deutsch+englisch geprüft
  (`memory/topics/net.md:8`), ein zweiter Installationsordner wurde hier
  nicht gefunden – ggf. wurde `GEOS.INI`/Sprache umgeschaltet oder die
  Kopie ersetzt.

## Quellen (Auswahl)

Lokal:
- `~/workspace/pcgeos-1-sdk-v2/include/ensemble12/API-EN.md:219-271`,
  `abi.inc:37-43`; `docs/en/api-reference.md:43,69` (native-applications),
  `docs/de/ui-and-graphics.md:122-126`
- `~/workspace/geoworks-geobibel/geobibel.nasm:8-9,26-31,50,370-375,436,451,595`;
  `TESTBERICHT.md:50-54`; `README.md:17-21`
- `~/workspace/geoworks-clock/clock.nasm:402,408`
- `~/workspace/net-test/{start-basebox.sh,basebox.conf,ui.sh}`,
  `dosdrive/GEOWORKS/{GEOS.INI:74-92,116ff,PRINTFIL.BAT,PRINFO.BAT,VERSION.TXT}`,
  `dosdrive/GEOWORKS/SYSTEM/SPOOL.GEO` + Druckertreiber, `WORLD/{WRITE,NOTEPAD}.GEO`
- `~/workspace/freegeos-ti84/testdrive/{ui.py,basebox.conf}`,
  `~/workspace/freegeos-geodrum/testdrive/ui.py`
- `~/memory/topics/net.md:8`

Web (nur Kontext, 2.0/Presse, kein 1.x-API-Beleg):
- https://bluewaysw.github.io/pcgeos/Concepts/carch.html (§3.6.7 Print Spooler)
- http://cd.textfiles.com/californiacollect/his019/geowrk12.txt (Ensemble 1.2, Drucker/PostScript)
