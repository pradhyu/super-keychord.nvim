local config = require("super_keychord.config")
local keychords = require("super_keychord.core.keychords")
local listener = require("super_keychord.core.listener")
local stats = require("super_keychord.core.stats")
local overrides = require("super_keychord.core.overrides")
local picker = require("super_keychord.ui.picker")
local hud = require("super_keychord.ui.hud")
local cheatsheet = require("super_keychord.ui.cheatsheet")
local remap_modal = require("super_keychord.ui.remap_modal")
local statusline = require("super_keychord.ui.statusline")

local M = {}

---Setup super-keychord plugin (unified keychord discovery, command cockpit & keymap remapper)
---@param opts? table
function M.setup(opts)
  config.setup(opts)
  listener.setup()

  if config.options.auto_apply_overrides then
    overrides.load_and_apply()
  end
end

-- =============================================================================
-- Keychord Discovery & Execution Picker APIs
-- =============================================================================

---Open interactive keychord search picker
---@param opts? table
function M.open(opts)
  picker.open(opts)
end

---Search keychords for normal mode specifically
function M.open_normal()
  picker.open({ mode = "n" })
end

---Search keychords for visual mode specifically
function M.open_visual()
  picker.open({ mode = "v" })
end

---Search keychords for insert mode specifically
function M.open_insert()
  picker.open({ mode = "i" })
end

---Search keychords for terminal mode specifically
function M.open_terminal()
  picker.open({ mode = "t" })
end

---Search keychords for current buffer only
function M.open_buffer()
  picker.open({ buf = vim.api.nvim_get_current_buf() })
end

M.get_keychords = keychords.get_keychords
M.execute = keychords.execute_keychord

-- =============================================================================
-- Command Cockpit, Explorer & Runtime Remapper APIs (merged from cmd-cockpit)
-- =============================================================================

M.open_cockpit = function() hud.open(1) end
M.help = cheatsheet.toggle
M.open_help = cheatsheet.open
M.open_frequent = function() hud.open(1) end
M.open_keymaps = function(mode) hud.open(2, mode) end
M.open_overrides = function() hud.open(3) end
M.open_remap = remap_modal.open
M.picker_frequent = picker.frequent_commands_picker
M.picker_keymaps = picker.keymap_picker
M.statusline = statusline.get

M.get_top_commands = stats.get_top_commands
M.record_command = stats.record_command
M.toggle_pin = stats.toggle_pin
M.get_keymaps = keychords.get_keymaps
M.search_keymaps = keychords.search_keymaps
M.find_collisions = keychords.find_collisions
M.set_override = overrides.set_override
M.remove_override = overrides.remove_override
M.reset_overrides = overrides.reset_all
M.export_overrides = overrides.export_lua

---Print command analytics report
function M.view_stats()
  local top = stats.get_top_commands(10)
  local total_runs = 0
  for _, r in pairs(stats.records) do
    total_runs = total_runs + r.count
  end

  local lines = {
    "📊 SuperKeychord Command Cockpit Analytics:",
    string.format(" • Unique Commands Tracked: %d", #vim.tbl_keys(stats.records)),
    string.format(" • Total Command Runs:      %d", total_runs),
    " • Top 5 Commands:",
  }

  for i = 1, math.min(#top, 5) do
    local r = top[i]
    table.insert(lines, string.format("   [%d] :%-25s (%d runs)", i, r.cmd, r.count))
  end

  vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO)
end

return M
