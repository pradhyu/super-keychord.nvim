if vim.g.loaded_super_keychord == 1 then
  return
end
vim.g.loaded_super_keychord = 1
vim.g.loaded_cmd_cockpit = 1

-- Lazy proxy so commands/keymaps do not eagerly require the full plugin on startup
local sk = setmetatable({}, {
  __index = function(_, key)
    return require("super_keychord")[key]
  end,
})
local config = require("super_keychord.config")

-- =============================================================================
-- Keychord Discovery Commands
-- =============================================================================

vim.api.nvim_create_user_command("SuperKeychord", function(opts)
  local arg = opts.args ~= "" and opts.args:lower() or nil
  if arg == "n" or arg == "normal" then
    sk.open_normal()
  elseif arg == "v" or arg == "visual" then
    sk.open_visual()
  elseif arg == "i" or arg == "insert" then
    sk.open_insert()
  elseif arg == "t" or arg == "terminal" then
    sk.open_terminal()
  elseif arg == "buf" or arg == "buffer" then
    sk.open_buffer()
  elseif arg == "help" or arg == "?" then
    sk.help()
  else
    sk.open({ mode = arg or "all" })
  end
end, {
  nargs = "?",
  complete = function()
    return { "all", "normal", "visual", "insert", "terminal", "buffer", "help" }
  end,
  desc = "Search keychords by description or partial chord: :SuperKeychord [mode|buffer|help]",
})

vim.api.nvim_create_user_command("SuperKeychordHelp", function()
  sk.help()
end, {
  desc = "Open colorful SuperKeychord interactive cheatsheet",
})

vim.api.nvim_create_user_command("SuperKeychordNormal", function()
  sk.open_normal()
end, {
  desc = "Search normal mode keychords: :SuperKeychordNormal",
})

vim.api.nvim_create_user_command("SuperKeychordBuffer", function()
  sk.open_buffer()
end, {
  desc = "Search buffer-local keychords: :SuperKeychordBuffer",
})

-- =============================================================================
-- Command Cockpit, Keymap Explorer & Runtime Remapper Commands
-- =============================================================================

vim.api.nvim_create_user_command("CmdCockpit", function()
  sk.open_cockpit()
end, {
  desc = "Open interactive Command Cockpit & Keymap Hub",
})

vim.api.nvim_create_user_command("CmdFrequent", function()
  sk.picker_frequent()
end, {
  desc = "Open Frequent Commands launcher",
})

vim.api.nvim_create_user_command("CmdKeymaps", function(opts)
  local mode = opts.args ~= "" and opts.args or nil
  sk.open_keymaps(mode)
end, {
  nargs = "?",
  complete = function()
    return { "n", "v", "i", "t", "c", "x", "o", "all" }
  end,
  desc = "Inspect & browse active keymaps: :CmdKeymaps [mode]",
})

vim.api.nvim_create_user_command("CmdRemap", function(opts)
  local args = vim.split(vim.trim(opts.args), "%s+")
  if #args >= 3 then
    local mode = args[1]
    local old_lhs = args[2]
    local new_lhs = args[3]
    local ok, msg = sk.set_override(mode, old_lhs, new_lhs)
    vim.notify("[SuperKeychord] " .. msg, ok and vim.log.levels.INFO or vim.log.levels.WARN)
  else
    sk.open_remap()
  end
end, {
  nargs = "*",
  desc = "Remap a keybinding: :CmdRemap <mode> <old_lhs> <new_lhs>",
})

vim.api.nvim_create_user_command("CmdResetOverrides", function()
  sk.reset_overrides()
  vim.notify("[SuperKeychord] 🔄 Reset all custom keymap overrides to defaults", vim.log.levels.INFO)
end, {
  desc = "Reset all custom keymap overrides",
})

vim.api.nvim_create_user_command("CmdExportOverrides", function(opts)
  local path = opts.args ~= "" and opts.args or nil
  local ok, msg = sk.export_overrides(path)
  vim.notify("[SuperKeychord] " .. msg, ok and vim.log.levels.INFO or vim.log.levels.WARN)
end, {
  nargs = "?",
  desc = "Export active overrides to Lua file: :CmdExportOverrides [path]",
})

vim.api.nvim_create_user_command("CmdStats", function()
  sk.view_stats()
end, {
  desc = "Display command execution frequency analytics",
})

-- =============================================================================
-- Default Keymaps (<leader>k..., <leader>sk, <leader>C)
-- =============================================================================

if config.options.default_keymaps then
  local map = vim.keymap.set

  -- Keychord Search & Discovery
  map("n", "<leader>k?", function() sk.help() end, { desc = "SuperKeychord: Interactive Help Cheatsheet" })
  map("n", "<leader>kh", function() sk.help() end, { desc = "SuperKeychord: Interactive Help Cheatsheet" })
  map("n", "<leader>kn", function() sk.open_normal() end, { desc = "SuperKeychord: Normal Mode Keychords" })
  map("n", "<leader>kv", function() sk.open_visual() end, { desc = "SuperKeychord: Visual Mode Keychords" })
  map("n", "<leader>kb", function() sk.open_buffer() end, { desc = "SuperKeychord: Buffer Local Keychords" })
  map("n", "<leader>sk", function() sk.open() end, { desc = "SuperKeychord: Search Keychords" })

  -- Command Cockpit & Remapper
  map("n", "<leader>kk", function() sk.open_cockpit() end, { desc = "SuperKeychord: Command Cockpit Hub" })
  map("n", "<leader>kc", function() sk.open_cockpit() end, { desc = "SuperKeychord: Command Cockpit Hub" })
  map("n", "<leader>kf", function() sk.picker_frequent() end, { desc = "SuperKeychord: Frequent Commands" })
  map("n", "<leader>km", function() sk.open_keymaps() end, { desc = "SuperKeychord: Keymap Explorer" })
  map("n", "<leader>kr", function() sk.open_remap() end, { desc = "SuperKeychord: Remap Keybinding" })
  map("n", "<leader>ks", function() sk.view_stats() end, { desc = "SuperKeychord: Command Analytics" })
  map("n", "<leader>ke", function()
    local ok, msg = sk.export_overrides()
    vim.notify("[SuperKeychord] " .. msg, ok and vim.log.levels.INFO or vim.log.levels.WARN)
  end, { desc = "SuperKeychord: Export Overrides Lua" })
  map("n", "<leader>C", function() sk.open_cockpit() end, { desc = "SuperKeychord: Command Cockpit Hub" })
end
