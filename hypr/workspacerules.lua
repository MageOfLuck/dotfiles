--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Applications that are normally used together i.e. productivity
local inactiveOpacity = hl.window_rule({
    name = "Inactive Opacity Alternative",
    match = {
        class = "helium|codium|com.system76.CosmicFiles|ONLYOFFICE|Chatgpt",
    },
    opacity = "1.0 override 0.85 override 1.0 override",
    no_dim = true,
})

-- WezTerm handles its own opacity.
local weztermOpacity = hl.window_rule({
    name = "Inactive Opacity Exceptions",
    match = {
        class = "org.wezfurlong.wezterm",
    },
    opacity = "1.0 override 1.0 override 1.0 override",
})

local function updateOpacityRules(submap)
    local enabled = submap ~= "gaming"
    inactiveOpacity:set_enabled(enabled)
    weztermOpacity:set_enabled(enabled)
end

hl.on("keybinds.submap", updateOpacityRules)
updateOpacityRules(hl.get_current_submap())

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})