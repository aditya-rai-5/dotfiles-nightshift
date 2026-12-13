# NIGHTSHIFT Neovim: every control + how to add things

Neovim here is **LazyVim** with Telescope, plus a few NIGHTSHIFT overrides in `nvim/`.
The list below was read from the running config (`nvim_get_keymap` with a Go file open), so it
matches what you actually have.

**Leader = `Space`.** Press `Space` and wait: which-key pops up and shows every command under it.
Lost? `Space s k` searches all keymaps, `Space ?` shows the ones for this buffer.

How to read the keys: `C-s` = Ctrl+S, `M-j` = Alt+J, `S-Tab` = Shift+Tab,
`Space f f` = press Space, then f, then f (one after another, not together).

---

## 1. Vim basics (built into Neovim)

### Modes
| Key | Mode |
|---|---|
| `Esc` | Back to Normal mode (also clears search highlight) |
| `i` / `a` | Insert before / after cursor |
| `I` / `A` | Insert at start / end of line |
| `o` / `O` | New line below / above and insert |
| `v` / `V` / `C-v` | Visual: characters / lines / block (column) |
| `:` | Command line |
| `R` | Replace mode (overwrite) |

### Moving
| Key | Move |
|---|---|
| `h j k l` | Left, down, up, right |
| `w` / `b` / `e` | Next word / previous word / end of word (`W B E` = space-separated WORDS) |
| `0` / `^` / `$` | Line start / first non-blank / line end |
| `gg` / `G` / `42G` | First line / last line / line 42 |
| `C-d` / `C-u` | Half page down / up |
| `{` / `}` | Previous / next paragraph |
| `%` | Jump to matching bracket |
| `f x` / `t x` | To / just before next `x` on the line (`;` repeat, `,` back) |
| `s` | **Flash**: type 2 letters, then the label shown, jump anywhere on screen |
| `S` | Flash Treesitter: select a whole code block by label |
| `C-o` / `C-i` | Back / forward in jump history |
| `*` / `#` | Search word under cursor forward / backward |
| `/text` / `?text` | Search forward / backward; `n` / `N` next / previous result |
| `zz` / `zt` / `zb` | Scroll so cursor line is middle / top / bottom |

### Editing
| Key | Action |
|---|---|
| `x` | Delete character |
| `dd` / `yy` / `cc` | Delete / copy (yank) / change whole line |
| `d{motion}` | Delete over a motion: `dw` word, `d$` to line end, `dap` paragraph |
| `c{motion}` | Change (delete + insert): `ciw` word, `ci"` inside quotes, `ci(` inside parens |
| `y{motion}` | Copy: `yiw` word, `yap` paragraph |
| `p` / `P` | Paste after / before |
| `u` / `C-r` | Undo / redo (undo history survives closing the file) |
| `.` | Repeat last change |
| `>>` / `<<` | Indent / unindent line (in Visual: `>` / `<`) |
| `J` | Join line below onto this one |
| `~` | Toggle case |
| `M-j` / `M-k` | Move line (or selection) down / up |
| `gc{motion}` / `gcc` | Toggle comment over motion / on line (Visual: `gc`) |
| `gco` / `gcO` | Add comment below / above |
| `[ Space` / `] Space` | Add empty line above / below |
| `q{a-z}` … `q`, then `@{a-z}` | Record a macro, then replay it (`@@` = again) |
| `:%s/old/new/g` | Replace in whole file (`gc` at the end asks each time) |
| `Space s r` | Search and replace across the project (grug-far) |

### Text objects (use after `d`, `c`, `y`, `v`)
`i` = inside, `a` = around (with the brackets/space). Examples: `diw`, `ca"`, `yi(`, `vaf`.

