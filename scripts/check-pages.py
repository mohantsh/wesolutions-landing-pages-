#!/usr/bin/env python3
"""Checks every landing page before it can be merged (run by .github/workflows/check.yml).

For each <site>/site/ folder:
- index.html and 404.html exist and start with <!doctype html>
- every local file a page uses (src="", href="", og:image on its own domain) is in the folder
Run it from the repository root: python3 scripts/check-pages.py
"""
import pathlib, re, sys
from urllib.parse import urlparse

SITES = {"wesolutions": "wesolutions.tech", "wesales": "wesales.wesolutions.tech"}
errors = []

for site, domain in SITES.items():
    root = pathlib.Path(site) / "site"
    for page in ("index.html", "404.html"):
        f = root / page
        if not f.is_file():
            errors.append(f"{f} is missing")
        elif not f.read_text(encoding="utf-8")[:15].lower().startswith("<!doctype html>"):
            errors.append(f"{f} must start with <!doctype html>")
    for f in sorted(root.glob("**/*.html")):
        html = f.read_text(encoding="utf-8")
        html = re.sub(r"<!--.*?-->|/\*.*?\*/", "", html, flags=re.S)  # notes in comments are not links
        refs = re.findall(r'(?:src|href)="([^"]*)"', html)
        refs += re.findall(r'<meta property="og:image" content="([^"]*)"', html)
        for ref in refs:
            u = urlparse(ref)
            if u.scheme in ("mailto", "tel", "data", "javascript"):
                continue
            if u.scheme in ("http", "https") or ref.startswith("//"):
                if u.netloc != domain:
                    continue  # another site: not checked here
            path = u.path
            if not path or path.startswith("#"):
                continue
            target = root / path.lstrip("/") if path.startswith("/") or u.netloc else f.parent / path
            if path.endswith("/"):
                target = target / "index.html"
            if not target.exists():
                errors.append(f"{f}: {ref} points to a file that is not in {root}/")

for e in errors:
    print(f"::error::{e}")
if errors:
    sys.exit(1)
print("all pages ok")
