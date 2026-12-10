#!/usr/bin/env bash
# Shared Fedora packages for fresh installs and updates.
PACKAGES=(
    # Hyprland and Wayland
    hyprland hyprland-devel hyprland-guiutils qt5-qtwayland qt6-qtwayland
    xdg-desktop-portal xdg-desktop-portal-hyprland gnome-keyring sddm
    # Desktop applications and services
    cups system-config-printer foot wofi dunst libnotify
    pipewire pipewire-pulseaudio wireplumber grim slurp wl-clipboard
    polkit hyprpolkitagent hyprlock hypridle
    NetworkManager-wifi network-manager-applet iwlwifi-mvm-firmware linux-firmware wireguard-tools
    firefox nautilus gvfs gvfs-mtp gvfs-smb samba-client file-roller loupe
    gparted blueman gnome-calculator seafile-client syncthing xdg-user-dirs
    # Theme, fonts and wallpaper
    jetbrains-mono-fonts fontawesome-6-free-fonts fontawesome-6-brands-fonts
    google-noto-color-emoji-fonts papirus-icon-theme adwaita-cursor-theme
    awww waypaper python3-imageio python3-screeninfo python3-platformdirs
    # Monique, source builds and Flatpak
    python3 python3-pip python3-gobject gtk4 libadwaita
    rust cargo dbus-devel libadwaita-devel
    meson ninja-build vala valadoc golang npm cmake gcc-c++ gjs gjs-devel
    gobject-introspection-devel gtk4-devel gtk4-layer-shell-devel
    glib2-devel json-glib-devel gdk-pixbuf2-devel wayland-protocols-devel
    flatpak
)
