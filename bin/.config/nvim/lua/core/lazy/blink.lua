local work = require("core.profile").ai == "copilot"

return {
    "saghen/blink.cmp",
    -- Pin a released matcher; no compiler/Rust toolchain is needed.
    version = "^1.10.2",
    dependencies = {
        "rafamadriz/friendly-snippets",
        work and "fang2hou/blink-copilot" or nil,
        work and "zbirenbaum/copilot.lua" or nil,
    },
    opts = function()
        local sources = { default = { "lsp", "path", "snippets", "buffer" }, providers = {} }
        if work then
            table.insert(sources.default, "copilot")
            sources.providers.copilot = {
                name = "Copilot", module = "blink-copilot", async = true,
                score_offset = -100, opts = { max_completions = 2 },
            }
        end
        return {
            keymap = { preset = "default", ["<Tab>"] = { "accept", "snippet_forward", "fallback" } },
            completion = {
                documentation = { auto_show = true },
                list = { selection = { preselect = false, auto_insert = false } },
            },
            signature = { enabled = true },
            sources = sources,
            fuzzy = { implementation = "lua" },
        }
    end,
}
