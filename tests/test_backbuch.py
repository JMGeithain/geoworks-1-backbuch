#!/usr/bin/env python3
"""Host-Tests fuer das GeoWorks-1-Backbuch.

Geprueft werden Rezeptdaten, LZ77-Strom/Index, die Dateiformate
BACKBUCH.DAT/EINKAUF.DAT (Anlegen, Wachsen, Wiederladen, beschaedigt),
die Mengenlogik als Host-Spiegel und das Druckdatei-Format.
Die App selbst wird zusaetzlich in Basebox getestet (TESTBERICHT.md).
"""
import json
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import gen_rezepte as gen  # noqa: E402

CHECKS = 0


def check(cond, msg):
    global CHECKS
    CHECKS += 1
    if not cond:
        raise AssertionError(msg)


def crc16(data):
    return gen.crc16(data)


# ---------------------------------------------------------- Rezeptdaten
def test_recipes():
    with open(os.path.join(ROOT, 'rezepte.json'), encoding='utf-8') as f:
        data = json.load(f)
    cats = data['kategorien']
    check(len(cats) == 7, '7 Kategorien')
    names = [c['name'] for c in cats]
    check(names == ['Kuchen', 'Torten', 'Plätzchen', 'Kekse',
                    'Pfefferkuchen (Lebkuchen)', 'Muffins & Blechkuchen',
                    'Brot & Brötchen'], 'Kategorienamen: %r' % names)
    titles = []
    for cat in cats:
        check(len(cat['rezepte']) == 6, '%s: 6 Rezepte' % cat['name'])
        for r in cat['rezepte']:
            titles.append(r['titel'])
            for field in ('titel', 'portionen', 'zeit', 'form',
                          'temperatur', 'backzeit', 'schwierigkeit'):
                check(bool(str(r[field]).strip()),
                      '%s: Feld %s leer' % (r['titel'], field))
            check('°C' in r['temperatur'],
                  '%s: Temperatur ohne Grad' % r['titel'])
            check(len(r['zutaten']) >= 5, '%s: zu wenige Zutaten' % r['titel'])
            check(6 <= len(r['schritte']) <= 12,
                  '%s: Schrittzahl %d' % (r['titel'], len(r['schritte'])))
            check(all(z.strip() for z in r['zutaten']),
                  '%s: leere Zutat' % r['titel'])
            check(all(s.strip() for s in r['schritte']),
                  '%s: leerer Schritt' % r['titel'])
            raw = gen.recipe_text(r)
            check(len(raw) <= 3500, '%s: Text zu lang' % r['titel'])
            check(b'\n#Zutaten\n' in raw and b'\n#Anleitung\n' in raw,
                  '%s: Abschnitte fehlen' % r['titel'])
    check(len(titles) == 42, '42 Rezepte')
    check(len(set(titles)) == 42, 'Titel eindeutig')
    return data


# ---------------------------------------------------------- LZ77 / Index
def test_lz77_index(data):
    stream = bytearray()
    index = []
    for ci, cat in enumerate(data['kategorien']):
        for r in cat['rezepte']:
            raw = gen.recipe_text(r)
            index.append((ci, len(stream), len(raw)))
            stream += raw
    comp = gen.lz77_compress(bytes(stream))
    check(gen.lz77_decompress(comp, len(stream)) == bytes(stream),
          'LZ77-Roundtrip')
    inc = open(os.path.join(ROOT, 'rezepte.inc'), encoding='utf-8').read()
    for name, want in (('BUILTIN_COUNT', 42), ('CAT_COUNT', 7),
                       ('REC_RAW_LEN', len(stream)),
                       ('REC_COMP_LEN', len(comp))):
        m = re.search(r'^%s equ (\d+)' % name, inc, re.M)
        check(m and int(m.group(1)) == want, '%s in rezepte.inc' % name)
    m = re.search(r'^REC_CRC equ 0x([0-9a-f]+)', inc, re.M)
    check(m and int(m.group(1), 16) == crc16(bytes(stream)), 'REC_CRC')
    rows = re.findall(r'^ db (\d+)\n dw (\d+), (\d+)', inc, re.M)
    check(len(rows) == 42, 'Indexzeilen')
    for row, want in zip(rows, index):
        check(tuple(int(x) for x in row) == want,
              'Index %r != %r' % (row, want))
    # Komprimierte Daten in der .inc ergeben exakt den Rohstrom
    body = inc.split('recipe_data:')[1].split('recipe_data_end:')[0]
    packed = bytes(int(x, 16) for x in re.findall(r'0x([0-9a-f]{2})', body))
    check(packed == comp, 'recipe_data == LZ77-Strom')
    check(gen.lz77_decompress(packed, len(stream)) == bytes(stream),
          'Entpacken der .inc-Daten')
    print('Rohstrom %d Byte, komprimiert %d Byte, CRC 0x%04x'
          % (len(stream), len(comp), crc16(bytes(stream))))


