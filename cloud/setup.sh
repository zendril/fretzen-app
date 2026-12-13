#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import urlsplit

class Check(HTMLParser):
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        assert tag not in {'script', 'iframe', 'embed', 'object', 'audio', 'form', 'button', 'select', 'input'}, tag
        assert 'download' not in attrs and not any(k.startswith('on') for k in attrs), tag
        if 'id' in attrs:
            assert attrs['id'] not in ids, attrs['id']
            ids.add(attrs['id'])
        for key in ('href', 'src'):
            target = attrs.get(key, '')
            if not target:
                continue
            if target.startswith('#'):
                links.add(target[1:])
            elif target.startswith('mailto:'):
                assert target == 'mailto:support@fretzen.app'
                contacts.add(page)
            else:
                url = urlsplit(target)
                if url.scheme or url.netloc:
                    assert tag == 'link' and attrs.get('rel') == 'canonical' and target == 'https://fretzen.app/', target
                    continue
                path = page.parent / url.path
                if path.is_dir():
                    path /= 'index.html'
                assert path.is_file(), path
                if target.startswith('assets/android/'):
                    assert attrs.get('alt') if tag == 'img' else tag == 'a'
                    screens[tag].append(target)

assert Path('CNAME').read_text().strip() == 'fretzen.app'
for removed in ('practice.js', 'assets/a-dorian.json'):
    assert not Path(removed).exists(), removed
contacts = set()
screens = {'a': [], 'img': []}
for page in Path('.').rglob('*.html'):
    ids, links = set(), set()
    Check().feed(page.read_text())
    assert links <= ids, links - ids
assert contacts == {Path('index.html'), Path('privacy/index.html')}
assert screens['a'] == screens['img'] == [
    f'assets/android/{name}.png' for name in ('neck', 'boxes', 'circle', 'chords', 'theory')
]
for asset in ('neck.webp','serif.ttf','sans.ttf'):
    assert (Path('assets') / asset).stat().st_size > 1000
print('Static pages, Android screenshots and support links passed')
PY
