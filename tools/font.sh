#!/bin/sh
# Makes hack.blood: the part of the Hack font the keys use. Needs fonttools (pip install fonttools). Usage: tools/font.sh hack_regular.ttf
set -e
cd "$(dirname "$0")"
t=$(mktemp)
pyftsubset "$1" --text-file=letters.txt --no-hinting --layout-features='' --name-IDs='' --notdef-outline --drop-tables+=TTFA --output-file="$t"
{
    printf 'namespace touch\n\n/// The part of the Hack font that the keys use, as base64. Made by tools/font.sh. Its licence is in licences/Hack.md.\npriv const HACK: str = "'
    base64 -w0 "$t"
    printf '"\n'
} > ../hack.blood
rm "$t"
