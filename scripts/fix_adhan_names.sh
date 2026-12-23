#!/bin/bash

RAW_DIR="android/app/src/main/res/raw"

cd "$RAW_DIR" || exit

for f in *.mp3; do
  name=$(basename "$f" .mp3)

  fixed=$(echo "$name" \
    | tr '[:upper:]' '[:lower:]' \
    | sed 's/ /_/g' \
    | sed 's/-/_/g')

  if [[ $fixed != adhan_* ]]; then
    fixed="adhan_$fixed"
  fi

  if [[ "$f" != "$fixed.mp3" ]]; then
    echo "Renaming $f → $fixed.mp3"
    mv "$f" "$fixed.mp3"
  fi
done

echo "All filenames fixed."
