#!/usr/bin/perl
# Nachbearbeitung fuer Backbuch 1.4.2 (GeoWorks 1, Ensemble-1.2-Profil des
# pcgeos-1-sdk-v2). Das SDK baut nur ein minimales Fenster (Primary, Titel,
# View). Dieses Skript ersetzt danach die Ressource 3 (den Interface-Block)
# durch einen erweiterten, echten Objektbaum der Oberflaeche:
#
#   * Datei-Menue mit Rezept oeffnen / Neues eigenes Rezept / Eigenes
#     Rezept aendern / Eigenes Rezept loeschen und einer Untergruppe mit
#     Einkaufsliste und Druckdatei schreiben. Die Gruppe traegt den
#     Hinweis 0x4047; dadurch macht die Motif-Oberflaeche daraus das
#     "Datei"-Menue und haengt "Verlassen" (F3) selbst an. So ist es im
#     PDF-Betrachter (geoworks-pdf-betrachter/icon/postbuild.pl) gebaut
#     und dort in GeoWorks 1.2.8 geprueft.
#   * Hilfe-Menue mit echtem Hilfefenster (Dialog mit GenTextDisplay,
#     formatierter Text aus out/help_*.bin, erzeugt von
#     tools/gen_helptext.py aus tools/help_de.txt) und den Knoepfen
#     Seite hoch / Seite runter / Schliessen. Herkunft: GeoZeit und
#     Net (geoworks-1-net-game/tools/postbuild.pl), deren Hilfefenster
#     wiederum dem der "Nacht der Amateure" (AMATEUR.GEO, GeoWorks 1.2)
#     nachgebaut ist.
#   * "Info ueber Backbuch" als GenSummons-Dialog in einer unsichtbaren
#     Gruppe, wie in der BeispielApp 2.4 (ueber Net uebernommen): innen
#     eine GenView fester Groesse, deren Ausgabe der Prozess zeichnet
#     (seit 1.2 mit JME-Logo wie PDF-Betrachter/Kochbuch), darunter
#     eine Leiste mit OK-Knopf. Der Menuepunkt steht seit 1.2 im
#     Datei-Menue vor der Verlassen-Gruppe (PDF/Kochbuch-Muster).
#   * Echte Knopfleiste unter der View (seit 1.2, Kochbuch-Muster):
#     GenInteraction mit sechs GenTriggern, Beschriftungen je Modus
#     als Moniker-Chunks, Umschalten per sync_buttons im Prozess.
#   * Die Haupt-View bekommt die echten Rollbalken der Oberflaeche
#     (Attribute 0xF830 / 0x8080 wie die Seiten-View des PDF-Betrachters,
#     dort von GeoDraw abgeschaut) und waechst mit dem Fenster
#     (Expand-Hinweise 0x4015/0x4014, Hoechstgroesse 10000 wie bei den
#     Ordner-Views des GeoManagers). Der Primary-Hinweis ist der
#     Fenstergroessen-Hinweis 7,2 aus Backbuch 1.0 (siehe unten).
#
# Alle anderen Ressourcen (Code, DGROUP, Application-Block mit Icon-Liste,
# die sechs Icon-Moniker) bleiben unveraendert aus dem SDK-Build. Es wird
# also nichts neu erfunden, sondern nur der Interface-Block ausgetauscht.
#
# Aufruf: perl tools/postbuild.pl eingabe.geo ausgabe.geo [hilfe-ordner]
# Der Hilfe-Ordner enthaelt help_txt.bin usw. und ist ohne Angabe "out"
# (relativ zum Arbeitsverzeichnis, build.sh ruft aus dem Projektordner).
use strict;
use warnings;
use lib (($ENV{SDK} || "../pcgeos-1-sdk-v2") . "/tools/lib");
use PCGEOS::Geos1::Format qw(from_bytes);
use PCGEOS::Geos1::Writer qw(build_geode);
use PCGEOS::Ensemble12::Objects qw(object_block build_objects text_moniker SAME_BLOCK);

