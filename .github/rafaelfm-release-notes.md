# RafaelFM __VERSION__

RafaelFM is an independent project built on the open-source [RustyFiles](https://github.com/gelenmedya/rustyfiles) codebase, focused on Linux drag and drop and packaged with its own icon and downloads.

## Downloads

| Platform | File | Notes |
|---|---|---|
| Linux x86_64 | `RafaelFM-__VERSION__-x86_64.AppImage` | `chmod +x` and run; the bundled desktop entry is named **RafaelFM** |
| Windows x64 | `RafaelFM-Windows-x64.zip` | Extract the folder, then run `RafaelFM.exe`; keep the other files beside it |
| macOS 26+ | `RafaelFM-macOS-universal.zip` | Universal app (Apple silicon + Intel), ad-hoc signed; unzip and open `RafaelFM.app` |

`SHA256SUMS.txt` contains checksums for every file above.

## What changed in RafaelFM

- Linux internal drag and drop is fixed: files can be dragged onto folders, tabs, sidebar folders, columns and pane drop areas again.
- Dragging moves by default and copies while **Ctrl** is held; the drop target highlights the active effect.
- A floating drag preview follows the pointer with the item's thumbnail or file icon, its name (or item count), a `+N` badge for multiple items, and the live Move/Copy badge.
- RafaelFM's supplied folder icon is used for the AppImage, Windows executable, macOS app and in-app small mark.
- The Windows and macOS code paths are preserved from upstream; the drag behavior changes are Linux-only.
- The `rf-gpui` dependency is pinned to the revision with the required drag APIs.

## Notes

These builds are unsigned/ad-hoc signed. On Windows, SmartScreen may warn about a downloaded unsigned executable; choose **More info → Run anyway**. On macOS, right-click `RafaelFM.app` and choose **Open** the first time.

RafaelFM is not affiliated with or endorsed by the RustyFiles project. It builds on RustyFiles `1.3.5-beta.2` under the MIT license; credit belongs to Özer Güzel (gelenmedya) and the RustyFiles contributors. RafaelFM additions are also MIT licensed.
