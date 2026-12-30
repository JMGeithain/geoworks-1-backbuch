#!/usr/bin/env python3
"""Erzeugt strings.inc mit allen Texten der App.

Die Texte stehen hier lesbar mit Umlauten; erzeugt werden
GEOS-Bytes (MacRoman-aehnlich) als NASM-db-Zeilen, damit im
Assembler-Quelltext keine Byte-Wuesten stehen.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

GEOS_MAP = {
    'Ä': 0x80, 'Ö': 0x85, 'Ü': 0x86, 'ä': 0x8A, 'ö': 0x9A,
    'ü': 0x9F, 'ß': 0xA7, '°': 0xA1, '©': 0xA9,
}

STRINGS = {
    'str_backbuch': 'Backbuch',
    'str_title_list': 'Rezepte',
    'str_title_shop': 'Einkaufsliste',
    'str_title_pick': 'Zutaten wählen',
    'str_title_edit': 'Rezept ändern',
    'str_title_new': 'Neues Rezept',
    'str_err_edit_dirty': 'Erst speichern oder abbrechen.',
    'str_menu_only_list': 'Öffnen geht nur in der Rezeptliste.',
    'str_menu_edit_where': 'Ändern geht in der Liste oder im Rezept.',
    'str_menu_delete_where': 'Löschen geht in der Liste oder im Rezept.',
    'str_menu_wrong': 'Das geht in dieser Ansicht nicht.',
    'str_info_version': 'Version 1.4.2 für GeoWorks Ensemble 1.*',
    'str_info_line1': '42 Rezepte: Kuchen, Torten, Plätzchen,',
    'str_info_line2': 'Kekse, Pfefferkuchen und mehr.',
    'str_info_line3': 'Einkaufsliste mit Druckdatei, eigene Rezepte',
    'str_info_line4': 'wachsen in DOCUMENT\\BACKBUCH\\BACKBUCH.DAT.',
    'str_info_line5': 'Hilfe: Menü Hilfe oder Taste F1.',
    'str_info_copy': '2026 © by Möllerjaner',
    'str_info_author': 'Johannes Möller, Syhra',
    # KI-Zeile, Wortlaut exakt von Johannes (10 pt, 342 px, Anfang 39)
    'str_info_ki': 'Programmiert mit Hilfe von KI (Muse, ChatGPT und Claude)',
    'str_own_mark': '(eigen)',
    'str_box_empty': '[ ] ',
    'str_box_checked': '[x] ',
    'str_btn_yes': 'Ja',
    'str_btn_no': 'Nein',
    'str_empty': '',
    'str_head_ing': 'Zutaten',
    'str_head_steps': 'Anleitung',
    'str_search_label': 'Suche: ',
    'str_shop_label': 'Neu: ',
    'str_no_recipes': 'Keine Rezepte in dieser Kategorie.',
    'str_no_own1': 'Noch keine eigenen Rezepte.',
    'str_no_own2': 'Mit "Neu" das erste anlegen.',
    'str_no_hits': 'Keine Treffer - Suche ändern oder Esc.',
    'str_no_selection': 'Bitte erst ein Rezept auswählen.',
    'str_err_recipe': 'Rezept konnte nicht geladen werden.',
    'str_err_data': 'Eingebaute Rezeptdaten sind beschädigt.',
    'str_own_corrupt': 'BACKBUCH.DAT ist beschädigt - eigene Rezepte nicht geladen.',
    'str_shop_corrupt': 'EINKAUF.DAT ist beschädigt - Liste nicht geladen.',
    'str_err_mem': 'Kein Speicher für die Puffer.',
    'str_err_no_ing': 'Keine Zutaten in diesem Rezept gefunden.',
    'str_shop_empty1': 'Die Einkaufsliste ist leer.',
    'str_shop_empty2': 'Zutaten aus einem Rezept übernehmen oder unten eintippen.',
    'str_pick_hint': 'Für:  ',
    'str_pick_many': 'Nur die ersten 40 Zutaten werden gezeigt.',
    'str_pick_none': 'Keine Zutat gewählt - erst abhaken.',
    'str_taken1': '',
    'str_taken2': ' Zutaten in die Einkaufsliste übernommen',
    'str_taken3': ', davon ',
    'str_taken4': ' zusammengezählt',
    'str_taken_full': ', ',
    'str_taken_full2': ' passten nicht mehr (Liste voll)',
    'str_shop_added': 'Eintrag aufgenommen.',
    'str_shop_merged': 'Menge zum vorhandenen Eintrag addiert.',
    'str_shop_full': 'Einkaufsliste ist voll (128 Einträge).',
    'str_shop_input_empty': 'Bitte erst einen Eintrag eintippen.',
    'str_shop_deleted': 'Eintrag gelöscht.',
    'str_shop_cleared': 'Einkaufsliste geleert.',
    'str_shop_already_empty': 'Die Einkaufsliste ist schon leer.',
    'str_cleanup1': '',
    'str_cleanup2': ' abgehakte Einträge entfernt.',
    'str_cleanup_none': 'Nichts abgehakt - nichts zu entfernen.',
    'str_ask_delete': 'Eigenes Rezept wirklich löschen? Eingabe=Ja, Esc=Nein',
    'str_ask_clear': 'Ganze Einkaufsliste leeren? Eingabe=Ja, Esc=Nein',
    'str_ask_discard': 'Änderungen verwerfen? Eingabe=Ja, Esc=Nein',
    'str_builtin_nodelete': 'Eingebaute Rezepte können nicht gelöscht werden.',
    'str_builtin_noedit': 'Eingebaute Rezepte können nicht geändert werden.',
    'str_deleted_own': 'Eigenes Rezept gelöscht.',
    'str_ed_cat': 'Kategorie (Pfeile links/rechts oder Leertaste)',
    'str_ed_title': 'Titel',
    'str_ed_meta1': 'Portionen und Zeit',
    'str_ed_meta2': 'Form, Temperatur, Backzeit',
    'str_ed_ing': 'Zutaten (eine je Zeile, Eingabe = neue Zeile)',
    'str_ed_step': 'Anleitung (ein Schritt je Zeile)',
    'str_cat_left': '< ',
    'str_cat_right': ' >',
    'str_edit_new_hint': 'Titel eintippen, Tab = nächstes Feld, dann Speichern.',
    'str_field_full': 'Feld ist voll.',
    'str_need_title': 'Bitte einen Titel eintragen.',
    'str_need_ing': 'Bitte Zutaten eintragen (eine je Zeile).',
    'str_need_step': 'Bitte die Anleitung eintragen (ein Schritt je Zeile).',
    'str_recipe_too_long': 'Rezept ist zu lang (max. etwa 3500 Zeichen).',
    'str_own_full': 'Kein Platz mehr für eigene Rezepte (Datei voll).',
    'str_own_full_count': 'Höchstens 40 eigene Rezepte möglich.',
    'str_saved1': 'Gespeichert. Eigene Rezepte: ',
    'str_saved2': ' (BACKBUCH.DAT)',
    'str_err_save_own': 'Speichern fehlgeschlagen - Datenträger prüfen!',
    'str_err_save_shop': 'Einkaufsliste konnte nicht gespeichert werden!',
    'str_own_backup': 'Alte beschädigte Datei als BACKBUCH.SIK gesichert.',
    'str_meta1_default': 'Portionen: - | Zeit: -',
    'str_meta2_default': 'Form: - | Temperatur: - | Backzeit: -',
    'str_nl': '\n',
    'str_section_ing': '#Zutaten\n',
    'str_section_step': '#Anleitung\n',
    'str_file_own_dat': 'BACKBUCH.DAT',
    'str_file_own_new': 'BACKBUCH.NEW',
    'str_file_own_sik': 'BACKBUCH.SIK',
    'str_file_shop_dat': 'EINKAUF.DAT',
    'str_file_shop_new': 'EINKAUF.NEW',
    'str_file_shop_sik': 'EINKAUF.SIK',
    'str_file_print': 'EINKAUF.TXT',
    'str_print_saved': 'Gespeichert: DOCUMENT\\BACKBUCH\\EINKAUF.TXT',
    'str_err_print': 'Druckdatei konnte nicht geschrieben werden!',
    'str_txt_title': 'Einkaufsliste vom ',
    'str_txt_blank': '',
    'str_txt_footer': 'Erstellt mit Backbuch für GeoWorks 1',
}

CATEGORIES = [
    'Kuchen', 'Torten', 'Plätzchen', 'Kekse',
    'Pfefferkuchen', 'Muffins & Blechkuchen', 'Brot & Brötchen',
]
CAT_FILTER = ['Alle'] + CATEGORIES + ['Eigene']

# Sechs Schaltflaechen je Modus (Liste, Rezept, Einkauf,
# Zutatenwahl, Editor). Die Hilfe ist seit 1.1 ein echter
# GeoWorks-Hilfedialog, kein eigener Modus mehr.
BUTTONS = [
    ['Öffnen', 'Einkauf', 'Neu', 'Ändern', 'Löschen', 'Hilfe'],
    ['Zurück', 'Zutaten', 'Einkauf', 'Ändern', 'Neu', 'Hilfe'],
    ['Zurück', 'Druckdatei', 'Aufräumen', 'Leeren', 'Löschen', 'Hilfe'],
    ['Übernehmen', 'Alle', 'Keine', 'Menge: 1x', 'Zurück', 'Einkauf'],
    ['Speichern', 'Kategorie', 'Weiter', 'Leeren', 'Abbrechen', 'Hilfe'],
]
FACTOR_LABELS = ['Menge: 1/2', 'Menge: 1x', 'Menge: 2x']

MODE_HINTS = [
    'Kategorie links, Rezept anklicken (2x öffnet), Suche tippen.',
    'Pfeile/Bild blättern, Eingabe = Zutaten wählen, Esc zurück.',
    'Leertaste hakt ab, Eintrag unten eintippen, Eingabe nimmt auf.',
    'Anklicken oder Leertaste wählt ab, dann Übernehmen.',
    'Tab = nächstes Feld, Eingabe = neue Zeile, Speichern nicht vergessen.',
]
FIELD_HINTS = [
    '',
    'Links/rechts: voriges/nächstes Rezept.',
    'Druckdatei schreibt EINKAUF.TXT zum Öffnen und Drucken.',
    'Menge halb/einfach/doppelt ist wählbar.',
    'Eigene Rezepte wachsen in BACKBUCH.DAT mit.',
]

UNITS = [
    'g', 'kg', 'mg', 'ml', 'l', 'EL', 'TL', 'Prise', 'Prisen',
    'Päckchen', 'Stück', 'Dose', 'Dosen', 'Becher', 'Bund',
    'Zehe', 'Zehen', 'Scheibe', 'Scheiben', 'Tasse', 'Tassen',
    'Glas', 'Tropfen', 'Blatt', 'Blätter', 'Packung', 'Würfel',
    'Messerspitze', 'Handvoll', 'Zweig', 'Zweige', 'Stange',
    'Stangen', 'Kopf', 'Knolle', 'Tafel', 'Riegel', 'Flasche',
    'Tube', 'Karton', 'Netz', 'Schale', 'Topf',
]

BASE_DIRS = [
    'C:\\GEOWORKS\\DOCUMENT\\BACKBUCH',
    'D:\\GEOWORKS\\DOCUMENT\\BACKBUCH',
    '\\GEOWORKS\\DOCUMENT\\BACKBUCH',
    'DOCUMENT\\BACKBUCH',
    'BACKBUCH',
    '',
]



def geos_db(text):
    parts = []
    buf = ''
    for ch in text:
        if ch in GEOS_MAP or ord(ch) >= 128 or ch == '\n':
            if buf:
                parts.append('"%s"' % buf)  # NASM-Strings literal, kein Escaping
                buf = ''
            if ch == '\n':
                parts.append('10')
            else:
                parts.append('0x%02x' % GEOS_MAP[ch])
        elif ch == '"':
            if buf:
                parts.append('"%s"' % buf)
                buf = ''
            parts.append('34')
        else:
            buf += ch
    if buf:
        parts.append('"%s"' % buf)
    if not parts:
        return 'db 0'
    return 'db ' + ','.join(parts) + ',0'


def main():
    lines = []
    lines.append('; Automatisch erzeugt von tools/gen_strings.py - nicht von Hand aendern.')
    lines.append('width_caps:')
    lines.append(' db 67,67,72,72,61,56,72,72,33,39,67,61,89')
    lines.append(' db 72,72,56,72,67,67,61,72,67,94,67,67,61')
    lines.append('width_lower:')
    lines.append(' db 56,56,50,56,56,28,56,56,28,28,50,28,83')
    lines.append(' db 56,56,56,56,33,50,28,56,50,72,50,50,50')
    for label, text in STRINGS.items():
        lines.append('%s: %s' % (label, geos_db(text)))

    def emit_table(name, texts, prefix):
        labels = []
        for i, text in enumerate(texts):
            label = '%s_%d' % (prefix, i)
            labels.append(label)
            lines.append('%s: %s' % (label, geos_db(text)))
        lines.append('%s:' % name)
        for label in labels:
            lines.append(' dw %s' % label)
        return labels

    emit_table('cat_names', CATEGORIES, 'cat_name')
    emit_table('cat_filter_names', CAT_FILTER, 'cat_filter')
    emit_table('factor_labels', FACTOR_LABELS, 'factor_label')
    emit_table('mode_hints', MODE_HINTS, 'mode_hint')
    emit_table('field_hints', FIELD_HINTS, 'field_hint')
    emit_table('unit_names', UNITS, 'unit_name')
    lines.append('UNIT_COUNT equ %d' % len(UNITS))
    emit_table('base_dirs', BASE_DIRS, 'base_dir')
    # Schaltflaechen: erst alle Beschriftungen, dann Tabelle
    btn_labels = []
    for mi, row in enumerate(BUTTONS):
        row_labels = []
        for bi, text in enumerate(row):
            label = 'btn_%d_%d' % (mi, bi)
            row_labels.append(label)
            lines.append('%s: %s' % (label, geos_db(text)))
        btn_labels.append(row_labels)
    lines.append('button_table:')
    for row_labels in btn_labels:
        lines.append(' dw ' + ','.join(row_labels))

    out_path = os.path.join(ROOT, 'strings.inc')
    with open(out_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines) + '\n')
    print('Texte: %d -> %s' % (len(STRINGS), out_path))


if __name__ == '__main__':
    main()
