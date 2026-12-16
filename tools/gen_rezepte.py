#!/usr/bin/env python3
"""Erzeugt rezepte.inc aus rezepte.json.

Alle eingebauten Rezepte werden als ein gemeinsamer Klartextstrom in
GEOS-Kodierung (Umlaute als MacRoman-aehnliche Bytes) aufgebaut und
mit demselben LZ77-Format komprimiert, das GeoBibel benutzt
(Steuerbyte <128: Literalfolge Laenge+1; >=128: Match
Laenge (b&0Fh)+3, Offset (((b>>4)&7)<<8|naechstes Byte)+1,
Fenster 2048 Byte). Gemeinsam komprimiert wird der Strom viel
kleiner, weil sich Formulierungen zwischen den Rezepten wiederholen.
Die App entpackt den Strom beim Start in einen eigenen Puffer und
prueft Laenge und CRC16, bevor sie etwas anzeigt.

Textformat eines Rezepts (Zeilen, LF-getrennt, NUL am Ende):
  Zeile 0: Titel
  Zeile 1: Portionen/Zeit (frei)
  Zeile 2: Form/Temperatur/Backzeit (frei)
  #Zutaten
  Zutatenzeilen ...
  #Anleitung
  Schrittzeilen ...
Eigene Rezepte haben exakt dasselbe Format (in BACKBUCH.DAT).
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

GEOS_MAP = {
    'Ä': 0x80, 'Ö': 0x85, 'Ü': 0x86, 'ä': 0x8A, 'ö': 0x9A,
    'ü': 0x9F, 'ß': 0xA7, '°': 0xA1, '–': ord('-'), '—': ord('-'),
    '„': ord('"'), '“': ord('"'), '‚': ord("'"), '‘': ord("'"),
    '’': ord("'"), '…': ord('.'),
}


def geos_bytes(text):
    out = bytearray()
    for ch in text:
        if ch in GEOS_MAP:
            out.append(GEOS_MAP[ch])
        elif ord(ch) < 128:
            out.append(ord(ch))
        else:
            raise ValueError('Zeichen nicht in GEOS-Kodierung: %r' % ch)
    return bytes(out)


def recipe_text(r):
    lines = [
        r['titel'],
        'Portionen: %s | Zeit: %s | %s' % (
            r['portionen'], r['zeit'], r['schwierigkeit']),
        'Form: %s | %s | Backzeit: %s' % (
            r['form'], r['temperatur'], r['backzeit']),
        '#Zutaten',
    ]
    lines += r['zutaten']
    lines.append('#Anleitung')
    lines += r['schritte']
    return geos_bytes('\n'.join(lines) + '\n') + b'\x00'


def lz77_compress(data):
    """Greedy LZ77, Fenster 2048, Match 3..18, Literal 1..128."""
    out = bytearray()
    i = 0
    n = len(data)
    lit_start = 0

    def flush_literals(end):
        nonlocal lit_start
        while lit_start < end:
            chunk = min(end - lit_start, 128)
            out.append(chunk - 1)
            out.extend(data[lit_start:lit_start + chunk])
            lit_start += chunk

    while i < n:
        best_len = 0
        best_off = 0
        start = max(0, i - 2048)
        j = data.rfind(data[i:i + 3], start, i)
        tries = 0
        while j >= 0 and tries < 40:
            length = 0
            while (length < 18 and i + length < n
                   and data[j + length] == data[i + length]):
                length += 1
            if length > best_len:
                best_len = length
                best_off = i - j
                if best_len >= 18:
                    break
            if j == 0:
                break
            j = data.rfind(data[i:i + 3], start, j)
            tries += 1
        if best_len >= 3:
            flush_literals(i)
            off = best_off - 1
            out.append(0x80 | ((off >> 8) << 4) | (best_len - 3))
            out.append(off & 0xFF)
            i += best_len
            lit_start = i
        else:
            i += 1
    flush_literals(n)
    return bytes(out)


def lz77_decompress(comp, raw_len):
    out = bytearray()
    i = 0
    while len(out) < raw_len:
        b = comp[i]
        i += 1
        if b < 128:
            length = b + 1
            out.extend(comp[i:i + length])
            i += length
        else:
            length = (b & 0x0F) + 3
            off = (((b >> 4) & 7) << 8 | comp[i]) + 1
            i += 1
            for _ in range(length):
                out.append(out[-off])
    assert len(out) == raw_len, (len(out), raw_len)
    assert i == len(comp), (i, len(comp))
    return bytes(out)


def crc16(data):
    crc = 0xFFFF
    for b in data:
        crc ^= b << 8
        for _ in range(8):
            crc = ((crc << 1) ^ 0x1021) & 0xFFFF if crc & 0x8000 \
                else (crc << 1) & 0xFFFF
    return crc


def main():
    with open(os.path.join(ROOT, 'rezepte.json'), encoding='utf-8') as f:
        data = json.load(f)
    cats = data['kategorien']
    assert len(cats) == 7, len(cats)
    index = []
    stream = bytearray()
    for ci, cat in enumerate(cats):
        assert len(cat['rezepte']) == 6, cat['name']
        for r in cat['rezepte']:
            raw = recipe_text(r)
            assert len(raw) <= 4800, (r['titel'], len(raw))
            index.append((ci, len(stream), len(raw), r['titel']))
            stream += raw
    assert len(index) == 42
    assert len(stream) <= 0xD800, len(stream)
    comp = lz77_compress(bytes(stream))
    assert lz77_decompress(comp, len(stream)) == bytes(stream)

    lines = []
    lines.append('; Automatisch erzeugt von tools/gen_rezepte.py - nicht von Hand aendern.')
    lines.append('; 42 eingebaute Rezepte als ein LZ77-Strom (Format wie GeoBibel).')
    lines.append('BUILTIN_COUNT equ %d' % len(index))
    lines.append('CAT_COUNT equ %d' % len(cats))
    lines.append('REC_RAW_LEN equ %d' % len(stream))
    lines.append('REC_COMP_LEN equ %d' % len(comp))
    lines.append('REC_CRC equ 0x%04x' % crc16(bytes(stream)))
    lines.append('; Index: je Rezept Kategorie-Byte, Offset im Rohstrom, Rohlaenge')
    lines.append('recipe_index:')
    for ci, off, length, title in index:
        lines.append(' db %d' % ci)
        lines.append(' dw %d, %d ; %s' % (off, length, title))
    lines.append('recipe_data:')
    for k in range(0, len(comp), 16):
        chunk = comp[k:k + 16]
        lines.append(' db ' + ','.join('0x%02x' % b for b in chunk))
    lines.append('recipe_data_end:')
    out_path = os.path.join(ROOT, 'rezepte.inc')
    with open(out_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines) + '\n')
    print('Rezepte: %d, roh %d Byte, komprimiert %d Byte, CRC 0x%04x -> %s'
          % (len(index), len(stream), len(comp), crc16(bytes(stream)), out_path))
    for cat in cats:
        print('  %s: %d' % (cat['name'], len(cat['rezepte'])))


if __name__ == '__main__':
    sys.exit(main())
