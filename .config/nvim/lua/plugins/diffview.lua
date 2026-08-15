return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles", "DiffviewFocusFiles" },
  keys = {
    { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diffview Open" },
    { "<leader>gD", "<cmd>DiffviewClose<cr>", desc = "Diffview Close" },
    { "<leader>gh", "<cmd>DiffviewFileHistory<cr>", desc = "Diffview File History (repo)" },
    { "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview File History (current file)" },
  },
  opts = {
    enhanced_diff_hl = true,
    view = {
      default = { layout = "diff2_horizontal" },
      merge_tool = { layout = "diff3_horizontal" },
    },
    keymaps = {
      -- Free up <tab>/<s-tab> so the global tabnext/tabprev keymaps keep
      -- working while inside a Diffview tab; use ]f/[f instead.
      view = {
        ["<tab>"] = false,
        ["<s-tab>"] = false,
        ["]f"] = function()
          require("diffview.actions").select_next_entry()
        end,
        ["[f"] = function()
          require("diffview.actions").select_prev_entry()
        end,
      },
      file_panel = {
        ["<tab>"] = false,
        ["<s-tab>"] = false,
        ["]f"] = function()
          require("diffview.actions").select_next_entry()
        end,
        ["[f"] = function()
          require("diffview.actions").select_prev_entry()
        end,
      },
      file_history_panel = {
        ["<tab>"] = false,
        ["<s-tab>"] = false,
        ["]f"] = function()
          require("diffview.actions").select_next_entry()
        end,
        ["[f"] = function()
          require("diffview.actions").select_prev_entry()
        end,
      },
    },
  },
}
