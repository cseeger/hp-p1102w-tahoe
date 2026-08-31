# HP LaserJet P1102w drivers on macOS Tahoe (26+)

HP never released a printer driver for macOS Tahoe, and the last official
package refuses to install on anything newer than macOS 15 — but only
because of a version check in the installer manifest. The driver files
themselves still work fine.

This repo contains a single script that:

1. Downloads the official **HP Printer Software 5.1.1** package straight
   from Apple's CDN (the same package linked from
   [Apple's support page](https://support.apple.com/en-ca/106385), ~584 MB)
2. Expands the installer with `pkgutil --expand`
3. Raises the macOS version cap in the `Distribution` manifest
   (`'15.0'` → `'99.0'`) — **no driver binaries are touched**
4. Rebuilds the installer with `pkgutil --flatten` and offers to install it

Because the driver bits come from Apple's servers and are patched on your
own machine, nothing proprietary is redistributed here.

## Usage

```bash
git clone https://github.com/YOURUSERNAME/hp-p1102w-tahoe.git
cd hp-p1102w-tahoe
chmod +x install-driver.sh
./install-driver.sh
```

The patched installer is saved to your Desktop as
`HewlettPackardPrinterDrivers-Tahoe.pkg`. The script offers to install it
for you (via `sudo installer`, which sidesteps the Gatekeeper warning a
double-click would trigger).

After installing: connect the printer via **USB first**, then add it in
**System Settings → Printers & Scanners**. It should appear with the
proper "HP LaserJet Professional P1102w" driver. Wi-Fi printing can be
set up afterwards.

## Notes

- Verified on macOS Tahoe with the LaserJet Pro P1102w. The package
  bundles drivers for HP's whole legacy lineup, so other older HP
  printers likely work too.
- If your P1102w has firmware **20111221 or newer**, it supports AirPrint
  and you don't need any of this — print a config page (hold the ✕ button
  ~5 seconds) and check the firmware datecode.
- This is an unofficial workaround, not supported by HP or Apple.
  Use at your own risk.

## Credits

Based on the approach documented in
[this gist](https://gist.github.com/boscohyun/b01e9827acdaa5cbcc0aedcae56f765d)
and similar community efforts.

## License

The script and this README are MIT licensed. The HP driver package it
downloads remains the property of HP Inc. and is subject to HP's own
license terms.
