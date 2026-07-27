return {
  {

    "stevearc/oil.nvim",
    ---@module 'oil'
    ---@type oil.SetupOpts
    opts = {
      default_file_explorer = true,
      cleanup_delay_ms = nil,
      buf_options = {
        buflisted = true,
        -- buftype = "",
        bufhidden = "hide",
      },
      restore_buffers = true,
      win_options = {
        winbar = "%{v:lua.require('oil').get_current_dir()}",
        signcolumn = "yes:2",
      },
      keymaps = {
        ["g?"] = "actions.show_help",
        ["<CR>"] = "actions.select",
        ["|"] = { "actions.select", opts = { vertical = true }, desc = "Open the entry in a vertical split" },
        ["-"] = { "actions.select", opts = { horizontal = true }, desc = "Open the entry in a horizontal split" },
        -- ["<Space><Tab>"] = { "actions.select", opts = { tab = true }, desc = "Open the entry in new tab" },
        ["<C-p>"] = "actions.preview",
        ["<C-c>"] = "actions.close",
        ["<C-r>"] = "actions.refresh",
        ["<Backspace>"] = "actions.parent",
        ["_"] = "actions.open_cwd",
        ["`"] = "actions.cd",
        ["~"] = { "actions.cd", opts = { scope = "tab" }, desc = ":tcd to the current oil directory", mode = "n" },
        ["gs"] = "actions.change_sort",
        ["gx"] = "actions.open_external",
        ["g."] = "actions.toggle_hidden",
        ["g\\"] = "actions.toggle_trash",
      },
      use_default_keymaps = false,

      view_options = {
        show_hidden = true,
      },
    },
    -- config = function(opts)
    --   local keymap = vim.keymap
    --   keymap.set("n", "<leader>e", "<cmd>vsplit | Oil<CR>", { desc = "Open Oil" })
    --   require("oil").setup(opts)
    -- end,
    -- Optional dependencies
    dependencies = { { "nvim-mini/mini.icons", opts = {} } },
    -- dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if prefer nvim-web-devicons
    keys = {
      {
        "<leader>ee",
        "<cmd>Oil<CR>",
        desc = "Open Oil",
      },
      {
        "<leader>e<tab>",
        "<cmd>tabnew +Oil<CR>",
        desc = "Open Oil",
      },
      {
        "<leader>e|",
        -- vert vs vsplit ??
        "<cmd>vsplit +Oil<CR>",
        desc = "Open Oil",
      },
      {
        "<leader>e-",
        "<cmd>split +Oil<CR>",
        desc = "Open Oil",
      },
    },
  },
  {
    "refractalize/oil-git-status.nvim",
    dependencies = {
      "stevearc/oil.nvim",
    },
    config = true,
  },
}
