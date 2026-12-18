local group = vim.api.nvim_create_augroup("Dotfiles", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

-- Neovim ships the undo tree as an optional runtime package.
autocmd("CmdUndefined", {
    group = group,
    pattern = "Undotree",
    callback = function() vim.cmd.packadd("nvim.undotree") end,
})

-- Copy feedback and readable prose without wrapping code globally.
autocmd("TextYankPost", {
    group = group,
    callback = function() vim.hl.on_yank({ higroup = "HighlightedyankRegion", timeout = 700 }) end,
})
autocmd("FileType", {
    group = group,
    pattern = { "markdown", "gitcommit", "diff", "codecompanion", "octo" },
    callback = function() vim.opt_local.wrap = true end,
})
-- Apply after diffthis sets its window options.
autocmd("OptionSet", {
    group = group,
    pattern = "diff",
    callback = function()
        local win = vim.api.nvim_get_current_win()
        if not vim.wo[win].diff then return end
        vim.schedule(function()
            if vim.api.nvim_win_is_valid(win) and vim.wo[win].diff then
                vim.wo[win].wrap = true
            end
        end)
    end,
})
autocmd({ "FocusGained", "BufEnter" }, {
    group = group,
    callback = function()
        if vim.bo.buftype == "" and vim.fn.mode() ~= "c" then pcall(vim.cmd.checktime) end
    end,
})

-- Native buffer-local LSP controls. Other standard gr* mappings are built in.
autocmd("LspAttach", {
    group = group,
    callback = function(event)
        local function map(lhs, rhs, desc, mode)
            vim.keymap.set(mode or "n", lhs, rhs, { buffer = event.buf, desc = desc, silent = true })
        end
        map("gd", vim.lsp.buf.definition, "LSP: definition")
        map("gD", vim.lsp.buf.declaration, "LSP: declaration")
        map("gi", vim.lsp.buf.implementation, "LSP: implementation")
        map("gt", vim.lsp.buf.type_definition, "LSP: type definition")
        map("<leader>rn", vim.lsp.buf.rename, "LSP: rename")
        map("<leader>ca", vim.lsp.buf.code_action, "LSP: code action", { "n", "x" })
        map("<C-k>", vim.lsp.buf.signature_help, "LSP: signature help", "i")
        map("<leader>ch", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
        end, "LSP: toggle inlay hints")
        map("<leader>cl", function() vim.lsp.codelens.refresh({ bufnr = event.buf }) end, "LSP: refresh codelens")
    end,
})