| Object | Meaning |
|---|---|
| `w` `s` `p` | word, sentence, paragraph |
| `"` `'` `` ` `` `(` `[` `{` `<` | inside / around quotes and brackets |
| `f` | function (Treesitter) |
| `c` | class |
| `a` | argument / parameter |
| `o` | block / loop / conditional |
| `t` | HTML/XML tag |
| `h` (`ih`) | git hunk |
| `n` / `l` (`in`, `al`…) | next / last of an object, e.g. `cin(` = change inside next parens |
| `g[` / `g]` | jump to start / end of the "around" object |

### Files and saving
| Key | Action |
|---|---|
| `C-s` | Save (works in Normal, Insert and Visual) |
| `:w` / `:wa` | Save / save all |
| `:q` / `:q!` | Close window / close discarding changes |
| `Space q q` | Quit everything |
| `Space f n` | New file |

---

## 2. Finding things (Telescope)
| Key | Action |
|---|---|
| `Space Space` / `Space f f` | Find files (project root) |
| `Space f F` | Find files (current directory) |
| `Space f g` | Find git files |
| `Space f r` / `Space f R` | Recent files / recent in this directory |
| `Space f c` | Find a Neovim config file |
| `Space f b` / `Space f B` | Open buffers / all buffers |
| `Space ,` | Switch buffer |
| `Space /` / `Space f w` / `Space s g` | Grep the project (live) |
| `Space s G` | Grep current directory |
| `Space s w` / `Space s W` | Grep word under cursor (or selection) in root / cwd |
| `Space s b` | Search lines of this buffer |
| `Space s s` / `Space s S` | Go to symbol in file / in workspace |
| `Space s d` / `Space s D` | Diagnostics: workspace / this buffer |
| `Space s t` / `Space s T` | TODO comments / TODO+FIX+FIXME |
| `Space s h` | Help pages |
| `Space s M` | Man pages |
| `Space s k` | **Search all keymaps** |
| `Space s c` / `Space :` | Command history |
| `Space s C` | All commands |
| `Space s o` | Options |
| `Space s "` | Registers (what you copied) |
| `Space s m` | Marks |
| `Space s j` | Jump list |
| `Space s q` / `Space s l` | Quickfix / location list |
| `Space s a` | Autocommands |
| `Space s H` | Highlight groups |
| `Space s /` | Search history |
| `Space s R` | Resume the last search |
| `Space u C` | Pick colorscheme with preview |

Inside Telescope: type to filter, `C-n`/`C-p` or arrows to move, `Enter` open, `C-x` / `C-v`
open in split / vertical split, `C-q` send all to quickfix, `C-t` send to Trouble,
`M-h` include hidden files, `M-i` include ignored files, `C-f`/`C-b` scroll the preview,
`C-Up`/`C-Down` previous searches, `Esc` close.

## 3. File explorer
| Key | Action |
|---|---|
| `Space e` / `Space f e` | Explorer at project root |
| `Space E` / `Space f E` | Explorer at current directory |

In the explorer: `Enter`/`l` open, `h` close folder, `Backspace` go up, `a` add file (end with
`/` for a folder), `d` delete, `r` rename, `c` copy, `m` move, `y` copy file(s), `p` paste them here,
`o` open with system app, `H` show hidden, `I` show ignored, `Z` collapse all, `P` preview,
`C-t` terminal here, `?` help, `q` close.

## 4. Buffers (open files), windows, tabs
| Key | Action |
|---|---|
| `H` / `L` or `[ b` / `] b` | Previous / next buffer |
| `[ B` / `] B` | Move buffer left / right in the bufferline |
| `Space b b` / ``Space ` `` | Switch to the other (last) buffer |
| `Space b d` | Close buffer |
| `Space b D` | Close buffer and its window |
| `Space b o` | Close all other buffers |
| `Space b i` | Close buffers not shown anywhere |
| `Space b l` / `Space b r` | Close buffers to the left / right |
| `Space b p` / `Space b P` | Pin buffer / close all unpinned |
| `Space b j` | Pick a buffer by letter |
| `Space -` / `Space \|` | Split window below / right |
| `C-h` `C-j` `C-k` `C-l` | Go to window left / down / up / right |
| `C-Up` / `C-Down` | Taller / shorter window |
| `C-Left` / `C-Right` | Narrower / wider window |
| `Space w d` | Close window |
| `Space w m` / `Space u Z` | Zoom window (toggle) |
| `C-w Space` | Window "hydra": keep pressing window keys without `C-w` |
| `Space Tab Tab` | New tab |
| `Space Tab ]` / `Space Tab [` | Next / previous tab |
| `Space Tab f` / `Space Tab l` | First / last tab |
| `Space Tab d` / `Space Tab o` | Close tab / close other tabs |

## 5. Code (LSP: Go, C/C++, Python, Rust, Lua, Docker, JSON, YAML, TOML, CMake, Markdown, shell)
| Key | Action |
|---|---|
| `g d` | Go to definition |
| `g r` | References |
| `g I` | Go to implementation |
| `g y` | Go to type definition |
| `g D` | Go to declaration |
| `K` | Hover docs (press again to jump into the popup) |
| `g K` / `C-k` (Insert) | Signature help |
| `] ]` / `[ [` (or `M-n` / `M-p`) | Next / previous reference of the word under cursor |
| `Space c a` | Code action (quick fix) |
| `Space c A` | Source action |
| `Space c r` | Rename symbol everywhere |
| `Space c f` | Format file (or selection). Files also format on save |
| `Space c F` | Format embedded languages (e.g. SQL inside Go) |
| `Space c o` | Organize imports |
| `Space c c` / `Space c C` | Run / refresh codelens |
| `Space c d` | Show this line's diagnostics |
| `Space c s` | Symbols outline (Trouble) |
| `Space c S` | LSP references/definitions panel (Trouble) |
| `Space c l` | LSP info |
| `Space c m` | Mason (installer for extra tools) |
| `Space u h` | Toggle inlay hints |
| `Space u f` / `Space u F` | Toggle format-on-save: everywhere / this buffer |
| `gra` `grn` `grr` `gri` `grt` `gO` | Neovim's own LSP keys (action, rename, refs, impl, type, symbols) |

### Language-specific
| Key | Where | Action |
|---|---|---|
| `Space c h` | C / C++ | Switch between source and header |
| `Space c v` | Python | Select virtualenv |
| `Space d P t` / `Space d P c` | Python | Debug test method / class |
| `Space c R` | Rust | Rust code action |
| `Space d r` | Rust | Rust debuggables (instead of REPL) |
| `Space c p` | Markdown | Preview in browser |
| `Space u m` | Markdown | Toggle in-editor rendering |

### Completion (popup while typing)
| Key | Action |
|---|---|
| `Enter` or `C-y` | Accept |
| `Down` / `Up` or `C-n` / `C-p` | Next / previous item |
| `C-Space` | Open completion / toggle docs |
| `C-e` | Close the popup |
| `C-b` / `C-f` | Scroll the docs |
| `Tab` / `S-Tab` | Jump to next / previous snippet field |

Brackets and quotes close themselves (mini.pairs; toggle with `Space u p`).

## 6. Diagnostics, TODOs, quickfix
| Key | Action |
|---|---|
| `] d` / `[ d` | Next / previous diagnostic |
| `] e` / `[ e` | Next / previous error |
| `] w` / `[ w` | Next / previous warning |
| `] D` / `[ D` | Last / first diagnostic in the buffer |
| `C-w d` | Diagnostic under cursor in a popup |
| `Space x x` / `Space x X` | Diagnostics panel: workspace / this buffer (Trouble) |
| `Space x t` / `Space x T` | TODO comments panel |
| `] t` / `[ t` | Next / previous TODO comment |
| `Space x q` / `Space x Q` | Quickfix list (plain / Trouble) |
| `Space x l` / `Space x L` | Location list (plain / Trouble) |
| `] q` / `[ q` | Next / previous quickfix (or Trouble) item |
| `Space u d` | Toggle diagnostics |

## 7. Git
| Key | Action |
|---|---|
| `Space g g` / `Space g G` | **lazygit** (root / cwd): stage, commit, push, branches |
| `] h` / `[ h` | Next / previous changed hunk |
| `] H` / `[ H` | Last / first hunk |
| `Space g p` | Preview hunk (popup) — NIGHTSHIFT |
| `Space g h p` | Preview hunk inline |
| `Space g h s` / `Space g h r` | Stage / reset hunk (also on a Visual selection) |
| `Space g h S` / `Space g h R` | Stage / reset whole buffer |
| `Space g h u` | Undo stage hunk |
| `Space g h b` / `Space g b` | Blame this line |
| `Space g h B` | Blame whole buffer |
| `Space g h d` / `Space g h D` | Diff against index / last commit |
| `Space g s` | Git status (Telescope) |
| `Space g c` / `Space g l` | Commits |
| `Space g L` | Git log (cwd) |
| `Space g f` | History of this file |
| `Space g B` | Branches — NIGHTSHIFT (Normal mode) / open selection on GitHub (Visual) |
| `Space g Y` | Copy GitHub link to this line/selection |
| `Space g S` | Stash |
| `Space u G` | Toggle git signs in the gutter |

## 8. Debugging (Go: delve, C/C++/Rust: codelldb, Python: debugpy)
| Key | Action |
|---|---|
| `Space d b` | Toggle breakpoint |
| `Space d B` | Conditional breakpoint |
| `Space d c` | Start / continue |
| `Space d a` | Start with arguments |
| `Space d C` | Run to cursor |
| `Space d i` / `Space d O` / `Space d o` | Step into / over / out |
| `Space d g` | Jump to line without running it |
| `Space d j` / `Space d k` | Down / up the call stack |
| `Space d l` | Run last config again |
| `Space d P` | Pause |
| `Space d t` | Stop |
| `Space d u` | Debugger UI (variables, stack, watches) |
| `Space d e` | Evaluate expression (or selection) |
| `Space d w` | Hover widgets |
| `Space d r` | REPL |
| `Space d s` | Session |
| `Space d p p` / `Space d p h` / `Space d p s` | Lua profiler: toggle / highlights / scratch buffer |

## 9. Treesitter selection
| Key | Action |
|---|---|
| `C-Space` | Select current node; press again to grow the selection |
| `] f` / `[ f` | Next / previous function start (`] F` / `[ F` = end) |
| `] c` / `[ c` | Next / previous class start (`] C` / `[ C` = end) |
| `] a` / `[ a` | Next / previous parameter (`] A` / `[ A` = end) |
| `] n` / `[ n` (Visual) | Select next / previous node |
| `] N` / `[ N` (Visual) | Select next / previous sibling |
| `a n` / `i n` (Visual/operator) | Parent / child node |
| `r` (after `d`/`y`/`c`) | Remote Flash: act on text elsewhere without moving |
| `R` (Visual/operator) | Treesitter search |

## 10. Terminal, scratch, notifications
| Key | Action |
|---|---|
| `C-/` | Floating terminal (root); same key hides it, also from inside |
| `Space f t` / `Space f T` | Terminal at root / cwd |
| `Space .` / `Space S` | Scratch buffer / pick a scratch buffer |
| `Space n` | Notification history |
| `Space u n` | Dismiss notifications |
| `Space s n a` `Space s n l` `Space s n h` `Space s n d` | Messages: all / last / history / dismiss |
| `S-Enter` (in `:` command line) | Send command output to a buffer |

## 11. Toggles (`Space u …`)
| Key | Toggle |
|---|---|
| `Space u w` | Line wrap |
| `Space u s` | Spell check (`z =` suggestions, `] s` next mistake) |
| `Space u l` / `Space u L` | Line numbers / relative numbers |
| `Space u d` | Diagnostics |
| `Space u h` | Inlay hints |
| `Space u f` / `Space u F` | Format on save (global / buffer) |
| `Space u g` | Indent guides |
| `Space u c` | Conceal |
| `Space u T` | Treesitter highlighting |
| `Space u b` | Dark / light background |
| `Space u D` | Dim inactive code |
| `Space u a` | Animations |
| `Space u S` | Smooth scroll |
| `Space u A` | Tabline |
| `Space u z` / `Space u Z` | Zen mode / zoom |
| `Space u p` | Auto-pairs |
| `Space u r` | Redraw, clear search highlight |
| `Space u i` / `Space u I` | Inspect highlight / syntax tree under cursor |

## 12. Sessions, plugins, misc
| Key | Action |
|---|---|
| `Space q s` | Restore session for this directory |
| `Space q l` | Restore last session |
| `Space q S` | Pick a session |
| `Space q d` | Don't save this session on exit |
| `Space q q` | Quit all |
| `Space l` | Lazy (plugin manager: `U` update, `S` sync, `X` clean) |
| `Space L` | LazyVim changelog |
| `Space c m` | Mason |
| `Space K` | Keywordprg (e.g. `man` for the word under cursor) |
| `g x` | Open link / path under cursor |
| `Space y` | Copy to system clipboard — NIGHTSHIFT (plain `y` already does: clipboard sync is on) |

---

## 13. How to add things

All files are in `~/dotfiles-nightshift/nvim/` (linked to `~/.config/nvim`). Save, then
**restart nvim** (`Space q q`, open again). Check for errors with `:Lazy` and `:checkhealth`.

```
nvim/
├── init.lua               loads config/lazy.lua — leave alone
├── lazyvim.json           extras picked with :LazyExtras
└── lua/
    ├── config/
    │   ├── lazy.lua       plugin manager + which LazyVim extras are on (languages, debugger…)
    │   ├── options.lua    settings (vim.opt.*)
    │   ├── keymaps.lua    your keymaps
    │   └── autocmds.lua   "when X happens, do Y"
    └── plugins/           one file per plugin (or group); every file here is loaded
        ├── colorscheme.lua  NIGHTSHIFT colors
        ├── lsp.lua          language servers
        └── mason.lua        what Mason may install
```

### Add a keymap — `lua/config/keymaps.lua`
```lua
local map = vim.keymap.set
--   mode         keys            what to do                            description (shows in which-key)
map("n",          "<leader>fs",   "<cmd>w<cr>",                         { desc = "Save file" })
map({ "n", "v" }, "<leader>d",    '"_d',                                { desc = "Delete without copying" })
map("n",          "<leader>gt",   function() vim.cmd("!go test ./...") end, { desc = "Go test" })
map("i",          "jk",           "<Esc>",                              { desc = "Leave insert mode" })
```
Modes: `n` normal, `i` insert, `v` visual, `x` visual only (not select), `t` terminal, `o` after an operator.
Keys: `<leader>` = Space, `<C-x>` Ctrl+X, `<M-x>` Alt+X, `<S-x>` Shift, `<cr>` Enter, `<Tab>`, `<Esc>`.

Before picking a key, check it's free: `:map <leader>fs` (or `Space s k`). Using a taken key
replaces it — e.g. NIGHTSHIFT's `Space g B` replaced LazyVim's "Git Browse" in Normal mode.

**Remove** a LazyVim keymap: `vim.keymap.del("n", "<leader>l")` in keymaps.lua.
**Change** a plugin's key: override the plugin's `keys` (see "Change a plugin" below).

### Change a setting — `lua/config/options.lua`
```lua
vim.opt.colorcolumn = "120"     -- ruler at column 120
vim.opt.wrap = true             -- wrap long lines
vim.opt.tabstop = 4             -- tab width
vim.opt.shiftwidth = 4          -- indent width
vim.g.autoformat = false        -- no format on save (Space u f toggles it live)
```
Look up any option with `:help 'optionname'`, e.g. `:help 'scrolloff'`.

### Run something automatically — `lua/config/autocmds.lua`
```lua
-- 4-space indent in Python and C
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "python", "c", "cpp" },
  callback = function() vim.opt_local.shiftwidth = 4 end,
})
-- remove trailing spaces on save
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  command = [[%s/\s\+$//e]],
})
```

### Add a plugin — new file `lua/plugins/<name>.lua`
Every file in `lua/plugins/` returns a list of plugin specs. Example `lua/plugins/harpoon.lua`:
```lua
return {
  {
    "ThePrimeagen/harpoon",          -- GitHub "owner/repo"
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},                        -- calls require("harpoon").setup({})
    keys = {                          -- keys also make it load only when first pressed
      { "<leader>ha", function() require("harpoon"):list():add() end, desc = "Harpoon add file" },
      { "<leader>hh", function() local h = require("harpoon"); h.ui:toggle_quick_menu(h:list()) end, desc = "Harpoon menu" },
    },
  },
}
```
Restart nvim: lazy.nvim installs it. Useful spec fields:

| Field | Meaning |
|---|---|
| `opts = { … }` | options passed to the plugin's `setup()` |
| `config = function(_, opts) … end` | custom setup code (when `opts` isn't enough) |
| `keys = { … }` | keymaps; plugin loads on first use |
| `cmd = "Name"` | load when `:Name` is run |
| `ft = "go"` | load only for Go files |
| `event = "VeryLazy"` | load right after startup |
| `dependencies = { … }` | other plugins it needs |
| `enabled = false` | turn it off |

Update plugins: `Space l` then `U`. Remove one: delete its spec, then `Space l` and `X` (clean).

### Change or disable a plugin LazyVim already has
Use the same name; your `opts` are merged into LazyVim's:
```lua
-- lua/plugins/tweaks.lua
return {
  { "folke/flash.nvim", enabled = false },                     -- turn a plugin off
  { "akinsho/bufferline.nvim", opts = { options = { always_show_bufferline = true } } },
  { "folke/snacks.nvim", opts = { dashboard = { enabled = false } } },
  {
    "folke/trouble.nvim",
    keys = {
      { "<leader>xx", false },                                    -- remove a plugin key
      { "<leader>xd", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
    },
  },
}
```
See what LazyVim configures for a plugin: `:e ~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/plugins/`
(or `Space s k` / `:Lazy` → plugin → `Enter` for details).

### Turn on a LazyVim "extra" (ready-made language or feature bundles)
Easiest: `:LazyExtras`, move to an extra, press `x`, restart. It is saved in `nvim/lazyvim.json`.
Or add an import line in `lua/config/lazy.lua` next to the others (before `{ import = "plugins" }`):
```lua
{ import = "lazyvim.plugins.extras.lang.typescript" },
{ import = "lazyvim.plugins.extras.lang.java" },
{ import = "lazyvim.plugins.extras.test.core" },        -- run tests: Space t …
{ import = "lazyvim.plugins.extras.editor.harpoon2" },
{ import = "lazyvim.plugins.extras.ai.copilot" },
```
An extra for a language usually brings its server, formatter, linter, Treesitter parser and
debugger at once — try that before wiring a language by hand.

### Add a language server by hand
NIGHTSHIFT rule: **if pacman has it, install with pacman and set `mason = false`**, so Mason
doesn't install a second copy. Example for Bash:
1. `sudo pacman -S bash-language-server` (and add it to `packages.txt`)
2. In `lua/plugins/lsp.lua`, inside `servers = { … }`:
   ```lua
   bashls = { mason = false },
   ```
3. If it's not in pacman, leave out `mason = false` (Mason installs it), or install it with `Space c m`.

Server names are lspconfig names (`:help lspconfig-all`), e.g. `ts_ls`, `bashls`, `zls`, `html`.
Per-server settings go in the same table:
```lua
gopls = { mason = false, settings = { gopls = { gofumpt = true, staticcheck = true } } },
```
Check it attached: `Space c l` (`:LspInfo`).

### Add a formatter (conform.nvim)
```lua
-- lua/plugins/format.lua
return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        sh = { "shfmt" },
        python = { "ruff_format" },
        javascript = { "prettier" },
      },
    },
  },
}
```
The tool itself must be installed (pacman, or Mason). Check with `:ConformInfo`.

### Add a linter (nvim-lint)
```lua
-- lua/plugins/lint.lua
return {
  { "mfussenegger/nvim-lint", opts = { linters_by_ft = { sh = { "shellcheck" }, dockerfile = { "hadolint" } } } },
}
```

### Add a Treesitter parser (syntax highlighting)
```lua
return { { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "zig", "sql" } } } }
```
Or once by hand: `:TSInstall zig`. List: `:TSInstallInfo`.

### Let Mason install something but not something else
`lua/plugins/mason.lua` has `from_pacman`: tools listed there are never installed by Mason.
Add a tool's Mason name there when you install it with pacman instead.

### Change colors
`lua/plugins/colorscheme.lua`: table `P` = NIGHTSHIFT palette, `on_colors` = base colors,
`on_highlights` = single highlight groups. Find a group's name with `Space u i` on the text,
then e.g. `hl.Comment = { fg = P.muted, italic = true }`.

### Your own snippets
friendly-snippets already gives hundreds per language (type `iferr`, `main`, `for`… and pick
it from the completion popup). For your own, make `nvim/snippets/<filetype>.json` (VS Code
format), e.g. `nvim/snippets/go.json`:
```json
{
  "Table test": {
    "prefix": "tt",
    "body": [
      "func Test${1:Name}(t *testing.T) {",
      "\ttests := []struct{ name string }{",
      "\t\t{name: \"$2\"},",
      "\t}",
      "\tfor _, tc := range tests {",
      "\t\tt.Run(tc.name, func(t *testing.T) {",
      "\t\t\t$0",
      "\t\t})",
      "\t}",
      "}"
    ],
    "description": "Table-driven test"
  }
}
```
`$1`, `$2` = fields you jump between with `Tab`; `$0` = where the cursor ends. Restart nvim.

### When something breaks
| Problem | Do |
|---|---|
| Error on start | Read it, `:messages`, then `:Lazy` → look for red plugins |
| A key does nothing | `:verbose map <key>` shows who defined it (or nobody) |
| LSP not working | `Space c l`, `:checkhealth vim.lsp`, is the server on PATH? |
| Format not working | `:ConformInfo` |
| Plugin weird after update | `:Lazy` → `R` restore from `lazy-lock.json`, or roll back one plugin |
| Start over | `rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim`, open nvim with internet |

Full docs: `:help`, https://lazyvim.org (keymaps, extras), `:help lazy.nvim-plugin-spec`.
