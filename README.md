<p align="center">
  <img src="crates/rf-app/assets/rustyfiles.png" alt="RafaelFM" width="128">
</p>

<h1 align="center">RafaelFM</h1>

<p align="center">
  A fast, native file manager for Linux, Windows and macOS — an independent project
  built on the open-source <a href="https://github.com/gelenmedya/rustyfiles">RustyFiles</a>
  codebase, with a focus on <strong>working Linux drag and drop</strong>.
</p>

<p align="center">
  <img alt="built on RustyFiles 1.3.5-beta.2" src="https://img.shields.io/badge/built%20on-RustyFiles%201.3.5--beta.2-3d3d44?labelColor=232326">
  <img alt="MIT license" src="https://img.shields.io/badge/license-MIT-3d3d44?labelColor=232326">
  <img alt="Linux AppImage, Windows portable, macOS app" src="https://img.shields.io/badge/platforms-Linux%20%7C%20Windows%20%7C%20macOS-3d3d44?labelColor=232326">
</p>

> [!NOTE]
> RafaelFM is independently maintained and is not affiliated with or endorsed by the
> RustyFiles project. It starts from RustyFiles `1.3.5-beta.2`. The drag-and-drop
> changes are **Linux-only**; the Windows and macOS code paths are preserved from
> the original codebase.

## Downloads

Builds are produced by [`.github/workflows/rafaelfm-release.yml`](.github/workflows/rafaelfm-release.yml)
on a `rafaelfm-v*` tag (or manually from the Actions tab) and attached to the repository's
[Releases](../../releases) page.

| Platform | Download | Run |
|---|---|---|
| Linux x86_64 (AppImage) | `RafaelFM-1.3.5-beta.2-x86_64.AppImage` | `chmod +x RafaelFM-*.AppImage && ./RafaelFM-*.AppImage` |
| Linux x86_64 (Debian/Ubuntu) | `RafaelFM-1.3.5-beta.2-amd64.deb` | `sudo apt install ./RafaelFM-*.deb` |
| Linux x86_64 (Fedora/openSUSE) | `RafaelFM-1.3.5-beta.2-x86_64.rpm` | `sudo dnf install ./RafaelFM-*.rpm` or `sudo zypper install ./RafaelFM-*.rpm` |
| Linux x86_64 (Flatpak) | `RafaelFM-1.3.5-beta.2-x86_64.flatpak` | `flatpak install --user ./RafaelFM-*.flatpak` |
| Windows x64 (single file) | `RafaelFM-Windows-x64.exe` | Download and run it; no PowerShell or installer needed |
| Windows x64 (portable zip) | `RafaelFM-Windows-x64.zip` | Extract the whole folder, then run **`RafaelFM.exe`** |
| macOS 26+ (Apple silicon + Intel) | `RafaelFM-macOS-universal.zip` | Unzip, then open **`RafaelFM.app`** |

A `SHA256SUMS.txt` file is published beside the downloads.

The Linux AppImage is self-contained and its desktop entry is named **RafaelFM**, with the
RafaelFM icon. The `.deb` and `.rpm` packages install `/usr/bin/rustyfiles` with a
`/usr/bin/rafaelfm` symlink, the desktop entry, icons and documentation. The Flatpak bundle
uses the app ID `io.github.NovaSupreme69.RafaelFM`. The single-file Windows `.exe` contains
the same portable folder as the zip: on first run it unpacks to
`%LOCALAPPDATA%\RafaelFM\<version>` and launches `RafaelFM.exe`. The portable Windows zip
keeps `rustyfiles.exe`, `rustyfiles_dialog.dll` and the helper executables next to
`RafaelFM.exe`. The macOS app is a universal binary bundle.

> [!IMPORTANT]
> The builds are unsigned (macOS is ad-hoc signed). On Windows, SmartScreen may warn about
> a downloaded unsigned executable: choose **More info → Run anyway**. On macOS, right-click
> `RafaelFM.app` and choose **Open** the first time.

