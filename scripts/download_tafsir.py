import requests
from bs4 import BeautifulSoup
import os
from urllib.parse import urljoin

BASE_URL = "https://qul.tarteel.ai"
PAGE_URL = "https://qul.tarteel.ai/resources/tafsir"

os.makedirs("tafsir_sqlite", exist_ok=True)

res = requests.get(PAGE_URL)
soup = BeautifulSoup(res.text, "html.parser")

rows = soup.select("tr")

for row in rows:
    text = row.get_text().lower()

    if "arabic" in text:
        link = row.find("a", string=lambda x: x and "sqlite" in x.lower())

        if link:
            url = urljoin(BASE_URL, link["href"])
            name = url.split("/")[-1]

            print("Downloading:", name)

            r = requests.get(url)

            with open(f"tafsir_sqlite/{name}", "wb") as f:
                f.write(r.content)

print("Done.")