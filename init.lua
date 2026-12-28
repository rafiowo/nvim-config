-- ~/.config/nvim/init.lua

-- ===== Leader =====
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ===== Options =====
local o = vim.opt
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.termguicolors = true
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.splitbelow = true
o.splitright = true
o.mouse = "a"
o.clipboard = "unnamedplus"     -- needs wl-clipboard (Wayland) or xclip (X11)
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.showmode = false
o.tabstop = 4
o.shiftwidth = 4
o.softtabstop = 4
o.expandtab = true
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.inccommand = "split"          -- live preview of :s
o.undofile = true               -- persistent undo (stored in ~/.local/state/nvim)
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 400
o.completeopt = { "menu", "menuone", "noselect" }

-- ===== Keymaps =====
local map = vim.keymap.set
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("i", "jk", "<Esc>")
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("n", "<S-l>", "<cmd>bnext<CR>")
map("n", "<S-h>", "<cmd>bprevious<CR>")
map("v", "<", "<gv")
map("v", ">", ">gv")
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })
map("n", "<leader>e", "<cmd>Ex<CR>", { desc = "File explorer" })

-- ===== Autocmds =====
local aug = vim.api.nvim_create_augroup("user", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
  group = aug,
  callback = function() vim.hl.on_yank() end,  -- flash yanked text
})
vim.api.nvim_create_autocmd("BufReadPost", {
  group = aug,
  callback = function()  -- restore last cursor position
    local m = vim.api.nvim_buf_get_mark(0, '"')
    if m[1] > 0 and m[1] <= vim.api.nvim_buf_line_count(0) then
      pcall(vim.api.nvim_win_set_cursor, 0, m)
    end
  end,
})
vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "lua", "javascript", "typescript", "json", "yaml", "html", "css" },
  callback = function() vim.opt_local.shiftwidth = 2; vim.opt_local.tabstop = 2 end,
})

-- ===== Plugin manager (lazy.nvim, auto-installs) =====
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Colorscheme
  { "folke/tokyonight.nvim", priority = 1000,
    config = function() vim.cmd.colorscheme("tokyonight-night") end },

  -- Fuzzy finder
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>",  desc = "Grep" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>",    desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>",  desc = "Help" },
    } },

  -- Syntax highlighting
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate",
    main = "nvim-treesitter.configs",
    opts = { ensure_installed = { "lua", "vim", "vimdoc", "bash", "python",
                                  "javascript", "typescript", "json", "markdown" },
             auto_install = true, highlight = { enable = true }, indent = { enable = true } } },

  -- LSP: Mason installs servers, lspconfig wires them up
  { "mason-org/mason-lspconfig.nvim",
    dependencies = { { "mason-org/mason.nvim", opts = {} }, "neovim/nvim-lspconfig" },
    opts = { ensure_installed = { "lua_ls", "pyright", "ts_ls" } } },

  -- Completion
  { "saghen/blink.cmp", version = "1.*",
    opts = { keymap = { preset = "default" }, signature = { enabled = true } } },

  -- Quality of life
  { "lewis6991/gitsigns.nvim", opts = {} },
  { "nvim-lualine/lualine.nvim", opts = {} },
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
  { "stevearc/oil.nvim", opts = {},
    keys = { { "-", "<cmd>Oil<CR>", desc = "Open parent dir" } } },
})

-- ===== LSP keymaps (when a server attaches) =====
vim.api.nvim_create_autocmd("LspAttach", {
  group = aug,
  callback = function(ev)
    local b = { buffer = ev.buf }
    map("n", "gd", vim.lsp.buf.definition, b)
    map("n", "<leader>rn", vim.lsp.buf.rename, b)
    map("n", "<leader>ca", vim.lsp.buf.code_action, b)
    map("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, b)
  end,
})
vim.diagnostic.config({ virtual_text = true })

