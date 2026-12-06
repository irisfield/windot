local plugins = {
  {
    "rebelot/kanagawa.nvim",
    lazy = false, -- load this during startup if it is your main colorscheme
    priority = 1000, -- load this before all the other start plugins
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
  },

  {
    "elihunter173/dirbuf.nvim",
    cmd = {  "Dirbuf" }, -- lazy-load on command
    opts = {
      sort_order = "directories_first",
      write_cmd = "DirbufSync -confirm",
    }
  },

  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter", -- lazy-load on event
    -- dependencies are always lazy-loaded unless specified otherwise
    dependencies = {
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-nvim-lua",
      "onsails/lspkind.nvim",
      "FelipeLema/cmp-async-path",
      "hrsh7th/cmp-nvim-lsp-signature-help",
    },
    config = function()
      local lspkind = require("lspkind")
      local cmp = require("cmp")
      -- needed to ensure super tab works as intended
      local check_backspace = function()
        local col = vim.fn.col(".") - 1
        return col == 0 or vim.fn.getline("."):sub(col, col):match("%s")
      end
      -- setup
      cmp.setup({
        mapping = {
          ["<C-y>"] = cmp.config.disable,
          ["<C-j>"] = cmp.mapping(cmp.mapping.scroll_docs(-1), { "i", "c" }),
          ["<C-k>"] = cmp.mapping(cmp.mapping.scroll_docs(1), { "i", "c" }),
          ["<C-e>"] = cmp.mapping({ i = cmp.mapping.abort(), c = cmp.mapping.close() }),
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
          -- super tab
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif check_backspace() then
              fallback()
            else
              fallback()
            end
          end, { "i", "s", }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            else
              fallback()
            end
          end, { "i", "s", }),
        },
        sources = {
          { name = "nvim_lsp" },
          { name = "buffer", keyboard_length = 2 },
          { name = "async_path" },
          { name = "nvim_lsp_signature_help" },
          { name = "codeium" },
        },
        formatting = {
          format = lspkind.cmp_format({
            mode = "symbol",
            symbol_map = { Codeium = "" },
          })
        },
        confirm_opts = {
          behavior = cmp.ConfirmBehavior.Replace,
          select = false,
        },
        experimental = {
          ghost_text = true,
          native_menu = false,
        }
      })
    end,
  },

  -- if some code requires a module from an unloaded plugin, it will be automatically loaded.
  -- So for api plugins like devicons, we can always set lazy=true
  {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
  },

  {
    "selimacerbas/markdown-preview.nvim",
    dependencies = { "selimacerbas/live-server.nvim" },
    cmd = { "MarkdownPreview", "MarkdownPreviewStop" },
    ft = { "markdown", "markdown.mdx" },
    init = function()
      vim.g.markdown_preview_instance_mode = "takeover"
      vim.g.markdown_preview_port = 0
      vim.g.markdown_preview_open_browser = 1 -- Use 1 for true, 0 for false in global variables
      vim.g.markdown_preview_debounce_ms = 300
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    opts = {},
  },

  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        -- lua = { "stylua" },
        markdown = { "prettier" },
        json = { "prettier" },
      },
      format_after_save = {
        lsp_format = "fallback",
      },
    },
  },

}

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Setup lazy.nvim
require("lazy").setup(plugins)
