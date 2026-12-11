return {
  {
    "tpope/vim-fugitive",
    enabled = true,
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "Git", "G" },
    keys = {
      { "<Leader>gg", "<Cmd>Git<CR>", desc = "Git: fugitive" },
      { "<Leader>gv", "<Cmd>vert Git<CR>", desc = "Git: fugitive vertical" },
      { "gh", "<Cmd>diffget //2<CR>", desc = "Git: fugitive accept ours" },
      { "gl", "<Cmd>diffget //3<CR>", desc = "Git: fugitive accept theirs" },
    },
  },
  {
    "muleyuck/conflux.nvim",
    event = "BufReadPost",
    opts = {
      -- default hexes are dark-only; link Diff* so light/dark both stay readable
      highlights = {
        -- ours = HEAD (already here); theirs = incoming
        ours = { link = "DiffText" },
        ours_marker = { link = "DiffText" },
        ancestor = { link = "DiffChange" },
        ancestor_marker = { link = "DiffChange" },
        separator = { link = "DiffChange" },
        theirs = { link = "DiffAdd" },
        theirs_marker = { link = "DiffAdd" },
        keymap_hint = { link = "Comment" },
        all_keymap_hint = { link = "Comment" },
      },
      -- plugin qf uses cwd's git root; we open from the buffer's repo instead
      quickfix_keymaps = { open = false },
    },
    keys = {
      {
        "<Leader>cq",
        function()
          local file = vim.api.nvim_buf_get_name(0)
          local dir = (file ~= "" and vim.fn.fnamemodify(file, ":p:h")) or vim.fn.getcwd()
          local root = vim.fs.root(dir, { ".git" }) or dir
          local buf = vim.api.nvim_get_current_buf()
          local had_bcd = vim.fn.haslocaldir(-1, -1, buf) == 1
          local prev = vim.fn.getcwd(-1, -1, buf)
          vim.cmd.bcd(vim.fn.fnameescape(root))
          local ok, err = pcall(function()
            require("conflux.quickfix").quickfix()
          end)
          vim.api.nvim_buf_call(buf, function()
            if had_bcd then
              vim.cmd.bcd(vim.fn.fnameescape(prev))
            else
              vim.cmd("bcd!")
            end
          end)
          if not ok then
            error(err, 0)
          end
        end,
        desc = "Conflux: conflict quickfix (buffer repo)",
      },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      on_attach = function(buffer)
        local gs = require("gitsigns")

        local function map(mode, l, r, desc)
          vim.keymap.set(mode, l, r, { buffer = buffer, desc = desc })
        end

        -- stylua: ignore start
        -- navigation
        map("n", "]h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next Hunk")
        map("n", "[h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Prev Hunk")
        -- actions
        map("n", "<Leader>ghb", function() gs.blame_line({ full = true }) end, "Blame Line")
        map("n", "<Leader>ghd", gs.diffthis, "Diff This")
        map("n", "<Leader>ghD", function() gs.diffthis("~") end, "Diff This ~")
        map("n", "<Leader>ghp", gs.preview_hunk, "Preview Hunk")
        map("n", "<Leader>ghq", gs.setqflist, "Quickfix List")
        map("n", "<Leader>ghr", gs.reset_hunk, "Reset Hunk")
        map("n", "<Leader>ghs", gs.stage_hunk, "Stage Hunk")
        map("v", "<Leader>ghr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset Hunk")
        map("v", "<Leader>ghs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage Hunk")
        map("n", "<Leader>ghR", gs.reset_buffer, "Reset Buffer")
        map("n", "<Leader>ghS", gs.stage_buffer, "Stage Buffer")
        map("n", "<Leader>ghu", gs.undo_stage_hunk, "Undo Stage Hunk")
        -- toggles
        map('n', '<leader>gtd', gs.toggle_deleted, "Toggle Deleted")
        map('n', '<leader>gtb', gs.toggle_current_line_blame, "Toggle Current Line Blame")
        map('n', '<leader>gtw', gs.toggle_word_diff, "Toggle Word Diff")
        -- text object
        map({ "o", "x" }, "ih", "<Cmd>Gitsigns select_hunk<CR>", "Select Hunk")
        -- stylua: ignore end
      end,
    },
  },
}
