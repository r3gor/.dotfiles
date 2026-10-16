-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Diff highlights (DiffAdd/DiffChange/DiffDelete/DiffText) are barely
-- visible on most of the colorschemes cycled in plugins/colorscheme.lua.
-- Re-applied on every ColorScheme event so it survives switching between
-- them; diffview.nvim derives its own red/green from DiffDelete/DiffAdd, so
-- this also intensifies Diffview panes, not just plain `:diffthis`/fugitive.
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("intensify_diff_colors", { clear = true }),
  callback = function()
    vim.api.nvim_set_hl(0, "DiffAdd", { bg = "#1c4b2c" })
    vim.api.nvim_set_hl(0, "DiffDelete", { bg = "#5a1e1e" })
    vim.api.nvim_set_hl(0, "DiffChange", { bg = "#1f3a5c" })
    vim.api.nvim_set_hl(0, "DiffText", { bg = "#2f6fdb", bold = true })
  end,
})
vim.cmd("doautocmd ColorScheme")

-- The `~` end-of-buffer fillchar (fillchars.eob) is invisible on some
-- colorschemes because their EndOfBuffer highlight matches Normal's
-- background exactly. Recompute it on every ColorScheme event as a
-- lightened version of the active background, so it stays faintly visible
-- no matter which of the themes in plugins/colorscheme.lua is active.
local function lighten(hex, amount)
  local n = tonumber(hex:sub(2), 16)
  local r = math.min(255, math.floor(n / 65536) % 256 + amount)
  local g = math.min(255, math.floor(n / 256) % 256 + amount)
  local b = math.min(255, n % 256 + amount)
  return string.format("#%02x%02x%02x", r, g, b)
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("visible_end_of_buffer", { clear = true }),
  callback = function()
    local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
    if not normal.bg then
      return
    end
    vim.api.nvim_set_hl(0, "EndOfBuffer", { fg = lighten(string.format("#%06x", normal.bg), 40) })
  end,
})
vim.cmd("doautocmd ColorScheme")

-- Diffview's file panel forces its cursorline to stay visible even when the
-- panel isn't the focused window (see file_panel.lua's winhighlight remap:
-- "CursorLine:DiffviewCursorLine"), so you can tell which file is open while
-- looking at the diff pane instead. But `DiffviewCursorLine` links to plain
-- `CursorLine` by default, which is barely visible on most of the
-- colorschemes cycled in plugins/colorscheme.lua (confirmed: #131c2b on a
-- #0e1117 background). Override just this group -- not global CursorLine --
-- so normal buffers keep their usual cursorline.
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("visible_diffview_cursorline", { clear = true }),
  callback = function()
    vim.api.nvim_set_hl(0, "DiffviewCursorLine", { bg = "#2c4870", bold = true })
  end,
})
vim.cmd("doautocmd ColorScheme")

-- persistence.nvim's `:mksession` can't reconstruct a Diffview tab on
-- restore: its `diffview://...` buffers only render through a live DiffView
-- object tied to the specific `:DiffviewOpen` invocation that created them,
-- which isn't part of the session file. Restoring one just leaves an empty/
-- broken buffer behind. Close any open Diffview views right before the
-- session is written, so they're never captured in the first place.
vim.api.nvim_create_autocmd("User", {
  pattern = "PersistenceSavePre",
  group = vim.api.nvim_create_augroup("close_diffview_before_session_save", { clear = true }),
  callback = function()
    local ok, lib = pcall(require, "diffview.lib")
    if not ok then
      return
    end
    -- close() mutates lib.views, so iterate over a copy
    for _, view in ipairs({ unpack(lib.views) }) do
      pcall(view.close, view)
    end
  end,
})
