//@ pragma IconTheme Adwaita
// Without a theme Qt finds no icons for notifications; Adwaita is GNOME's. Pragmas go first.

// Reloads itself when a file changes. To see errors: pkill qs, then run qs in a terminal
//
//   config/      singletons with settings: Theme
//   services/    singletons with state, no UI: audio, battery, network...
//   components/  reusable styled pieces
//   modules/     what you see, one folder each

import Quickshell
import QtQuick
import qs.modules
import qs.modules.bar
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.osd
import qs.modules.powermenu
import qs.modules.quicksettings
import qs.modules.today

ShellRoot {
    Variants {
        model: Quickshell.screens
        Wallpaper {}
    }

    Variants {
        model: Quickshell.screens
        Bar {}
    }

    NotificationPopups {}
    Launcher {}
    PowerMenu {}
    QuickSettings {}
    Today {}
    Osd {}
}
