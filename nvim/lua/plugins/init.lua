return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- test new blink
  -- { import = "nvchad.blink.lazyspec" },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim", "lua", "vimdoc", "nix", "javascript", "c", "cpp", "bash", "python",
      },
    },
  },

  -- Live markdown/mermaid preview in the browser. The page pulls its rendering
  -- libraries from CDNs, so it needs internet access.
  {
    "selimacerbas/mdkite.nvim",
    dependencies = { "selimacerbas/kitehost.nvim" },
    cmd = "MdKite",
    keys = {
      { "<leader>mp", "<cmd>MdKite toggle<cr>", desc = "Toggle markdown preview" },
    },
    opts = {},
  },
}
