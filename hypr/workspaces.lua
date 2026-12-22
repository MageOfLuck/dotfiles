-------------------------
---- WORKSPACE GROUPS ----
-------------------------

--main monitor
hl.workspace_rule({ workspace = "1", monitor = "DP-1",     persistent = true })
hl.workspace_rule({ workspace = "2", monitor = "DP-1",     persistent = true })
hl.workspace_rule({ workspace = "3", monitor = "DP-1",     persistent = true })

--side monitors
hl.workspace_rule({ workspace = "4", monitor = "HDMI-A-1", persistent = true })
hl.workspace_rule({ workspace = "5", monitor = "HDMI-A-1", persistent = true })
hl.workspace_rule({ workspace = "6", monitor = "HDMI-A-1", persistent = true })

hl.workspace_rule({ workspace = "7", monitor = "DP-2",     persistent = true })
hl.workspace_rule({ workspace = "8", monitor = "DP-2",     persistent = true })
hl.workspace_rule({ workspace = "9", monitor = "DP-2",     persistent = true })

--Huion Tablet
hl.workspace_rule({workspace = "10", monitor = "HDMI-A-2"})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule

-----------------------
----- SCRATCHPADS -----
-----------------------

local scratchpadScale = 0.95

local screens = {
    ["DP-1"]     = {2560, 1440},
    ["HDMI-A-1"] = {1920, 1080},
    ["DP-2"]     = {1920, 1080},
    ["HDMI-A-2"] = {2560, 1440},
}

for output, size in pairs(screens) do
    local margin = (1 - scratchpadScale) / 2

    local x = math.floor(size[1] * margin + 0.5)
    local y = math.floor(size[2] * margin + 0.5)

    hl.workspace_rule({
        workspace = "s[true] m[" .. output .. "]",

        gaps_out = {
            top    = y,
            right  = x,
            bottom = y,
            left   = x,
        },
    })
end