my ($in, $out, $help_dir) = @ARGV;
die "Aufruf: postbuild.pl eingabe.geo ausgabe.geo [hilfe-ordner]\n" unless $out;
$help_dir //= 'out';

# Kleine Helfer wie in Net/PDF-Betrachter:
# slurp liest eine Datei roh ein, set16 schreibt ein 16-Bit-Wort (little
# endian) an eine bestimmte Stelle in einem Byte-String.
sub slurp { open my $f, '<:raw', $_[0] or die "$_[0]: $!"; local $/; <$f> }
sub set16 { my ($r, $at, $v) = @_; substr($$r, $at, 2) = pack('v', $v) }

# base baut den gemeinsamen Anfang jedes Oberflaechen-Objekts (28 Byte):
# Klassenzeiger-Platzhalter 0x3000, Klassen-Ordinalzahl, dann Geschwister-
# und Kind-Verweis (Chunknummer + Block, SAME_BLOCK = derselbe Block),
# Moniker-, Beschleuniger- (Tastaturkuerzel), Hinweise-Chunk und die
# Zustandsbits. Die einzelnen Objekte haengen ihre eigenen Felder an.
sub base {
    my ($ord, %o) = @_;
    pack('v14', 0x3000, $ord, 0, 8, 0, 0, @{$o{sibling} // [0, 0]},
      @{$o{child} // [0, 0]}, $o{moniker} // 0, $o{accel} // 0,
      $o{hints} // 0, $o{states} // 0xc000)
}

# moniker baut einen Text-Moniker (die Beschriftung eines Objekts):
# Kopf (1, 0, 0, Mnemonic-Byte) + Text + Nullbyte. Das Mnemonic-Byte ist
# die Position des unterstrichenen Buchstabens, 0xFF = keiner, 0xFE =
# Abbruch-Knopf (Esc loest ihn aus). Die Texte stehen im GEOS-Zeichensatz:
# 0x85 = O-Umlaut gross, 0x8A = a-Umlaut, 0x9A = o-Umlaut, 0x9F = u-Umlaut,
# 0xA7 = scharfes S.
sub moniker { my ($text, $mn) = @_; pack('vvCC', 1, 0, 0, $mn // 0xff) . $text . "\0" }

# Eingabe einlesen und alle Ressourcen unveraendert uebernehmen (Daten,
# Flags und Relokationen). Backbuch hat 11 Ressourcen: 0 leer, 1 DGROUP
# (256 Byte), 2 Code, 3 Interface-Block, 4 Application-Block mit
# Icon-Liste, 5 bis 10 die sechs Icon-Moniker.
my $g = from_bytes(slurp($in), $in);
my @res = map {{ data => $_->{data}, flags => $_->{flags},
    relocations => [map {[$_->{info}, $_->{extra}, $_->{offset}]} @{$_->{relocations}}] }}
    @{$g->{resources}};
die "11 Ressourcen erwartet, gefunden: " . scalar(@res) . "\n" unless @res == 11;

# Schutzpruefung: Die Methodentabelle des Prozesses steht in der DGROUP
# ab Offset 0x52, 6 Byte je Methode; ihre Anzahl steht in Byte 0x46.
# Die Variablen des Programms beginnen bei 0x88, die Tabelle muss also
# davor enden, sonst wuerde sie Variablen ueberschreiben.
my $nm = ord(substr($res[1]{data}, 0x46, 1));
die "Methodentabelle ($nm Methoden) ragt in die Variablen ab 0x88\n"
    if 0x52 + 6 * $nm > 0x88;

# Sicherheitsnetz wie in Net/PDF-Betrachter: Erst wird der Interface-Block
# genau so nachgebaut, wie das SDK ihn aus project.json erzeugt, und mit
# der tatsaechlichen SDK-Ausgabe verglichen. Stimmt er nicht ueberein,
# stimmt unsere Annahme ueber den Aufbau nicht mehr, und wir brechen ab,
# statt still ein kaputtes Fenster zu bauen.
# Wichtig: project.json hat seit 1.1 KEIN window_hint mehr, die Primary
# hat also keinen Hinweise-Chunk. Die View ist 640x460 gross, ihre
# Hoechstgroesse kommt aus max_width/max_height (2048/1536) in die
# Felder 0x36/0x38 - genau diese Werte ueberschreibt der neue Objektbaum
# unten wieder mit 10000, der Check muss sie aber kennen, weil sie in
# der SDK-Ausgabe stehen. build_objects ist dieselbe SDK-Funktion, die
# auch der SDK-Build selbst benutzt (Ensemble12/Build.pm).
my $token = pack('H*', substr($g->{token_hex}, 0, 8));
my ($sdk_interface) = build_objects($g->{long_name}, $token,
    width => 640, height => 460, max_width => 2048, max_height => 1536);
die "Interface-Block weicht von der SDK-Ausgabe ab - Annahme gebrochen\n"
    unless $sdk_interface eq $res[3]{data};

# ---------------------------------------------------------------------
# Neuer Objektbaum fuer Ressource 3. Die Chunk-Nummern sind verbindlich
# vereinbart, der NASM-Teil des Programms spricht die Objekte ueber sie
# an (alle Menue-Knoepfe schicken Nachricht 0x0C10 an den Prozess, der
# sie am ausloesenden Chunk unterscheidet). Chunk 0x44 bleibt frei.
#
# Zu den Chunk-Flags (zweites Element je Chunk): 3 = Objekt, 7 = Objekt
# mit Relokation (sein Zielverweis zeigt in eine andere Ressource, z. B.
# auf den Prozess 0x1000, und muss beim Laden angepasst werden - darum
# sind Menue-Knoepfe und Views 7, die Hilfe-Knoepfe mit Ziel im selben
# Block dagegen 3, genau wie in Net und PDF-Betrachter), 2 = Moniker,
# Hinweise oder reine Daten.
# ---------------------------------------------------------------------
my %chunks;

# Primary (Hauptfenster, Ordinal 88): Geschwister ist das Ende der
# Application-Kinderliste ([0x25, 0x1004] = Primary|1 in Ressource 4),
# Kind ist die View, Titel-Moniker 0x26, keine Hinweise.
# Die 5 Nullbytes und die Felder 0x1C/0x1E uebernimmt das SDK genauso.
my $primary = base(88, sibling => [0x25, 0x1004], child => [0x28, SAME_BLOCK],
                   moniker => 0x26, hints => 0x92) . "\0" x 5;
set16(\$primary, 0x1c, 0x22);
set16(\$primary, 0x1e, 0x80);
$chunks{0x24} = [$primary, 3];
$chunks{0x26} = [text_moniker($g->{long_name}), 2];

# Haupt-View (GenView, Ordinal 75): Geschwister ist die
# Knopfleiste (danach Datei-Menue), Hinweise in 0x2A. Die Felder entsprechen der SDK-View,
# aber mit den Rollbalken-Attributen des PDF-Betrachters (0x2E=0xF830,
# 0x30=0x8080), Hoechstgroesse 10000x10000 (waechst mit dem Fenster),
# Schrittweiten 10 (waagerecht) und 17 (senkrecht, eine Textzeile),
# Raender 20/15 und Ausgabe an den Prozess (0x44=0x1000), der den
# Inhalt zeichnet und die Dokumentgroesse setzt.
# 1.4.2 bildschirmfuellend wie Kochbuch 1.4.3 (Uki-Muster):
# bevorzugte Groesse 0x8000/0x8000 statt fest 640x460 (Expand),
# Feld 0x2A=7 statt 15 und Feld 0x42=0x22 wie dort. Mit fester
# bevorzugter Groesse blieb die Ansicht maximiert in Startgroesse
# stehen (Johannes am Kochbuch), der Rest des Fensters blieb leer.
{
    my $v = base(75, sibling => [0x94, SAME_BLOCK], hints => 0x2a);
    $v .= "\0" x (71 - length($v));
    my %f = (0x20 => 1, 0x24 => 1, 0x2a => 7, 0x2e => 0xf830, 0x30 => 0x8080,
             0x32 => 0x8000, 0x34 => 0x8000, 0x36 => 10000, 0x38 => 10000, 0x42 => 0x22,
             0x3a => 10, 0x3c => 17, 0x3e => 20, 0x40 => 15, 0x44 => 0x1000);
    set16(\$v, $_, $f{$_}) for keys %f;
    substr($v, 0x46, 1) = pack('C', 1);
    $chunks{0x28} = [$v, 7];
}
# Expand-Hinweise der View (0x4015/0x4014 wie PDF-Betrachter): Die View
# fuellt das Fenster auch maximiert aus, statt in Startgroesse stehenzubleiben.
$chunks{0x2a} = [pack('v4', 0x4015, 4, 0x4014, 4), 2];

# Datei-Menue: Gruppe (GenInteraction, Ordinal 80, Attribut 2 = Menue),
# Geschwister ist das Hilfe-Menue, erstes Kind der erste Knopf.
# Bewusst wie das Spiel-Menue von Net: eigener Moniker "Datei" und nur
# der Menue-Hinweis 0x4005, dazu unten ein eigener "Verlassen"-Knopf
# (F3). Der PDF-Weg (leerer Moniker plus Hinweise 0x4047/0x4006/0x4007,
# Oberflaeche baut das Datei-Menue samt Verlassen) wurde in Basebox
# geprueft und verworfen: Ohne PrintControl wurde das Popup riesig
# grau und "Verlassen" fehlte.
$chunks{0x2c} = [base(80, sibling => [0xc2, SAME_BLOCK], child => [0x32, SAME_BLOCK],
                      moniker => 0x2e, hints => 0x30) . pack('C', 2), 3];
$chunks{0x2e} = [moniker('Datei', 0), 2];
$chunks{0x30} = [pack('vv', 0x4005, 4), 2];

# Die Knoepfe (GenTrigger, Ordinal 68, Zustandsbits 0xC004) des
# Datei-Menues. Jeder schickt Nachricht 0x0C10 an den Prozess (Ziel
# [0, 0x1000]); welcher Knopf es war, erkennt der Prozess am Chunk.
# Der Moniker steht jeweils im Chunk dahinter (+2), der naechste Knopf
# ist das Geschwister. Mnemonic = unterstrichener Buchstabe.
my @datei_knoepfe = (
    # Chunk, Beschriftung, Mnemonic, Geschwister
    [0x32, "Rezept \x85ffnen",           7,  0x36],  # O-Umlaut unterstrichen
    [0x36, 'Neues eigenes Rezept',       0,  0x3a],  # N
    [0x3a, "Eigenes Rezept \x8andern",   15, 0x3e],  # a-Umlaut
    [0x3e, "Eigenes Rezept l\x9aschen",  16, 0x46],  # o-Umlaut
);
for my $k (@datei_knoepfe) {
    my ($chunk, $text, $mn, $sib) = @$k;
    $chunks{$chunk} = [base(68, sibling => [$sib, SAME_BLOCK], moniker => $chunk + 2,
                            states => 0xc004) . pack('vvv', 0, 0x1000, 0x0c10), 7];
    $chunks{$chunk + 2} = [moniker($text, $mn), 2];
}
# "Verlassen F3" in eigener Untergruppe (Trennlinie davor), kopiert
# vom Verlassen-Knopf, den MOTIF.GEO ins Datei-Menue setzt, und so in
# Net geprueft: GenTrigger, Beschleuniger 0x0F82 = F3, Nachricht
# 0x001A (MSG_META_QUIT) an das Application-Objekt (Chunk 0x24 in
# Ressource 4). Moniker in Chunk 0x90 (frueher Primary-Hinweise, die
# entfallen sind: Primary ohne Hinweise wie beim PDF-Betrachter).
$chunks{0x42} = [base(80, sibling => [0x2d, SAME_BLOCK], child => [0x44, SAME_BLOCK])
                 . pack('C', 2), 3];
$chunks{0x44} = [base(68, sibling => [0x43, SAME_BLOCK], moniker => 0x90,
                      accel => 0x0f82) . pack('vvv', 0x24, 0x1004, 0x001a), 7];
$chunks{0x90} = [moniker('Verlassen', 0), 2];
my @unter_knoepfe = (
    [0x46, 'Einkaufsliste',         0, 0x4a],  # E
    [0x4a, 'Druckdatei schreiben',  0, 0x78],  # D, danach Info
);
for my $k (@unter_knoepfe) {
    my ($chunk, $text, $mn, $sib) = @$k;
    $chunks{$chunk} = [base(68, sibling => [$sib, SAME_BLOCK], moniker => $chunk + 2,
                            states => 0xc004) . pack('vvv', 0, 0x1000, 0x0c10), 7];
    $chunks{$chunk + 2} = [moniker($text, $mn), 2];
}

# Hilfe-Menue: eigene Menue-Gruppe hinter dem Datei-Menue, Geschwister
# ist die unsichtbare Info-Gruppe. Hinweis 0x4005 = Menue, Attribut 2.
$chunks{0x4e} = [base(80, sibling => [0x7c, SAME_BLOCK], child => [0x54, SAME_BLOCK],
                      moniker => 0x50, hints => 0x52) . pack('C', 2), 3];
$chunks{0x50} = [moniker('Hilfe', 0), 2];
$chunks{0x52} = [pack('vv', 0x4005, 4), 2];

# "Hilfe zum Backbuch": ein Dialog (Attribut 0x42) im Hilfe-Menue, der
# sich von selbst oeffnet, wie in GeoZeit/Net/AMATEUR.GEO. Beschleuniger
# 0x0F80 ist der Versuch, F1 als Hilfe-Taste zu bekommen. Die Hinweise
# (Fenstergroesse 0x4041 usw.) stammen unveraendert aus Net.
$chunks{0x54} = [base(80, sibling => [0x4f, SAME_BLOCK], child => [0x5a, SAME_BLOCK],
                      moniker => 0x56, hints => 0x58, accel => 0x0f80)
                 . pack('C', 0x42), 3];
$chunks{0x56} = [moniker('Hilfe zum Backbuch', 0), 2];
$chunks{0x58} = [pack('v8', 0x4041, 0x10, 0x10c7, 0x1081, 0, 0, 0x8300, 0x8300), 2];

# Der Hilfetext selbst: GenTextDisplay (Ordinal 85) mit Verweisen auf
# Text (0x5E), Zeichenlaeufe (0x60), Absatzlaeufe (0x64) und die
# Attribut-Tabellen dazu (0x62/0x66, in den Lauf-Koepfen genannt).
# Die fuenf Daten-Chunks kommen aus out/help_*.bin (gen_helptext.py).
# Hinweise 0x4200/0x600F geben dem Text seine Rollbalken.
$chunks{0x5a} = [base(85, sibling => [0x68, SAME_BLOCK], hints => 0x5c)
                 . pack('v10', 0x5e, 0x60, 0x64, 0, 0, 0x00c2, 0xffff, 0, 0x01c0, 16)
                 . pack('CC', 0x22, 0xc2), 3];
$chunks{0x5c} = [pack('v4', 0x4200, 8, 0x600f, 0), 2];
$chunks{0x5e} = [slurp("$help_dir/help_txt.bin"),  2];
$chunks{0x60} = [slurp("$help_dir/help_crun.bin"), 2];
$chunks{0x62} = [slurp("$help_dir/help_cel.bin"),  2];
$chunks{0x64} = [slurp("$help_dir/help_prun.bin"), 2];
$chunks{0x66} = [slurp("$help_dir/help_pel.bin"), 2];

# Antwortleiste des Hilfefensters (Attribut 0x82, Hinweis 0x4042 =
# Antwortleiste), Geschwister ist das Ende der Dialog-Kinderliste
# (0x55 = Hilfe-Dialog|1). Darin Seite hoch / Seite runter, die dem
# Textobjekt direkt die Nachrichten 0x226B/0x226C schicken, und
# Schliessen als Abbruch-Knopf (Moniker-Byte 0xFE, Beschleuniger
# 0x0F1B = Esc, Zustandsbits 0xC080 schliessen den Dialog, kein Ziel).
$chunks{0x68} = [base(80, sibling => [0x55, SAME_BLOCK], child => [0x6c, SAME_BLOCK],
                      hints => 0x6a) . pack('C', 0x82), 3];
$chunks{0x6a} = [pack('vv', 0x4042, 4), 2];
$chunks{0x6c} = [base(68, sibling => [0x70, SAME_BLOCK], moniker => 0x6e)
                 . pack('vvv', 0x5a, SAME_BLOCK, 0x226b), 3];
$chunks{0x6e} = [moniker('Seite hoch', 0xff), 2];
$chunks{0x70} = [base(68, sibling => [0x74, SAME_BLOCK], moniker => 0x72)
                 . pack('vvv', 0x5a, SAME_BLOCK, 0x226c), 3];
$chunks{0x72} = [moniker('Seite runter', 0xff), 2];
$chunks{0x74} = [base(68, sibling => [0x69, SAME_BLOCK], moniker => 0x76,
                      accel => 0x0f1b, states => 0xc080)
                 . pack('vvv', 0, 0, 0), 3];
$chunks{0x76} = [moniker("Schlie\xa7en", 0xfe), 2];

# "Info ueber Backbuch" im Datei-Menue vor der Verlassen-Gruppe
# (seit 1.2, PDF/Kochbuch-Muster; in 1.1 im Hilfe-Menue):
# Geschwister ist die Verlassen-Gruppe 0x42, Nachricht 0x0C10
# an den Prozess wie die anderen Menue-Knoepfe.
$chunks{0x78} = [base(68, sibling => [0x42, SAME_BLOCK], moniker => 0x7a,
                      states => 0xc004) . pack('vvv', 0, 0x1000, 0x0c10), 7];
$chunks{0x7a} = [moniker("Info \x9fber Backbuch", 0), 2];

# Info-Dialog wie in der BeispielApp 2.4 (ueber Net): GenSummons
# (Ordinal 84) in einer unsichtbaren Gruppe (Attribut 0x0C) unter der
# Primary; die Gruppe ist letztes Kind der Primary (Geschwister
# 0x25 = Primary|1). Innen eine GenView fester Groesse 420x270, deren
# (270 statt 252: eine Zeile mehr fuer die KI-Zeile, 10 pt/342 px)
# Ausgabe der Prozess zeichnet (Name, Version, Text), darunter die
# Antwortleiste mit OK als Standard-Knopf (Hinweis 0x4003, Moniker-
# Byte 0xFE = Abbruch-Knopf, damit Esc schliesst, Beschleuniger
# 0x0F1B, Zustandsbits 0xC080, Nachricht 0x0C10 an den Prozess).
$chunks{0x7c} = [base(80, sibling => [0x25, SAME_BLOCK], child => [0x7e, SAME_BLOCK])
                 . pack('C', 0x0c), 3];
$chunks{0x7e} = [base(84, sibling => [0x7d, SAME_BLOCK], child => [0x84, SAME_BLOCK],
                      moniker => 0x80, hints => 0x82)
                 . pack('C12', 0x62, (0) x 10, 0x80), 3];
$chunks{0x80} = [moniker("Info \x9fber Backbuch", 0xff), 2];
$chunks{0x82} = [pack('v4', 0x401d, 4, 0x402a, 4), 2];
{
    # SDK-View-Felder mit fester Groesse: Hoechstgroesse = Startgroesse,
    # damit das Info-Fenster nicht waechst.
    my $v = base(75, sibling => [0x86, SAME_BLOCK]);
    $v .= "\0" x (71 - length($v));
    my %f = (0x20 => 1, 0x24 => 1, 0x2a => 15, 0x2e => 0x8000,
             0x32 => 420, 0x34 => 270, 0x36 => 420, 0x38 => 270,
             0x3a => 10, 0x3c => 10, 0x3e => 20, 0x40 => 15, 0x44 => 0x1000);
    set16(\$v, $_, $f{$_}) for keys %f;
    substr($v, 0x46, 1) = pack('C', 1);
    $chunks{0x84} = [$v, 7];
}
$chunks{0x86} = [base(80, sibling => [0x7f, SAME_BLOCK], child => [0x8a, SAME_BLOCK],
                      hints => 0x88) . pack('C', 2), 3];
$chunks{0x88} = [pack('vv', 0x4042, 4), 2];
$chunks{0x8a} = [base(68, sibling => [0x87, SAME_BLOCK], moniker => 0x8c,
                      accel => 0x0f1b, hints => 0x8e, states => 0xc080)
                 . pack('vvv', 0, 0x1000, 0x0c10), 7];
$chunks{0x8c} = [moniker('OK', 0xfe), 2];
$chunks{0x8e} = [pack('vv', 0x4003, 4), 2];


# Echte Knopfleiste unter der View (Kochbuch-1.2-Muster):
# GenInteraction (80, Attribut 2), Hinweis 0x402B = Kinder
# nebeneinander, Geschwister ist das Datei-Menue (Menues zieht
# die Oberflaeche in die Menueleiste). Acht GenTrigger (68,
# 0x9A bis 0xBA) mit fester Beschriftung; jeder schickt 0x0C10
# an den Prozess, DX = Chunk (act_bar in backbuch.nasm). Ein
# Beschriftungswechsel je Modus ist in GeoWorks 1 nicht belegt
# moeglich (MSG_GEN_USE_VIS_MONIKER-Kandidaten in Basebox
# wirkungslos, Kochbuch 1.2), darum feste Knoepfe plus
# modus-spezifische Aktionen im Backbuch-Menue unten.
my @btn_labels = ("Zur\x9fck", "\x85ffnen", 'Zutaten', 'Einkauf',
                  'Neu', "\x80ndern", "L\x9aschen", 'Hilfe');
$chunks{0x94} = [base(80, sibling => [0x2c, SAME_BLOCK],
                      child => [0x9a, SAME_BLOCK], hints => 0x96)
                 . pack('C', 2), 3];
# 1.4.2: zusaetzlich 0x4014 Expand-Breite wie Kochbuch 1.4.3,
# damit die Leiste maximiert die volle Fensterbreite fuellt
# und die Knoepfe am unteren Rand stehen.
$chunks{0x96} = [pack('v4', 0x402b, 4, 0x4014, 4), 2];
for my $i (0..7) {
    my $th = 0x9a + 4*$i;
    my $sib = $i < 7 ? $th + 4 : 0x95;   # 0x95 = Leiste|1
    $chunks{$th} = [base(68, sibling => [$sib, SAME_BLOCK],
                         moniker => $th + 2, states => 0xc004)
                    . pack('vvv', 0, 0x1000, 0x0c10), 7];
    $chunks{$th + 2} = [moniker($btn_labels[$i], 0xff), 2];
}

# Backbuch-Menue zwischen Datei- und Hilfe-Menue (wie das
# Kochbuch-Menue): modus-spezifische Aktionen der frueheren
# gezeichneten Knoepfe. Eintraege 0xC8..0xF8 schicken 0x0C10,
# der Prozess ordnet sie ueber bb_menu_table Modus/Index zu;
# Ja/Nein beantworten eine offene Rueckfrage.
$chunks{0xc2} = [base(80, sibling => [0x4e, SAME_BLOCK], child => [0xc8, SAME_BLOCK],
                      moniker => 0xc4, hints => 0xc6) . pack('C', 2), 3];
$chunks{0xc4} = [moniker('Backbuch', 0), 2];
$chunks{0xc6} = [pack('vv', 0x4005, 4), 2];
my @bb_knoepfe = (
    [0xc8, "\x86bernehmen (Zutatenwahl)", 0],
    [0xcc, 'Alle Zutaten',               0],
    [0xd0, 'Keine Zutaten',              0],
    [0xd4, 'Menge wechseln',             0],
    [0xd8, "Einkauf aufr\x8aumen",      8],
    [0xdc, 'Einkauf leeren',             8],
    [0xe0, 'Rezept speichern',           7],
    [0xe4, 'Kategorie wechseln',         3],
    [0xe8, "N\x8achstes Feld",          0],
    [0xec, 'Feld leeren',                0],
    [0xf0, 'Bearbeiten abbrechen',       11],
    [0xf4, "R\x9fckfrage: Ja",          11],
    [0xf8, "R\x9fckfrage: Nein",        13],
);
for my $i (0..$#bb_knoepfe) {
    my ($chunk, $text, $mn) = @{$bb_knoepfe[$i]};
    my $sib = $i < $#bb_knoepfe ? $chunk + 4 : 0xc3;  # Backbuch|1
    $chunks{$chunk} = [base(68, sibling => [$sib, SAME_BLOCK],
                            moniker => $chunk + 2, states => 0xc004)
                       . pack('vvv', 0, 0x1000, 0x0c10), 7];
    $chunks{$chunk + 2} = [moniker($text, $mn), 2];
}

# Primary-Hinweise wie Tetris/Net/Kochbuch: Expandieren plus
# Fenstergroessen-Hinweis. Ohne Hinweise aenderte die View bei
# jeder Dokumentgroessen-Meldung ihre Geometrie (Suche tippen
# machte das Fenster riesig grau, Basebox).
$chunks{0x92} = [pack('v16', 0x4014, 4, 0x4015, 4, 0x4037, 4, 0x402c, 4,
                      0x4041, 16, 0x0007, 0, 0, 0, 0x8266, 0x8266), 2];

# Blockgroesse aus dem letzten Chunk (letzter Backbuch-Menue-
# Moniker 0xFA): Die Chunk-Tabelle beginnt bei 0x20, jeder
# Chunk belegt einen Eintrag; die Anzahl muss gerade sein
# (object_block verlangt das), darum ggf. aufrunden.
my $last_chunk = 0xfa;
my $chunk_count = ($last_chunk + 2 - 0x20) / 2;
$chunk_count++ if $chunk_count % 2;
$res[3]{data} = object_block(3, \%chunks, $chunk_count);

# Neue Geode schreiben: Alle Kopfdaten (Name, Erweiterung, Langname,
# Token, Attribute, Dateityp, Release, Protokolle, UData-Groesse) und
# die Importe kommen aus der Eingabe, nur Ressource 3 ist ersetzt.
# Prozess-Klasse [1, 0x40], Application-Objekt [4, 0x24], keine Exporte.
my $new = build_geode(
    name => $g->{name}, extension => $g->{extension},
    long_name => $g->{long_name}, token => $token,
    attributes => $g->{attributes}, file_type => $g->{file_type},
    release => $g->{release}, protocol => $g->{protocol},
    kernel_protocol => $g->{kernel_protocol}, udata_size => $g->{udata_size},
    resources => \@res,
    imports => [map {{ name => $_->{name}, attributes => $_->{attributes},
                       protocol => $_->{protocol} }} @{$g->{imports}}],
    process_class => [1, 0x40], application_object => [4, 0x24], exports => [],
);
open my $f, '>:raw', $out or die "$out: $!";
print $f $new->{raw};
close $f;
printf "%s: %d Byte, %d Ressourcen, Menues, echte Knopfleiste und Info-Dialog eingebaut\n",
    $out, length($new->{raw}), scalar @res;
