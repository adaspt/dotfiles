local mainMod     = "SUPER"
local terminal    = "ghostty"
local browser     = "google-chrome-stable"
local fileManager = "nautilus"

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + space",  hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind(mainMod .. " + I",      hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))
hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("qs ipc call powermenu toggle"))
hl.bind(mainMod .. " + SHIFT + Escape", hl.dsp.exit())  -- logs out at once, without Quickshell
hl.bind(mainMod .. " + S",      hl.dsp.exec_cmd("qs ipc call quicksettings toggle"))
hl.bind(mainMod .. " + N",      hl.dsp.exec_cmd("qs ipc call today toggle"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("qs ipc call notifications clear"))
hl.bind(mainMod .. " + L",      hl.dsp.exec_cmd("loginctl lock-session")) -- hypridle runs the lock screen

hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J",         hl.dsp.layout("togglesplit"))  -- dwindle only

hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot"))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Past a monitor's edge onto the next one, like GNOME's SUPER+SHIFT+Left/Right
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Resize: - and = for width, with SHIFT for height. Keycodes, not
-- keysyms, so they work in the Lithuanian layout too, where = types ž.
hl.bind(mainMod .. " + code:20",         hl.dsp.window.resize({ x = -100, y = 0,    relative = true }), { repeating = true })
hl.bind(mainMod .. " + code:21",         hl.dsp.window.resize({ x = 100,  y = 0,    relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + code:20", hl.dsp.window.resize({ x = 0,    y = -100, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + code:21", hl.dsp.window.resize({ x = 0,    y = 100,  relative = true }), { repeating = true })

for i = 1, 10 do
    local key = i % 10  -- 10 is the 0 key
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Next/previous workspace on this monitor, like GNOME. "r" counts empty ones
-- too, so PgDown past the last one opens a fresh workspace.
hl.bind(mainMod .. " + Page_Down",         hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mainMod .. " + Page_Up",           hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + SHIFT + Page_Down", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(mainMod .. " + SHIFT + Page_Up",   hl.dsp.window.move({ workspace = "r-1" }))

-- Through this monitor's open workspaces; "m", unlike "r" above, skips empty ones
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "m-1" }))

-- The scratchpad, which opens with my note in it (scratchpad.lua)
hl.bind(mainMod .. " + grave",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Runs the command, then shows the on-screen display. The command works without Quickshell.
local function withOsd(cmd, kind)
    return hl.dsp.exec_cmd(cmd .. " && qs ipc call osd " .. kind)
end

-- locked: they work on the lock screen too
hl.bind("XF86AudioRaiseVolume",  withOsd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", "volume"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  withOsd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", "volume"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",         withOsd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", "volume"),       { locked = true })
hl.bind("XF86AudioMicMute",      withOsd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", "mic"),        { locked = true })
hl.bind("XF86MonBrightnessUp",   withOsd("brightnessctl -e4 -n2 set 5%+", "brightness"),                { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", withOsd("brightnessctl -e4 -n2 set 5%-", "brightness"),                { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
