local languages = { "lua", "vim", "vimdoc", "query", "bash", "markdown", "markdown_inline",
    "javascript", "typescript", "tsx", "jsdoc", "html", "css", "json", "yaml", "gitignore", "diff", "java",
    "c", "cpp", "python", "rust", "go", "toml" }
local function enable_highlights(buf, filetype)
    local language = vim.treesitter.language.get_lang(filetype) or filetype
    local ok, loaded = pcall(vim.treesitter.language.add, language)
    if not ok or not loaded then return end
    -- A parser can be installed without compatible highlight queries.
    local query_ok, highlights = pcall(vim.treesitter.query.get, language, "highlights")
    if not query_ok or not highlights then
        vim.bo[buf].syntax = filetype
        return
    end
    vim.treesitter.start(buf, language)
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
end

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local ts = require("nvim-treesitter")
        vim.api.nvim_create_user_command("DotfilesParsers", function() ts.install(languages) end, { desc = "Install recommended Tree-sitter parsers" })
        local group = vim.api.nvim_create_augroup("DotfilesTreesitter", { clear = true })
        vim.api.nvim_create_autocmd("BufReadPre", {
            group = group,
            callback = function(event)
                if vim.b[event.buf].dotfiles_large_file_full then return end
                local stat = vim.uv.fs_stat(event.file)
                vim.b[event.buf].dotfiles_large_file = stat and stat.size >= 1024 * 1024 or nil
            end,
        })
        local function stop_expensive_highlights(buf)
            vim.treesitter.stop(buf)
            vim.bo[buf].syntax = vim.bo[buf].filetype
            vim.wo[0][0].foldmethod = "manual"
        end
        -- Bundled ftplugins can start a highlighter after our FileType callback.
        vim.api.nvim_create_autocmd("BufWinEnter", {
            group = group,
            callback = function(event)
                if vim.b[event.buf].dotfiles_large_file then stop_expensive_highlights(event.buf) end
            end,
        })
        vim.api.nvim_create_autocmd("FileType", {
            group = group,
            callback = function(event)
                local buf = event.buf
                if vim.bo[buf].buftype == "" and not vim.b[buf].dotfiles_large_file_full then
                    if vim.b[buf].dotfiles_large_file or vim.api.nvim_buf_line_count(buf) >= 20000
                        or #(vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] or "") >= 16000 then
                        vim.b[buf].dotfiles_large_file = true
                        stop_expensive_highlights(buf)
                        vim.api.nvim_buf_create_user_command(buf, "LargeFileFull", function()
                            vim.b[buf].dotfiles_large_file_full = true
                            vim.b[buf].dotfiles_large_file = nil
                            enable_highlights(buf, vim.bo[buf].filetype)
                        end, { desc = "Enable Tree-sitter highlighting, folding and indent for this file", force = true })
                        return
                    end
                end
                enable_highlights(buf, event.match)
            end,
        })
    end,
}
