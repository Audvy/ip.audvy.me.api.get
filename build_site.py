#!/usr/bin/env python3
"""Builds the deployable site into dist/ for the ip.audvy.me.api.get S3 bucket.

The page is served at https://ip.audvy.me/api, so relative links such as "styles.css"
would resolve to https://ip.audvy.me/styles.css. This script rewrites them to absolute
bucket URLs and adds a content hash (?v=...) so browsers fetch new versions right after
a deploy, while api.html itself is still easy to preview locally with relative paths.

Usage:
  python3 build_site.py                       # uses the default bucket URL
  ASSET_BASE_URL=https://cdn.example.com/ python3 build_site.py
"""
import hashlib
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).parent
DIST = ROOT / "dist"
BASE_URL = os.environ.get("ASSET_BASE_URL", "https://s3.us-east-1.amazonaws.com/ip.audvy.me.api.get/")
if not BASE_URL.endswith("/"):
    BASE_URL += "/"

# Files published to the bucket. Everything api.html links to by relative path must be here.
PAGE = "api.html"
ASSETS = ["styles.css", "docs.js", "examples.js", "icon.ico", "logo.png"]

# (text in api.html, asset it refers to); each must appear exactly once.
REFERENCES = [
    ('href="styles.css"', "styles.css"),
    ('src="examples.js"', "examples.js"),
    ('src="docs.js"', "docs.js"),
    ('href="icon.ico"', "icon.ico"),
]


def content_hash(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()[:10]


def build_meta() -> str:
    sha = os.environ.get("GITHUB_SHA")
    if not sha:
        try:
            sha = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()
        except (OSError, subprocess.CalledProcessError):
            sha = "local"
    return f'<meta name="build" content="{sha[:12]}" />'


def main() -> int:
    # Regenerate examples.js so the published examples always match examples/.
    subprocess.run([sys.executable, str(ROOT / "build_examples.py")], check=True)

    if DIST.exists():
        shutil.rmtree(DIST)
    DIST.mkdir()

    html = (ROOT / PAGE).read_text(encoding="utf-8")
    for needle, asset in REFERENCES:
        count = html.count(needle)
        if count != 1:
            print(f"error: expected {needle!r} exactly once in {PAGE}, found {count}", file=sys.stderr)
            return 1
        attr = needle.split("=")[0]
        html = html.replace(needle, f'{attr}="{BASE_URL}{asset}?v={content_hash(ROOT / asset)}"')

    html = html.replace("<head>", "<head>\n    " + build_meta(), 1)
    (DIST / PAGE).write_text(html, encoding="utf-8")

    for asset in ASSETS:
        shutil.copy2(ROOT / asset, DIST / asset)

    for f in sorted(DIST.iterdir()):
        print(f"  dist/{f.name:<12} {f.stat().st_size:>8,} bytes")
    print(f"Built dist/ for {BASE_URL}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
