#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
node --check practice.js
python3 - <<'PY'
from pathlib import Path
from html.parser import HTMLParser
import json

class Check(HTMLParser):
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if 'id' in attrs:
            assert attrs['id'] not in ids, attrs['id']
            ids.add(attrs['id'])
        if 'aria-controls' in attrs:
            controls.append(attrs['aria-controls'])
        if 'data-lesson' in attrs:
            screens.append(attrs['data-lesson'])
        if 'download' in attrs:
            assert attrs['href'] == 'assets/a-dorian.json'
            downloads.append(attrs['href'])
        for key in ('href', 'src'):
            target = attrs.get(key,'')
            if target.startswith('#'):
                links.add(target[1:])
            elif target.startswith('mailto:'):
                assert target == 'mailto:support@fretzen.app'
                contacts.add(page)
            elif target and not target.startswith('https://'):
                path = page.parent / target
                if path.is_dir():
                    path /= 'index.html'
                assert path.is_file(), path

assert Path('CNAME').read_text().strip() == 'fretzen.app'
controls, screens, downloads, contacts = [], [], [], set()
for page in (Path('index.html'), Path('privacy/index.html'), Path('changelog/index.html')):
    ids, links = set(), set()
    Check().feed(page.read_text())
    assert links <= ids, links - ids
    if page == Path('index.html'):
        assert len(set(controls)) == 5 and set(controls) <= ids
        assert controls == screens, (controls, screens)
assert contacts == {Path('index.html'), Path('privacy/index.html')}
assert len(downloads) == 1
sample = json.loads(Path(downloads[0]).read_text())
assert sample['schemaVersion'] == 1 and len(sample['data']['positionFamilies']) == 5
settings = sample['settings']
assert (settings['overviewTonicPitchClass'], settings['overviewMode'], settings['overviewPosition'],
        settings['overviewOverlay']) == (9, 'dorian', 'all', 'characteristic')
for asset in ('neck.webp','serif.ttf','sans.ttf'):
    assert (Path('assets') / asset).stat().st_size > 1000
print('Static site checks passed')
PY
