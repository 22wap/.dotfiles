-- Counts how often each keybinding is used. `hypr-keys` shows the result.
--
-- Every bound key gets a second, non-consuming bind that appends a line to a local
-- file. The real bind is left as it is, so nothing waits on the counter. Only keys
-- bound in Hyprland are recorded, never what is typed.
--
-- Require it before default.hypr.omarchy so it sees every bind, and call finish()
-- once the config has made them all.

local paths = require("default.hypr.paths")

local DIR = paths.state_home .. "/hypr-keys"

local bind, unbind = hl.bind, hl.unbind
local bound = {}

-- "SUPER + SHIFT + B" and "SHIFT+SUPER+b" are the same key.
local function normalize(keys)
  local parts = {}
  for part in keys:gmatch("[^+]+") do
    parts[#parts + 1] = part:match("^%s*(.-)%s*$"):upper()
  end
  table.sort(parts)
  return table.concat(parts, "+")
end

-- Release halves would count a press twice, and a second bind on a mouse drag
-- would get in its way.
local function countable(opts)
  return opts.description and not (opts.release or opts.mouse or opts.drag or opts.click or opts.long_press)
end

hl.bind = function(keys, dispatcher, opts)
  local key = normalize(keys)
  if not bound[key] and opts and countable(opts) then
    bound[key] = { keys = keys, description = opts.description, locked = opts.locked, ignore_mods = opts.ignore_mods }
  end
  return bind(keys, dispatcher, opts)
end

hl.unbind = function(keys)
  bound[normalize(keys)] = nil
  return unbind(keys)
end

local M = {}

function M.finish()
  hl.bind, hl.unbind = bind, unbind

  local catalog = {}
  for _, entry in pairs(bound) do
    local label = entry.keys .. "\t" .. entry.description .. "\n"
    catalog[#catalog + 1] = label

    -- Not repeating, so holding a key counts once.
    bind(entry.keys, function()
      local file = io.open(DIR .. "/usage.tsv", "a")
      if file then
        file:write(os.time(), "\t", label)
        file:close()
      end
    end, { non_consuming = true, locked = entry.locked, ignore_mods = entry.ignore_mods })
  end

  -- What is bound now, so hypr-keys can list the keys never used.
  local function save_catalog()
    os.execute("mkdir -p " .. o.shell_quote(DIR))
    local file = io.open(DIR .. "/binds.tsv", "w")
    if file then
      file:write(table.concat(catalog))
      file:close()
    end
  end

  hl.on("hyprland.start", save_catalog)
  hl.on("config.reloaded", save_catalog)
end

return M