# ---------------------------------------------------------- BACKBUCH.DAT
def own_record(cat, text):
    raw = text.encode('utf-8') + b'\x00'
    return b'R' + bytes([cat]) + struct.pack('<HH', len(raw), crc16(raw)) + raw


def own_file(records):
    body = b''.join(records)
    return (b'GBBK' + bytes([1, len(records)])
            + struct.pack('<H', len(body)) + b'\x00' * 8 + body)


def parse_own(data):
    """Spiegel der App-Validierung; ValueError bei beschaedigter Datei."""
    if len(data) < 16 or data[:4] != b'GBBK' or data[4] != 1:
        raise ValueError('Kopf')
    count, nbytes = data[5], struct.unpack_from('<H', data, 6)[0]
    if count > 40 or nbytes > 0x4000 or len(data) != 16 + nbytes:
        raise ValueError('Laenge')
    out, off = [], 16
    for _ in range(count):
        if data[off:off + 1] != b'R' or data[off + 1] >= 7:
            raise ValueError('Datensatzkopf')
        ln, crc = struct.unpack_from('<HH', data, off + 2)
        raw = data[off + 6:off + 6 + ln]
        if ln < 10 or ln > 3500 or len(raw) != ln or crc16(raw) != crc:
            raise ValueError('Datensatz/CRC')
        out.append((data[off + 1], raw))
        off += 6 + ln
    if off != len(data):
        raise ValueError('Rest')
    return out


def test_own_format():
    r1 = own_record(0, 'Testkuchen\n12 Stuecke\nForm\n#Zutaten\n250 g Mehl\n'
                       '#Anleitung\nBacken.\n')
    r2 = own_record(3, 'Testkekse\n20 Stuecke\nBlech\n#Zutaten\n200 g Mehl\n'
                       '#Anleitung\nBacken.\n')
    f1, f2 = own_file([r1]), own_file([r1, r2])
    check(len(f2) > len(f1), 'Datei waechst mit zweitem Rezept')
    got = parse_own(f2)
    check([c for c, _ in got] == [0, 3], 'Kategorien wieder geladen')
    check(got[0][1].startswith(b'Testkuchen'), 'Titel wieder geladen')
    for bad in (b'KAPUTT', f2[:20], f2[:-3],
                f2[:30] + bytes([f2[30] ^ 1]) + f2[31:],
                own_file([r1]) + b'X'):
        try:
            parse_own(bad)
            check(False, 'beschaedigte Datei erkannt: %r' % bad[:12])
        except ValueError:
            check(True, 'beschaedigt erkannt')
    print('BACKBUCH.DAT: 1 Rezept %d Byte, 2 Rezepte %d Byte'
          % (len(f1), len(f2)))


# ---------------------------------------------------------- EINKAUF.DAT
def shop_file(items):
    body = b''.join(bytes([done, len(t)]) + t for done, t in items)
    return (b'GBEK' + bytes([1, len(items)])
            + struct.pack('<H', len(body)) + b'\x00' * 8 + body)


def parse_shop(data):
    if len(data) < 16 or data[:4] != b'GBEK' or data[4] != 1:
        raise ValueError('Kopf')
    count, nbytes = data[5], struct.unpack_from('<H', data, 6)[0]
    if count > 128 or len(data) != 16 + nbytes:
        raise ValueError('Laenge')
    out, off = [], 16
    for _ in range(count):
        done, ln = data[off], data[off + 1]
        if ln > 62:
            raise ValueError('Eintrag zu lang')
        out.append((done, data[off + 2:off + 2 + ln]))
        off += 2 + ln
    if off != len(data):
        raise ValueError('Rest')
    return out


