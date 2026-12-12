# Fretzen website

Static GitHub Pages site for https://fretzen.app/ with an independent Web Audio scale demo. No build, package installation, credentials or Android checkout required.

## Codex Cloud

In Settings → Codex Cloud → Environments, create **fretzen-app** with `zendril/fretzen-app` on `main`. Choose Linux with Bash, Python 3 and Node.js. Run `./cloud/setup.sh` from the checkout root and publish the environment. Verify in a fresh task by running the script again and comparing `git rev-parse HEAD` with GitHub.

Preview with `python3 -m http.server 3000`. Check the Android dialog, note buttons, scale controls and privacy link at phone and desktop widths. Use feature branches and pull requests for future updates.

## Launch

1. Under [Settings → Pages](https://github.com/zendril/fretzen-app/settings/pages), select **Deploy from a branch**, **main**, **/ (root)** and save. Private repository Pages requires an eligible plan. The published files and history if made public should contain no private app code or secrets.
2. Set the Pages custom domain to `fretzen.app` before routing traffic. Confirm GitHub has associated it with this repository.
3. In Squarespace DNS, replace the default website records for @ and www with the following. Preserve email, domain verification and unrelated records.

| Type | Host | Value |
| --- | --- | --- |
| A | @ | 185.199.108.153 |
| A | @ | 185.199.109.153 |
| A | @ | 185.199.110.153 |
| A | @ | 185.199.111.153 |
| CNAME | www | zendril.github.io |

4. Once the DNS check and certificate complete, select **Enforce HTTPS**. Check both https://fretzen.app/ and https://www.fretzen.app/ plus https://fretzen.app/privacy/ in a fresh browser. The .app domain requires working TLS.
5. Future pushes to main publish automatically. Review the privacy text, add a monitored support address and confirm the public Play URL before announcing availability.

DM Sans and DM Serif Display are served locally under the included SIL Open Font Licenses. The illustration and pick mark are website artwork.

## Android release notes

Fretzen's Android release workflow proposes the static files in `changelog/` through a website PR. Review the version, channel, date and Play notes, then run `./cloud/setup.sh` before merging. Correct release information in the app repository and regenerate all three files together.
