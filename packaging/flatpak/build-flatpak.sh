#!/usr/bin/env bash
# Builds a single-file RafaelFM Flatpak bundle from this tree.
# Usage: packaging/flatpak/build-flatpak.sh
# Output: target/flatpak/RafaelFM-<version>-<arch>.flatpak
#
# Needs flatpak and flatpak-builder plus the org.freedesktop.Platform/Sdk 26.08 runtimes and
# org.freedesktop.Sdk.Extension.rust-stable (install with --user or --system on Flathub).
# Override FLATPAK_BUILDER to use another flatpak-builder binary (for example one extracted locally).
set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)"
cd "$ROOT"

VER="$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -n1)"
ARCH="$(flatpak --default-arch)"
BUILDER="${FLATPAK_BUILDER:-flatpak-builder}"
BUILD_DIR="${FLATPAK_BUILD_DIR:-$ROOT/target/flatpak-build}"
REPO_DIR="${FLATPAK_REPO_DIR:-$ROOT/target/flatpak-repo}"
STATE_DIR="${FLATPAK_STATE_DIR:-$ROOT/target/flatpak-builder-state}"
OUT_DIR="${FLATPAK_OUT_DIR:-$ROOT/target/flatpak}"
APP_ID="io.github.NovaSupreme69.RafaelFM"
MANIFEST="$ROOT/packaging/flatpak/${APP_ID}.yml"

mkdir -p "$OUT_DIR" "$REPO_DIR"
rm -rf "$BUILD_DIR" "$REPO_DIR"

"$BUILDER" \
  --force-clean \
  --disable-rofiles-fuse \
  --arch="$ARCH" \
  --default-branch=stable \
  --repo="$REPO_DIR" \
  --state-dir="$STATE_DIR" \
  "$BUILD_DIR" \
  "$MANIFEST"

OUT="$OUT_DIR/RafaelFM-${VER}-${ARCH}.flatpak"
flatpak build-bundle --arch="$ARCH" "$REPO_DIR" "$OUT" "$APP_ID" stable
echo "Built $OUT"
