local M = {}

---@class SuperKeychordOptions
---@field default_mode string
---@field include_buffer_local boolean
---@field include_plug_maps boolean
---@field leader_representation string
---@field preview boolean
---@field execute_on_select boolean
---@field backend string
---@field default_keymaps boolean
---@field track_usage boolean
---@field boost_frequent boolean
---@field track_history boolean
---@field track_keymaps boolean
---@field max_history_entries integer
---@field ignore_patterns string[]
---@field storage_dir string|nil
---@field overrides_file string
---@field auto_apply_overrides boolean

---@type SuperKeychordOptions
M.defaults = {
  -- Keychord Discovery & Picker
  default_mode = "all", -- "n" | "v" | "i" | "t" | "x" | "o" | "c" | "all"
  include_buffer_local = true,
  include_plug_maps = false, -- Filter out noisy internal <Plug>(...) mappings by default
  leader_representation = "<leader>", -- normalize leading space / <Space> to <leader>
  preview = true,
  execute_on_select = true, -- Pressing <CR> executes the keychord
  backend = "auto", -- "auto" (Snacks -> Telescope -> UI) | "snacks" | "telescope" | "ui"
  default_keymaps = true,

  -- Frecency & Command History Tracking (unified single listener)
  track_usage = true, -- Track keychords typed directly in Neovim or executed from picker
  boost_frequent = true, -- Float frequently used keychords to the top
  track_history = true, -- Track Ex commands & shortcut history for Cockpit HUD
  track_keymaps = true, -- Include keymap executions in Cockpit history
  max_history_entries = 300,
  ignore_patterns = {},
  storage_dir = nil, -- defaults to stdpath("state") .. "/super-keychord"

  -- Runtime Keymap Overrides & Export
  overrides_file = vim.fn.stdpath("config") .. "/lua/config/keymap_overrides.lua",
  auto_apply_overrides = true,
}

---@type SuperKeychordOptions
M.options = vim.deepcopy(M.defaults)

---Setup super-keychord configuration
---@param opts? table
function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", M.defaults, opts or {})
end

return M
