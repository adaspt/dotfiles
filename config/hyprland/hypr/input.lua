hl.config({
    input = {
        -- The same layouts as GNOME (config/gnome.ini). SUPER+SHIFT+Space switches (binds.lua)
        kb_layout = "us,lt",

        numlock_by_default = true,  -- like the login screen

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = true,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
