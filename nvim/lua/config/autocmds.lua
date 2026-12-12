-- Go and C/C++ files: tabs as their formatters expect
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "go", "make" },
  callback = function() vim.opt_local.expandtab = false end,
})
