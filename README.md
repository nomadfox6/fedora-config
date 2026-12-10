# fedora-config

Hyprland desktop environment on Fedora 44 or later — minimal, Nord-themed.

## Stack

| Component | Package |
|---|---|
| WM | Hyprland (lionheartp/Hyprland COPR) |
| Display Manager | SDDM (custom Nord theme) |
| Terminal | foot |
| Launcher | wofi |
| Notifications | dunst |
| Panel | AGS v3 (built from source) |
| Audio | PipeWire + WirePlumber |
| Wallpaper | awww + waypaper |
| File Manager | Nautilus |
| Bluetooth | blueman |
| Clipboard | cursor-clip |
| Display Config | Monique |
| GTK Theme | Nordic |
| Icon Theme | Papirus-Dark |
| Cursor | Adwaita |
| Font | JetBrains Mono, FontAwesome 6 |

---

## Fresh system setup

Run these in order on a minimal Fedora 44 or later install. Check that the
`lionheartp/Hyprland` COPR supports your Fedora release before installing.

**1. Clone this repo**
```bash
git clone git@gitea.internal-fish.com:nomadfox6/fedora-config.git ~/fedora-config
```

**2. Run the install script as root**

Installs all packages, builds AGS + Astal from source, enables services, and calls `install.sh` at the end to symlink configs.
```bash
sudo bash ~/fedora-config/fresh_install.sh
```

**3. Reboot**
```bash
reboot
```

SDDM will start. Log in to Hyprland.

---

## Config update workflow

All config files in `~/.config/` are symlinks into this repo. Edit them in place — changes are immediately reflected in the repo.

To update an existing installation, run as your regular user:

```bash
cd ~/fedora-config
git pull --ff-only
bash update.sh
```

The update installs the same Fedora packages as `fresh_install.sh`, builds AGS,
Astal and cursor-clip in temporary directories, installs Gradia and Monique,
and refreshes the config links. It asks before installing the SDDM theme. Package
installation and system-wide builds require sudo; log out and back in after the
update. Existing config files are backed up before they are replaced by links.

To commit and push an update:
```bash
cd ~/fedora-config
git add .
git commit -m "describe your change"
git push
```

---

## Repo layout

```
fedora-config/
├── fresh_install.sh        # Full system install (run as root)
├── fresh_install.sh.bak    # Backup of install script before last edit
├── build-ags.sh            # AGS/Astal build script (reference)
├── packages.sh             # Shared Fedora package list
├── install.sh              # Symlinks user config files
├── sddm-nordic/
│   ├── Main.qml            # SDDM greeter UI
│   ├── metadata.desktop    # SDDM theme metadata
│   └── 10-nordic.conf      # Activates theme in /etc/sddm.conf.d/
└── config/
    ├── hypr/
    │   ├── hyprland.lua    # Hyprland 0.55+ config, keybinds, autostart
    │   ├── hyprland.conf   # Legacy Hyprland config
    │   ├── hyprlock.conf   # Lock screen
    │   └── hypridle.conf   # Idle/sleep timeouts
    ├── ags/
    │   ├── app.tsx         # Panel (main, workspace switcher, settings)
    │   └── style.css       # Panel styles
    ├── foot/
    │   └── foot.ini        # Terminal — Nord theme
    ├── dunst/
    │   └── dunstrc         # Notifications — Nord theme
    ├── wofi/
    │   ├── config          # Launcher config
    │   └── style.css       # Launcher — Nord theme
    ├── gtk-3.0/
    │   └── settings.ini    # GTK3 theme settings
    └── gtk-4.0/
        └── settings.ini    # GTK4 theme settings
```

## Notes

- `~/.config/hypr/monitors.lua` and `monitors.conf` are **not tracked** — they are machine-specific and can be written by Monique. The Lua configuration loads `monitors.lua` when present; `install.sh` creates an empty legacy `monitors.conf` if missing.
- AstalHyprland has an [open compatibility issue](https://github.com/Aylur/astal/issues/492) with named and special workspaces on Hyprland 0.57. Numbered workspace display and switching were tested on Fedora 45.
- AGS v3 and Astal are built from source by `fresh_install.sh` and `update.sh`; `build-ags.sh` is a separate build helper.
- `fresh_install.sh` must be run as root (`sudo`). `install.sh` must be run as your regular user.