## What RafaelFM changes

- **Linux drag and drop works for internal moves.** Files can be dragged onto folders,
  tabs, sidebar folders, columns and pane drop areas again.
- **Move by default, copy with Ctrl.** The drop target shows the active effect.
- **Visible drag preview under the pointer.** While dragging, a floating pill shows the
  dragged item's thumbnail or file icon, its name (or the item count), a `+N` badge for
  multiple items, and a live **Move/Copy** badge that updates when Ctrl is pressed.
- **Drag out of RafaelFM to other programs works on Linux** and shows the file name.
- **Drop targets outside the app are handled correctly**, including `.exe`/`.bat` files,
  files inside archives, and drops from a selection box over the other pane.
- **Custom RafaelFM icon** on the Linux AppImage/desktop entry, the Windows executable and
  the macOS app, plus the in-app small mark.
- **Pinned `rf-gpui` revision** with the drag/drop and drag-preview APIs used by the fix.

## Using RafaelFM on Linux

```bash
chmod +x RafaelFM-1.3.5-beta.2-x86_64.AppImage
./RafaelFM-1.3.5-beta.2-x86_64.AppImage
```

Or install the AppImage into your applications menu with your desktop's AppImage
integration (for example `appimaged`, Gearlever, or by running the AppImage with
`--appimage-extract` and adding the bundled `rafaelfm.desktop`).

### Debian / Ubuntu

```bash
sudo apt install ./RafaelFM-1.3.5-beta.2-amd64.deb
rafaelfm
```

### Fedora / openSUSE

```bash
sudo dnf install ./RafaelFM-1.3.5-beta.2-x86_64.rpm
# or: sudo zypper install ./RafaelFM-1.3.5-beta.2-x86_64.rpm
rafaelfm
```

### Flatpak

```bash
flatpak install --user ./RafaelFM-1.3.5-beta.2-x86_64.flatpak
flatpak run io.github.NovaSupreme69.RafaelFM
```

### NixOS / Nix

A Nix flake is included for running or installing RafaelFM directly from this repository:

```bash
nix run github:NovaSupreme69/RafaelFM
# or install it into your profile:
nix profile install github:NovaSupreme69/RafaelFM
```

The package expression is in [`nix/package.nix`](nix/package.nix).

### Arch Linux

AUR account registrations are currently closed, so `rafaelfm` is not published in the AUR
yet. The package recipe is included in [`packaging/aur/`](packaging/aur/) for local builds:

```bash
git clone https://github.com/NovaSupreme69/RafaelFM.git
cd RafaelFM/packaging/aur
makepkg -si
```

The package installs `/usr/bin/rustyfiles` (with a `/usr/bin/rafaelfm` symlink),
the **RafaelFM** desktop entry and icons, and the documentation.

## Build from source

RafaelFM is a normal Rust workspace. Building the app requires Rust `1.100` or newer.

### Linux

Runtime/build dependencies on Debian/Ubuntu:

```bash
sudo apt-get install build-essential pkg-config git curl ca-certificates file \
  libxcb1-dev libxkbcommon-dev libxkbcommon-x11-dev libfreetype-dev libfontconfig1-dev
```

Run directly:

```bash
cargo run --release -p rf-app --bin rustyfiles
```

Build the RafaelFM packages:

```bash
./packaging/linux/build-appimage.sh
# -> target/linux-appimage/RafaelFM-1.3.5-beta.2-x86_64.AppImage

./packaging/linux/build-deb.sh       # needs dpkg-deb (dpkg-dev)
# -> target/linux-deb/RafaelFM-1.3.5-beta.2-amd64.deb

./packaging/linux/build-rpm.sh       # needs rpmbuild (rpm-build / rpm)
# -> target/linux-rpm/RafaelFM-1.3.5-beta.2-x86_64.rpm

./packaging/flatpak/build-flatpak.sh # needs flatpak-builder and the Freedesktop 26.08 SDK
# -> target/flatpak/RafaelFM-1.3.5-beta.2-x86_64.flatpak
```