def test_shop_format():
    items = [(1, b'4 EL Zitronensaft'), (0, b'300 g weiche Butter'),
             (0, '2 Päckchen Vanillezucker'.encode('cp850'))]
    got = parse_shop(shop_file(items))
    check(got == items, 'Einkaufsliste Roundtrip inkl. Abhaken')
    for bad in (b'KAPUTT', shop_file(items)[:-2], shop_file(items) + b'X'):
        try:
            parse_shop(bad)
            check(False, 'beschaedigte Einkaufsliste erkannt')
        except ValueError:
            check(True, 'beschaedigt erkannt')


# ---------------------------------------------------------- Mengenlogik
UNITS = {'g', 'kg', 'ml', 'l', 'EL', 'TL', 'Prise', 'Päckchen', 'Stück',
         'Dose', 'Becher', 'Bund', 'Zehe', 'Scheibe', 'Tasse'}


def parse_qty(line):
    """Host-Spiegel: (Tausendstel, Einheit, Rest) oder None."""
    m = re.match(r'^(\d+)(?:[,.](\d+))?\s*(.*)$', line)
    frac = re.match(r'^(?:(\d+)\s+)?(\d+)/(\d+)\s*(.*)$', line)
    if re.match(r'^\d+\s*-\s*\d+', line):
        return None  # Bereich: bewusst nicht rechenbar
    if frac and '/' in line.split(' ')[0] or (frac and frac.group(1)):
        whole = int(frac.group(1) or 0)
        qty = whole * 1000 + int(frac.group(2)) * 1000 // int(frac.group(3))
        rest = frac.group(4)
    elif m:
        qty = int(m.group(1)) * 1000
        if m.group(2):
            qty += int((m.group(2) + '000')[:3])
        rest = m.group(3)
    else:
        return None
    parts = rest.split(' ', 1)
    if parts and parts[0] in UNITS:
        return qty, parts[0], parts[1] if len(parts) > 1 else ''
    return qty, '', rest


def fmt_qty(qty):
    whole, frac = divmod(qty, 1000)
    if not frac:
        return str(whole)
    return ('%d,%03d' % (whole, frac)).rstrip('0')


def scale(line, factor):
    p = parse_qty(line)
    if not p:
        return line
    qty, unit, rest = p
    qty = qty * factor // 2 if factor in (1, 2, 4) else qty
    # factor: 1=halb, 2=einfach, 4=doppelt (wie ST_FACTOR+1 verdoppelt)
    return ' '.join(x for x in (fmt_qty(qty), unit, rest) if x)


def merge(items, line):
    p = parse_qty(line)
    if p:
        for i, old in enumerate(items):
            q = parse_qty(old)
            if q and q[1] == p[1] and q[2].lower() == p[2].lower():
                items[i] = ' '.join(x for x in
                                     (fmt_qty(q[0] + p[0]), p[1], p[2]) if x)
                return items
    if line not in items:
        items.append(line)
    return items


def test_quantities():
    check(parse_qty('250 g Mehl') == (250000, 'g', 'Mehl'), '250 g')
    check(parse_qty('1,5 kg Mehl')[0] == 1500, '1,5 kg')
    check(parse_qty('1/2 TL Salz')[0] == 500, '1/2 TL')
    check(parse_qty('1 1/2 EL Zucker')[0] == 1500, '1 1/2 EL')
    check(parse_qty('2-3 Äpfel') is None, 'Bereich nicht rechenbar')
    check(scale('250 g Mehl', 4) == '500 g Mehl', 'doppelt')
    check(scale('250 g Mehl', 1) == '125 g Mehl', 'halb')
    check(scale('1,5 l Milch', 4) == '3 l Milch', 'doppelt Komma')
    check(scale('2-3 Äpfel', 4) == '2-3 Äpfel', 'Bereich unveraendert')
    items = merge(['250 g Mehl'], '200 g Mehl')
    check(items == ['450 g Mehl'], 'Zusammenfuehren 250+200=450')
    items = merge(items, '100 g Zucker')
    items = merge(items, '100 g Zucker')
    check(items == ['450 g Mehl', '200 g Zucker'], 'Zucker zusammen')
    items = merge(items, 'Etwas Geduld')
    items = merge(items, 'Etwas Geduld')
    check(items.count('Etwas Geduld') == 1, 'kein exaktes Duplikat')


