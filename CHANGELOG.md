# Changes from Bazzite

Base: `ghcr.io/ublue-os/bazzite-nvidia:stable`

## Added

- Visual Studio Code, Kate, Wine, GameMode
- OpenJDK 25, Node.js 26, npm; Git and Python 3 are kept
- On the ISO: Firefox, Haruna, Heroic, Bottles, ProtonUp-Qt

## Removed

- Bazzite Portal, Cockpit modules, Waydroid, Tailscale, Web App Manager, KRDC
- Framework laptop tools and AMD ROCm tools
- Bazzite's other default ISO apps, including Gwenview, Okular, KCalc and Flatseal

## Privacy and background services

- Fedora usage counting is masked, and `countme` is off in the package repositories
- Plasma feedback, VS Code telemetry, Firefox telemetry and Homebrew analytics are off by default
- Bazzite announcements are removed
- Steam no longer starts at login

## Desktop and branding

- Breeze Dark theme, Ember wallpaper, start menu icon, login background and boot logo
- VS Code replaces Bazzite Portal on the taskbar and in the start menu
- `os-release`, default hostname and terminal greeting use Ember
