-----------------------
----- SCRATCHPADS -----
-----------------------

local term = "wezterm start --always-new-process --class "

-- Format: { keybind, workspace, { command, class, ... } }
local pads = {
    {"SUPER + Z", "sp-term",
        {term .. "ScratchTerm", "scratchterm"}},

    {"SUPER + A", "sp-audio",
        {"easyeffects", "com.github.wwmm.easyeffects", "easyeffects"},
        {"pavucontrol", "org.pulseaudio.pavucontrol", "pavucontrol"}},

    {"SUPER + D", "sp-discord",
        {"discord", "discord", "com.discordapp.discord"}},

    {"SUPER + N", "sp-notes",
        {term .. 'ScratchNotes -- nano "$HOME/Notes.md"', "scratchnotes"}},

    {"SUPER + F", "sp-files",
        {"cosmic-files", "com.system76.cosmicfiles", "cosmic-files"}},

    {"XF86Tools", "sp-dots",
        {"vscodium", "codium", "vscodium"},
        {"github-desktop", "github-desktop", "github desktop"},
    },
    {"XF86Launch5", "sp-monitor",
        {"coolercontrol", "org.coolercontrol.coolercontrol", "coolercontrol"},
        {"cosmic-monitor", "com.system76.cosmicmonitor", "cosmic-monitor"}},
}

-----------------------
---- WINDOW MATCHING --
-----------------------

local function matches(w, app)
    for i = 2, #app do
        if w.class:lower() == app[i] or w.initial_class:lower() == app[i] then
            return true
        end
    end
end

local function find(app, target)
    local best

    for _, w in ipairs(hl.get_windows()) do
        local ws = w.workspace

        if w.mapped and ws and matches(w, app) then
            if ws.name == target then
                return w
            end

            if not ws.special and not w.pinned and not w.hidden and
                (not best or w.focus_history_id < best.focus_history_id) then
                best = w
            end
        end
    end

    return best
end

local function move(w, target)
    hl.dispatch(hl.dsp.window.move({
        window = w,
        workspace = target,
        follow = false,
    }))
end

-----------------------
--- SCRATCHPAD LOGIC --
-----------------------

local pending = {}

local function toggle(pad)
    local name = pad[2]
    local target = "special:" .. name

    local function flip()
        hl.dispatch(hl.dsp.workspace.toggle_special(name))
    end

    local active = hl.get_active_special_workspace()

    if active and active.name == target then
        pending[name] = nil
        flip()
        return
    end

    if pending[name] then return end

    -- Only look for windows while opening a scratchpad.
    local state = {
        tries = 0,
        shown = false,
        apps = {},
    }

    pending[name] = state

    for i = 3, #pad do
        state.apps[pad[i]] = true
    end

    local function check()
        if pending[name] ~= state then return end

        local ready = false

        for app in pairs(state.apps) do
            local w = find(app, target)

            if w then
                if w.workspace.name ~= target then
                    move(w, target)
                end

                state.apps[app] = nil
                ready = true

            elseif state.tries == 0 then
                hl.exec_cmd(app[1])
            end
        end

        if ready and not state.shown then
            local current = hl.get_active_special_workspace()

            if not current or current.name ~= target then
                flip()
            end

            state.shown = true
        end

        if not next(state.apps) then
            pending[name] = nil

        elseif state.tries >= 100 then
            pending[name] = nil

            hl.exec_cmd(
                "notify-send 'Scratchpads' 'Window not found for "
                .. name .. ". Check hyprctl clients.'"
            )

        else
            state.tries = state.tries + 1

            state.timer = hl.timer(check, {
                timeout = 200,
                type = "oneshot",
            })
        end
    end

    check()
end

-----------------------
------ KEYBINDS -------
-----------------------

for _, pad in ipairs(pads) do
    hl.bind(pad[1], function()
        toggle(pad)
    end)
end

-- Release the focused window onto the regular workspace underneath it.
hl.bind("SUPER + SHIFT + X", function()
    local w = hl.get_active_window()
    local ws = hl.get_active_workspace()

    if w and ws and w.workspace and w.workspace.name:match("^special:sp%-") then
        local name = w.workspace.name:sub(9)

        pending[name] = nil
        move(w, tostring(ws.id))

        -- Close the scratchpad if no windows remain.
        local active = hl.get_active_special_workspace()

        if active and active.name == "special:" .. name and active.windows == 0 then
            hl.dispatch(hl.dsp.workspace.toggle_special(name))
        end
    end
end)