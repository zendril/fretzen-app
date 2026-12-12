#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
node --check practice.js
python3 - <<'PY'
from pathlib import Path
from html.parser import HTMLParser

class Check(HTMLParser):
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if 'id' in attrs:
            ids.add(attrs['id'])
        for key in ('href', 'src'):
            target = attrs.get(key,'')
            if target.startswith('#'):
                links.add(target[1:])
            elif target and not target.startswith('https://'):
                path = page.parent / target
                if path.is_dir():
                    path /= 'index.html'
                assert path.is_file(), path

assert Path('CNAME').read_text().strip() == 'fretzen.app'
for page in (Path('index.html'), Path('privacy/index.html'), Path('changelog/index.html')):
    ids, links = set(), set()
    Check().feed(page.read_text())
    assert links <= ids, links - ids
for asset in ('neck.webp','serif.ttf','sans.ttf'):
    assert (Path('assets') / asset).stat().st_size > 1000
print('Static site checks passed')
PY
