-- 2pilote key bindings for Hyprland 0.56 (Lua config, Omarchy helpers).
-- Copy to ~/.config/2pilote/hypr.lua (or keep it in the 2pilote stow package)
-- and load it from ~/.config/hypr/bindings.lua with:
--
--   package.loaded["2pilote.hypr"] = nil
--   local ok, err = pcall(require, "2pilote.hypr")
--   if not ok and not tostring(err):find("not found", 1, true) then
--     hl.notification.create({ text = "2pilote.hypr: " .. tostring(err), timeout = 8000 })
--   end
--
-- Every key only emits a Hyprland custom event ("custom>>2pilote …" on
-- socket2): no process is spawned, the daemon reacts in under a millisecond.
if o.cmd_missing("2pilote") then return end
local ev = function(e) return function() hl.dispatch(hl.dsp.event("2pilote " .. e)) end end
o.bind_hold("F10", "2pilote: parler", ev("ptt down"), "2pilote: fin", ev("ptt up"), { ignore_mods = true })
o.bind("SUPER + ALT + P",      "2pilote: micro ouvert", ev("open toggle"))
o.bind("SUPER + ALT + Return", "2pilote: oui",          ev("confirm yes"))
o.bind("SUPER + ALT + Escape", "2pilote: non / stop",   ev("confirm no"))
o.bind("SUPER + ALT + O",      "2pilote: refaire",      ev("repeat"))
o.bind("SUPER + ALT + H",      "2pilote: aide",         ev("help"))
hl.layer_rule({ match = { namespace = "^2pilote" }, no_anim = true, no_screen_share = true })
