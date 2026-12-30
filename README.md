[![BloodPkg](https://bloodpkg.org/badge/keyganthegreat/drip.svg)](https://bloodpkg.org/pkg/keyganthegreat/drip/)

<p align="center">
  <img src="assets/drip-icon-128.png" width="96" alt="Drip logo: a red drop with a download arrow">
</p>

<h1 align="center">Drip</h1>

<p align="center">
  An app store for programs written in <a href="https://github.com/anomalyco/blood">Blood</a>.<br>
  Find an app, read its README, install it with one click. No compiler needed.
</p>

<p align="center">
  <a href="https://github.com/KeyganTheGreat/drip/releases/latest">Download</a> ·
  <a href="docs/how-it-works.md">How it works</a> ·
  <a href="CONTRIBUTING.md">Add your app</a> ·
  <a href="SECURITY.md">Security</a>
</p>

![Drip in use: filtering by type, sorting, opening btree, installing it and opening Settings](docs/images/drip-demo.gif)

## What it does

- **Browse and search** every app in the catalogue, with each app's icon, GitHub stars and README.
- **Sort and filter**: most popular, newest, oldest, recently updated or A–Z; desktop apps or terminal programs; by type (games, AI, graphics, network, developer tools and more). Only apps that run on your system are listed unless you ask for all.
- **Install, update, undo an update, remove**, from the window or the `drip` command.
- **Prebuilt for your system.** A build server compiles each app from an exact commit for Linux, macOS and Windows, so you never need the Blood toolchain (about 240 MB) or a C compiler.
- **Checked before anything runs.** The app list is signed; every download is checked against it. A changed file, an older list played back, or an unsigned list is refused and nothing is installed.
- **Automatic updates**, on by default, with a one-click Undo. Updates that change an app's licence or who listed it wait for you.
- **Updates itself** the same way.
- **Finds new Blood software.** A daily scout looks through every public Blood repository it knows of and lists new programs under **New on GitHub, not reviewed**. The build server then builds them for every system, starting with the ones named in curated awesome-blood lists, then by stars. A program that builds can be installed with a clear **checked by machine, not reviewed by a person** warning; reviewed apps move into the catalogue.
- **Shows what an app can do and needs**: files, internet, starting other programs, C code, programs or libraries to install, from the app's own `package.blood`, which Blood enforces when it compiles.
- **Open** any installed app from Drip: desktop apps start directly, terminal programs open in a new terminal.

| App page | New on GitHub | Settings | Light theme |
|---|---|---|---|
| ![An app page: README, source, exact version, licence, what it can do and what it needs](docs/images/app.png) | ![A program found by the scout: README, "Not reviewed" note and Suggest button](docs/images/new-on-github.png) | ![Settings: update mode, colour schemes, Drip self-update](docs/images/settings.png) | ![The Clinic light theme with an "Updated automatically" line and Undo](docs/images/light-auto.png) |

## Download

Get the latest version from [Releases](https://github.com/KeyganTheGreat/drip/releases/latest).

| System | File | Install |
|---|---|---|
| Windows 10/11, x64 | `DripSetup-<version>.exe` | Run it. Installs for your user only, no admin rights. |
| Windows, portable | `Drip-<version>-windows-x64-portable.zip` | Unzip anywhere, run `drip-store.exe`. |
| macOS 13+, Apple silicon | `Drip-<version>-macos-arm64.zip` | Unzip, move `Drip.app` to Applications. First start: right-click, **Open**. |
| Linux x64 | `drip-<version>-linux-x64.tar.gz` | Unpack, run `./install.sh`. |

**Windows SmartScreen** may say "Windows protected your PC" because the installer is not code-signed yet. Click **More info**, then **Run anyway**. You can check the file against `SHA256SUMS.txt` on the release page first.

**macOS** says the app "cannot be opened because the developer cannot be verified" because it is not notarized. Right-click `Drip.app`, choose **Open**, then **Open** again; macOS remembers the choice.

**Linux** needs a Vulkan driver (Mesa is enough) and the usual desktop libraries: Wayland or X11, xkbcommon, FreeType, HarfBuzz and Fontconfig. They are installed on any normal desktop. Built on Ubuntu 22.04 (glibc 2.35).

## Using the `drip` command

The installers also add the `drip` command (on Windows, tick "add to PATH" in the installer).

```text
drip search [words]        find apps
drip info <app>            source, exact version, licence, safety facts
drip readme <app>          the app's README
drip new [words]           programs found on GitHub, not reviewed yet
drip install <app>...      install apps
drip open <app>            start an installed app
drip list                  installed apps
drip update [<app>...]     update apps (all when none named)
drip rollback <app>        back to the version before the last update
drip remove <app>...       uninstall apps
drip auto on|off|status    automatic updates in the background
drip self-update           update Drip itself
```

Apps go to `%LOCALAPPDATA%\drip` on Windows, `~/Library/Application Support/drip` on macOS and `~/.local/share/drip` on Linux. Each gets a launcher in Drip's `bin` folder, so you run it by name.

## Is it safe?

Drip makes sure you get **exactly the build the catalogue lists**: the right commit, built by the build server, unchanged on the way. It does **not** sandbox apps. Blood programs are native programs and run with your user's permissions, like anything else you install. Each app page shows the source, the exact commit, the licence and whether the app's own author listed it. Read [SECURITY.md](SECURITY.md) for the details and how to report a problem.

## Add your app

The easiest way: open the **[Add an app](https://github.com/KeyganTheGreat/drip-catalogue/issues/new?template=add-app.yml)** form, or press **Suggest it for Drip** on its page if the scout already found it. You can also open a pull request on the [catalogue](https://github.com/KeyganTheGreat/drip-catalogue) with a small TOML file; the build server builds it for every platform once it is merged. See [CONTRIBUTING.md](CONTRIBUTING.md). Apps must use a permissive open-source licence (MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, ISC, Zlib, Unlicense or 0BSD).

## Building Drip from source

You need [Blood](https://github.com/anomalyco/blood) 0.0.22 and Clang (16 or newer; the window needs Clang 19 and wgpu-native v29 on Linux, see [docs/building.md](docs/building.md)).

```sh
blood pkg fetch
blood test
blood build drip.main --release -o out/drip                 # the command
blood build drip.window.main --release -o out/drip-store    # the window
blood build drip.cat.main --release -o out/drip-cat         # the catalogue builder
```

The repository holds three packages: `pkgs/core` (app list format and signatures), `pkgs/drip` (the client) with `pkgs/window` (the store window), and `pkgs/cat` (`drip-cat`, which checks entries, builds apps and signs the app list).

## Status

Drip is new and so is Blood (first release December 2026). Expect rough edges.

### Known gaps

- **macOS is the least tested system.** Drip and the catalogue apps build and pass their tests on macOS, but no person has used the Mac version yet. Builds of programs found on GitHub reach macOS last, because GitHub often has no Mac machine free; until then they show as not installable on a Mac.
- **macOS: Drip does not update itself** (that would break the app's signature). Download new versions from [Releases](https://github.com/KeyganTheGreat/drip/releases).
- **Not code-signed.** Windows SmartScreen and macOS Gatekeeper warn the first time you open Drip.
- **Programs found on GitHub** are only installable once the build server has built them, a batch every hour. The largest projects (over 300,000 lines) and programs that fail to build can be read about but not installed.
- **Emoji in READMEs** may show as boxes on Linux.

### Planned

- **Build on this PC**: for programs without a ready build, Drip checks for Blood and Clang, offers to install them, and builds the exact commit on your computer.
- **Add any GitHub link**: paste a repository to read about it, see what it can do, and build it.
- **Reviewing found programs**: moving the most popular ones from "checked by machine" into the reviewed catalogue, so they get the full listing.
- **Blood 0.0.23**: the build server still uses Blood 0.0.22; moving up keeps newer programs building.
- **A tested Mac version**, and self-update on macOS.
- **Code signing** for Windows and notarization for macOS.
- **App screenshots** on app pages, from each program's README.

Ideas and bug reports are welcome in [Issues](https://github.com/KeyganTheGreat/drip/issues).

## Licence

MIT, see [LICENSE](LICENSE). Apps in the catalogue keep their own licences.
