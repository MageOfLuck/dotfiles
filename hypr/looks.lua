-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/

hl.layer_rule({
    match = { namespace = "vicinae" },
    blur = true,
    ignore_alpha = 0,
})


hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = { top = 8, right = 8, bottom = 6, left = 8 },

        border_size = 1,

        col = {
            active_border   = { colors = {"#ffffff"}, angle = 45 },
            inactive_border = "#000000",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = true,

        layout = "dwindle",
    },

    --preferences for how windows are tiled
    dwindle = {
        preserve_split = true,
        --precise_mouse_move = true,
    },

    decoration = {
        rounding       = 12,
        rounding_power = 2,
        border_part_of_window = false,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 0.72,
        dim_inactive = true,
        dim_strength = 0.15,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "0xee1a1a1a",
        },

        blur = {
            enabled = true,
            brightness = 0.9,
            contrast = 1.8,
            size = 11,
            variant = "acrylic",
            vibrancy = 0.9,
            vibrancy_darkness = 0.4,
            proportional = true,
            passes = 5,

            acrylic = {
                aberration = 0.25,
                bulb = 15,
                clarity = 0.01,
                refraction = 34,
                tint = '#1e1358b2',
            },
        },

    },
    
    render = {
        cm_auto_hdr = 0, --turns off HDR for fullscreen; looks bad ngl
        use_shader_blur_blend = true, --needs to be on for proportional value
    },

    --enables the animations lua module
    animations = {
        enabled = true,
    },
})

hl.config({
    decoration = {
        dim_special = 0.6,

        blur = {
            special = false,
        },
    },
})