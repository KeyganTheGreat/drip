# Security

## What Drip guarantees

- **The app list is authentic.** It is signed with an Ed25519 key held only by the build server; Drip checks the signature on every download and every time it reads its cached copy.
- **No replay.** Each list has a serial number. Drip refuses a list older than one it has already accepted.
- **Downloads are exactly what was built.** Size and SHA-256 of every archive, README and Drip update are in the signed list and checked before use.
- **Safe unpacking.** Only plain files with relative paths inside the app's folder; no links, no `..`, no absolute paths, a size limit.
- **No half-installs.** Changes are staged and moved into place in one step; the record of what is installed is written last.
- **Launchers Drip did not create are never overwritten.**
- **Only `https://` and local `file://` sources** are accepted.

## What it does not guarantee

- **Apps are not sandboxed.** A Blood program runs with your user's permissions. Drip shows the source, exact commit, licence and who listed it, so you can decide; it cannot tell you a program is harmless.
- **The catalogue is reviewed by people**, who can miss things.
- **The installers are not code-signed** (Windows) or notarized (macOS) yet. Check downloads against `SHA256SUMS.txt` on the release page.

## Reporting a problem

Please report security issues privately through GitHub's **Report a vulnerability** button on this repository (Security tab), not in a public issue. Include what you found, how to reproduce it, and the Drip version (`drip version`). You will get a reply within a week.

To report a harmful app in the catalogue, the same channel works; it will be removed from the next app list, and automatic updates will not install it again.
