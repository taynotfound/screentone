-- tay: charcoal, one purple accent. Same colours as the desktop.
vim.cmd("highlight clear"); vim.g.colors_name = "tay"; 
-- The desktop writes its colours here; it can be light, too.
local function now()
  local f = io.open((vim.env.XDG_CONFIG_HOME or vim.env.HOME .. "/.config") .. "/tay-shell/theme.json"); if not f then return {} end
  local ok, t = pcall(vim.json.decode, f:read("a")); f:close(); return ok and t or {}
end
local d = now()
vim.o.background = d.light and "light" or "dark"
local c = { bg = "#161618", raised = "#1f1f22", line = "#2c2c30", dim = "#9a9aa2", low = "#6b6b75", text = "#f2f2f2", accent = "#a978ff", soft = "#c9adff", red = "#ff7a8a", green = "#9fd8a4", yellow = "#e6cf8b", add = "#1d2a20", del = "#2c1c20", chg = "#3a2f55" }
if d.light then c = vim.tbl_extend("force", c, { low = "#8a8a94", red = "#b3264a", green = "#2c7a3f", yellow = "#8a5a00", add = "#d9efdc", del = "#f6dbe0", chg = "#e3d8f8" }) end
c = vim.tbl_extend("force", c, { bg = d.bg, raised = d.raised, line = d.line, dim = d.dim, text = d.text, accent = d.accent, soft = d.light and d.accent or nil })
if not TayWatch then   -- open editors follow when they get the focus back
  TayWatch = vim.inspect(d)
  vim.api.nvim_create_autocmd("FocusGained", { callback = function()
    local t = vim.inspect(now())
    if t ~= TayWatch and vim.g.colors_name == "tay" then TayWatch = t; vim.cmd.colorscheme("tay") end
  end })
end
local function hi(names, fg, bg, more)
  for name in names:gmatch("%S+") do vim.api.nvim_set_hl(0, name, vim.tbl_extend("force", { fg = fg, bg = bg }, more or {})) end
end
hi("Normal NormalNC Identifier @variable", c.text, c.bg)
hi("NormalFloat Pmenu StatusLine", c.text, c.raised)
hi("StatusLineNC TabLine TabLineFill", c.dim, c.raised)
hi("FloatBorder WinSeparator NonText Whitespace EndOfBuffer SpecialKey", c.line, c.bg)
hi("LineNr SignColumn FoldColumn", c.low, c.bg)
hi("CursorLine ColorColumn PmenuSbar", nil, c.raised)
hi("CursorLineNr Title Directory FloatTitle MoreMsg Question", c.accent, nil, { bold = true })
hi("Visual PmenuSel Folded", nil, c.line)
hi("Cursor Search CurSearch IncSearch TabLineSel PmenuThumb", c.bg, c.accent)
hi("MatchParen", c.accent, c.line, { bold = true })
hi("Comment", c.dim, nil, { italic = true })
hi("Keyword Statement Conditional Repeat Operator PreProc Special StorageClass", c.accent)
hi("Function Type Tag", c.soft)
hi("Constant Number Boolean", c.yellow)
hi("String Character Added DiagnosticOk", c.green)
hi("Delimiter", c.dim)
hi("Error ErrorMsg Removed DiagnosticError", c.red)
hi("WarningMsg Changed DiagnosticWarn Todo", c.yellow)
hi("DiagnosticInfo DiagnosticHint", c.dim)
hi("DiffAdd", nil, c.add); hi("DiffDelete", c.red, c.del); hi("DiffChange", nil, c.raised); hi("DiffText", nil, c.chg)
hi("SnacksPickerDir SnacksPickerTotals SnacksDashboardFooter GitSignsCurrentLineBlame BlinkCmpKind BlinkCmpLabelDescription WhichKeyDesc", c.dim)
hi("SnacksDashboardHeader SnacksDashboardKey SnacksPickerMatch SnacksPickerPrompt BlinkCmpLabelMatch WhichKey", c.accent, nil, { bold = true })
hi("SnacksDashboardDesc SnacksPickerFile SnacksPickerDirectory WhichKeyGroup", c.text)
hi("SnacksPickerPathHidden SnacksPickerPathIgnored SnacksPickerGitStatusIgnored", c.dim); hi("SnacksPickerGitStatusUntracked", c.green)
hi("SnacksIndent", c.line); hi("SnacksIndentScope", c.low)
hi("SnacksPickerBorder SnacksPickerInputBorder BlinkCmpMenuBorder BlinkCmpDocBorder WhichKeyBorder", c.line)
hi("GitSignsAdd", c.green); hi("GitSignsChange", c.accent); hi("GitSignsDelete", c.red)
hi("DiagnosticUnderlineError", nil, nil, { undercurl = true, sp = c.red }); hi("DiagnosticUnderlineWarn", nil, nil, { undercurl = true, sp = c.yellow })
hi("BufferLineBufferSelected", c.text, c.bg, { bold = true })
hi("BufferLineFill BufferLineOffsetSeparator", c.dim, c.raised)
