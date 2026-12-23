# Known limitations

## Tested in VirtualBox

Installer, first start, both desktops, Canvas, a new user account, sound, every included app, a Windows program in Wine and in Proton, Java, Git, Python, Node.js, updating, and returning to the previous version.

## Not tested yet

- Real hardware, including the NVIDIA driver (580.196.11)
- A real game
- Dual boot with Windows
- Sharing the screen in an app

## NVIDIA GTX 1050 Ti

- The card uses the Pascal architecture. NVIDIA's 580 driver series is the last one for Pascal, so the build stops if the base image has any other series.
- A VM cannot test this driver or real gaming performance, because it does not use the physical card.
- When Bazzite retires its legacy NVIDIA image, Ember will need a different base for this card.

## Monolith

- It is not from an official repository. The build uses one fixed commit. Its source was searched for tracking, uploads, open network ports, and access to passwords or browser data, and nothing suspicious was found. That is not a full security audit.
- When music plays, it can send the song name to lrclib.net to find lyrics. To stop this, turn off **Lyrics from the internet** under **Settings > General**. Weather, translation and online wallpapers also contact outside services when you use them.
- Its Desktop mode is experimental.
- Canvas and Desktop mode cannot be on at the same time. In Canvas, windows have no title bars: hold Super and drag to move them, press Super+Q to close them, and press Super+Home to return to your windows.
- The glass look needs a little more processor time when menus open and close. Game mode turns the effects off.
- Hold the Sleep, Log out, Restart and Shut down buttons in its control center. A single click does nothing.
- It draws its menus on the processor, so they can stutter while the PC is busy.
- It needs a processor with AVX2 (Intel Haswell from 2013, AMD Excavator or Zen, or newer). Plasma does not.
- The wallpaper picker plays only video wallpapers from Wallpaper Engine, and Wallpaper Engine must be bought on Steam.

## Games

- Games with kernel-level anti-cheat often do not run on Linux. Check a game on ProtonDB and Are We Anti-Cheat Yet before relying on it.
- Some Windows programs do not work in Wine or Bottles.

## Image

- The first start takes longer and restarts once by itself.
- In a VM without an NVIDIA card, `nvidia-cdi-refresh` and the NVIDIA settings autostart show as failed. This is expected.
- With Secure Boot on, the first start can show a blue key screen.
- The image is not signed, so updates rely on the security of the GitHub account and HTTPS.
- Changes made to a VS Code profile can turn telemetry back on.
- The live session still shows some Bazzite branding. The installed system uses Ember's.
- Removed base packages do not make the download smaller, because they remain in the base image's layers.
- The ISO build uses a fixed Bazzite installer revision. It may need updating when Bazzite moves to a new Fedora release.
