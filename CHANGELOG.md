# Changelog

## 0.1.0 (unreleased)

First release.

- Store window: search, filters, app pages with the README, install, update, undo, remove; four colour schemes (Plasma, Vein, Clinic, Graphite).
- `drip` command with the same features.
- Signed app list (Ed25519) with replay protection; every download checked by size and SHA-256.
- Automatic updates in the background (Task Scheduler, systemd, launchd), on by default, with Undo; licence or listing changes are held for approval.
- Drip updates itself (Windows and Linux).
- `drip-cat`: checks catalogue entries against GitHub, builds apps from exact commits, signs the app list.
- Windows installer, Linux package, macOS app.
