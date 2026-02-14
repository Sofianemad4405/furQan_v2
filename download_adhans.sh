#!/bin/bash

RAW_DIR="android/app/src/main/res/raw"
mkdir -p "$RAW_DIR"

BASE_URL="https://praytimes.org/audio"

declare -a names=(
"Abdul Basit"
"Abdul Ghaffar"
"Abdul Hakam"
"Adhan Al-Aqsa"
"Adhan Egypt"
"Adhan Halab"
"Adhan Madinah"
"Adhan Mecca"
"Al-Hussaini"
"Bakir Bash"
"Hafez"
"Hafiz Murad"
"Minshawi"
"Naghshbandi"
"Saber"
"Sharif Doman"
"Yusuf Islam"
)

for name in "${names[@]}"; do
  file=$(echo "$name" | tr '[:upper:]' '[:lower:]' | tr ' ' '_' )
  url_name=$(echo "$name" | sed 's/ /%20/g')

  echo "Downloading $name..."
  curl -L "$BASE_URL/$url_name.mp3" -o "$RAW_DIR/adhan_$file.mp3"
done

echo "All adhans downloaded."
