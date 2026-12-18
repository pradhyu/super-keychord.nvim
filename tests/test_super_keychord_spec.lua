-- Tests for super-keychord.nvim (including merged cmd-cockpit capabilities)
local sk = require("super_keychord")
local cp = require("cmd_cockpit")
local keychords = require("super_keychord.core.keychords")
local tracker = require("super_keychord.core.tracker")
local stats = require("super_keychord.core.stats")
local overrides = require("super_keychord.core.overrides")

local function assert_true(cond, msg)
  if not cond then
    error("ASSERTION FAILED: " .. (msg or "expected true"))
  end
end

local function assert_eq(a, b, msg)
  if a ~= b then
    error(string.format("ASSERTION FAILED: expected '%s', got '%s' (%s)", tostring(b), tostring(a), msg or ""))
  end
end

local tmp_state = vim.fn.tempname()
vim.fn.mkdir(tmp_state, "p")

print(">>> [Test 1] Setup SuperKeychord (Unified)...")
sk.setup({
  default_mode = "all",
  include_buffer_local = true,
  include_plug_maps = false,
  execute_on_select = false,
  storage_dir = tmp_state,
})
assert_eq(sk, cp, "cmd_cockpit shim should delegate directly to super_keychord")
print("✓ SuperKeychord & cmd_cockpit shim initialized")

print(">>> [Test 2] Keychord Normalization...")
local d1, c1 = keychords.normalize_chord(" fe")
assert_eq(d1, "<leader>fe", "Leading space normalizes to <leader>")
assert_eq(c1, "leaderfe", "Clean chord strips brackets and lowers case")

local d2, c2 = keychords.normalize_chord("<Space>w")
assert_eq(d2, "<leader>w", "<Space> normalizes to <leader>")
assert_eq(c2, "leaderw", "Clean chord removes brackets")

local d3, _ = keychords.normalize_chord("\27")
assert_eq(d3, "<Esc>", "Escape byte normalizes to <Esc>")
print("✓ Chord normalization passed")

print(">>> [Test 3] Collect & Search Keychords...")
vim.keymap.set("n", "<leader>tst", "<cmd>echo 'test'<cr>", { desc = "Test Super Keychord Map" })
vim.keymap.set("v", "<leader>vmp", "<cmd>echo 'visual'<cr>", { desc = "Visual Test Map" })

local all = sk.get_keychords("all")
assert_true(#all > 0, "Should collect at least 1 keychord")

local found_test = false
for _, entry in ipairs(all) do
  if entry.display_lhs == "<leader>tst" then
    found_test = true
    assert_eq(entry.desc, "Test Super Keychord Map", "Description must match")
    assert_eq(entry.mode, "n", "Mode must be 'n'")
  end
end
assert_true(found_test, "Custom test keychord must be found in results")

local search_hits = sk.search_keymaps("Super Keychord", "n")
assert_true(#search_hits >= 1, "search_keymaps should match by description")
print("✓ Keychord collection & search passed")

print(">>> [Test 4] Filter by Mode...")
local n_maps = sk.get_keychords("n")
for _, entry in ipairs(n_maps) do
  assert_eq(entry.mode, "n", "All returned entries must be normal mode")
end
print("✓ Mode filtering passed")

print(">>> [Test 5] Commands and Module Exports (SuperKeychord + CmdCockpit)...")
assert_true(type(sk.open) == "function", "sk.open is a function")
assert_true(type(sk.open_normal) == "function", "sk.open_normal is a function")
assert_true(type(sk.open_buffer) == "function", "sk.open_buffer is a function")
assert_true(type(sk.open_cockpit) == "function", "sk.open_cockpit is a function")
assert_true(type(sk.set_override) == "function", "sk.set_override is a function")
assert_true(type(sk.export_overrides) == "function", "sk.export_overrides is a function")
assert_true(vim.fn.exists(":SuperKeychord") == 2, ":SuperKeychord command exists")
assert_true(vim.fn.exists(":SuperKeychordNormal") == 2, ":SuperKeychordNormal command exists")
assert_true(vim.fn.exists(":CmdCockpit") == 2, ":CmdCockpit command exists")
assert_true(vim.fn.exists(":CmdFrequent") == 2, ":CmdFrequent command exists")
assert_true(vim.fn.exists(":CmdRemap") == 2, ":CmdRemap command exists")
assert_true(vim.fn.exists(":CmdExportOverrides") == 2, ":CmdExportOverrides command exists")
print("✓ Exports and user commands verified")

print(">>> [Test 6] Keychord Frecency Tracking & Top Boost...")
tracker.stats = {}
tracker.record_usage("<leader>tst", true)
tracker.record_usage("<leader>tst", true)
local rec = tracker.get_record("<leader>tst")
assert_true(rec ~= nil, "Record exists")
assert_eq(rec.count, 2, "Count is 2")

local sorted = sk.get_keychords("n")
assert_eq(sorted[1].display_lhs, "<leader>tst", "Most used keychord must be ranked at top #1")
assert_true(sorted[1].usage_count >= 2, "Usage count matches")
print("✓ Frecency tracking & top ranking verified")

print(">>> [Test 7] Command Cockpit Stats, Pinning & Statusline...")
stats.records = {}
sk.record_command("Lazy sync", "cmd")
sk.record_command("Lazy sync", "cmd")
sk.record_command("Mason", "cmd")
local pinned = sk.toggle_pin("Mason")
assert_true(pinned, "Mason should be pinned")
local top = sk.get_top_commands(5)
assert_eq(top[1].id, "Mason", "Pinned command should rank #1")
assert_eq(top[2].id, "Lazy sync", "Second command should be Lazy sync")
local sl = sk.statusline()
assert_true(sl:find("Mason", 1, true) ~= nil, "Statusline should include top command")
print("✓ Cockpit stats, pinning & statusline verified")

print(">>> [Test 8] Runtime Keymap Overrides & Lua Export...")
local ok, _ = sk.set_override("n", "<leader>tst", "<leader>ts2", "<cmd>echo 'test'<cr>", "Remapped Test")
assert_true(ok, "set_override should succeed")
local export_path = tmp_state .. "/keymap_overrides.lua"
local exp_ok, _ = sk.export_overrides(export_path)
assert_true(exp_ok, "export_overrides should succeed")
assert_true(vim.fn.filereadable(export_path) == 1, "Exported Lua file should exist")
sk.reset_overrides()
assert_eq(next(overrides.overrides), nil, "reset_overrides should clear all overrides")
print("✓ Runtime keymap overrides & export verified")

vim.fn.delete(tmp_state, "rf")

print("\n==============================================")
print("🎉 ALL SUPER-KEYCHORD TESTS PASSED! 🎉")
print("==============================================")
