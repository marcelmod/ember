#!/usr/bin/env bash
set -euxo pipefail

: "${IMAGE_OWNER:?}"
IMAGE_NAME=ember-nvidia

KERNEL="$(rpm -q --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core)"
NVIDIA_VERSION="$(modinfo -k "$KERNEL" -F version nvidia)"
if [[ "$NVIDIA_VERSION" != 580.* ]]; then
    echo "Expected the NVIDIA 580 driver, found $NVIDIA_VERSION" >&2
    exit 1
fi

dnf5 -y remove --no-autoremove \
    bazzite-portal \
    krunner-yafti \
    cockpit-networkmanager \
    cockpit-podman \
    cockpit-system \
    cockpit-files \
    cockpit-storaged \
    tailscale \
    webapp-manager \
    krdc \
    fw-fanctrl \
    framework-system

cat > /etc/yum.repos.d/vscode.repo <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF

dnf5 -y install --allowerasing \
    code \
    gamemode \
    git \
    java-25-openjdk-devel \
    kate \
    nodejs26 \
    nodejs26-bin \
    nodejs26-npm \
    nodejs26-npm-bin \
    plymouth-plugin-label \
    plymouth-plugin-script \
    python3 \
    python3-pip \
    wine

rm /etc/yum.repos.d/vscode.repo

dnf5 -y install --setopt=install_weak_deps=False \
    ImageMagick \
    adw-gtk3-theme \
    alsa-utils \
    bc \
    brightnessctl \
    cava \
    ddcutil \
    fastfetch \
    fd-find \
    ffmpegthumbnailer \
    grim \
    inotify-tools \
    jetbrains-mono-fonts-all \
    kitty \
    libnotify \
    mpv-libs \
    pamixer \
    playerctl \
    poppler-utils \
    pulseaudio-utils \
    python3-jeepney \
    python3-pillow \
    python3-websockets \
    ripgrep \
    slurp \
    socat \
    tesseract \
    tesseract-langpack-eng \
    wf-recorder \
    wl-clipboard \
    wlsunset \
    xdg-desktop-portal-gtk \
    xdg-desktop-portal-wlr \
    zbar \
    zenity

cp -a /ctx/system_files/. /
mkdir -p /etc/monolith/wallpapers
cp /usr/share/wallpapers/Ember/contents/images/1920x1080.png /etc/monolith/wallpapers/ember.png
cp /usr/share/ublue-os/motd/template.md /usr/share/ublue-os/motd/template.sv.md

rm -f \
    /etc/profile.d/verify_motd.sh \
    /etc/skel/.config/autostart/bazzite-portal.desktop \
    /etc/skel/.config/autostart/steam.desktop \
    /etc/xdg/autostart/bazzite-announcement.desktop

systemctl mask rpm-ostree-countme.timer rpm-ostree-countme.service
find /etc/yum.repos.d -name '*.repo' -exec sed -i 's/^countme=.*/countme=0/' {} +
mkdir -p /etc/homebrew
echo 'HOMEBREW_NO_ANALYTICS=1' >> /etc/homebrew/brew.env

sed -i \
    -e 's/^NAME=.*/NAME="Ember"/' \
    -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Ember"/' \
    -e 's/^ID=.*/ID=ember/' \
    -e 's/^ID_LIKE=.*/ID_LIKE="bazzite fedora"/' \
    -e 's/^LOGO=.*/LOGO=ember-logo/' \
    -e 's/^DEFAULT_HOSTNAME=.*/DEFAULT_HOSTNAME="ember"/' \
    -e "s|^HOME_URL=.*|HOME_URL=\"https://github.com/${IMAGE_OWNER}/ember\"|" \
    -e "s|^DOCUMENTATION_URL=.*|DOCUMENTATION_URL=\"https://github.com/${IMAGE_OWNER}/ember\"|" \
    -e "s|^SUPPORT_URL=.*|SUPPORT_URL=\"https://github.com/${IMAGE_OWNER}/ember/issues\"|" \
    -e "s|^BUG_REPORT_URL=.*|BUG_REPORT_URL=\"https://github.com/${IMAGE_OWNER}/ember/issues\"|" \
    -e "s/^VARIANT_ID=.*/VARIANT_ID=${IMAGE_NAME}/" \
    -e 's/^BOOTLOADER_NAME="Bazzite/BOOTLOADER_NAME="Ember/' \
    /usr/lib/os-release
