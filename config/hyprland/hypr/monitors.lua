-- Every machine's monitors go in this one file: Hyprland skips lines for
-- monitors that aren't connected. Match one by output = "desc:<description>",
-- the description from `hyprctl monitors`, so it works whatever port it's on.
-- Positions are in scaled pixels: each one starts where the last ends, its
-- width divided by its scale.

-- Laptop, external monitors to its right: the big Dell in the middle, then the small one
hl.monitor({
    output   = "desc:China Star Optoelectronics Technology Co. Ltd MND508ZB1-1",
    mode     = "preferred",
    position = "0x0",
    scale    = 2,
})
hl.monitor({
    output   = "desc:Dell Inc. DELL S2722QC DD71MD3",
    mode     = "preferred",
    position = "1440x0",  -- 2880 / 2
    scale    = 1.5,
})
hl.monitor({
    output   = "desc:Dell Inc. DELL U2415 7MT018640W0U",
    mode     = "preferred",
    position = "4000x0",  -- 1440 + 3840 / 1.5
    scale    = 1,
})
-- Workspaces 1-3 left to right, not in port order
hl.workspace_rule({ workspace = "1", monitor = "desc:China Star Optoelectronics Technology Co. Ltd MND508ZB1-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "desc:Dell Inc. DELL S2722QC DD71MD3",                            default = true })
hl.workspace_rule({ workspace = "3", monitor = "desc:Dell Inc. DELL U2415 7MT018640W0U",                         default = true })

-- Anything not listed: its preferred mode, placed automatically
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
