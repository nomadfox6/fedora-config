-- Hyprland 0.55+ configuration. Machine-specific monitor rules belong in monitors.lua.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
local monitor_config = os.getenv("HOME") .. "/.config/hypr/monitors.lua"
local monitor_file = io.open(monitor_config, "r")
if monitor_file then
    monitor_file:close()
    dofile(monitor_config)
end

hl.env("WLR_NO_HARDWARE_CURSORS", "1")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("SSH_AUTH_SOCK", "/run/user/1000/keyring/ssh")
hl.env("GI_TYPELIB_PATH", "/usr/local/lib64/girepository-1.0:/usr/lib64/girepository-1.0")
hl.env("LD_LIBRARY_PATH", "/usr/local/lib64:/usr/lib64")

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user start hyprpolkitagent.service")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets,pkcs11")
    hl.exec_cmd("dbus-update-activation-environment --systemd SSH_AUTH_SOCK")
    hl.exec_cmd("dunst")
    hl.exec_cmd("ags run ~/.config/ags/app.tsx")
    hl.exec_cmd("pgrep -x nm-applet >/dev/null || nm-applet --indicator")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("cursor-clip-daemon")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("waypaper --restore")
    hl.exec_cmd("bash ~/.config/hypr/battery-notify.sh")
end)

hl.config({
    input = {
        kb_layout = "us", follow_mouse = 1, sensitivity = 0,
        touchpad = { natural_scroll = false },
    },
    general = {
        gaps_in = 4, gaps_out = 8, border_size = 2, layout = "dwindle",
        col = {
            active_border = { colors = { "rgba(88c0d0ff)", "rgba(81a1c1ff)" }, angle = 45 },
            inactive_border = "rgba(3b4252ff)",
        },
    },
    decoration = { rounding = 6, blur = { enabled = true, size = 4, passes = 2 } },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "default" })

local function command(key, cmd, options)
    hl.bind(key, hl.dsp.exec_cmd(cmd), options)
end

command("SUPER + T", "foot")
command("SUPER + Return", "foot")
command("SUPER + W", "firefox")
command("SUPER + F", "nautilus")
command("SUPER + L", "hyprlock")
command("SUPER + apostrophe", "wofi --show drun")
command("XF86Favorites", "wofi --show drun")
hl.bind("SUPER + Tab", hl.dsp.focus({ workspace = "previous" }))
command("SUPER + grave", "ags toggle my-panel")
command("SUPER + SHIFT + P", [[bash -lc 'pgrep -a gjs | grep ags | awk '\''{print $1}'\'' | xargs -r kill 2>/dev/null; sleep 0.5; ags run ~/.config/ags/app.tsx > /tmp/ags.log 2>&1 &']])
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + Space", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + SHIFT + R", hl.dsp.reload_config())
command("Print", "grim - | flatpak run be.alexandervanhee.gradia")
command("SUPER + V", "cursor-clip-toggle")
hl.bind("SUPER + SHIFT + V", hl.dsp.layout("preselect r"))
hl.bind("SUPER + H", hl.dsp.layout("preselect d"))

for _, direction in ipairs({ "left", "right", "up", "down" }) do
    hl.bind("SUPER + " .. direction, hl.dsp.window.move({ direction = direction }))
end
for i = 1, 10 do
    local key = tostring(i % 10)
    hl.bind("SUPER + " .. key, function()
        hl.dispatch(hl.dsp.focus({ workspace = i }))
        hl.exec_cmd("notify-send -t 1500 -h string:x-dunst-stack-tag:workspace 'Workspace " .. i .. "' ''")
    end)
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = true }))
end
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

local repeat_locked = { locked = true, repeating = true }
command("XF86AudioRaiseVolume", [[wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ && notify-send -t 1500 -h string:x-dunst-stack-tag:osd -h int:value:$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}') "Volume" ""]], repeat_locked)
command("XF86AudioLowerVolume", [[wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && notify-send -t 1500 -h string:x-dunst-stack-tag:osd -h int:value:$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}') "Volume" ""]], repeat_locked)
command("XF86AudioMute", [[wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && notify-send -t 1500 -h string:x-dunst-stack-tag:osd "Volume" "$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q MUTED && echo Muted || echo Unmuted)"]], { locked = true })
command("XF86MonBrightnessUp", [[brightnessctl set 5%+ && notify-send -t 1500 -h string:x-dunst-stack-tag:osd_brightness -h int:value:$(brightnessctl -m | cut -d, -f4 | tr -d '%') "Brightness" ""]], repeat_locked)
command("XF86MonBrightnessDown", [[brightnessctl set 5%- && notify-send -t 1500 -h string:x-dunst-stack-tag:osd_brightness -h int:value:$(brightnessctl -m | cut -d, -f4 | tr -d '%') "Brightness" ""]], repeat_locked)
