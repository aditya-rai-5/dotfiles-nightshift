-- NIGHTSHIFT colors on top of tokyonight (ships with LazyVim, so no extra plugin).
local P = {
  bg = "#080b12", bg2 = "#101522", surface = "#151b29",
  purple = "#a855f7", green = "#39ff14", cyan = "#00e5ff",
  text = "#d8dee9", muted = "#8491a5", border = "#6d28d9",
  error = "#ff4d6d", warning = "#facc15",
}
return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      styles = { comments = { italic = true }, keywords = { italic = false } },
      on_colors = function(c)
        c.bg = P.bg
        c.bg_dark = "#05070c"
        c.bg_dark1 = "#05070c"
        c.bg_float = P.bg2
        c.bg_popup = P.bg2
        c.bg_sidebar = "#0a0e17"
        c.bg_statusline = P.bg2
        c.bg_highlight = P.surface
        c.bg_visual = "#2a1650"
        c.fg = P.text
        c.fg_dark = "#aab4c6"
        c.fg_gutter = "#2c3449"
        c.comment = P.muted
        c.border_highlight = P.purple
        c.purple = P.purple
        c.magenta = "#c084fc"
        c.blue = P.cyan          -- functions
        c.blue1 = "#5eeaff"
        c.cyan = P.cyan
        c.green = "#5ef38c"      -- strings: a softer green so code isn't all neon
        c.green1 = P.green
        c.teal = "#2dd4bf"
        c.red = P.error
        c.yellow = P.warning
        c.orange = "#ff9e64"
        c.git = { add = P.green, change = P.warning, delete = P.error, ignore = P.muted }
        c.error = P.error
        c.warning = P.warning
        c.info = P.cyan
        c.hint = P.purple
      end,
      on_highlights = function(hl, c)
        hl.CursorLineNr = { fg = P.green, bold = true }
        hl.LineNr = { fg = "#3b4561" }
        hl.LineNrAbove = { fg = "#3b4561" }
        hl.LineNrBelow = { fg = "#3b4561" }
        hl.WinSeparator = { fg = P.border }
        hl.FloatBorder = { fg = P.border, bg = P.bg2 }
        hl.TelescopeBorder = { fg = P.border, bg = P.bg2 }
        hl.TelescopePromptBorder = { fg = P.purple, bg = P.bg2 }
        hl.TelescopePromptTitle = { fg = P.bg, bg = P.purple, bold = true }
        hl.TelescopePreviewTitle = { fg = P.bg, bg = P.cyan, bold = true }
        hl.TelescopeResultsTitle = { fg = P.bg, bg = P.green, bold = true }
        hl.TelescopeSelection = { bg = P.surface, fg = P.cyan }
        hl.TelescopeMatching = { fg = P.green, bold = true }
        hl.ColorColumn = { bg = "#0c1019" }
        hl.Cursor = { fg = P.bg, bg = P.green }
        hl.DiagnosticSignError = { fg = P.error }
        hl.DiagnosticSignWarn = { fg = P.warning }
        hl.DiagnosticSignInfo = { fg = P.cyan }
        hl.DiagnosticSignHint = { fg = P.purple }
      end,
    },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight" } },
}
