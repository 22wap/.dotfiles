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

-- Step lives in the Towap profile. Its own window, focused when already open.
o.bind("SUPER + D", "Step", {
  launch = "google-chrome-stable --profile-directory='Profile 1' --app=https://planner.eduvia.dev",
  focus = "chrome-planner.eduvia.dev__",
})
o.bind("SUPER + R", "Herdr app", { launch = "herdr-app", focus = "^herdr-app$" })
o.bind("SUPER + N", "Quick capture", "brain-capture")
o.bind("SUPER + ALT + Q", "Read QR code", "omarchy-capture-qr")
o.bind("SUPER + ALT + N", "Toggle nightlight", "omarchy-toggle-nightlight")

-- Vim-style windows: SUPER + HJKL moves the focus, SUPER + SHIFT + HJKL moves the
-- window. Both carry on to the next monitor at the edge of the screen.
for key, direction in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
  o.rebind("SUPER + " .. key, "Focus " .. direction, hl.dsp.focus({ direction = direction:sub(1, 1) }))
  o.bind("SUPER + SHIFT + " .. key, "Move window " .. direction, hl.dsp.window.move({ direction = direction:sub(1, 1) }))
end
-- What Omarchy has on SUPER + J, K and L.
o.bind("SUPER + SHIFT + CTRL + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + SHIFT + CTRL + K", "Keybindings", { menu = "learn.keybindings" })
o.bind("SUPER + SHIFT + CTRL + L", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")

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
