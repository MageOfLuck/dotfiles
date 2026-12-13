---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local secMod = "ALT"
local thirdMod = "CTRL"

-- binds for applications
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("wezterm"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("cosmic-files"))
hl.bind(secMod .. " + V", hl.dsp.exec_cmd("vscodium"))
hl.bind(secMod .. " + B", hl.dsp.exec_cmd("gtk-launch helium"))
hl.bind(secMod .. " + D", hl.dsp.exec_cmd("env -u WAYLAND_DISPLAY discord"))
hl.bind(secMod .. " + S", hl.dsp.exec_cmd("steam"))
hl.bind(secMod .. " + E", hl.dsp.exec_cmd("easyeffects"))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("vicinae toggle"))
hl.bind(thirdMod .. " + XF86Tools", hl.dsp.exec_cmd("cosmic-monitor"))

hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("lact"))
hl.bind("XF86Launch5", hl.dsp.exec_cmd("python3 ~/.local/bin/overlayed-control settings")) -- Overlayed: other option toggle-pin

--(found using wev in case I need this later)
hl.bind("XF86Tools", hl.dsp.exec_cmd("/usr/bin/euro-office-euro-office"))
hl.bind("XF86Launch6", hl.dsp.exec_cmd('qs ipc call control toggleReserve'))

--window related commands
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(secMod .. " + C", hl.dsp.window.close())
hl.bind(secMod .. "+ K", hl.dsp.window.kill({window}))
hl.bind(secMod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))

hl.bind(thirdMod .. " + " .. secMod .. " + left",  hl.dsp.window.move({ window, direction = "left", group_aware = true}))
hl.bind(thirdMod .. " + " .. secMod .. " + right", hl.dsp.window.move({ window, direction = "right", group_aware = true}))
hl.bind(thirdMod .. " + " .. secMod .. " + up",    hl.dsp.window.move({ window, direction = "up", group_aware = true}))
hl.bind(thirdMod .. " + " .. secMod .. " + down",  hl.dsp.window.move({ window, direction = "down", group_aware = true}))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Side-button drag/resize
hl.bind("mouse:275", hl.dsp.window.drag(),   { mouse = true })
hl.bind("mouse:276", hl.dsp.window.resize(), { mouse = true })

--useful commands
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + Shift_l", hl.dsp.layout("togglesplit"))  -- dwindle only
hl.bind("Print", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | swappy -f -"))

--brightness commands
hl.bind("SHIFT + F1", hl.dsp.exec_cmd("brightness set 1"))
hl.bind("SHIFT + F2", hl.dsp.exec_cmd("brightness set 100"))

--loop for moving all desktops to new section
for i = 1, 3 do
    hl.bind(secMod .. " + " .. i,         hl.dsp.exec_cmd("~/.config/hypr/scripts/workspace-group.sh " .. i))
    hl.bind(mainMod .. " + " .. i, hl.dsp.exec_cmd("~/.config/hypr/scripts/workspace-group-move.sh " .. i))
end

local rivalsRule = hl.window_rule({
    name = "rivals-mode",
    match = { class = ".*" },
    opacity = "1.0 override 1.0 override 1.0 override",
    no_dim = true,
    no_blur = true,
})
rivalsRule:set_enabled(false)

hl.bind("XF86Launch7", function()
    rivalsRule:set_enabled(true)
    hl.dispatch(hl.dsp.submap("gaming"))

    hl.exec_cmd([=[
        pkill -u "$(id -u)" -f '^([^[:space:]]*/)?linux-wallpaperengine([[:space:]]|$)'
        exec hyprpaper
    ]=])
    hl.exec_cmd("notify-send 'Rivals Mode' 'ON'")
end)

hl.define_submap("gaming", function()
    hl.bind("XF86Launch7", function()
        rivalsRule:set_enabled(false)
        hl.dispatch(hl.dsp.submap("reset"))

        hl.exec_cmd([=[
            pkill -u "$(id -u)" -x hyprpaper
            exec linux-wallpaperengine --silent \
                --disable-mouse --disable-parallax \
                --screen-root DP-1 --bg 2877535436 \
                --screen-root DP-2 --bg 2758227405 \
                --screen-root HDMI-A-1 --bg 3676487777
        ]=])
        hl.exec_cmd("notify-send 'Rivals Mode' 'OFF'")
    end)

    hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
    hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
    hl.bind(secMod .. " + C", hl.dsp.window.close())

    for _, direction in ipairs({ "left", "right", "up", "down" }) do
        hl.bind(mainMod .. " + " .. direction, hl.dsp.focus({ direction = direction }))
    end
end)

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

hl.bind("SUPER + C", hl.dsp.send_shortcut({
    mods = "Ctrl+Shift",
    key = "M",
    window = [[class:^(discord|com\.discordapp\.Discord)$]],
}))

hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd(
  "hyprctl dispatch togglefloating active && hyprctl dispatch togglefloating active"
))