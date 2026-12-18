local profile = require("core.profile")
local enabled = profile.ai ~= nil
local work = profile.ai == "copilot"
local personal = profile.ai == "codex"
local keys = {
    { "<leader>at", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI chat" },
    { "<leader>an", "<cmd>CodeCompanionActions<cr>", mode = { "n", "x" }, desc = "AI actions" },
    { "<leader>aa", "<cmd>CodeCompanionChat Add<cr>", mode = "x", desc = "Add selection to chat" },
    { "<leader>ai", ":CodeCompanion ", mode = { "n", "x" }, desc = "AI inline edit" },
    { "<leader>ar", "<cmd>CodeCompanionCodeReview<cr>", desc = "Review agent changes" },
    { "<leader>aR", "<cmd>CodeCompanionCodeReview Branch<cr>", desc = "Review branch changes" },
}
if personal then
    vim.list_extend(keys, {
        { "<leader>ac", "<cmd>CodeCompanionCLI<cr>", desc = "Codex terminal agent" },
        { "<leader>aC", ":CodeCompanionCLI! ", desc = "Send Codex task and continue editing" },
    })
end

return {
    -- ── Work: Copilot contributes lower-priority Blink suggestions ──────
    {
        "zbirenbaum/copilot.lua", enabled = work,
        cmd = "Copilot", event = "InsertEnter",
        opts = {
            suggestion = { enabled = false }, panel = { enabled = false },
            filetypes = { ["*"] = true, ["dotenv"] = false, ["gitcommit"] = false,
                ["markdown"] = false, ["help"] = false, ["codecompanion"] = false },
            should_attach = function(_, name)
                local basename = vim.fs.basename(name or "")
                return basename ~= "" and not basename:match("^%.env")
                    and not vim.tbl_contains({ ".dev.vars", "secrets.lua", "secrets.zsh", ".tmp_local_rc", "localnvimvariables.lua" }, basename)
            end,
        },
    },
    -- ── Both: chat, inline edits, agent review ──────────────────────────
    {
        "olimorris/codecompanion.nvim", enabled = enabled, version = "v20.3.0",
        dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
        opts = function()
            local interactions = { chat = { adapter = profile.ai }, inline = { adapter = profile.ai } }
            if personal then
                interactions.cli = {
                    agent = "codex",
                    agents = { codex = { cmd = "codex", args = {}, resume_args = { "resume", "--last" }, description = "Codex CLI" } },
                }
            end
            return {
                interactions = interactions,
                adapters = {
                    http = {
                        opts = { show_presets = false },
                        copilot = work and function()
                            return require("codecompanion.adapters").extend("copilot", {})
                        end or nil,
                    },
                    acp = {
                        opts = { show_presets = false },
                        codex = personal and function()
                            return require("codecompanion.adapters").extend("codex", {
                                defaults = { auth_method = "chat-gpt" },
                            })
                        end or nil,
                    },
                },
            }
        end,
        keys = keys,
        cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCLI", "CodeCompanionCodeReview" },
    },
    {
        "MeanderingProgrammer/render-markdown.nvim", ft = { "markdown", "codecompanion" },
        dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
        opts = { file_types = { "markdown", "codecompanion" } },
    },
    -- ── Experimental: 99 through an explicitly installed OpenCode CLI ──
    -- OpenCode must be authenticated to the approved account/provider.
    {
        "ThePrimeagen/99",
        enabled = personal and profile.has("opencode"),
        config = function()
            local ai = require("99")
            ai.setup({
                provider = ai.Providers.OpenCodeProvider,
                completion = { source = "blink" },
                md_files = { "AGENTS.md" },
            })
            vim.keymap.set("x", "<leader>9v", ai.visual, { desc = "99: implement selection" })
            vim.keymap.set("n", "<leader>9s", ai.search, { desc = "99: background search" })
            vim.keymap.set("n", "<leader>9x", ai.stop_all_requests, { desc = "99: stop requests" })
            vim.keymap.set("n", "<leader>9m", function() require("99.extensions.telescope").select_model() end, { desc = "99: select model" })
        end,
    },
}
