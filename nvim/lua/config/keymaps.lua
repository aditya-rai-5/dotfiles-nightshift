-- Extra keymaps on top of LazyVim's (press <space> and wait to see everything in which-key).
local map = vim.keymap.set
map("n", "<leader>fw", "<cmd>Telescope live_grep<cr>", { desc = "Grep (root dir)" })
map("n", "<leader>gB", "<cmd>Telescope git_branches<cr>", { desc = "Git branches" })
map("n", "]h", function() require("gitsigns").nav_hunk("next") end, { desc = "Next git hunk" })
map("n", "[h", function() require("gitsigns").nav_hunk("prev") end, { desc = "Prev git hunk" })
map("n", "<leader>gp", function() require("gitsigns").preview_hunk() end, { desc = "Preview hunk" })
map({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
