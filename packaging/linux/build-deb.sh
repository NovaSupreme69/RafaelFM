#!/usr/bin/env bash
# Builds a Debian package of RafaelFM from this tree, for the machine it runs on (amd64 or arm64).
# Usage: packaging/linux/build-deb.sh
# Output: target/linux-deb/RafaelFM-<version>-<amd64|arm64>.deb
set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)"
cd "$ROOT"

VER="$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -n1)"
# Debian versions order a pre-release before the final release with '~' (1.3.0~beta.1 < 1.3.0).
DEBVER="${VER/-/\~}"
# The package is for the machine that builds it: cargo builds for the host (issue 3943: arm64 too).
DEBARCH="$(dpkg --print-architecture)"

cargo build --release --locked -p rf-app --bin rustyfiles

OUT_DIR="$ROOT/target/linux-deb"
STAGE="$OUT_DIR/rafaelfm_${DEBVER}_${DEBARCH}"
rm -rf "$STAGE"
mkdir -p "$STAGE/DEBIAN" \
         "$STAGE/usr/bin" \
         "$STAGE/usr/share/applications" \
         "$STAGE/usr/share/icons/hicolor/256x256/apps" \
         "$STAGE/usr/share/icons/hicolor/scalable/apps" \
         "$STAGE/usr/share/doc/rafaelfm"

install -m 755 target/release/rustyfiles "$STAGE/usr/bin/rustyfiles"
ln -s rustyfiles "$STAGE/usr/bin/rafaelfm"
install -m 644 packaging/linux/rafaelfm.desktop "$STAGE/usr/share/applications/rafaelfm.desktop"
install -m 644 crates/rf-app/assets/rustyfiles.png "$STAGE/usr/share/icons/hicolor/256x256/apps/rafaelfm.png"
install -m 644 crates/rf-app/assets/rustyfiles.svg "$STAGE/usr/share/icons/hicolor/scalable/apps/rafaelfm.svg"
install -m 644 packaging/linux/copyright "$STAGE/usr/share/doc/rafaelfm/copyright"
install -m 644 README.md CREDITS.md THIRD-PARTY-NOTICES.md LICENSE "$STAGE/usr/share/doc/rafaelfm/"

SIZE="$(du -sk "$STAGE/usr" | cut -f1)"
cat > "$STAGE/DEBIAN/control" <<EOF
Package: rafaelfm
Version: ${DEBVER}
Architecture: ${DEBARCH}
Maintainer: NovaSupreme69 <183091670+NovaSupreme69@users.noreply.github.com>
Installed-Size: ${SIZE}
Depends: libc6, libgcc-s1, libxcb1, libxau6, libxdmcp6, libxcb-xkb1, libxkbcommon0, libxkbcommon-x11-0, libbsd0, libmd0, libvulkan1, mesa-vulkan-drivers | vulkan-icd, libwayland-client0, libwayland-egl1, libegl1, libfreetype6, fontconfig, fonts-dejavu-core | fonts-noto-core | fonts-liberation2 | fonts-liberation
Recommends: libglib2.0-bin, xdg-utils, gvfs-backends
Section: utils
Priority: optional
Homepage: https://github.com/NovaSupreme69/RafaelFM
Description: Fast native file manager with working Linux drag and drop
 RafaelFM is an independent project built on the open-source RustyFiles
 codebase. It provides tabs, dual panes, archive browsing, previews and
 fixed Linux internal drag and drop.
EOF

OUT="$OUT_DIR/RafaelFM-${VER}-${DEBARCH}.deb"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT"
echo "Built $OUT"
