<p align="center">
  <img src="crates/rf-app/assets/rustyfiles.png" alt="RustFM" width="128">
</p>

<h1 align="center">RustFM</h1>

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
> RustFM is independently maintained and is not affiliated with or endorsed by the
> RustyFiles project. It starts from RustyFiles `1.3.5-beta.2`. The drag-and-drop
> changes are **Linux-only**; the Windows and macOS code paths are preserved from
> the original codebase.

## Downloads

Builds are produced by [`.github/workflows/rustfm-release.yml`](.github/workflows/rustfm-release.yml)
on a `rustfm-v*` tag (or manually from the Actions tab) and attached to the repository's
[Releases](../../releases) page.

| Platform | Download | Run |
|---|---|---|
| Linux x86_64 | `RustFM-1.3.5-beta.2-x86_64.AppImage` | `chmod +x RustFM-*.AppImage && ./RustFM-*.AppImage` |
| Windows x64 | `RustFM-Windows-x64.zip` | Extract the whole folder, then run **`RustFM.exe`** |
| macOS 26+ (Apple silicon + Intel) | `RustFM-macOS-universal.zip` | Unzip, then open **`RustFM.app`** |

A `SHA256SUMS.txt` file is published beside the downloads.

The Linux AppImage is self-contained and its desktop entry is named **RustFM**, with the
RustFM icon. The Windows folder is portable — keep `rustyfiles.exe`,
`rustyfiles_dialog.dll` and the helper executables next to `RustFM.exe`.
The macOS app is a universal binary bundle.

> [!IMPORTANT]
> The builds are unsigned (macOS is ad-hoc signed). On Windows, SmartScreen may warn about
> a downloaded unsigned executable: choose **More info → Run anyway**. On macOS, right-click
> `RustFM.app` and choose **Open** the first time.

## What RustFM changes

- **Linux drag and drop works for internal moves.** Files can be dragged onto folders,
  tabs, sidebar folders, columns and pane drop areas again.
- **Move by default, copy with Ctrl.** The drop target shows the active effect.
- **Visible drag preview under the pointer.** While dragging, a floating pill shows the
  dragged item's thumbnail or file icon, its name (or the item count), a `+N` badge for
  multiple items, and a live **Move/Copy** badge that updates when Ctrl is pressed.
- **Drag out of RustFM to other programs works on Linux** and shows the file name.
- **Drop targets outside the app are handled correctly**, including `.exe`/`.bat` files,
  files inside archives, and drops from a selection box over the other pane.
- **Custom RustFM icon** on the Linux AppImage/desktop entry, the Windows executable and
  the macOS app, plus the in-app small mark.
- **Pinned `rf-gpui` revision** with the drag/drop and drag-preview APIs used by the fix.

## Using RustFM on Linux

```bash
chmod +x RustFM-1.3.5-beta.2-x86_64.AppImage
./RustFM-1.3.5-beta.2-x86_64.AppImage
```

Or install the AppImage into your applications menu with your desktop's AppImage
integration (for example `appimaged`, Gearlever, or by running the AppImage with
`--appimage-extract` and adding the bundled `rustfm.desktop`).

## Build from source

RustFM is a normal Rust workspace. Building the app requires Rust `1.100` or newer.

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

Build the RustFM AppImage:

```bash
./packaging/linux/build-appimage.sh
# -> target/linux-appimage/RustFM-1.3.5-beta.2-x86_64.AppImage
```

The script downloads pinned `appimagetool` and type-2 runtime binaries into
`~/.cache/rustyfiles-appimage` and verifies their SHA-256 checksums.

### Windows

From a Visual Studio Developer PowerShell / x64 Native Tools prompt:

```powershell
cargo build --release --locked -p rf-app -p rf-dialog -p rf-shellguard -p rf-elevate -p rf-launcher
```

The release workflow stages `rustyfiles.exe`, `directlook.exe`,
`rustyfiles-shellguard.exe`, `rustyfiles-elevated.exe`, `rustyfiles-launcher.exe`,
`rustyfiles_dialog.dll` and `rustfm.exe` (renamed to `RustFM.exe`) into
`RustFM-Windows-x64.zip`.

### macOS

Requires macOS 26 and Xcode/Swift 6:

```bash
./macos/build.sh release
# -> macos/build/RustFM.app (ad-hoc signed)

# Universal build (Apple silicon + Intel):
rustup target add aarch64-apple-darwin x86_64-apple-darwin
RF_UNIVERSAL=1 ./macos/build.sh release
```

## Rebuilding icons

The RustFM icon assets are committed. To regenerate them from the supplied original
(`crates/rf-app/assets/rustfm-original.png`):

```bash
python3 tools/make_rustfm_icon.py   # needs Pillow and NumPy
```

This updates `crates/rf-app/assets/rustyfiles.png`, `.ico`, `.svg`, `-small.svg`,
`rustfm.svg`, `rustfm-source.png` and `rustfm.icns`.

## Releasing

Push a tag in the form `rustfm-v<version>`:

```bash
git tag rustfm-v1.3.5-beta.2
git push origin rustfm-v1.3.5-beta.2
```

The **RustFM Release** workflow builds the Linux AppImage, Windows portable zip and
macOS universal app, generates `SHA256SUMS.txt`, and publishes a GitHub pre-release.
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
| `.github/workflows/rustfm-release.yml` | RustFM cross-platform release workflow |

## Credits and license

RustFM is an independent project, not affiliated with or endorsed by the RustyFiles
project. It is built on the open-source [RustyFiles](https://github.com/gelenmedya/rustyfiles)
codebase by Özer Güzel (gelenmedya) and the RustyFiles contributors, used under the MIT
license. The original copyright notice is preserved in [`LICENSE`](LICENSE).

RustFM's own Linux drag-and-drop changes, icon, packaging and release tooling are also
provided under the MIT license. See [`CREDITS.md`](CREDITS.md) for full attribution.
