-- Every machine's monitors go in this one file: Hyprland skips lines for
-- monitors that aren't connected. Match one by output = "desc:<description>",
-- the description from `hyprctl monitors`, so it works whatever port it's on.

-- Anything not listed: its preferred mode, placed automatically
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
