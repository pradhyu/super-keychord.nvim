# Architecture & Specification — `super-keychord.nvim`

`super-keychord.nvim` unifies interactive keychord discovery (`super_keychord`) and command/keymap cockpit management (`cmd_cockpit`) into a single plugin backed by one keystroke/command listener and one normalized keymap engine.

## Module Layout

```text
lua/
├── super_keychord/
│   ├── init.lua               # Unified public API (keychord picker + cockpit + remapper)
│   ├── config.lua             # Unified configuration defaults and setup()
│   ├── core/
│   │   ├── keychords.lua      # Normalized keymap collector, search, collision detector & executor
│   │   ├── tracker.lua        # Keychord usage frecency store (debounced async libuv JSON I/O)
│   │   ├── stats.lua          # Command & shortcut frecency store (debounced async libuv JSON I/O)
│   │   ├── listener.lua       # Single unified vim.on_key + CmdlineLeave tracker with O(1) prefix cache
│   │   └── overrides.lua      # Runtime keymap override manager & Lua config exporter
│   └── ui/
│       ├── picker.lua         # Snacks / Telescope / vim.ui.select keychord & frequent command pickers
│       ├── hud.lua            # 3-tab Cockpit HUD (Frequent Commands | Keymap Explorer | Overrides)
│       ├── remap_modal.lua    # Collision-aware interactive keymap remapper
│       └── statusline.lua     # O(1) cached statusline top-command summary
└── cmd_cockpit/               # Thin backwards-compatible shims delegating to super_keychord.*
plugin/
└── super_keychord.lua         # Lazy-proxied command & default keymap registration
```

## Key Design Invariants

1. **Single `vim.on_key` Listener**: `super_keychord.core.listener` maintains one per-`(mode, buf)` keymap lookup + O(1) prefix set cache invalidated on `BufEnter`, `BufDelete`, `LspAttach`, and override changes (with a 3s TTL). Every matched chord updates both keychord picker frecency (`tracker`) and cockpit shortcut history (`stats`) in one pass.
2. **Zero Blocking Disk I/O During Typing**: Both `tracker` and `stats` debounce JSON writes (5s) via `vim.uv.fs_open`/`fs_write` and flush synchronously only on `VimLeavePre`.
3. **Transparent Legacy State Migration**: On first load, `stats` and `overrides` check `stdpath("state")/super-keychord/` and fall back to reading `stdpath("state")/cmd-cockpit/` if present.
4. **Full Backwards Compatibility**: Existing `require("cmd_cockpit")` calls and `:Cmd*` user commands remain supported without double-registering listeners or commands.
