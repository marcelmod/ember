# Changes from Bazzite

Base: `ghcr.io/ublue-os/bazzite-nvidia:stable`

## Added

- Visual Studio Code, Kate, Wine, GameMode
- OpenJDK 25, Node.js 26, npm; Git and Python 3 are kept
- On the ISO: Firefox, Haruna, Heroic, Bottles, ProtonUp-Qt
- Monolith 8.1.1 as a second desktop, built from its GitHub source at a fixed commit, with the packages it needs from the Fedora and Bazzite repositories
- `adw-gtk3-theme`, so GTK apps such as Lutris are dark
- A rule that lets administrators signed in at the PC use GameMode without a password prompt
- A Canvas entry in Monolith's start menu that switches between the normal desktop and an endless one

## Removed

- Bazzite Portal, Cockpit modules, Tailscale, Web App Manager, KRDC
- Framework laptop tools
- Bazzite's other default ISO apps, including Gwenview, Okular, KCalc and Flatseal

## Privacy and background services

- Fedora usage counting is masked, and `countme` is off in the package repositories
- Plasma feedback, VS Code telemetry, Firefox telemetry and Homebrew analytics are off by default
- A Firefox policy locks its telemetry and studies off. Firefox shows "managed by your organization" because of this.
- Bazzite announcements are removed
- Steam no longer starts at login

## Speed

- Startup loads only the graphics drivers the PC needs, plus NVIDIA. In the test VM this cut the start from 117 to 91 seconds.
- The on-screen keyboard is off by default, which saves about 110 MB of memory. Turn it on in System Settings, under Virtual Keyboard.

## Desktop and branding

- Breeze Dark theme, Ember wallpaper, start menu icon, and login background
- Complete dark colours for KDE apps in both desktops
- A boot picture that stays centred when the screen size changes
- Tinted glass as the default look in Monolith
- Animated ASCII black hole boot screen
- VS Code replaces Bazzite Portal on the taskbar and in the start menu
- Monolith uses Desktop mode and the dark KDE colours, and file dialogs and screen sharing work in it
- `os-release`, default hostname and terminal greeting use Ember
