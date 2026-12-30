; Automatisch erzeugt von tools/gen_strings.py - nicht von Hand aendern.
width_caps:
 db 67,67,72,72,61,56,72,72,33,39,67,61,89
 db 72,72,56,72,67,67,61,72,67,94,67,67,61
width_lower:
 db 56,56,50,56,56,28,56,56,28,28,50,28,83
 db 56,56,56,56,33,50,28,56,50,72,50,50,50
str_backbuch: db "Backbuch",0
str_title_list: db "Rezepte",0
str_title_shop: db "Einkaufsliste",0
str_title_pick: db "Zutaten w",0x8a,"hlen",0
str_title_edit: db "Rezept ",0x8a,"ndern",0
str_title_new: db "Neues Rezept",0
str_err_edit_dirty: db "Erst speichern oder abbrechen.",0
str_menu_only_list: db 0x85,"ffnen geht nur in der Rezeptliste.",0
str_menu_edit_where: db 0x80,"ndern geht in der Liste oder im Rezept.",0
str_menu_delete_where: db "L",0x9a,"schen geht in der Liste oder im Rezept.",0
str_menu_wrong: db "Das geht in dieser Ansicht nicht.",0
str_info_version: db "Version 1.4.2 f",0x9f,"r GeoWorks Ensemble 1.*",0
str_info_line1: db "42 Rezepte: Kuchen, Torten, Pl",0x8a,"tzchen,",0
str_info_line2: db "Kekse, Pfefferkuchen und mehr.",0
str_info_line3: db "Einkaufsliste mit Druckdatei, eigene Rezepte",0
str_info_line4: db "wachsen in DOCUMENT\BACKBUCH\BACKBUCH.DAT.",0
str_info_line5: db "Hilfe: Men",0x9f," Hilfe oder Taste F1.",0
str_info_copy: db "2026 ",0xa9," by M",0x9a,"llerjaner",0
str_info_author: db "Johannes M",0x9a,"ller, Syhra",0
; KI-Zeile der Infobox, Wortlaut exakt wie von Johannes vorgegeben.
str_info_ki: db "Programmiert mit Hilfe von KI (Muse, ChatGPT und Claude)",0
str_own_mark: db "(eigen)",0
str_box_empty: db "[ ] ",0
str_box_checked: db "[x] ",0
str_btn_yes: db "Ja",0
str_btn_no: db "Nein",0
str_empty: db 0
str_head_ing: db "Zutaten",0
str_head_steps: db "Anleitung",0
str_search_label: db "Suche: ",0
str_shop_label: db "Neu: ",0
str_no_recipes: db "Keine Rezepte in dieser Kategorie.",0
str_no_own1: db "Noch keine eigenen Rezepte.",0
str_no_own2: db "Mit ",34,"Neu",34," das erste anlegen.",0
str_no_hits: db "Keine Treffer - Suche ",0x8a,"ndern oder Esc.",0
str_no_selection: db "Bitte erst ein Rezept ausw",0x8a,"hlen.",0
str_err_recipe: db "Rezept konnte nicht geladen werden.",0
str_err_data: db "Eingebaute Rezeptdaten sind besch",0x8a,"digt.",0
str_own_corrupt: db "BACKBUCH.DAT ist besch",0x8a,"digt - eigene Rezepte nicht geladen.",0
str_shop_corrupt: db "EINKAUF.DAT ist besch",0x8a,"digt - Liste nicht geladen.",0
str_err_mem: db "Kein Speicher f",0x9f,"r die Puffer.",0
str_err_no_ing: db "Keine Zutaten in diesem Rezept gefunden.",0
str_shop_empty1: db "Die Einkaufsliste ist leer.",0
str_shop_empty2: db "Zutaten aus einem Rezept ",0x9f,"bernehmen oder unten eintippen.",0
str_pick_hint: db "F",0x9f,"r:  ",0
str_pick_many: db "Nur die ersten 40 Zutaten werden gezeigt.",0
str_pick_none: db "Keine Zutat gew",0x8a,"hlt - erst abhaken.",0
str_taken1: db 0
str_taken2: db " Zutaten in die Einkaufsliste ",0x9f,"bernommen",0
str_taken3: db ", davon ",0
str_taken4: db " zusammengez",0x8a,"hlt",0
str_taken_full: db ", ",0
str_taken_full2: db " passten nicht mehr (Liste voll)",0
str_shop_added: db "Eintrag aufgenommen.",0
str_shop_merged: db "Menge zum vorhandenen Eintrag addiert.",0
str_shop_full: db "Einkaufsliste ist voll (128 Eintr",0x8a,"ge).",0
str_shop_input_empty: db "Bitte erst einen Eintrag eintippen.",0
str_shop_deleted: db "Eintrag gel",0x9a,"scht.",0
str_shop_cleared: db "Einkaufsliste geleert.",0
str_shop_already_empty: db "Die Einkaufsliste ist schon leer.",0
str_cleanup1: db 0
str_cleanup2: db " abgehakte Eintr",0x8a,"ge entfernt.",0
str_cleanup_none: db "Nichts abgehakt - nichts zu entfernen.",0
str_ask_delete: db "Eigenes Rezept wirklich l",0x9a,"schen? Eingabe=Ja, Esc=Nein",0
str_ask_clear: db "Ganze Einkaufsliste leeren? Eingabe=Ja, Esc=Nein",0
str_ask_discard: db 0x80,"nderungen verwerfen? Eingabe=Ja, Esc=Nein",0
str_builtin_nodelete: db "Eingebaute Rezepte k",0x9a,"nnen nicht gel",0x9a,"scht werden.",0
str_builtin_noedit: db "Eingebaute Rezepte k",0x9a,"nnen nicht ge",0x8a,"ndert werden.",0
str_deleted_own: db "Eigenes Rezept gel",0x9a,"scht.",0
str_ed_cat: db "Kategorie (Pfeile links/rechts oder Leertaste)",0
str_ed_title: db "Titel",0
str_ed_meta1: db "Portionen und Zeit",0
str_ed_meta2: db "Form, Temperatur, Backzeit",0
str_ed_ing: db "Zutaten (eine je Zeile, Eingabe = neue Zeile)",0
str_ed_step: db "Anleitung (ein Schritt je Zeile)",0
str_cat_left: db "< ",0
str_cat_right: db " >",0
str_edit_new_hint: db "Titel eintippen, Tab = n",0x8a,"chstes Feld, dann Speichern.",0
str_field_full: db "Feld ist voll.",0
str_need_title: db "Bitte einen Titel eintragen.",0
str_need_ing: db "Bitte Zutaten eintragen (eine je Zeile).",0
str_need_step: db "Bitte die Anleitung eintragen (ein Schritt je Zeile).",0
str_recipe_too_long: db "Rezept ist zu lang (max. etwa 3500 Zeichen).",0
str_own_full: db "Kein Platz mehr f",0x9f,"r eigene Rezepte (Datei voll).",0
str_own_full_count: db "H",0x9a,"chstens 40 eigene Rezepte m",0x9a,"glich.",0
str_saved1: db "Gespeichert. Eigene Rezepte: ",0
str_saved2: db " (BACKBUCH.DAT)",0
str_err_save_own: db "Speichern fehlgeschlagen - Datentr",0x8a,"ger pr",0x9f,"fen!",0
str_err_save_shop: db "Einkaufsliste konnte nicht gespeichert werden!",0
str_own_backup: db "Alte besch",0x8a,"digte Datei als BACKBUCH.SIK gesichert.",0
str_meta1_default: db "Portionen: - | Zeit: -",0
str_meta2_default: db "Form: - | Temperatur: - | Backzeit: -",0
str_nl: db 10,0
str_section_ing: db "#Zutaten",10,0
str_section_step: db "#Anleitung",10,0
str_file_own_dat: db "BACKBUCH.DAT",0
str_file_own_new: db "BACKBUCH.NEW",0
str_file_own_sik: db "BACKBUCH.SIK",0
str_file_shop_dat: db "EINKAUF.DAT",0
str_file_shop_new: db "EINKAUF.NEW",0
str_file_shop_sik: db "EINKAUF.SIK",0
str_file_print: db "EINKAUF.TXT",0
str_print_saved: db "Gespeichert: DOCUMENT\BACKBUCH\EINKAUF.TXT",0
str_err_print: db "Druckdatei konnte nicht geschrieben werden!",0
str_txt_title: db "Einkaufsliste vom ",0
str_txt_blank: db 0
str_txt_footer: db "Erstellt mit Backbuch f",0x9f,"r GeoWorks 1",0
cat_name_0: db "Kuchen",0
cat_name_1: db "Torten",0
cat_name_2: db "Pl",0x8a,"tzchen",0
cat_name_3: db "Kekse",0
cat_name_4: db "Pfefferkuchen",0
cat_name_5: db "Muffins & Blechkuchen",0
cat_name_6: db "Brot & Br",0x9a,"tchen",0
cat_names:
 dw cat_name_0
 dw cat_name_1
 dw cat_name_2
 dw cat_name_3
 dw cat_name_4
 dw cat_name_5
 dw cat_name_6
