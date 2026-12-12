-- Mason only installs what pacman doesn't provide (codelldb, hadolint, markdown/cmake
-- linters, json/yaml/docker/bash/toml/markdown/cmake language servers).
local from_pacman = {
  goimports = true, gofumpt = true, delve = true, stylua = true, shfmt = true,
  shellcheck = true, ["clang-format"] = true, clangd = true, gopls = true, ["golangci-lint"] = true,
  pyright = true, ruff = true, ["rust-analyzer"] = true, ["lua-language-server"] = true,
}
return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(tool)
        return not from_pacman[tool]
      end, opts.ensure_installed or {})
      opts.ui = { border = "rounded" }
    end,
  },
}
