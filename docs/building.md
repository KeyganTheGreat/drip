# Building Drip

| | Needs |
|---|---|
| All | [Blood](https://github.com/anomalyco/blood/releases) 0.0.22 on `PATH` |
| Windows | Clang 16+ with `lld-link` and the Visual Studio Build Tools (C++ workload, Windows SDK), as Blood requires |
| macOS | Xcode Command Line Tools 16.3+ |
| Linux, command only | Clang 16+ |
| Linux, window | Clang 19+, a Vulkan driver, wgpu-native v29, and the dev packages for Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig |

## Linux window setup

```sh
sudo apt install libwayland-dev libxkbcommon-dev libxcb1-dev libfreetype-dev \
  libharfbuzz-dev libfontconfig-dev mesa-vulkan-drivers
# wgpu-native v29.0.1.1 (https://github.com/gfx-rs/wgpu-native/releases), linux-x86_64 release zip:
sudo cp -r include/webgpu /usr/local/include/
sudo cp lib/libwgpu_native.so /usr/local/lib/ && sudo ldconfig
export BLOOD_CC="$PWD/tools/wgpu-cc"   # works around anomalyco/blood#229
blood build drip.window.main --release -o out/drip-store
```

Blood refuses C headers outside a package unless they are in a system include path, so wgpu-native goes in `/usr/local`. Unset `BLOOD_CC` when building catalogue apps; it only matters for the window.

## Releases

`.github/workflows/release.yml` builds all three systems, every catalogue app, a signed app list, and the packages (Windows installer via Inno Setup, Linux tarball with `install.sh`, macOS `Drip.app`). The Windows programs get their icon from `assets/drip.ico` through [rcedit](https://github.com/electron/rcedit).
