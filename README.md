# Fretzen website

Static GitHub Pages site for https://fretzen.app/ with an independent Web Audio scale demo. No build, package installation, credentials or Android checkout required.

## Codex Cloud

In Settings → Codex Cloud → Environments, create **fretzen-app** with `zendril/fretzen-app` on `main`. Choose Linux with Bash, Python 3 and Node.js. Run `./cloud/setup.sh` from the checkout root and publish the environment. Verify in a fresh task by running the script again and comparing `git rev-parse HEAD` with GitHub.

Preview with `python3 -m http.server 3000`. Check the Android dialog, note buttons, scale controls and privacy link at phone and desktop widths. Use feature branches and pull requests for future updates.

## Android practice guide

- Use the **Android app** button to reach the invitation instructions. Keep invitation links and tester identities out of the repository. Only link to Google Play once the listing is available to the public.
- The website and privacy page link to `support@fretzen.app`. Check forwarding with a message from an independent account when changing email settings.
- The five screenshots are from Fretzen 0.1.12 (1012) on the Android 15 Pixel 5 emulator at 1080 × 2340 and 130% font size. Verify each visible lesson against its selected bottom tab before publishing new captures. Use only a disposable test installation.
- [a-dorian.json](assets/a-dorian.json) came from the [guitar editor](https://zendril.github.io/guitar-diagrams/) at [134e1fe](https://github.com/zendril/guitar-diagrams/commit/134e1fe709691a76f381692f207467963eab110b). To reproduce it, choose A, Dorian, all five CAGED regions and characteristic tones. Open **Project data → Download JSON** and save the file as `a-dorian.json`. Keep the app's Android test fixture in sync. Importing replaces the current Neck project, so back up any work first.
- Check that the Boxes link opens G major pentatonic with note labels and that the Circle link opens G major. These browser lessons store their selections separately from Android.

Run `./cloud/setup.sh` for offline checks. Run `python3 cloud/check-live.py` with network access to check the published tester instructions, privacy page, release notes and linked guitar lessons. **Website checks** runs both on pull requests. After deployment, run it again from Actions on main and check the sample download.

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
5. Future pushes to main publish automatically. Review the privacy text, support address and public Play URL before announcing availability.

DM Sans and DM Serif Display are served locally under the included SIL Open Font Licenses. The illustration and pick mark are website artwork.

## Android release notes

Fretzen's Android release workflow proposes the static files in `changelog/` through a website PR. Review the version, channel, date and Play notes, then run `./cloud/setup.sh` before merging. Correct release information in the app repository and regenerate all three files together.
