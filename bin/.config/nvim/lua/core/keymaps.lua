local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true })
end

-- ── Files, saves & editing ───────────────────────────────────────────────
map({ "n", "i" }, "<C-s>", "<Esc><cmd>write<cr>", "Save file")
map("n", "<leader>ws", "<cmd>noautocmd write<cr>", "Save without autocmds")
map({ "n", "x" }, "<leader>d", "d", "Cut")
map("n", "<leader>dd", "dd", "Cut line")
map("n", "<leader>D", "D", "Cut to end of line")
map("x", "p", '"_dP', "Paste without overwriting register")
map("n", "<C-u>", "<C-u>zz", "Scroll up (centered)")
map("n", "<C-d>", "<C-d>zz", "Scroll down (centered)")
map("n", "<leader>x", function()
    local path = vim.api.nvim_buf_get_name(0)
    if path ~= "" then vim.system({ "chmod", "+x", path }, {}, function(result)
        if result.code ~= 0 then vim.schedule(function() vim.notify("chmod failed", vim.log.levels.ERROR) end) end
    end) end
end, "Make file executable")
map("n", "<leader>u", "<cmd>Undotree<cr>", "Undo history")

-- ── Diagnostics, quickfix and formatting ─────────────────────────────────
map("n", "<leader>q", vim.diagnostic.setloclist, "Diagnostics: location list")
map("n", "<leader>cd", vim.diagnostic.open_float, "Diagnostics: current line")
map({ "n", "x" }, "<leader>==", function() require("conform").format({ async = true }) end, "Format")
map({ "n", "x" }, "<leader>=n", vim.lsp.buf.format, "Format with LSP only")
map("n", "<leader>cn", function() require("neogen").generate() end, "Generate documentation")

-- ── Buffers and windows ──────────────────────────────────────────────────
map("n", "<S-h>", "<cmd>bprevious<cr>", "Previous buffer")
map("n", "<S-l>", "<cmd>bnext<cr>", "Next buffer")
map("n", "<M-q>", "<cmd>confirm bdelete<cr>", "Close current buffer")
for _, direction in ipairs({ "h", "j", "k", "l" }) do
    map("n", "<leader>" .. direction, "<cmd>wincmd " .. direction .. "<cr>", "Focus split " .. direction)
end
map("n", "<leader>-", "<cmd>vertical resize -5<cr>", "Shrink split")
map("n", "<leader>+", "<cmd>vertical resize +5<cr>", "Grow split")
map("n", "<leader>tw", function() vim.opt_local.wrap = not vim.wo.wrap end, "Toggle line wrap")

-- ── Tmux project navigation ──────────────────────────────────────────────
map("n", "<C-f>", function()
    if not vim.env.TMUX then vim.notify("Sessionizer requires tmux", vim.log.levels.WARN); return end
    vim.system({ "tmux", "new-window", "-c", vim.fn.getcwd(), "tmux-sessionizer" })
end, "Switch tmux project")
