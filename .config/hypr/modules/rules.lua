-- See https://wiki.hypr.land/configuring/core/rules/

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

hl.window_rule({
    -- Let Ghostty take focus when it asks to (xdg-activation). Clicking a
    -- notification Ghostty sent (e.g. the Claude hook, .claude/hooks/notify.sh)
    -- makes it present that tab; without this Hyprland only marks it urgent.
    -- Only for Ghostty, so other apps can't steal focus.
    name  = "ghostty-focus-on-activate",
    match = { class = "^com\\.mitchellh\\.ghostty$" },

    focus_on_activate = true,
})

hl.window_rule({
    -- Path of Exile 2 (Steam app 2694490, under Proton/XWayland): present
    -- frames immediately instead of waiting for vblank, to cut input lag.
    -- Only takes effect while the game is fullscreen (borderless in-game).
    name  = "poe2-tearing",
    match = { class = "^steam_app_2694490$" },

    immediate = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})
