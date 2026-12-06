-- HYPR SIMPLE - RED GRAPHITE
-- Native Hyprland Lua configuration for 0.55+
-- Palette: graphite #0B111C, red #E6001A, dark red #650D1A

local terminal = "kitty"
local fileManager = "thunar"
local launcher = "wofi --show drun"
local mod = "SUPER"

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(e6001aff)", "rgba(650d1aff)" }, angle = 45 },
            inactive_border = "rgba(343b49cc)",
        },
        layout = "dwindle",
        allow_tearing = false,
        resize_on_border = true,
    },
    input = {
        kb_layout = "us,ru,ua",
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1,
        sensitivity = 0,
        accel_profile = "adaptive",
        repeat_rate = 40,
        repeat_delay = 300,
        touchpad = {
            natural_scroll = true,
            disable_while_typing = true,
        },
    },
    decoration = {
        rounding = 12,
        rounding_power = 2,
        active_opacity = 0.98,
        inactive_opacity = 0.94,
        shadow = {
            enabled = true,
            range = 14,
            render_power = 3,
            color = "rgba(00000066)",
        },
        blur = {
            enabled = true,
            size = 5,
            passes = 1,
            vibrancy = 0.08,
        },
    },
    dwindle = {
        preserve_split = true,
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        focus_on_activate = true,
    },
})

hl.curve("redGraphite", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.curve("redGraphiteFast", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "redGraphite" })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "redGraphite" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "redGraphite", style = "popin 88%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "redGraphiteFast", style = "popin 82%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 4, bezier = "redGraphite" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 3, bezier = "redGraphiteFast" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "redGraphite" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "redGraphite", style = "slide" })

local function bind(keys, command)
    hl.bind(keys, hl.dsp.exec_cmd(command))
end

bind(mod .. " + RETURN", terminal)
bind(mod .. " + E", fileManager)
bind(mod .. " + D", launcher)
bind(mod .. " + M", "~/.local/bin/hypr-simple-window-menu")
bind(mod .. " + SHIFT + C", "~/.local/bin/hypr-simple-calendar")
bind(mod .. " + Q", "hyprctl dispatch killactive")
bind(mod .. " + V", "hyprctl dispatch togglefloating")
bind(mod .. " + F", "hyprctl dispatch fullscreen")
bind(mod .. " + P", "hyprctl dispatch pseudo")
bind(mod .. " + J", "hyprctl dispatch togglesplit")
bind(mod .. " + L", "hyprlock")
bind(mod .. " + B", "swaync-client -t")
bind(mod .. " + SHIFT + E", "bash ~/.config/hypr/power-menu.sh")
bind(mod .. " + SHIFT + S", "grim -g \"$(slurp)\" - | wl-copy")
bind("PRINT", "grim - | wl-copy")

bind("XF86AudioRaiseVolume", "wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+")
bind("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
bind("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
bind("XF86MonBrightnessUp", "brightnessctl set 5%+")
bind("XF86MonBrightnessDown", "brightnessctl set 5%-")

bind(mod .. " + LEFT", "hyprctl dispatch movefocus l")
bind(mod .. " + RIGHT", "hyprctl dispatch movefocus r")
bind(mod .. " + UP", "hyprctl dispatch movefocus u")
bind(mod .. " + DOWN", "hyprctl dispatch movefocus d")
bind(mod .. " + SHIFT + LEFT", "hyprctl dispatch movewindow l")
bind(mod .. " + SHIFT + RIGHT", "hyprctl dispatch movewindow r")
bind(mod .. " + SHIFT + UP", "hyprctl dispatch movewindow u")
bind(mod .. " + SHIFT + DOWN", "hyprctl dispatch movewindow d")

for i = 1, 9 do
    bind(mod .. " + " .. i, "hyprctl dispatch workspace " .. i)
    bind(mod .. " + SHIFT + " .. i, "hyprctl dispatch movetoworkspace " .. i)
end
bind(mod .. " + 0", "hyprctl dispatch workspace 10")
bind(mod .. " + SHIFT + 0", "hyprctl dispatch movetoworkspace 10")

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("waybar")
    hl.exec_cmd("waybar --config ~/.config/waybar/dock.json --style ~/.config/waybar/dock.css")
    hl.exec_cmd("swaync")
    hl.exec_cmd("~/.local/bin/hypr-simple-wallpaper")
    hl.exec_cmd("hypridle")
end)
