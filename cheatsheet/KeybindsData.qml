pragma Singleton
import QtQuick

QtObject {
    readonly property var categories: [
        { id: "all", label: "All" },
        { id: "windows", label: "Windows" },
        { id: "workspaces", label: "Workspaces" },
        { id: "apps", label: "Apps & Shell" },
        { id: "media", label: "Media & Capture" },
        { id: "system", label: "System & Misc" },
        { id: "gestures", label: "Gestures" }
    ]

    readonly property var items: [
        // Windows
        { category: "windows", label: "Focus Window", keys: ["Super", "←/→/↑/↓"], desc: "Move focus in direction" },
        { category: "windows", label: "Move Window", keys: ["Super", "Shift", "←/→/↑/↓"], desc: "Swap or move window" },
        { category: "windows", label: "Close Window", keys: ["Super", "Q"], desc: "Kill active window" },
        { category: "windows", label: "Fullscreen", keys: ["Super", "F"], desc: "True fullscreen" },
        { category: "windows", label: "Maximize", keys: ["Super", "Alt", "F"], desc: "Bordered fullscreen" },
        { category: "windows", label: "Toggle Floating", keys: ["Super", "Alt", "Space"], desc: "Float or tile window" },
        { category: "windows", label: "Drag / Resize (Mouse)", keys: ["Super", "LMB / RMB"], desc: "Move or resize floating" },
        { category: "windows", label: "Drag / Resize (Keys)", keys: ["Super", "Z / X"], desc: "Keyboard move / resize" },
        { category: "windows", label: "Resize Width", keys: ["Super", "- / ="], desc: "Also Super + Alt + ←/→" },
        { category: "windows", label: "Resize Height", keys: ["Super", "Shift", "- / ="], desc: "Also Super + Alt + ↑/↓" },
        { category: "windows", label: "Center Window", keys: ["Ctrl", "Super", "\\"], desc: "Center floating window" },
        { category: "windows", label: "Normalize Window", keys: ["Ctrl", "Super", "Alt", "\\"], desc: "Resize 55×70% and center" },
        { category: "windows", label: "Picture-in-Picture", keys: ["Super", "Alt", "\\"], desc: "Float, resize & pin corner" },
        { category: "windows", label: "Pin Window", keys: ["Super", "P"], desc: "Show on all workspaces" },
        { category: "windows", label: "Cycle Windows", keys: ["Alt", "Tab"], desc: "Shift + Alt + Tab for prev" },
        { category: "windows", label: "Toggle Group", keys: ["Super", ","], desc: "Group / ungroup tabbed" },
        { category: "windows", label: "Lock Active Group", keys: ["Super", "Shift", ","], desc: "Prevent auto-grouping" },
        { category: "windows", label: "Ungroup Window", keys: ["Super", "U"], desc: "Remove from group" },
        { category: "windows", label: "Cycle Group", keys: ["Ctrl", "Alt", "Tab"], desc: "Next window in group" },

        // Workspaces
        { category: "workspaces", label: "Switch Workspace", keys: ["Super", "1–0"], desc: "Jump to workspace 1–10" },
        { category: "workspaces", label: "Next / Prev Workspace", keys: ["Super", "PgDn / PgUp"], desc: "Also Ctrl+Super+→/← or Scroll" },
        { category: "workspaces", label: "Move Window to WS", keys: ["Super", "Alt", "1–0"], desc: "Move & follow to WS" },
        { category: "workspaces", label: "Move Window Silent", keys: ["Super", "Shift", "1–0"], desc: "Move without switching" },
        { category: "workspaces", label: "Move Window Next / Prev", keys: ["Super", "Alt", "PgDn / PgUp"], desc: "Also Super + Alt + Scroll" },
        { category: "workspaces", label: "Switch WS Group", keys: ["Ctrl", "Super", "1–0"], desc: "Jump by groups of 10" },
        { category: "workspaces", label: "Move Win to WS Group", keys: ["Ctrl", "Super", "Alt", "1–0"], desc: "Move across WS groups" },
        { category: "workspaces", label: "Special Workspace", keys: ["Super", "S"], desc: "Toggle scratchpad" },
        { category: "workspaces", label: "Move to Special WS", keys: ["Super", "Alt", "S"], desc: "Send window to scratchpad" },
        { category: "workspaces", label: "Move from Special WS", keys: ["Ctrl", "Super", "Shift", "↓"], desc: "Return to current WS" },
        { category: "workspaces", label: "System Monitor", keys: ["Ctrl", "Shift", "Esc"], desc: "Toggle btop scratchpad" },
        { category: "workspaces", label: "Music Scratchpad", keys: ["Super", "Alt", "M"], desc: "Toggle music workspace" },
        { category: "workspaces", label: "Comms Scratchpad", keys: ["Super", "D"], desc: "Toggle communication WS" },
        { category: "workspaces", label: "Todo Scratchpad", keys: ["Super", "R"], desc: "Toggle todo workspace" },

        // Apps & Shell
        { category: "apps", label: "App Launcher", keys: ["Super"], desc: "Single tap Super" },
        { category: "apps", label: "System Status Island", keys: ["Super", "×2"], desc: "Double tap Super" },
        { category: "apps", label: "Terminal", keys: ["Super", "↵"], desc: "Launch foot" },
        { category: "apps", label: "Browser", keys: ["Super", "W"], desc: "Launch Brave" },
        { category: "apps", label: "Code Editor", keys: ["Super", "C"], desc: "Launch VSCodium" },
        { category: "apps", label: "Antigravity", keys: ["Super", "A"], desc: "Launch Antigravity" },
        { category: "apps", label: "File Explorer", keys: ["Super", "E"], desc: "Launch Nautilus" },
        { category: "apps", label: "Audio Settings", keys: ["Ctrl", "Alt", "V"], desc: "Launch pwvucontrol" },
        { category: "apps", label: "Control Center", keys: ["Super", "I"], desc: "Toggle Quickshell panel" },
        { category: "apps", label: "Wallpaper Picker", keys: ["Super", "Tab"], desc: "Toggle wallpicker" },
        { category: "apps", label: "Keybinds Cheatsheet", keys: ["Super", "/"], desc: "Toggle this overlay" },

        // Media & Capture
        { category: "media", label: "Screenshot (Full)", keys: ["Print"], desc: "Capture full screen" },
        { category: "media", label: "Screenshot (Freeze)", keys: ["Super", "Shift", "S"], desc: "Freeze & select region" },
        { category: "media", label: "Screenshot (Region)", keys: ["Super", "Shift", "Alt", "S"], desc: "Select area to capture" },
        { category: "media", label: "Screen Record", keys: ["Ctrl", "Alt", "R"], desc: "Toggle screen recording" },
        { category: "media", label: "Record With Sound", keys: ["Super", "Alt", "R"], desc: "Record screen + audio" },
        { category: "media", label: "Record Region", keys: ["Super", "Shift", "Alt", "R"], desc: "Record selected area" },
        { category: "media", label: "Color Picker", keys: ["Super", "Shift", "C"], desc: "Pick hex color (hyprpicker)" },
        { category: "media", label: "Play / Pause", keys: ["Ctrl", "Super", "Space"], desc: "Toggle media playback" },
        { category: "media", label: "Next / Prev Track", keys: ["Ctrl", "Super", "= / -"], desc: "Skip media track" },
        { category: "media", label: "Stop Media", keys: ["Ctrl", "Super", "⌫"], desc: "Stop playback" },
        { category: "media", label: "Volume Up / Down", keys: ["Super", "F8 / F7"], desc: "Step 10% (or media keys)" },
        { category: "media", label: "Mute Audio", keys: ["Super", "Shift", "M"], desc: "Toggle output mute" },
        { category: "media", label: "Brightness Up / Down", keys: ["Super", "F3 / F2"], desc: "Step 5% (or XF86 keys)" },

        // System & Misc
        { category: "system", label: "Lock Screen", keys: ["Super", "L"], desc: "Quickshell session lock" },
        { category: "system", label: "Sleep / Suspend", keys: ["Super", "Shift", "L"], desc: "Suspend-then-hibernate" },
        { category: "system", label: "Session / Logout", keys: ["Super", "M"], desc: "Toggle session menu" },
        { category: "system", label: "Notifications", keys: ["Super", "N"], desc: "Toggle notification drawer" },
        { category: "system", label: "Clear Notifications", keys: ["Ctrl", "Alt", "C"], desc: "Dismiss all notifications" },
        { category: "system", label: "Clipboard History", keys: ["Super", "V"], desc: "Pick from cliphist" },
        { category: "system", label: "Delete Clipboard Item", keys: ["Super", "Alt", "V"], desc: "Remove entry from cliphist" },
        { category: "system", label: "Paste Latest Clip", keys: ["Ctrl", "Shift", "Alt", "V"], desc: "Type latest via ydotool" },
        { category: "system", label: "Cycle Wallpaper", keys: ["Super", "Shift", "W"], desc: "Switch wallpaper" },
        { category: "system", label: "Cycle Theme", keys: ["Super", "Shift", "T"], desc: "Switch color scheme" },

        // Gestures
        { category: "gestures", label: "Switch Workspace", keys: ["4-Finger", "Swipe ← / →"], desc: "Horizontal touchpad swipe" },
        { category: "gestures", label: "Special Workspace", keys: ["3-Finger", "Swipe ↑ / ↓"], desc: "Open / toggle scratchpad" },
        { category: "gestures", label: "Sleep / Suspend", keys: ["4-Finger", "Swipe ↓"], desc: "Suspend-then-hibernate" }
    ]
}
