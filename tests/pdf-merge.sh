#!/usr/bin/env bash
set -euo pipefail

script=$(realpath "$(dirname "$0")/../scripts/pdf-merge")
picker=$(realpath "$(dirname "$0")/../scripts/pomodoro")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"

"$script" --help | grep -q 'Usage:'
if "$script" >/dev/null 2>&1; then echo 'expected missing-input failure' >&2; exit 1; fi

magick -size 40x40 xc:red 'red image.png'
magick -size 40x40 xc:green green.jpg
magick green.jpg source.pdf
magick -size 40x40 xc:blue ./-scan.png
# A PDF should be recognized by its contents, not its extension.
cp source.pdf source.dat
"$script" -o result.pdf -- 'red image.png' source.dat -scan.png
[[ $(pdfinfo result.pdf | awk '/^Pages:/ {print $2}') == 3 ]]
for i in 1 2 3; do
  pdftoppm -f "$i" -l "$i" -scale-to 1 -singlefile -png result.pdf "page-$i" 2>/dev/null
done
[[ $(magick page-1.png -format '%[fx:r>0.8 && g<0.2 && b<0.2]' info:) == 1 ]]
[[ $(magick page-2.png -format '%[fx:r<0.2 && g>0.4 && b<0.2]' info:) == 1 ]]
[[ $(magick page-3.png -format '%[fx:r<0.2 && g<0.2 && b>0.8]' info:) == 1 ]]

magick -size 40x40 xc:red xc:blue multi.gif
"$script" multi.gif source.pdf
[[ $(pdfinfo merged.pdf | awk '/^Pages:/ {print $2}') == 3 ]]
qpdf --check merged.pdf >/dev/null

# Failure must not overwrite an existing output, even through a hard link.
cp result.pdf before.pdf
ln result.pdf same.pdf
if "$script" -o result.pdf same.pdf >/dev/null 2>&1; then echo 'expected same-file failure' >&2; exit 1; fi
if "$script" -o result.pdf missing.png >/dev/null 2>&1; then echo 'expected missing-file failure' >&2; exit 1; fi
printf 'not an image\n' > invalid.txt
if "$script" -o result.pdf invalid.txt >/dev/null 2>&1; then echo 'expected invalid-image failure' >&2; exit 1; fi
cmp result.pdf before.pdf

# The PATH-exposed picker must call the actual timer, not itself.
mkdir picker-bin timer-bin
ln -s "$picker" picker-bin/pomodoro
printf '#!/bin/sh\nprintf "Pomodoro (25/5)\\n"\n' > timer-bin/rofi
printf '#!/bin/sh\nprintf "%%s\\n" "$@" > "$TIMER_LOG"\n' > timer-bin/pomodoro
chmod +x timer-bin/rofi timer-bin/pomodoro
TIMER_LOG="$tmp/timer.log" PATH="$tmp/picker-bin:$tmp/timer-bin:$PATH" timeout 5 pomodoro
[[ $(<timer.log) == $'25\n5' ]]

echo 'pdf-merge tests passed'
