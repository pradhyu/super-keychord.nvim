-- Backwards-compatible shim: delegates to super_keychord.core.keychords
local keychords = require("super_keychord.core.keychords")
return {
  get_keymaps = keychords.get_keymaps,
  search_keymaps = keychords.search_keymaps,
  find_collisions = keychords.find_collisions,
}