cat_filter_0: db "Alle",0
cat_filter_1: db "Kuchen",0
cat_filter_2: db "Torten",0
cat_filter_3: db "Pl",0x8a,"tzchen",0
cat_filter_4: db "Kekse",0
cat_filter_5: db "Pfefferkuchen",0
cat_filter_6: db "Muffins & Blechkuchen",0
cat_filter_7: db "Brot & Br",0x9a,"tchen",0
cat_filter_8: db "Eigene",0
cat_filter_names:
 dw cat_filter_0
 dw cat_filter_1
 dw cat_filter_2
 dw cat_filter_3
 dw cat_filter_4
 dw cat_filter_5
 dw cat_filter_6
 dw cat_filter_7
 dw cat_filter_8
factor_label_0: db "Menge: 1/2",0
factor_label_1: db "Menge: 1x",0
factor_label_2: db "Menge: 2x",0
factor_labels:
 dw factor_label_0
 dw factor_label_1
 dw factor_label_2
mode_hint_0: db "Kategorie links, Rezept anklicken (2x ",0x9a,"ffnet), Suche tippen.",0
mode_hint_1: db "Pfeile/Bild bl",0x8a,"ttern, Eingabe = Zutaten w",0x8a,"hlen, Esc zur",0x9f,"ck.",0
mode_hint_2: db "Leertaste hakt ab, Eintrag unten eintippen, Eingabe nimmt auf.",0
mode_hint_3: db "Anklicken oder Leertaste w",0x8a,"hlt ab, dann ",0x86,"bernehmen.",0
mode_hint_4: db "Tab = n",0x8a,"chstes Feld, Eingabe = neue Zeile, Speichern nicht vergessen.",0
mode_hints:
 dw mode_hint_0
 dw mode_hint_1
 dw mode_hint_2
 dw mode_hint_3
 dw mode_hint_4
