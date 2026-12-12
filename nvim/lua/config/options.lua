-- LazyVim defaults already give: relative numbers, true color, signcolumn, clipboard sync.
vim.g.lazyvim_picker = "telescope"
vim.g.lazyvim_python_lsp = "pyright"
vim.g.lazyvim_python_ruff = "ruff"

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.termguicolors = true
opt.scrolloff = 8
opt.colorcolumn = "100"
opt.wrap = false
opt.cursorline = true
opt.swapfile = false
opt.undofile = true