# ---------------------------------------------------------- Druckdatei
def test_print_format():
    lines = ['Einkaufsliste vom 16.12.2026', '', '[x] 4 EL Zitronensaft',
             '[ ] 2 Päckchen Vanillezucker', '',
             'Erstellt mit Backbuch für GeoWorks 1', '']
    raw = ('\r\n'.join(lines) + '\r\n').encode('cp850')
    check(b'\r\n' in raw and raw.count(b'\n') == raw.count(b'\r\n'),
          'CRLF-Zeilenenden')
    check('Päckchen'.encode('cp850') in raw, 'CP850-Umlaut ä')
    check('für'.encode('cp850') in raw, 'CP850-Umlaut ü')
    check(b'[x]' in raw and b'[ ]' in raw, 'Checkboxen')
    # Die in Basebox erzeugte Datei, falls vorhanden, gleich pruefen
    txt = os.path.join(ROOT, 'testdrive', 'dosdrive', 'GEOWORKS',
                       'DOCUMENT', 'BACKBUCH', 'EINKAUF.TXT')
    if os.path.exists(txt):
        d = open(txt, 'rb').read()
        check(d.startswith(b'Einkaufsliste vom '), 'EINKAUF.TXT Kopf')
        check(b'\r\n' in d, 'EINKAUF.TXT CRLF')
        d.decode('cp850')
        check(True, 'EINKAUF.TXT CP850 lesbar')


# ---------------------------------------------------------- Quelle/Paket
def test_source():
    src = open(os.path.join(ROOT, 'backbuch.nasm'), encoding='utf-8').read()
    check('FONT_BERKELEY   0x0202' in src, 'Berkeley Font-ID 0202h')
    check('TODO' not in src and 'FIXME' not in src, 'keine Platzhalter')
    proj = json.load(open(os.path.join(ROOT, 'project.json')))
    check(proj['name'] == 'backbuch' and proj['token'] == 'G1BB',
          'Projektname/Token')
    check(proj['icon']['art'] == 'icon.txt', 'Icon eingebunden')
    icon = [l.rstrip('\n') for l in open(os.path.join(ROOT, 'icon.txt'))]
    icon = [l for l in icon if l]
    check(len(icon) == 40 and all(len(l) == 64 for l in icon),
          'Icon-Raster 64x40')
    # Version 1.4: Kategoriespalte kalibriert (s. test_layout),
    # Schrift wie 1.3, Infobox mit Logo/ESC unveraendert,
    # Info im Datei-Menue, echte Knopfleiste + Backbuch-Menue
    check('Backbuch 1.4.2' in src, 'Version 1.4.2 im Quellkopf')
    check('%include "logo.inc"' in src and 'logo_bmp' in src
          and 'KCALL 326' in src, 'JME-Logo in der Infobox')
    logo = open(os.path.join(ROOT, 'logo.inc'), encoding='utf-8').read()
    check('dw 72,72' in logo, 'Logo 72x72')
    strings = open(os.path.join(ROOT, 'strings.inc'),
                   encoding='utf-8').read()
    check('Version 1.4.2 f' in strings and 'Programmiert mit Hilfe von KI (Muse, ChatGPT und Claude)' in strings and 'M' in strings
          and 'str_info_author' in strings, 'Info-Texte 1.4')
    check('act_bar' in src and 'bb_menu_table' in src,
          'Knopfleiste/Backbuch-Menue im Prozess')
    check('sync_buttons' not in src, 'kein wirkungsloser Moniker-Wechsel')
    # Schriftgroessen: 1.3-Skala 10/11/12/14, seit 1.4.2 ab
    # 920x540 Ansicht Berkeley 18 (wie Kochbuch 1.4.2/1.4.3)
    for frag in ('mov byte [ST_BODYFS],10', 'cmp word [ST_W],360',
                 'mov byte [ST_BODYFS],11', 'cmp word [ST_W],520',
                 'mov byte [ST_BODYFS],12', 'cmp word [ST_W],900',
                 'mov byte [ST_BODYFS],14', 'cmp word [ST_W],920',
                 'cmp word [ST_H],540', 'mov byte [ST_BODYFS],18'):
        check(frag in src, 'Schriftskala 1.4.2: ' + frag)
    check('mov byte [ST_BODYFS],15' not in src, 'keine 15pt mehr')
    # Titel/Rezepttitel/Zwischenkopf bei 18 gedeckelt
    check(src.count('Berkeley endet bei 18 Punkt (1.4.2)') >= 4,
          'Titeldeckel 18 Punkt')
    # Feste Dokumentgrenzen statt Rueckkopplung, Top-Klemmung
    for frag in ('feste grosse Dokumentgrenzen',
                 'mov word [bp-8],10000', 'call doc_totals'):
        check(frag in src, 'Dokumentgrenzen 1.4.2: ' + frag)
    # Infobox unveraendert (Johannes: "das info-Menue ist super"):
    # Titel 18, Version/Copyright 12, Beschreibung 10
    for frag in ('mov byte [ST_FSIZE],18', 'mov byte [ST_FSIZE],10'):
        check(frag in src, 'Infobox-Groesse unveraendert: ' + frag)
    check(src.count('mov byte [ST_FSIZE],12') >= 2,
          'Infobox Version/Copyright weiter 12pt')
    helpgen = open(os.path.join(ROOT, 'tools', 'gen_helptext.py'),
                   encoding='utf-8').read()
    check('(0x2a, 16, BLUE)' in helpgen and '(0x3c, 12, BLUE)' in helpgen
          and '(0x60, 11, BLACK)' in helpgen, 'Hilfe-Schrift 1.3 kleiner')
    post = open(os.path.join(ROOT, 'tools', 'postbuild.pl'),
                encoding='utf-8').read()
    check("Info ueber Backbuch\" im Datei-Menue" in post
          or 'Info ueber Backbuch" im Datei-Menue' in post,
          'Info im Datei-Menue (postbuild)')
    check('Echte Knopfleiste' in post and 'Backbuch-Menue' in post,
          'Knopfleiste/Backbuch-Menue (postbuild)')
    # Expand-Muster Kochbuch 1.4.3: bevorzugte Groesse 0x8000,
    # Feld 0x2A=7, Knopfleiste Expand-Breite 0x4014
    for frag in ('0x32 => 0x8000', '0x34 => 0x8000', '0x2a => 7',
                 '0x42 => 0x22', 'pack(\'v4\', 0x402b, 4, 0x4014, 4)'):
        check(frag in post, 'Expand 1.4.2: ' + frag)
    check('0x32 => 640' not in post, 'keine feste View-Breite mehr')
    for fn in ('README.md', 'LIESMICH.txt', 'TESTANLEITUNG.md'):
        txt = open(os.path.join(ROOT, fn), encoding='utf-8').read()
        check('1.4.2' in txt and '62.680' in txt, 'Version/Groesse in ' + fn)


