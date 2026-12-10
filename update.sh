#!/usr/bin/env bash
# Update an existing installation. Run as the regular desktop user.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(id -u)" -eq 0 ]; then
    echo "Run update.sh as your regular user, not root." >&2
    exit 1
fi

if [ "${1:-}" != "--after-pull" ]; then
    echo "==> Pulling repository updates..."
    git -C "$REPO" pull --ff-only
    # The pull may have changed this script: run the newly pulled version.
    exec bash "$REPO/update.sh" --after-pull
fi

# Keep this list in sync with fresh_install.sh.
source "$REPO/packages.sh"
echo "==> Installing Fedora packages (sudo required)..."
sudo dnf5 copr enable lionheartp/Hyprland -y
sudo dnf5 install -y "${PACKAGES[@]}"

# Build in temporary checkouts so existing ~/astal, ~/ags and ~/cursor-clip
# directories, including any local changes, are left intact.
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT
export PKG_CONFIG_PATH="/usr/local/lib64/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

echo "==> Building appmenu-glib-translator..."
sudo bash "$REPO/build-appmenu.sh"

echo "==> Building Astal..."
git clone https://github.com/aylur/astal.git "$BUILD_DIR/astal"
for component in astal/io astal/gtk4 tray hyprland battery; do
    meson setup "$BUILD_DIR/astal/lib/$component/build" "$BUILD_DIR/astal/lib/$component"
    meson compile -C "$BUILD_DIR/astal/lib/$component/build"
    sudo meson install -C "$BUILD_DIR/astal/lib/$component/build"
done

echo "==> Building AGS..."
git clone https://github.com/aylur/ags.git "$BUILD_DIR/ags"
npm --prefix "$BUILD_DIR/ags" install
meson setup "$BUILD_DIR/ags/build" "$BUILD_DIR/ags"
meson compile -C "$BUILD_DIR/ags/build"
sudo meson install -C "$BUILD_DIR/ags/build"

echo "==> Installing Gradia from Flathub..."
sudo flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
sudo flatpak install --system -y --or-update flathub be.alexandervanhee.gradia

echo "==> Building cursor-clip..."
git clone https://github.com/Sirulex/cursor-clip "$BUILD_DIR/cursor-clip"
cargo build --release --manifest-path "$BUILD_DIR/cursor-clip/Cargo.toml"
mkdir -p "$HOME/.local/bin"
install -m 755 "$BUILD_DIR/cursor-clip/target/release/cursor-clip-daemon" \
    "$BUILD_DIR/cursor-clip/target/release/cursor-clip-toggle" "$HOME/.local/bin/"

echo "==> Installing Monique..."
python3 -m pip install --user --upgrade monique

if [ ! -d "$HOME/.local/share/themes/Nordic" ]; then
    echo "==> Installing Nordic GTK theme..."
    curl -fL --retry 3 "https://github.com/EliverLara/Nordic/releases/latest/download/Nordic.tar.xz" -o "$BUILD_DIR/Nordic.tar.xz"
    mkdir -p "$HOME/.local/share/themes"
    tar -xf "$BUILD_DIR/Nordic.tar.xz" -C "$HOME/.local/share/themes/"
fi

echo "==> Refreshing config links..."
bash "$REPO/install.sh"

echo
read -r -p "Update and enable the Nordic SDDM theme? [y/N] " update_sddm || update_sddm=""
case "$update_sddm" in
    [yY]|[yY][eE][sS])
        echo "==> Installing SDDM theme (sudo required)..."
        sudo install -d /usr/share/sddm/themes/nordic /etc/sddm.conf.d
        sudo install -m 644 "$REPO/sddm-nordic/Main.qml" "$REPO/sddm-nordic/metadata.desktop" /usr/share/sddm/themes/nordic/
        sudo install -m 644 "$REPO/sddm-nordic/10-nordic.conf" /etc/sddm.conf.d/
        echo "SDDM theme updated; it will be used the next time SDDM starts."
        ;;
    *) echo "SDDM theme left unchanged." ;;
esac

echo
echo "Update complete. Log out and back in to start the updated desktop."
