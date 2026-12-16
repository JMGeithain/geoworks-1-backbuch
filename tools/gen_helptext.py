#!/usr/bin/env python3
"""tools/help_de.txt -> out/help_*.bin: Text und Formatlaeufe fuer das
echte Hilfefenster des Backbuchs (ein GenTextDisplay in einem Dialog,
gebaut wie die Hilfe von "Nacht der Amateure", AMATEUR.GEO, GeoWorks
1.2; uebernommen aus Net, geoworks-1-net-game/tools/gen_helptext.py,
dort aus GeoZeit). Fest auf Deutsch, es gibt keine Sprachumschaltung.

Aufruf: python3 tools/gen_helptext.py 62 66 out
Die beiden Hex-Zahlen sind die Chunk-Nummern der Attribut-Tabellen im
Interface-Block (cel = Zeichen-Attribute 0x62, pel = Absatz-Attribute
0x66); sie stehen in den Koepfen der Lauf-Dateien, damit das Textobjekt
seine Tabellen findet. Das dritte Argument ist der Ausgabeordner.

Format wie in AMATEUR.GEO gefunden:
  Zeichen-Attribut-Tabelle (cel): Kopf (Anzahl, 0x3C, 0), dann
      18-Byte-Elemente: Referenzzahl, 0, Schrift-ID, Punktgroesse
      (WBFixed: Bruchteil, Ganzzahl), Stil, Farbindex, 0x60, 6 x 0
  Zeichenlaeufe (crun): Kopf (Tabellen-Chunk, 0, 0, 0, 0), Paare
      (Textposition, Element-Offset in der Tabelle), Ende (0x8000, 0)
  Absatz-Attribut-Tabelle (pel): kopiert (tools/help_para_elems.hex);
      ihre Elemente tragen eigene IDs: 0x0D Ueberschrift, 0x0F Text,
      0x11 kurze Zeile, 0x12 Aufzaehlung mit haengendem Einzug,
      0x13 Titel
  Absatzlaeufe (prun): wie die Zeichenlaeufe, aber mit den IDs
Eingabezeilen (help_de.txt): "H " Ueberschrift, "T " Text,
"B " Aufzaehlung, "C " Fortsetzung einer Aufzaehlung,
"S " hervorgehobene Zeile, leer = Absatzende, "#" = Kommentar.
Das Textobjekt bricht die Zeilen selbst um, man schreibt also ganze
Absaetze in eine Zeile."""
import os, struct, sys
here = os.path.dirname(os.path.abspath(__file__))
root = os.path.join(here, '..')
OUT = sys.argv[3] if len(sys.argv) > 3 else os.path.join(root, 'out')
CHUNK_CEL, CHUNK_PEL = int(sys.argv[1], 16), int(sys.argv[2], 16)

# Systemschrift Berkeley (Font-ID 0x0202), wie in allen Backbuch-Texten.
BERKELEY = 0x0202
BLACK, BLUE = 0, 1
# Element-Offsets in der Zeichen-Tabelle (6 + 18 * Index)
E_BODY, E_TITLE, E_HEAD, E_HIGH = 0x60, 0x2a, 0x3c, 0x4e
# Seit 1.3 eine Stufe kleiner als 1.2 (Text 12->11,
# Ueberschrift 14->12, Titel 18->16), wie die Inhaltsansichten.
elems = [  # (Offset, Punktgroesse, Farbe)
    (0x06, 11, BLACK), (0x18, 11, BLACK), (0x2a, 16, BLUE), (0x3c, 12, BLUE),
    (0x4e, 11, BLUE), (0x60, 11, BLACK), (0x72, 11, BLACK)]
P_TITLE, P_HEAD, P_TEXT, P_SHORT, P_BULLET = 0x13, 0x0d, 0x0f, 0x11, 0x12

# Der Titel steht immer als erster Absatz in der Hilfe.
paras = [(P_TITLE, E_TITLE, 'Backbuch – Hilfe')]
cur = None
def flush():
    # Angefangenen Absatz abschliessen und in die Liste uebernehmen.
    global cur
    if cur: paras.append(cur)
    cur = None
for line in open(os.path.join(here, 'help_de.txt'), encoding='utf-8'):
    line = line.rstrip('\n')
    if line.startswith('#'): continue
    if not line.strip():
        flush(); continue
    k, t = line[0], line[2:].strip()
    if k == 'H':
        flush(); paras.append((P_HEAD, E_HEAD, t))
    elif k == 'S':
        flush(); paras.append((P_SHORT, E_HIGH, t))
    elif k == 'B':
        flush(); cur = (P_BULLET, E_BODY, '•\t' + t)
    elif k in 'CT':
        # Fortsetzung: an den laufenden Absatz anhaengen statt neu zu beginnen.
        if cur and (k == 'C' or cur[0] == P_TEXT):
            cur = (cur[0], cur[1], cur[2] + ' ' + t)
        else:
            flush(); cur = (P_TEXT, E_BODY, t)
flush()

# Absaetze zu einem Text zusammenfuegen (Absatzende = Wagenruecklauf,
# Textende = Nullbyte) und dabei merken, an welcher Position welcher
# Absatz- und Zeichenstil beginnt. Der GEOS-Zeichensatz entspricht hier
# Mac Roman, darum wird so kodiert (Umlaute, ß, • und – passen hinein).
text = b''
crun, prun = [], []
refc = {}
for pid, ce, t in paras:
    pos = len(text)
    prun.append((pos, pid))
    if not crun or crun[-1][1] != ce:
        crun.append((pos, ce)); refc[ce] = refc.get(ce, 0) + 1
    text += t.encode('mac_roman') + b'\r'
text = text[:-1] + b'\0'

def runs(chunk, lst):
    # Lauf-Datei: Kopf mit Tabellen-Chunk, Positions-Paare, Endmarke.
    return struct.pack('<5H', chunk, 0, 0, 0, 0) + b''.join(struct.pack('<HH', p, k) for p, k in lst) + struct.pack('<HH', 0x8000, 0)

# Zeichen-Attribut-Tabelle bauen; die Referenzzahl zaehlt, wie viele
# Laeufe ein Element benutzen (mindestens 1, auch fuer ungenutzte).
cel = struct.pack('<3H', len(elems), 0x3c, 0)
for off, size, col in elems:
    cel += struct.pack('<HHHBHBBB6x', max(refc.get(off, 0), 1), 0, BERKELEY, 0, size, 0, col, 0x60)
assert len(cel) == 6 + 18 * len(elems)
# Absatz-Attribut-Tabelle wird unveraendert aus der Hex-Datei kopiert.
pel = bytes.fromhex(open(os.path.join(here, 'help_para_elems.hex')).read().strip())

os.makedirs(OUT, exist_ok=True)
for name, data in (('txt', text), ('crun', runs(CHUNK_CEL, crun)), ('cel', cel),
                   ('prun', runs(CHUNK_PEL, prun)), ('pel', pel)):
    open(os.path.join(OUT, 'help_%s.bin' % name), 'wb').write(data)
print('Hilfe: %d Zeichen, %d Absätze' % (len(text), len(paras)))