field_hint_0: db 0
field_hint_1: db "Links/rechts: voriges/n",0x8a,"chstes Rezept.",0
field_hint_2: db "Druckdatei schreibt EINKAUF.TXT zum ",0x85,"ffnen und Drucken.",0
field_hint_3: db "Menge halb/einfach/doppelt ist w",0x8a,"hlbar.",0
field_hint_4: db "Eigene Rezepte wachsen in BACKBUCH.DAT mit.",0
field_hints:
 dw field_hint_0
 dw field_hint_1
 dw field_hint_2
 dw field_hint_3
 dw field_hint_4
unit_name_0: db "g",0
unit_name_1: db "kg",0
unit_name_2: db "mg",0
unit_name_3: db "ml",0
unit_name_4: db "l",0
unit_name_5: db "EL",0
unit_name_6: db "TL",0
unit_name_7: db "Prise",0
unit_name_8: db "Prisen",0
unit_name_9: db "P",0x8a,"ckchen",0
unit_name_10: db "St",0x9f,"ck",0
unit_name_11: db "Dose",0
unit_name_12: db "Dosen",0
unit_name_13: db "Becher",0
unit_name_14: db "Bund",0
unit_name_15: db "Zehe",0
unit_name_16: db "Zehen",0
unit_name_17: db "Scheibe",0
unit_name_18: db "Scheiben",0
unit_name_19: db "Tasse",0
unit_name_20: db "Tassen",0
unit_name_21: db "Glas",0
unit_name_22: db "Tropfen",0
unit_name_23: db "Blatt",0
unit_name_24: db "Bl",0x8a,"tter",0
unit_name_25: db "Packung",0
unit_name_26: db "W",0x9f,"rfel",0
unit_name_27: db "Messerspitze",0
unit_name_28: db "Handvoll",0
unit_name_29: db "Zweig",0
unit_name_30: db "Zweige",0
unit_name_31: db "Stange",0
unit_name_32: db "Stangen",0
unit_name_33: db "Kopf",0
unit_name_34: db "Knolle",0
unit_name_35: db "Tafel",0
unit_name_36: db "Riegel",0
unit_name_37: db "Flasche",0
unit_name_38: db "Tube",0
unit_name_39: db "Karton",0
unit_name_40: db "Netz",0
unit_name_41: db "Schale",0
unit_name_42: db "Topf",0
unit_names:
 dw unit_name_0
 dw unit_name_1
 dw unit_name_2
 dw unit_name_3
 dw unit_name_4
 dw unit_name_5
 dw unit_name_6
 dw unit_name_7
 dw unit_name_8
 dw unit_name_9
 dw unit_name_10
 dw unit_name_11
 dw unit_name_12
 dw unit_name_13
 dw unit_name_14
 dw unit_name_15
 dw unit_name_16
 dw unit_name_17
 dw unit_name_18
 dw unit_name_19
 dw unit_name_20
 dw unit_name_21
 dw unit_name_22
 dw unit_name_23
 dw unit_name_24
 dw unit_name_25
 dw unit_name_26
 dw unit_name_27
 dw unit_name_28
 dw unit_name_29
 dw unit_name_30
 dw unit_name_31
 dw unit_name_32
 dw unit_name_33
 dw unit_name_34
 dw unit_name_35
 dw unit_name_36
 dw unit_name_37
 dw unit_name_38
 dw unit_name_39
 dw unit_name_40
 dw unit_name_41
 dw unit_name_42
