local M = {}

M._buf = nil
M._win = nil
M._line_actions = {}
M._ns = vim.api.nvim_create_namespace("super_keychord_help")
M._augroup = vim.api.nvim_create_augroup("SuperKeychordCheatsheet", { clear = true })

local function hl_fg(name, fallback)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  return (ok and hl and hl.fg) or fallback
end

function M.setup_highlights()
  local normal_fg = hl_fg("NormalFloat", hl_fg("Normal", nil))
  local defs = {
    SuperKeychordHelpIcon = { fg = hl_fg("Keyword", 0xbe95ff), bold = true },
    SuperKeychordHelpTitle = { fg = hl_fg("Title", 0x8cb6ff), bold = true },
    SuperKeychordHelpRule = { fg = hl_fg("FloatBorder", hl_fg("Comment", 0x6e6f70)) },
    SuperKeychordHelpSec1 = { fg = hl_fg("DiagnosticInfo", 0x78a9ff), bold = true },
    SuperKeychordHelpSec2 = { fg = hl_fg("DiagnosticOk", 0x25be6a), bold = true },
    SuperKeychordHelpSec3 = { fg = hl_fg("DiagnosticWarn", 0xe0af68), bold = true },
    SuperKeychordHelpSec4 = { fg = hl_fg("DiagnosticHint", 0x3ddbd9), bold = true },
    SuperKeychordHelpKey = { fg = hl_fg("Identifier", 0x33b1ff), bold = true },
    SuperKeychordHelpSpecialKey = { fg = hl_fg("Constant", 0x5ae0df), bold = true },
    SuperKeychordHelpCmd = { fg = hl_fg("Keyword", 0xbe95ff), bold = true },
    SuperKeychordHelpSep = { fg = hl_fg("Comment", 0x6e6f70) },
    SuperKeychordHelpDesc = { fg = normal_fg },
    SuperKeychordHelpNote = { fg = hl_fg("Comment", 0x8890a0), italic = true },
    SuperKeychordHelpFooterKey = { fg = hl_fg("DiagnosticOk", 0x25be6a), bold = true },
    SuperKeychordHelpFooterText = { fg = hl_fg("Comment", 0x8890a0) },
  }
  for group, spec in pairs(defs) do
    pcall(vim.api.nvim_set_hl, 0, group, spec)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = M._augroup,
  callback = M.setup_highlights,
})

local function add_hl(buf, row0, cs, ce, group)
  if ce > cs then
    pcall(vim.api.nvim_buf_set_extmark, buf, M._ns, row0, cs, { end_row = row0, end_col = ce, hl_group = group })
  end
end

local function highlight_key(buf, row0, start_col, key_str)
  local ke = start_col + #key_str
  if key_str:sub(1, 1) == ":" then
    add_hl(buf, row0, start_col, ke, "SuperKeychordHelpCmd")
    return
  end
  add_hl(buf, row0, start_col, ke, "SuperKeychordHelpKey")
  local pos = 1
  while true do
    local s, e = key_str:find("<[^>]+>", pos)
    if not s then break end
    add_hl(buf, row0, start_col + s - 1, start_col + e, "SuperKeychordHelpSpecialKey")
    pos = e + 1
  end
  pos = 1
  while true do
    local s, e = key_str:find(" / ", pos, true)
    if not s then break end
    add_hl(buf, row0, start_col + s - 1, start_col + e, "SuperKeychordHelpSep")
    pos = e + 1
  end
end

