#!/bin/bash
#
# HP LaserJet P1102w (and other legacy HP printers) driver installer
# for macOS Tahoe (26) and newer.
#
# HP's last macOS driver package refuses to install on anything newer
# than macOS 15 — but only because of a version check in the installer
# manifest. The driver files themselves work fine. This script downloads
# the official package from Apple's CDN, raises the version cap, and
# rebuilds the installer. No driver binaries are modified.
#
# Usage:  ./install-driver.sh
#
set -euo pipefail

DMG_URL="https://updates.cdn-apple.com/2021/macos/071-46903-20211101-0BD2764A-901C-41BA-9573-C17B8FDC4D90/HewlettPackardPrinterDrivers.dmg"
OUT_PKG="$HOME/Desktop/HewlettPackardPrinterDrivers-Tahoe.pkg"

WORK="$(mktemp -d)"
cleanup() {
  hdiutil detach "$WORK/mnt" >/dev/null 2>&1 || true
  rm -rf "$WORK"
}
trap cleanup EXIT

echo "==> Downloading HP Printer Software 5.1.1 from Apple (~584 MB)..."
curl -L --progress-bar -o "$WORK/hp.dmg" "$DMG_URL"

echo "==> Mounting disk image..."
mkdir "$WORK/mnt"
hdiutil attach -nobrowse -readonly -mountpoint "$WORK/mnt" "$WORK/hp.dmg" >/dev/null

echo "==> Expanding installer package..."
cp "$WORK"/mnt/HewlettPackardPrinterDrivers.pkg "$WORK/original.pkg"
pkgutil --expand "$WORK/original.pkg" "$WORK/drivers"

echo "==> Patching macOS version check ('15.0' -> '99.0')..."
sed -i '' "s/'15.0'/'99.0'/" "$WORK/drivers/Distribution"
if ! grep -q "'99.0'" "$WORK/drivers/Distribution"; then
  echo "ERROR: expected version string not found in Distribution file." >&2
  echo "Apple may have published a different package revision. Inspect it with:" >&2
  echo "  pkgutil --expand HewlettPackardPrinterDrivers.pkg drivers && grep compareVersions drivers/Distribution" >&2
  exit 1
fi

echo "==> Rebuilding installer..."
pkgutil --flatten "$WORK/drivers" "$OUT_PKG"

echo ""
echo "==> Done. Patched installer saved to:"
echo "    $OUT_PKG"
echo ""
read -r -p "Install it now? (requires sudo) [y/N] " answer
if [[ "${answer:-}" =~ ^[Yy]$ ]]; then
  sudo installer -pkg "$OUT_PKG" -target /
  echo ""
  echo "==> Installed. Connect the printer via USB, then add it in"
  echo "    System Settings -> Printers & Scanners."
else
  echo "To install later, run:"
  echo "  sudo installer -pkg \"$OUT_PKG\" -target /"
fi