The AppImage script downloads pinned `appimagetool` and type-2 runtime binaries into
`~/.cache/rustyfiles-appimage` and verifies their SHA-256 checksums.

### Windows

From a Visual Studio Developer PowerShell / x64 Native Tools prompt:

```powershell
cargo build --release --locked -p rf-app -p rf-dialog -p rf-shellguard -p rf-elevate -p rf-launcher
```

The release workflow stages `rustyfiles.exe`, `directlook.exe`,
`rustyfiles-shellguard.exe`, `rustyfiles-elevated.exe`, `rustyfiles-launcher.exe`,
`rustyfiles_dialog.dll` and `rafaelfm.exe` (renamed to `RafaelFM.exe`) into
`RafaelFM-Windows-x64.zip`, then packs the same folder into `RafaelFM-Windows-x64.exe`
with `packaging/windows/make-bundle-payload.ps1` and the `rafaelfm-bundle` binary.

### macOS

Requires macOS 26 and Xcode/Swift 6:

```bash
./macos/build.sh release
# -> macos/build/RafaelFM.app (ad-hoc signed)

# Universal build (Apple silicon + Intel):
rustup target add aarch64-apple-darwin x86_64-apple-darwin
RF_UNIVERSAL=1 ./macos/build.sh release
```

## Rebuilding icons

The RafaelFM icon assets are committed. To regenerate them from the supplied original
(`crates/rf-app/assets/rafaelfm-original.png`):

```bash
python3 tools/make_rafaelfm_icon.py   # needs Pillow and NumPy
```

This updates `crates/rf-app/assets/rustyfiles.png`, `.ico`, `.svg`, `-small.svg`,
`rafaelfm.svg`, `rafaelfm-source.png` and `rafaelfm.icns`.

## Releasing

Push a tag in the form `rafaelfm-v<version>`:

```bash
git tag rafaelfm-v1.3.5-beta.2
git push origin rafaelfm-v1.3.5-beta.2
```

The **RafaelFM Release** workflow builds the Linux AppImage, `.deb`, `.rpm` and Flatpak
bundle, the Windows portable zip and single-file `.exe`, and the macOS universal app,
generates `SHA256SUMS.txt`, and publishes a GitHub pre-release.
The workflow can also be started manually from the Actions tab.

## Project layout

| Path | Purpose |
|---|---|
| `crates/rf-app` | Desktop application, workspace, file views, drag and drop |
| `crates/rf-linux` | Linux platform integration |
| `crates/rf-win` | Windows platform integration |
| `crates/rf-mac` / `macos/` | macOS Swift app and Rust bridge |
| `crates/rf-gpui` (git dependency) | GPUI fork pinned to `6841228` |
| `packaging/linux/` | AppImage, deb and RPM packaging scripts |
| `crates/rf-app/assets/` | Icons, fonts and branding assets |
| `.github/workflows/rafaelfm-release.yml` | RafaelFM cross-platform release workflow |
| `packaging/aur/` | AUR `PKGBUILD` and `.SRCINFO` for `rafaelfm` (local build recipe) |
| `packaging/flatpak/` | Flatpak manifest, AppStream metadata and bundle build script |
| `nix/`, `flake.nix` | Nix package expression and flake for NixOS/Nix users |

## Credits and license

RafaelFM is an independent project, not affiliated with or endorsed by the RustyFiles
project. It is built on the open-source [RustyFiles](https://github.com/gelenmedya/rustyfiles)
codebase by Özer Güzel (gelenmedya) and the RustyFiles contributors, used under the MIT
license. The original copyright notice is preserved in [`LICENSE`](LICENSE).

RafaelFM's own Linux drag-and-drop changes, icon, packaging and release tooling are also
provided under the MIT license. See [`CREDITS.md`](CREDITS.md) for full attribution.
