local languages = { "lua", "vim", "vimdoc", "query", "bash", "markdown", "markdown_inline",
    "javascript", "typescript", "tsx", "jsdoc", "html", "css", "json", "yaml", "gitignore", "diff", "java",
    "c", "cpp", "python", "rust", "go", "toml" }
return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local ts = require("nvim-treesitter")
        vim.api.nvim_create_user_command("DotfilesParsers", function() ts.install(languages) end, { desc = "Install recommended Tree-sitter parsers" })
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("DotfilesTreesitter", { clear = true }),
            callback = function(event)
                local language = vim.treesitter.language.get_lang(event.match) or event.match
                local ok, loaded = pcall(vim.treesitter.language.add, language)
                if not ok or not loaded then return end
                -- Installed parsers can outlive the queries they were built for.
                local query_ok, highlights = pcall(vim.treesitter.query.get, language, "highlights")
                if not query_ok or not highlights then
                    vim.bo[event.buf].syntax = event.match
                    return
                end
                vim.treesitter.start(event.buf, language)
                vim.wo.foldmethod = "expr"
                vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
                vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end,
        })
    end,
}
