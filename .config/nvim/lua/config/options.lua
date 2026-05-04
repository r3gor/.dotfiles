-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Make nvm-managed node/npx visible to nvim (needed for markdown-preview.nvim, etc.)
local nvm_dir = vim.fn.expand("~/.nvm/versions/node")
local default_alias = vim.trim(vim.fn.system("cat ~/.nvm/alias/default 2>/dev/null"))
if default_alias ~= "" then
  -- resolve partial alias like "20" to full version folder
  local version = vim.trim(vim.fn.system("ls " .. nvm_dir .. " | grep '^v" .. default_alias .. "' | tail -1"))
  if version ~= "" then
    vim.env.PATH = nvm_dir .. "/" .. version .. "/bin:" .. vim.env.PATH
  end
end

-- wrap enabled by default
vim.opt.wrap = true
vim.g.autoformat = false
vim.o.exrc = true
-- vim.o.signcolumn = "no"
vim.opt.fillchars:append({ eob = "~" })
vim.opt.list = true
vim.opt.listchars = {
  tab = "▸ ", -- Muestra un símbolo seguido de un espacio para tabulaciones
  trail = "·", -- Muestra un punto para los espacios en blanco al final de la línea
  extends = ">", -- Muestra un '>' al final de la línea que se extiende más allá del borde
  precedes = "<", -- Muestra un '<' al comienzo de una línea que se extiende más allá del borde
  nbsp = "␣", -- Muestra un símbolo especial para los espacios no separables
  eol = "↲",
  -- space = ".",
}

vim.o.showtabline = 1
vim.g.markdown_folding = 1
vim.o.laststatus = 2
vim.o.scrolloff = 3
vim.g.lazyvim_prettier_needs_config = false
