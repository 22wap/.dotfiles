-- Personal keybinding overrides (Omarchy "quattro" Lua config model).
-- Omarchy loads its own defaults first (see ~/.local/share/omarchy/default/hypr),
-- then this file, so only genuine overrides belong here.
-- View every active binding: omarchy menu keybindings --print

-- Free SUPER + P (Omarchy default: Pseudo window) so it reaches the focused
-- app instead, e.g. Ghostty's fuzzy switcher.
hl.unbind("SUPER + P")

-- Open Ghostty directly on SUPER + RETURN (Omarchy default: xdg-terminal-exec).
hl.unbind("SUPER + RETURN")
o.bind("SUPER + RETURN", "Terminal", "ghostty")

-- Chrome in a given profile. --profile-directory takes the folder name under
-- ~/.config/google-chrome (see chrome://version), not the display name.
o.bind("SUPER + B", "Chrome (Towap)", { launch = "google-chrome-stable --profile-directory='Profile 1'" })
o.bind("SUPER + ALT + B", "Chrome (Arthur)", { launch = "google-chrome-stable --profile-directory=Default" })

-- macOS-style Cmd + Q to close the active window (Omarchy keeps SUPER + W too).
o.bind("SUPER + Q", "Close window", hl.dsp.window.close())

-- Activity monitor (btop) on SUPER + SHIFT + T
-- (Omarchy's own Activity binding is SUPER + CTRL + T).
o.bind("SUPER + SHIFT + T", "Activity", { tui = "btop" })

-- Use Typora on SUPER + SHIFT + W (overrides Omarchy's default Omawrite).
hl.unbind("SUPER + SHIFT + W")
o.bind("SUPER + SHIFT + W", "Typora", { launch = "typora --enable-wayland-ime" })

-- Region screenshot straight to the clipboard on SUPER + SHIFT + S
-- (overrides Omarchy's default Google Maps web app on that key).
hl.unbind("SUPER + SHIFT + S")
o.bind("SUPER + SHIFT + S", "Screenshot", "omarchy-capture-screenshot region copy")

-- Workspaces are shared by all monitors (shared-workspaces.lua), so go through
-- them all rather than only the focused monitor's (Omarchy default: m+1, m-1).
o.rebind("SUPER + TAB", "Next workspace", hl.dsp.focus({ workspace = "e+1" }))
o.rebind("SUPER + SHIFT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "e-1" }))
o.rebind("SUPER + CTRL + TAB", "Former workspace", hl.dsp.focus({ workspace = "previous" }))
o.rebind("SUPER + mouse_down", "Scroll active workspace forward", hl.dsp.focus({ workspace = "e+1" }))
o.rebind("SUPER + mouse_up", "Scroll active workspace backward", hl.dsp.focus({ workspace = "e-1" }))

-- Floating scratchpad terminal (quake-style toggle) on SUPER + Z. Its workspace
-- goes away with its last window, so opening it again starts a new terminal.
o.bind("SUPER + Z", "Floating terminal", hl.dsp.workspace.toggle_special("floatterm"))
hl.on("workspace.created", function(workspace)
  if workspace and workspace.name == "special:floatterm" and workspace.is_empty then
    hl.exec_cmd(o.launch("ghostty --class=org.omarchy.floatterm"))
  end
end)
o.window("org\\.omarchy\\.floatterm", { float = true })
o.window("org\\.omarchy\\.floatterm", { workspace = "special:floatterm" })
o.window("org\\.omarchy\\.floatterm", { size = { "(monitor_w*0.6)", "(monitor_h*0.6)" } })
o.window("org\\.omarchy\\.floatterm", { center = true })

-- Wallpaper Engine dial (Omatrix) on SUPER + CTRL + SPACE
-- (overrides Omarchy's default Background switcher on that key).
hl.unbind("SUPER + CTRL + SPACE")
o.bind("SUPER + CTRL + SPACE", "Wallpaper Engine picker", "omarchy-we omatrix")
