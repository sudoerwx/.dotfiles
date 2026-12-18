local profile = require("core.profile")
local servers = { "lua_ls" }
if profile.has("web") then
    vim.list_extend(servers, { "ts_ls", "eslint", "html", "cssls", "cssmodules_ls", "emmet_ls", "jsonls", "tailwindcss", "angularls", "bashls", "yamlls" })
end
if profile.has("embedded") then vim.list_extend(servers, { "clangd", "cmake" }) end
if profile.has("python") then table.insert(servers, "pyright") end
if profile.has("go") then table.insert(servers, "gopls") end
if profile.has("rust") then table.insert(servers, "rust_analyzer") end
if profile.has("java") then table.insert(servers, "jdtls") end

return {
    {
        "mason-org/mason.nvim",
        opts = {},
    },
    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig", "saghen/blink.cmp" },
        config = function()
            vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
            -- Copilot is exclusively controlled by the selected AI profile,
            -- including machines where the old language server is installed.
            require("mason-lspconfig").setup({
                ensure_installed = servers,
                automatic_enable = { exclude = { "copilot" } },
            })
            require("core.tools").setup()
        end,
    },
}
