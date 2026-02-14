import os
import requests
from bs4 import BeautifulSoup
from urllib.parse import urljoin

URL = "https://praytimes.org/docs/adhan"
OUTPUT_DIR = "android/app/src/main/res/raw"

os.makedirs(OUTPUT_DIR, exist_ok=True)

print("Loading page...")
res = requests.get(URL)
res.raise_for_status()

soup = BeautifulSoup(res.text, "html.parser")

print("Finding Sunni section...")

# Locate Sunni header
sunni_header = soup.find("h3", string="Sunni")
ul = sunni_header.find_next("ul")

links = ul.find_all("a")

count = 0

for link in links:
    name = link.text.strip()
    audio_url = urljoin(URL, link["href"])

    filename = name.lower().replace(" ", "_").replace("-", "_")
    filename = "adhan_" + filename + ".mp3"

    path = os.path.join(OUTPUT_DIR, filename)

    print("Downloading:", filename)

    audio = requests.get(audio_url)
    audio.raise_for_status()

    with open(path, "wb") as f:
        f.write(audio.content)

    count += 1

print(f"\nDone. Downloaded {count} files.")
