"""Smoke test published tester guidance, downloads and lesson destinations."""
import json
from pathlib import Path
from urllib.request import urlopen
from urllib.parse import urlsplit


def check(url, *markers):
    with urlopen(url, timeout=20) as response:
        assert response.status == 200 and urlsplit(response.url).scheme == 'https', url
        body = response.read().decode('utf-8')
        for marker in markers:
            assert marker.lower() in body.lower(), f'{url} missing {marker}'
    print(f'Verified {url}')
    return body


# A PR checks the current public instructions before its changes are deployed.
site = 'https://fretzen.app/'
guidance = ('Fretzen', 'invitation', 'Google account', 'Google Play', 'update')
home = check(site, *guidance)
check('https://www.fretzen.app/', *guidance)
privacy = check(site + 'privacy/', 'Privacy policy')
check(site + 'changelog/', 'Internal testing', 'invitation')
sample = 'assets/a-dorian.json'
if sample in home:
    for page in (home, privacy):
        assert 'mailto:support@fretzen.app' in page
    published = json.loads(check(site + sample))
    assert published == json.loads(Path(sample).read_text())
editor = 'https://zendril.github.io/guitar-diagrams/'
check(editor, 'id="download-project"', 'id="import-project"')
check(editor + 'six-boxes.html?tonic=7&box=e-straddling&palette=pentatonic&labels=notes',
      'id="six-frame"', 'id="six-tonic"')
check(editor + 'circle-of-fifths.html?key=G', 'id="fifths-key"')
check(editor + 'chord-playground.html', 'id="pg-bars"')
check(editor + 'index.html#cheat-sheet', 'id="cheat-sheet"')
