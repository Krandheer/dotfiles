-- neo-tree handles directories; stop netrw drawing its listing first on `nvim .`
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Options
local opt = vim.opt
opt.ignorecase = true
opt.smartcase = true
opt.foldmethod = "indent"
opt.foldlevel = 88
opt.showmatch = true
opt.number = true
opt.relativenumber = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.wrap = true
opt.undofile = true -- keep undo history after closing a file
opt.signcolumn = "yes" -- stop text shifting when diagnostics appear
opt.scrolloff = 8
opt.splitright = true
opt.splitbelow = true
opt.updatetime = 250
opt.timeout = true
opt.timeoutlen = 300
-- Deferred because detecting the clipboard provider slows startup
vim.schedule(function()
    opt.clipboard = "unnamedplus"
end)

-- Show diagnostic messages inline (Neovim 0.11 turned this off by default)
vim.diagnostic.config({
    virtual_text = true,
    severity_sort = true,
})

-- Keymaps
local map = vim.keymap.set
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<leader>x", "<cmd>x<cr>", { desc = "Save & Quit" })

-- Move between windows
map("n", "<leader>h", "<C-w>h", { silent = true, desc = "move to left window" })
map("n", "<leader>l", "<C-w>l", { silent = true, desc = "move to right window" })
map("n", "<leader>j", "<C-w>j", { silent = true, desc = "move to lower window" })
map("n", "<leader>k", "<C-w>k", { silent = true, desc = "move to upper window" })

map("i", "jk", "<Esc>", { desc = "escape" })
-- <C-\> toggles the terminal, so <C-\><C-n> no longer leaves terminal mode
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "exit terminal mode" })

-- Plugins
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", -- latest stable release
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
    rocks = { enabled = false }, -- no plugin here needs luarocks
})
