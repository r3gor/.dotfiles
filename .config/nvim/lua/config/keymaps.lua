-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local keymap = vim.keymap
local opts = { noremap = true, silent = true }

-- Select all text in the buffer
keymap.set("n", "<C-a>", "gg<S-v>G")

-- Jumplist
keymap.set("n", "<C-m>", "<C-i>", opts)

-- Increment/decrement numbers
keymap.set("n", "+", "<C-a>")
keymap.set("n", "-", "<C-x>")

-- Copy buffer path
-- Inside a Diffview buffer `%:p` resolves to the virtual `diffview://...`
-- URI, not the real file on disk, so resolve through diffview's FileEntry
-- when we're in one of its buffers.
local function diffview_cur_file()
  local ok, lib = pcall(require, "diffview.lib")
  if not ok then
    return nil
  end
  local view = lib.get_current_view()
  local file = view and view:infer_cur_file()
  return file and file.absolute_path or nil
end

keymap.set("n", "<leader>cpf", function()
  local file_path = diffview_cur_file() or vim.fn.expand("%:p")
  vim.api.nvim_command(string.format(":silent :let @+='%s'", file_path))
  vim.api.nvim_command(string.format("echo 'Copied: %s'", file_path))
end, opts)

keymap.set("n", "<leader>cpr", function()
  local absolute = diffview_cur_file()
  local file_path = absolute and vim.fn.fnamemodify(absolute, ":.") or vim.fn.expand("%:~:.")
  vim.api.nvim_command(string.format(":silent :let @+='%s'", file_path))
  vim.api.nvim_command(string.format("echo 'Copied: %s'", file_path))
end, opts)

keymap.set("n", "g[", function()
  local ok, navic = pcall(require, "nvim-navic")
  if not ok or not navic.is_available() then
    vim.notify("No context available", vim.log.levels.INFO)
    return
  end

  local data = navic.get_data()
  if not data or vim.tbl_isempty(data) then
    vim.notify("No context available", vim.log.levels.INFO)
    return
  end

  local function jump(item)
    vim.cmd("normal! m'")
    vim.api.nvim_win_set_cursor(0, {
      item.scope.start.line,
      item.scope.start.character,
    })
    vim.cmd("normal! zzzv")
  end

  local items = {}
  local buf = vim.api.nvim_get_current_buf()
  local file = vim.api.nvim_buf_get_name(buf)
  local ft = vim.bo[buf].filetype
  local kinds = LazyVim.config.icons.kinds
  local react_filetypes = {
    javascriptreact = true,
    typescriptreact = true,
    jsx = true,
    tsx = true,
  }
  local function symbol_icon(item, kind)
    local line = vim.api.nvim_buf_get_lines(buf, item.scope.start.line - 1, item.scope.start.line, false)[1] or ""
    local arrow = line:find("=>", 1, true) ~= nil
    local variable_like = kind == "Variable" or kind == "Constant"
    local react_component = react_filetypes[ft] and item.name:match("^%u") ~= nil

    if react_component and (arrow or kind == "Function" or variable_like) then
      return " ", "Class"
    end
    if variable_like and arrow then
      return kinds.Function or "󰊕 ", "Function"
    end
    return kinds[kind] or "", kind
  end
  local context = {}
  for _, item in ipairs(data) do
    context[#context + 1] = item
  end

  for level, item in ipairs(context) do
    local kind = vim.lsp.protocol.SymbolKind[item.kind] or "Unknown"
    local icon, icon_kind = symbol_icon(item, kind)
    local indent = string.rep("  ", level - 1)
    items[#items + 1] = {
      text = indent .. item.name,
      name = item.name,
      level = level,
      kind = kind,
      lsp_kind = kind,
      icon = icon,
      icon_kind = icon_kind,
      item = item,
      buf = buf,
      file = file,
      pos = { item.scope.start.line, item.scope.start.character },
      end_pos = { item.scope["end"].line, item.scope["end"].character },
      preview = "file",
      preview_title = icon .. " " .. item.name,
    }
  end

  if Snacks and Snacks.picker then
    local function preview_scroll(picker, delta)
      if not picker.preview.win:valid() then
        return
      end

      vim.api.nvim_win_call(picker.preview.win.win, function()
        local view = vim.fn.winsaveview()
        local line_count = vim.api.nvim_buf_line_count(0)
        view.topline = math.max(1, math.min(line_count, view.topline + delta))
        vim.fn.winrestview(view)
      end)
    end

    Snacks.picker.pick({
      title = "Context",
      items = items,
      preview = "preview",
      on_show = function(picker)
        picker.list:view(#items)
      end,
      layout = {
        layout = {
          box = "horizontal",
          backdrop = false,
          width = 0.8,
          height = 0.55,
          border = "none",
          {
            box = "vertical",
            width = 0.35,
            { win = "list", title = " Context ", title_pos = "center", border = true },
            { win = "input", height = 1, border = true, title = "{title} {live} {flags}", title_pos = "center" },
          },
          {
            win = "preview",
            title = "{preview:Preview}",
            width = 0.65,
            border = true,
            title_pos = "center",
          },
        },
      },
      actions = {
        preview_scroll_down_short = function(picker)
          preview_scroll(picker, 3)
        end,
        preview_scroll_up_short = function(picker)
          preview_scroll(picker, -3)
        end,
      },
      win = {
        input = {
          keys = {
            ["<c-d>"] = { "preview_scroll_down_short", mode = { "i", "n" } },
            ["<c-u>"] = { "preview_scroll_up_short", mode = { "i", "n" } },
          },
        },
        list = {
          keys = {
            ["<c-d>"] = "preview_scroll_down_short",
            ["<c-u>"] = "preview_scroll_up_short",
          },
        },
      },
      format = function(item, picker)
        local ret = {}
        local indent = string.rep("  ", item.level - 1)
        local kind = item.icon_kind or item.lsp_kind or "Unknown"
        local icon = item.icon or picker.opts.icons.kinds[kind] or kinds[kind] or ""
        ret[#ret + 1] = { indent }
        ret[#ret + 1] = { icon, "SnacksPickerIcon" .. kind }
        ret[#ret + 1] = { " " }
        ret[#ret + 1] = { item.name }
        return ret
      end,
      confirm = function(picker, item)
        picker:close()
        if item and item.item then
          jump(item.item)
        end
      end,
    })
  else
    vim.ui.select(data, {
      prompt = "Context",
      format_item = function(item)
        return item.name
      end,
    }, function(item)
      if item and item.scope and item.scope.start then
        jump(item)
      end
    end)
  end
end, vim.tbl_extend("force", opts, { desc = "Select Navic Context" }))

-- New tab
keymap.set("n", "te", ":tabedit", opts)
keymap.set("n", "<tab>", ":tabnext<Return>", opts)
keymap.set("n", "<s-tab>", ":tabprev<Return>", opts)

-- paste no replace current pasting register
vim.keymap.set("x", "p", function()
  return 'pgv"' .. vim.v.register .. "y"
end, { remap = false, expr = true })

keymap.set({ "n", "v" }, "<M-l>", "4zl", opts)
keymap.set({ "n", "v" }, "<M-h>", "4zh", opts)