local function highlight_desc(buf, row0, start_col, desc_str)
  add_hl(buf, row0, start_col, start_col + #desc_str, "SuperKeychordHelpDesc")
  local pos = 1
  while true do
    local s, e = desc_str:find("%b()", pos)
    if not s then break end
    add_hl(buf, row0, start_col + s - 1, start_col + e, "SuperKeychordHelpNote")
    pos = e + 1
  end
end

function M.close()
  if M._win and vim.api.nvim_win_is_valid(M._win) then
    pcall(vim.api.nvim_win_close, M._win, true)
  end
  M._win = nil
  if M._buf and vim.api.nvim_buf_is_valid(M._buf) then
    pcall(vim.api.nvim_buf_delete, M._buf, { force = true })
  end
  M._buf = nil
  M._line_actions = {}
end

function M.open()
  M.close()
  M.setup_highlights()

  local sk = require("super_keychord")

  local sections = {
    {
      title = "Keychord Search & Discovery",
      icon = "󰌌",
      hl = "SuperKeychordHelpSec1",
      items = {
        { key = "<leader>sk", desc = "Search All Keychords by Description or Chord", run = function() sk.open() end },
        { key = "<leader>kn", desc = "Search Normal Mode Keychords", run = function() sk.open_normal() end },
        { key = "<leader>kv", desc = "Search Visual Mode Keychords", run = function() sk.open_visual() end },
        { key = "<leader>kb", desc = "Search Buffer-Local Keychords Only", run = function() sk.open_buffer() end },
        { key = ":SuperKeychord insert", desc = "Search Insert Mode Keychords", run = function() sk.open_insert() end },
        { key = ":SuperKeychord terminal", desc = "Search Terminal Mode Keychords", run = function() sk.open_terminal() end },
      },
    },
    {
      title = "Command Cockpit & Keymap Explorer",
      icon = "󰘳",
      hl = "SuperKeychordHelpSec2",
      items = {
        { key = "<leader>kk / <leader>kc / <leader>C", desc = "Open Interactive Command Cockpit Hub", run = function() sk.open_cockpit() end },
        { key = "<leader>kf", desc = "Launch Frequent Commands Picker (Frecency)", run = function() sk.picker_frequent() end },
        { key = "<leader>km", desc = "Open Live Keymap Explorer Tab", run = function() sk.open_keymaps() end },
        { key = "<leader>ks", desc = "Display Command Frequency Analytics", run = function() sk.view_stats() end },
      },
    },
    {
      title = "Runtime Keymap Remapper & Overrides",
      icon = "󰌓",
      hl = "SuperKeychordHelpSec3",
      items = {
        { key = "<leader>kr / :CmdRemap", desc = "Remap Any Keybinding Interactively", run = function() sk.open_remap() end },
        { key = "<leader>ke / :CmdExportOverrides", desc = "Export Active Overrides to Lua Config", run = function() sk.export_overrides() end },
        { key = ":CmdResetOverrides", desc = "Reset All Custom Overrides to Defaults", run = function() sk.reset_overrides() end },
        { key = "<leader>k? / :SuperKeychord help", desc = "Open This Colorful Cheatsheet Anywhere", run = function() M.open() end },
      },
    },
    {
      title = "Inside Cockpit HUD (<leader>kk)",
      icon = "󰍉",
      hl = "SuperKeychordHelpSec4",
      items = {
        { key = "<Tab> / <S-Tab> / H / L", desc = "Switch Tabs (Frequent / Keymaps / Overrides)" },
        { key = "<CR> / <Space> / 1-9", desc = "Execute Selected or Top-9 Frequent Command" },
        { key = "r / p / d", desc = "Remap Keybinding / Pin Command / Delete Entry" },
        { key = "m / /", desc = "Cycle Mode Filter / Search Keymaps" },
        { key = "E / R / ?", desc = "Export Overrides / Reset Overrides / Open Help" },
      },
    },
  }

  local lines = {}
  local hl_ops = {}
  local first_action_row = nil
  M._line_actions = {}

  local icon = "󰌌"
  local header = "  " .. icon .. "  SuperKeychord & Command Cockpit Interactive Cheatsheet"
  table.insert(lines, header)
  table.insert(hl_ops, { kind = "header", row0 = #lines - 1, icon_end = 2 + #icon, len = #header })

  local rule = "  " .. string.rep("═", 78)
  table.insert(lines, rule)
  table.insert(hl_ops, { kind = "rule", row0 = #lines - 1, len = #rule })

  local key_col_w = 34
  local bullet = "•"
  local prefix = "    " .. bullet .. " "

  for _, sec in ipairs(sections) do
    table.insert(lines, "")
    local sec_line = string.format("  ▸ %s  %s", sec.icon, sec.title)
    table.insert(lines, sec_line)
    table.insert(hl_ops, { kind = "section", row0 = #lines - 1, hl = sec.hl, len = #sec_line })

    for _, item in ipairs(sec.items) do
      local pad = string.rep(" ", math.max(0, key_col_w - #item.key))
      local row_line = prefix .. item.key .. pad .. "  " .. item.desc
      table.insert(lines, row_line)
      local row1 = #lines
      if item.run then
        M._line_actions[row1] = item.run
        if not first_action_row then first_action_row = row1 end
      end
      table.insert(hl_ops, {
        kind = "item",
        row0 = row1 - 1,
        sec_hl = sec.hl,
        bullet_start = 4,
        bullet_end = 4 + #bullet,
        key_start = #prefix,
        key = item.key,
        desc_start = #prefix + #item.key + #pad + 2,
        desc = item.desc,
      })
    end
  end

  table.insert(lines, "")
  local bot_rule = "  " .. string.rep("─", 78)
  table.insert(lines, bot_rule)
  table.insert(hl_ops, { kind = "rule", row0 = #lines - 1, len = #bot_rule })

  local footer = "  <CR> Execute Selected Action  │  j/k Navigate  │  q / ? / <Esc> Close"
  table.insert(lines, footer)
  table.insert(hl_ops, { kind = "footer", row0 = #lines - 1, line = footer })

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "super_keychord_help"
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

  for _, op in ipairs(hl_ops) do
    if op.kind == "header" then
      add_hl(buf, op.row0, 2, op.icon_end, "SuperKeychordHelpIcon")
      add_hl(buf, op.row0, op.icon_end, op.len, "SuperKeychordHelpTitle")
    elseif op.kind == "rule" then
      add_hl(buf, op.row0, 2, op.len, "SuperKeychordHelpRule")
    elseif op.kind == "section" then
      add_hl(buf, op.row0, 2, op.len, op.hl)
    elseif op.kind == "item" then
      add_hl(buf, op.row0, op.bullet_start, op.bullet_end, op.sec_hl)
      highlight_key(buf, op.row0, op.key_start, op.key)
      highlight_desc(buf, op.row0, op.desc_start, op.desc)
    elseif op.kind == "footer" then
      add_hl(buf, op.row0, 2, #op.line, "SuperKeychordHelpFooterText")
      for _, pat in ipairs({ "<CR>", "j/k", " q ", " ? ", "<Esc>" }) do
        local s, e = op.line:find(pat, 1, true)
        if s then
          local trim = (pat == " q " or pat == " ? ")
          add_hl(buf, op.row0, trim and s or (s - 1), trim and (e - 1) or e, "SuperKeychordHelpFooterKey")
        end
      end
      local pos = 1
      while true do
        local s, e = op.line:find("│", pos, true)
        if not s then break end
        add_hl(buf, op.row0, s - 1, e, "SuperKeychordHelpRule")
        pos = e + 1
      end
    end
  end

  vim.bo[buf].modifiable = false
  M._buf = buf

  local cols = vim.o.columns
  local rows = vim.o.lines - vim.o.cmdheight
  local width = math.min(98, math.max(86, math.floor(cols * 0.80)))
  local height = math.min(#lines + 1, math.max(18, math.floor(rows * 0.86)))

  M._win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((rows - height) / 2),
    col = math.floor((cols - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " 󰌌 SuperKeychord Help & Cheatsheet ",
    title_pos = "center",
  })
  vim.wo[M._win].cursorline = true

  if first_action_row then
    pcall(vim.api.nvim_win_set_cursor, M._win, { first_action_row, 0 })
  end

  local mopts = { buffer = buf, silent = true, nowait = true }
  vim.keymap.set("n", "q", M.close, mopts)
  vim.keymap.set("n", "?", M.close, mopts)
  vim.keymap.set("n", "<Esc>", M.close, mopts)
  vim.keymap.set("n", "<CR>", function()
    local row = vim.api.nvim_win_get_cursor(M._win)[1]
    local fn = M._line_actions[row]
    if fn then
      M.close()
      pcall(fn)
    end
  end, mopts)

  return M._win
end

function M.toggle()
  if M._win and vim.api.nvim_win_is_valid(M._win) then
    M.close()
    return nil
  end
  return M.open()
end

return M
