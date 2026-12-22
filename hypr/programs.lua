-------------------
---- AUTOSTART ----
-------------------

--
hl.on("hyprland.start", function()
  hl.exec_cmd("dbus-update-activation-environment --systemd XDG_DATA_DIRS XDG_CURRENT_DESKTOP")
  hl.exec_cmd("steam")
  hl.exec_cmd("wezterm")
  hl.exec_cmd("nm-applet")
  hl.exec_cmd("blueman-applet")
  hl.exec_cmd("linux-wallpaperengine --silent --disable-mouse --disable-parallax --screen-root DP-1 --bg 2877535436")
  hl.exec_cmd("linux-wallpaperengine --silent --disable-mouse --disable-parallax --screen-root DP-2 --bg 2758227405")
  hl.exec_cmd("linux-wallpaperengine --silent --disable-mouse --disable-parallax --screen-root HDMI-A-1 --bg 3676487777")
  --hl.exec_cmd("hyprctl setcursor DJ-FOX-C 12")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("wl-paste --watch cliphist store")
  hl.exec_cmd("hypridle")
  hl.exec_cmd('qs')
  hl.exec_cmd("vicinae server")
  hl.exec_cmd("gtk-launch helium")
  hl.exec_cmd("cachyos-pi")
  hl.exec_cmd([[
      systemd-run --user --collect \
          --unit=easyeffects \
          -E WAYLAND_DISPLAY \
          -E DISPLAY \
          -E XDG_CURRENT_DESKTOP \
          -E QT_QPA_PLATFORMTHEME \
          -p Restart=on-failure \
          -p RestartSec=3s \
          -p StartLimitIntervalSec=60s \
          -p StartLimitBurst=5 \
          -p 'ExecStopPost=-:/bin/sh -c "if [ \"$SERVICE_RESULT\" != success ]; then /usr/bin/notify-send -a EasyEffects -i com.github.wwmm.easyeffects -u normal \"EasyEffects crashed\" \"Failure: $SERVICE_RESULT\"; fi"' \
          /usr/bin/easyeffects
  ]])
end)
