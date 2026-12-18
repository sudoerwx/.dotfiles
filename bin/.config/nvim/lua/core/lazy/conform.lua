local prettier = { "prettierd", "prettier", stop_after_first = true }
return {
    "stevearc/conform.nvim",
    opts = {
        default_format_opts = { lsp_format = "fallback" },
        formatters_by_ft = {
            lua = { "stylua" }, sh = { "shfmt" }, bash = { "shfmt" },
            python = { "ruff_organize_imports", "ruff_format" },
            rust = { "rustfmt" }, go = { "gofmt" },
            c = { "clang_format" }, cpp = { "clang_format" },
            javascript = prettier, javascriptreact = prettier,
            typescript = prettier, typescriptreact = prettier,
            json = prettier, jsonc = prettier, css = prettier,
            html = prettier, yaml = prettier, markdown = prettier,
        },
    },
    cmd = { "ConformInfo" },
}
