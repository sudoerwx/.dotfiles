-- ── Editing ──────────────────────────────────────────────────────────────
vim.g.mapleader = " "
vim.g.maplocalleader = " "
local o = vim.opt
o.number = true
o.relativenumber = true
o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4
o.expandtab = true
o.smartindent = true
o.smartcase = true
o.ignorecase = true
o.hlsearch = false
o.incsearch = true
o.scrolloff = 8
o.signcolumn = "yes"
o.updatetime = 250
o.confirm = true
o.showmatch = true
o.colorcolumn = "120"
o.wrap = false
o.list = true
o.listchars = { eol = "↲", tab = "» ", trail = "·", extends = "<", precedes = ">", conceal = "┊", nbsp = "␣" }
o.shortmess:append("c")

-- ── Persistence & display ────────────────────────────────────────────────
o.undofile = true
o.swapfile = true
o.backup = false
o.foldlevelstart = 99
o.termguicolors = true
o.winborder = "rounded"
o.laststatus = 3

-- ── Clipboard ────────────────────────────────────────────────────────────
-- Native providers (pbcopy, wl-copy, xclip, win32yank) take precedence.
-- On remote terminals, Neovim can use OSC 52 when no provider is available.
if vim.fn.has("wsl") == 1 and vim.fn.executable("win32yank.exe") == 1 then
    vim.g.clipboard = {
        name = "win32yank",
        copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
        paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
        cache_enabled = 0,
    }
end
o.clipboard = "unnamedplus"

-- ── Diagnostics ──────────────────────────────────────────────────────────
local severity = vim.diagnostic.severity
vim.diagnostic.config({
    virtual_text = { current_line = true, source = "if_many" },
    signs = { text = { [severity.ERROR] = "", [severity.WARN] = "", [severity.HINT] = "󰌵", [severity.INFO] = "" } },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = { source = "if_many", border = "rounded" },
})
