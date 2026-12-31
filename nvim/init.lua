-- tay's Neovim: works like VS Code, with Claude Code on the right. Space shows a menu of everything.
vim.g.mapleader = " "
local o, map = vim.o, vim.keymap.set
o.number, o.cursorline, o.signcolumn, o.scrolloff = true, true, "yes", 6
o.expandtab, o.shiftwidth, o.tabstop, o.smartindent = true, 2, 2, true
o.ignorecase, o.smartcase, o.undofile, o.confirm, o.autoread = true, true, true, true, true
o.mouse, o.clipboard, o.splitright, o.splitbelow, o.wrap = "a", "unnamedplus", true, true, false
o.winborder, o.termguicolors, o.showmode, o.laststatus, o.updatetime = "rounded", true, false, 3, 300
o.keymodel, o.whichwrap = "startsel,stopsel", "b,s,<,>,[,]"   -- Shift and arrows select, arrows cross line ends
o.shortmess = o.shortmess .. "I"
vim.cmd.colorscheme("tay")

local modes = { n = "NORMAL", i = "WRITE", v = "SELECT", V = "SELECT LINES", ["\22"] = "SELECT BLOCK", c = "COMMAND", R = "REPLACE", t = "TERMINAL" }
function _G.TayMode() return modes[vim.fn.mode()] or vim.fn.mode() end
o.statusline = "%#TabLineSel# %{v:lua.TayMode()} %* %{get(b:,'gitsigns_head','')}  %f %m%r%=%{%v:lua.vim.diagnostic.status()%}  %{&filetype}  %l:%c "

-- Tells kitty that Neovim is open, so Ctrl+Shift shortcuts come here (see kitty.conf)
local function kitty(on) pcall(vim.api.nvim_ui_send, "\27]1337;SetUserVar=in_editor" .. (on and "=MQ==" or "") .. "\7") end
vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, { callback = function() kitty(true) end })
vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, { callback = function() kitty(false) end })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, { callback = function() if vim.fn.mode() ~= "c" and vim.bo.buftype == "" then vim.cmd.checktime() end end })
vim.api.nvim_create_autocmd("TextYankPost", { callback = function() vim.hl.on_yank({ higroup = "Search", timeout = 150 }) end })

