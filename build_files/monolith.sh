#!/usr/bin/env bash
set -euxo pipefail

COMMIT=f841921ebc57a26c96892d6b9fe757a93a9a3592
SRC=/src/monolith
OUT=/out
DATA=$OUT/usr/share/monolith

dnf -y install --setopt=install_weak_deps=False \
    cargo \
    gcc \
    git-core \
    golang \
    libdisplay-info-devel \
    libdrm-devel \
    libinput-devel \
    libseat-devel \
    libxkbcommon-devel \
    mesa-libEGL-devel \
    mesa-libgbm-devel \
    pam-devel \
    pixman-devel \
    pkgconf-pkg-config \
    rust \
    systemd-devel \
    wayland-devel

mkdir -p "$SRC"
git -C "$SRC" init -q
git -C "$SRC" fetch -q --depth 1 https://github.com/apolloKapa/monolith "$COMMIT"
git -C "$SRC" checkout -q FETCH_HEAD
test "$(git -C "$SRC" rev-parse HEAD)" = "$COMMIT"

sed -i 's|^packaged() { case "$here" in /nix/store/\*)|packaged() { case "$here" in /usr/share/monolith)|' "$SRC/monolith/bin/monolith"
grep -q '^packaged() { case "$here" in /usr/share/monolith)' "$SRC/monolith/bin/monolith"
for file in helper.rs updates.rs; do
    sed -i 's|starts_with("/nix/store")|starts_with("/usr/share/monolith")|' "$SRC/monolith/native/bar/src/$file"
    grep -q 'starts_with("/usr/share/monolith")' "$SRC/monolith/native/bar/src/$file"
done

mkdir -p "$OUT/usr/bin"
export CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=true

build_native() {
    cd "$SRC/monolith/native/$1"
    cargo build --release --locked
    install -m 755 "target/release/$2" "$OUT/usr/bin/$2"
}

build_shell() {
    build_native bar monolith-bar
    cargo install --locked --root /tools matugen@4.2.0
    cargo install --locked --root /tools wl-gammarelay-rs@0.3.2
    cargo install --locked --root /tools --git https://github.com/Linus789/wl-clip-persist.git \
        --rev e26fde01c13922e3a65049dafb7d5adfbc52626e wl-clip-persist
    GOBIN=/tools/bin go install go.senan.xyz/cliphist@v0.7.0
    install -m 755 /tools/bin/* "$OUT/usr/bin/"
}

build_desktop() {
    build_native bedrock bedrock
    build_native strata strata
}

build_shell &
SHELL_PID=$!
build_desktop &
DESKTOP_PID=$!
wait "$SHELL_PID"
wait "$DESKTOP_PID"

mkdir -p "$DATA" "$OUT/usr/share/fonts/monolith" "$OUT/usr/share/icons" \
    "$OUT/usr/share/applications" "$OUT/usr/share/licenses/monolith"
cp -r "$SRC/monolith/shell" "$SRC/monolith/bin" "$SRC/monolith/version.txt" "$SRC/install" "$SRC/config/kitty" "$DATA/"
cp "$SRC/config/niri/config/keybinds.kdl" "$DATA/install/niri-keybinds.kdl"
chmod +x "$DATA"/bin/* "$DATA"/shell/scripts/*
ln -s ../share/monolith/bin/monolith "$OUT/usr/bin/monolith"
cp "$SRC"/monolith/fonts/* "$OUT/usr/share/fonts/monolith/"
cp -r "$SRC/config/icons/." "$OUT/usr/share/icons/"
cp "$SRC/LICENSE" "$OUT/usr/share/licenses/monolith/LICENSE"
cp "$SRC/monolith/native/bedrock/LICENSE" "$OUT/usr/share/licenses/monolith/LICENSE.bedrock"
cp "$SRC/monolith/native/bedrock/LICENSE-ANVIL-MIT.txt" "$OUT/usr/share/licenses/monolith/"
echo "https://github.com/apolloKapa/monolith/tree/$COMMIT" > "$OUT/usr/share/licenses/monolith/SOURCE"

sed 's|"$HOME/.local/bin/bedrock"|/usr/bin/bedrock|g' "$SRC/monolith/native/bedrock/session/start-bedrock" > "$OUT/usr/bin/start-bedrock"
chmod 755 "$OUT/usr/bin/start-bedrock"
grep -q '/usr/bin/bedrock "$@"' "$OUT/usr/bin/start-bedrock"
if grep -qF '.local/bin/bedrock' "$OUT/usr/bin/start-bedrock"; then
    exit 1
fi

sed 's|^MimeType=.*|OnlyShowIn=Bedrock;|' "$SRC/monolith/native/strata/data/strata.desktop" > "$OUT/usr/share/applications/strata.desktop"
install -Dm644 "$SRC/monolith/native/strata/data/strata.svg" "$OUT/usr/share/icons/hicolor/scalable/apps/strata.svg"
