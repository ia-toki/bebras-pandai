"""Package the catalog PDFs and Mozilla's browser-independent viewer for offline reading."""

import hashlib
import json
import shutil
import sys
import urllib.request
import zipfile
from pathlib import Path


APP = Path(__file__).resolve().parents[1]
PDFJS = "6.5.438"
SHA256 = "55138aa33b5f1f6f68809895338b947f395f344eb6381d424b2420d6daa6a844"


def install_viewer(target):
    archive = APP / "build" / f"pdfjs-{PDFJS}-legacy-dist.zip"
    if not archive.exists() or hashlib.sha256(archive.read_bytes()).hexdigest() != SHA256:
        archive.parent.mkdir(parents=True, exist_ok=True)
        url = f"https://github.com/mozilla/pdf.js/releases/download/v{PDFJS}/{archive.name}"
        with urllib.request.urlopen(url, timeout=60) as response:
            content = response.read()
        if hashlib.sha256(content).hexdigest() != SHA256:
            raise ValueError("Unexpected PDF.js archive checksum")
        archive.write_bytes(content)
    with zipfile.ZipFile(archive) as release:
        for entry in release.namelist():
            # Keep the license, fonts, translations and viewer, excluding the sample book.
            if not entry.endswith((".map", ".pdf")):
                release.extract(entry, target)


def copy_books(target):
    catalog = APP / "assets" / "pdfs"
    target.mkdir(parents=True, exist_ok=True)
    index = (catalog / "index.json").read_bytes()
    for book in json.loads(index)["books"]:
        source = catalog / book["pdf"]
        if hashlib.sha256(source.read_bytes()).hexdigest() != book["sha256"]:
            raise ValueError(f"Unexpected PDF checksum for {source.name}")
        shutil.copyfile(source, target / f"{book['group']}_{book['year']}-buku-bebras.pdf")
    return hashlib.sha256(index + SHA256.encode()).hexdigest()[:16]


if __name__ == "__main__":
    output = Path(sys.argv[1])
    revision = copy_books(output / "data" / "pdfs")
    install_viewer(output / "pdfjs")
    # Trigger a worker update when the catalog or reader changes.
    worker = output / "service-worker.js"
    template = (APP / "web" / "service-worker.js").read_text()
    worker.write_text(template.replace("__PDF_REVISION__", revision))
