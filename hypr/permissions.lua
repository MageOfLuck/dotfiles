-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

hl.config({
  ecosystem = {
    enforce_permissions = true,
  },
})

-- Screenshots
hl.permission({
    binary = "/usr/bin/grim",
    type = "screencopy",
    mode = "allow",
})

-- Hyprlock background
hl.permission({
    binary = "/usr/bin/hyprlock",
    type = "screencopy",
    mode = "allow",
})

-- Screensharing (Discord, OBS, browsers, etc.)
hl.permission({
    binary = "/usr/lib/xdg-desktop-portal-hyprland",
    type = "screencopy",
    mode = "allow",
})

-- Cursor capture for screensharing
hl.permission({
    binary = "/usr/lib/xdg-desktop-portal-hyprland",
    type = "cursorpos",
    mode = "allow",
})

-- Teams for Linux, pretty sure this is redundant no I don't want to find out
hl.permission({
    binary = "/opt/teams-for-linux/teams-for-linux",
    type = "screencopy",
    mode = "allow",
})

-- Hyprland plugins
hl.permission({
    binary = ".*",
    type = "plugin",
    mode = "ask",
})

-- Physical and virtual keyboards
hl.permission({
    binary = ".*",
    type = "keyboard",
    mode = "allow",
})

-- Global input capture
hl.permission({
    binary = ".*",
    type = "input-capture",
    mode = "ask",
})