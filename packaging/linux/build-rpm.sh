#!/usr/bin/env bash
# Builds an RPM of RafaelFM from this tree, for the machine it runs on (x86_64 or aarch64).
# Usage: packaging/linux/build-rpm.sh
# Output: target/linux-rpm/RafaelFM-<version>-<x86_64|aarch64>.rpm
#
# Needs rpmbuild (package rpm-build on Fedora/RHEL, rpm on Debian/Ubuntu) and a working cargo release build.
set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)"
cd "$ROOT"

VER="$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -n1)"
# RPM orders a pre-release before the final release with '~' (1.3.0~beta.1 < 1.3.0).
RPMVER="${VER/-/\~}"
MACHINE="$(uname -m)"

cargo build --release --locked -p rf-app --bin rustyfiles

TOP="$ROOT/target/linux-rpm/rpmbuild"
OUT_DIR="$ROOT/target/linux-rpm"
rm -rf "$TOP"
mkdir -p "$TOP"/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}
install -m 755 target/release/rustyfiles "$TOP/SOURCES/rustyfiles"
install -m 644 packaging/linux/rafaelfm.desktop "$TOP/SOURCES/rafaelfm.desktop"
install -m 644 crates/rf-app/assets/rustyfiles.png "$TOP/SOURCES/rafaelfm.png"
install -m 644 crates/rf-app/assets/rustyfiles.svg "$TOP/SOURCES/rafaelfm.svg"
install -m 644 packaging/linux/copyright "$TOP/SOURCES/copyright"
install -m 644 README.md CREDITS.md THIRD-PARTY-NOTICES.md LICENSE "$TOP/SOURCES/"
cp packaging/linux/rafaelfm.spec "$TOP/SPECS/rafaelfm.spec"

RPMBUILD_EXTRA=()
if [ -n "${RPM_DIST:-}" ]; then
  RPMBUILD_EXTRA=(--define "dist $RPM_DIST")
fi
rpmbuild -bb \
  --define "_topdir $TOP" \
  --define "rfver $RPMVER" \
  "${RPMBUILD_EXTRA[@]}" \
  "$TOP/SPECS/rafaelfm.spec"

BUILT="$(find "$TOP/RPMS" -name 'rafaelfm-*.rpm' -print -quit)"
if [ -z "$BUILT" ]; then
  echo "rpmbuild did not produce an RPM" >&2
  exit 1
fi
OUT="$OUT_DIR/RafaelFM-${VER}-${MACHINE}.rpm"
cp "$BUILT" "$OUT"
echo "Built $OUT"
