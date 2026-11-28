hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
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
    name  = "float-satty",
    match = { class = "^com\\.gabm\\.satty$" },

    float  = true,
    center = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Blur behind the shell's translucent windows. Every Quickshell window sets a
-- WlrLayershell.namespace starting with quickshell-, except the wallpaper.
-- ignore_alpha skips fully transparent pixels, so rounded corners stay crisp.
hl.layer_rule({
    name  = "blur-quickshell",
    match = { namespace = "^quickshell-" },

    blur         = true,
    ignore_alpha = 0.5,
})

-- fuzzel's namespace is set in fuzzel.ini; mako's is its default
hl.layer_rule({
    name  = "blur-fuzzel",
    match = { namespace = "^launcher$" },

    blur         = true,
    ignore_alpha = 0.5,
})

hl.layer_rule({
    name  = "blur-mako",
    match = { namespace = "^notifications$" },

    blur         = true,
    ignore_alpha = 0.5,
})
