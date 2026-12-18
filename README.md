# 🎹 super-keychord.nvim

Unified keychord discovery engine, command frecency cockpit, global keymap explorer, and interactive runtime remapper for Neovim (combining `super-keychord` and `cmd-cockpit` into one zero-duplication plugin).

---

## ✨ Features

### 🔍 Keychord Discovery & Execution Picker
- **Description & Partial Chord Matching**: Find shortcuts by typing what you want to do (e.g. `tabs`, `terminal`, `format`) or partial key sequences (e.g. `fe`, `<leader>b`).
- **Normalized Chords**: Translates raw Neovim keymaps (`\fe`, ` fe`) into readable representations (`<leader>fe`, `<Esc>`, `<CR>`).
- **Direct Execution**: Pressing `<CR>` executes the selected keychord immediately.
- **Telescope, Snacks & `vim.ui.select` Backends**: Native visual pickers with mode badges (`[N]`, `[V]`, `[I]`, `[T]`), live frecency badges (`🔥`), and automatic fallback.
- **Scope Filters**: Search all modes, filter by mode (`normal`, `visual`, `insert`, `terminal`), or restrict to buffer-local keymaps.

### 🚀 Command Cockpit & Runtime Keymap Remapper
- **Unified Single-Listener Tracking**: One `vim.on_key` + `CmdlineLeave` listener with an O(1) prefix cache powers both keychord picker frecency boosting and Ex command analytics with zero duplicated hooks.
- **Multi-Tab Cockpit HUD** (`:CmdCockpit` / `<leader>kk` / `<leader>C`):
  - **Tab 1 — Frequent Commands**: Frecency-ranked Ex commands and shortcuts with `1`-`9` instant execution and pinning (`p`).
  - **Tab 2 — Keymap Explorer**: Search, inspect, and filter active keybindings across all modes with collision detection.
  - **Tab 3 — Active Overrides**: Manage runtime remaps and export them to a standalone Lua module (`~/.config/nvim/lua/config/keymap_overrides.lua`).
- **Backwards-Compatible API**: Existing `require("cmd_cockpit")` calls and `:Cmd*` commands continue to work seamlessly.

---

## 📦 Installation

With **`lazy.nvim`**:

```lua
{
  "pradhyu/super-keychord.nvim",
  event = "VeryLazy",
  cmd = {
    "SuperKeychord",
    "SuperKeychordNormal",
    "SuperKeychordBuffer",
    "CmdCockpit",
    "CmdFrequent",
    "CmdKeymaps",
    "CmdRemap",
    "CmdResetOverrides",
    "CmdExportOverrides",
    "CmdStats",
  },
  opts = {
    default_mode = "all",
    include_buffer_local = true,
    include_plug_maps = false,
    execute_on_select = true,
    track_usage = true,
    boost_frequent = true,
    track_history = true,
    track_keymaps = true,
    auto_apply_overrides = true,
    max_history_entries = 300,
  },
}
```

---

## ⌨️ Default Keybindings

| Keybinding | Action | Description |
| :--- | :--- | :--- |
| `<leader>k?` / `<leader>sk` | `open()` | Search all keychords (Snacks / Telescope / UI) |
| `<leader>kn` | `open_normal()` | Search normal mode keychords |
| `<leader>kv` | `open_visual()` | Search visual mode keychords |
| `<leader>kb` | `open_buffer()` | Search buffer-local keychords |
| `<leader>kk` / `<leader>kc` / `<leader>C` | `open_cockpit()` | Open 3-tab Command Cockpit & Keymap Hub |
| `<leader>kf` | `picker_frequent()` | Open frequent commands launcher picker |
| `<leader>km` | `open_keymaps()` | Open Keymap Explorer tab in Cockpit HUD |
| `<leader>kr` | `open_remap()` | Open interactive runtime keymap remapper |
| `<leader>ks` | `view_stats()` | Display command execution frequency analytics |
| `<leader>ke` | `export_overrides()` | Export keymap overrides to standalone Lua file |

---

## ⚡ User Commands

- `:SuperKeychord [all|normal|visual|insert|terminal|buffer]` — Open interactive keychord picker
- `:SuperKeychordNormal` — Search normal mode keychords
- `:SuperKeychordBuffer` — Search buffer-local keychords
- `:CmdCockpit` — Open 3-tab Command Cockpit & Keymap Hub
- `:CmdFrequent` — Launch frequent commands picker
- `:CmdKeymaps [mode]` — Inspect and browse active keymaps
- `:CmdRemap [mode] [old_lhs] [new_lhs]` — Remap a keybinding at runtime
- `:CmdResetOverrides` — Reset all custom keymap overrides to defaults
- `:CmdExportOverrides [path]` — Export active overrides to a Lua file
- `:CmdStats` — View command execution frequency analytics

---

## 🧪 Running Tests

```bash
nvim --headless -u NONE --cmd "set rtp+=." -l tests/test_super_keychord_spec.lua
```
