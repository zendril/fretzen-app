"""Check the public site. Pull requests run before their changes deploy."""
import sys
from urllib.error import HTTPError
from urllib.request import urlopen
from urllib.parse import urlsplit


def check(url, *markers):
    with urlopen(url, timeout=20) as response:
        dest = urlsplit(response.url)
        assert response.status == 200 and dest.scheme == 'https', url
        assert dest.hostname in {'fretzen.app', 'www.fretzen.app'}, dest.hostname
        body = response.read().decode('utf-8')
        for marker in markers:
            assert marker.lower() in body.lower(), f'{url} missing {marker}'
    print(f'Verified {url}')
    return body


site = 'https://fretzen.app/'
guidance = ('Fretzen', 'invitation', 'Google account', 'Google Play', 'update', 'mailto:support@fretzen.app')
pages = [
    check(site, *guidance),
    check('https://www.fretzen.app/', *guidance),
    check(site + 'privacy/', 'Privacy policy', 'mailto:support@fretzen.app'),
    check(site + 'changelog/', 'Internal testing', 'invitation'),
]

# The prior deployment can still contain the demo while the PR is open.
if '--before-deploy' not in sys.argv:
    for page in pages:
        for forbidden in ('<script', '<iframe', 'github.io', 'github.com/', 'practice.js', 'a-dorian.json'):
            assert forbidden not in page.lower(), forbidden
    for name in ('neck', 'boxes', 'circle', 'chords', 'theory'):
        path = f'assets/android/{name}.png'
        assert path in pages[0], path
        with urlopen(site + path, timeout=20) as image:
            assert image.read(8) == b'\x89PNG\r\n\x1a\n', path
    for path in ('practice.js', 'assets/a-dorian.json'):
        try:
            with urlopen(site + path, timeout=20):
                raise AssertionError(f'{path} is still public')
        except HTTPError as error:
            if error.code not in (404, 410):
                raise
    print('Verified the screenshot gallery and removal of the public demo files')
