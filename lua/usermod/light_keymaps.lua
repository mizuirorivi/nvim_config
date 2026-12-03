-- Which-key + keymap search for the light profile.
--
-- The full profile uses plugins/which-key.lua, which also loads telescope
-- extensions (bookmarks / notify). Telescope is intentionally excluded from
-- the light profile, so this lightweight variant provides the space-triggered
-- menu, the keymap search, and the `space f` find menu using only plugins
-- available here (fzf-lua, toggleterm).

local M = {}

function M.setup()
  local wk = require("which-key")

  wk.setup({ triggers = { "<space>" } })

  local function search_keymaps()
    require("fzf-lua").keymaps()
  end

  local function find_files()
    require("fzf-lua").files()
  end

  local function recent_files()
    require("fzf-lua").oldfiles()
  end

  local function find_buffers()
    require("fzf-lua").buffers()
  end

  local function show_notifications()
    require("usermod.mynotify").show_saved_notifications_fzf()
  end

  local function pick_window()
    require("nvim-window").pick()
  end

  -- `<leader>k` (space+k) and `\k` (localleader+k).
  vim.keymap.set("n", "<leader>k", search_keymaps, { desc = "Search Keymaps" })
  vim.keymap.set("n", "<localleader>k", search_keymaps, { desc = "Search Keymaps" })

  -- `space f` find menu: fzf-lua equivalents of the full profile's telescope
  -- entries (ff / fr / fb / fn), since telescope is not part of this profile.
  vim.keymap.set("n", "<leader>ff", find_files, { desc = "Find Files" })
  vim.keymap.set("n", "<leader>fr", recent_files, { desc = "Recent Files" })
  vim.keymap.set("n", "<leader>fb", find_buffers, { desc = "Buffers" })
  vim.keymap.set("n", "<leader>fn", show_notifications, { desc = "Show Notifications" })
  vim.keymap.set("n", "<leader>fN", show_notifications, { desc = "Show Notifications" })

  -- Window picker: `space w` (same as the full profile) and `\w` (localleader).
  vim.keymap.set("n", "<leader>w", pick_window, { desc = "Pick Window" })
  vim.keymap.set("n", "<localleader>w", pick_window, { desc = "Pick Window" })

  wk.add({
    { "<leader>k", desc = "Search Keymaps" },
    { "<localleader>k", desc = "Search Keymaps" },
    { "<leader>f", group = "Find" },
    { "<leader>ff", desc = "Find Files" },
    { "<leader>fr", desc = "Recent Files" },
    { "<leader>fb", desc = "Buffers" },
    { "<leader>fn", desc = "Show Notifications" },
    { "<leader>fN", desc = "Show Notifications" },
    { "<leader>w", desc = "Pick Window" },
    { "<localleader>w", desc = "Pick Window" },
    { "<leader>s", group = "Terminal" },
    { "<leader>ss", desc = "Toggle Terminal" },
    { "<leader>?", function() wk.show({}) end, desc = "Show Keymaps (which-key)" },
  })
end

return M
