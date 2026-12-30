; SPDX-License-Identifier: MIT
; Backbuch 1.4.2 fuer GeoWorks Ensemble 1.2 (pcgeos-1-sdk-v2)
; 1.4.2: Bildschirmfuellend/randfuellend wie Kochbuch 1.4.3:
; Haupt-View Expand-Bevorzugung 0x8000 (Uki-Muster, Feld
; 0x2A=7) statt fest 640x460, feste grosse Dokumentgrenzen
; 10000x10000 statt Rueckkopplung mit der sichtbaren Groesse,
; Knopfleiste Expand-Breite (alles tools/postbuild.pl bzw.
; draw_all unten). Ab 920x540 Ansicht Berkeley 18 statt
; 14 Punkt (groesste Bitmap-Stufe, wie Kochbuch 1.4.2);
; Kategoriespalte (kalibriertes Mindestmass), Rezept-,
; Editor- und Zaehler-Spalten rechnen schon aus ST_W und
; wandern damit ans rechte Fensterende. Titel/Rezepttitel/
; Zwischenkopf bei 18 Punkt gedeckelt (Berkeley endet dort).
; Kleine Fenster und Startansicht unveraendert wie 1.4.1,
; Infobox unveraendert, nur Version 1.4.2.
; Rezeptbuch mit 42 eingebauten Rezepten (Kuchen, Torten, Plaetzchen,
; Kekse, Pfefferkuchen, Muffins/Blechkuchen, Brot/Broetchen),
; Einkaufsliste mit Druckdatei und eigenen Rezepten, die in einer
; mitwachsenden Datendatei gespeichert werden.
;
; Aufbau (wie die Schwester-App GeoBibel, Johannes' Standard):
; - Alle Texte zeichnet die GeoWorks-Systemschrift Berkeley
;   (Font-ID 0202h) ueber GrSetFont/GrSetTextColor/GrDrawText.
;   Umlaute als GEOS-Bytes (MacRoman: ae=8Ah oe=9Ah ue=9Fh Ae=80h
;   Oe=85h Ue=86h sz=A7h, Grad=A1h).
; - Eingebaute Rezepte: ein LZ77-Strom im Codesegment (rezepte.inc,
;   erzeugt von tools/gen_rezepte.py), beim Start in einen eigenen
;   Puffer entpackt und per Laenge+CRC16 geprueft.
; - Eigene Rezepte: GEOWORKS\DOCUMENT\BACKBUCH\BACKBUCH.DAT,
;   Einkaufsliste: EINKAUF.DAT daneben, Druckdatei: EINKAUF.TXT.
;   Die App selbst gehoert nach WORLD. Dateizugriff nur ueber
;   DOS INT 21h (wie GeoBibel: GEOS-FileOpen erzeugte auf Johannes'
;   System einen Systemdialog, FileRead/FilePos stuerzten ab).
;   Geschrieben wird ueber eine .NEW-Datei mit anschliessendem
;   Loeschen+Umbenennen, damit ein Fehler nie die alte Datei
;   zerstoert. Kein Seek: Dateien werden am Stueck gelesen.
; - Puffer per MemAlloc, fest+gesperrt, nie entsperrt (Segmente
;   bleiben fuer die Lebensdauer der App gueltig). Die ersten
;   4 KB jedes Blocks bleiben frei (Blockkopf, siehe GeoBibel).
; - Version 1.1: echtes Datei-Menue, Hilfe-Menue mit echtem
;   GenTextDisplay-Hilfedialog (F1), Info-Dialog (GenSummons)
;   und echte Rollbalken der Oberflaeche. Version 1.2: Infobox
;   wie PDF-Betrachter/Kochbuch (Logo, ESC, OK), Info im
;   Datei-Menue und alle Knoepfe als echte GenTrigger-Leiste
;   unter der View statt selbst gezeichneter Rechtecke. Die App
;   meldet der View ihre Dokumentgroesse (Nachricht 421Fh) und
;   liest die sichtbare Ecke (Origin) bei jedem Zeichnen zurueck,
;   damit Rollbalken, Bild auf/ab und Mausrad-artiges Blaettern
;   der View den Inhalt verschieben. Tastatur/Menue/Knoepfe
;   setzen dagegen das KEEP-Zeichen: dann gilt die Auswahl als
;   Mass und die View wird per Origin-Nachricht (4212h, Kandidat
;   aus der FreeGEOS-Reihenfolge, in Basebox zu beweisen) auf die
;   gewuenschte erste Zeile gesetzt. Menuepunkte, Hilfe und Info
;   baut tools/postbuild.pl in die Oberflaeche ein (Chunks:
;   View 28h, Hilfe 54h, Info 7Eh, OK 8Ah, Menue-Sender 32h..4Ah
;   und 78h, Knopfleiste 94h mit Knoepfen 9Ah..AEh); alle
;   Trigger senden Nachricht 0C10h mit dem Sender-Chunk in DX
;   an den Prozess (menu_action). Die Knopfleiste hat feste
;   Beschriftungen (Zurueck/Oeffnen/Zutaten/Einkauf/Neu/
;   Aendern/Loeschen/Hilfe, act_bar), weil ein Beschriftungs-
;   wechsel per MSG_GEN_USE_VIS_MONIKER in GeoWorks 1 nicht
;   belegt moeglich ist (Kochbuch 1.2 in Basebox geprueft);
;   modus-spezifische Aktionen stehen im Backbuch-Menue.
;   Version 1.3: Inhaltsschrift eine Stufe kleiner (Johannes:
;   "die Schrift ist etwas zu gross"), Infobox unveraendert.
;   Version 1.4.1: KI-Zeile in der Infobox (sonst wie 1.4).
;   Version 1.4: Kategoriespalte aus der kalibrierten echten
;   Berkeley-Breite der laengsten Kategorie ("Muffins &
;   Blechkuchen") abgeleitet statt fester 30%-Spalte, und
;   "Eigene (n)" als eine Zeile gezeichnet (Johannes: beim
;   Start ging die Kategorie ueber die Trennlinie und die
;   Klammern bei "Eigene (0)" uebereinander). Keine
;   Funktionsaenderung, Schriftgroessen unveraendert.
;   Ergaenzung vor dem 1.4-Upload: dieselbe Korrektur fuer
;   alle mehrteilig gezeichneten Texte (Editor-Zaehler
;   "(0/63)", Kaestchen+Text, Suche/Neu+Cursor, Kategorie+
;   "(eigen)", Titel+"(eigen)", "Fuer:"+Titel, Editor-
;   Kategorie "< ... >" und Cursor nach Feldtext): der
;   Cursorvorschub in text_str/text_buf/text_char wird
;   kalibriert (calib_width), statt die zu kleine
;   Schaetzbreite zu benutzen. Auch die Breitenvergleiche
;   (Titel rechts, Rezepttitel, Kuerzungen in Zutatenwahl
;   und Editor) und die Umbruch-Kapazitaet rechnen jetzt
;   mit der kalibrierten echten Berkeley-Breite.
; - Kein Poll-Tick: Neuzeichnung nur bei Expose und Bedienung,
;   daher kein Flackern. Tastatur-Entprellung wie GeoBibel:
;   Loslassen ueber DL Bit0 ignorieren, Funktionstasten 0,35 s,
;   Satzzeichen 0,15 s, Buchstaben/Ziffern nie (Doppelbuchstaben).
;
; Zielprofil des SDK: Ensemble 1.2, Kernel 622.3, UI 693.0, CPU 8086.
; Kernel-Ordinale: 0 MemAlloc, 150 GeodeGetResourceHandle,
; 169 ObjMessage, 211/212 GrCreateState/GrDestroyState,
; 330 GrDrawText, 336 GrFillRect, 355 GrSetAreaColor,
; 359 GrSetTextColor, 366 GrSetFont, 440 GrGetWinBounds,
; 446/447 GrBegin/EndUpdate, 489 ObjCallSuperNoLock.
%include "ensemble12.inc"

%define PROCESS_CLASS   0x40
%define FONT_BERKELEY   0x0202

; Farben (Palettenindizes)
%define COL_BLACK 0
%define COL_GREEN 2
%define COL_RED   4
%define COL_BROWN 6
%define COL_GREY  7
%define COL_DGREY 8
%define COL_HRED  12
%define COL_HILITE 14
%define COL_WHITE 15

; Modi (Ansichten)
%define MODE_LIST   0
%define MODE_RECIPE 1
%define MODE_SHOP   2
%define MODE_PICK   3
%define MODE_EDIT   4
; Kein MODE_HELP mehr: die Hilfe ist seit 1.1 ein echter
; Hilfedialog der Oberflaeche (goto_help), kein eigener Modus.
; Darum haben button_table/mode_hints/field_hints nur noch
; fuenf Zeilen (Modi 0..4), Indizierung bleibt Modus*6 bzw. *2.

; Chunks in der Oberflaechen-Ressource 3 (tools/postbuild.pl)
%define CHUNK_VIEW  0x28        ; Haupt-View mit echten Rollbalken
%define CHUNK_HELP  0x54        ; Hilfedialog (GenTextDisplay)
%define CHUNK_INFO  0x7e        ; Info-Dialog (GenSummons)
%define BTN0        0x9a        ; acht echte Knoepfe 9Ah,9Eh,..BAh

; Hauptpuffer (MemAlloc, 0xB000 Byte). Erste 4 KB frei.
%define BUF_CUR    0x1000       ; aktuelles Rezept, Klartext (5 KB)
%define CUR_MAX    0x1400
%define BUF_OWN    0x2400       ; eigene Rezepte, Datensaetze (16 KB)
%define OWN_MAX    0x4000
%define BUF_SHOP   0x6400       ; Einkauf: 128 Eintraege a 64 Byte
%define SHOP_MAX   128
%define SHOP_ITEM  64
%define BUF_PICK   0x8400       ; Zutatenwahl: 40 Eintraege a 6 Byte
%define PICK_MAX   40
%define BUF_EDIT   0x8800       ; Editorfelder (4 KB)
%define ED_TITLE   0x8800       ; 64 Byte
%define ED_META1   0x8840       ; 96 Byte
%define ED_META2   0x88a0       ; 128 Byte
%define ED_ING     0x8920       ; 1216 Byte
%define ED_STEP    0x8de0       ; 2080 Byte
%define ED_END     0x9600
%define BUF_SCR    0x9800       ; Arbeitsbereich
%define SCR_SEARCH 0x9800       ; Suchtext (64)
%define SCR_SHOPIN 0x9840       ; neuer Einkaufseintrag (64)
%define SCR_STATUS 0x9880       ; Statustext (128)
%define SCR_LINE   0x9900       ; Zeilenpuffer (512)
%define SCR_LINE2  0x9b00       ; zweiter Zeilenpuffer (256)
%define SCR_IDS    0x9c00       ; gefilterte Rezept-IDs (128 Worte)
%define SCR_PATH   0x9d00       ; Dateipfad (128)
%define SCR_PATH2  0x9d80       ; zweiter Pfad (128)
%define SCR_HDR    0x9e00       ; Dateikopf (32)
%define SCR_NORM   0x9e20       ; normalisierter Text (1536)
%define SCR_QNORM  0xa420       ; normalisierte Suche (128)
; Neuer Zustand ab 0A500h (DGROUP ist voll, Methodentabelle
; 52h+6*Methoden muss <= 88h bleiben, darum nur eine neue
; Methode 0C10h). Zugriff immer ueber ES=[ST_BUFSEG] mit
; push/pop (state_read/state_write), Segment nie cachen.
%define BUF_STATE  0xa500
%define BS_DOCW    0            ; dw zuletzt gemeldete Dokumentbreite
%define BS_DOCH    2            ; dw zuletzt gemeldete Dokumenthoehe
%define BS_DOCMODE 4            ; dw Modus der letzten Dokumentgroesse
%define BS_INFO    6            ; dw 1 = Info-Dialog offen
%define BS_KEEP    8            ; dw 1 = Auswahl gilt, Origin setzen
%define BS_FRAC    10           ; dw Restpixel Origin / Zeilenhoehe
%define BS_DRAWING 12           ; dw 1 = draw_all laeuft (Wiedereintritt)
%define BS_LASTORGY 14          ; dw Origin-y des letzten Zeichnens
%define BS_NEEDFULL 16          ; dw 1 = nach Expose Vollbild neu zeichnen
%define ALLOC_SIZE 0xb000
; Rezeptpuffer: entpackter Strom ab Offset 0x1000
%define REC_BUF_OFF 0x1000
%define REC_ALLOC   0xe100
%define OWN_COUNT_MAX 40
%define OWN_TEXT_MAX  3500

; Zustand im DGROUP (256 Byte, Arbeitsbereich ab 88h)
%define ST_WIN      0x88        ; dw Fensterhandle
%define ST_GSTATE   0x8a        ; dw GState
%define ST_W        0x8c        ; dw Fensterbreite
%define ST_H        0x8e        ; dw Fensterhoehe
%define ST_MAGIC    0x90        ; db 0A5h = initialisiert
%define ST_MODE     0x91        ; db MODE_*
; 0x92 frei (Knopf-Beschriftung ist fest, Kochbuch-Muster)
%define ST_CATF     0x93        ; db Kategoriefilter 0=Alle 1..7 8=Eigene
%define ST_FSIZE    0x94        ; db Berkeley-Punktgroesse aktuell
%define ST_BODYFS   0x95        ; db Berkeley-Punktgroesse Text
%define ST_TCOL     0x96        ; db Textfarbe
%define ST_STATUSCOL 0x97       ; db Statusfarbe
%define ST_TX       0x98        ; dw Textcursor x
%define ST_TY       0x9a        ; dw Textcursor y
%define ST_BUFSEG   0x9c        ; dw Hauptpuffer-Segment
%define ST_ORGX     0x9e        ; dw Zeichenursprung x (Handle-Platz, s. init)
%define ST_RECSEG   0xa0        ; dw Rezeptpuffer-Segment
%define ST_ORGY     0xa2        ; dw Zeichenursprung y
%define ST_LASTKEY  0xa4        ; db letzte Taste (Entprellung)
%define ST_DATOK    0xa5        ; db 0=ok 2=Speicher 3=Rezeptdaten defekt
%define ST_LASTKEY_CS 0xa6      ; dd Zeitpunkt letzte Taste
%define ST_LISTSEL  0xaa        ; dw Auswahl in Rezeptliste
%define ST_LISTTOP  0xac        ; dw oberster Listeneintrag
%define ST_LISTCOUNT 0xae       ; dw Eintraege in gefilterter Liste
%define ST_CURID    0xb0        ; dw aktuelles Rezept (0..41, 100+ eigen)
%define ST_SCROLL   0xb2        ; dw Rezeptansicht: erste Zeile
%define ST_PAGELINES 0xb4       ; dw sichtbare Zeilen Rezeptansicht
%define ST_TOTALLINES 0xb6      ; dw Zeilen gesamt Rezeptansicht
%define ST_SHOPCOUNT 0xb8       ; dw Einkaufseintraege
%define ST_SHOPSEL  0xba        ; dw Auswahl Einkauf
%define ST_SHOPTOP  0xbc        ; dw oberster Einkaufseintrag
%define ST_PICKCOUNT 0xbe       ; db Zutaten in Auswahl
%define ST_PICKSEL  0xbf        ; db Auswahl Zutaten
%define ST_PICKTOP  0xc0        ; db oberste Zutat
%define ST_FACTOR   0xc1        ; db 0=halb 1=einfach 2=doppelt
%define ST_EDITFIELD 0xc2       ; db Editorfeld 0..5
%define ST_EDITCAT  0xc3        ; db Kategorie im Editor 0..6
%define ST_EDITOWN  0xc4        ; dw eigenes Rezept im Editor, 0FFFFh=neu
%define ST_EDITDIRTY 0xc6       ; db 1=ungespeicherte Aenderungen
%define ST_OWNCOUNT 0xc7        ; db eigene Rezepte
%define ST_OWNBYTES 0xc8        ; dw belegte Byte in BUF_OWN
%define ST_OWNSTATE 0xca        ; db 0=ok 1=noch keine Datei 2=beschaedigt 3=zu gross
%define ST_SHOPSTATE 0xcb       ; db wie ST_OWNSTATE fuer EINKAUF.DAT
%define ST_PATHIDX  0xcc        ; db bekannter Datenordner, 0FFh=unbekannt
%define ST_CONFIRM  0xcd        ; db Rueckfrage: 0=keine 1=eigenes loeschen 2=Liste leeren 3=Editor verwerfen
%define ST_SEARCHLEN 0xce       ; db Laenge Suchtext
%define ST_SHOPINLEN 0xcf       ; db Laenge neuer Eintrag
%define ST_CURCAT   0xd0        ; db Kategorie aktuelles Rezept
%define ST_CURLEN   0xd1        ; dw Laenge aktueller Rezepttext (Alias d1/d2)
%define ST_T1       0xd3        ; dw Arbeitsvariablen
%define ST_T2       0xd5
%define ST_T3       0xd7
%define ST_T4       0xd9
%define ST_WV_PTR   0xdb        ; dw Umbruch: Textanfang (im Hauptpuffer)
%define ST_WV_LEN   0xdd        ; dw Umbruch: Laenge
%define ST_WV_X     0xdf        ; dw Umbruch: x
%define ST_WV_Y     0xe1        ; dw Umbruch: y
%define ST_WV_CAP   0xe3        ; dw Umbruch: Kapazitaet Prozent
%define ST_WV_MAX   0xe5        ; db Umbruch: max. zeichnen
%define ST_WV_DRAW  0xe6        ; db Umbruch: 1=zeichnen
%define ST_WV_SKIP  0xe7        ; dw Umbruch: Zeilen ueberspringen
%define ST_LH       0xe9        ; dw Zeilenhoehe
%define ST_TEXTY    0xeb        ; dw Oberkante Inhalt
%define ST_TEXTBOT  0xed        ; dw Unterkante Inhalt
; 0xef frei (frueher Schaltflaechenbreite der gezeichneten Knoepfe)
%define ST_TXSEG    0xf1        ; dw Segment fuer text_buf
%define ST_ROWS     0xf3        ; dw sichtbare Listenzeilen
%define ST_CATW     0xf5        ; dw Breite Kategoriespalte
; 0xf7 frei (frueher erste Hilfezeile)
%define ST_QTY_LO   0xf9        ; dw Menge in Tausendsteln, low
%define ST_QTY_HI   0xfb        ; dw Menge high
%define ST_FILEHANDLE 0xfd      ; dw DOS-Dateihandle
%define ST_TMPB     0xff        ; db Arbeitsbyte

G1_METHOD 0x0a01, app_open
G1_METHOD 0x0a03, app_close
G1_METHOD 0x0004, meta_attach
G1_METHOD 0x0049, view_exposed
G1_METHOD 0x0057, view_closed
G1_METHOD 0x007b, kbd_char
G1_METHOD 0x00c3, start_select
G1_METHOD 0x0b00, dummy_tick
G1_METHOD 0x0c10, menu_action   ; Menue-Trigger, DX = Sender-Chunk

; ---------------------------------------------------------------- Lebenszyklus
app_open:
 push es
 pop ds
 push ax
 push cx
 push dx
 push bp
 push si
 push di
 cmp byte [ST_MAGIC],0xa5
 je .ready
 mov byte [ST_MAGIC],0xa5
 call init_state
.ready:
 pop di
 pop si
 pop bp
 pop dx
 pop cx
 pop ax
 mov di,PROCESS_CLASS
 KCALL 489                       ; ObjCallSuperNoLock
 retf

dummy_tick:
 retf

app_close:
 mov word [ST_WIN],0
 xor cx,cx
 retf

meta_attach:
 mov di,PROCESS_CLASS
 KCALL 489
 retf

view_closed:
 push es
 pop ds
 ; Auch die Info-View meldet ihr Schliessen hier. Gehoert die
 ; Nachricht zu ihr (Info-Zeichen gesetzt oder fremdes Fenster),
 ; bleibt das Hauptfenster gueltig, sonst waere redraw_full
 ; bis zum naechsten Expose wirkungslos.
 mov bx,BS_INFO
 call state_read
 test ax,ax
 jnz .info
 cmp word [ST_WIN],0
 je .main
 test cx,cx
 jz .main
 cmp cx,[ST_WIN]
 jne .super                      ; fremdes Fenster: Info-View
.main:
 mov word [ST_WIN],0
 jmp .super
.info:
 mov bx,BS_INFO
 xor ax,ax
 call state_write
.super:
 mov di,PROCESS_CLASS
 KCALL 489
 retf

view_exposed:
 push es
 pop ds
 ; Info-View erkennen: Info-Dialog offen, aber ein anderes
 ; Fenster als das Hauptfenster. Dann nur den Info-Inhalt in
 ; dieser View zeichnen und ST_WIN nicht ueberschreiben.
 cmp word [ST_WIN],0
 je .main
 cmp cx,[ST_WIN]
 je .main
 push cx
 mov bx,BS_INFO
 call state_read
 pop cx
 test ax,ax
 jz .main
 ; GState sichern: ein Expose kann verschachtelt eintreffen
 ; (set_origin_y als Aufruf), der aeussere Lauf braucht seinen
 ; GState danach unveraendert zurueck.
 push word [ST_GSTATE]
 mov di,cx
 KCALL 211                       ; GrCreateState -> DI
 mov [ST_GSTATE],di
 KCALL 446                       ; GrBeginUpdate
 call paint_info
 mov di,[ST_GSTATE]
 KCALL 447                       ; GrEndUpdate
 mov di,[ST_GSTATE]
 KCALL 212                       ; GrDestroyState
 pop word [ST_GSTATE]
 retf
.main:
 mov [ST_WIN],cx                 ; CX = Fensterhandle
 push word [ST_GSTATE]
 mov di,cx
 KCALL 211                       ; GrCreateState -> DI
 mov [ST_GSTATE],di
 KCALL 446                       ; GrBeginUpdate
 call draw_all
 mov di,[ST_GSTATE]
 KCALL 447                       ; GrEndUpdate
 mov di,[ST_GSTATE]
 KCALL 212                       ; GrDestroyState
 pop word [ST_GSTATE]
 push bx
 mov bx,BS_NEEDFULL
 call state_read
 test ax,ax
 jz .no_full
 mov bx,BS_NEEDFULL
 xor ax,ax
 call state_write
 pop bx
 call redraw_full
 retf
.no_full:
 pop bx
 retf

; Vollbild neu zeichnen (nur bei Expose/Bedienung, kein Tick)
redraw_full:
 push bx
 push cx
 push dx
 push si
 push di
 cmp word [ST_WIN],0
 je .done
 mov di,[ST_WIN]
 KCALL 211
 mov [ST_GSTATE],di
 ; Kein GrBeginUpdate: redraw_full muss die ganze sichtbare
 ; Flaeche malen, auch die festen Ueberlagerungen an ihrer
 ; neuen Dokumentposition (sonst bleiben Spuren der alten
 ; Position stehen, wenn die View per Rollbalken/Bild-Taste
 ; das Bild verschoben und nur den neuen Streifen als
 ; Update-Region gemeldet hat).
 call draw_all
 mov di,[ST_GSTATE]
 KCALL 212
.done:
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Anfangszustand, Puffer, Rezepte entpacken, eigene Daten laden
init_state:
 mov byte [ST_MODE],MODE_LIST
 mov byte [ST_CATF],0
 mov byte [ST_BODYFS],11
 mov byte [ST_FSIZE],11
 mov word [ST_W],640
 mov word [ST_H],460
 mov byte [ST_DATOK],0
 mov byte [ST_PATHIDX],0xff
 mov byte [ST_LASTKEY],0
 mov byte [ST_CONFIRM],0
 mov byte [ST_FACTOR],1
 mov byte [ST_OWNCOUNT],0
 mov word [ST_OWNBYTES],0
 mov byte [ST_OWNSTATE],1
 mov byte [ST_SHOPSTATE],1
 mov word [ST_SHOPCOUNT],0
 mov word [ST_SHOPSEL],0
 mov word [ST_SHOPTOP],0
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
 mov word [ST_SCROLL],0
 mov byte [ST_SEARCHLEN],0
 mov byte [ST_SHOPINLEN],0
 xor ax,ax
 mov [ST_LASTKEY_CS],ax
 mov [ST_LASTKEY_CS+2],ax
 ; Hauptpuffer: fest+gesperrt (CL=80h HF_FIXED, CH=C0h
 ; HAF_LOCK+HAF_ZERO_INIT), wird nie entsperrt.
 mov ax,ALLOC_SIZE
 mov cx,0xc080
 KCALL 0                         ; MemAlloc -> AX=Segment, BX=Handle
 jc .mem_err
 mov [ST_BUFSEG],ax
 mov word [ST_ORGX],0
 mov ax,REC_ALLOC
 mov cx,0xc080
 KCALL 0
 jc .mem_err
 mov [ST_RECSEG],ax
 mov word [ST_ORGY],0
 call status_clear
 ; Eingebaute Rezepte entpacken und pruefen, bevor etwas
 ; angezeigt wird (Laenge + CRC16 des Rohstroms).
 mov si,recipe_data
 mov di,REC_BUF_OFF
 mov cx,REC_COMP_LEN
 mov dx,REC_RAW_LEN
 call lz77_decompress_cs
 jc .data_err
 mov si,REC_BUF_OFF
 mov cx,REC_RAW_LEN
 mov ax,[ST_RECSEG]
 call crc16_seg
 cmp ax,REC_CRC
 jne .data_err
 ; Eigene Rezepte und Einkaufsliste laden (fehlende Datei ist
 ; normal: sie entsteht beim ersten Speichern).
 call load_own
 call load_shop
 call rebuild_list
 ; Beschaedigte Datendateien offen melden statt still leer
 ; zu zeigen; gesichert werden sie beim naechsten Speichern.
 cmp byte [ST_OWNSTATE],2
 je .own_corrupt
 cmp byte [ST_OWNSTATE],3
 je .own_corrupt
 cmp byte [ST_SHOPSTATE],2
 je .shop_corrupt
 ret
.own_corrupt:
 mov si,str_own_corrupt
 call set_error
 ret
.shop_corrupt:
 mov si,str_shop_corrupt
 call set_error
 ret
.mem_err:
 mov byte [ST_DATOK],2
 ret
.data_err:
 mov byte [ST_DATOK],3
 ret

; ------------------------------------------------- Zustand im Hauptpuffer
; DGROUP ist voll; neuer Zustand (Dokumentgroesse, Info, KEEP,
; Restpixel) liegt ab BUF_STATE im Hauptpuffer. Zugriff immer
; ueber ES=[ST_BUFSEG] mit push/pop, das Segment wird nie in
; einem Register gecacht, weil andere Routinen ES umsetzen.
; Ohne Hauptpuffer (Speicherfehler) lesen die Routinen 0 und
; schreiben nichts, statt ueber Segment 0 zu stolpern.
state_read:                       ; BX = BS_*-Offset -> AX = Wert
 push es
 cmp word [ST_BUFSEG],0
 je .none
 mov es,[ST_BUFSEG]
 mov ax,[es:BUF_STATE+bx]
 pop es
 ret
.none:
 xor ax,ax
 pop es
 ret

state_write:                      ; BX = BS_*-Offset, AX = Wert
 push es
 cmp word [ST_BUFSEG],0
 je .done
 mov es,[ST_BUFSEG]
 mov [es:BUF_STATE+bx],ax
.done:
 pop es
 ret

; KEEP-Zeichen setzen: Tastatur/Menue/Knopf hat die Auswahl
; bewegt, also gilt beim naechsten Zeichnen die Auswahl als
; Mass und der Origin wird auf die gewuenschte Zeile gesetzt,
; statt den Rollbalken-Stand zu uebernehmen.
keep_set:
 push ax
 push bx
 mov bx,BS_KEEP
 mov ax,1
 call state_write
 pop bx
 pop ax
 ret

; Nachricht an ein Oberflaechen-Objekt in Ressource 3 senden
; (Muster aus dem PDF-Betrachter, info.inc): AX = Nachricht,
; SI = Chunk. DI=80C0h heisst: als Aufruf zustellen und auf
; die Verarbeitung warten (fuer Dialoge oeffnen/schliessen).
ui_call:
 push bx
 push di
 push ax
 mov bx,3
 KCALL 150                       ; GeodeGetResourceHandle -> BX
 pop ax
 mov di,0x80c0
 KCALL 169                       ; ObjMessage (Aufruf)
 pop di
 pop bx
 ret

; Dokumentgroesse an die Haupt-View melden (Nachricht 421Fh,
; MSG_GEN_VIEW_SET_DOC_BOUNDS, belegt): CX = Breite, DX =
; Hoehe. Eingereiht (DI=0) statt Aufruf, damit die View nicht
; mitten im Zeichnen zurueckmeldet; die Reihenfolge mehrerer
; eingereihter Nachrichten bleibt erhalten.
view_docsize:
 push bx
 push cx
 push dx
 push si
 push di
 push cx
 push dx
 mov bx,3
 KCALL 150                       ; GeodeGetResourceHandle -> BX
 pop dx
 pop cx
 mov ax,0x421f
 mov si,CHUNK_VIEW
 xor di,di                       ; eingereiht
 KCALL 169                       ; ObjMessage
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Sichtbare Ecke der Haupt-View setzen: AX = Origin-y in
; Dokumentpixeln (x immer 0, es wird nur senkrecht geblaettert).
; Nachricht 4212h ist ein Kandidat fuer MSG_GEN_VIEW_SET_ORIGIN,
; aus der FreeGEOS-Reihenfolge abgeleitet (SET_DOC_BOUNDS 421Fh
; ist belegt); der Koordinator beweist sie in Basebox. Der
; PointDWord (x dword, y dword) liegt auf eigenem Stackrahmen,
; SS:BP zeigt darauf, DX = 8 Byte Parameter. BP des Aufrufers
; (Rahmen von draw_all) wird danach wiederhergestellt.
; Zustellung als Aufruf (DI=80C0h) wie bei den Dialogen, damit
; die neue Ecke sofort gilt; ST_ORGX/ST_ORGY werden vorher
; lokal gesetzt, falls die View gleich ein Expose meldet.
set_origin_y:
 push bx
 push cx
 push dx
 push si
 push di
 push bp
 mov [ST_ORGY],ax
 mov word [ST_ORGX],0
 push ax                         ; y merken (8086: kein push imm)
 mov bx,3
 KCALL 150                       ; GeodeGetResourceHandle -> BX
 pop cx                          ; CX = y
 xor ax,ax
 push ax                         ; y, oberes Wort
 push cx                         ; y, unteres Wort
 push ax                         ; x, oberes Wort
 push ax                         ; x, unteres Wort
 mov bp,sp                       ; SS:BP -> PointDWord
 mov ax,0x4212                   ; Kandidat SET_ORIGIN
 mov si,CHUNK_VIEW
 mov dx,8                        ; Parameterlaenge
 mov di,0x80c0                   ; Aufruf wie ui_call
 KCALL 169                       ; ObjMessage
 add sp,8
 pop bp
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------- Info-Dialog
; Inhalt der Info-View (420x270, GenSummons aus postbuild.pl)
; zeichnen wie PDF-Betrachter/Kochbuch: Titel, Version,
; JME-Logo, Beschreibung, Copyright, zentrierte Berkeley-Zeilen. Die
; Zeichenroutinen addieren ST_ORGX/ST_ORGY, darum werden die
; Werte der Haupt-View hier gesichert, auf die Ecke der
; Info-View gesetzt und danach wiederhergestellt; auch
; ST_W/ST_H/Schrift/Farbe bleiben fuer die Haupt-View heil.
paint_info:
 push bp
 mov bp,sp
 sub sp,16
 ; [bp-2]=ORGX, [bp-4]=ORGY, [bp-6]=W, [bp-8]=H der Haupt-View
 ; [bp-10]=Breite Info, [bp-12]=Hoehe Info
 push bx
 push cx
 push dx
 push si
 push di
 mov ax,[ST_ORGX]
 mov [bp-2],ax
 mov ax,[ST_ORGY]
 mov [bp-4],ax
 mov ax,[ST_W]
 mov [bp-6],ax
 mov ax,[ST_H]
 mov [bp-8],ax
 mov di,[ST_GSTATE]
 KCALL 440                       ; GrGetWinBounds -> AX,BX,CX,DX
 mov [ST_ORGX],ax                ; Ecke der Info-View
 mov [ST_ORGY],bx
 sub cx,ax
 sub dx,bx
 cmp cx,100
 jae .w_ok
 mov cx,420
.w_ok:
 cmp dx,100
 jae .h_ok
 mov dx,270
.h_ok:
 mov [bp-10],cx
 mov [bp-12],dx
 mov [ST_W],cx
 mov [ST_H],dx
 ; Grauer Grund wie die Dialoge der Oberflaeche (kein Rahmen,
 ; wie PDF-Betrachter/Kochbuch)
 mov al,COL_GREY
 call set_color
 xor ax,ax
 xor bx,bx
 mov cx,[bp-10]
 mov dx,[bp-12]
 call fill_rect
 ; Titel, Version, Logo, Beschreibung, Copyright - alles
 ; mittig, schwarz auf Dialoggrau, Berkeley (PDF-Muster)
 mov byte [ST_TCOL],COL_BLACK
 mov byte [ST_FSIZE],18
 mov si,str_backbuch
 mov ax,6
 call .line
 mov byte [ST_FSIZE],12
 mov si,str_info_version
 mov ax,34
 call .line
 ; JME-Logo 72x72 mittig, Oberkante y=56 (logo.inc exakt aus
 ; dem PDF-Betrachter uebernommen)
 mov ax,[bp-10]
 sub ax,72
 shr ax,1
 add ax,[ST_ORGX]
 mov bx,56
 add bx,[ST_ORGY]
 mov di,[ST_GSTATE]
 push ds
 push cs
 pop ds
 mov si,logo_bmp
 xor cx,cx
 xor dx,dx
 KCALL 326                       ; GrDrawBitmap DS:SI an AX,BX
 pop ds
 mov byte [ST_FSIZE],10
 mov si,str_info_line1
 mov ax,136
 call .line
 mov si,str_info_line2
 mov ax,150
 call .line
 mov si,str_info_line3
 mov ax,164
 call .line
 mov si,str_info_line4
 mov ax,178
 call .line
 mov si,str_info_line5
 mov ax,192
 call .line
 mov byte [ST_FSIZE],12
 mov si,str_info_copy
 mov ax,212
 call .line
 mov si,str_info_author
 mov ax,230
 call .line
 ; KI-Zeile unter dem Autor, 10 pt wie die Beschreibung: in 12 pt
 ; waere sie breiter als die 420-px-Box. Die Breiten-Schaetztabelle
 ; (width_caps/width_lower) unterschaetzt sie, darum fester Anfang:
 ; gemessene wirkliche Breite 342 px, ST_TX = (420-342)/2 = 39
 ; (Muster Kochbuch 1.4.1). Info-View dafuer 420x270 statt 420x252
 ; (tools/postbuild.pl), Abstand zum unteren Rand bleibt gleich.
 mov byte [ST_FSIZE],10
 mov si,str_info_ki
 mov word [ST_TX],39
 mov word [ST_TY],250
 call text_str
 ; Haupt-View-Werte wiederherstellen
 mov ax,[bp-2]
 mov [ST_ORGX],ax
 mov ax,[bp-4]
 mov [ST_ORGY],ax
 mov ax,[bp-6]
 mov [ST_W],ax
 mov ax,[bp-8]
 mov [ST_H],ax
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,16
 pop bp
 ret
.line:
 ; Eine Zeile zentriert: SI = Text, AX = y. Breite ueber die
 ; Berkeley-Tabelle (text_width_cs) bei aktueller Schrift.
 push si
 push ax
 call text_width_cs              ; AX = Breite, SI bleibt
 mov bx,[bp-10]
 sub bx,ax
 shr bx,1
 mov [ST_TX],bx
 pop ax
 mov [ST_TY],ax
 pop si
 call text_str
 ret

; LZ77 entpacken: Quelle DS:SI wird hier auf CS:SI gesetzt,
; Ziel ES:DI im Rezeptpuffer. CX=komp. Laenge, DX=Rohlaenge.
; Format wie GeoBibel. CF=1 bei fehlerhaftem Strom.
; Achtung: waehrend der Schleife ist DS=CS, Zustand nur ueber
; Stack (SS) ansprechen.
lz77_decompress_cs:
 push bp
 mov bp,sp
 push ax
 push bx
 push cx
 push dx
 push si
 push di
 push ds
 push es
 mov es,[ST_RECSEG]              ; noch DS=DGROUP
 mov ax,di
 add ax,dx
 push ax                         ; [bp-18] Zielende
 add cx,si
 push cx                         ; [bp-20] Quellenende
 mov ax,di
 push ax                         ; [bp-22] Zielanfang
 push cs
 pop ds                          ; ab hier DS=CS
.loop:
 cmp di,[bp-18]
 jae .done_ok
 cmp si,[bp-20]
 jae .err
 mov al,[si]
 inc si
 cmp al,128
 jae .match
 xor ah,ah
 inc ax                          ; Literal-Laenge 1..128
 mov cx,ax
 mov bx,[bp-18]
 sub bx,di
 cmp cx,bx
 ja .err
 mov bx,[bp-20]
 sub bx,si
 cmp cx,bx
 ja .err
.lit:
 mov al,[si]
 inc si
 mov [es:di],al
 inc di
 loop .lit
 jmp .loop
.match:
 cmp si,[bp-20]
 jae .err
 mov ah,al
 and al,0x0f
 xor bh,bh
 mov bl,al
 add bx,3                        ; BX = Match-Laenge
 mov al,ah
 shr al,1
 shr al,1
 shr al,1
 shr al,1
 and al,7
 mov ah,al
 mov al,[si]
 inc si
 inc ax                          ; AX = Offset 1..2048
 mov cx,di
 sub cx,ax
 jc .err
 cmp cx,[bp-22]
 jb .err                         ; Match vor Zielanfang
 mov cx,[bp-18]
 sub cx,di
 cmp bx,cx
 ja .err
 push si
 mov si,di
 sub si,ax
 mov cx,bx
.mcopy:
 mov al,[es:si]
 inc si
 mov [es:di],al
 inc di
 loop .mcopy
 pop si
 jmp .loop
.done_ok:
 add sp,6
 pop es
 pop ds
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 pop bp
 clc
 ret
.err:
 add sp,6
 pop es
 pop ds
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 pop bp
 stc
 ret

; CRC16-CCITT ueber AX:SI, CX Byte -> AX
crc16_seg:
 push bx
 push cx
 push dx
 push si
 push es
 mov es,ax
 mov ax,0xffff
 test cx,cx
 jz .done
.byte_loop:
 mov dh,[es:si]
 inc si
 xor ah,dh
 push cx
 mov cx,8
.bit_loop:
 shl ax,1
 jnc .no_poly
 xor ax,0x1021
.no_poly:
 loop .bit_loop
 pop cx
 loop .byte_loop
.done:
 pop es
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------------- Zeichenbasis
; Alle Zeichenroutinen: DS=DGROUP, BP/SI/DI bleiben erhalten (ausser
; dokumentierte Rueckgaben), AX/BX/CX/DX duerfen zerstoert werden.
set_color:                        ; AL = Palettenindex (Flaechenfarbe)
 push ax
 push bx
 push cx
 push dx
 push si
 push bp
 push di
 xor ah,ah
 mov di,[ST_GSTATE]
 KCALL 355                       ; GrSetAreaColor
 pop di
 pop bp
 pop si
 pop dx
 pop cx
 pop bx
 pop ax
 ret

fill_rect:                        ; AX=x BX=y CX=Breite DX=Hoehe, Farbe gesetzt
 push bp
 push si
 push di
 add ax,[ST_ORGX]
 add bx,[ST_ORGY]
 add cx,ax
 add dx,bx
 mov di,[ST_GSTATE]
 KCALL 336                       ; GrFillRect
 pop di
 pop si
 pop bp
 ret

draw_frame:                       ; AX=x BX=y CX=Breite DX=Hoehe, Farbe gesetzt
 push bp
 mov bp,sp
 push ax
 push bx
 push cx
 push dx
 mov cx,[bp-6]
 mov dx,1
 call fill_rect
 mov ax,[bp-2]
 mov bx,[bp-4]
 add bx,[bp-8]
 dec bx
 mov cx,[bp-6]
 mov dx,1
 call fill_rect
 mov ax,[bp-2]
 mov bx,[bp-4]
 mov cx,1
 mov dx,[bp-8]
 call fill_rect
 mov ax,[bp-2]
 add ax,[bp-6]
 dec ax
 mov bx,[bp-4]
 mov cx,1
 mov dx,[bp-8]
 call fill_rect
 add sp,8
 pop bp
 ret

; ------------------------------------------------------- Systemschrift Berkeley
set_text_font:
 push ax
 push cx
 push dx
 push di
 mov di,[ST_GSTATE]
 mov cx,FONT_BERKELEY
 xor dh,dh
 mov dl,[ST_FSIZE]
 xor ah,ah
 KCALL 366                       ; GrSetFont
 xor ah,ah
 mov al,[ST_TCOL]
 mov di,[ST_GSTATE]
 KCALL 359                       ; GrSetTextColor
 pop di
 pop dx
 pop cx
 pop ax
 ret

; Zeichenbreite in Prozent der Punktgroesse (wie GeoBibel)
char_width_pct:                   ; AL = Zeichen -> AX = Prozent
 push bx
 cmp al,'A'
 jb .not_caps
 cmp al,'Z'
 ja .not_caps
 sub al,'A'
 xor bh,bh
 mov bl,al
 mov al,[cs:width_caps+bx]
 xor ah,ah
 pop bx
 ret
.not_caps:
 cmp al,'a'
 jb .not_lower
 cmp al,'z'
 ja .not_lower
 sub al,'a'
 xor bh,bh
 mov bl,al
 mov al,[cs:width_lower+bx]
 xor ah,ah
 pop bx
 ret
.not_lower:
 cmp al,'0'
 jb .punct
 cmp al,'9'
 ja .punct
 mov ax,50
 pop bx
 ret
.punct:
 cmp al,' '
 je .w25
 cmp al,'.'
 je .w25
 cmp al,','
 je .w25
 cmp al,':'
 je .w28
 cmp al,';'
 je .w28
 cmp al,'/'
 je .w28
 cmp al,'-'
 je .w33
 cmp al,'!'
 je .w33
 cmp al,'?'
 je .w44
 cmp al,'('
 je .w33
 cmp al,')'
 je .w33
 cmp al,'+'
 je .w56
 cmp al,'<'
 je .w56
 cmp al,'>'
 je .w56
 cmp al,'='
 je .w56
 cmp al,'|'
 je .w28
 cmp al,'['
 je .w33
 cmp al,']'
 je .w33
 cmp al,0x8a
 je .w56
 cmp al,0x9a
 je .w56
 cmp al,0x9f
 je .w56
 cmp al,0x80
 je .w67
 cmp al,0x85
 je .w72
 cmp al,0x86
 je .w72
 cmp al,0xa7
 je .w50
 cmp al,0xa1                     ; Gradzeichen
 je .w40
 mov ax,50
 pop bx
 ret
.w25:
 mov ax,25
 pop bx
 ret
.w28:
 mov ax,28
 pop bx
 ret
.w33:
 mov ax,33
 pop bx
 ret
.w40:
 mov ax,40
 pop bx
 ret
.w44:
 mov ax,44
 pop bx
 ret
.w50:
 mov ax,50
 pop bx
 ret
.w56:
 mov ax,56
 pop bx
 ret
.w67:
 mov ax,67
 pop bx
 ret
.w72:
 mov ax,72
 pop bx
 ret

; Prozent-Summe -> Pixel (inkl. 25% Korrektur wie GeoBibel)
pct_to_px:
 push bx
 push cx
 push dx
 xor bh,bh
 mov bl,[ST_FSIZE]
 mul bx
 mov bx,100
 xor dx,dx
 div bx
 mov cx,ax
 mov bx,4
 xor dx,dx
 div bx
 add ax,cx
 pop dx
 pop cx
 pop bx
 ret

; Pixelbreite -> Kapazitaet in Prozent fuer den Umbruch.
; AX=Pixel -> AX=Prozent. Faktor 65 statt GeoBibel-68:
; die Schaetzung unterschaetzt Berkeley um 183/151 (s.
; calib_width), mit 68 konnte eine umgeborchene Zeile
; echt ca. 3% breiter als die nutzbare Breite werden und
; in die Rollbalken-Reserve ragen. 65 bleibt echt unter
; der nutzbaren Breite (ca. 98,5%).
px_to_cap:
 push bx
 push dx
 mov bx,65
 mul bx                          ; DX:AX, DX nicht loeschen!
 xor bh,bh
 mov bl,[ST_BODYFS]
 div bx
 cmp ax,600
 jae .lo_ok
 mov ax,600
.lo_ok:
 cmp ax,6000
 jbe .hi_ok
 mov ax,6000
.hi_ok:
 pop dx
 pop bx
 ret

; Breite eines ASCIIZ-Textes im Codesegment: SI -> AX Pixel, SI bleibt
text_width_cs:
 push bx
 push cx
 push dx
 push si
 xor cx,cx
.loop:
 mov al,[cs:si]
 test al,al
 jz .done
 inc si
 push cx
 call char_width_pct
 pop cx
 add cx,ax
 jmp .loop
.done:
 mov ax,cx
 call pct_to_px
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Breite eines Pufferausschnitts: SI=Offset, CX=Laenge,
; Segment in ST_TXSEG -> AX Pixel
text_width_buf:
 push bx
 push cx
 push dx
 push si
 push es
 mov es,[ST_TXSEG]
 xor dx,dx
 test cx,cx
 jz .done
.loop:
 mov al,[es:si]
 inc si
 push cx
 push dx
 call char_width_pct
 pop dx
 pop cx
 add dx,ax
 loop .loop
.done:
 mov ax,dx
 call pct_to_px
 pop es
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ASCIIZ-Text im Codesegment zeichnen: SI, Cursor rueckt
; um die kalibrierte echte Breite vor (1.4: die reine
; Schaetzbreite liess nachfolgende Textteile ueberlappen,
; z. B. Editor-Zaehler, Kaestchen+Text, Suche+Cursor).
text_str:
 push si
 push di
 call text_width_cs
 call calib_width
 push ax
 call set_text_font
 mov bx,[ST_TY]
 add bx,[ST_ORGY]
 mov ax,[ST_TX]
 add ax,[ST_ORGX]
 xor cx,cx
 mov di,[ST_GSTATE]
 push ds
 push cs
 pop ds
 KCALL 330                       ; GrDrawText
 pop ds
 pop ax
 add [ST_TX],ax
 pop di
 pop si
 ret

; Pufferausschnitt zeichnen: SI=Offset, CX=Laenge (>0), ST_TXSEG
text_buf:
 push si
 push di
 push cx
 call text_width_buf
 call calib_width                ; echter Cursorvorschub (1.4)
 push ax
 call set_text_font
 mov bx,[ST_TY]
 add bx,[ST_ORGY]
 mov ax,[ST_TX]
 add ax,[ST_ORGX]
 pop dx
 pop cx
 push dx
 mov di,[ST_GSTATE]
 push ds
 mov ds,[ST_TXSEG]
 KCALL 330
 pop ds
 pop ax
 add [ST_TX],ax
 pop di
 pop si
 ret

; ASCIIZ-Text im Hauptpuffer zeichnen: SI=Offset
text_bufz:
 push si
 push cx
 push es
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
 mov es,ax
 xor cx,cx
.len:
 mov bx,si
 add bx,cx
 cmp byte [es:bx],0
 je .have
 inc cx
 cmp cx,300
 jb .len
.have:
 pop es
 test cx,cx
 jz .empty
 call text_buf
.empty:
 pop cx
 pop si
 ret

text_char:                        ; AL = einzelnes Zeichen
 push bp
 mov bp,sp
 xor ah,ah
 push ax
 push si
 push di
 call char_width_pct
 call pct_to_px
 call calib_width                ; echter Cursorvorschub (1.4)
 push ax
 call set_text_font
 mov bx,[ST_TY]
 add bx,[ST_ORGY]
 mov ax,[ST_TX]
 add ax,[ST_ORGX]
 xor cx,cx
 lea si,[bp-2]
 mov di,[ST_GSTATE]
 push ds
 push ss
 pop ds
 KCALL 330
 pop ds
 pop ax
 add [ST_TX],ax
 pop di
 pop si
 add sp,2
 pop bp
 ret

; (text_num entfernt in 1.4: Zahlen werden nur noch
; einteilig in Puffern zusammengesetzt, s. buf_num und
; draw_own_label, damit Ziffern nicht ueberlappen.)


; Schaetzbreite (text_width_cs/text_buf/text_char und die
; Breitenvergleiche in Titel/Rezept/Zutatenwahl/Editor)
; -> kalibrierte echte
; Berkeley-Breite. Die Prozenttabellen plus 25%-Korrektur
; unterschaetzen Berkeley: "Muffins & Blechkuchen" misst bei
; 12 Punkt in Johannes' Screenshot ca. 183 Einheiten, die
; Schaetzung liefert nur 151. Faktor 183/151 mit Rundung.
; AX = Schaetzung -> AX = kalibriert. Erhaelt BX/CX/DX.
calib_width:
 push bx
 push cx
 push dx
 mov bx,183
 mul bx                          ; DX:AX (AX klein, DX=0)
 add ax,150                      ; runden statt abschneiden
 adc dx,0
 mov bx,151
 div bx
 pop dx
 pop cx
 pop bx
 ret

; Kategoriebeschriftung zeichnen: SI = Text im Codesegment,
; ST_TX/ST_TY/ST_FSIZE/ST_TCOL gesetzt. Gezeichnet wird nur
; der laengste Anfang, dessen kalibrierte Breite vor der
; Trennlinie (ST_CATW+12) endet: Text beginnt bei x=14, also
; hoechstens ST_CATW-6 breit (4 Einheiten Luft zur Linie).
; Bei normaler Spaltenbreite (Mindestmass in draw_list)
; passt jede Kategorie vollstaendig; nur in einem extrem
; schmalen Fenster, in dem die Spalte gedeckelt werden muss,
; wird sauber gekuerzt statt ueber Linie/Rezepte zu ragen.
draw_cat_label:
 push bx
 push cx
 push dx
 push si
 push di
 mov di,[ST_CATW]
 sub di,6                        ; hoechste kalibrierte Breite
 xor cx,cx                       ; Laenge des passenden Anfangs
 xor dx,dx                       ; dessen Prozentbreite
.loop:
 mov bx,si
 add bx,cx
 mov al,[cs:bx]
 test al,al
 jz .draw
 call char_width_pct             ; AX = Prozent dieses Zeichens
 push ax
 add ax,dx                       ; Kandidaten-Prozentsumme
 call pct_to_px                  ; -> Schaetzbreite (FSIZE=BODYFS)
 call calib_width                ; -> kalibrierte Breite
 cmp ax,di
 pop ax                          ; Zeichenprozent (Flags bleiben)
 ja .draw                        ; passt nicht mehr: kuerzen
 add dx,ax
 inc cx
 jmp .loop
.draw:
 test cx,cx
 jz .done
 mov ax,dx
 call pct_to_px
 call calib_width
 push ax                         ; Cursorvorschub kalibriert
 call set_text_font
 mov bx,[ST_TY]
 add bx,[ST_ORGY]
 mov ax,[ST_TX]
 add ax,[ST_ORGX]
 mov di,[ST_GSTATE]
 push ds
 push cs
 pop ds
 KCALL 330                       ; GrDrawText, CX = Laenge
 pop ds
 pop ax
 add [ST_TX],ax
.done:
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; "Eigene (n)" als eine Zeile zeichnen: SI = "Eigene" im
; Codesegment, ST_TX/ST_TY/ST_FSIZE/ST_TCOL gesetzt. Die
; ganze Zeile wird erst in SCR_LINE (Hauptpuffer) zusammen-
; gesetzt und mit einem einzigen GrDrawText (text_bufz)
; ausgegeben, damit Berkeley die Zeichenabstaende selbst
; setzt. Vorher wurde stueckweise mit geschaetzten
; Cursorvorschueben gezeichnet (text_str/text_char/text_num)
; und Klammern/Ziffer ueberlappten, weil die Schaetzung zu
; klein ist. SCR_LINE ist hier frei: draw_list benutzt
; SCR_IDS fuer die Rezepte und keinen Zeilenpuffer.
draw_own_label:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_LINE
.copy:
 mov al,[cs:si]
 test al,al
 jz .suffix
 mov [es:di],al
 inc si
 inc di
 jmp .copy
.suffix:
 mov byte [es:di],' '
 inc di
 mov byte [es:di],' '
 inc di
 mov byte [es:di],'('
 inc di
 xor ah,ah
 mov al,[ST_OWNCOUNT]            ; 0..40, ein- oder zweistellig
 mov bl,10
 div bl                          ; AL = Zehner, AH = Einer
 test al,al
 jz .ones
 add al,'0'
 mov [es:di],al
 inc di
.ones:
 mov al,ah
 add al,'0'
 mov [es:di],al
 inc di
 mov byte [es:di],')'
 inc di
 mov byte [es:di],0
 mov si,SCR_LINE
 call text_bufz                  ; eine Zeile, ein GrDrawText
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------------- Zeilenumbruch
; wrap_line: Text ST_WV_PTR/ST_WV_LEN im Hauptpuffer auf Zeilen mit
; Kapazitaet ST_WV_CAP (Prozent) umbrechen. ST_WV_DRAW=0: nur
; zaehlen, Rueckgabe AX=Zeilen. ST_WV_DRAW=1: ab ST_WV_X/ST_WV_Y
; zeichnen, erste ST_WV_SKIP Zeilen ueberspringen, hoechstens
; ST_WV_MAX Zeilen zeichnen, Rueckgabe AX=Zeilen gesamt.
; Wortweiser Umbruch; zu lange Woerter werden getrennt.
wrap_line:
 push bp
 mov bp,sp
 sub sp,24
 ; [bp-2]=i, [bp-4]=Zeilen, [bp-6]=aktuelle Breite Prozent
 ; [bp-8]=Zeilenanfang, [bp-10]=Zeilenende, [bp-12]=Wortanfang
 ; [bp-14]=Wortende, [bp-16]=Wortbreite, [bp-18]=emittierte Zeilen
 ; [bp-20]=Textende
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov word [bp-2],0
 mov word [bp-4],1
 mov word [bp-6],0
 mov ax,[ST_WV_PTR]
 mov [bp-8],ax
 mov [bp-10],ax
 mov word [bp-18],0
 add ax,[ST_WV_LEN]
 mov [bp-20],ax
 cmp word [ST_WV_LEN],0
 jne .word_loop
 mov word [bp-4],1
 jmp .finish
.word_loop:
 mov si,[ST_WV_PTR]
 add si,[bp-2]
 cmp si,[bp-20]
 jae .finish
 cmp byte [es:si],' '
 jne .word_start
 inc word [bp-2]
 jmp .word_loop
.word_start:
 mov ax,[ST_WV_PTR]
 add ax,[bp-2]
 mov [bp-12],ax
 mov word [bp-16],0
.scan_word:
 mov si,[ST_WV_PTR]
 add si,[bp-2]
 cmp si,[bp-20]
 jae .word_done
 mov al,[es:si]
 cmp al,' '
 je .word_done
 call char_width_pct
 add [bp-16],ax
 inc word [bp-2]
 jmp .scan_word
.word_done:
 mov ax,[ST_WV_PTR]
 add ax,[bp-2]
 mov [bp-14],ax
 mov ax,[bp-6]
 test ax,ax
 jz .no_space
 add ax,25
.no_space:
 add ax,[bp-16]
 cmp ax,[ST_WV_CAP]
 jbe .fits
 cmp word [bp-6],0
 je .long_word
 call wrap_emit_line
 inc word [bp-4]
 mov word [bp-6],0
 mov ax,[bp-12]
 mov [bp-8],ax
 mov [bp-10],ax
.long_word:
 mov ax,[bp-16]
 cmp ax,[ST_WV_CAP]
 jbe .fits
 mov si,[bp-12]
 xor dx,dx
.part_scan:
 cmp si,[bp-14]
 jae .part_done
 mov al,[es:si]
 call char_width_pct
 add dx,ax
 cmp dx,[ST_WV_CAP]
 ja .part_done
 inc si
 jmp .part_scan
.part_done:
 cmp si,[bp-12]
 ja .part_ok
 inc si
.part_ok:
 push si
 mov ax,[bp-12]
 mov [bp-8],ax
 mov [bp-10],si
 call wrap_emit_line
 inc word [bp-4]
 pop si
 mov [bp-12],si
 xor dx,dx
.rest_scan:
 cmp si,[bp-14]
 jae .rest_done
 mov al,[es:si]
 call char_width_pct
 add dx,ax
 inc si
 jmp .rest_scan
.rest_done:
 mov [bp-16],dx
 mov ax,[bp-12]
 mov [bp-8],ax
 mov [bp-10],ax
 mov word [bp-6],0
 jmp .long_word
.fits:
 cmp word [bp-6],0
 je .first_in_line
 add word [bp-6],25
 jmp .add_word
.first_in_line:
 mov ax,[bp-12]
 mov [bp-8],ax
.add_word:
 mov ax,[bp-16]
 add [bp-6],ax
 mov ax,[bp-14]
 mov [bp-10],ax
 jmp .word_loop
.finish:
 cmp word [bp-6],0
 je .count_done
 call wrap_emit_line
.count_done:
 mov ax,[bp-4]
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,24
 pop bp
 ret

; Eine umgeborchene Zeile [bp-8]..[bp-10] ggf. zeichnen
; (gleicher Stack-Rahmen wie wrap_line).
wrap_emit_line:
 cmp byte [ST_WV_DRAW],0
 je .count_only
 mov ax,[bp-18]
 cmp ax,[ST_WV_SKIP]
 jb .count_only                  ; noch im uebersprungenen Bereich
 sub ax,[ST_WV_SKIP]
 xor bh,bh
 mov bl,[ST_WV_MAX]
 cmp ax,bx
 jae .count_only                 ; Seite voll
 push si
 push cx
 push dx
 mov dx,ax                       ; sichtbare Zeilennummer
 mov ax,[ST_WV_X]
 mov [ST_TX],ax
 mov ax,dx
 mov bx,[ST_LH]
 mul bx
 add ax,[ST_WV_Y]
 mov [ST_TY],ax
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
 mov si,[bp-8]
 mov cx,[bp-10]
 sub cx,si
 jz .skip
 call text_buf
.skip:
 pop dx
 pop cx
 pop si
.count_only:
 inc word [bp-18]
 ret

; ---------------------------------------------------------------- Status
; Status aus Codesegment-Text setzen: SI
set_status:
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_STATUS
.copy:
 cmp di,SCR_STATUS+120
 jae .term
 mov al,[cs:si]
 mov [es:di],al
 inc si
 inc di
 test al,al
 jnz .copy
 jmp .out
.term:
 mov byte [es:di],0
.out:
 pop es
 pop di
 pop si
 ret

status_clear:
 push es
 mov es,[ST_BUFSEG]
 mov byte [es:SCR_STATUS],0
 pop es
 mov byte [ST_STATUSCOL],COL_BLACK
 ret

; An Status anhaengen: SI = ASCIIZ im Codesegment
status_append_cs:
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_STATUS
.find_end:
 cmp di,SCR_STATUS+120
 jae .term
 cmp byte [es:di],0
 je .copy
 inc di
 jmp .find_end
.copy:
 cmp di,SCR_STATUS+120
 jae .term
 mov al,[cs:si]
 mov [es:di],al
 inc si
 inc di
 test al,al
 jnz .copy
 jmp .out
.term:
 mov byte [es:di],0
.out:
 pop es
 pop di
 pop si
 ret

; Zahl an Status anhaengen: AX
status_append_num:
 push bx
 push cx
 push dx
 push di
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_STATUS
.find_end:
 cmp di,SCR_STATUS+115
 jae .digits
 cmp byte [es:di],0
 je .digits
 inc di
 jmp .find_end
.digits:
 xor cx,cx
 mov bx,10
.div:
 xor dx,dx
 div bx
 push dx
 inc cx
 test ax,ax
 jnz .div
.out:
 pop ax
 add al,'0'
 mov [es:di],al
 inc di
 loop .out
 mov byte [es:di],0
 pop es
 pop di
 pop dx
 pop cx
 pop bx
 ret

; Fehlermeldung im Status (rot): SI = Text im Codesegment
set_error:
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 ret

; ---------------------------------------------------------------- Rezeptzugriff
; Rezept-ID: 0..41 eingebaut, 100..100+OWNCOUNT-1 eigene.
; Kategorie eines Rezepts: AX=ID -> AL=Kategorie 0..6 (0FFh=ungueltig)
recipe_cat:
 push bx
 push si
 push es
 cmp ax,BUILTIN_COUNT
 jae .own
 mov bx,ax
 mov ax,bx
 add ax,bx
 add ax,bx
 add ax,bx
 add ax,bx                       ; ID*5 (Indexsatz: db + 2 dw)
 mov si,ax
 mov al,[cs:recipe_index+si]
 jmp .out
.own:
 sub ax,100
 cmp al,[ST_OWNCOUNT]
 jae .invalid
 call own_record_ptr             ; AX=Index -> SI=Datensatz in BUF_OWN
 jc .invalid
 mov es,[ST_BUFSEG]
 mov al,[es:si+1]
 cmp al,CAT_COUNT
 jb .out
.invalid:
 mov al,0xff
.out:
 pop es
 pop si
 pop bx
 ret

; Eigenen Datensatz finden: AX=Index -> SI=Offset in BUF_OWN,
; CF=1 wenn nicht vorhanden. Datensatz: 'R',Kategorie,Laenge dw,
; CRC dw, Text (Laenge Byte inkl. NUL).
own_record_ptr:
 push bx
 push cx
 push es
 mov es,[ST_BUFSEG]
 mov si,BUF_OWN
 mov bx,ax
 mov cx,[ST_OWNBYTES]
 add cx,BUF_OWN                  ; CX = Ende
.loop:
 test bx,bx
 jz .found
 cmp si,cx
 jae .err
 cmp byte [es:si],'R'
 jne .err
 mov ax,[es:si+2]
 add ax,6
 add si,ax
 dec bx
 jmp .loop
.found:
 cmp si,cx
 jae .err
 cmp byte [es:si],'R'
 jne .err
 clc
 jmp .out
.err:
 stc
.out:
 pop es
 pop cx
 pop bx
 ret

; Textzeiger eines Rezepts: AX=ID -> ST_TXSEG=Segment, SI=Offset,
; CX=Laenge. CF=1 ungueltig.
recipe_text_ptr:
 push bx
 push es
 cmp ax,BUILTIN_COUNT
 jae .own
 mov bx,ax
 mov ax,bx
 add ax,bx
 add ax,bx
 add ax,bx
 add ax,bx
 mov bx,ax
 mov si,[cs:recipe_index+bx+1]
 add si,REC_BUF_OFF
 mov cx,[cs:recipe_index+bx+3]
 mov ax,[ST_RECSEG]
 mov [ST_TXSEG],ax
 clc
 jmp .out
.own:
 sub ax,100
 cmp al,[ST_OWNCOUNT]
 jae .err
 call own_record_ptr
 jc .err
 mov es,[ST_BUFSEG]
 mov cx,[es:si+2]
 add si,6
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
 clc
 jmp .out
.err:
 stc
.out:
 pop es
 pop bx
 ret

; Titel eines Rezepts: AX=ID -> ST_TXSEG, SI, CX (erste Zeile)
recipe_title_ptr:
 call recipe_text_ptr
 jc .err
 push bx
 push es
 mov es,[ST_TXSEG]
 xor bx,bx
.loop:
 cmp bx,cx
 jae .done
 mov al,[es:si+bx]
 test al,al
 jz .done
 cmp al,10
 je .done
 inc bx
 jmp .loop
.done:
 mov cx,bx
 pop es
 pop bx
 clc
 ret
.err:
 ret

; Aktuelles Rezept (ST_CURID) in BUF_CUR kopieren und Abschnitte
; finden. CF=1 wenn ungueltig.
load_current:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov ax,[ST_CURID]
 call recipe_cat
 cmp al,0xff
 je .err
 mov [ST_CURCAT],al
 mov ax,[ST_CURID]
 call recipe_text_ptr
 jc .err
 cmp cx,CUR_MAX
 ja .err
 mov [ST_CURLEN],cx
 ; kopieren ST_TXSEG:SI -> BUFSEG:BUF_CUR
 push ds
 mov es,[ST_BUFSEG]
 mov ds,[ST_TXSEG]
 mov di,BUF_CUR
.copy:
 test cx,cx
 jz .copied
 mov al,[si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .copy
.copied:
 pop ds
 clc
 jmp .out
.err:
 stc
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Zeile in BUF_CUR finden, die mit '#Zutaten' bzw. '#Anleitung'
; beginnt. AL='Z' oder 'A' -> SI=Offset der Zeile, CF=1 nicht da.
find_section:
 push bx
 push cx
 push es
 mov es,[ST_BUFSEG]
 mov ah,al
 mov si,BUF_CUR
 mov cx,[ST_CURLEN]
 add cx,BUF_CUR
.line_loop:
 cmp si,cx
 jae .err
 cmp byte [es:si],'#'
 jne .next_line
 cmp [es:si+1],ah
 je .found
.next_line:
 cmp si,cx
 jae .err
 mov al,[es:si]
 inc si
 cmp al,10
 jne .next_line
 jmp .line_loop
.found:
 clc
 jmp .out
.err:
 stc
.out:
 pop es
 pop cx
 pop bx
 ret

; ---------------------------------------------------------------- Suche
; Zeichen klein schreiben (GEOS-Umlaute): AL -> AL
to_lower:
 cmp al,'A'
 jb .umlaut
 cmp al,'Z'
 ja .umlaut
 add al,32
 ret
.umlaut:
 cmp al,0x80
 je .ae
 cmp al,0x85
 je .oe
 cmp al,0x86
 je .ue
 ret
.ae:
 mov al,0x8a
 ret
.oe:
 mov al,0x9a
 ret
.ue:
 mov al,0x9f
 ret

; Text normalisieren: Quelle ST_TXSEG:SI, Laenge CX, Ziel DI im
; Hauptpuffer, max. BX Byte. Klein, Umlaute ausgeschrieben
; (ae/oe/ue/ss), damit "Kaese", "Käse" und "KÄSE" gleich suchen.
; Rueckgabe AX=Laenge (ohne NUL, NUL wird geschrieben).
normalize_text:
 push bp
 mov bp,sp
 push bx
 push cx
 push dx
 push si
 push di
 push es
 push ds
 mov es,[ST_BUFSEG]
 mov ds,[ST_TXSEG]
 xor dx,dx                       ; geschriebene Byte
 test cx,cx
 jz .done
.loop:
 mov al,[si]
 inc si
 dec cx
 test al,al
 jz .done
 cmp al,10
 je .space
 call to_lower
 cmp al,0x8a
 je .ae
 cmp al,0x9a
 je .oe
 cmp al,0x9f
 je .ue
 cmp al,0xa7
 je .ss
 call .emit
 jmp .next
.space:
 mov al,' '
 call .emit
 jmp .next
.ae:
 mov al,'a'
 call .emit
 mov al,'e'
 call .emit
 jmp .next
.oe:
 mov al,'o'
 call .emit
 mov al,'e'
 call .emit
 jmp .next
.ue:
 mov al,'u'
 call .emit
 mov al,'e'
 call .emit
 jmp .next
.ss:
 mov al,'s'
 call .emit
 mov al,'s'
 call .emit
.next:
 test cx,cx
 jnz .loop
.done:
 mov byte [es:di],0
 mov ax,dx
 pop ds
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 pop bp
 ret
; Ein Zeichen schreiben, wenn Platz (BX=Grenze, DI=Ziel, DX=Anzahl)
.emit:
 cmp dx,bx
 jae .emit_done
 mov [es:di],al
 inc di
 inc dx
.emit_done:
 ret

; Teilwort suchen: Nadel SCR_QNORM (normalisiert, Laenge in AX beim
; Aufruf ueber ST_T3), Heuhaufen SCR_NORM. CF=1 gefunden.
; Einfache naive Suche, Texte sind klein.
norm_contains:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov si,SCR_NORM
.outer:
 cmp byte [es:si],0
 je .not_found
 mov di,SCR_QNORM
 mov bx,si
.inner:
 mov al,[es:di]
 test al,al
 jz .found
 cmp al,[es:bx]
 jne .next_pos
 inc di
 inc bx
 jmp .inner
.next_pos:
 inc si
 jmp .outer
.found:
 stc
 jmp .out
.not_found:
 clc
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Passt Rezept AX=ID zur Suche? CF=1 ja (oder keine Suche).
; Gesucht wird in Titel + Zutaten (bis #Anleitung) und Kategorie.
recipe_matches_search:
 push bx
 push cx
 push si
 push di
 cmp byte [ST_SEARCHLEN],0
 je .yes
 call recipe_text_ptr            ; AX=ID -> ST_TXSEG, SI, CX
 jc .no
 ; Laenge bis '#Anleitung' begrenzen (Titel+Zutaten)
 push es
 mov es,[ST_TXSEG]
 xor bx,bx
.scan:
 cmp bx,cx
 jae .scan_done
 cmp byte [es:si+bx],'#'
 jne .scan_next
 cmp byte [es:si+bx+1],'A'
 je .scan_done
.scan_next:
 inc bx
 jmp .scan
.scan_done:
 mov cx,bx
 pop es
 mov di,SCR_NORM
 mov bx,1500
 call normalize_text
 call norm_contains
 jc .yes
 ; auch Kategoriename durchsuchen
 mov ax,[ST_T4]                  ; aktuelle ID (vom Aufrufer)
 call recipe_cat
 cmp al,0xff
 je .no
 xor ah,ah
 add ax,ax
 mov bx,ax
 mov si,[cs:cat_names+bx]
 ; Kategoriename aus CS normalisieren: Quelle kurz in SCR_LINE
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_LINE
.copy_cat:
 mov al,[cs:si]
 mov [es:di],al
 inc si
 inc di
 test al,al
 jnz .copy_cat
 pop es
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
 mov si,SCR_LINE
 mov cx,40
 mov di,SCR_NORM
 mov bx,100
 call normalize_text
 call norm_contains
 jc .yes
.no:
 clc
 jmp .out
.yes:
 stc
.out:
 pop di
 pop si
 pop cx
 pop bx
 ret

; Gefilterte Liste neu aufbauen (Kategorie + Suche)
rebuild_list:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 ; Suchtext normalisieren
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
 mov si,SCR_SEARCH
 xor ch,ch
 mov cl,[ST_SEARCHLEN]
 mov di,SCR_QNORM
 mov bx,120
 call normalize_text
 mov word [ST_LISTCOUNT],0
 xor dx,dx                       ; ID-Zaehler (0..41, dann 100+)
.id_loop:
 mov ax,dx
 cmp ax,BUILTIN_COUNT
 jb .check
 cmp ax,100
 jb .next_id                     ; Luecke 42..99 ueberspringen
 mov ax,dx
 sub ax,100
 cmp al,[ST_OWNCOUNT]
 jae .done
.check:
 mov ax,dx
 mov [ST_T4],ax
 ; Kategorie pruefen
 cmp byte [ST_CATF],0
 je .cat_ok
 cmp byte [ST_CATF],8
 je .own_only
 mov ax,dx
 call recipe_cat
 inc al                          ; Kategorie 0..6 -> Filter 1..7
 cmp al,[ST_CATF]
 jne .next_id
 jmp .cat_ok
.own_only:
 cmp dx,100
 jb .next_id
.cat_ok:
 mov ax,dx
 call recipe_matches_search
 jnc .next_id
 ; ID aufnehmen
 mov bx,[ST_LISTCOUNT]
 cmp bx,120
 jae .done
 add bx,bx
 mov es,[ST_BUFSEG]
 mov [es:SCR_IDS+bx],dx
 inc word [ST_LISTCOUNT]
.next_id:
 inc dx
 cmp dx,100
 je .id_loop
 cmp dx,140
 jb .id_loop
.done:
 ; Auswahl in den Bereich klemmen
 mov ax,[ST_LISTCOUNT]
 test ax,ax
 jz .empty
 dec ax
 cmp [ST_LISTSEL],ax
 jbe .sel_ok
 mov [ST_LISTSEL],ax
.sel_ok:
 mov ax,[ST_LISTSEL]
 cmp ax,[ST_LISTTOP]
 jae .top_ok
 mov [ST_LISTTOP],ax
.top_ok:
 jmp .out
.empty:
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Ausgewaehlte ID aus der Liste -> AX, CF=1 wenn Liste leer
selected_id:
 push bx
 push es
 cmp word [ST_LISTCOUNT],0
 je .err
 mov bx,[ST_LISTSEL]
 add bx,bx
 mov es,[ST_BUFSEG]
 mov ax,[es:SCR_IDS+bx]
 pop es
 pop bx
 clc
 ret
.err:
 pop es
 pop bx
 stc
 ret

; ---------------------------------------------------------------- Zeichnen
; Zeichnen mit echten Rollbalken: Die View zeigt einen Ausschnitt
; des Dokuments, ST_ORGX/ST_ORGY ist seine sichtbare Ecke in
; Dokumentpixeln. Alle Zeichenroutinen rechnen relativ zur
; sichtbaren Ecke (sie addieren den Origin), der Inhalt liegt
; aber an festen Dokumentpositionen: Zeile i bei
; TEXTY + i*LH. Darum zeichnen die Modi Zeile i bei
; TEXTY + (i-Top)*LH - FRAC relativ, wobei Top/FRAC aus dem
; Origin kommen (Top = ORGY/LH, FRAC = Rest). Titel, unterer
; Bereich, Kategorien und Rezepttitel sind feste Ueberlagerungen
; und werden nach dem Inhalt mit weissem Grund daruebergelegt,
; damit scrollender Text nicht durchscheint.
;
; Wer bestimmt Top? Zwei Wege, nie beide zugleich:
; - Rollbalken/Bild-Tasten der View: Origin hat sich geaendert,
;   Top/FRAC werden daraus uebernommen (Sync), die Auswahl
;   bleibt stehen, der Balken darf von ihr weg scrollen.
; - Tastatur/Menue/Knopf (KEEP-Zeichen) oder Moduswechsel:
;   die Auswahl gilt, Top wird so gewaehlt, dass sie sichtbar
;   ist, FRAC=0 und die View per set_origin_y dorthin gesetzt.
; Nach dem Zeichnen wird die Dokumentgroesse gemeldet
; (seit 1.4.2 feste Grenzen 10000x10000 wie Kochbuch 1.4.3,
; keine Rueckkopplung mit der sichtbaren Groesse), aber nur
; bei Aenderung; beim Moduswechsel erst Hoehe 1 (Origin zurueck
; auf den Anfang, Muster aus dem PDF-Betrachter), dann die
; echte Groesse. Weil diese Meldungen eingereiht sind und der
; Origin-Reset erst danach wirkt, wird KEEP beim Moduswechsel
; mit Top>0 am Ende erneut gesetzt: das folgende Expose setzt
; den Origin dann noch einmal auf die gewuenschte Zeile.
draw_all:
 ; Wiedereintritt abwehren: set_origin_y (Aufruf) kann mitten
 ; im Zeichnen ein Expose ausloesen; der aeussere Lauf zeichnet
 ; bereits mit der gewuenschten Ecke, ein innerer wuerde nur
 ; Zustand (Top, Dokumentgroesse) durcheinanderbringen.
 push bx
 mov bx,BS_DRAWING
 call state_read
 test ax,ax
 pop bx
 jnz .reentered
 push ax
 push bx
 mov bx,BS_DRAWING
 mov ax,1
 call state_write
 pop bx
 pop ax
 push bp
 mov bp,sp
 sub sp,12
 ; [bp-2]=Moduswechsel?, [bp-4]=gewuenschter Top, [bp-6]=KEEP-Weg?
 mov di,[ST_GSTATE]
 KCALL 440                       ; GrGetWinBounds -> AX,BX,CX,DX
 mov [ST_ORGX],ax                ; sichtbare Ecke (Origin)
 mov [ST_ORGY],bx
 ; Achtung: AX/BX/CX/DX hier nicht zerstoeren, Breite und
 ; Hoehe werden gleich daraus gerechnet (ein frueherer
 ; Origin-Wechsel-Check an dieser Stelle machte ST_W zu
 ; Fensterbreite minus Origin-y, Layout schrumpfte beim
 ; Scrollen - in Basebox gefunden).
 sub cx,ax
 sub dx,bx
 cmp cx,200
 jb .fallback_w
 cmp cx,2048
 ja .fallback_w
 mov [ST_W],cx
 jmp .width_ok
.fallback_w:
 mov word [ST_W],640
.width_ok:
 cmp dx,160
 jb .fallback_h
 cmp dx,1536
 ja .fallback_h
 mov [ST_H],dx
 jmp .height_ok
.fallback_h:
 mov word [ST_H],460
.height_ok:
 ; Punktgroesse nach Fensterbreite: seit 1.3 eine Stufe
 ; kleiner als 1.2 (11/12/14/15 -> 10/11/12/14), weil
 ; Johannes die Schrift etwas zu gross fand. Alle Layout-
 ; Masse (Zeilenhoehe LH=BODY+5, Titelzone, sichtbare
 ; Zeilen ROWS, Umbruch, Klickziele) rechnen aus BODYFS,
 ; darum passen sich Liste/Rezept/Einkauf/Editor/Suche
 ; automatisch an und es sind mehr Zeilen sichtbar.
 ; Titel = BODY+5, Rezepttitel = BODY+4, Zwischenkopf
 ; = BODY+1 bleiben relativ groesser. Menue-/Knopftexte
 ; sind Systemschrift des UI-Stils und bleiben unveraendert,
 ; die gelobte Infobox behaelt ihre festen Groessen.
 mov byte [ST_BODYFS],10
 cmp word [ST_W],360
 jb .fs_done
 mov byte [ST_BODYFS],11
 cmp word [ST_W],520
 jb .fs_done
 mov byte [ST_BODYFS],12
 cmp word [ST_W],900
 jb .fs_done
 mov byte [ST_BODYFS],14
 ; 1.4.2 bildschirmfuellend: Berkeley gibt es als Bitmap
 ; in 9/10/12/14/18 Punkt; erst ab grosser Flaeche
 ; (920x540, z. B. maximiert auf 1024er-Flaeche;
 ; Startfenster 60% bleibt darunter) die 18er-Stufe,
 ; damit Start- und kleine Fenster wie bisher aussehen
 ; (Muster Kochbuch 1.4.2/1.4.3).
 cmp word [ST_W],920
 jb .fs_done
 cmp word [ST_H],540
 jb .fs_done
 mov byte [ST_BODYFS],18
.fs_done:
 cmp word [ST_H],300
 jae .fs_ok
 cmp byte [ST_BODYFS],10
 jbe .fs_ok
 dec byte [ST_BODYFS]
.fs_ok:
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 xor ah,ah
 add ax,5
 mov [ST_LH],ax                  ; Zeilenhoehe
 ; Geometrie: Titel oben, Inhalt bis ST_TEXTBOT, unten Status
 ; und Eingabe/Hinweis; die echten Knoepfe sitzen als
 ; GenTrigger-Leiste unter der View (postbuild.pl).
 mov al,[ST_BODYFS]
 xor ah,ah
 add ax,17
 mov [ST_TEXTY],ax
 mov ax,[ST_H]
 sub ax,58
 mov [ST_TEXTBOT],ax
 mov ax,[ST_TEXTBOT]
 sub ax,[ST_TEXTY]
 xor dx,dx
 div word [ST_LH]
 mov [ST_ROWS],ax                ; sichtbare Listenzeilen
 ; Inhaltsunterkante auf Zeilenraster ziehen, damit die
 ; Reservezeile nicht halb unter der Hinweiszeile hervorragt
 ; (seit 1.3 mit kleinerer Schrift sonst sichtbar).
 mul word [ST_LH]
 add ax,[ST_TEXTY]
 mov [ST_TEXTBOT],ax
 ; Origin-Wechsel merken (erst hier, nach der Geometrie:
 ; vorher wuerde der Check AX zerstoeren, aus dem ST_W
 ; gerechnet wird). view_exposed zeichnet dann nach dem
 ; Expose einmal die ganze Flaeche neu, damit die festen
 ; Ueberlagerungen keine Spuren an alter Position lassen.
 push bx
 mov bx,BS_LASTORGY
 call state_read
 cmp ax,[ST_ORGY]
 je .orgy_same
 mov bx,BS_NEEDFULL
 mov ax,1
 call state_write
 mov ax,[ST_ORGY]
 mov bx,BS_LASTORGY
 call state_write
.orgy_same:
 pop bx
 cmp byte [ST_DATOK],0
 jne .error_screen
 ; Moduswechsel seit der letzten Dokumentgroesse?
 mov word [bp-2],0
 mov word [bp-4],0
 mov word [bp-6],0
 mov bx,BS_DOCMODE
 call state_read
 xor ah,ah
 cmp al,[ST_MODE]
 je .mode_same
 mov word [bp-2],1
.mode_same:
 ; KEEP-Weg oder Rollbalken-Sync?
 mov bx,BS_KEEP
 call state_read
 test ax,ax
 jnz .keep_way
 cmp word [bp-2],0
 jne .keep_way                   ; Moduswechsel: Auswahl gilt
 ; Sync: Top/FRAC aus dem Origin uebernehmen. Unplausibel
 ; grosse Werte (View noch nicht eingerichtet) als Anfang
 ; behandeln statt wild zu scrollen.
 cmp word [ST_ORGY],10000
 ja .org_zero
 mov ax,[ST_ORGY]
 xor dx,dx
 div word [ST_LH]                ; AX = Top, DX = FRAC
 jmp .org_have
.org_zero:
 xor ax,ax
 xor dx,dx
.org_have:
 push ax
 mov ax,dx
 mov bx,BS_FRAC
 call state_write
 pop ax
 call top_store                  ; Modus-Top = AX, Auswahl bleibt
 jmp .paint
.keep_way:
 mov word [bp-6],1
 ; KEEP vor set_origin_y loeschen, damit ein sofortiges
 ; Expose der View nicht noch einmal denselben Weg nimmt.
 mov bx,BS_KEEP
 xor ax,ax
 call state_write
 mov bx,BS_FRAC
 xor ax,ax
 call state_write                ; FRAC = 0, zeilengenau
 call desired_top                ; AX = Top, Auswahl sichtbar
 mov [bp-4],ax
 mul word [ST_LH]                ; AX = Origin-y
 cmp ax,[ST_ORGY]
 jne .set_org
 cmp word [ST_ORGX],0
 je .paint                       ; Ecke stimmt schon
.set_org:
 call set_origin_y
.paint:
 ; Hintergrund weiss ueber die sichtbare Flaeche
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 xor bx,bx
 mov cx,[ST_W]
 mov dx,[ST_H]
 call fill_rect
 ; Inhalt zuerst (scrollt), dann feste Ueberlagerungen
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 call draw_list
 jmp .overlays
.recipe:
 call draw_recipe
 jmp .overlays
.shop:
 call draw_shop
 jmp .overlays
.pick:
 call draw_pick
 jmp .overlays
.edit:
 call draw_edit
.overlays:
 call draw_title                 ; weisser Grund + Titel
 call draw_bottom                ; weisser Grund + Status/Knoepfe
 ; Rahmen zuletzt, damit die Ueberlagerungen ihn nicht loeschen
 mov al,COL_DGREY
 call set_color
 mov ax,2
 mov bx,2
 mov cx,[ST_W]
 sub cx,4
 mov dx,[ST_H]
 sub dx,4
 call draw_frame
 ; Dokumentgroesse an die View melden (nur bei Aenderung).
 ; 1.4.2 wie Kochbuch 1.4.3: feste grosse Dokumentgrenzen
 ; 10000x10000 statt Rueckkopplung mit der sichtbaren
 ; Groesse (doc_h aus ST_H, doc_w aus ST_W, nur wachsen).
 ; Mit der Expand-View (postbuild.pl) koppelte die alte
 ; Meldung die View-Geometrie an den Inhalt zurueck, statt
 ; sie das Fenster fuellen zu lassen. Der echte Rollbalken
 ; laeuft damit ueber 10000; top_store klemmt den Sync-Top
 ; ans Inhaltsende, damit man nicht ins Leere scrollt.
 mov ax,10000
 push ax                         ; doc_h merken (feste Grenze)
 mov word [bp-8],10000           ; doc_w feste Grenze
 cmp word [bp-2],0
 je .doc_check
 ; Moduswechsel: erst Hoehe 1 (Origin an den Anfang), dann
 ; die echte Groesse, beide eingereiht in dieser Reihenfolge.
 mov cx,[bp-8]
 mov dx,1
 call view_docsize
 pop dx
 push dx
 mov cx,[bp-8]
 call view_docsize
 jmp .doc_store
.doc_check:
 mov bx,BS_DOCW
 call state_read
 cmp ax,[bp-8]
 jne .doc_send
 mov bx,BS_DOCH
 call state_read
 pop dx
 push dx
 cmp ax,dx
 je .doc_done
.doc_send:
 pop dx
 push dx
 mov cx,[bp-8]
 call view_docsize
.doc_store:
 mov ax,[bp-8]
 mov bx,BS_DOCW
 call state_write
 pop ax
 push ax
 mov bx,BS_DOCH
 call state_write
 xor ah,ah
 mov al,[ST_MODE]
 mov bx,BS_DOCMODE
 call state_write
 ; Der eingereihte Origin-Reset (Hoehe 1) wirkt erst nach
 ; diesem Zeichnen. War ein Top > 0 gewuenscht, KEEP erneut
 ; setzen, damit das folgende Expose ihn wiederherstellt.
 cmp word [bp-2],0
 je .doc_done
 cmp word [bp-4],0
 je .doc_done
 call keep_set
.doc_done:
 pop ax                          ; doc_h wegwerfen
 jmp .out
.error_screen:
 ; Daten-/Speicherfehler: kein Rollbalken-Zustand (der
 ; Hauptpuffer kann fehlen), nur die Meldung zeichnen.
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 xor bx,bx
 mov cx,[ST_W]
 mov dx,[ST_H]
 call fill_rect
 call draw_error
 mov al,COL_DGREY
 call set_color
 mov ax,2
 mov bx,2
 mov cx,[ST_W]
 sub cx,4
 mov dx,[ST_H]
 sub dx,4
 call draw_frame
.out:
 add sp,12
 pop bp
 push ax
 push bx
 mov bx,BS_DRAWING
 xor ax,ax
 call state_write
 pop bx
 pop ax
 ret
.reentered:
 ret

; Modus-Top-Variable auf AX setzen (Rollbalken-Sync; die
; Auswahl wird bewusst nicht nachgefuehrt). Seit 1.4.2 ans
; Inhaltsende geklemmt (Gesamt minus sichtbar, doc_totals):
; die Dokumentgrenze ist fest 10000, ohne Klemmung scrollte
; der Balken weit hinter den Inhalt ins Leere (Kochbuch
; clamp_top-Muster). Auswahl bleibt stehen.
top_store:
 push bx
 push cx
 push ax
 call doc_totals                 ; AX = gesamt, CX = sichtbar
 sub ax,cx
 jnc .max_ok
 xor ax,ax
.max_ok:
 mov bx,ax                       ; hoechster erlaubter Top
 pop ax
 cmp ax,bx
 jbe .clamp_ok
 mov ax,bx
.clamp_ok:
 pop cx
 pop bx
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 cmp byte [ST_MODE],MODE_LIST
 jne .done                       ; Editor scrollt nicht
 mov [ST_LISTTOP],ax
 ret
.recipe:
 mov [ST_SCROLL],ax
 ret
.shop:
 mov [ST_SHOPTOP],ax
 ret
.pick:
 cmp ax,255
 jbe .pick_ok
 mov ax,255
.pick_ok:
 mov [ST_PICKTOP],al
.done:
 ret

; Gewuenschter Top fuer den KEEP-Weg: Modus-Top so anpassen,
; dass die Auswahl sichtbar ist (frueher in den draw_*-Routinen,
; dort wuerde es jetzt den Rollbalken bekaempfen), in die
; Modus-Variable zurueckschreiben und in AX liefern.
desired_top:
 push bx
 push cx
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 cmp byte [ST_MODE],MODE_LIST
 jne .zero                       ; Editor: Anfang
 ; Liste: Auswahl in [Top, Top+ROWS) halten
 mov ax,[ST_LISTSEL]
 cmp ax,[ST_LISTTOP]
 jae .list_hi
 mov [ST_LISTTOP],ax
.list_hi:
 mov ax,[ST_LISTTOP]
 add ax,[ST_ROWS]
 cmp [ST_LISTSEL],ax
 jb .list_done
 mov ax,[ST_LISTSEL]
 sub ax,[ST_ROWS]
 inc ax
 mov [ST_LISTTOP],ax
.list_done:
 mov ax,[ST_LISTTOP]
 jmp .out
.recipe:
 ; Rezept: ST_SCROLL ist der Top, an das Ende klemmen
 ; (Gesamtzahl vom letzten Zeichnen; draw_recipe klemmt
 ; nach dem Zaehlpass noch einmal genau).
 mov ax,[ST_TOTALLINES]
 sub ax,[ST_PAGELINES]
 jnc .recipe_max
 xor ax,ax
.recipe_max:
 cmp [ST_SCROLL],ax
 jbe .recipe_done
 mov [ST_SCROLL],ax
.recipe_done:
 mov ax,[ST_SCROLL]
 jmp .out
.shop:
 mov ax,[ST_SHOPSEL]
 cmp ax,[ST_SHOPTOP]
 jae .shop_hi
 mov [ST_SHOPTOP],ax
.shop_hi:
 mov ax,[ST_SHOPTOP]
 add ax,[ST_ROWS]
 cmp [ST_SHOPSEL],ax
 jb .shop_done
 mov ax,[ST_SHOPSEL]
 sub ax,[ST_ROWS]
 inc ax
 mov [ST_SHOPTOP],ax
.shop_done:
 mov ax,[ST_SHOPTOP]
 jmp .out
.pick:
 ; Zutatenwahl: Kopfzeile fest, sichtbar sind ROWS-1 Zeilen
 mov cx,[ST_ROWS]
 dec cx
 jnz .pick_rows
 mov cx,1
.pick_rows:
 xor ah,ah
 mov al,[ST_PICKSEL]
 xor bh,bh
 mov bl,[ST_PICKTOP]
 cmp ax,bx
 jae .pick_hi
 mov [ST_PICKTOP],al
 mov bl,al
.pick_hi:
 mov ax,bx
 add ax,cx
 xor bh,bh
 mov bl,[ST_PICKSEL]
 cmp bx,ax
 jb .pick_done
 mov ax,bx
 sub ax,cx
 inc ax
 mov [ST_PICKTOP],al
.pick_done:
 xor ah,ah
 mov al,[ST_PICKTOP]
 jmp .out
.zero:
 xor ax,ax
.out:
 pop cx
 pop bx
 ret

; Zeilen gesamt/sichtbar je Modus fuer die Dokumentgroesse:
; AX = gesamt, CX = sichtbar. Editor scrollt nicht.
doc_totals:
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 cmp byte [ST_MODE],MODE_LIST
 jne .none
 mov ax,[ST_LISTCOUNT]
 mov cx,[ST_ROWS]
 ret
.recipe:
 mov ax,[ST_TOTALLINES]
 mov cx,[ST_PAGELINES]
 test cx,cx
 jnz .done
 mov cx,[ST_ROWS]
.done:
 ret
.shop:
 mov ax,[ST_SHOPCOUNT]
 mov cx,[ST_ROWS]
 ret
.pick:
 xor ah,ah
 mov al,[ST_PICKCOUNT]
 mov cx,[ST_ROWS]
 dec cx
 jnz .pick_ok
 mov cx,1
.pick_ok:
 ret
.none:
 xor ax,ax
 mov cx,1
 ret

; Titelzeile je Modus, rechts "Backbuch". Feste Ueberlagerung:
; erst weisser Grund ueber die ganze Titelzone, damit
; scrollender Inhalt darunter nicht durchscheint.
draw_title:
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 xor bx,bx
 mov cx,[ST_W]
 mov dx,[ST_TEXTY]
 call fill_rect
 mov al,[ST_BODYFS]
 add al,5
 cmp al,18
 jbe .title_fs_ok
 mov al,18              ; Berkeley endet bei 18 Punkt (1.4.2)
.title_fs_ok:
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_RED
 mov word [ST_TX],10
 mov word [ST_TY],6
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 mov si,str_title_list
 call text_str
 jmp .right
.shop:
 mov si,str_title_shop
 call text_str
 jmp .right
.pick:
 mov si,str_title_pick
 call text_str
 jmp .right
.edit:
 cmp word [ST_EDITOWN],0xffff
 je .edit_new
 mov si,str_title_edit
 call text_str
 jmp .right
.edit_new:
 mov si,str_title_new
 call text_str
 jmp .right
.recipe:
 ; Rezepttitel steht im Inhalt, hier Kategorie
 xor bh,bh
 mov bl,[ST_CURCAT]
 add bx,bx
 mov si,[cs:cat_names+bx]
 call text_str
 cmp word [ST_CURID],100
 jb .right
 mov al,' '
 call text_char
 mov si,str_own_mark
 call text_str
.right:
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BROWN
 mov si,str_backbuch
 call text_width_cs
 call calib_width                ; echt rechtsbuendig (1.4)
 mov bx,[ST_W]
 sub bx,10
 sub bx,ax
 mov [ST_TX],bx
 mov word [ST_TY],10
 call text_str
 ; Trennlinie unter dem Titel
 mov al,COL_GREY
 call set_color
 mov ax,10
 mov bx,[ST_TEXTY]
 sub bx,6
 mov cx,[ST_W]
 sub cx,20
 mov dx,1
 call fill_rect
 ret

draw_error:
 mov al,[ST_BODYFS]
 add al,5
 cmp al,18
 jbe .err_fs_ok
 mov al,18              ; Berkeley endet bei 18 Punkt (1.4.2)
.err_fs_ok:
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_RED
 mov word [ST_TX],10
 mov word [ST_TY],10
 mov si,str_backbuch
 call text_str
 mov al,[ST_BODYFS]
 add al,2
 cmp al,18
 jbe .err2_fs_ok
 mov al,18              ; Berkeley endet bei 18 Punkt (1.4.2)
.err2_fs_ok:
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],10
 mov word [ST_TY],60
 cmp byte [ST_DATOK],2
 je .mem
 mov si,str_err_data
 call text_str
 ret
.mem:
 mov si,str_err_mem
 call text_str
 ret

; ---------------------------------------------------------- Liste (Start)
; Links Kategorien (feste Ueberlagerung), rechts Rezepte der
; Auswahl/Suche (scrollen mit dem echten Rollbalken). Darum
; erst die Rezepte zeichnen, dann weissen Grund links und die
; Kategorien darueber, damit Rezepttitel nicht unter den
; Kategorien durchscheinen. Zeile i steht relativ bei
; TEXTY + (i-Top)*LH - FRAC; eine Zeile mehr als sichtbar
; wird gezeichnet, die Ueberlagerungen decken die Reste ab.
draw_list:
 push bp
 mov bp,sp
 sub sp,16
 ; [bp-2]=Kategoriezeile, [bp-4]=Rezeptindex, [bp-6]=x Rezepte,
 ; [bp-8]=y, [bp-10]=FRAC, [bp-12]=Mindest-CATW
 mov bx,BS_FRAC
 call state_read
 mov [bp-10],ax
 ; Kategoriespalte: 30% der Breite, max. 220, aber nie
 ; schmaler als die laengste Kategorie bei aktueller
 ; Schrift braucht (1.4). Mindestmass aus der kalibrierten
 ; echten Berkeley-Breite von "Muffins & Blechkuchen"
 ; (cat_filter_6) plus 18: Text bei x=14, Auswahlbalken
 ; x=8 Breite CATW, Trennlinie CATW+12, Rezepte CATW+18.
 ; Damit endet der Text 16 Einheiten vor der Trennlinie
 ; und 12 vor dem Balkenende. Mindest-CATW je BODYFS:
 ; 10->171, 11->186, 12->201, 13->218, 14->233. Frueher
 ; (30%, min. 120, max. 220, keine Kalibrierung) war die
 ; Spalte bei Fensterbreite knapp ueber 520 nur 156 breit
 ; und die Kategorie ragte ueber Linie und Rezeptspalte.
 ; Auswahlbalken, weisse Ueberlagerung (bis CATW+18),
 ; Trennlinie, Rezept-x und Mausgrenze (start_select:
 ; CATW+12) rechnen alle aus ST_CATW und bleiben so
 ; konsistent.
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov si,cat_filter_6             ; laengste Kategorie
 call text_width_cs              ; Schaetzbreite bei BODYFS
 call calib_width                ; echte Berkeley-Breite
 add ax,18
 mov [bp-12],ax                  ; Mindestbreite der Spalte
 mov ax,[ST_W]
 mov bx,30
 mul bx
 mov bx,100
 xor dx,dx
 div bx
 cmp ax,220
 jbe .catw_hi
 mov ax,220
.catw_hi:
 cmp ax,[bp-12]
 jae .catw_min
 mov ax,[bp-12]                  ; Mindestmass gewinnt
.catw_min:
 ; Extrem schmales Fenster: Spalte so deckeln, dass fuer
 ; die Rezepte noch Platz bleibt (CATW+18+72 <= ST_W).
 ; Dann kuerzt draw_cat_label die Beschriftung sauber vor
 ; der Trennlinie, statt sie ueberlagern zu lassen. Bei
 ; Start-/Normal-/Maximalfenster greift der Deckel nie.
 mov bx,[ST_W]
 sub bx,90
 cmp ax,bx
 jbe .catw_cap
 mov ax,bx
.catw_cap:
 mov [ST_CATW],ax
 add ax,18
 mov [bp-6],ax                   ; x der Rezeptliste
 ; Rezepte (scrollender Teil)
 cmp word [ST_LISTCOUNT],0
 jne .have_recipes
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_DGREY
 mov ax,[bp-6]
 mov [ST_TX],ax
 mov ax,[ST_TEXTY]
 sub ax,[bp-10]
 mov [ST_TY],ax
 cmp byte [ST_CATF],8
 je .no_own
 cmp byte [ST_SEARCHLEN],0
 jne .no_hits
 mov si,str_no_recipes
 call text_str
 jmp .cats
.no_own:
 mov si,str_no_own1
 call text_str
 mov ax,[bp-6]
 mov [ST_TX],ax
 mov ax,[ST_TEXTY]
 add ax,[ST_LH]
 sub ax,[bp-10]
 mov [ST_TY],ax
 mov si,str_no_own2
 call text_str
 jmp .cats
.no_hits:
 mov si,str_no_hits
 call text_str
 jmp .cats
.have_recipes:
 ; Keine Auswahl-sichtbar-halten-Logik hier: die steht im
 ; KEEP-Weg von draw_all (desired_top), sonst wuerde sie den
 ; Rollbalken bei jedem Expose zurueckziehen.
 mov ax,[ST_LISTTOP]
 mov [bp-4],ax                   ; erster Index = Top
.row_loop:
 mov ax,[ST_LISTTOP]
 add ax,[ST_ROWS]
 inc ax                          ; eine Zeile Reserve (FRAC)
 cmp [bp-4],ax
 jae .cats
 mov ax,[bp-4]
 cmp ax,[ST_LISTCOUNT]
 jae .cats
 sub ax,[ST_LISTTOP]
 mul word [ST_LH]
 add ax,[ST_TEXTY]
 sub ax,[bp-10]
 mov [bp-8],ax                   ; y dieser Zeile
 mov ax,[bp-4]
 cmp ax,[ST_LISTSEL]
 jne .row_plain
 mov al,COL_GREY
 call set_color
 mov ax,[bp-6]
 sub ax,4
 mov bx,[bp-8]
 mov cx,[ST_W]
 sub cx,[bp-6]
 sub cx,16                       ; Rand zum echten Rollbalken
 mov dx,[ST_LH]
 call fill_rect
.row_plain:
 ; ID holen und Titel zeichnen
 mov bx,[bp-4]
 add bx,bx
 push es
 mov es,[ST_BUFSEG]
 mov ax,[es:SCR_IDS+bx]
 pop es
 mov [ST_T3],ax                  ; ID merken
 call recipe_title_ptr           ; ST_TXSEG, SI, CX
 jc .row_next
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov ax,[bp-6]
 mov [ST_TX],ax
 mov ax,[bp-8]
 mov [ST_TY],ax
 call text_buf
 cmp word [ST_T3],100
 jb .row_next
 mov byte [ST_TCOL],COL_RED
 mov al,' '
 call text_char
 mov al,' '
 call text_char
 mov al,' '
 call text_char
 mov si,str_own_mark
 call text_str
.row_next:
 inc word [bp-4]
 jmp .row_loop
.cats:
 ; Feste Ueberlagerung links: weisser Grund, dann Kategorien
 mov al,COL_WHITE
 call set_color
 mov ax,8
 mov bx,[ST_TEXTY]
 mov cx,[ST_CATW]
 add cx,10                       ; bis x = CATW+18 (Rezeptanfang)
 mov dx,[ST_TEXTBOT]
 sub dx,bx
 call fill_rect
 mov word [bp-2],0
.cat_loop:
 cmp word [bp-2],9
 jae .cats_done
 mov ax,[bp-2]
 mul word [ST_LH]
 add ax,[ST_TEXTY]
 mov [bp-8],ax
 mov ax,[bp-2]
 cmp al,[ST_CATF]
 jne .cat_plain
 mov al,COL_HILITE
 call set_color
 mov ax,8
 mov bx,[bp-8]
 mov cx,[ST_CATW]
 mov dx,[ST_LH]
 call fill_rect
.cat_plain:
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 mov word [ST_TX],14
 mov ax,[bp-8]
 mov [ST_TY],ax
 mov bx,[bp-2]
 add bx,bx
 mov si,[cs:cat_filter_names+bx]
 cmp word [bp-2],8
 je .cat_own
 call draw_cat_label             ; passt vollstaendig, s. o.
 jmp .cat_next
.cat_own:
 ; "Eigene (n)" als eine Zeile (1.4, s. draw_own_label):
 ; kein stueckweises Zeichnen mit Schaetzvorschueben mehr.
 call draw_own_label
.cat_next:
 inc word [bp-2]
 jmp .cat_loop
.cats_done:
 ; Trennlinie zwischen Kategorien und Rezepten
 mov al,COL_GREY
 call set_color
 mov ax,[ST_CATW]
 add ax,12
 mov bx,[ST_TEXTY]
 mov cx,1
 mov dx,[ST_TEXTBOT]
 sub dx,bx
 call fill_rect
 add sp,16
 pop bp
 ret

; ---------------------------------------------------------- Rezeptansicht
; Eine logische Zeile ausgeben (nur aus draw_recipe, BP-Rahmen dort):
; SI=Text in BUF_CUR, CX=Laenge, AL=Stil
; 0=normal 1=Ueberschrift 2=Zutat 3=Schritt 4=Meta 5=Zwischenkopf
; Rahmen: [bp-2]=y0, [bp-4]=Zeilen bisher, [bp-6]=zeichnen?,
; [bp-8]=Schrittnummer
emit_line:
 push bx
 push dx
 push si
 push di
 push es
 mov [ST_TMPB],al
 mov es,[ST_BUFSEG]
 mov di,SCR_LINE
 ; Vorsatz je Stil
 cmp al,2
 je .bullet
 cmp al,3
 je .step
 jmp .copy_text
.bullet:
 mov byte [es:di],'-'
 inc di
 mov byte [es:di],' '
 inc di
 jmp .copy_text
.step:
 mov ax,[bp-8]
 push cx
 push si
 ; Zahl dezimal in den Puffer schreiben
 xor cx,cx
 mov bx,10
.div:
 xor dx,dx
 div bx
 push dx
 inc cx
 test ax,ax
 jnz .div
.digits:
 pop ax
 add al,'0'
 mov [es:di],al
 inc di
 loop .digits
 pop si
 pop cx
 mov byte [es:di],'.'
 inc di
 mov byte [es:di],' '
 inc di
.copy_text:
 ; Text kopieren, hoechstens bis SCR_LINE+480
 test cx,cx
 jz .copied
.copy_loop:
 cmp di,SCR_LINE+480
 jae .copied
 mov al,[es:si]
 inc si
 mov [es:di],al
 inc di
 dec cx
 jnz .copy_loop
.copied:
 mov byte [es:di],0
 mov ax,di
 sub ax,SCR_LINE
 mov [ST_WV_LEN],ax
 mov word [ST_WV_PTR],SCR_LINE
 ; Einzug und Farbe je Stil
 mov word [ST_WV_X],14
 mov byte [ST_TCOL],COL_BLACK
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 cmp byte [ST_TMPB],1
 je .style_head
 cmp byte [ST_TMPB],2
 je .style_indent
 cmp byte [ST_TMPB],3
 je .style_indent
 cmp byte [ST_TMPB],4
 je .style_meta
 cmp byte [ST_TMPB],5
 je .style_sub
 jmp .style_done
.style_head:
 mov byte [ST_TCOL],COL_RED
 mov al,[ST_BODYFS]
 inc al
 cmp al,18
 jbe .head_fs_ok
 mov al,18              ; Berkeley endet bei 18 Punkt (1.4.2)
.head_fs_ok:
 mov [ST_FSIZE],al
 mov word [ST_WV_X],10
 jmp .style_done
.style_indent:
 mov word [ST_WV_X],32
 jmp .style_done
.style_meta:
 mov byte [ST_TCOL],COL_DGREY
 jmp .style_done
.style_sub:
 mov byte [ST_TCOL],COL_BROWN
 mov word [ST_WV_X],14
.style_done:
 ; Kapazitaet aus nutzbarer Breite
 mov ax,[ST_W]
 sub ax,[ST_WV_X]
 sub ax,24                       ; Reserve: ob die View-Breite den
                                 ; echten Rollbalken schon abzieht,
                                 ; ist offen; konservativ freihalten,
                                 ; damit kein Text unter ihm laeuft
 call px_to_cap
 mov [ST_WV_CAP],ax
 ; Ueberspringen/Zeichnen relativ zur Bildlaufposition
 mov ax,[ST_SCROLL]
 sub ax,[bp-4]
 jnc .skip_pos
 xor ax,ax
.skip_pos:
 mov [ST_WV_SKIP],ax
 mov ax,[bp-4]
 sub ax,[ST_SCROLL]
 jnc .y_pos
 xor ax,ax
.y_pos:
 ; AX = Zeilen ab Bildanfang; y und Restplaetze daraus
 mov bx,ax
 mul word [ST_LH]
 add ax,[bp-2]
 mov [ST_WV_Y],ax
 mov ax,[ST_PAGELINES]
 ; Reservezeile nur bei gebrochener Scrollposition (FRAC>0):
 ; bei FRAC=0 ragte sie sonst halb unter der Hinweiszeile
 ; hervor (seit 1.3 mit kleinerer Schrift sichtbar).
 push bx
 push ax
 mov bx,BS_FRAC
 call state_read
 test ax,ax
 pop ax
 pop bx
 jz .no_reserve
 inc ax
.no_reserve:
 sub ax,bx
 jnc .max_pos
 xor ax,ax
.max_pos:
 cmp ax,255
 jbe .max_ok
 mov ax,255
.max_pos2:
.max_ok:
 mov [ST_WV_MAX],al
 mov al,[bp-6]
 mov [ST_WV_DRAW],al
 call wrap_line                  ; AX = Zeilen dieser logischen Zeile
 add [bp-4],ax
 pop es
 pop di
 pop si
 pop dx
 pop bx
 ret

draw_recipe:
 push bp
 mov bp,sp
 sub sp,20
 ; [bp-2]=y0, [bp-4]=Zeilen bisher, [bp-6]=zeichnen?,
 ; [bp-8]=Schrittnummer, [bp-10]=Cursor, [bp-12]=Ende,
 ; [bp-14]=Abschnitt (0=Meta 1=Zutaten 2=Anleitung), [bp-16]=Pass
 ; [bp-18]=Titelzeiger, [bp-20]=Titellaenge
 mov ax,[ST_CURID]
 call recipe_title_ptr           ; ST_TXSEG, SI, CX
 jc .done
 mov [bp-18],si
 mov [bp-20],cx
 ; Inhaltsbereich unter dem Titel. y0 um FRAC verschoben,
 ; damit die erste Zeile wie in den Listen an ihrer festen
 ; Dokumentposition steht; der Titel wird erst nach dem
 ; Inhalt als feste Ueberlagerung daruebergelegt.
 mov al,[ST_BODYFS]
 xor ah,ah
 add ax,14
 add ax,[ST_TEXTY]
 push ax
 mov bx,BS_FRAC
 call state_read
 pop bx
 sub bx,ax
 mov [bp-2],bx                   ; y0 = bisheriges y0 - FRAC
 mov ax,[ST_TEXTBOT]
 sub ax,[ST_TEXTY]
 mov bx,[ST_BODYFS]
 xor bh,bh
 add bx,14
 sub ax,bx
 xor dx,dx
 div word [ST_LH]
 mov [ST_PAGELINES],ax
 ; Zwei Durchlaeufe: erst zaehlen (Bildlauf klemmen), dann zeichnen
 mov word [bp-16],0
.pass_loop:
 mov word [bp-4],0
 mov ax,[bp-16]
 mov [bp-6],ax                   ; 0=zaehlen, 1=zeichnen
 mov word [bp-14],0
 mov word [bp-8],1
 mov word [bp-10],BUF_CUR
 mov ax,[ST_CURLEN]
 add ax,BUF_CUR
 mov [bp-12],ax
 mov byte [ST_T1],0              ; Zeilennummer 0 = Titel
.line_loop:
 mov si,[bp-10]
 cmp si,[bp-12]
 jae .pass_done
 ; Zeilenende finden
 push es
 mov es,[ST_BUFSEG]
 xor cx,cx
.find_eol:
 mov bx,si
 add bx,cx
 cmp bx,[bp-12]
 jae .eol_found
 mov al,[es:bx]
 test al,al
 jz .eol_found
 cmp al,10
 je .eol_found
 inc cx
 jmp .find_eol
.eol_found:
 pop es
 ; SI=Zeilenanfang, CX=Laenge; Cursor weitersetzen
 mov ax,si
 add ax,cx
 inc ax
 mov [bp-10],ax
 cmp byte [ST_T1],0
 je .skip_line                   ; Titelzeile ist Ueberlagerung
 test cx,cx
 jz .line_loop                   ; Leerzeilen (z. B. End-LF) auslassen
 push si
 push cx
 push es
 mov es,[ST_BUFSEG]
 cmp byte [es:si],'#'
 jne .not_section
 cmp byte [es:si+1],'Z'
 je .sec_ing
 cmp byte [es:si+1],'A'
 je .sec_step
.not_section:
 pop es
 pop cx
 pop si
 cmp word [bp-14],1
 je .ing_line
 cmp word [bp-14],2
 je .step_line
 mov al,4                        ; Meta
 call emit_line
 jmp .line_loop
.sec_ing:
 pop es
 pop cx
 pop si
 mov word [bp-14],1
 xor cx,cx
 mov si,BUF_CUR
 xor al,al
 call emit_line                  ; Leerzeile
 mov si,str_head_ing
 call emit_cs_line_head
 jmp .line_loop
.sec_step:
 pop es
 pop cx
 pop si
 mov word [bp-14],2
 mov word [bp-8],1
 xor cx,cx
 mov si,BUF_CUR
 xor al,al
 call emit_line
 mov si,str_head_steps
 call emit_cs_line_head
 jmp .line_loop
.ing_line:
 ; Zwischenueberschrift? Zeile endet mit ':' und beginnt
 ; nicht mit einer Ziffer (z. B. "Fuer den Teig:")
 push si
 push cx
 push es
 mov es,[ST_BUFSEG]
 mov bx,si
 add bx,cx
 dec bx
 cmp byte [es:bx],':'
 jne .ing_normal
 mov al,[es:si]
 cmp al,'0'
 jb .ing_sub
 cmp al,'9'
 jbe .ing_normal
.ing_sub:
 pop es
 pop cx
 pop si
 mov al,5
 call emit_line
 jmp .line_loop
.ing_normal:
 pop es
 pop cx
 pop si
 mov al,2
 call emit_line
 jmp .line_loop
.step_line:
 mov al,3
 call emit_line
 inc word [bp-8]
 jmp .line_loop
.skip_line:
 mov byte [ST_T1],1
 jmp .line_loop
.pass_done:
 cmp word [bp-16],0
 jne .drawn
 mov ax,[bp-4]
 mov [ST_TOTALLINES],ax
 ; Bildlauf klemmen: Top hoechstens Gesamt - sichtbar
 mov ax,[ST_TOTALLINES]
 sub ax,[ST_PAGELINES]
 jnc .max_scroll
 xor ax,ax
.max_scroll:
 cmp [ST_SCROLL],ax
 jbe .scroll_ok
 mov [ST_SCROLL],ax
.scroll_ok:
 mov word [bp-16],1
 jmp .pass_loop
.drawn:
 ; Feste Titel-Ueberlagerung: weisser Grund ueber der
 ; Titelzone, dann der Titel gross (bei Bedarf kleiner,
 ; bis er passt), damit scrollende Zeilen nicht durchscheinen.
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 mov bx,[ST_TEXTY]
 mov cx,[ST_W]
 mov dx,[ST_BODYFS]
 xor dh,dh
 add dx,14
 call fill_rect
 ; Titelzeiger frisch holen: ST_TXSEG zeigt nach den
 ; Durchlaeufen auf den Hauptpuffer, der Titel eingebauter
 ; Rezepte liegt aber im Rezeptpuffer.
 mov ax,[ST_CURID]
 call recipe_title_ptr
 jc .done
 mov [bp-18],si
 mov [bp-20],cx
 mov al,[ST_BODYFS]
 add al,4
 cmp al,18
 jbe .rtitle_fs_ok
 mov al,18              ; Berkeley endet bei 18 Punkt (1.4.2)
.rtitle_fs_ok:
 mov [ST_FSIZE],al
.title_fit:
 mov si,[bp-18]
 mov cx,[bp-20]
 call text_width_buf
 call calib_width                ; echte Titelbreite (1.4)
 mov bx,[ST_W]
 sub bx,30
 cmp ax,bx
 jbe .title_draw
 cmp byte [ST_FSIZE],10
 jbe .title_draw
 dec byte [ST_FSIZE]
 jmp .title_fit
.title_draw:
 mov byte [ST_TCOL],COL_RED
 mov word [ST_TX],10
 mov ax,[ST_TEXTY]
 mov [ST_TY],ax
 mov si,[bp-18]
 mov cx,[bp-20]
 call text_buf
.done:
 add sp,20
 pop bp
 ret

; Ueberschrift aus Codesegment-Text ausgeben (SI), Stil 1.
; Kopiert den Text erst in SCR_LINE2 und ruft emit_line mit
; demselben BP-Rahmen wie draw_recipe.
emit_cs_line_head:
 push cx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_LINE2
 xor cx,cx
.copy:
 mov al,[cs:si]
 test al,al
 jz .copied
 mov [es:di],al
 inc si
 inc di
 inc cx
 jmp .copy
.copied:
 mov si,SCR_LINE2
 mov al,1
 call emit_line
 pop es
 pop di
 pop si
 pop cx
 ret

; ---------------------------------------------------------- Einkaufsliste
; Eintrag: Byte0=abgehakt, Byte1=Laenge, ab Byte2 Text (max. 62)
; Zeile i relativ bei TEXTY + (i-Top)*LH - FRAC (echter
; Rollbalken), eine Zeile Reserve fuer den FRAC-Rest.
draw_shop:
 push bp
 mov bp,sp
 sub sp,12
 ; [bp-2]=Index, [bp-4]=y, [bp-6]=Eintrag-Offset, [bp-8]=FRAC
 mov bx,BS_FRAC
 call state_read
 mov [bp-8],ax
 cmp word [ST_SHOPCOUNT],0
 jne .have_items
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_DGREY
 mov word [ST_TX],14
 mov ax,[ST_TEXTY]
 sub ax,[bp-8]
 mov [ST_TY],ax
 mov si,str_shop_empty1
 call text_str
 mov word [ST_TX],14
 mov ax,[ST_TEXTY]
 add ax,[ST_LH]
 sub ax,[bp-8]
 mov [ST_TY],ax
 mov si,str_shop_empty2
 call text_str
 jmp .done
.have_items:
 ; Auswahl sichtbar halten steht im KEEP-Weg (desired_top),
 ; hier wuerde es den Rollbalken bekaempfen.
 mov ax,[ST_SHOPTOP]
 mov [bp-2],ax
.row_loop:
 mov ax,[ST_SHOPTOP]
 add ax,[ST_ROWS]
 inc ax                          ; Reservezeile
 cmp [bp-2],ax
 jae .done
 mov ax,[bp-2]
 cmp ax,[ST_SHOPCOUNT]
 jae .done
 mov bx,SHOP_ITEM
 mul bx
 add ax,BUF_SHOP
 mov [bp-6],ax
 mov ax,[bp-2]
 sub ax,[ST_SHOPTOP]
 mul word [ST_LH]
 add ax,[ST_TEXTY]
 sub ax,[bp-8]
 mov [bp-4],ax
 mov ax,[bp-2]
 cmp ax,[ST_SHOPSEL]
 jne .row_plain
 mov al,COL_GREY
 call set_color
 mov ax,10
 mov bx,[bp-4]
 mov cx,[ST_W]
 sub cx,36                       ; Reserve zum echten Rollbalken
 mov dx,[ST_LH]
 call fill_rect
.row_plain:
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 ; Kaestchen [ ] oder [x]
 mov word [ST_TX],14
 mov ax,[bp-4]
 mov [ST_TY],ax
 push es
 mov es,[ST_BUFSEG]
 mov bx,[bp-6]
 cmp byte [es:bx],0
 pop es
 je .unchecked
 mov byte [ST_TCOL],COL_RED
 mov si,str_box_checked
 call text_str
 mov byte [ST_TCOL],COL_DGREY
 jmp .item_text
.unchecked:
 mov byte [ST_TCOL],COL_BLACK
 mov si,str_box_empty
 call text_str
 mov byte [ST_TCOL],COL_BLACK
.item_text:
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
 mov si,[bp-6]
 add si,2
 push es
 mov es,[ST_BUFSEG]
 mov bx,[bp-6]
 xor ch,ch
 mov cl,[es:bx+1]
 pop es
 call text_buf
 inc word [bp-2]
 jmp .row_loop
.done:
 add sp,12
 pop bp
 ret

; ---------------------------------------------------------- Zutatenwahl
; Eintrag in BUF_PICK: Offset dw (in BUF_CUR), Laenge dw,
; gewaehlt db, Ueberschrift db. Kopfzeile fest (Ueberlagerung),
; Zeilen scrollen: Zeile i relativ bei
; TEXTY + LH + (i-Top)*LH - FRAC, sichtbar ROWS-1 plus Reserve.
draw_pick:
 push bp
 mov bp,sp
 sub sp,12
 ; [bp-2]=Index, [bp-4]=y, [bp-6]=Eintrag, [bp-8]=FRAC
 mov bx,BS_FRAC
 call state_read
 mov [bp-8],ax
 mov ax,[ST_ROWS]
 dec ax
 mov [ST_T3],ax                  ; sichtbare Zutatenzeilen
 xor ah,ah
 mov al,[ST_PICKTOP]
 mov [bp-2],ax
.row_loop:
 xor ah,ah
 mov al,[ST_PICKTOP]
 add ax,[ST_T3]
 inc ax                          ; Reservezeile
 cmp [bp-2],ax
 jae .head
 xor bh,bh
 mov bl,[ST_PICKCOUNT]
 cmp [bp-2],bx
 jae .head
 mov ax,[bp-2]
 mov bx,6
 mul bx
 add ax,BUF_PICK
 mov [bp-6],ax
 mov ax,[bp-2]
 xor bh,bh
 mov bl,[ST_PICKTOP]
 sub ax,bx
 mul word [ST_LH]
 add ax,[ST_TEXTY]
 add ax,[ST_LH]
 sub ax,[bp-8]
 mov [bp-4],ax
 mov ax,[bp-2]
 xor bh,bh
 mov bl,[ST_PICKSEL]
 cmp ax,bx
 jne .row_plain
 mov al,COL_GREY
 call set_color
 mov ax,10
 mov bx,[bp-4]
 mov cx,[ST_W]
 sub cx,36                       ; Reserve zum echten Rollbalken
 mov dx,[ST_LH]
 call fill_rect
.row_plain:
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 push es
 mov es,[ST_BUFSEG]
 mov bx,[bp-6]
 cmp byte [es:bx+5],0
 pop es
 jne .heading_row
 mov word [ST_TX],14
 mov ax,[bp-4]
 mov [ST_TY],ax
 push es
 mov es,[ST_BUFSEG]
 mov bx,[bp-6]
 cmp byte [es:bx+4],0
 pop es
 je .unchecked
 mov byte [ST_TCOL],COL_RED
 mov si,str_box_checked
 call text_str
 jmp .item_text
.unchecked:
 mov byte [ST_TCOL],COL_BLACK
 mov si,str_box_empty
 call text_str
.item_text:
 mov byte [ST_TCOL],COL_BLACK
 jmp .draw_text
.heading_row:
 mov byte [ST_TCOL],COL_BROWN
 mov word [ST_TX],14
 mov ax,[bp-4]
 mov [ST_TY],ax
.draw_text:
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
 push es
 mov es,[ST_BUFSEG]
 mov bx,[bp-6]
 mov si,[es:bx]
 mov cx,[es:bx+2]
 pop es
 ; Text auf Fensterbreite kuerzen (Schaetzung ueber Kapazitaet)
 push si
 push cx
 call text_width_buf
 call calib_width                ; echte Breite (1.4)
 mov bx,[ST_W]
 sub bx,80
 cmp ax,bx
 pop cx
 pop si
 jbe .fits
 ; Zeichenweise kuerzen, bis es passt
.trim:
 cmp cx,4
 jbe .fits
 dec cx
 push si
 push cx
 call text_width_buf
 call calib_width                ; echte Breite (1.4)
 mov bx,[ST_W]
 sub bx,80
 cmp ax,bx
 pop cx
 pop si
 ja .trim
.fits:
 call text_buf
 inc word [bp-2]
 jmp .row_loop
.head:
 ; Feste Kopfzeile als Ueberlagerung: weisser Grund, dann
 ; "Fuer: <Rezepttitel>", damit Zeilen nicht durchscheinen.
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 mov bx,[ST_TEXTY]
 mov cx,[ST_W]
 mov dx,[ST_LH]
 call fill_rect
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_DGREY
 mov word [ST_TX],14
 mov ax,[ST_TEXTY]
 mov [ST_TY],ax
 mov si,str_pick_hint
 call text_str
 mov ax,[ST_CURID]
 call recipe_title_ptr
 jc .done
 mov byte [ST_TCOL],COL_RED
 call text_buf
.done:
 add sp,12
 pop bp
 ret

; ---------------------------------------------------------- Unterer Bereich
; Statuszeile und Eingabe-/Hinweisfeld (die Knoepfe sind seit
; 1.2 echte GenTrigger unter der View, siehe act_bar)
draw_bottom:
 push bp
 mov bp,sp
 sub sp,12
 ; [bp-2]=Knopfindex, [bp-4]=Knopf-x, [bp-6]=Beschriftung
 ; Feste Ueberlagerung: weisser Grund ueber den unteren
 ; Bereich, damit scrollender Inhalt nicht durchscheint.
 mov al,COL_WHITE
 call set_color
 xor ax,ax
 mov bx,[ST_TEXTBOT]             ; ab Zeilenraster-Unterkante
 mov cx,[ST_W]
 mov dx,[ST_H]
 sub dx,bx
 call fill_rect
 ; Status
 mov al,[ST_BODYFS]
 dec al
 cmp al,9
 jae .sfs_ok
 mov al,9
.sfs_ok:
 mov [ST_FSIZE],al
 push es
 mov es,[ST_BUFSEG]
 cmp byte [es:SCR_STATUS],0
 pop es
 je .default_status
 mov al,[ST_STATUSCOL]
 mov [ST_TCOL],al
 mov word [ST_TX],10
 mov ax,[ST_H]
 sub ax,52
 mov [ST_TY],ax
 mov si,SCR_STATUS
 call text_bufz
 jmp .input
.default_status:
 mov byte [ST_TCOL],COL_DGREY
 mov word [ST_TX],10
 mov ax,[ST_H]
 sub ax,52
 mov [ST_TY],ax
 mov bx,[ST_MODE]
 xor bh,bh
 add bx,bx
 mov si,[cs:mode_hints+bx]
 call text_str
.input:
 ; Feldrahmen
 mov al,COL_DGREY
 call set_color
 mov ax,10
 mov bx,[ST_H]
 sub bx,32
 mov cx,[ST_W]
 sub cx,20
 mov dx,26
 call draw_frame
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 cmp byte [ST_MODE],MODE_LIST
 je .search_field
 cmp byte [ST_MODE],MODE_SHOP
 je .shop_field
 ; Sonst: Hinweistext im Feld
 mov byte [ST_TCOL],COL_DGREY
 mov word [ST_TX],16
 mov ax,[ST_H]
 sub ax,27
 mov [ST_TY],ax
 mov bx,[ST_MODE]
 xor bh,bh
 add bx,bx
 mov si,[cs:field_hints+bx]
 call text_str
 jmp .done
.search_field:
 mov byte [ST_TCOL],COL_RED
 mov word [ST_TX],16
 mov ax,[ST_H]
 sub ax,27
 mov [ST_TY],ax
 mov si,str_search_label
 call text_str
 mov byte [ST_TCOL],COL_BLACK
 mov si,SCR_SEARCH
 call text_bufz
 mov al,'_'
 call text_char
 jmp .done
.shop_field:
 mov byte [ST_TCOL],COL_RED
 mov word [ST_TX],16
 mov ax,[ST_H]
 sub ax,27
 mov [ST_TY],ax
 mov si,str_shop_label
 call text_str
 mov byte [ST_TCOL],COL_BLACK
 mov si,SCR_SHOPIN
 call text_bufz
 mov al,'_'
 call text_char
.done:
 add sp,12
 pop bp
 ret

; Beschriftung fuer Knopf AX=0..5 im aktuellen Modus -> SI
; (Rueckfrage ueberschreibt Knopf 0/1 mit Ja/Nein, Rest leer;
; Mengen-Knopf in der Zutatenwahl ist dynamisch)
button_label:
 push bx
 push ax
 cmp byte [ST_CONFIRM],0
 je .normal
 cmp ax,0
 je .yes
 cmp ax,1
 je .no
 mov si,str_empty
 jmp .out
.yes:
 mov si,str_btn_yes
 jmp .out
.no:
 mov si,str_btn_no
 jmp .out
.normal:
 cmp byte [ST_MODE],MODE_PICK
 jne .table
 cmp ax,3
 jne .table
 xor bh,bh
 mov bl,[ST_FACTOR]
 add bx,bx
 mov si,[cs:factor_labels+bx]
 jmp .out
.table:
 mov bx,ax
 add bx,bx
 push bx
 mov bl,[ST_MODE]
 xor bh,bh
 mov ax,bx
 mov bx,12
 mul bx                          ; Modus * 6 Worte
 pop bx
 add bx,ax
 mov si,[cs:button_table+bx]
.out:
 pop ax
 pop bx
 ret

; ---------------------------------------------------------- Editor
; Feldgeometrie fuer die Maus (x,y,Breite,Hoehe je Feld) liegt
; im Pick-Puffer, der im Editor nicht gebraucht wird.
%define ED_GEOM (BUF_PICK+0x300)
; Feldtabelle: Offset, Groesse, Beschriftung (Kategorie = Feld 0
; ohne Textpuffer)
edit_fields:
 dw ED_TITLE, 64, str_ed_title
 dw ED_META1, 96, str_ed_meta1
 dw ED_META2, 128, str_ed_meta2
 dw ED_ING, 1216, str_ed_ing
 dw ED_STEP, 2080, str_ed_step

; Textlaenge eines Editorfelds: SI=Offset -> AX
field_len:
 push bx
 push es
 mov es,[ST_BUFSEG]
 xor ax,ax
.loop:
 mov bx,si
 add bx,ax
 cmp byte [es:bx],0
 je .done
 inc ax
 cmp ax,2200
 jb .loop
.done:
 pop es
 pop bx
 ret

; Zahl dezimal an ES:DI anhaengen, DI rueckt vor.
; Fuer den Editor-Zaehler: die ganze "(n/max)"-Zeile wird
; erst in SCR_LINE zusammengesetzt und einteilig gezeichnet,
; weil Ziffern und "/" in Berkeley echt breiter sind als
; selbst die kalibrierte Schaetzung je Einzelzeichen
; (stueckweise ueberlappten sie weiter, Basebox 1.4).
buf_num:
 push bx
 push cx
 push dx
 xor cx,cx
 mov bx,10
.div:
 xor dx,dx
 div bx
 push dx
 inc cx
 test ax,ax
 jnz .div
.out:
 pop ax
 add al,'0'
 mov [es:di],al
 inc di
 loop .out
 pop dx
 pop cx
 pop bx
 ret

draw_edit:
 push bp
 mov bp,sp
 sub sp,20
 ; [bp-2]=y, [bp-4]=Feld, [bp-6]=Boxhoehe, [bp-8]=Textoffset
 ; [bp-10]=sichtbare Zeilen mehrzeilig, [bp-12]=Zeile
 mov ax,[ST_TEXTY]
 mov [bp-2],ax
 mov word [bp-4],0
.field_loop:
 cmp word [bp-4],6
 jae .done
 ; Boxhoehe: Felder 0..3 einzeilig, 4/5 teilen den Rest
 cmp word [bp-4],4
 jae .multi_h
 mov ax,[ST_LH]
 add ax,8
 cmp word [ST_H],400
 jae .single_h
 sub ax,6                        ; kleines Fenster: kompakt,
.single_h:                       ; sonst fallen Zutaten/Anleitung
 mov [bp-6],ax                   ; unter den unteren Bereich
 jmp .h_done
.multi_h:
 mov ax,[ST_TEXTBOT]
 cmp word [ST_H],400
 jae .multi_bot
 add ax,40                       ; kleines Fenster: Zutaten und
.multi_bot:                      ; Anleitung bis ueber die
 sub ax,[bp-2]                   ; Statuszeile (Knoepfe bleiben frei)
 sub ax,18                       ; Beschriftung
 cmp byte [ST_BODYFS],18
 jb .multi_lab18
 sub ax,4                        ; 1.4.2: Beschriftung 17 Punkt,
                                 ; Vorschub 20 statt 16 (s. u.)
.multi_lab18:
 cmp word [ST_H],400
 jae .multi_sub
 add ax,6
.multi_sub:
 cmp word [bp-4],4
 jne .last_h
 shr ax,1
 sub ax,9
 cmp byte [ST_BODYFS],18
 jb .multi_half18
 sub ax,2                        ; halber Beschriftungsvorschub
.multi_half18:
 cmp word [ST_H],400
 jae .last_h
 add ax,3
.last_h:
 mov [bp-6],ax
.h_done:
 ; Beschriftung
 mov al,[ST_BODYFS]
 dec al
 cmp al,9
 jae .lfs_ok
 mov al,9
.lfs_ok:
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_DGREY
 mov ax,[bp-4]
 cmp al,[ST_EDITFIELD]
 jne .label_plain
 mov byte [ST_TCOL],COL_RED
.label_plain:
 mov word [ST_TX],10
 mov ax,[bp-2]
 mov [ST_TY],ax
 cmp word [bp-4],0
 je .label_cat
 mov bx,[bp-4]
 dec bx
 mov ax,bx
 mov bx,6
 mul bx
 mov bx,ax
 mov si,[cs:edit_fields+bx+4]
 call text_str
 ; Zeichenanzahl daneben, einteilig "(n/max)" in SCR_LINE
 ; (SCR_LINE ist im Editor frei; s. buf_num)
 mov bx,[bp-4]
 dec bx
 mov ax,bx
 mov bx,6
 mul bx
 mov bx,ax
 mov si,[cs:edit_fields+bx]
 mov [bp-8],si
 call field_len
 mov [ST_T3],ax                  ; aktuelle Laenge
 mov bx,[bp-4]
 dec bx
 mov ax,bx
 mov bx,6
 mul bx
 mov bx,ax
 mov ax,[cs:edit_fields+bx+2]
 dec ax
 mov [ST_T4],ax                  ; Hoechstlaenge
 push es
 push di
 mov es,[ST_BUFSEG]
 mov di,SCR_LINE
 mov byte [es:di],'('
 inc di
 mov ax,[ST_T3]
 call buf_num
 mov byte [es:di],'/'
 inc di
 mov ax,[ST_T4]
 call buf_num
 mov byte [es:di],')'
 inc di
 mov byte [es:di],0
 pop di
 pop es
 mov ax,[ST_W]
 sub ax,110
 cmp byte [ST_BODYFS],18
 jb .counter_x_ok
 sub ax,40               ; 1.4.2: Zaehler in 17 Punkt ist
                         ; ca. 131 breit, sonst ragt er rechts raus
.counter_x_ok:
 mov [ST_TX],ax
 mov si,SCR_LINE
 call text_bufz
 jmp .label_done
.label_cat:
 mov si,str_ed_cat
 call text_str
.label_done:
 add word [bp-2],16
 cmp byte [ST_BODYFS],18
 jb .label_adv18
 add word [bp-2],4       ; 1.4.2: Beschriftung 17 Punkt
.label_adv18:
 cmp word [ST_H],400
 jae .label_adv
 sub word [bp-2],4
.label_adv:
 ; Geometrie merken
 push es
 mov es,[ST_BUFSEG]
 mov bx,[bp-4]
 mov ax,bx
 mov bx,8
 mul bx
 mov bx,ax
 mov word [es:ED_GEOM+bx],10
 mov ax,[bp-2]
 mov [es:ED_GEOM+bx+2],ax
 mov ax,[ST_W]
 sub ax,20
 mov [es:ED_GEOM+bx+4],ax
 mov ax,[bp-6]
 mov [es:ED_GEOM+bx+6],ax
 pop es
 ; Rahmen (rot wenn aktiv)
 mov al,COL_DGREY
 mov bx,[bp-4]
 cmp bl,[ST_EDITFIELD]
 jne .frame
 mov al,COL_RED
.frame:
 call set_color
 mov ax,10
 mov bx,[bp-2]
 mov cx,[ST_W]
 sub cx,20
 mov dx,[bp-6]
 call draw_frame
 ; Inhalt
 mov al,[ST_BODYFS]
 mov [ST_FSIZE],al
 mov byte [ST_TCOL],COL_BLACK
 cmp word [bp-4],0
 je .cat_value
 cmp word [bp-4],4
 jae .multi_value
 ; Einzeilig: Text ggf. von hinten zeigen
 mov si,[bp-8]
 call field_len
 mov cx,ax
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
.trim_single:
 push si
 push cx
 call text_width_buf
 call calib_width                ; echte Breite (1.4)
 mov bx,[ST_W]
 sub bx,44
 cmp ax,bx
 pop cx
 pop si
 jbe .single_draw
 inc si
 dec cx
 jmp .trim_single
.single_draw:
 mov word [ST_TX],16
 mov ax,[bp-2]
 add ax,4
 mov [ST_TY],ax
 test cx,cx
 jz .single_cursor
 call text_buf
.single_cursor:
 mov ax,[bp-4]
 cmp al,[ST_EDITFIELD]
 jne .field_done
 mov al,'_'
 call text_char
 jmp .field_done
.cat_value:
 mov word [ST_TX],16
 mov ax,[bp-2]
 add ax,4
 mov [ST_TY],ax
 mov si,str_cat_left
 call text_str
 xor bh,bh
 mov bl,[ST_EDITCAT]
 add bx,bx
 mov si,[cs:cat_names+bx]
 call text_str
 mov si,str_cat_right
 call text_str
 jmp .field_done
.multi_value:
 ; Sichtbare Zeilen und Gesamtzahl bestimmen, letzte zeigen
 mov ax,[bp-6]
 sub ax,8
 xor dx,dx
 div word [ST_LH]
 mov [bp-10],ax
 mov si,[bp-8]
 call count_lines                ; AX = Zeilen
 sub ax,[bp-10]
 jnc .skip_ok
 xor ax,ax
.skip_ok:
 mov [ST_T3],ax                  ; zu ueberspringende Zeilen
 mov si,[bp-8]
 mov word [bp-12],0
.mline_loop:
 push es
 mov es,[ST_BUFSEG]
 cmp byte [es:si],0
 pop es
 je .mlines_done
 ; Zeilenende
 push es
 mov es,[ST_BUFSEG]
 xor cx,cx
.mfind:
 mov bx,si
 add bx,cx
 mov al,[es:bx]
 test al,al
 jz .mfound
 cmp al,10
 je .mfound
 inc cx
 jmp .mfind
.mfound:
 pop es
 cmp word [ST_T3],0
 je .mdraw
 dec word [ST_T3]
 jmp .mnext
.mdraw:
 mov ax,[bp-12]
 cmp ax,[bp-10]
 jae .mlines_done
 push si
 push cx
 mov ax,[ST_BUFSEG]
 mov [ST_TXSEG],ax
.mtrim:
 push si
 push cx
 call text_width_buf
 call calib_width                ; echte Breite (1.4)
 mov bx,[ST_W]
 sub bx,44
 cmp ax,bx
 pop cx
 pop si
 jbe .mdraw2
 cmp cx,4
 jbe .mdraw2
 dec cx
 jmp .mtrim
.mdraw2:
 mov word [ST_TX],16
 mov ax,[bp-12]
 mul word [ST_LH]
 add ax,[bp-2]
 add ax,4
 mov [ST_TY],ax
 test cx,cx
 jz .mdrawn
 call text_buf
.mdrawn:
 pop cx
 pop si
 inc word [bp-12]
.mnext:
 add si,cx
 push es
 mov es,[ST_BUFSEG]
 cmp byte [es:si],10
 pop es
 jne .mlines_done
 inc si
 jmp .mline_loop
.mlines_done:
 ; Cursor ans Ende der letzten sichtbaren Zeile
 mov ax,[bp-4]
 cmp al,[ST_EDITFIELD]
 jne .field_done
 cmp word [bp-12],0
 je .cursor_first
 mov ax,[bp-12]
 dec ax
 mul word [ST_LH]
 add ax,[bp-2]
 add ax,4
 mov [ST_TY],ax
 mov al,'_'
 call text_char
 jmp .field_done
.cursor_first:
 mov word [ST_TX],16
 mov ax,[bp-2]
 add ax,4
 mov [ST_TY],ax
 mov al,'_'
 call text_char
.field_done:
 mov ax,[bp-6]
 add ax,4
 add [bp-2],ax
 inc word [bp-4]
 jmp .field_loop
.done:
 add sp,20
 pop bp
 ret

; Zeilen in einem Editorfeld zaehlen: SI=Offset -> AX
; (leerer Text = 1 Zeile, abschliessendes LF zaehlt nicht doppelt)
count_lines:
 push bx
 push es
 mov es,[ST_BUFSEG]
 mov ax,1
 xor bx,bx
.loop:
 push bx
 add bx,si
 cmp byte [es:bx],0
 pop bx
 je .done
 push bx
 add bx,si
 cmp byte [es:bx],10
 pop bx
 jne .next
 inc ax
.next:
 inc bx
 cmp bx,2200
 jb .loop
.done:
 ; Endet der Text mit LF, ist die letzte leere Zeile die
 ; aktuelle Eingabezeile und zaehlt mit.
 pop es
 pop bx
 ret

; ---------------------------------------------------------------- Aktionen
open_selected:
 call selected_id
 jc .empty
 mov [ST_CURID],ax
 call load_current
 jc .err
 mov word [ST_SCROLL],0
 mov byte [ST_MODE],MODE_RECIPE
 call status_clear
 call keep_set                   ; Rezept von vorn, auch beim
 ret                             ; Wechsel aus der Rezeptansicht
.empty:
 mov si,str_no_selection
 call set_error
 ret
.err:
 mov si,str_err_recipe
 call set_error
 ret

; Naechstes/voriges Rezept in der gefilterten Liste (AL=+1/-1)
recipe_step:
 push bx
 push cx
 push es
 mov cl,al
 mov es,[ST_BUFSEG]
 xor bx,bx
.find:
 cmp bx,[ST_LISTCOUNT]
 jae .done
 mov ax,bx
 add ax,ax
 push bx
 mov bx,ax
 mov ax,[es:SCR_IDS+bx]
 pop bx
 cmp ax,[ST_CURID]
 je .found
 inc bx
 jmp .find
.found:
 cmp cl,1
 je .fwd
 test bx,bx
 jz .done
 dec bx
 jmp .open
.fwd:
 inc bx
 cmp bx,[ST_LISTCOUNT]
 jae .done
.open:
 mov [ST_LISTSEL],bx
 pop es
 pop cx
 pop bx
 call open_selected
 ret
.done:
 pop es
 pop cx
 pop bx
 ret

; Echten Hilfedialog der Oberflaeche oeffnen (GenTextDisplay,
; Chunk 54h, F1 ist dort als Accel hinterlegt). Kein eigener
; Hilfe-Modus mehr; der Dialog schliesst sich selbst, der
; Modus dahinter bleibt unveraendert.
goto_help:
 mov ax,0x4197                   ; MSG_GEN_INTERACTION_INITIATE
 mov si,CHUNK_HELP
 call ui_call
 ret

; ---------------------------------------------------------- Menue
; Alle Menue-Trigger (Datei-Menue und Info) senden Nachricht
; 0C10h an den Prozess, DX = Chunk des Senders:
;   32h Rezept oeffnen      36h Neues eigenes Rezept
;   3Ah Eigenes aendern     3Eh Eigenes loeschen
;   46h Einkaufsliste       4Ah Druckdatei schreiben
;   78h Info ueber Backbuch (im Datei-Menue)  8Ah OK im Info
;   9Ah..AEh die sechs echten Knoepfe der Leiste (act_button)
; Info geht immer (auch bei Datenfehler/Rueckfrage), Knoepfe
; auch bei Rueckfrage (Ja/Nein), Menuepunkte nur ohne
; Datenfehler und ohne offene Rueckfrage.
; Im Editor mit ungespeicherten Aenderungen wird keine Aktion
; ausgefuehrt, die den Editor verlassen oder das Rezept
; loeschen wuerde, sonst gingen Eingaben verloren.
menu_action:
 push es
 pop ds
 cmp dx,0x8a
 je .info_ok
 cmp dx,0x78
 je .info_open
 cmp dx,BTN0
 jb .menu_items
 cmp dx,BTN0+28
 ja .bb_menu
 ; Echter Knopf der festen Leiste: Index aus dem Chunk.
 ; Bei Datenfehler geht nur der Hilfe-Knopf (Index 7), bei
 ; offener Rueckfrage nur Hilfe (Ja/Nein per Eingabe/Esc
 ; oder Backbuch-Menue).
 mov ax,dx
 sub ax,BTN0
 shr ax,1
 shr ax,1
 cmp byte [ST_DATOK],0
 jne .btn_help_only
 cmp byte [ST_CONFIRM],0
 je .btn_go
.btn_help_only:
 cmp ax,7
 jne .done
.btn_go:
 call act_bar
 jmp .redraw
.bb_menu:
 ; Backbuch-Menue (Chunks C8h..F8h): modus-spezifische
 ; Aktionen, die frueher auf den gezeichneten Knoepfen lagen.
 cmp dx,0xc8
 jb .menu_items
 cmp dx,0xf8
 ja .menu_items
 cmp dx,0xf4
 je .confirm_yes_menu
 cmp dx,0xf8
 je .confirm_no_menu
 cmp byte [ST_DATOK],0
 jne .done
 cmp byte [ST_CONFIRM],0
 jne .done
 ; Chunk -> (Modus, act_button-Index) ueber Tabelle
 mov bx,dx
 sub bx,0xc8
 shr bx,1
 shr bx,1                       ; Eintrag 0..10
 add bx,bx
 mov ax,[cs:bb_menu_table+bx]    ; AL=Modus, AH=Index
 cmp al,[ST_MODE]
 jne .wrong_mode
 mov al,ah
 xor ah,ah
 call act_button
 jmp .redraw
.wrong_mode:
 mov si,str_menu_wrong
 call set_error
 jmp .redraw
.confirm_yes_menu:
 cmp byte [ST_CONFIRM],0
 je .wrong_mode
 xor ax,ax
 call act_button                 ; Rueckfrage: Ja
 jmp .redraw
.confirm_no_menu:
 cmp byte [ST_CONFIRM],0
 je .wrong_mode
 mov ax,1
 call act_button                 ; Rueckfrage: Nein
 jmp .redraw
.menu_items:
 cmp byte [ST_DATOK],0
 jne .done                       ; Datenfehler: nur Info/Hilfe
 cmp byte [ST_CONFIRM],0
 jne .done                       ; Rueckfrage offen: erst antworten
 ; Editor-Schutz: Aktionen, die den Editor verlassen wuerden
 cmp byte [ST_MODE],MODE_EDIT
 jne .dispatch
 cmp byte [ST_EDITDIRTY],0
 je .dispatch
 cmp dx,0x32
 je .edit_dirty
 cmp dx,0x36
 je .edit_dirty
 cmp dx,0x3a
 je .edit_dirty
 cmp dx,0x3e
 je .edit_dirty
 cmp dx,0x46
 je .edit_dirty
 jmp .dispatch                   ; Druckdatei geht auch im Editor
.edit_dirty:
 mov si,str_err_edit_dirty
 call set_error
 jmp .redraw
.dispatch:
 cmp dx,0x32
 je .open
 cmp dx,0x36
 je .new
 cmp dx,0x3a
 je .edit
 cmp dx,0x3e
 je .delete
 cmp dx,0x46
 je .shop
 cmp dx,0x4a
 je .print
 jmp .done                       ; unbekannter Sender: nichts
.open:
 cmp byte [ST_MODE],MODE_LIST
 je .open_go
 mov si,str_menu_only_list
 call set_error
 jmp .redraw
.open_go:
 call open_selected
 jmp .redraw
.new:
 call edit_new
 jmp .redraw
.edit:
 cmp byte [ST_MODE],MODE_LIST
 je .edit_list
 cmp byte [ST_MODE],MODE_RECIPE
 je .edit_recipe
 mov si,str_menu_edit_where
 call set_error
 jmp .redraw
.edit_list:
 call edit_selected
 jmp .redraw
.edit_recipe:
 call edit_current
 jmp .redraw
.delete:
 cmp byte [ST_MODE],MODE_LIST
 je .delete_go
 cmp byte [ST_MODE],MODE_RECIPE
 je .delete_recipe
 mov si,str_menu_delete_where
 call set_error
 jmp .redraw
.delete_recipe:
 ; Auswahl auf das aktuelle Rezept setzen, damit die
 ; Rueckfrage (ask_delete_own) das richtige meint.
 call select_current
 jc .delete_where
.delete_go:
 call ask_delete_own
 jmp .redraw
.delete_where:
 mov si,str_menu_delete_where
 call set_error
 jmp .redraw
.shop:
 mov byte [ST_MODE],MODE_SHOP
 call status_clear
 jmp .redraw
.print:
 call print_shop_txt
.redraw:
 call redraw_full
.done:
 retf
.info_open:
 ; Info-Zeichen setzen, damit view_exposed die Info-View
 ; erkennt, dann den GenSummons-Dialog oeffnen.
 mov bx,BS_INFO
 mov ax,1
 call state_write
 mov ax,0x4197                   ; MSG_GEN_INTERACTION_INITIATE
 mov si,CHUNK_INFO
 call ui_call
 retf
.info_ok:
 ; OK schliesst den Dialog selbst; hier nur das Zeichen
 ; loeschen (view_closed raeumt notfalls auch auf).
 mov bx,BS_INFO
 xor ax,ax
 call state_write
 retf

; Auswahl in der Liste auf das aktuelle Rezept setzen.
; CF=1, wenn es in der gefilterten Liste nicht vorkommt.
select_current:
 push bx
 push es
 mov es,[ST_BUFSEG]
 xor bx,bx
.loop:
 cmp bx,[ST_LISTCOUNT]
 jae .err
 mov ax,bx
 add ax,ax
 push bx
 mov bx,ax
 mov ax,[es:SCR_IDS+bx]
 pop bx
 cmp ax,[ST_CURID]
 je .found
 inc bx
 jmp .loop
.found:
 mov [ST_LISTSEL],bx
 pop es
 pop bx
 clc
 ret
.err:
 pop es
 pop bx
 stc
 ret

; Zutaten des aktuellen Rezepts in die Auswahl uebernehmen
build_pick:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov byte [ST_PICKCOUNT],0
 mov byte [ST_PICKSEL],0
 mov byte [ST_PICKTOP],0
 mov byte [ST_FACTOR],1
 mov al,'Z'
 call find_section
 jc .err
 ; Zeilen ab der naechsten Zeile bis #Anleitung sammeln
 mov es,[ST_BUFSEG]
.next_line:
 ; ans Zeilenende
 cmp si,BUF_CUR+CUR_MAX
 jae .done
 mov al,[es:si]
 test al,al
 jz .done
 inc si
 cmp al,10
 jne .next_line
 ; SI = Zeilenanfang
 cmp byte [es:si],0
 je .done
 cmp byte [es:si],'#'
 je .done
 xor cx,cx
.find_eol:
 mov bx,si
 add bx,cx
 mov al,[es:bx]
 test al,al
 jz .eol
 cmp al,10
 je .eol
 inc cx
 jmp .find_eol
.eol:
 test cx,cx
 jz .next_line                   ; Leerzeile ueberspringen
 cmp byte [ST_PICKCOUNT],PICK_MAX
 jae .too_many
 ; Eintrag anlegen
 xor bh,bh
 mov bl,[ST_PICKCOUNT]
 mov ax,bx
 mov bx,6
 mul bx
 mov di,ax
 add di,BUF_PICK
 mov [es:di],si
 mov [es:di+2],cx
 mov byte [es:di+4],1           ; gewaehlt
 mov byte [es:di+5],0
 ; Zwischenueberschrift? endet mit ':' und keine Ziffer vorn
 mov bx,si
 add bx,cx
 dec bx
 cmp byte [es:bx],':'
 jne .entry_done
 mov al,[es:si]
 cmp al,'0'
 jb .heading
 cmp al,'9'
 jbe .entry_done
.heading:
 mov byte [es:di+4],0
 mov byte [es:di+5],1
.entry_done:
 inc byte [ST_PICKCOUNT]
 add si,cx
 jmp .next_line
.too_many:
 mov si,str_pick_many
 call set_error
.done:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret
.err:
 mov si,str_err_no_ing
 call set_error
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Gewaehlte Zutaten in die Einkaufsliste uebernehmen
pick_takeover:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 xor dx,dx                       ; uebernommen
 mov word [ST_T3],0              ; zusammengefuehrt
 mov word [ST_T4],0              ; nicht aufgenommen (voll)
 xor bx,bx                       ; Pick-Index
.loop:
 cmp bl,[ST_PICKCOUNT]
 jae .done
 mov ax,bx
 push bx
 push dx
 mov bx,6
 mul bx
 mov di,ax
 add di,BUF_PICK
 pop dx
 pop bx
 mov es,[ST_BUFSEG]
 cmp byte [es:di+5],0
 jne .next                       ; Ueberschrift
 cmp byte [es:di+4],0
 je .next                        ; nicht gewaehlt
 mov si,[es:di]
 mov cx,[es:di+2]
 push bx
 push dx
 call scale_line                 ; -> SCR_LINE2, CX=Laenge
 mov si,SCR_LINE2
 call shop_add_line              ; AX: 0=neu 1=zusammen 2=voll
 pop dx
 pop bx
 cmp ax,0
 je .added
 cmp ax,1
 je .merged
 inc word [ST_T4]
 jmp .next
.added:
 inc dx
 jmp .next
.merged:
 inc dx
 inc word [ST_T3]
.next:
 inc bx
 jmp .loop
.done:
 test dx,dx
 jz .none
 call save_shop
 jc .save_err
 mov byte [ST_MODE],MODE_SHOP
 mov si,str_taken1
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 mov ax,dx
 call status_append_num
 mov si,str_taken2
 call status_append_cs
 cmp word [ST_T3],0
 je .check_full
 mov si,str_taken3
 call status_append_cs
 mov ax,[ST_T3]
 call status_append_num
 mov si,str_taken4
 call status_append_cs
.check_full:
 cmp word [ST_T4],0
 je .out
 mov si,str_taken_full
 call status_append_cs
 mov ax,[ST_T4]
 call status_append_num
 mov si,str_taken_full2
 call status_append_cs
 mov byte [ST_STATUSCOL],COL_RED
 jmp .out
.none:
 mov si,str_pick_none
 call set_error
 jmp .out
.save_err:
 mov si,str_err_save_shop
 call set_error
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------------- Eingabe
; Entprellung wie GeoBibel (siehe Kopfkommentar).
; AL=Taste, AH=1 Buchstabe/Ziffer, 2 Satzzeichen, 0 Funktion.
; Rueckgabe CF=1: Taste ignorieren.
debounce:
 push bp
 mov bp,sp
 sub sp,4
 push bx
 push cx
 push dx
 mov bl,al
 mov bh,ah
 push bx
 mov ah,0x2c
 int 0x21                        ; CH=Std CL=Min DH=Sek DL=1/100
 xor ah,ah
 mov al,ch
 push dx
 push cx
 mov bx,60
 mul bx
 pop cx
 xor ch,ch
 add ax,cx
 mov bx,60
 mul bx
 mov bx,100
 push dx
 mul bx
 mov [bp-2],ax
 mov cx,dx
 pop ax
 mul bx
 add ax,cx
 mov [bp-4],ax
 pop dx
 xor ah,ah
 mov al,dh
 mov bx,100
 mul bx
 add [bp-2],ax
 adc word [bp-4],0
 xor ah,ah
 mov al,dl
 add [bp-2],ax
 adc word [bp-4],0
 pop bx
 cmp bl,[ST_LASTKEY]
 jne .accept
 mov ax,[bp-2]
 sub ax,[ST_LASTKEY_CS]
 mov dx,[bp-4]
 sbb dx,[ST_LASTKEY_CS+2]
 jnz .accept
 cmp bh,0
 je .func_key
 cmp bh,2
 je .punct_key
 jmp .accept
.punct_key:
 cmp ax,15
 jb .ignore
 jmp .accept
.func_key:
 cmp ax,35
 jb .ignore
.accept:
 mov [ST_LASTKEY],bl
 mov ax,[bp-2]
 mov [ST_LASTKEY_CS],ax
 mov ax,[bp-4]
 mov [ST_LASTKEY_CS+2],ax
 mov byte [ST_T1],1
 jmp .out
.ignore:
 mov byte [ST_T1],0
.out:
 pop dx
 pop cx
 pop bx
 add sp,4
 pop bp
 cmp byte [ST_T1],0
 je .ret_ignore
 clc
 ret
.ret_ignore:
 stc
 ret

; Ist AL ein Eingabezeichen? CF=1 ja
is_input_char:
 cmp al,32
 jb .no
 cmp al,126
 jbe .yes
 cmp al,0x80
 je .yes
 cmp al,0x85
 je .yes
 cmp al,0x86
 je .yes
 cmp al,0x8a
 je .yes
 cmp al,0x9a
 je .yes
 cmp al,0x9f
 je .yes
 cmp al,0xa7
 je .yes
 cmp al,0xa1
 je .yes
.no:
 clc
 ret
.yes:
 stc
 ret

kbd_char:
 push es
 pop ds
 test dl,0x01
 jnz .done                       ; Loslassen ignorieren
 ; Info-Dialog offen? Esc schliesst ihn (der OK-Knopf hat
 ; zusaetzlich einen ESC-Accel; hier wird das Zeichen in
 ; jedem Fall synchron gehalten), andere Tasten gehen an
 ; den Dialog und nicht an die App dahinter.
 push cx
 push dx
 mov bx,BS_INFO
 call state_read
 pop dx
 pop cx
 test ax,ax
 jz .no_info
 cmp cl,27
 jne .done
 mov bx,BS_INFO
 xor ax,ax
 call state_write
 mov ax,0x419a                   ; MSG_GEN_INTERACTION_DISMISS
 mov si,CHUNK_INFO
 call ui_call
 jmp .done
.no_info:
 ; F1 oeffnet die Hilfe. Vorsicht: CL=80h ist zugleich das
 ; Eingabezeichen Ae; in Modi ohne Texteingabe (Rezept,
 ; Zutatenwahl) und bei Datenfehler gilt es als F1, in Liste,
 ; Einkauf und Editor bleibt es ein getipptes Ae. Hauptweg
 ; ist der F1-Accel am Hilfedialog selbst.
 cmp cl,0x80
 jne .not_f1
 cmp byte [ST_DATOK],0
 jne .f1
 cmp byte [ST_MODE],MODE_RECIPE
 je .f1
 cmp byte [ST_MODE],MODE_PICK
 je .f1
.not_f1:
 cmp byte [ST_DATOK],0
 jne .done
 mov al,cl
 push ax
 call is_input_char
 pop ax
 jc .input_char_key
 xor ah,ah
 call debounce
 jc .done
 jmp .func_key
.input_char_key:
 ; Leertaste hat je nach Modus eine Sonderrolle, wenn kein
 ; Text angefangen ist (Blaettern bzw. Abhaken).
 cmp al,' '
 jne .not_space
 cmp byte [ST_MODE],MODE_RECIPE
 je .space_page
 cmp byte [ST_MODE],MODE_PICK
 je .space_pick
 cmp byte [ST_MODE],MODE_SHOP
 jne .not_space
 cmp byte [ST_SHOPINLEN],0
 jne .not_space
 jmp .space_shop
.space_page:
 xor ah,ah
 call debounce
 jc .done
 call recipe_page_down
 jmp .redraw
.space_pick:
 xor ah,ah
 call debounce
 jc .done
 call pick_toggle
 jmp .redraw
.space_shop:
 xor ah,ah
 call debounce
 jc .done
 call shop_toggle
 jmp .redraw
.not_space:
 mov ah,2
 cmp al,'0'
 jb .debounce_input
 cmp al,'9'
 jbe .letter_key
 cmp al,'A'
 jb .debounce_input
 cmp al,'Z'
 jbe .letter_key
 cmp al,'a'
 jb .debounce_input
 cmp al,'z'
 ja .debounce_input
.letter_key:
 mov ah,1
.debounce_input:
 call debounce
 jc .done
 mov al,cl
 cmp byte [ST_CONFIRM],0
 jne .done
 cmp byte [ST_MODE],MODE_LIST
 je .type_search
 cmp byte [ST_MODE],MODE_SHOP
 je .type_shop
 cmp byte [ST_MODE],MODE_EDIT
 je .type_edit
 jmp .done
.type_search:
 cmp byte [ST_SEARCHLEN],40
 jae .done
 push es
 mov es,[ST_BUFSEG]
 xor bh,bh
 mov bl,[ST_SEARCHLEN]
 mov [es:SCR_SEARCH+bx],al
 inc bx
 mov byte [es:SCR_SEARCH+bx],0
 pop es
 inc byte [ST_SEARCHLEN]
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
 call rebuild_list
 call keep_set                   ; Trefferliste von vorn
 jmp .redraw
.type_shop:
 cmp byte [ST_SHOPINLEN],60
 jae .done
 push es
 mov es,[ST_BUFSEG]
 xor bh,bh
 mov bl,[ST_SHOPINLEN]
 mov [es:SCR_SHOPIN+bx],al
 inc bx
 mov byte [es:SCR_SHOPIN+bx],0
 pop es
 inc byte [ST_SHOPINLEN]
 jmp .redraw
.type_edit:
 call edit_type_char             ; AL=Zeichen
 jmp .redraw
.f1:
 xor ah,ah
 mov al,cl
 call debounce
 jc .done
 call goto_help
 jmp .done
.func_key:
 mov al,cl
 cmp byte [ST_CONFIRM],0
 je .no_confirm
 cmp al,13
 je .confirm_yes
 cmp al,27
 je .confirm_no
 jmp .done
.no_confirm:
 cmp al,27
 je .esc
 cmp al,13
 je .enter
 cmp al,8
 je .backspace
 cmp al,9
 je .tab
 cmp al,0x90
 je .up
 cmp al,0x91
 je .down
 cmp al,0x92
 je .right
 cmp al,0x93
 je .left
 cmp al,0x96
 je .pgup
 cmp al,0x97
 je .pgdn
 cmp al,0x80
 je .f1_key
 jmp .done
.f1_key:
 call goto_help
 jmp .done
.confirm_yes:
 mov al,[ST_CONFIRM]
 mov byte [ST_CONFIRM],0
 cmp al,1
 je .do_del_own
 cmp al,2
 je .do_clear_shop
 ; Editor verwerfen
 mov byte [ST_MODE],MODE_LIST
 call status_clear
 jmp .redraw
.do_del_own:
 call delete_selected_own
 jmp .redraw
.do_clear_shop:
 call clear_shop
 jmp .redraw
.confirm_no:
 mov byte [ST_CONFIRM],0
 call status_clear
 jmp .redraw
.esc:
 cmp byte [ST_MODE],MODE_LIST
 je .esc_list
 cmp byte [ST_MODE],MODE_EDIT
 je .esc_edit
 cmp byte [ST_MODE],MODE_PICK
 je .esc_pick
 mov byte [ST_MODE],MODE_LIST
 call status_clear
 jmp .redraw
.esc_list:
 cmp byte [ST_SEARCHLEN],0
 je .done
 mov byte [ST_SEARCHLEN],0
 push es
 mov es,[ST_BUFSEG]
 mov byte [es:SCR_SEARCH],0
 pop es
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
 call rebuild_list
 call keep_set                   ; Liste wieder von vorn
 jmp .redraw
.esc_edit:
 call edit_cancel
 jmp .redraw
.esc_pick:
 mov byte [ST_MODE],MODE_RECIPE
 jmp .redraw
.enter:
 cmp byte [ST_MODE],MODE_LIST
 je .enter_list
 cmp byte [ST_MODE],MODE_RECIPE
 je .enter_recipe
 cmp byte [ST_MODE],MODE_SHOP
 je .enter_shop
 cmp byte [ST_MODE],MODE_PICK
 je .enter_pick
 cmp byte [ST_MODE],MODE_EDIT
 je .enter_edit
 jmp .done
.enter_list:
 call open_selected
 jmp .redraw
.enter_recipe:
 call build_pick
 mov byte [ST_MODE],MODE_PICK
 jmp .redraw
.enter_shop:
 call shop_add_input
 jmp .redraw
.enter_pick:
 call pick_toggle
 jmp .redraw
.enter_edit:
 call edit_enter
 jmp .redraw
.backspace:
 cmp byte [ST_MODE],MODE_LIST
 je .bs_search
 cmp byte [ST_MODE],MODE_SHOP
 je .bs_shop
 cmp byte [ST_MODE],MODE_EDIT
 je .bs_edit
 jmp .done
.bs_search:
 cmp byte [ST_SEARCHLEN],0
 je .done
 dec byte [ST_SEARCHLEN]
 push es
 mov es,[ST_BUFSEG]
 xor bh,bh
 mov bl,[ST_SEARCHLEN]
 mov byte [es:SCR_SEARCH+bx],0
 pop es
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
 call rebuild_list
 call keep_set                   ; Trefferliste von vorn
 jmp .redraw
.bs_shop:
 cmp byte [ST_SHOPINLEN],0
 je .done
 dec byte [ST_SHOPINLEN]
 push es
 mov es,[ST_BUFSEG]
 xor bh,bh
 mov bl,[ST_SHOPINLEN]
 mov byte [es:SCR_SHOPIN+bx],0
 pop es
 jmp .redraw
.bs_edit:
 call edit_backspace
 jmp .redraw
.tab:
 cmp byte [ST_MODE],MODE_EDIT
 je .tab_edit
 cmp byte [ST_MODE],MODE_LIST
 je .tab_list
 jmp .done
.tab_edit:
 call edit_next_field
 jmp .redraw
.tab_list:
 ; Kategorie weiter (Alle -> Kuchen -> ... -> Eigene -> Alle)
 inc byte [ST_CATF]
 cmp byte [ST_CATF],9
 jb .tab_list_ok
 mov byte [ST_CATF],0
.tab_list_ok:
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
 call rebuild_list
 call keep_set                   ; neue Kategorie von vorn
 jmp .redraw
.up:
 call nav_up
 jmp .redraw
.down:
 call nav_down
 jmp .redraw
.right:
 call nav_right
 jmp .redraw
.left:
 call nav_left
 jmp .redraw
.pgup:
 call nav_pgup
 jmp .redraw
.pgdn:
 call nav_pgdn
 jmp .redraw
.redraw:
 call redraw_full
.done:
 retf

; ---------------------------------------------------------- Navigation
nav_up:
 call keep_set                   ; Auswahl bewegt: sie gilt,
 cmp byte [ST_MODE],MODE_LIST   ; nicht der Rollbalken-Stand
 je .list
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 ret
.list:
 cmp word [ST_LISTSEL],0
 je .done
 dec word [ST_LISTSEL]
 ret
.recipe:
 cmp word [ST_SCROLL],0
 je .done
 dec word [ST_SCROLL]
 ret
.shop:
 cmp word [ST_SHOPSEL],0
 je .done
 dec word [ST_SHOPSEL]
 ret
.pick:
 cmp byte [ST_PICKSEL],0
 je .done
 dec byte [ST_PICKSEL]
 ret
.edit:
 cmp byte [ST_EDITFIELD],0
 je .done
 dec byte [ST_EDITFIELD]
.done:
 ret

nav_down:
 call keep_set                   ; Auswahl bewegt: sie gilt
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 ret
.list:
 mov ax,[ST_LISTSEL]
 inc ax
 cmp ax,[ST_LISTCOUNT]
 jae .done
 mov [ST_LISTSEL],ax
 ret
.recipe:
 inc word [ST_SCROLL]            ; Klemmen beim Zeichnen
 ret
.shop:
 mov ax,[ST_SHOPSEL]
 inc ax
 cmp ax,[ST_SHOPCOUNT]
 jae .done
 mov [ST_SHOPSEL],ax
 ret
.pick:
 mov al,[ST_PICKSEL]
 inc al
 cmp al,[ST_PICKCOUNT]
 jae .done
 mov [ST_PICKSEL],al
 ret
.edit:
 cmp byte [ST_EDITFIELD],5
 jae .done
 inc byte [ST_EDITFIELD]
.done:
 ret

nav_right:
 call keep_set                   ; Kategorie/Rezept von vorn
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 ret
.list:
 inc byte [ST_CATF]
 cmp byte [ST_CATF],9
 jb .list_ok
 mov byte [ST_CATF],0
.list_ok:
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
 call rebuild_list
 ret
.recipe:
 mov al,1
 call recipe_step
 ret
.edit:
 cmp byte [ST_EDITFIELD],0
 jne .done
 inc byte [ST_EDITCAT]
 cmp byte [ST_EDITCAT],CAT_COUNT
 jb .cat_ok
 mov byte [ST_EDITCAT],0
.cat_ok:
 mov byte [ST_EDITDIRTY],1
.done:
 ret

nav_left:
 call keep_set                   ; Kategorie/Rezept von vorn
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe
 cmp byte [ST_MODE],MODE_EDIT
 je .edit
 ret
.list:
 cmp byte [ST_CATF],0
 je .wrap
 dec byte [ST_CATF]
 jmp .list_ok
.wrap:
 mov byte [ST_CATF],8
.list_ok:
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
 call rebuild_list
 ret
.recipe:
 mov al,0xff
 call recipe_step
 ret
.edit:
 cmp byte [ST_EDITFIELD],0
 jne .done
 cmp byte [ST_EDITCAT],0
 je .cat_wrap
 dec byte [ST_EDITCAT]
 jmp .cat_ok
.cat_wrap:
 mov byte [ST_EDITCAT],CAT_COUNT-1
.cat_ok:
 mov byte [ST_EDITDIRTY],1
.done:
 ret

recipe_page_down:
 call keep_set                   ; Blaettern gilt als Auswahl
 mov ax,[ST_PAGELINES]
 test ax,ax
 jnz .have
 mov ax,10
.have:
 add [ST_SCROLL],ax
 ret

recipe_page_up:
 call keep_set                   ; Blaettern gilt als Auswahl
 mov ax,[ST_PAGELINES]
 test ax,ax
 jnz .have
 mov ax,10
.have:
 sub [ST_SCROLL],ax
 jnc .done
 mov word [ST_SCROLL],0
.done:
 ret

nav_pgdn:
 call keep_set                   ; Seite weiter: Auswahl gilt
 cmp byte [ST_MODE],MODE_RECIPE
 je recipe_page_down
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 ret
.list:
 mov ax,[ST_LISTSEL]
 add ax,[ST_ROWS]
 cmp ax,[ST_LISTCOUNT]
 jb .list_set
 mov ax,[ST_LISTCOUNT]
 test ax,ax
 jz .done
 dec ax
.list_set:
 mov [ST_LISTSEL],ax
.done:
 ret
.shop:
 mov ax,[ST_SHOPSEL]
 add ax,[ST_ROWS]
 cmp ax,[ST_SHOPCOUNT]
 jb .shop_set
 mov ax,[ST_SHOPCOUNT]
 test ax,ax
 jz .done
 dec ax
.shop_set:
 mov [ST_SHOPSEL],ax
 ret
.pick:
 xor ah,ah
 mov al,[ST_PICKSEL]
 add ax,[ST_ROWS]
 xor bh,bh
 mov bl,[ST_PICKCOUNT]
 cmp ax,bx
 jb .pick_set
 mov ax,bx
 test ax,ax
 jz .done
 dec ax
.pick_set:
 mov [ST_PICKSEL],al
 ret

nav_pgup:
 call keep_set                   ; Seite zurueck: Auswahl gilt
 cmp byte [ST_MODE],MODE_RECIPE
 je recipe_page_up
 cmp byte [ST_MODE],MODE_LIST
 je .list
 cmp byte [ST_MODE],MODE_SHOP
 je .shop
 cmp byte [ST_MODE],MODE_PICK
 je .pick
 ret
.list:
 mov ax,[ST_LISTSEL]
 sub ax,[ST_ROWS]
 jnc .list_set
 xor ax,ax
.list_set:
 mov [ST_LISTSEL],ax
 ret
.shop:
 mov ax,[ST_SHOPSEL]
 sub ax,[ST_ROWS]
 jnc .shop_set
 xor ax,ax
.shop_set:
 mov [ST_SHOPSEL],ax
 ret
.pick:
 xor ah,ah
 mov al,[ST_PICKSEL]
 sub ax,[ST_ROWS]
 jnc .pick_set
 xor ax,ax
.pick_set:
 mov [ST_PICKSEL],al
 ret

pick_toggle:
 cmp byte [ST_PICKCOUNT],0
 je .done
 push bx
 push es
 xor bh,bh
 mov bl,[ST_PICKSEL]
 mov ax,bx
 mov bx,6
 mul bx
 mov bx,ax
 mov es,[ST_BUFSEG]
 cmp byte [es:BUF_PICK+bx+5],0
 jne .out                        ; Ueberschrift nicht waehlbar
 xor byte [es:BUF_PICK+bx+4],1
.out:
 pop es
 pop bx
.done:
 ret

shop_toggle:
 cmp word [ST_SHOPCOUNT],0
 je .done
 push bx
 push es
 mov ax,[ST_SHOPSEL]
 mov bx,SHOP_ITEM
 mul bx
 mov bx,ax
 mov es,[ST_BUFSEG]
 xor byte [es:BUF_SHOP+bx],1
 pop es
 pop bx
 call save_shop
 jnc .done
 mov si,str_err_save_shop
 call set_error
.done:
 ret

; ---------------------------------------------------------------- Maus
; CX=x, DX=y der Auswahl (Fensterkoordinaten). Relativ zur
; sichtbaren Ecke rechnen (Origin abziehen); die Zeile ergibt
; sich aus Top-Variable plus (y-TEXTY+FRAC)/LH, weil die
; erste Zeile um FRAC Pixel unter die Titel-Ueberlagerung
; gerutscht sein kann. Klicks auf den echten Rollbalken
; gehoeren der View und erreichen die App nicht.
start_select:
 push es
 pop ds
 cmp byte [ST_DATOK],0
 jne .done
 ; Klicks in der Info-View nicht als Hauptfenster deuten
 push cx
 push dx
 mov bx,BS_INFO
 call state_read
 pop dx
 pop cx
 test ax,ax
 jnz .done
 sub cx,[ST_ORGX]
 sub dx,[ST_ORGY]
 push bx
 push cx
 push dx
 ; Unter dem Inhalt (Status/Eingabefeld) kein Klickziel; die
 ; echten Knoepfe sitzen als Objekte unter der View und
 ; melden sich per menu_action.
 cmp dx,[ST_TEXTBOT]
 ja .done_pop
 ; Inhalt: je nach Modus
 cmp byte [ST_MODE],MODE_LIST
 je .list_click
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe_click
 cmp byte [ST_MODE],MODE_SHOP
 je .shop_click
 cmp byte [ST_MODE],MODE_PICK
 je .pick_click
 cmp byte [ST_MODE],MODE_EDIT
 je .edit_click
 jmp .done_pop
.list_click:
 ; Kategorie oder Rezept?
 mov ax,[ST_CATW]
 add ax,12
 cmp cx,ax
 jae .recipe_row
 mov ax,dx
 sub ax,[ST_TEXTY]
 jc .done_pop
 xor dx,dx
 div word [ST_LH]
 cmp ax,9
 jae .done_pop
 mov [ST_CATF],al
 mov word [ST_LISTSEL],0
 mov word [ST_LISTTOP],0
 call rebuild_list
 call keep_set                   ; neue Kategorie von vorn
 jmp .redraw_pop
.recipe_row:
 mov ax,dx
 sub ax,[ST_TEXTY]
 jc .done_pop
 push ax
 mov bx,BS_FRAC
 call state_read
 pop dx
 add ax,dx                       ; FRAC dazu: Zeile treffen
 xor dx,dx
 div word [ST_LH]
 add ax,[ST_LISTTOP]
 cmp ax,[ST_LISTCOUNT]
 jae .done_pop
 cmp ax,[ST_LISTSEL]
 je .open_it                     ; zweiter Klick oeffnet
 mov [ST_LISTSEL],ax
 jmp .redraw_pop
.open_it:
 call open_selected
 jmp .redraw_pop
.recipe_click:
 cmp dx,[ST_TEXTY]
 jb .done_pop
 cmp dx,[ST_TEXTBOT]
 ja .done_pop
 ; Obere Texthaelfte blaettert zurueck, untere vor
 ; (recipe_page_* setzen KEEP). Der echte Rollbalken
 ; rechts gehoert der View, dort kommt kein Klick an.
 mov ax,[ST_TEXTY]
 add ax,[ST_TEXTBOT]
 shr ax,1
 cmp dx,ax
 jae .page_fwd
 call recipe_page_up
 jmp .redraw_pop
.page_fwd:
 call recipe_page_down
 jmp .redraw_pop
.shop_click:
 mov ax,dx
 sub ax,[ST_TEXTY]
 jc .done_pop
 push ax
 mov bx,BS_FRAC
 call state_read
 pop dx
 add ax,dx                       ; FRAC dazu: Zeile treffen
 xor dx,dx
 div word [ST_LH]
 add ax,[ST_SHOPTOP]
 cmp ax,[ST_SHOPCOUNT]
 jae .done_pop
 mov [ST_SHOPSEL],ax
 cmp cx,60
 jae .redraw_pop                 ; nur auswaehlen
 call shop_toggle                ; Kaestchenbereich: abhaken
 jmp .redraw_pop
.pick_click:
 mov ax,dx
 sub ax,[ST_TEXTY]
 jc .done_pop
 sub ax,[ST_LH]                  ; feste Kopfzeile darueber
 jc .done_pop
 push ax
 mov bx,BS_FRAC
 call state_read
 pop dx
 add ax,dx                       ; FRAC dazu: Zeile treffen
 xor dx,dx
 div word [ST_LH]
 xor bh,bh
 mov bl,[ST_PICKTOP]
 add ax,bx
 mov bl,[ST_PICKCOUNT]
 cmp ax,bx
 jae .done_pop
 mov [ST_PICKSEL],al
 call pick_toggle
 jmp .redraw_pop
.edit_click:
 ; Feldgeometrie aus draw_edit (ED_GEOM)
 push es
 mov es,[ST_BUFSEG]
 xor bx,bx
.edit_loop:
 cmp bx,6
 jae .edit_done
 mov ax,bx
 push bx
 mov bx,8
 mul bx
 mov bx,ax
 mov ax,[es:ED_GEOM+bx+2]        ; y
 cmp dx,ax
 jb .edit_next
 add ax,[es:ED_GEOM+bx+6]        ; y+Hoehe
 cmp dx,ax
 ja .edit_next
 pop bx
 mov [ST_EDITFIELD],bl
 pop es
 jmp .redraw_pop
.edit_next:
 pop bx
 inc bx
 jmp .edit_loop
.edit_done:
 pop es
 jmp .done_pop
.redraw_pop:
 call redraw_full
.done_pop:
 pop dx
 pop cx
 pop bx
.done:
 retf

; Backbuch-Menue: Modus und act_button-Index je Eintrag
; (Uebernehmen/Alle/Keine/Menge, Aufraeumen/Leeren,
; Speichern/Kategorie/Weiter/Feld leeren/Abbrechen)
bb_menu_table:
 db MODE_PICK,0, MODE_PICK,1, MODE_PICK,2, MODE_PICK,3
 db MODE_SHOP,2, MODE_SHOP,3
 db MODE_EDIT,0, MODE_EDIT,1, MODE_EDIT,2, MODE_EDIT,3, MODE_EDIT,4

; Feste Knopfleiste AX=0..7: Zurueck, Oeffnen, Zutaten,
; Einkauf, Neu, Aendern, Loeschen, Hilfe. Bedeutung je Modus
; wie unten; alles andere steht im Backbuch-Menue/Tastatur.
act_bar:
 cmp ax,7
 je goto_help
 cmp ax,0
 je .back
 cmp ax,1
 je .open
 cmp ax,2
 je .ing
 cmp ax,3
 je .shop
 cmp ax,4
 je .new
 cmp ax,5
 je .edit
 ; Loeschen: Liste/Rezept eigenes loeschen (Rueckfrage),
 ; Einkauf Eintrag loeschen, Editor Feld leeren
 cmp byte [ST_MODE],MODE_LIST
 je ask_delete_own
 cmp byte [ST_MODE],MODE_RECIPE
 je .del_recipe
 cmp byte [ST_MODE],MODE_SHOP
 je shop_delete_selected
 cmp byte [ST_MODE],MODE_EDIT
 je edit_clear_field
 jmp .wrong
.del_recipe:
 call select_current
 jc .wrong
 jmp ask_delete_own
.back:
 cmp byte [ST_MODE],MODE_PICK
 je .back_recipe
 cmp byte [ST_MODE],MODE_EDIT
 je edit_cancel
 cmp byte [ST_MODE],MODE_LIST
 je .wrong
 mov byte [ST_MODE],MODE_LIST
 call status_clear
 ret
.back_recipe:
 mov byte [ST_MODE],MODE_RECIPE
 ret
.open:
 cmp byte [ST_MODE],MODE_LIST
 je open_selected
 jmp .wrong
.ing:
 cmp byte [ST_MODE],MODE_RECIPE
 je .ing_pick
 cmp byte [ST_MODE],MODE_PICK
 je pick_takeover
 cmp byte [ST_MODE],MODE_LIST
 jne .wrong
 call open_selected              ; erst oeffnen, dann Zutaten
 cmp byte [ST_MODE],MODE_RECIPE
 jne .done_bar
.ing_pick:
 call build_pick
 mov byte [ST_MODE],MODE_PICK
.done_bar:
 ret
.shop:
 cmp byte [ST_MODE],MODE_EDIT
 je .wrong
 mov byte [ST_MODE],MODE_SHOP
 call status_clear
 ret
.new:
 cmp byte [ST_MODE],MODE_EDIT
 je .wrong
 jmp edit_new
.edit:
 cmp byte [ST_MODE],MODE_LIST
 je edit_selected
 cmp byte [ST_MODE],MODE_RECIPE
 je edit_current
 cmp byte [ST_MODE],MODE_EDIT
 je .edit_cat
 jmp .wrong
.edit_cat:
 mov ax,1
 jmp act_button                  ; Editor: Kategorie weiter
.wrong:
 mov si,str_menu_wrong
 jmp set_error

; Schaltflaeche AX=0..5, Bedeutung je Modus (siehe button_table)
act_button:
 cmp byte [ST_CONFIRM],0
 je .normal
 cmp ax,0
 je .confirm_yes
 cmp ax,1
 je .confirm_no
 ret
.confirm_yes:
 mov al,[ST_CONFIRM]
 mov byte [ST_CONFIRM],0
 cmp al,1
 je delete_selected_own
 cmp al,2
 je clear_shop
 mov byte [ST_MODE],MODE_LIST
 call status_clear
 ret
.confirm_no:
 mov byte [ST_CONFIRM],0
 call status_clear
 ret
.normal:
 cmp byte [ST_MODE],MODE_LIST
 je .list_btn
 cmp byte [ST_MODE],MODE_RECIPE
 je .recipe_btn
 cmp byte [ST_MODE],MODE_SHOP
 je .shop_btn
 cmp byte [ST_MODE],MODE_PICK
 je .pick_btn
 cmp byte [ST_MODE],MODE_EDIT
 je .edit_btn
 ret
; Liste: Oeffnen, Einkauf, Neu, Aendern, Loeschen, Hilfe
.list_btn:
 cmp ax,0
 je open_selected
 cmp ax,1
 je .goto_shop
 cmp ax,2
 je edit_new
 cmp ax,3
 je edit_selected
 cmp ax,4
 je ask_delete_own
 jmp goto_help
.goto_shop:
 mov byte [ST_MODE],MODE_SHOP
 call status_clear
 ret
; Rezept: Zurueck, Zutaten, Einkauf, Aendern, Neu, Hilfe
.recipe_btn:
 cmp ax,0
 je .back_list
 cmp ax,1
 je .goto_pick
 cmp ax,2
 je .goto_shop
 cmp ax,3
 je edit_current
 cmp ax,4
 je edit_new
 jmp goto_help
.back_list:
 mov byte [ST_MODE],MODE_LIST
 call status_clear
 ret
.goto_pick:
 call build_pick
 mov byte [ST_MODE],MODE_PICK
 ret
; Einkauf: Zurueck, Druckdatei, Aufraeumen, Leeren, Loeschen, Hilfe
.shop_btn:
 cmp ax,0
 je .back_list
 cmp ax,1
 je print_shop_txt
 cmp ax,2
 je shop_cleanup
 cmp ax,3
 je .ask_clear
 cmp ax,4
 je shop_delete_selected
 jmp goto_help
.ask_clear:
 cmp word [ST_SHOPCOUNT],0
 je .already_empty
 mov byte [ST_CONFIRM],2
 mov si,str_ask_clear
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 ret
.already_empty:
 mov si,str_shop_already_empty
 call set_error
 ret
; Zutatenwahl: Uebernehmen, Alle, Keine, Menge, Zurueck, Einkauf
.pick_btn:
 cmp ax,0
 je pick_takeover
 cmp ax,1
 je .pick_all
 cmp ax,2
 je .pick_none
 cmp ax,3
 je .pick_factor
 cmp ax,4
 je .back_recipe
 jmp .goto_shop
.back_recipe:
 mov byte [ST_MODE],MODE_RECIPE
 ret
.pick_all:
 mov al,1
 call pick_set_all
 ret
.pick_none:
 xor al,al
 call pick_set_all
 ret
.pick_factor:
 inc byte [ST_FACTOR]
 cmp byte [ST_FACTOR],3
 jb .factor_ok
 mov byte [ST_FACTOR],0
.factor_ok:
 ret
; Editor: Speichern, Kategorie, Weiter, Leeren, Abbrechen, Hilfe
.edit_btn:
 cmp ax,0
 je edit_save
 cmp ax,1
 je .edit_cat_next
 cmp ax,2
 je edit_next_field
 cmp ax,3
 je edit_clear_field
 cmp ax,4
 je edit_cancel
 jmp goto_help
.edit_cat_next:
 inc byte [ST_EDITCAT]
 cmp byte [ST_EDITCAT],CAT_COUNT
 jb .cat_ok2
 mov byte [ST_EDITCAT],0
.cat_ok2:
 mov byte [ST_EDITDIRTY],1
 ret
; Eigenes Rezept loeschen, erst Rueckfrage stellen.
; Gemeinsam fuer Knopf (Liste) und Menue (Liste/Rezept);
; die Auswahl muss das gemeinte Rezept sein.
ask_delete_own:
 call selected_id
 jc .no_sel
 cmp ax,100
 jb .builtin_del
 mov byte [ST_CONFIRM],1
 mov si,str_ask_delete
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 ret
.builtin_del:
 mov si,str_builtin_nodelete
 call set_error
 ret
.no_sel:
 mov si,str_no_selection
 call set_error
 ret

; Alle Zutaten waehlen/abwaehlen: AL=0/1
pick_set_all:
 push bx
 push es
 mov es,[ST_BUFSEG]
 xor bx,bx
.loop:
 cmp bl,[ST_PICKCOUNT]
 jae .done
 push bx
 mov ax,bx
 mov bx,6
 mul bx
 mov bx,ax
 cmp byte [es:BUF_PICK+bx+5],0
 jne .next
 mov [es:BUF_PICK+bx+4],al
.next:
 pop bx
 inc bx
 jmp .loop
.done:
 pop es
 pop bx
 ret

; ---------------------------------------------------------------- Mengen
; Mengen werden in Tausendsteln gefuehrt (1,5 = 1500), damit
; Halbieren, Verdoppeln und Zusammenfuehren exakt bleiben.
; Parse-Ergebnis je Zeile (im Pick-Puffer, dort ist Platz):
%define PARSE_NEW (BUF_PICK+0x200)
%define PARSE_OLD (BUF_PICK+0x220)
; +0 Menge low, +2 Menge high, +4 Einheit-Offset, +6 Einheit-Laenge
; +8 Rest-Offset, +10 Rest-Laenge, +12 hat Menge (Byte)

; Ist AL eine Ziffer? CF=1 ja
is_digit:
 cmp al,'0'
 jb .no
 cmp al,'9'
 ja .no
 stc
 ret
.no:
 clc
 ret

; Zeile zerlegen: SI=Text, CX=Laenge (Hauptpuffer), DI=Parse-Struktur.
; Erkennt Mengen wie "250", "1,5", "1/2", "1 1/2" am Anfang und
; eine bekannte Einheit danach. Bereiche wie "2-3" gelten bewusst
; als nicht rechenbar (Menge bleibt dann unveraendert stehen).
parse_line:
 push bp
 mov bp,sp
 sub sp,16
 ; [bp-2]=SI Anfang, [bp-4]=Ende, [bp-6]=Cursor, [bp-8]=DI
 ; [bp-10]=ganzzahliger Teil, [bp-12]=hat Menge
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov [bp-2],si
 mov ax,si
 add ax,cx
 mov [bp-4],ax
 mov [bp-6],si
 mov [bp-8],di
 mov word [bp-12],0
 mov di,[bp-8]
 mov word [es:di],0
 mov word [es:di+2],0
 mov word [es:di+4],0
 mov word [es:di+6],0
 mov ax,[bp-2]
 mov [es:di+8],ax
 mov [es:di+10],cx
 mov byte [es:di+12],0
 ; fuehrende Leerzeichen ueberspringen
 call .skip_spaces
 ; Ziffer am Anfang?
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .no_qty
 mov al,[es:si]
 call is_digit
 jnc .no_qty
 ; ganze Zahl lesen
 xor ax,ax
.int_loop:
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .int_done
 push ax
 mov al,[es:si]
 call is_digit
 pop ax
 jnc .int_done
 mov bx,10
 mul bx
 push ax
 mov si,[bp-6]
 xor ah,ah
 mov al,[es:si]
 sub al,'0'
 pop bx
 add ax,bx
 inc word [bp-6]
 cmp ax,9999
 ja .no_qty                      ; unplausibel gross: nicht rechnen
 jmp .int_loop
.int_done:
 mov [bp-10],ax
 ; Bruch direkt dahinter? "1/2"
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .plain_int
 cmp byte [es:si],'/'
 je .fraction
 cmp byte [es:si],','
 je .decimal
 cmp byte [es:si],'.'
 je .decimal_dot
 cmp byte [es:si],' '
 je .maybe_mixed
 cmp byte [es:si],'-'
 je .maybe_range
 jmp .plain_int
.maybe_range:
 ; "2-3 ..." Bereich: nicht rechenbar
 mov si,[bp-6]
 inc si
 cmp si,[bp-4]
 jae .plain_int
 mov al,[es:si]
 call is_digit
 jc .no_qty
 jmp .plain_int
.decimal_dot:
 ; Punkt nur als Dezimalzeichen, wenn Ziffer folgt und danach
 ; keine weitere Zifferngruppe wie bei "1.000" (Tausenderpunkt
 ; wird als ganze Zahl mit Punkt gelesen: dann kein Rechnen)
 mov si,[bp-6]
 inc si
 cmp si,[bp-4]
 jae .plain_int
 mov al,[es:si]
 call is_digit
 jnc .plain_int
.decimal:
 inc word [bp-6]                 ; Komma/Punkt
 xor bx,bx                       ; Nachkomma-Tausendstel
 mov cx,100                      ; Stellenwert erste Ziffer
.dec_loop:
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .dec_done
 mov al,[es:si]
 call is_digit
 jnc .dec_done
 xor ah,ah
 sub al,'0'
 push cx
 mul cx
 pop cx
 add bx,ax
 inc word [bp-6]
 mov ax,cx
 mov cx,10
 push dx
 xor dx,dx
 div cx
 pop dx
 mov cx,ax
 test cx,cx
 jnz .dec_loop
 ; weitere Ziffern ueber Tausendstel hinaus ueberspringen
.dec_skip:
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .dec_done
 mov al,[es:si]
 call is_digit
 jnc .dec_done
 inc word [bp-6]
 jmp .dec_skip
.dec_done:
 mov ax,[bp-10]
 mov cx,1000
 mul cx                          ; DX:AX = Tausendstel
 add ax,bx
 adc dx,0
 jmp .store_qty
.fraction:
 ; [bp-10] ist Zaehler
 inc word [bp-6]
 xor ax,ax
.frac_loop:
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .frac_done
 push ax
 mov al,[es:si]
 call is_digit
 pop ax
 jnc .frac_done
 mov bx,10
 mul bx
 push ax
 mov si,[bp-6]
 xor ah,ah
 mov al,[es:si]
 sub al,'0'
 pop bx
 add ax,bx
 inc word [bp-6]
 jmp .frac_loop
.frac_done:
 test ax,ax
 jz .no_qty
 mov bx,ax                       ; Nenner
 mov ax,[bp-10]
 mov cx,1000
 mul cx
 div bx                          ; AX = Tausendstel
 xor dx,dx
 jmp .store_qty
.maybe_mixed:
 ; "1 1/2": Leerzeichen, Ziffer, '/', Ziffer?
 mov si,[bp-6]
 inc si
 cmp si,[bp-4]
 jae .plain_int
 mov al,[es:si]
 call is_digit
 jnc .plain_int
 inc si
 cmp si,[bp-4]
 jae .plain_int
 cmp byte [es:si],'/'
 jne .plain_int
 ; gemischter Bruch: Cursor auf den Zaehler setzen und
 ; Bruchteil wie oben lesen, Ganzen dazuzaehlen
 inc word [bp-6]                 ; Leerzeichen
 xor ax,ax
.mix_loop:
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .mix_done
 push ax
 mov al,[es:si]
 call is_digit
 pop ax
 jnc .mix_done
 mov bx,10
 mul bx
 push ax
 mov si,[bp-6]
 xor ah,ah
 mov al,[es:si]
 sub al,'0'
 pop bx
 add ax,bx
 inc word [bp-6]
 jmp .mix_loop
.mix_done:
 mov [ST_T1],ax                  ; Zaehler
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .no_qty
 cmp byte [es:si],'/'
 jne .no_qty
 inc word [bp-6]
 xor ax,ax
.mix_den:
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .mix_den_done
 push ax
 mov al,[es:si]
 call is_digit
 pop ax
 jnc .mix_den_done
 mov bx,10
 mul bx
 push ax
 mov si,[bp-6]
 xor ah,ah
 mov al,[es:si]
 sub al,'0'
 pop bx
 add ax,bx
 inc word [bp-6]
 jmp .mix_den
.mix_den_done:
 test ax,ax
 jz .no_qty
 mov bx,ax
 mov ax,[ST_T1]
 mov cx,1000
 mul cx
 div bx                          ; AX = Bruch-Tausendstel
 mov bx,ax
 mov ax,[bp-10]
 mov cx,1000
 mul cx
 add ax,bx
 adc dx,0
 jmp .store_qty
.plain_int:
 mov ax,[bp-10]
 mov cx,1000
 mul cx
.store_qty:
 mov di,[bp-8]
 mov [es:di],ax
 mov [es:di+2],dx
 mov byte [es:di+12],1
 mov word [bp-12],1
 ; Einheit erkennen: Wort nach Leerzeichen
 call .skip_spaces
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .rest_is_empty
 ; Wortende suchen (Buchstaben und Umlaute)
 xor cx,cx
.word_loop:
 mov bx,si
 add bx,cx
 cmp bx,[bp-4]
 jae .word_done
 mov al,[es:bx]
 cmp al,'A'
 jb .word_umlaut
 cmp al,'Z'
 jbe .word_char
 cmp al,'a'
 jb .word_umlaut
 cmp al,'z'
 jbe .word_char
 jmp .word_done
.word_umlaut:
 cmp al,0x80
 je .word_char
 cmp al,0x85
 je .word_char
 cmp al,0x86
 je .word_char
 cmp al,0x8a
 je .word_char
 cmp al,0x9a
 je .word_char
 cmp al,0x9f
 je .word_char
 cmp al,0xa7
 je .word_char
 jmp .word_done
.word_char:
 inc cx
 jmp .word_loop
.word_done:
 test cx,cx
 jz .no_unit
 ; Wort in der Einheitentabelle?
 push si
 push cx
 call is_unit                    ; SI/CX -> CF=1 Einheit
 pop cx
 pop si
 jnc .no_unit
 mov di,[bp-8]
 mov [es:di+4],si
 mov [es:di+6],cx
 add si,cx
 mov [bp-6],si
 call .skip_spaces
 mov si,[bp-6]
 mov di,[bp-8]
 mov [es:di+8],si
 mov ax,[bp-4]
 sub ax,si
 mov [es:di+10],ax
 jmp .done
.no_unit:
 mov si,[bp-6]
 mov di,[bp-8]
 mov word [es:di+4],0
 mov word [es:di+6],0
 mov [es:di+8],si
 mov ax,[bp-4]
 sub ax,si
 mov [es:di+10],ax
 jmp .done
.rest_is_empty:
 mov di,[bp-8]
 mov ax,[bp-4]
 mov [es:di+8],ax
 mov word [es:di+10],0
 jmp .done
.no_qty:
 mov di,[bp-8]
 mov byte [es:di+12],0
.done:
 mov ax,[bp-12]
 mov [ST_T1],al
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,16
 pop bp
 cmp byte [ST_T1],0
 je .ret_no
 stc
 ret
.ret_no:
 clc
 ret
.skip_spaces:
 push si
.skip_loop:
 mov si,[bp-6]
 cmp si,[bp-4]
 jae .skip_done
 cmp byte [es:si],' '
 jne .skip_done
 inc word [bp-6]
 jmp .skip_loop
.skip_done:
 pop si
 ret

; Ist das Wort SI/CX eine bekannte Einheit? CF=1 ja
is_unit:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 xor bx,bx                       ; Tabellenindex
.unit_loop:
 cmp bx,UNIT_COUNT
 jae .no
 push bx
 add bx,bx
 mov di,[cs:unit_names+bx]
 pop bx
 ; Laengen vergleichen
 push si
 push cx
 xor dx,dx
.len_loop:
 cmp byte [cs:di],0
 je .len_done
 inc di
 inc dx
 jmp .len_loop
.len_done:
 pop cx
 pop si
 cmp dx,cx
 jne .next_unit
 ; Zeichen vergleichen (klein)
 push si
 push cx
 add bx,bx
 mov di,[cs:unit_names+bx]
 shr bx,1
.cmp_loop:
 test cx,cx
 jz .match
 mov al,[es:si]
 call to_lower
 mov ah,al
 mov al,[cs:di]
 call to_lower
 cmp al,ah
 jne .no_match
 inc si
 inc di
 dec cx
 jmp .cmp_loop
.match:
 pop cx
 pop si
 stc
 jmp .out
.no_match:
 pop cx
 pop si
.next_unit:
 inc bx
 jmp .unit_loop
.no:
 clc
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Zwei Texte gleich? SI/CX und DI/DX im Hauptpuffer,
; Gross/Klein und mehrfache Leerzeichen egal. CF=1 gleich.
equal_norm:
 push bp
 mov bp,sp
 sub sp,8
 ; [bp-2]=SI, [bp-4]=SI-Ende, [bp-6]=DI, [bp-8]=DI-Ende
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov [bp-2],si
 mov ax,si
 add ax,cx
 mov [bp-4],ax
 mov [bp-6],di
 mov ax,di
 add ax,dx
 mov [bp-8],ax
.loop:
 ; Leerzeichen auf beiden Seiten ueberspringen
 call .skip1
 call .skip2
 mov si,[bp-2]
 cmp si,[bp-4]
 jae .end1
 mov di,[bp-6]
 cmp di,[bp-8]
 jae .not_equal
 mov al,[es:si]
 call to_lower
 mov ah,al
 mov al,[es:di]
 call to_lower
 cmp al,ah
 jne .not_equal
 inc word [bp-2]
 inc word [bp-6]
 jmp .loop
.end1:
 mov di,[bp-6]
 cmp di,[bp-8]
 jae .equal
 ; Rest darf nur aus Leerzeichen/Punkt bestehen
.rest_loop:
 cmp di,[bp-8]
 jae .equal
 cmp byte [es:di],' '
 je .rest_next
 cmp byte [es:di],'.'
 je .rest_next
 jmp .not_equal
.rest_next:
 inc di
 jmp .rest_loop
.equal:
 mov byte [ST_T1],1
 jmp .out
.not_equal:
 mov byte [ST_T1],0
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,8
 pop bp
 cmp byte [ST_T1],0
 je .ret_no
 stc
 ret
.ret_no:
 clc
 ret
.skip1:
 push si
.s1_loop:
 mov si,[bp-2]
 cmp si,[bp-4]
 jae .s1_done
 cmp byte [es:si],' '
 jne .s1_done
 inc word [bp-2]
 jmp .s1_loop
.s1_done:
 pop si
 ret
.skip2:
 push di
.s2_loop:
 mov di,[bp-6]
 cmp di,[bp-8]
 jae .s2_done
 cmp byte [es:di],' '
 jne .s2_done
 inc word [bp-6]
 jmp .s2_loop
.s2_done:
 pop di
 ret

; Menge formatieren: DX:AX Tausendstel nach ES:DI schreiben,
; DI rueckt vor. Deutsche Schreibweise mit Komma.
format_qty:
 push bx
 push cx
 push dx
 push si
 mov bx,1000
 push dx
 push ax
 mov ax,dx
 xor dx,dx
 div bx                          ; AX=high/1000 (0), DX=Rest high
 mov cx,ax
 pop ax
 pop dx
 ; DX:AX / 1000 mit DX<1000
 div bx                          ; AX=ganz, DX=Rest
 push dx                         ; Rest merken
 ; ganze Zahl schreiben
 xor cx,cx
 mov bx,10
.int_div:
 xor dx,dx
 div bx
 push dx
 inc cx
 test ax,ax
 jnz .int_div
.int_out:
 pop ax
 add al,'0'
 mov [es:di],al
 inc di
 loop .int_out
 pop dx                          ; Rest 0..999
 test dx,dx
 jz .done
 mov byte [es:di],','
 inc di
 ; drei Ziffern, Nullen am Ende weglassen
 mov ax,dx
 mov bx,100
 xor dx,dx
 div bx                          ; AL=Hundertstel, DX=Rest
 push dx
 add al,'0'
 mov [es:di],al
 inc di
 pop ax
 mov bx,10
 xor dx,dx
 div bx                          ; AL=Zehntel, DL=Hundertstel... 
 ; AX: Quotient in AL, Rest in DX
 push dx
 add al,'0'
 mov [es:di],al
 inc di
 pop ax
 add al,'0'
 mov [es:di],al
 inc di
 ; Nullen am Ende kuerzen (mindestens eine Nachkommastelle)
.trim:
 cmp byte [es:di-1],'0'
 jne .done
 cmp byte [es:di-2],','
 je .done
 dec di
 jmp .trim
.done:
 mov byte [es:di],0
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Zutatzeile mit Mengenfaktor versehen: SI/CX -> SCR_LINE2,
; Rueckgabe CX=Laenge. Ohne erkennbare Menge bleibt die Zeile
; unveraendert (ehrlich statt falsch gerechnet).
scale_line:
 push bx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 cmp byte [ST_FACTOR],1
 je .copy_plain
 mov di,PARSE_NEW
 call parse_line
 jnc .copy_plain
 ; Menge skalieren
 mov di,PARSE_NEW
 mov ax,[es:di]
 mov dx,[es:di+2]
 cmp byte [ST_FACTOR],2
 je .double
 ; halbieren: DX:AX / 2
 shr dx,1
 rcr ax,1
 jmp .format
.double:
 add ax,ax
 adc dx,dx
.format:
 mov di,SCR_LINE2
 call format_qty
 ; Einheit und Rest anhaengen
 mov si,PARSE_NEW
 cmp word [es:si+6],0
 je .append_rest
 mov byte [es:di],' '
 inc di
 push si
 mov cx,[es:si+6]
 mov si,[es:si+4]
 call .append
 pop si
.append_rest:
 cmp word [es:si+10],0
 je .done
 mov byte [es:di],' '
 inc di
 mov cx,[es:si+10]
 mov si,[es:si+8]
 call .append
.done:
 mov byte [es:di],0
 mov cx,di
 sub cx,SCR_LINE2
 jmp .out
.copy_plain:
 mov di,SCR_LINE2
 cmp cx,200
 jbe .copy_len_ok
 mov cx,200
.copy_len_ok:
 push cx
.copy_loop:
 test cx,cx
 jz .copied
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .copy_loop
.copied:
 mov byte [es:di],0
 pop cx
.out:
 pop es
 pop di
 pop si
 pop dx
 pop bx
 ret
.append:
 ; SI/CX an ES:DI anhaengen (max. bis SCR_LINE2+240)
 test cx,cx
 jz .append_done
.append_loop:
 cmp di,SCR_LINE2+240
 jae .append_done
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jnz .append_loop
.append_done:
 ret

; ---------------------------------------------------------------- Einkauf
; Zeile in die Einkaufsliste aufnehmen: SI/CX im Hauptpuffer.
; Gleiche Zutat (gleiche Einheit und gleicher Rest) wird mit
; addierter Menge zusammengefuehrt, exakte Doppelgaenger werden
; nicht doppelt aufgenommen. Rueckgabe AX: 0=neu, 1=zusammen-
; gefuehrt/uebersprungen, 2=Liste voll.
; Achtung: ST_T3/ST_T4 bleiben erhalten (Zaehler des Aufrufers).
shop_add_line:
 push bp
 mov bp,sp
 sub sp,14
 ; [bp-2]=SI, [bp-4]=CX, [bp-6]=Index, [bp-8]=Eintrag
 ; [bp-10]=Ergebnis, [bp-12]=T3 sichern, [bp-14]=T4 sichern
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov ax,[ST_T3]
 mov [bp-12],ax
 mov ax,[ST_T4]
 mov [bp-14],ax
 mov es,[ST_BUFSEG]
 ; Leerzeichen am Anfang/Ende abschneiden
.trim_front:
 test cx,cx
 jz .empty
 cmp byte [es:si],' '
 jne .trim_back
 inc si
 dec cx
 jmp .trim_front
.trim_back:
 test cx,cx
 jz .empty
 mov bx,si
 add bx,cx
 dec bx
 cmp byte [es:bx],' '
 jne .trimmed
 dec cx
 jmp .trim_back
.empty:
 mov word [bp-10],1
 jmp .out
.trimmed:
 cmp cx,62
 jbe .len_ok
 mov cx,62
.len_ok:
 mov [bp-2],si
 mov [bp-4],cx
 mov di,PARSE_NEW
 call parse_line
 mov word [bp-6],0
.item_loop:
 mov ax,[bp-6]
 cmp ax,[ST_SHOPCOUNT]
 jae .append
 mov bx,SHOP_ITEM
 mul bx
 add ax,BUF_SHOP
 mov [bp-8],ax
 ; vorhandenen Eintrag zerlegen
 mov bx,ax
 xor ch,ch
 mov cl,[es:bx+1]
 mov si,ax
 add si,2
 mov di,PARSE_OLD
 call parse_line
 ; beide mit Menge?
 mov bx,PARSE_NEW
 cmp byte [es:bx+12],0
 je .exact_check
 mov bx,PARSE_OLD
 cmp byte [es:bx+12],0
 je .exact_check
 ; Einheit gleich?
 mov bx,PARSE_NEW
 mov si,[es:bx+4]
 mov cx,[es:bx+6]
 mov bx,PARSE_OLD
 mov di,[es:bx+4]
 mov dx,[es:bx+6]
 call equal_norm
 jnc .next_item
 ; Rest gleich?
 mov bx,PARSE_NEW
 mov si,[es:bx+8]
 mov cx,[es:bx+10]
 mov bx,PARSE_OLD
 mov di,[es:bx+8]
 mov dx,[es:bx+10]
 call equal_norm
 jnc .next_item
 ; Mengen addieren und Eintrag neu schreiben
 mov bx,PARSE_OLD
 mov ax,[es:bx]
 mov dx,[es:bx+2]
 mov bx,PARSE_NEW
 add ax,[es:bx]
 adc dx,[es:bx+2]
 mov di,SCR_LINE
 call format_qty
 ; Einheit des alten Eintrags anhaengen
 mov bx,PARSE_OLD
 cmp word [es:bx+6],0
 je .merge_rest
 mov byte [es:di],' '
 inc di
 mov cx,[es:bx+6]
 mov si,[es:bx+4]
 call .append_scr
.merge_rest:
 mov bx,PARSE_OLD
 cmp word [es:bx+10],0
 je .merge_write
 mov byte [es:di],' '
 inc di
 mov cx,[es:bx+10]
 mov si,[es:bx+8]
 call .append_scr
.merge_write:
 mov byte [es:di],0
 mov cx,di
 sub cx,SCR_LINE
 cmp cx,62
 jbe .merge_len_ok
 mov cx,62
.merge_len_ok:
 ; in den Eintrag kopieren
 mov di,[bp-8]
 mov [es:di+1],cl
 add di,2
 mov si,SCR_LINE
.merge_copy:
 test cx,cx
 jz .merged
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .merge_copy
.merged:
 mov byte [es:di],0
 mov word [bp-10],1
 jmp .out
.exact_check:
 mov si,[bp-2]
 mov cx,[bp-4]
 mov di,[bp-8]
 add di,2
 mov bx,[bp-8]
 xor dh,dh
 mov dl,[es:bx+1]
 call equal_norm
 jnc .next_item
 mov word [bp-10],1              ; schon vorhanden
 jmp .out
.next_item:
 inc word [bp-6]
 jmp .item_loop
.append:
 cmp word [ST_SHOPCOUNT],SHOP_MAX
 jae .full
 mov ax,[ST_SHOPCOUNT]
 mov bx,SHOP_ITEM
 mul bx
 add ax,BUF_SHOP
 mov di,ax
 mov byte [es:di],0
 mov cx,[bp-4]
 mov [es:di+1],cl
 add di,2
 mov si,[bp-2]
.append_copy:
 test cx,cx
 jz .appended
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .append_copy
.appended:
 mov byte [es:di],0
 inc word [ST_SHOPCOUNT]
 mov word [bp-10],0
 jmp .out
.full:
 mov word [bp-10],2
.out:
 mov ax,[bp-12]
 mov [ST_T3],ax
 mov ax,[bp-14]
 mov [ST_T4],ax
 mov ax,[bp-10]
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 add sp,14
 pop bp
 ret
.append_scr:
 ; SI/CX an ES:DI anhaengen (SCR_LINE, max. +240)
 test cx,cx
 jz .append_scr_done
.append_scr_loop:
 cmp di,SCR_LINE+240
 jae .append_scr_done
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jnz .append_scr_loop
.append_scr_done:
 ret

; Eigenen Eintrag aus dem Eingabefeld aufnehmen
shop_add_input:
 cmp byte [ST_SHOPINLEN],0
 je .empty
 push cx
 push si
 mov si,SCR_SHOPIN
 xor ch,ch
 mov cl,[ST_SHOPINLEN]
 call shop_add_line
 pop si
 pop cx
 push ax
 mov byte [ST_SHOPINLEN],0
 push es
 mov es,[ST_BUFSEG]
 mov byte [es:SCR_SHOPIN],0
 pop es
 call save_shop
 jc .save_err_pop
 pop ax
 cmp ax,2
 je .full
 cmp ax,1
 je .merged
 mov si,str_shop_added
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 ; Auswahl auf den neuen Eintrag
 mov ax,[ST_SHOPCOUNT]
 test ax,ax
 jz .done
 dec ax
 mov [ST_SHOPSEL],ax
 call keep_set                   ; neuen Eintrag zeigen
.done:
 ret
.merged:
 mov si,str_shop_merged
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 ret
.full:
 mov si,str_shop_full
 call set_error
 ret
.save_err_pop:
 pop ax
 mov si,str_err_save_shop
 call set_error
 ret
.empty:
 mov si,str_shop_input_empty
 call set_error
 ret

; Ausgewaehlten Eintrag loeschen
shop_delete_selected:
 cmp word [ST_SHOPCOUNT],0
 je .empty
 push bx
 push cx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov ax,[ST_SHOPSEL]
 mov bx,SHOP_ITEM
 mul bx
 mov di,ax
 add di,BUF_SHOP
 mov si,di
 add si,SHOP_ITEM
 mov ax,[ST_SHOPCOUNT]
 sub ax,[ST_SHOPSEL]
 dec ax
 mov bx,SHOP_ITEM
 mul bx
 mov cx,ax
.shift:
 test cx,cx
 jz .shifted
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .shift
.shifted:
 dec word [ST_SHOPCOUNT]
 mov ax,[ST_SHOPSEL]
 cmp ax,[ST_SHOPCOUNT]
 jb .sel_ok
 mov ax,[ST_SHOPCOUNT]
 test ax,ax
 jz .sel_zero
 dec ax
.sel_zero:
 mov [ST_SHOPSEL],ax
.sel_ok:
 pop es
 pop di
 pop si
 pop cx
 pop bx
 call keep_set                   ; Auswahl sichtbar zeigen
 call save_shop
 jc .save_err
 mov si,str_shop_deleted
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 ret
.save_err:
 mov si,str_err_save_shop
 call set_error
 ret
.empty:
 mov si,str_shop_already_empty
 call set_error
 ret

; Abgehakte Eintraege entfernen ("Aufraeumen")
shop_cleanup:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 xor bx,bx                       ; Leseindex
 xor dx,dx                       ; Schreibindex
 xor cx,cx                       ; entfernt
.loop:
 cmp bx,[ST_SHOPCOUNT]
 jae .done
 mov ax,bx
 push bx
 push cx
 push dx
 mov bx,SHOP_ITEM
 mul bx
 mov si,ax
 add si,BUF_SHOP
 pop dx
 pop cx
 pop bx
 cmp byte [es:si],0
 jne .remove
 ; behalten: ggf. nach vorn kopieren
 cmp dx,bx
 je .keep
 mov ax,dx
 push bx
 push cx
 push dx
 push si
 mov bx,SHOP_ITEM
 mul bx
 mov di,ax
 add di,BUF_SHOP
 pop si
 mov cx,SHOP_ITEM
.copy:
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 loop .copy
 pop dx
 pop cx
 pop bx
.keep:
 inc dx
 inc bx
 jmp .loop
.remove:
 inc cx
 inc bx
 jmp .loop
.done:
 mov [ST_SHOPCOUNT],dx
 mov word [ST_SHOPSEL],0
 mov word [ST_SHOPTOP],0
 call keep_set                   ; Liste von vorn zeigen
 push cx
 pop ax
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 push ax
 call save_shop
 jc .save_err
 pop ax
 test ax,ax
 jz .none
 push ax
 mov si,str_cleanup1
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 pop ax
 call status_append_num
 mov si,str_cleanup2
 call status_append_cs
 ret
.none:
 mov si,str_cleanup_none
 call set_error
 ret
.save_err:
 pop ax
 mov si,str_err_save_shop
 call set_error
 ret

; Ganze Liste leeren (nach Rueckfrage)
clear_shop:
 mov word [ST_SHOPCOUNT],0
 mov word [ST_SHOPSEL],0
 mov word [ST_SHOPTOP],0
 call keep_set                   ; leere Liste von vorn
 call save_shop
 jc .save_err
 mov si,str_shop_cleared
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 ret
.save_err:
 mov si,str_err_save_shop
 call set_error
 ret

; ---------------------------------------------------------------- Dateien
; Datenordner-Kandidaten stehen in strings.inc (base_dirs).
; Pfad bauen: AL=Ordnerindex, SI=Dateiname (CS), DI=Ziel im
; Hauptpuffer. Ergebnis ASCIIZ in ES:DI.
build_path:
 push bx
 push cx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 xor bh,bh
 mov bl,al
 add bx,bx
 mov bx,[cs:base_dirs+bx]        ; BX = Ordnertext (CS)
.copy_base:
 mov al,[cs:bx]
 test al,al
 jz .base_done
 mov [es:di],al
 inc bx
 inc di
 jmp .copy_base
.base_done:
 ; Trennzeichen nur, wenn ein Ordner davorsteht (ST_TMPB,
 ; von build_path2 gesetzt; letzter Rueckfall ist der
 ; aktuelle Ordner ohne Vorsatz).
 cmp byte [ST_TMPB],0
 je .no_sep
 mov byte [es:di],'\'
 inc di
.no_sep:
.copy_name:
 mov al,[cs:si]
 mov [es:di],al
 inc si
 inc di
 test al,al
 jnz .copy_name
 pop es
 pop di
 pop si
 pop cx
 pop bx
 ret

; Pfad bauen mit Merker: AL=Index (0..4 mit Ordner, 5=leer)
; Setzt ST_TMPB=1 wenn ein Ordner davorsteht.
build_path2:
 cmp al,5
 je .empty_base
 mov byte [ST_TMPB],1
 jmp build_path
.empty_base:
 mov byte [ST_TMPB],0
 jmp build_path

; Ordner anlegen (Fehler ignorieren, z. B. existiert schon): AL=Index
dos_mkdir_base:
 push bx
 push dx
 push ds
 cmp al,5
 jae .done
 xor bh,bh
 mov bl,al
 add bx,bx
 mov dx,[cs:base_dirs+bx]
 push cs
 pop ds
 mov ah,0x39                     ; DOS Ordner anlegen
 int 0x21
.done:
 pop ds
 pop dx
 pop bx
 ret

; Datei zum Lesen oeffnen: SI=Pfad im Hauptpuffer -> AX=Handle, CF
dos_open_read:
 push bx
 push dx
 push ds
 mov dx,si
 mov ds,[ST_BUFSEG]
 mov ax,0x3d00
 int 0x21
 pop ds
 pop dx
 pop bx
 ret

; Datei neu anlegen/abschneiden: SI=Pfad -> AX=Handle, CF
dos_create:
 push bx
 push cx
 push dx
 push ds
 mov dx,si
 mov ds,[ST_BUFSEG]
 xor cx,cx
 mov ah,0x3c
 int 0x21
 pop ds
 pop dx
 pop cx
 pop bx
 ret

; Datei schliessen: BX=Handle
dos_close:
 push ax
 push bx
 test bx,bx
 jz .done
 mov ah,0x3e
 int 0x21
.done:
 pop bx
 pop ax
 ret

; Schreiben: BX=Handle, SI=Offset, CX=Byte (Hauptpuffer). CF=Fehler
dos_write:
 push ax
 push bx
 push cx
 push dx
 push ds
 test cx,cx
 jz .ok
 mov dx,si
 mov ds,[ST_BUFSEG]
 mov ah,0x40
 int 0x21
 jc .err
 cmp ax,cx
 jne .err
.ok:
 pop ds
 pop dx
 pop cx
 pop bx
 pop ax
 clc
 ret
.err:
 pop ds
 pop dx
 pop cx
 pop bx
 pop ax
 stc
 ret

; Lesen bis EOF oder Maximum: BX=Handle, DI=Ziel, CX=Maximum.
; Rueckgabe AX=gelesen, ST_T1=1 wenn Datei laenger als Maximum,
; CF=1 bei Lesefehler.
dos_read_all:
 push bp
 mov bp,sp
 sub sp,8
 ; [bp-2]=Handle, [bp-4]=Ziel, [bp-6]=Maximum, [bp-8]=gelesen
 push bx
 push cx
 push dx
 push ds
 mov [bp-2],bx
 mov [bp-4],di
 mov [bp-6],cx
 mov word [bp-8],0
 mov byte [ST_T1],0
.loop:
 mov cx,[bp-6]
 sub cx,[bp-8]
 jz .check_more
 mov bx,[bp-2]
 mov dx,[bp-4]
 add dx,[bp-8]
 push ds
 mov ds,[ST_BUFSEG]
 mov ah,0x3f
 int 0x21
 pop ds
 jc .err
 test ax,ax
 jz .done                        ; EOF
 add [bp-8],ax
 jmp .loop
.check_more:
 ; Noch ein Byte da?
 mov bx,[bp-2]
 mov dx,SCR_HDR+30
 mov cx,1
 push ds
 mov ds,[ST_BUFSEG]
 mov ah,0x3f
 int 0x21
 pop ds
 jc .err
 test ax,ax
 jz .done
 mov byte [ST_T1],1
.done:
 mov ax,[bp-8]
 pop ds
 pop dx
 pop cx
 pop bx
 add sp,8
 pop bp
 clc
 ret
.err:
 pop ds
 pop dx
 pop cx
 pop bx
 add sp,8
 pop bp
 stc
 ret

; Genau CX Byte lesen: BX=Handle, DI=Ziel. CF=Fehler/zu kurz
dos_read_exact:
 push ax
 push cx
 push dx
 push ds
 mov dx,di
 mov ds,[ST_BUFSEG]
 mov ah,0x3f
 int 0x21
 jc .err
 cmp ax,cx
 jne .err
 pop ds
 pop dx
 pop cx
 pop ax
 clc
 ret
.err:
 pop ds
 pop dx
 pop cx
 pop ax
 stc
 ret

; Datei loeschen: SI=Pfad (Fehler wird dem Aufrufer gemeldet)
dos_delete:
 push ax
 push dx
 push ds
 mov dx,si
 mov ds,[ST_BUFSEG]
 mov ah,0x41
 int 0x21
 pop ds
 pop dx
 pop ax
 ret

; Umbenennen: SI=alter Pfad, DI=neuer Pfad (beide Hauptpuffer)
dos_rename:
 push ax
 push dx
 push ds
 push es
 mov dx,si
 mov es,[ST_BUFSEG]
 mov ds,[ST_BUFSEG]
 mov ah,0x56
 int 0x21
 pop es
 pop ds
 pop dx
 pop ax
 ret

; ---------------------------------------------------------- Eigene Rezepte laden
; BACKBUCH.DAT: Kopf 16 Byte ("GBBK", Version, Anzahl, Bytezahl),
; danach Datensaetze 'R',Kategorie,Laenge,CRC,Text.
load_own:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov byte [ST_OWNCOUNT],0
 mov word [ST_OWNBYTES],0
 mov byte [ST_OWNSTATE],1
 xor bx,bx                       ; Ordnerindex
.try_base:
 cmp bx,6
 jae .done
 mov al,bl
 mov si,str_file_own_dat
 mov di,SCR_PATH
 call build_path2
 mov si,SCR_PATH
 call dos_open_read
 jnc .opened
 inc bx
 jmp .try_base
.opened:
 mov [ST_PATHIDX],bl
 mov [ST_FILEHANDLE],ax
 mov bx,ax
 mov di,SCR_HDR
 mov cx,16
 call dos_read_exact
 jc .corrupt_close
 mov es,[ST_BUFSEG]
 cmp word [es:SCR_HDR],0x4247    ; "GB"
 jne .corrupt_close
 cmp word [es:SCR_HDR+2],0x4b42  ; "BK"
 jne .corrupt_close
 cmp byte [es:SCR_HDR+4],1       ; Version
 jne .corrupt_close
 mov al,[es:SCR_HDR+5]
 cmp al,OWN_COUNT_MAX
 ja .corrupt_close
 mov [ST_OWNCOUNT],al
 mov ax,[es:SCR_HDR+6]
 cmp ax,OWN_MAX
 ja .too_big_close
 mov [ST_OWNBYTES],ax
 mov bx,[ST_FILEHANDLE]
 mov di,BUF_OWN
 mov cx,OWN_MAX
 call dos_read_all
 jc .corrupt_close
 cmp byte [ST_T1],0
 jne .too_big_close
 cmp ax,[ST_OWNBYTES]
 jne .corrupt_close
 mov bx,[ST_FILEHANDLE]
 call dos_close
 ; Datensaetze einzeln pruefen (Kennung, Kategorie, Laenge, CRC)
 call validate_own
 jc .corrupt
 mov byte [ST_OWNSTATE],0
 jmp .done
.corrupt_close:
 mov bx,[ST_FILEHANDLE]
 call dos_close
.corrupt:
 mov byte [ST_OWNCOUNT],0
 mov word [ST_OWNBYTES],0
 mov byte [ST_OWNSTATE],2
 jmp .done
.too_big_close:
 mov bx,[ST_FILEHANDLE]
 call dos_close
 mov byte [ST_OWNCOUNT],0
 mov word [ST_OWNBYTES],0
 mov byte [ST_OWNSTATE],3
.done:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Alle eigenen Datensaetze in BUF_OWN pruefen. CF=1 beschaedigt.
validate_own:
 push bx
 push cx
 push dx
 push si
 push es
 mov es,[ST_BUFSEG]
 mov si,BUF_OWN
 mov ax,[ST_OWNBYTES]
 add ax,BUF_OWN
 mov dx,ax                       ; Ende
 xor bx,bx                       ; gezaehlte Datensaetze
.loop:
 cmp si,dx
 jae .end_check
 cmp byte [es:si],'R'
 jne .err
 cmp byte [es:si+1],CAT_COUNT
 jae .err
 mov cx,[es:si+2]
 cmp cx,10
 jb .err
 cmp cx,OWN_TEXT_MAX
 ja .err
 mov ax,si
 add ax,6
 add ax,cx
 cmp ax,dx
 ja .err
 ; Text muss mit NUL enden und #Zutaten/#Anleitung enthalten
 push si
 push cx
 push dx
 add si,6
 mov ax,[ST_BUFSEG]
 call crc16_seg                  ; SI/CX, AX=Segment -> AX=CRC
 pop dx
 pop cx
 pop si
 cmp ax,[es:si+4]
 jne .err
 mov ax,cx
 add ax,6
 add si,ax
 inc bx
 jmp .loop
.end_check:
 cmp si,dx
 jne .err
 cmp bl,[ST_OWNCOUNT]
 jne .err
 clc
 jmp .out
.err:
 stc
.out:
 pop es
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------- Eigene Rezepte speichern
; Schreibt BACKBUCH.NEW, loescht BACKBUCH.DAT, benennt um.
; War die alte Datei beschaedigt, wird sie vorher als
; BACKBUCH.SIK gesichert statt still ueberschrieben.
; CF=1 bei Fehler.
save_own:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 cmp byte [ST_OWNSTATE],2
 je .backup_corrupt
 cmp byte [ST_OWNSTATE],3
 je .backup_corrupt
 jmp .write
.backup_corrupt:
 ; beschaedigte Datei sichern
 mov al,[ST_PATHIDX]
 cmp al,0xff
 je .write                       ; kein bekannter Ordner: neu
 mov si,str_file_own_sik
 mov di,SCR_PATH2
 call build_path2
 mov si,SCR_PATH2
 call dos_delete                 ; alte Sicherung ersetzen
 mov al,[ST_PATHIDX]
 mov si,str_file_own_dat
 mov di,SCR_PATH
 call build_path2
 mov si,SCR_PATH
 mov di,SCR_PATH2
 call dos_rename
 jc .err                         ; nicht sichern koennen: abbrechen
 mov byte [ST_OWNSTATE],0
 mov si,str_own_backup
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
.write:
 ; Ordner bestimmen: bekannter zuerst, sonst alle versuchen
 xor bx,bx
 cmp byte [ST_PATHIDX],0xff
 je .try_base
 mov bl,[ST_PATHIDX]
.try_base:
 cmp bx,6
 jae .err
 mov al,bl
 call dos_mkdir_base
 mov al,bl
 mov si,str_file_own_new
 mov di,SCR_PATH
 call build_path2
 mov si,SCR_PATH
 call dos_create
 jnc .created
 cmp byte [ST_PATHIDX],0xff
 jne .err                        ; bekannter Ordner geht nicht
 inc bx
 jmp .try_base
.created:
 mov [ST_PATHIDX],bl
 mov [ST_FILEHANDLE],ax
 ; Kopf schreiben
 mov es,[ST_BUFSEG]
 mov word [es:SCR_HDR],0x4247
 mov word [es:SCR_HDR+2],0x4b42
 mov byte [es:SCR_HDR+4],1
 mov al,[ST_OWNCOUNT]
 mov [es:SCR_HDR+5],al
 mov ax,[ST_OWNBYTES]
 mov [es:SCR_HDR+6],ax
 mov word [es:SCR_HDR+8],0
 mov word [es:SCR_HDR+10],0
 mov word [es:SCR_HDR+12],0
 mov word [es:SCR_HDR+14],0
 mov bx,[ST_FILEHANDLE]
 mov si,SCR_HDR
 mov cx,16
 call dos_write
 jc .write_err
 mov bx,[ST_FILEHANDLE]
 mov si,BUF_OWN
 mov cx,[ST_OWNBYTES]
 call dos_write
 jc .write_err
 mov bx,[ST_FILEHANDLE]
 call dos_close
 ; alte Datei loeschen, neue umbenennen
 mov al,[ST_PATHIDX]
 mov si,str_file_own_dat
 mov di,SCR_PATH2
 call build_path2
 mov si,SCR_PATH2
 call dos_delete                 ; Fehler ok, wenn sie fehlte
 mov si,SCR_PATH                 ; .NEW
 mov di,SCR_PATH2                ; .DAT
 call dos_rename
 jc .err
 mov byte [ST_OWNSTATE],0
 clc
 jmp .out
.write_err:
 mov bx,[ST_FILEHANDLE]
 call dos_close
 mov si,SCR_PATH
 call dos_delete
.err:
 stc
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------- Einkaufsliste laden
; EINKAUF.DAT: Kopf 16 Byte ("GBEK", Version, Anzahl, Bytezahl),
; danach Eintraege Abgehakt-Byte, Laenge-Byte, Text.
load_shop:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov word [ST_SHOPCOUNT],0
 mov byte [ST_SHOPSTATE],1
 xor bx,bx
.try_base:
 cmp bx,6
 jae .done
 mov al,bl
 mov si,str_file_shop_dat
 mov di,SCR_PATH
 call build_path2
 mov si,SCR_PATH
 call dos_open_read
 jnc .opened
 inc bx
 jmp .try_base
.opened:
 cmp byte [ST_PATHIDX],0xff
 jne .keep_path
 mov [ST_PATHIDX],bl
.keep_path:
 mov [ST_FILEHANDLE],ax
 mov bx,ax
 mov di,SCR_HDR
 mov cx,16
 call dos_read_exact
 jc .corrupt_close
 mov es,[ST_BUFSEG]
 cmp word [es:SCR_HDR],0x4247    ; "GB"
 jne .corrupt_close
 cmp word [es:SCR_HDR+2],0x4b45  ; "EK"
 jne .corrupt_close
 cmp byte [es:SCR_HDR+4],1
 jne .corrupt_close
 mov ax,[es:SCR_HDR+6]
 cmp ax,SHOP_MAX*64
 ja .corrupt_close
 mov [ST_T3],ax                  ; Bytezahl merken
 ; Eintraege einzeln lesen und pruefen (kein grosser Puffer noetig)
 mov es,[ST_BUFSEG]
 xor ah,ah
 mov al,[es:SCR_HDR+5]
 cmp ax,SHOP_MAX
 ja .corrupt_close
 mov [ST_T4],ax                  ; erwartete Anzahl
 xor bx,bx                       ; Eintraege
 xor dx,dx                       ; gelesene Byte
.convert:
 cmp bx,[ST_T4]
 jae .converted
 mov ax,bx
 push bx
 push dx
 mov bx,SHOP_ITEM
 mul bx
 mov di,ax
 add di,BUF_SHOP
 mov bx,[ST_FILEHANDLE]
 mov cx,2
 call dos_read_exact             ; Abgehakt + Laenge
 pop dx
 pop bx
 jc .corrupt_close
 mov ax,bx
 push bx
 push dx
 mov bx,SHOP_ITEM
 mul bx
 mov di,ax
 add di,BUF_SHOP
 mov es,[ST_BUFSEG]
 xor ch,ch
 mov cl,[es:di+1]
 cmp cl,62
 ja .corrupt_pop
 add di,2
 mov bx,[ST_FILEHANDLE]
 call dos_read_exact             ; Text
 pop dx
 pop bx
 jc .corrupt_close
 mov ax,bx
 push bx
 push dx
 mov bx,SHOP_ITEM
 mul bx
 mov di,ax
 add di,BUF_SHOP
 pop dx
 mov es,[ST_BUFSEG]
 xor ah,ah
 mov al,[es:di+1]
 add ax,2
 add dx,ax
 xor ah,ah
 mov al,[es:di+1]
 add di,2
 add di,ax
 mov byte [es:di],0
 pop bx
 inc bx
 jmp .convert
.corrupt_pop:
 pop dx
 pop bx
 jmp .corrupt_close
.converted:
 cmp dx,[ST_T3]
 jne .corrupt_close
 mov [ST_SHOPCOUNT],bx
 ; Darf nichts mehr folgen
 mov bx,[ST_FILEHANDLE]
 mov di,SCR_HDR+30
 mov cx,1
 push ds
 mov ds,[ST_BUFSEG]
 mov ah,0x3f
 int 0x21
 pop ds
 jc .corrupt_close
 test ax,ax
 jnz .corrupt_close
 mov bx,[ST_FILEHANDLE]
 call dos_close
 mov byte [ST_SHOPSTATE],0
 jmp .done
.corrupt_close:
 mov bx,[ST_FILEHANDLE]
 call dos_close
.corrupt:
 mov word [ST_SHOPCOUNT],0
 mov byte [ST_SHOPSTATE],2
.done:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------- Einkaufsliste speichern
save_shop:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 cmp byte [ST_SHOPSTATE],2
 jne .write
 ; beschaedigte Datei als EINKAUF.SIK sichern
 mov al,[ST_PATHIDX]
 cmp al,0xff
 je .write
 mov si,str_file_shop_sik
 mov di,SCR_PATH2
 call build_path2
 mov si,SCR_PATH2
 call dos_delete
 mov al,[ST_PATHIDX]
 mov si,str_file_shop_dat
 mov di,SCR_PATH
 call build_path2
 mov si,SCR_PATH
 mov di,SCR_PATH2
 call dos_rename
 jc .err
 mov byte [ST_SHOPSTATE],0
.write:
 xor bx,bx
 cmp byte [ST_PATHIDX],0xff
 je .try_base
 mov bl,[ST_PATHIDX]
.try_base:
 cmp bx,6
 jae .err
 mov al,bl
 call dos_mkdir_base
 mov al,bl
 mov si,str_file_shop_new
 mov di,SCR_PATH
 call build_path2
 mov si,SCR_PATH
 call dos_create
 jnc .created
 cmp byte [ST_PATHIDX],0xff
 jne .err
 inc bx
 jmp .try_base
.created:
 mov [ST_PATHIDX],bl
 mov [ST_FILEHANDLE],ax
 ; Bytezahl berechnen
 xor dx,dx
 xor bx,bx
.count_loop:
 cmp bx,[ST_SHOPCOUNT]
 jae .counted
 mov ax,bx
 push bx
 push dx
 mov bx,SHOP_ITEM
 mul bx
 mov si,ax
 add si,BUF_SHOP
 pop dx
 pop bx
 mov es,[ST_BUFSEG]
 xor ah,ah
 mov al,[es:si+1]
 add ax,2
 add dx,ax
 inc bx
 jmp .count_loop
.counted:
 mov es,[ST_BUFSEG]
 mov word [es:SCR_HDR],0x4247
 mov word [es:SCR_HDR+2],0x4b45
 mov byte [es:SCR_HDR+4],1
 mov ax,[ST_SHOPCOUNT]
 mov [es:SCR_HDR+5],al
 mov [es:SCR_HDR+6],dx
 mov word [es:SCR_HDR+8],0
 mov word [es:SCR_HDR+10],0
 mov word [es:SCR_HDR+12],0
 mov word [es:SCR_HDR+14],0
 mov bx,[ST_FILEHANDLE]
 mov si,SCR_HDR
 mov cx,16
 call dos_write
 jc .write_err
 ; Eintraege schreiben (Abgehakt, Laenge, Text am Stueck)
 xor bx,bx
.item_loop:
 cmp bx,[ST_SHOPCOUNT]
 jae .items_done
 mov ax,bx
 push bx
 mov bx,SHOP_ITEM
 mul bx
 mov si,ax
 add si,BUF_SHOP
 mov es,[ST_BUFSEG]
 xor ch,ch
 mov cl,[es:si+1]
 add cx,2
 mov bx,[ST_FILEHANDLE]
 call dos_write
 pop bx
 jc .write_err
 inc bx
 jmp .item_loop
.items_done:
 mov bx,[ST_FILEHANDLE]
 call dos_close
 mov al,[ST_PATHIDX]
 mov si,str_file_shop_dat
 mov di,SCR_PATH2
 call build_path2
 mov si,SCR_PATH2
 call dos_delete
 mov si,SCR_PATH
 mov di,SCR_PATH2
 call dos_rename
 jc .err
 mov byte [ST_SHOPSTATE],0
 clc
 jmp .out
.write_err:
 mov bx,[ST_FILEHANDLE]
 call dos_close
 mov si,SCR_PATH
 call dos_delete
.err:
 stc
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; ---------------------------------------------------------- Druckdatei
; Echter Spooler-Druck ist mit dem SDK nicht belegt (siehe
; RECHERCHE-DRUCK-BASEBOX.md). Daher schreibt "Druckdatei" eine
; sauber formatierte EINKAUF.TXT (CP850, CRLF, Kaestchen), die
; im GeoManager geoeffnet und in Notizblock/GeoWrite ueber den
; echten Spooler gedruckt werden kann.
print_shop_txt:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 cmp word [ST_SHOPCOUNT],0
 je .empty
 xor bx,bx
 cmp byte [ST_PATHIDX],0xff
 je .try_base
 mov bl,[ST_PATHIDX]
.try_base:
 cmp bx,6
 jae .err
 mov al,bl
 call dos_mkdir_base
 mov al,bl
 mov si,str_file_print
 mov di,SCR_PATH
 call build_path2
 mov si,SCR_PATH
 call dos_create
 jnc .created
 cmp byte [ST_PATHIDX],0xff
 jne .err
 inc bx
 jmp .try_base
.created:
 mov [ST_PATHIDX],bl
 mov [ST_FILEHANDLE],ax
 ; Kopfzeile mit Datum
 call txt_write_header
 jc .write_err
 mov si,str_txt_blank
 call txt_line_cs
 jc .write_err
 xor bx,bx
.item_loop:
 cmp bx,[ST_SHOPCOUNT]
 jae .items_done
 mov ax,bx
 push bx
 mov bx,SHOP_ITEM
 mul bx
 mov si,ax
 add si,BUF_SHOP
 mov es,[ST_BUFSEG]
 ; Zeile in SCR_LINE bauen: "[ ] " bzw. "[x] " + Text
 mov di,SCR_LINE
 mov byte [es:di],'['
 cmp byte [es:si],0
 je .box_empty
 mov byte [es:di+1],'x'
 jmp .box_done
.box_empty:
 mov byte [es:di+1],' '
.box_done:
 mov byte [es:di+2],']'
 mov byte [es:di+3],' '
 add di,4
 xor ch,ch
 mov cl,[es:si+1]
 add si,2
.copy_item:
 test cx,cx
 jz .item_copied
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .copy_item
.item_copied:
 mov cx,di
 sub cx,SCR_LINE
 mov si,SCR_LINE
 call txt_line_buf
 pop bx
 jc .write_err
 inc bx
 jmp .item_loop
.items_done:
 mov si,str_txt_blank
 call txt_line_cs
 jc .write_err
 mov si,str_txt_footer
 call txt_line_cs
 jc .write_err
 mov bx,[ST_FILEHANDLE]
 call dos_close
 mov si,str_print_saved
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 clc
 jmp .out
.write_err:
 mov bx,[ST_FILEHANDLE]
 call dos_close
 mov si,str_err_print
 call set_error
 jmp .out
.empty:
 mov si,str_shop_already_empty
 call set_error
 jmp .out
.err:
 mov si,str_err_print
 call set_error
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Kopfzeile "Einkaufsliste vom TT.MM.JJJJ" schreiben
txt_write_header:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_LINE
 mov si,str_txt_title
.copy_title:
 mov al,[cs:si]
 test al,al
 jz .date
 mov [es:di],al
 inc si
 inc di
 jmp .copy_title
.date:
 push di
 mov ah,0x2a
 int 0x21                        ; CX=Jahr DH=Monat DL=Tag
 pop di
 push cx                         ; Jahr
 push dx                         ; Monat/Tag
 xor ah,ah
 mov al,dl
 call .write_2digit
 mov byte [es:di],'.'
 inc di
 pop dx
 xor ah,ah
 mov al,dh
 call .write_2digit
 mov byte [es:di],'.'
 inc di
 pop ax                          ; Jahr
 call .write_year
 mov cx,di
 sub cx,SCR_LINE
 mov si,SCR_LINE
 call txt_line_buf
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret
.write_2digit:
 ; AL=0..99, ES:DI Ziel, DI rueckt vor
 push bx
 push dx
 xor ah,ah
 mov bx,10
 xor dx,dx
 div bx
 add al,'0'
 mov [es:di],al
 inc di
 mov ax,dx
 add al,'0'
 mov [es:di],al
 inc di
 pop dx
 pop bx
 ret
.write_year:
 ; AX=Jahr, ES:DI Ziel
 push bx
 push cx
 push dx
 xor cx,cx
 mov bx,10
.div:
 xor dx,dx
 div bx
 push dx
 inc cx
 test ax,ax
 jnz .div
.out:
 pop ax
 add al,'0'
 mov [es:di],al
 inc di
 loop .out
 pop dx
 pop cx
 pop bx
 ret

; Zeile aus Codesegment schreiben (SI ASCIIZ)
txt_line_cs:
 push cx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_LINE2
 xor cx,cx
.copy:
 mov al,[cs:si]
 test al,al
 jz .done
 mov [es:di],al
 inc si
 inc di
 inc cx
 jmp .copy
.done:
 mov si,SCR_LINE2
 call txt_line_buf
 pop es
 pop di
 pop si
 pop cx
 ret

; Zeile aus Hauptpuffer schreiben: SI/CX. Wandelt GEOS-Bytes in
; CP850 um und haengt CRLF an. CF=Schreibfehler.
txt_line_buf:
 push bx
 push cx
 push si
 push di
 push es
 mov es,[ST_BUFSEG]
 mov di,SCR_NORM
.convert:
 test cx,cx
 jz .converted
 mov al,[es:si]
 inc si
 dec cx
 cmp al,0x8a
 je .c_ae
 cmp al,0x9a
 je .c_oe
 cmp al,0x9f
 je .c_ue
 cmp al,0x80
 je .c_Ae
 cmp al,0x85
 je .c_Oe
 cmp al,0x86
 je .c_Ue
 cmp al,0xa7
 je .c_sz
 cmp al,0xa1
 je .c_deg
 cmp al,128
 jb .store
 mov al,'?'
 jmp .store
.c_ae:
 mov al,0x84
 jmp .store
.c_oe:
 mov al,0x94
 jmp .store
.c_ue:
 mov al,0x81
 jmp .store
.c_Ae:
 mov al,0x8e
 jmp .store
.c_Oe:
 mov al,0x99
 jmp .store
.c_Ue:
 mov al,0x9a
 jmp .store
.c_sz:
 mov al,0xe1
 jmp .store
.c_deg:
 mov al,0xf8
.store:
 mov [es:di],al
 inc di
 jmp .convert
.converted:
 mov byte [es:di],13
 mov byte [es:di+1],10
 add di,2
 mov cx,di
 sub cx,SCR_NORM
 mov bx,[ST_FILEHANDLE]
 mov si,SCR_NORM
 call dos_write
 pop es
 pop di
 pop si
 pop cx
 pop bx
 ret

; ---------------------------------------------------------------- Editor-Bedienung
; Feldtabelle steht bei draw_edit (edit_fields).
; Feld-Offset/-Groesse holen: AL=Feld 1..5 -> SI=Offset, CX=Groesse
edit_field_info:
 push bx
 dec al
 xor ah,ah
 mov bx,6
 mul bx
 mov bx,ax
 mov si,[cs:edit_fields+bx]
 mov cx,[cs:edit_fields+bx+2]
 pop bx
 ret

edit_new:
 push es
 mov es,[ST_BUFSEG]
 mov byte [es:ED_TITLE],0
 mov byte [es:ED_META1],0
 mov byte [es:ED_META2],0
 mov byte [es:ED_ING],0
 mov byte [es:ED_STEP],0
 pop es
 mov word [ST_EDITOWN],0xffff
 mov byte [ST_EDITCAT],0
 cmp byte [ST_CATF],1
 jb .cat_done
 cmp byte [ST_CATF],7
 ja .cat_done
 mov al,[ST_CATF]
 dec al
 mov [ST_EDITCAT],al
.cat_done:
 mov byte [ST_EDITFIELD],1
 mov byte [ST_EDITDIRTY],0
 mov byte [ST_MODE],MODE_EDIT
 mov si,str_edit_new_hint
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 ret

edit_selected:
 call selected_id
 jc .no_sel
 cmp ax,100
 jb .builtin
 mov [ST_CURID],ax
 call load_current
 jc .err
 jmp load_editor
.no_sel:
 mov si,str_no_selection
 call set_error
 ret
.builtin:
 mov si,str_builtin_noedit
 call set_error
 ret
.err:
 mov si,str_err_recipe
 call set_error
 ret

edit_current:
 cmp word [ST_CURID],100
 jb .builtin
 jmp load_editor
.builtin:
 mov si,str_builtin_noedit
 call set_error
 ret

; Aktuelles eigenes Rezept (BUF_CUR) in die Editorfelder laden
load_editor:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 mov ax,[ST_CURID]
 sub ax,100
 mov [ST_EDITOWN],ax
 mov al,[ST_CURCAT]
 mov [ST_EDITCAT],al
 mov es,[ST_BUFSEG]
 ; Felder leeren
 mov byte [es:ED_TITLE],0
 mov byte [es:ED_META1],0
 mov byte [es:ED_META2],0
 mov byte [es:ED_ING],0
 mov byte [es:ED_STEP],0
 ; Zeilenweise verteilen
 mov si,BUF_CUR
 mov ax,[ST_CURLEN]
 add ax,BUF_CUR
 mov dx,ax                       ; Ende
 xor bx,bx                       ; Zeilennummer/Abschnitt
.line_loop:
 cmp si,dx
 jae .done
 cmp byte [es:si],0
 je .done
 xor cx,cx
.find_eol:
 push bx
 mov bx,si
 add bx,cx
 cmp bx,dx
 jae .eol
 mov al,[es:bx]
 test al,al
 jz .eol
 cmp al,10
 je .eol
 inc cx
 pop bx
 jmp .find_eol
.eol:
 pop bx
 ; SI/CX = Zeile
 cmp byte [es:si],'#'
 je .section
 cmp bx,0
 je .to_title
 cmp bx,1
 je .to_meta1
 cmp bx,2
 je .to_meta2
 cmp bx,3
 je .to_ing
 cmp bx,4
 je .to_step
 jmp .next
.section:
 cmp byte [es:si+1],'Z'
 je .sec_ing
 cmp byte [es:si+1],'A'
 je .sec_step
 jmp .next
.sec_ing:
 mov bx,3
 jmp .next
.sec_step:
 mov bx,4
 jmp .next
.to_title:
 mov di,ED_TITLE
 mov ax,63
 call .append_field
 mov bx,1
 jmp .next
.to_meta1:
 mov di,ED_META1
 mov ax,95
 call .append_field
 mov bx,2
 jmp .next
.to_meta2:
 mov di,ED_META2
 mov ax,127
 call .append_field
 mov bx,3
 jmp .next
.to_ing:
 mov di,ED_ING
 mov ax,1215
 call .append_field
 jmp .next
.to_step:
 mov di,ED_STEP
 mov ax,2079
 call .append_field
.next:
 add si,cx
 cmp si,dx
 jae .done
 cmp byte [es:si],10
 jne .done
 inc si
 jmp .line_loop
.done:
 mov byte [ST_EDITFIELD],1
 mov byte [ST_EDITDIRTY],0
 mov byte [ST_MODE],MODE_EDIT
 call status_clear
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret
.append_field:
 ; Zeile SI/CX an Feld DI anhaengen (mit LF-Trenner), AX=Max.
 ; Erhaelt SI/CX/BX/DX.
 push bx
 push cx
 push dx
 push si
 push di
 mov dx,ax                       ; Maximum
 ; ans Feldende
 xor bx,bx
.find_end:
 cmp byte [es:di+bx],0
 je .at_end
 inc bx
 cmp bx,dx
 jb .find_end
 jmp .append_done
.at_end:
 test bx,bx
 jz .copy
 cmp bx,dx
 jae .append_done
 mov byte [es:di+bx],10
 inc bx
.copy:
 test cx,cx
 jz .terminate
 cmp bx,dx
 jae .terminate
 mov al,[es:si]
 mov [es:di+bx],al
 inc si
 inc bx
 dec cx
 jmp .copy
.terminate:
 mov byte [es:di+bx],0
.append_done:
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

edit_type_char:                   ; AL = Zeichen
 push bx
 push cx
 push si
 push es
 cmp byte [ST_EDITFIELD],0
 je .cat_field
 push ax                         ; Zeichen sichern: edit_field_info
 mov al,[ST_EDITFIELD]           ; loescht AH, field_len liefert AX
 call edit_field_info            ; SI, CX
 mov es,[ST_BUFSEG]
 push si
 push cx
 call field_len                  ; AX = Laenge
 pop cx
 pop si
 mov bx,ax
 pop ax                          ; Zeichen zurueck
 dec cx
 cmp bx,cx
 jae .full
 mov [es:si+bx],al
 inc bx
 mov byte [es:si+bx],0
 mov byte [ST_EDITDIRTY],1
 jmp .out
.cat_field:
 cmp al,' '
 jne .out
 inc byte [ST_EDITCAT]
 cmp byte [ST_EDITCAT],CAT_COUNT
 jb .cat_ok
 mov byte [ST_EDITCAT],0
.cat_ok:
 mov byte [ST_EDITDIRTY],1
 jmp .out
.full:
 mov si,str_field_full
 call set_error
.out:
 pop es
 pop si
 pop cx
 pop bx
 ret

edit_backspace:
 push bx
 push cx
 push si
 push es
 cmp byte [ST_EDITFIELD],0
 je .out
 mov al,[ST_EDITFIELD]
 call edit_field_info
 call field_len
 test ax,ax
 jz .out
 dec ax
 mov bx,ax
 mov es,[ST_BUFSEG]
 mov byte [es:si+bx],0
 mov byte [ST_EDITDIRTY],1
.out:
 pop es
 pop si
 pop cx
 pop bx
 ret

edit_enter:
 cmp byte [ST_EDITFIELD],4
 jae .newline
 jmp edit_next_field
.newline:
 mov al,10
 call edit_type_char
 ret

edit_next_field:
 inc byte [ST_EDITFIELD]
 cmp byte [ST_EDITFIELD],6
 jb .done
 mov byte [ST_EDITFIELD],0
.done:
 ret

edit_clear_field:
 push si
 push es
 cmp byte [ST_EDITFIELD],0
 je .out
 mov al,[ST_EDITFIELD]
 call edit_field_info
 mov es,[ST_BUFSEG]
 mov byte [es:si],0
 mov byte [ST_EDITDIRTY],1
.out:
 pop es
 pop si
 ret

edit_cancel:
 cmp byte [ST_EDITDIRTY],0
 je .leave
 mov byte [ST_CONFIRM],3
 mov si,str_ask_discard
 call set_status
 mov byte [ST_STATUSCOL],COL_RED
 ret
.leave:
 mov byte [ST_MODE],MODE_LIST
 call status_clear
 ret

; Ist ein Editorfeld leer (nur Leerzeichen/Zeilenumbrueche)?
; AL=Feld -> CF=1 leer
edit_field_empty:
 push bx
 push cx
 push si
 push es
 call edit_field_info
 mov es,[ST_BUFSEG]
 xor bx,bx
.loop:
 mov al,[es:si+bx]
 test al,al
 jz .empty
 cmp al,' '
 je .next
 cmp al,10
 je .next
 clc
 jmp .out
.next:
 inc bx
 jmp .loop
.empty:
 stc
.out:
 pop es
 pop si
 pop cx
 pop bx
 ret

; Eigenen Datensatz entfernen: AX=Index. Erhaelt nichts.
remove_own_record:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 call own_record_ptr             ; SI = Datensatz
 jc .done
 mov es,[ST_BUFSEG]
 mov cx,[es:si+2]
 add cx,6                        ; Datensatzlaenge
 mov di,si
 add si,cx
 mov ax,[ST_OWNBYTES]
 add ax,BUF_OWN
 sub ax,si
 mov dx,ax                       ; zu verschiebende Byte
 push cx
 mov cx,dx
.shift:
 test cx,cx
 jz .shifted
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .shift
.shifted:
 pop cx
 sub [ST_OWNBYTES],cx
 dec byte [ST_OWNCOUNT]
.done:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Text an ES:DI anhaengen (BUF_CUR-Aufbau), Grenzen pruefen.
; append_buf: SI/CX Hauptpuffer; append_cs: SI Codesegment.
; DI rueckt vor, CF=1 wenn kein Platz (dann nichts angehaengt
; ausser dem, was schon passte - Aufrufer prueft Gesamtlaenge).
append_buf:
 push ax
 push cx
 push si
.loop:
 test cx,cx
 jz .done
 cmp di,BUF_CUR+OWN_TEXT_MAX
 jae .full
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .loop
.done:
 clc
 jmp .out
.full:
 stc
.out:
 pop si
 pop cx
 pop ax
 ret

append_cs:
 push ax
 push si
.loop:
 mov al,[cs:si]
 test al,al
 jz .done
 cmp di,BUF_CUR+OWN_TEXT_MAX
 jae .full
 mov [es:di],al
 inc si
 inc di
 jmp .loop
.done:
 clc
 jmp .out
.full:
 stc
.out:
 pop si
 pop ax
 ret

; Editorinhalt als Rezept speichern (neu oder ersetzt)
edit_save:
 push bx
 push cx
 push dx
 push si
 push di
 push es
 ; Pflichtfelder pruefen
 mov al,1
 call edit_field_empty
 jc .need_title
 mov al,4
 call edit_field_empty
 jc .need_ing
 mov al,5
 call edit_field_empty
 jc .need_step
 ; Rezepttext in BUF_CUR aufbauen
 mov es,[ST_BUFSEG]
 mov di,BUF_CUR
 mov si,ED_TITLE
 call field_len
 mov cx,ax
 mov si,ED_TITLE
 call append_buf
 jc .too_long
 mov si,str_nl
 call append_cs
 mov al,2
 call edit_field_empty
 jc .meta1_default
 mov si,ED_META1
 call field_len
 mov cx,ax
 mov si,ED_META1
 call append_buf
 jc .too_long
 jmp .meta1_done
.meta1_default:
 mov si,str_meta1_default
 call append_cs
.meta1_done:
 mov si,str_nl
 call append_cs
 mov al,3
 call edit_field_empty
 jc .meta2_default
 mov si,ED_META2
 call field_len
 mov cx,ax
 mov si,ED_META2
 call append_buf
 jc .too_long
 jmp .meta2_done
.meta2_default:
 mov si,str_meta2_default
 call append_cs
.meta2_done:
 mov si,str_nl
 call append_cs
 mov si,str_section_ing
 call append_cs
 mov si,ED_ING
 call field_len
 mov cx,ax
 mov si,ED_ING
 call append_buf
 jc .too_long
 mov si,str_nl
 call append_cs
 mov si,str_section_step
 call append_cs
 mov si,ED_STEP
 call field_len
 mov cx,ax
 mov si,ED_STEP
 call append_buf
 jc .too_long
 mov si,str_nl
 call append_cs
 cmp di,BUF_CUR+OWN_TEXT_MAX
 jae .too_long
 mov byte [es:di],0
 inc di
 mov ax,di
 sub ax,BUF_CUR
 mov [ST_T3],ax                  ; Textlaenge inkl. NUL
 ; Platz pruefen (beim Ersetzen zaehlt der alte Datensatz nicht)
 mov ax,[ST_T3]
 add ax,6                        ; neuer Datensatz gesamt
 mov [ST_T4],ax
 cmp word [ST_EDITOWN],0xffff
 je .check_new
 mov ax,[ST_EDITOWN]
 call own_record_ptr
 jc .check_new
 mov ax,[es:si+2]
 add ax,6
 mov bx,[ST_OWNBYTES]
 sub bx,ax
 add bx,[ST_T4]
 cmp bx,OWN_MAX
 ja .own_full
 jmp .insert
.check_new:
 cmp byte [ST_OWNCOUNT],OWN_COUNT_MAX
 jae .own_full_count
 mov bx,[ST_OWNBYTES]
 add bx,[ST_T4]
 cmp bx,OWN_MAX
 ja .own_full
.insert:
 ; Beim Ersetzen alten Datensatz erst entfernen, dann an
 ; derselben Stelle einfuegen (Reihenfolge bleibt).
 mov bx,[ST_OWNBYTES]
 add bx,BUF_OWN                  ; Einfuegeposition: Ende
 cmp word [ST_EDITOWN],0xffff
 je .have_pos
 mov ax,[ST_EDITOWN]
 call own_record_ptr
 jc .have_pos
 mov bx,si                       ; Position des alten Datensatzes
 push bx
 mov ax,[ST_EDITOWN]
 call remove_own_record
 pop bx
.have_pos:
 ; Platz schaffen: Rest nach hinten verschieben
 mov si,[ST_OWNBYTES]
 add si,BUF_OWN
 mov di,si
 add di,[ST_T4]
 mov cx,si
 sub cx,bx                       ; zu verschiebende Byte
.shift_back:
 test cx,cx
 jz .shifted
 dec si
 dec di
 mov al,[es:si]
 mov [es:di],al
 dec cx
 jmp .shift_back
.shifted:
 ; Datensatzkopf schreiben
 mov di,bx
 mov byte [es:di],'R'
 mov al,[ST_EDITCAT]
 mov [es:di+1],al
 mov ax,[ST_T3]
 mov [es:di+2],ax
 ; CRC ueber den Text in BUF_CUR
 push bx
 push di
 mov si,BUF_CUR
 mov cx,[ST_T3]
 mov ax,[ST_BUFSEG]
 call crc16_seg
 pop di
 pop bx
 mov [es:di+4],ax
 ; Text kopieren
 add di,6
 mov si,BUF_CUR
 mov cx,[ST_T3]
.copy_text:
 test cx,cx
 jz .copied
 mov al,[es:si]
 mov [es:di],al
 inc si
 inc di
 dec cx
 jmp .copy_text
.copied:
 mov ax,[ST_T4]
 add [ST_OWNBYTES],ax
 inc byte [ST_OWNCOUNT]
 ; Index des gespeicherten Rezepts bestimmen
 cmp word [ST_EDITOWN],0xffff
 je .new_index
 mov ax,[ST_EDITOWN]
 jmp .have_index
.new_index:
 xor ah,ah
 mov al,[ST_OWNCOUNT]
 dec ax
.have_index:
 mov [ST_T3],ax                  ; eigener Index
 call save_own
 jc .save_failed
 mov byte [ST_EDITDIRTY],0
 ; Liste neu aufbauen und das Rezept anzeigen
 call rebuild_list
 mov ax,[ST_T3]
 add ax,100
 mov [ST_CURID],ax
 ; Auswahl in der Liste auf dieses Rezept setzen, wenn sichtbar
 push es
 mov es,[ST_BUFSEG]
 xor bx,bx
.find_sel:
 cmp bx,[ST_LISTCOUNT]
 jae .sel_done
 mov ax,bx
 add ax,ax
 push bx
 mov bx,ax
 mov ax,[es:SCR_IDS+bx]
 pop bx
 cmp ax,[ST_CURID]
 je .sel_found
 inc bx
 jmp .find_sel
.sel_found:
 mov [ST_LISTSEL],bx
.sel_done:
 pop es
 call load_current
 jc .saved_list
 mov word [ST_SCROLL],0
 mov byte [ST_MODE],MODE_RECIPE
.saved_list:
 mov si,str_saved1
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 xor ah,ah
 mov al,[ST_OWNCOUNT]
 call status_append_num
 mov si,str_saved2
 call status_append_cs
 jmp .out
.save_failed:
 ; Speicherstand wieder mit der Datei abgleichen, Eingaben
 ; im Editor bleiben erhalten.
 call load_own
 call rebuild_list
 mov si,str_err_save_own
 call set_error
 jmp .out
.need_title:
 mov byte [ST_EDITFIELD],1
 mov si,str_need_title
 call set_error
 jmp .out
.need_ing:
 mov byte [ST_EDITFIELD],4
 mov si,str_need_ing
 call set_error
 jmp .out
.need_step:
 mov byte [ST_EDITFIELD],5
 mov si,str_need_step
 call set_error
 jmp .out
.too_long:
 mov si,str_recipe_too_long
 call set_error
 jmp .out
.own_full:
 mov si,str_own_full
 call set_error
 jmp .out
.own_full_count:
 mov si,str_own_full_count
 call set_error
.out:
 pop es
 pop di
 pop si
 pop dx
 pop cx
 pop bx
 ret

; Ausgewaehltes eigenes Rezept loeschen (nach Rueckfrage)
delete_selected_own:
 call selected_id
 jc .done
 cmp ax,100
 jb .done
 sub ax,100
 call remove_own_record
 call save_own
 jc .save_failed
 call rebuild_list
 mov byte [ST_MODE],MODE_LIST    ; auch aus der Rezeptansicht
 call keep_set                   ; Auswahl sichtbar zeigen
 mov si,str_deleted_own
 call set_status
 mov byte [ST_STATUSCOL],COL_BLACK
 ret
.save_failed:
 call load_own
 call rebuild_list
 mov si,str_err_save_own
 call set_error
.done:
 ret

; ---------------------------------------------------------------- Daten
%include "strings.inc"
%include "logo.inc"
%include "rezepte.inc"

G1_FINISH
