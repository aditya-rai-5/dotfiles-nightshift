-- Language servers come from pacman (see packages.txt), so Mason must not install
-- second copies. `mason = false` makes LazyVim use the binary on PATH.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = { spacing = 2, prefix = "●" },
        severity_sort = true,
        float = { border = "rounded" },
      },
      servers = {
        gopls = { mason = false },
        clangd = {
          mason = false,
          cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu",
                  "--completion-style=detailed", "--function-arg-placeholders", "--fallback-style=llvm" },
        },
        pyright = { mason = false },
        ruff = { mason = false },
        lua_ls = { mason = false },
      },
    },
  },
}
