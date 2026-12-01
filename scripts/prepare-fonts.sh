#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p target/font-src target/fonts
base=https://raw.githubusercontent.com/google/fonts/3be84ecb1cb6f259e6766badc72d86fcb28f5232/ofl
fetch() {
  local out="$1" path="$2"
  if [[ ! -s "$out" ]]; then
    curl --fail --silent --show-error --location --retry 2 --max-time 120 "$base/$path" -o "$out.part"
    mv "$out.part" "$out"
  fi
}
fetch target/font-src/latin.ttf 'notosans/NotoSans%5Bwdth,wght%5D.ttf'
fetch target/font-src/sc.ttf 'notosanssc/NotoSansSC%5Bwght%5D.ttf'
fetch target/font-src/ar.ttf 'notosansarabic/NotoSansArabic%5Bwdth,wght%5D.ttf'
fetch target/font-src/kr.ttf 'notosanskr/NotoSansKR%5Bwght%5D.ttf'
for item in 'latin notosans' 'sc notosanssc' 'ar notosansarabic' 'kr notosanskr'; do
  read -r key folder <<< "$item"
  fetch "target/fonts/$key-OFL.txt" "$folder/OFL.txt"
done
for key in latin sc ar kr; do
  uv tool run --from fonttools==4.61.1 fonttools varLib.instancer "target/font-src/$key.ttf" \
    wght=400 --update-name-table -o "target/fonts/$key.ttf"
done
