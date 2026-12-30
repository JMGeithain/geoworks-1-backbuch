#!/bin/sh
# Backbuch 1.4.2 (GeoWorks 1) bauen: SDK-Build plus Nachbearbeitung mit
# echtem Datei-/Hilfe-Menue, Hilfefenster, Info-Dialog und echter Knopfleiste.
# Aufruf: sh build.sh
#   -> fertig/backbuch.geo (gehoert auf dem Zielsystem nach WORLD)
# Das SDK wird neben dem Projektordner gesucht (../pcgeos-1-sdk-v2);
# mit SDK=/pfad/zu/pcgeos-1-sdk-v2 laesst sich ein anderer Ort angeben.
set -eu
cd "$(dirname "$0")"
HERE=$(pwd)
SDK=${SDK:-"$HERE/../pcgeos-1-sdk-v2"}
if [ ! -f "$SDK/sdk.pl" ]; then
    echo "SDK nicht gefunden: $SDK" >&2
    echo "SDK auf das pcgeos-1-sdk-v2-Verzeichnis setzen." >&2
    exit 2
fi
mkdir -p "$HERE/out" "$HERE/fertig"

# Hinweis: tools/gen_strings.py und tools/gen_rezepte.py laufen hier
# bewusst NICHT automatisch. Sie erzeugen strings.inc und rezepte.inc
# aus ihren Quellen und werden von Hand gestartet, wenn sich Texte oder
# Rezepte aendern; der Build nimmt die vorhandenen .inc-Dateien.

# Hilfetext und Formatlaeufe fuer das echte Hilfefenster erzeugen
# (Chunks 0x62/0x66 sind die Attribut-Tabellen im Interface-Block).
python3 "$HERE/tools/gen_helptext.py" 62 66 "$HERE/out"

# SDK-Build: erst die Projektpruefung, dann der eigentliche Bau.
# Ergebnis ist $SDK/build/backbuch/backbuch.geo mit minimalem Fenster.
(cd "$SDK" && perl sdk.pl check --project "$HERE" && perl sdk.pl build --project "$HERE")

# Nachbearbeitung: Ressource 3 (Interface-Block) durch den erweiterten
# Objektbaum ersetzen, alles andere bleibt aus dem SDK-Build.
SDK="$SDK" perl "$HERE/tools/postbuild.pl" \
    "$SDK/build/backbuch/backbuch.geo" "$HERE/fertig/backbuch.geo" "$HERE/out"

echo "Gebaut: $HERE/fertig/backbuch.geo ($(wc -c < "$HERE/fertig/backbuch.geo") Byte)"
