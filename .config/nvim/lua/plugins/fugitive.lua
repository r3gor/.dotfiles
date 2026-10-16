return {
  "tpope/vim-fugitive",
  cmd = { "Git", "Gdiffsplit", "Gvdiffsplit", "Gread", "Gwrite", "Gclog", "Gblame" },
  keys = {
    { "<leader>gs", "<cmd>Git<cr>", desc = "Fugitive Status" },
  },
}
