-- Everything added on top of LazyVim and its extras (see lazyvim.json).
local java = vim.fn.expand("~/.local/share/mise/installs/java")

return {
  -- Theme: Gruvbox, to match Ghostty, tmux and the prompt.
  -- Changed words in a diff get a muted background only, so the code keeps its syntax colours.
  {
    "ellisonleao/gruvbox.nvim",
    opts = { overrides = { DiffText = { bg = "#6b5f22", fg = "NONE" } } },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "gruvbox" } },

  -- Indent follows the repo (tabs in dx-admin-portal-service, spaces in MatchDay); a new file copies its neighbours.
  { "tpope/vim-sleuth" },

  -- File explorer opens on the right.
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = { layout = { layout = { position = "right" } } },
        },
      },
    },
  },

  -- Claude opens on the left: two Snacks splits on the same edge get stacked and squash each other.
  { "coder/claudecode.nvim", opts = { terminal = { split_side = "left" } } },

  -- TypeScript server never formats: ESLint and Prettier use the repo's own rules.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        vtsls = {
          on_init = function(client)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
      },
    },
  },

  -- Several servers answer K (Angular, TypeScript, Tailwind); stay quiet when only some have docs.
  { "folke/noice.nvim", opts = { lsp = { hover = { silent = true } } } },

  -- ctrl+h/j/k/l moves between nvim splits and tmux panes alike.
  {
    "christoomey/vim-tmux-navigator",
    keys = {
      { "<C-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Go to left split" },
      { "<C-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Go to lower split" },
      { "<C-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Go to upper split" },
      { "<C-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Go to right split" },
    },
  },

  -- Side by side git diffs and file history; LazyVim has no extra for it.
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    -- Closing it unmaps its <leader>ca/cA/co, deleting LazyVim's LSP maps too, so they move to cu/ce/cE.
    opts = function()
      local a = require("diffview.actions")
      return {
        enhanced_diff_hl = true,
        keymaps = { view = {
          { "n", "<leader>ca", false }, { "n", "<leader>cA", false }, { "n", "<leader>co", false },
          { "n", "<leader>cu", a.conflict_choose("ours") },
          { "n", "<leader>ce", a.conflict_choose("all") },
          { "n", "<leader>cE", a.conflict_choose_all("all") },
        } },
      }
    end,
    keys = {
      {
        "<leader>gv",
        function()
          if require("diffview.lib").get_current_view() then
            vim.cmd("DiffviewClose")
          else
            vim.cmd("DiffviewOpen")
          end
        end,
        desc = "Diffview open / close",
      },
      { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview file history" },
      { "<leader>gm", "<cmd>DiffviewOpen origin/main...HEAD<cr>", desc = "Diffview branch vs main" },
    },
  },

  -- Ctrl+Space never reaches nvim here, so ctrl+j opens completion in insert mode.
  {
    "saghen/blink.cmp",
    opts = { keymap = { ["<C-j>"] = { "show", "show_documentation", "hide_documentation" } } },
  },

  -- Java: jdtls itself needs Java 25 to start, while the projects build on 17 and 21.
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      table.insert(opts.cmd, "--java-executable=" .. java .. "/temurin-25/bin/java")
      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          configuration = {
            runtimes = {
              { name = "JavaSE-17", path = java .. "/temurin-17" },
              { name = "JavaSE-21", path = java .. "/temurin-21", default = true },
            },
          },
        },
      })
    end,
  },
}
