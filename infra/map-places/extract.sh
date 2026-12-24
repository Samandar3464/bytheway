#!/bin/sh
# Xaritadan bino raqami yoki nomi bor joylarni ajratadi: har qatorda bitta GeoJSON.
# Foydalanish: extract.sh map.osm.pbf places.geojsonl
set -eu

map=$1
places=$2

if [ "$places" -nt "$map" ]; then
    echo "Joylar ro'yxati yangi, qayta ajratilmaydi"
    exit 0
fi

osmium tags-filter "$map" nwr/addr:housenumber nwr/name -o "$places.osm.pbf" --overwrite
osmium export "$places.osm.pbf" -o "$places.part" --overwrite \
    --output-format=geojsonseq --format-option=print_record_separator=false \
    --geometry-types=point,polygon --add-unique-id=type_id
rm "$places.osm.pbf"
# Backend yarim yozilgan faylni o'qib qolmasin
mv "$places.part" "$places"
echo "Joylar: $(wc -l < "$places")"
