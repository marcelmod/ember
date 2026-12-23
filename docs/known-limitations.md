# Known limitations

## Not tested yet

The image builds with NVIDIA driver 580.196.11, but nothing has been checked in a VM or on real hardware.

## NVIDIA GTX 1050 Ti

- The card uses the Pascal architecture. NVIDIA's 580 driver series is the last one for Pascal, so the build stops if the base image has any other series.
- A VM cannot test this driver or real gaming performance, because it does not use the physical card.
- When Bazzite retires its legacy NVIDIA image, Ember will need a different base for this card.

## Games

- Games with kernel-level anti-cheat often do not run on Linux. Check a game on ProtonDB and Are We Anti-Cheat Yet before relying on it.
- Some Windows programs do not work in Wine or Bottles.

## Image

- The image is not signed, so updates rely on the security of the GitHub account and HTTPS.
- Changes made to a VS Code or Firefox profile can turn telemetry back on.
- The live session still shows some Bazzite branding. The installed system uses Ember's.
- Removed base packages do not make the download smaller, because they remain in the base image's layers.
- The ISO build uses a fixed Bazzite installer revision. It may need updating when Bazzite moves to a new Fedora release.