# ---------------------------------------------------------- Layout 1.4
def test_layout():
    """Kategoriespalte (1.4): Mindestbreite aus kalibrierter
    Berkeley-Breite der laengsten Kategorie, "Eigene (n)" als
    eine Zeile. Spiegel der Rechnung in draw_list/calib_width:
    Schaetzung aus Prozenttabellen + 25%, Kalibrierung
    183/151 (Johannes-Screenshot: "Muffins & Blechkuchen"
    ca. 183 bei 12 Punkt statt geschaetzter 151)."""
    src = open(os.path.join(ROOT, 'backbuch.nasm'), encoding='utf-8').read()
    strings = open(os.path.join(ROOT, 'strings.inc'), encoding='utf-8').read()
    caps = [int(x) for x in re.search(
        r'width_caps:\n db ([0-9,]+)\n db ([0-9,]+)', strings)
        .group(1).split(',')] + [int(x) for x in re.search(
        r'width_caps:\n db [0-9,]+\n db ([0-9,]+)', strings)
        .group(1).split(',')]
    lower = [int(x) for x in re.search(
        r'width_lower:\n db ([0-9,]+)\n db ([0-9,]+)', strings)
        .group(1).split(',')] + [int(x) for x in re.search(
        r'width_lower:\n db [0-9,]+\n db ([0-9,]+)', strings)
        .group(1).split(',')]
    check(len(caps) == 26 and len(lower) == 26, 'Breitentabellen')

    def pct(text):
        total = 0
        for ch in text:
            if 'A' <= ch <= 'Z':
                total += caps[ord(ch) - 65]
            elif 'a' <= ch <= 'z':
                total += lower[ord(ch) - 97]
            elif ch.isdigit():
                total += 50
            elif ch == ' ':
                total += 25
            elif ch in '()':
                total += 33
            else:
                total += 50
        return total

    def est(fs, text):
        px = pct(text) * fs // 100
        return px + px // 4          # pct_to_px inkl. 25%-Korrektur

    def calib(px):
        return (px * 183 + 150) // 151

    longest = 'Muffins & Blechkuchen'
    check(est(12, longest) == 151, 'Schaetzung 12pt = 151')
    check(calib(est(12, longest)) == 183, 'kalibriert 12pt = 183')
    # Mindest-CATW je BODYFS: kalibrierte Breite + 18, damit der
    # Text (x=14) 16 Einheiten vor der Trennlinie (CATW+12) endet
    # und im Auswahlbalken (x=8, Breite CATW) 12 Luft bleiben.
    for fs, want_catw in ((10, 171), (11, 186), (12, 201), (14, 233),
                          (18, 294)):
        width = calib(est(fs, longest))
        catw = width + 18
        check(catw == want_catw,
              'Mindest-CATW BODYFS %d: %d != %d' % (fs, catw, want_catw))
        check(14 + width + 16 == catw + 12,
              'Abstand zur Trennlinie BODYFS %d' % fs)
        check(14 + width + 12 == 8 + catw,
              'Text im Auswahlbalken BODYFS %d' % fs)
        for label in ('Eigene  (0)', 'Eigene  (1)', 'Eigene  (40)'):
            check(calib(est(fs, label)) <= catw - 6,
                  '%s passt BODYFS %d' % (label, fs))
    # Fenster-Matrix: CATW = max(min(220, 30% W), Mindestmass),
    # gedeckelt auf W-90. Start/Normal/Maximal muessen voll passen.
    def catw_for(fs, w):
        return min(max(min(220, w * 30 // 100),
                       calib(est(fs, longest)) + 18), w - 90)
    for fs, w in ((10, 320), (10, 488), (11, 360), (11, 519),
                  (12, 520), (12, 640), (12, 899), (14, 900),
                  (14, 1600), (18, 920), (18, 1280), (18, 1920)):
        catw = catw_for(fs, w)
        check(calib(est(fs, longest)) <= catw - 6,
              'lange Kategorie passt fs=%d W=%d CATW=%d' % (fs, w, catw))
        check(catw + 18 + 72 <= w,
              'Rezeptspalte bleibt fs=%d W=%d' % (fs, w))
    # Extrem schmal (W=200, BODYFS 10): Deckel greift, die
    # Beschriftung wird vor der Linie gekuerzt statt zu ragen.
    check(catw_for(10, 200) == 110, 'Deckel bei W=200')
    check(calib(est(10, longest)) > 110 - 6, 'Kuerzung noetig bei W=200')
    # Quelle: Ableitung aus cat_filter_6, Kalibrierung, Deckel,
    # Kuerzung und einteilige Eigene-Zeichnung wirklich im Code.
    for frag in ('mov si,cat_filter_6', 'call text_width_cs',
                 'call calib_width', 'add ax,18', 'sub bx,90',
                 'mov bx,183', 'mov bx,151', 'draw_cat_label:',
                 'draw_own_label:', 'call draw_cat_label',
                 'call draw_own_label'):
        check(frag in src, 'Layout-Code: ' + frag)
    own = src.split('draw_own_label:')[1].split(
        '; ---------------------------------------------------------------- Zeilenumbruch')[0]
    check('mov di,SCR_LINE' in own and 'call text_bufz' in own
          and "'('" in own and "')'" in own and 'ST_OWNCOUNT' in own,
          'Eigene (n) als eine Zeile in SCR_LINE')
    check('text_char' not in own and 'text_num' not in own,
          'kein stueckweises Eigene-Zeichnen mehr')
    check('Anzahl bei "Eigene" anzeigen' not in src,
          'alter Eigene-Block entfernt')
    # Mausgrenze, Balken, Ueberlagerung, Linie, Rezept-x aus CATW
    check(src.count('[ST_CATW]') >= 6, 'ST_CATW konsistent benutzt')
    # --- Editor-Ergaenzung 1.4: alle mehrteiligen Texte ---
    # Cursorvorschub der Zeichen-Primitive ist kalibriert,
    # nicht mehr die reine Schaetzung (sonst ueberlappt der
    # naechste Textteil: Kaestchen+Text, Suche+Cursor, ...).
    for fn, nxt in (('text_str:', 'text_buf:'),
                    ('text_buf:', 'text_bufz:'),
                    ('text_char:', '; (text_num entfernt')):
        body = src.split(fn, 1)[1].split(nxt, 1)[0]
        check('call calib_width' in body
              and 'add [ST_TX],ax' in body,
              'kalibrierter Cursorvorschub in ' + fn)
    # Breitenvergleiche ebenfalls kalibriert: Titelzeile
    # rechts, Rezepttitel, Zutatenwahl (2x), Editor (2x),
    # Kategoriespalte; insgesamt mindestens 12 Stellen.
    check(src.count('call calib_width') >= 12,
          'mindestens 12 kalibrierte Breitenstellen')
    for frag in ('echt rechtsbuendig (1.4)',
                 'echte Titelbreite (1.4)'):
        check(frag in src, 'kalibrierter Vergleich: ' + frag)
    check(src.count('echte Breite (1.4)') >= 4,
          'Zutatenwahl/Editor-Kuerzung kalibriert')
    # Umbruch-Kapazitaet: Faktor 65 statt 68 (Kalibrierung),
    # sonst ragen Zeilen in die Rollbalken-Reserve.
    cap = src.split('px_to_cap:', 1)[1].split('ret', 1)[0]
    check('mov bx,65' in cap and 'mov bx,68' not in cap,
          'px_to_cap Faktor 65')
    # Editor-Zaehler "(n/max)" einteilig in SCR_LINE, weil
    # Ziffern und "/" echt breiter sind als selbst die
    # kalibrierte Einzelzeichen-Schaetzung. Keine
    # stueckweise Zahlenroutine mehr im Programm.
    check('buf_num:' in src and 'call buf_num' in src,
          'buf_num fuer einteiligen Zaehler')
    check('\ntext_num:' not in src and 'call text_num' not in src,
          'keine stueckweise Zahlenroutine mehr')
    edit = src.split('draw_edit:', 1)[1].split('draw_help', 1)[0] \
        if 'draw_help' in src.split('draw_edit:', 1)[1] else \
        src.split('draw_edit:', 1)[1][:12000]
    check('Zeichenanzahl daneben, einteilig' in edit
          and 'mov di,SCR_LINE' in edit
          and 'call text_bufz' in edit,
          'Editor-Zaehler als eine Zeile in SCR_LINE')
    # Maximaler Zaehler passt ab x=W-110 ins Fenster
    # (Beschriftung BODYFS-1, mindestens 9 Punkt); bei
    # BODYFS 18 (Beschriftung 17) ab x=W-150 (1.4.2).
    for fs in (9, 10, 11, 13):
        check(calib(est(fs, '(2079/2079)')) <= 110,
              'Zaehler (2079/2079) passt fs=%d' % fs)
    check(calib(est(17, '(2079/2079)')) <= 150,
          'Zaehler (2079/2079) passt fs=17 in 150')
    check(calib(est(17, '(2079/2079)')) > 110,
          'Zaehler fs=17 braucht mehr als 110')
    # Kalibrierter Vorschub ist fuer alle mehrteiligen
    # Vorsatze echt groesser als die alte Schaetzung.
    for fs in (10, 11, 12, 14, 18):
        for label in ('Suche: ', 'Neu: ', '[x] ', '< ', ' >',
                      '(eigen)', 'Fuer:  '):
            check(calib(est(fs, label)) > est(fs, label),
                  'Vorschub kalibriert %r fs=%d' % (label, fs))
    bericht = open(os.path.join(ROOT, 'TESTBERICHT.md'),
                   encoding='utf-8').read()
    check('Version 1.4.2' in bericht and '62.680' in bericht,
          'Testbericht 1.4/Groesse')


def main():
    data = test_recipes()
    test_lz77_index(data)
    test_own_format()
    test_shop_format()
    test_quantities()
    test_print_format()
    test_source()
    test_layout()
    print('Alle Host-Tests bestanden (%d Pruefungen).' % CHECKS)


if __name__ == '__main__':
    main()
