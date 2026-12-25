-- Opens my note when the scratchpad (SUPER+` in binds.lua) is shown empty. Hiding the scratchpad
-- keeps the note open; closing the note closes the scratchpad, and SUPER+` opens both again.

local note = os.getenv("HOME") .. "/OneDrive/Apps/Notes/scratchpad.md"

hl.on("workspace.created", function(ws)
    if not (ws and ws.name == "special:magic" and ws.is_empty) then return end

    -- Not there before 3-onedrive.sh has synced it, and a new one would conflict with OneDrive's
    local file = io.open(note)
    if not file then return end
    file:close()

    -- standalone: with Text Editor open elsewhere, the note would become a tab there
    hl.exec_cmd('gnome-text-editor --standalone "' .. note .. '"', {
        workspace = "special:magic silent",
        float     = true,
        -- As tall as 2/3 of the screen and as wide as the screen's height, dropped from the bar
        size      = { "(monitor_h)", "(monitor_h*2/3)" },
        move      = { "((monitor_w-monitor_h)/2)", "(36)" },
    })
end)