-- Editing keys as in VS Code. They work while writing too.
local all = { "n", "i", "x" }
map(all, "<C-s>", "<cmd>write<cr>", { desc = "Save" })
map(all, "<C-z>", "<cmd>undo<cr>", { desc = "Undo" })
map(all, "<C-y>", "<cmd>redo<cr>", { desc = "Redo" })
map(all, "<C-a>", "<Esc>ggVG", { desc = "Select all" })
map("x", "<C-c>", "ygv<Esc>", { desc = "Copy" })
map("x", "<C-x>", "d", { desc = "Cut" })
map("n", "<C-v>", '"+P', { desc = "Paste" }); map("x", "<C-v>", '"_d"+P', { desc = "Paste" }); map("i", "<C-v>", "<C-r><C-o>+", { desc = "Paste" })
map("n", "<C-q>", "<C-v>", { desc = "Select a block" })
map("n", "<C-/>", "gcc", { remap = true, desc = "Comment" }); map("x", "<C-/>", "gc", { remap = true, desc = "Comment" }); map("i", "<C-/>", "<Esc>gcca", { remap = true, desc = "Comment" })
map("n", "<M-Up>", "<cmd>move .-2<cr>==", { desc = "Line up" }); map("n", "<M-Down>", "<cmd>move .+1<cr>==", { desc = "Line down" })
map("x", "<M-Up>", ":move '<-2<cr>gv=gv", { silent = true, desc = "Lines up" }); map("x", "<M-Down>", ":move '>+1<cr>gv=gv", { silent = true, desc = "Lines down" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Leave the terminal" })
for _, k in ipairs({ "h", "j", "k", "l" }) do map("n", "<C-" .. k .. ">", "<C-w>" .. k, { desc = "Go to the window beside" }) end

-- Extensions. Exact versions are in nvim-pack-lock.json; update with :lua vim.pack.update()
local gh = "https://github.com/"
local ok, why = pcall(vim.pack.add, {
  gh .. "folke/snacks.nvim", gh .. "folke/which-key.nvim", gh .. "akinsho/bufferline.nvim", gh .. "lewis6991/gitsigns.nvim",
  gh .. "neovim/nvim-lspconfig", gh .. "nvim-treesitter/nvim-treesitter", gh .. "nvim-mini/mini.pairs", gh .. "coder/claudecode.nvim",
  { src = gh .. "saghen/blink.cmp", version = vim.version.range("1.*") }, { src = gh .. "jake-stewart/multicursor.nvim", version = "1.0" },
}, { confirm = false })
if not ok then vim.notify("Extensions are missing. Connect to the internet and start Neovim again.\n" .. tostring(why), vim.log.levels.WARN) return end

require("snacks").setup({
  explorer = { replace_netrw = true }, input = {}, notifier = {}, indent = { animate = { enabled = false } }, bigfile = {},
  picker = { prompt = "› ", icons = { files = { enabled = false } }, sources = { explorer = { hidden = true, toggles = { hidden = false }, layout = { layout = { width = 32 } }, win = { list = { keys = {
    ["<Right>"] = "confirm", ["<Left>"] = "explorer_close", ["<F2>"] = "explorer_rename", ["<Del>"] = "explorer_del", ["<C-n>"] = "explorer_add",
    ["<C-c>"] = { "explorer_yank", mode = { "n", "x" } }, ["<C-v>"] = "explorer_paste" } } } }, files = { hidden = true } } },
  dashboard = { width = 44, preset = { header = "NEOVIM", keys = {
    { key = "e", desc = "Files", action = function() Snacks.explorer() end },
    { key = "f", desc = "Find a file", action = function() Snacks.picker.files() end },
    { key = "r", desc = "Recent files", action = function() Snacks.picker.recent() end },
    { key = "n", desc = "New file", action = ":enew | startinsert" },
    { key = "c", desc = "Claude Code", action = ":ClaudeCode" },
    { key = "l", desc = "Learn Neovim (30 minutes)", action = ":Tutor" },
    { key = "q", desc = "Leave", action = ":qa" } } },
    sections = { { section = "header" }, { section = "keys", padding = 1 }, { text = { { "i writes, Esc stops, Space shows the menu", hl = "Comment" } }, align = "center" } } },
})
-- The file list opens beside the first file, as in VS Code. Not for commit messages or in small windows.
vim.api.nvim_create_autocmd("BufWinEnter", { callback = function(e)
  local file = vim.api.nvim_buf_get_name(e.buf)
  if file == "" or vim.bo[e.buf].buftype ~= "" or vim.fn.isdirectory(file) == 1 then return end
  if vim.o.columns < 100 or vim.o.diff or file:find("/%.git/") then return true end
  local cwd = vim.fn.getcwd()
  if cwd == vim.env.HOME or not vim.fs.relpath(cwd, file) then cwd = vim.fs.root(file, ".git") or vim.fs.dirname(file) end
  vim.schedule(function() if #Snacks.picker.get({ source = "explorer" }) == 0 then Snacks.explorer({ cwd = cwd, enter = false }) end end)
  return true
end })
local raised = { attribute = "bg", highlight = "StatusLine" }   -- follows the colour scheme
require("bufferline").setup({ highlights = { fill = { bg = raised }, background = { bg = raised }, close_button = { bg = raised }, buffer_selected = { italic = false } }, options = { diagnostics = "nvim_lsp", show_buffer_icons = false, separator_style = { "", "" }, indicator = { style = "none" }, modified_icon = "●", buffer_close_icon = "×", close_icon = "×",
  close_command = function(b) Snacks.bufdelete(b) end, offsets = { { filetype = "snacks_layout_box", text = "Files", text_align = "left" } } } })
require("gitsigns").setup({ current_line_blame = true, current_line_blame_opts = { delay = 600 } })
require("mini.pairs").setup()
require("which-key").setup({ preset = "helix", delay = 200, icons = { mappings = false, separator = "", group = "" } })
require("blink.cmp").setup({
  keymap = { preset = "super-tab", ["<CR>"] = { "accept", "fallback" } },
  completion = { documentation = { auto_show = true, auto_show_delay_ms = 300 }, menu = { draw = { columns = { { "label", "label_description", gap = 1 }, { "kind" } } } } },
  signature = { enabled = true },
})
require("claudecode").setup({ terminal = { split_side = "right", split_width_percentage = 0.35, provider = "snacks" } })

-- Language help. A language works as soon as its server is installed.
vim.lsp.config("lua_ls", { settings = { Lua = { runtime = { version = "LuaJIT" }, workspace = { library = { vim.env.VIMRUNTIME } } } } })
for _, s in ipairs({ "ts_ls", "pyright", "gopls", "rust_analyzer", "lua_ls", "bashls", "jsonls", "cssls", "html" }) do
  local cmd = (vim.lsp.config[s] or {}).cmd
  if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then vim.lsp.enable(s) end
end
vim.diagnostic.config({ virtual_text = { prefix = "●" }, severity_sort = true, signs = { text = { "●", "●", "●", "●" } } })
local langs = { "bash", "css", "diff", "fish", "go", "html", "java", "javascript", "json", "kotlin", "python", "qmljs", "rust", "toml", "tsx", "typescript", "yaml" }
if vim.fn.executable("tree-sitter") == 1 then _G.TayLangs = require("nvim-treesitter").install(langs) end
vim.api.nvim_create_autocmd("FileType", { callback = function(e) pcall(vim.treesitter.start, e.buf) end })

local mc = require("multicursor-nvim"); mc.setup()
map({ "n", "x" }, "<C-d>", function() mc.matchAddCursor(1) end, { desc = "Also select the next match" })
map({ "n", "x" }, "<C-M-Up>", function() mc.lineAddCursor(-1) end, { desc = "Cursor above" }); map({ "n", "x" }, "<C-M-Down>", function() mc.lineAddCursor(1) end, { desc = "Cursor below" })
mc.addKeymapLayer(function(set) set("n", "<Esc>", function() if mc.cursorsEnabled() then mc.clearCursors() else mc.enableCursors() end end) end)

-- Each line: name, VS Code key, menu key after Space, what it does
local P = Snacks.picker
for _, k in ipairs({
  { "Find a file", "<C-p>", "f", P.files }, { "All commands", "<C-S-p>", "p", P.commands }, { "Search in all files", "<C-S-f>", "g", P.grep }, { "Search in this file", "<C-f>", "/", P.lines },
  { "File list", "<C-b>", "e", function() Snacks.explorer() end }, { "File list", "<C-S-e>", nil, function() Snacks.explorer.reveal() end }, { "Git changes", "<C-S-g>", "s", P.git_status },
  { "Problems", "<C-S-m>", "m", P.diagnostics }, { "Recent files", nil, "r", P.recent }, { "Open files", nil, "b", P.buffers }, { "Parts of this file", "<C-S-o>", "o", P.lsp_symbols },
  { "Next file", "<C-Tab>", nil, "<cmd>BufferLineCycleNext<cr>" }, { "Previous file", "<C-S-Tab>", nil, "<cmd>BufferLineCyclePrev<cr>" }, { "Close this file", "<C-F4>", "x", function() Snacks.bufdelete() end },
  { "Go to definition", "<F12>", "d", P.lsp_definitions }, { "Where it is used", "<S-F12>", "u", P.lsp_references }, { "Rename everywhere", "<F2>", "n", vim.lsp.buf.rename }, { "Quick fix", "<C-.>", ".", vim.lsp.buf.code_action },
  { "Tidy the file", "<M-S-f>", "F", function() vim.lsp.buf.format() end }, { "Next problem", "<F8>", nil, function() vim.diagnostic.jump({ count = 1, float = true }) end }, { "What changed here", nil, "h", "<cmd>Gitsigns preview_hunk<cr>" },
  { "Save", nil, "w", "<cmd>write<cr>" }, { "Leave Neovim", nil, "q", "<cmd>qa<cr>" }, { "All keys", nil, "?", P.keymaps },
}) do
  if k[2] then map(all, k[2], k[4], { desc = k[1] }) end
  if k[3] then map("n", "<leader>" .. k[3], k[4], { desc = k[1] }) end
end
map({ "n", "i", "x", "t" }, "<C-`>", function() Snacks.terminal.toggle() end, { desc = "Terminal" }); map("n", "<leader>t", function() Snacks.terminal.toggle() end, { desc = "Terminal" })

-- Claude Code, with the keys of the VS Code extension: Ctrl+Esc opens or closes it, Alt+K sends what is selected
require("which-key").add({ { "<leader>c", group = "Claude Code", mode = { "n", "x" } } })
map({ "n", "i", "x", "t" }, "<C-Esc>", "<cmd>ClaudeCodeFocus<cr>", { desc = "Claude Code" })
map("x", "<M-k>", "<cmd>ClaudeCodeSend<cr>", { desc = "Send to Claude" }); map("n", "<M-k>", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Give this file to Claude" })
map("n", "<leader>cc", "<cmd>ClaudeCode<cr>", { desc = "Open or close" })
map("n", "<leader>cr", "<cmd>ClaudeCode --resume<cr>", { desc = "Go on with an old chat" })
map("n", "<leader>cf", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Give it this file" })
map("x", "<leader>cs", "<cmd>ClaudeCodeSend<cr>", { desc = "Send the selection" })
map("n", "<leader>cm", "<cmd>ClaudeCodeSelectModel<cr>", { desc = "Choose the model" })
map("n", "<leader>cy", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Take its change" })
map("n", "<leader>cn", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Refuse its change" })
