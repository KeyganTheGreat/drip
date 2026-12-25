# How Drip works

```text
 catalogue repo            build server (GitHub Actions)               your computer
 apps/btree.toml  ──►  check ─► build on Linux, macOS, Windows  ──►  drip / Drip window
 (repo + commit)        (licence,   from the exact commit             downloads index.json + .sig,
                         commit)    sign index.json (Ed25519)          checks signature, serial,
                                    publish archives + READMEs         size and SHA-256, installs
```

## 1. The catalogue

One TOML file per app, for example:

```toml
id = "btree"
name = "btree"
summary = "Directory trees in the terminal, a rewrite of GNU tree"
repo = "https://github.com/ishaan-jindal/btree"
commit = "8bf2331c6d656e1deb471e04a20a88488a6618a2"   # exact 40-character commit
entry = ""                                            # package folder, "" = repo root
kind = "terminal"                                     # or "desktop"
platforms = ["linux-x64", "windows-x64", "macos-arm64"]
licence = "MIT"
categories = ["files"]
listed_by = "community"                               # or "author"
```

`drip-cat check` verifies each entry against GitHub: the repo is public, the commit exists, and the licence GitHub detects matches the one listed.

## 2. Building

For every app and platform, `drip-cat build` clones the repo, checks out the exact commit (no line-ending conversion, so every platform builds the same source), fetches its Blood dependencies and runs `blood build --release`. The program is packed as `<app>-<platform>.tar.gz`; the README at that commit is saved next to it. A failed build is recorded with the end of its log and listed as unavailable for that platform; it never stops other apps.

## 3. The signed app list

`drip-cat index` joins the entries with their build results into `index.json`: for every app its summary, licence, commit, and per platform the archive's file, size and SHA-256, plus the README's size and SHA-256. The list has a **serial number** that only goes up. `drip-cat sign` signs it with an Ed25519 key kept only as a GitHub secret; the matching public key is compiled into Drip.

## 4. Installing

When you install an app, Drip:

1. downloads `index.json` and `index.json.sig` and checks the signature against the built-in key;
2. refuses a list with a lower serial than one it has already accepted (a replayed old list could otherwise bring back a known-bad version);
3. downloads the archive and checks its size and SHA-256 against the signed list;
4. unpacks it, accepting only plain files with safe relative paths, into a temporary folder, then moves it into place with one rename;
5. writes a launcher (`.cmd` on Windows, a symbolic link elsewhere), never overwriting one it did not create;
6. records the install in `installed.json` last, so a failure at any step leaves the previous state intact.

Updating keeps the previous version for **Undo** (`drip rollback`).

## 5. Automatic updates

`drip auto on` (done by the installers) registers a background job that runs `drip update --auto` at log-on and every 6 hours, as your user:

| System | Mechanism |
|---|---|
| Windows | Task Scheduler tasks `Drip\Updates at log-on` and `Drip\Updates every 6 hours`, run hidden |
| Linux | systemd user timer `drip-updates.timer` |
| macOS | launchd agent `org.drip.updates` |

Each pass follows Settings: *install automatically*, *ask first* or *off*, and skips apps kept at their version. An update that changes an app's licence, or moves it from "listed by its author" to "listed by the community", is held back for you even in automatic mode. What happened is written to `updates.log` and shown at the top of Drip's home page with **Undo**.

## 6. Drip updating itself

The app list also names Drip's latest version and its builds. A newer version is downloaded and checked like any app, written next to the running programs, the running files are renamed to `.old` (Windows allows renaming a running program, not overwriting it), and the new ones are moved into place. The `.old` files are deleted the next time Drip starts.

## Where things are

| | Windows | macOS | Linux |
|---|---|---|---|
| Drip's data and apps | `%LOCALAPPDATA%\drip` | `~/Library/Application Support/drip` | `~/.local/share/drip` |
| App launchers | `%LOCALAPPDATA%\drip\bin` | `~/.local/bin` | `~/.local/bin` |
| Settings | `settings.json` in the data folder | same | same |

`DRIP_HOME`, `DRIP_BIN` and `DRIP_INDEX_URL` override the folders and the app list (for testing and mirrors).
