-- Leader must be set before plugins load
vim.g.mapleader = " "

-- Options (mirrors ~/.vimrc: 4-space indent, line numbers, bracket matching)
local o = vim.opt
o.number = true
o.relativenumber = true
o.expandtab = true
o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4
o.autoindent = true
o.showmatch = true
o.ignorecase = true
o.smartcase = true
o.clipboard = "unnamedplus"
o.termguicolors = true
o.signcolumn = "yes"
o.undofile = true
o.scrolloff = 8

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Theme: Rose Pine Moon (matches WezTerm), transparent so WezTerm's blur shows through
  { "rose-pine/neovim", name = "rose-pine", priority = 1000,
    config = function()
      require("rose-pine").setup({ variant = "moon", styles = { transparency = true } })
      vim.cmd.colorscheme("rose-pine")
    end },

  { "nvim-tree/nvim-tree.lua", dependencies = "nvim-tree/nvim-web-devicons", opts = {} },
  { "nvim-telescope/telescope.nvim", dependencies = "nvim-lua/plenary.nvim" },

  -- master branch: the README says main needs Neovim 0.12, and this machine has 0.11
  { "nvim-treesitter/nvim-treesitter", branch = "master", lazy = false, build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "lua", "python", "javascript", "typescript", "java",
          "c", "cpp", "go", "json", "html", "css", "markdown", "bash" },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end },

  -- LSP: mason installs servers, mason-lspconfig v2 enables them automatically (nvim 0.11+)
  { "mason-org/mason-lspconfig.nvim",
    dependencies = { { "mason-org/mason.nvim", opts = {} }, "neovim/nvim-lspconfig" },
    opts = { ensure_installed = { "lua_ls", "pyright", "ts_ls", "clangd", "gopls", "jdtls" } } },

  { "hrsh7th/nvim-cmp", dependencies = { "hrsh7th/cmp-nvim-lsp", "hrsh7th/cmp-buffer", "hrsh7th/cmp-path" },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = { expand = function(args) vim.snippet.expand(args.body) end },
        sources = cmp.config.sources({ { name = "nvim_lsp" }, { name = "path" } }, { { name = "buffer" } }),
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
        }),
      })
      vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })
    end },

  -- Replaces the hand-written bracket/quote pairing in ~/.vimrc
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },

  { "lewis6991/gitsigns.nvim", opts = {} },
  { "nvim-lualine/lualine.nvim", opts = {} },
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
})

-- Keymaps (leader = space)
local map = vim.keymap.set
map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "File tree" })
map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find file" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Search text" })
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Open buffers" })
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save" })
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "gr", vim.lsp.buf.references, { desc = "References" })
map("n", "K", vim.lsp.buf.hover, { desc = "Hover docs" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Line diagnostics" })
