-------------------
---- AUTOSTART ----
-------------------

--
hl.on("hyprland.start", function ()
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
  hl.exec_cmd("easyeffects")
  hl.exec_cmd('qs')
  hl.exec_cmd("vicinae server")
  hl.exec_cmd("gtk-launch helium")
  hl.exec_cmd("cachyos-pi")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("JAVA_HOME", "~/jdk-26.0.2.1")
hl.env("XDG_DATA_DIRS", "/usr/share:/usr/local/share:$XDG_DATA_DIRS")
hl.env("WLR_DRM_NO_ATOMIC", "0")
hl.env("MOZ_DISABLE_RDD_SANDBOX", "1")
hl.env("XDG_DATA_DIRS", os.getenv("HOME") .. "/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share")

hl.env("XCURSOR_THEME", "DJ-FOX-C")
hl.env("XCURSOR_SIZE", "12")
hl.env("HYPRCURSOR_THEME", "DJ-FOX-C")
hl.env("HYPRCURSOR_SIZE", "12")
hl.env("WLR_NO_HARDWARE_CURSORS", "1")


hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("GTK_THEME", "Dracula")
hl.env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

 --hl.config({
 --  ecosystem = {
 --    enforce_permissions = true,
 --  },
 --})

 --hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "ask")
 --hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "ask")
 --hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "ask")
 --hl.permission({ binary = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", type = "screencopy", mode = "allow" })