echo "Ember release $(rpm -E %fedora)" > /etc/system-release

IMAGE_INFO=/usr/share/ublue-os/image-info.json
jq --arg name "$IMAGE_NAME" --arg owner "$IMAGE_OWNER" \
    '."image-name" = $name
    | ."image-vendor" = $owner
    | ."image-ref" = "ostree-unverified-registry:ghcr.io/\($owner)/\($name)"
    | ."image-tag" = "latest"' "$IMAGE_INFO" > /tmp/image-info.json
cat /tmp/image-info.json > "$IMAGE_INFO"

for file in /etc/xdg/kdeglobals /usr/share/kde-settings/kde-profile/default/xdg/kdeglobals; do
    kwriteconfig6 --file "$file" --group KDE --key LookAndFeelPackage org.kde.breezedark.desktop
    kwriteconfig6 --file "$file" --group General --key ColorScheme BreezeDark
    kwriteconfig6 --file "$file" --group Icons --key Theme breeze-dark
    echo >> "$file"
    awk '/^\[/ { keep = /^\[Color(s|Effects):/ } keep' /usr/share/color-schemes/BreezeDark.colors >> "$file"
done

KWINRC=/usr/share/kde-settings/kde-profile/default/xdg/kwinrc
sed -i -e '/^InputMethod/d' -e 's/^VirtualKeyboardEnabled=.*/VirtualKeyboardEnabled=false/' "$KWINRC"
grep -q '^VirtualKeyboardEnabled=false' "$KWINRC"

LAYOUT=/usr/share/plasma/layout-templates/org.kde.plasma.desktop.defaultPanel/contents/layout.js
sed -i 's/applications:io.github.ublue_os.yafti_gtk.desktop/applications:com.microsoft.VSCode.desktop/' \
    "$LAYOUT" \
    /usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/bazzite-pins.js
sed -i 's/io.github.ublue_os.yafti_gtk.desktop/com.microsoft.VSCode.desktop/' \
    /usr/share/kde-settings/kde-profile/default/xdg/kicker-extra-favoritesrc
cat /ctx/build_files/layout.js >> "$LAYOUT"
gtk-update-icon-cache --force /usr/share/icons/hicolor

sed -i 's/^force_drivers/add_drivers/' /usr/lib/dracut/dracut.conf.d/80-vfio.conf /usr/lib/dracut/dracut.conf.d/99-nvidia.conf
echo 'force_drivers+=" nvidia_drm "' >> /usr/lib/dracut/dracut.conf.d/99-nvidia.conf

mkdir -p "$(realpath -m /root)"
DRACUT_NO_XATTR=1 dracut --no-hostonly --kver "$KERNEL" --reproducible --add fido2 \
    -f "/usr/lib/modules/$KERNEL/initramfs.img"
chmod 0600 "/usr/lib/modules/$KERNEL/initramfs.img"
lsinitrd "/usr/lib/modules/$KERNEL/initramfs.img" > /tmp/initramfs.txt
for file in ostree-prepare-root plymouth/script.so themes/ember/ember.script themes/ember/frame-47.png; do
    grep -F "$file" /tmp/initramfs.txt
done

rpm -q code dolphin gamemode git java-25-openjdk-devel kate konsole lutris nodejs26 plasma-desktop steam terra-mangohud wine
java -version
node --version
npm --version
grep -q '^ID=ember$' /usr/lib/os-release
grep -q ember-logo /usr/share/icons/hicolor/icon-theme.cache
test -f /usr/share/applications/com.microsoft.VSCode.desktop
test -d /usr/share/themes/adw-gtk3-dark

for program in bedrock cliphist matugen monolith-bar strata wl-clip-persist wl-gammarelay-rs; do
    if ldd "/usr/bin/$program" | grep 'not found'; then
        exit 1
    fi
done
command -v Xwayland
bedrock --version
strata --version
sh -n /usr/bin/monolith
test -f /usr/share/wayland-sessions/plasma.desktop
python3 -m json.tool /etc/skel/.config/monolith/next.json
python3 -m json.tool /usr/share/ember/firefox-policies.json
desktop-file-validate \
    /usr/share/applications/monolith-settings.desktop \
    /usr/share/applications/strata.desktop

dnf5 clean all
