return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles", "DiffviewFocusFiles" },
  keys = {
    { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diffview Open" },
    { "<leader>gD", "<cmd>DiffviewClose<cr>", desc = "Diffview Close" },
    { "<leader>gh", "<cmd>DiffviewFileHistory<cr>", desc = "Diffview File History (repo)" },
    { "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview File History (current file)" },
  },
  opts = function()
    -- Path copy for Diffview buffers is handled by the global <leader>cpf /
    -- <leader>cpr in config/keymaps.lua (they detect diffview and resolve
    -- the real on-disk path instead of the virtual diffview:// URI).

    -- Bring focus to the file panel *and* sync its cursor to whatever file
    -- is currently open in the diff, so <leader>e always lands on the right
    -- entry instead of wherever the panel cursor was last left.
    local function focus_files_synced()
      local view = require("diffview.lib").get_current_view()
      if view and view.panel then
        view.panel:highlight_cur_file()
        view.panel:focus()
      end
    end

    local function next_hunk()
      vim.cmd("normal! ]c")
    end

    local function prev_hunk()
      vim.cmd("normal! [c")
    end

    -- LazyVim's global <S-h>/<S-l> (bprevious/bnext), native <C-^> (alternate
    -- buffer), and native <C-o> (jumplist back) all fall through into
    -- Diffview windows since Diffview doesn't map them itself, swapping the
    -- window's buffer for some unrelated one and desyncing Diffview's
    -- internal layout -- looks like the diff "broke". <C-o> is not obviously
    -- risky (a fresh window's jumplist looks empty), but verified
    -- empirically that a new Diffview tab actually inherits the *full*
    -- jumplist of whatever window you ran :DiffviewOpen from, real unrelated
    -- buffers included. Block all of these as no-ops in every
    -- Diffview-managed buffer.
    --
    -- Deliberately NOT blocking <C-i> (jumplist forward): on most terminals
    -- it sends the exact same byte as <Tab>, and Neovim resolves a bare Tab
    -- keypress against *either* mapping -- a buffer-local <C-i> map wins
    -- even when <tab> itself is left unmapped (`false`, to fall through to
    -- the global tabnext below), which silently ate real Tab presses.
    -- Verified via nvim_feedkeys before adding this note.
    local function block()
    end

    -- LazyVim's global <leader>bd (Snacks.bufdelete) only skips buffers with
    -- unsaved changes, not by buftype -- Diffview buffers are never
    -- "modified", so it happily deletes them out from under the layout.
    -- Redirect to the actual "close this" action: :DiffviewClose.
    local function close_diffview_view()
      vim.cmd("DiffviewClose")
    end

    local function resize_files(delta)
      return function()
        vim.cmd("vertical resize " .. (delta > 0 and "+" or "") .. delta)
      end
    end

    -- Open the real on-disk file (full LSP: gd, gr, diagnostics) next to the
    -- diff, so you can navigate the actual codebase and jump back. `botright`
    -- pins the position (far-right column / bottom row spanning the whole
    -- editor) regardless of where inside the diff layout it's triggered from.
    local function open_real_file(split_cmd)
      return function()
        local view = require("diffview.lib").get_current_view()
        local file = view and view:infer_cur_file()
        if not file then
          return
        end

        -- Only meaningful if `file` is the one currently shown in the diff
        -- (not just highlighted in the file panel without being opened) --
        -- read straight from the diff's main window, same as Diffview's own
        -- goto_file actions do, so it works whether you triggered this from
        -- the diff pane or from the file panel.
        local cursor
        if file == view.cur_entry then
          local win = view.cur_layout:get_main_win()
          cursor = vim.api.nvim_win_get_cursor(win.id)
        end

        vim.cmd(split_cmd)
        local temp_bufnr = vim.api.nvim_get_current_buf()
        file.layout:restore_winopts()
        vim.cmd("keepalt edit " .. vim.fn.fnameescape(file.absolute_path))
        if temp_bufnr ~= vim.api.nvim_get_current_buf() then
          pcall(vim.api.nvim_buf_delete, temp_bufnr, { force = true })
        end
        if cursor then
          pcall(vim.api.nvim_win_set_cursor, 0, cursor)
        end
      end
    end

    return {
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
          ["]]"] = function()
            require("diffview.actions").select_next_entry()
          end,
          ["[["] = function()
            require("diffview.actions").select_prev_entry()
          end,
          -- Vim's native diff-mode hunk jump, under gitsigns-style names.
          ["]h"] = next_hunk,
          ["[h"] = prev_hunk,
          ["<leader>e"] = focus_files_synced,
          ["|"] = open_real_file("botright vnew"),
          ["-"] = open_real_file("botright new"),
          ["t"] = open_real_file("tabnew"),
          ["<S-h>"] = block,
          ["<S-l>"] = block,
          ["<C-^>"] = block,
          ["<C-o>"] = block,
          ["<leader>bd"] = close_diffview_view,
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
          ["]]"] = function()
            require("diffview.actions").select_next_entry()
          end,
          ["[["] = function()
            require("diffview.actions").select_prev_entry()
          end,
          ["<leader>e"] = focus_files_synced,
          ["<S-h>"] = block,
          ["<S-l>"] = block,
          ["<C-^>"] = block,
          ["<C-o>"] = block,
          ["<leader>bd"] = close_diffview_view,
          -- Only <cr> opens the diff *and* moves focus into it. `o`/`l`
          -- keep the default select_entry behavior (open, stay in panel).
          ["<cr>"] = function()
            require("diffview.actions").focus_entry()
          end,
          -- Grow/shrink the file panel split (it's a plain vertical split,
          -- so <C-w>>/<C-w>< also work from anywhere; these are shortcuts
          -- that don't require the <C-w> prefix while focused on the panel).
          [">"] = resize_files(5),
          ["<"] = resize_files(-5),
          ["|"] = open_real_file("botright vnew"),
          ["-"] = open_real_file("botright new"),
          ["t"] = open_real_file("tabnew"),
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
          ["]]"] = function()
            require("diffview.actions").select_next_entry()
          end,
          ["[["] = function()
            require("diffview.actions").select_prev_entry()
          end,
          ["<S-h>"] = block,
          ["<S-l>"] = block,
          ["<C-^>"] = block,
          ["<C-o>"] = block,
          ["<leader>bd"] = close_diffview_view,
        },
      },
    }
  end,
}
