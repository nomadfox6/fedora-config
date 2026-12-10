# Agent guide

## Project

This repository configures a Nord-themed Fedora 44 or later desktop using Hyprland, AGS v3/GTK4, Astal, SDDM, Dunst and Wofi. Check that the `lionheartp/Hyprland` COPR supports the target Fedora release. Keep changes consistent with the existing configuration and avoid modifying unrelated personal settings.

## Where to make changes

- `config/ags/app.tsx` and `config/ags/style.css`: panel, tray, workspace overview, notifications and settings. The files linked under `~/.config/ags/` point into this repository.
- `config/hypr/hyprland.lua`: Hyprland 0.55+ keybindings, environment and session autostart; `hyprland.conf` is the legacy configuration. `hypridle.conf`, `hyprlock.conf` and `battery-notify.sh` are alongside them.
- `~/.config/hypr/monitors.lua` and `monitors.conf` are machine-specific, not tracked, and may be managed by Monique. Preserve them.
- `fresh_install.sh`: root-run Fedora package installation and initial system setup. `packages.sh`: shared RPM list for fresh installs and `update.sh`. `install.sh`: user-run configuration symlink setup. `install_personal.sh`: optional personal apps. `build-ags.sh`: separate AGS/Astal build script.
- `sddm-nordic/`: SDDM theme. Other desktop configuration lives under `config/`.

Check symlink targets and `git status` before editing. Changes in linked configuration files affect the live user's configuration. `fresh_install.sh` performs system-wide installs, clones, builds and service changes; don't run it just to validate a small edit. `update.sh` pulls from Git and restarts services, so inspect it before using it as a reload shortcut.

## AGS and Hyprland

- Hyprland starts the panel with `ags run ~/.config/ags/app.tsx`. Super+grave toggles `my-panel`; Super+Shift+P restarts AGS. Reload AGS after panel changes when appropriate, and check its startup log for errors. Visually test interface changes with the user; successful startup alone does not confirm layout or interaction.
- The workspace overview is implemented by `WorkspaceOverview` and `WorkspaceCard` in `app.tsx`, with `.ws-*` styling in `style.css`. It shows populated workspaces and includes tiled and floating clients. Preview geometry is normalized to client bounds to hide outer gaps; titles are centered. Monitor geometry is cached asynchronously from `hyprctl monitors -j`. Use `hyprctl -j clients` and `hyprctl -j monitors` to investigate geometry issues.
- GTK CSS is not browser CSS; for example, `text-align` is unsupported here. Check AGS logs after style changes. `Gtk.Widget` size requests are minimums, not guaranteed maximums.
- Tray popovers use GTK styling in `style.css`; test menu readability as well as hover and submenu states when changing them.
- PolicyKit has a system authorization service and a separate graphical authentication agent. Hyprland starts `hyprpolkitagent.service` as a user service; inspect it with `systemctl --user status hyprpolkitagent.service`. On this Fedora installation its executable is `/usr/libexec/hyprpolkitagent`. Check the package's installed paths rather than assuming them.
- Hyprland `exec-once` entries run at session startup; `hyprctl reload` does not restart them. Start or restart a changed user service separately when needed.
- AstalHyprland has an [open issue](https://github.com/Aylur/astal/issues/492) with named and special workspaces on Hyprland 0.57; numbered workspaces were tested on Fedora 45.

## Validation and workflow

- For shell changes, run `bash -n` on the changed scripts. For package additions, verify names with `dnf5 info <package>` against the intended Fedora repositories.
- For AGS changes in an active graphical session, restart using the explicit config path, capture logs, and inspect them for GJS/CSS errors. Ask the user to verify visual changes where needed.
- Use `git diff --check` and inspect the diff. Preserve existing uncommitted changes. Commit or push only when the user explicitly requests it.
