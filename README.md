# Ember

A KDE Plasma desktop for gaming and coding, built on [Bazzite](https://bazzite.gg). It uses Bazzite's legacy NVIDIA image, which is the one for GTX 9 and 10 series cards.

![Ember boot animation](docs/boot-animation.gif)

Status: the installer, both desktops and all included apps have been tested in VirtualBox. It has not been tested on real hardware.

## Desktops

Choose one under **Desktop Session** on the login screen.

- **Plasma** (default): a Windows-like KDE desktop.
- **Monolith**: [a separate desktop](https://github.com/apolloKapa/monolith) with animated menus. It is still in development. Ember turns on its Desktop mode, so windows can be dragged and there is a taskbar. Its default look is glass. **Canvas** in the start menu, or Super+Alt+P, switches to an endless desktop you can move around and zoom.

## Layout

| Path | Purpose |
| --- | --- |
| `Containerfile` | Selects the Bazzite base and runs the build script |
| `build_files/build.sh` | Adds and removes packages and applies settings |
| `build_files/monolith.sh` | Builds the Monolith desktop from source |
| `build_files/layout.js` | Sets the default wallpaper and start menu icon |
| `system_files/` | Files copied onto the system |
| `installer/flatpaks` | Apps included on the ISO |
| `docs/` | Install guide and known limitations |

## Build

1. Push to `main`. The **Build image** workflow publishes `ghcr.io/OWNER/ember-nvidia:latest`.
2. On GitHub, open the `ember-nvidia` package settings and make the package public. Installed systems need this to download updates.
3. Run **Build live ISO** from the Actions tab and download the `ember-live-iso` artifact.

If a build fails, open the failed run and select the step with the red cross. The useful error is usually just above the last lines.

## Install

See [docs/install.md](docs/install.md).

## Change packages

- Fedora packages: edit the `dnf5 install` or `dnf5 remove` list in `build_files/build.sh`.
- Flatpak apps on the ISO: edit `installer/flatpaks`.
- Apps on an installed system: use Bazaar, the included app store.

## Updates

Ember rebuilds every Tuesday from Bazzite's stable image. Installed systems download new images automatically and switch to them on the next restart.

- Stable (default): changes reach Bazzite's testers first.
- Testing: newer packages, with a higher chance of problems. To use it, change `:stable` to `:testing` in the `Containerfile`.

To return to the previous version, choose the older entry in the boot menu or run `sudo bootc rollback` and restart. Your files stay, but system settings and user accounts go back to how they were before the update.

## Branding

Replace these placeholder files, keeping the same names:

- `system_files/usr/share/wallpapers/Ember/contents/images/1920x1080.png`
- `system_files/usr/share/icons/hicolor/scalable/apps/ember-logo.svg`

The boot animation is in `system_files/usr/share/plymouth/themes/ember`. Edit and run `tools/render-splash.ps1` on Windows to redraw it.