UNIT_COUNT equ 43
base_dir_0: db "C:\GEOWORKS\DOCUMENT\BACKBUCH",0
base_dir_1: db "D:\GEOWORKS\DOCUMENT\BACKBUCH",0
base_dir_2: db "\GEOWORKS\DOCUMENT\BACKBUCH",0
base_dir_3: db "DOCUMENT\BACKBUCH",0
base_dir_4: db "BACKBUCH",0
base_dir_5: db 0
base_dirs:
 dw base_dir_0
 dw base_dir_1
 dw base_dir_2
 dw base_dir_3
 dw base_dir_4
 dw base_dir_5
btn_0_0: db 0x85,"ffnen",0
btn_0_1: db "Einkauf",0
btn_0_2: db "Neu",0
btn_0_3: db 0x80,"ndern",0
btn_0_4: db "L",0x9a,"schen",0
btn_0_5: db "Hilfe",0
btn_1_0: db "Zur",0x9f,"ck",0
btn_1_1: db "Zutaten",0
btn_1_2: db "Einkauf",0
btn_1_3: db 0x80,"ndern",0
btn_1_4: db "Neu",0
btn_1_5: db "Hilfe",0
btn_2_0: db "Zur",0x9f,"ck",0
btn_2_1: db "Druckdatei",0
btn_2_2: db "Aufr",0x8a,"umen",0
btn_2_3: db "Leeren",0
btn_2_4: db "L",0x9a,"schen",0
btn_2_5: db "Hilfe",0
btn_3_0: db 0x86,"bernehmen",0
btn_3_1: db "Alle",0
btn_3_2: db "Keine",0
btn_3_3: db "Menge: 1x",0
btn_3_4: db "Zur",0x9f,"ck",0
btn_3_5: db "Einkauf",0
btn_4_0: db "Speichern",0
btn_4_1: db "Kategorie",0
btn_4_2: db "Weiter",0
btn_4_3: db "Leeren",0
btn_4_4: db "Abbrechen",0
btn_4_5: db "Hilfe",0
button_table:
 dw btn_0_0,btn_0_1,btn_0_2,btn_0_3,btn_0_4,btn_0_5
 dw btn_1_0,btn_1_1,btn_1_2,btn_1_3,btn_1_4,btn_1_5
 dw btn_2_0,btn_2_1,btn_2_2,btn_2_3,btn_2_4,btn_2_5
 dw btn_3_0,btn_3_1,btn_3_2,btn_3_3,btn_3_4,btn_3_5
 dw btn_4_0,btn_4_1,btn_4_2,btn_4_3,btn_4_4,btn_4_5
