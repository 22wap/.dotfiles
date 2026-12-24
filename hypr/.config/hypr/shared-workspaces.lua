-- One set of workspaces 1-10 for all monitors, as before Omarchy 4.6, which gives
-- every monitor ten of its own (the second one gets 11-20). SUPER + 7 goes to
-- workspace 7 wherever it is; monitors.lua says which monitor each belongs on.
--
-- Omarchy has no switch for this. Load its module without its monitor events, so
-- it never renumbers or moves a workspace, then replace the actions its bindings
-- and the bar call. Has to be required before default.hypr.omarchy.

require("default.hypr.helpers")
local paths = require("default.hypr.paths")

local on = hl.on
hl.on = function() end
local workspaces = require("default.hypr.monitor-workspaces")
hl.on = on

function workspaces.workspace_id(_, slot)
  return slot
end

function workspaces.focus(slot)
  return hl.dsp.focus({ workspace = tostring(slot) })
end

function workspaces.move_window(slot, follow)
  return hl.dsp.window.move({ workspace = tostring(slot), follow = follow ~= false })
end

function workspaces.move_to_monitor(direction)
  return hl.dsp.workspace.move({ monitor = direction })
end

-- The bar reads each monitor's block of ten from here. Without it, every bar
-- shows workspaces 1-10.
os.remove(paths.state_home .. "/omarchy/monitors/workspaces")
os.remove(paths.state_home .. "/omarchy/monitors/workspaces-merged")
