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
        "olimorris/codecompanion.nvim", enabled = enabled, version = "^20.3.0",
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
        enabled = profile.has("opencode"),
        config = function()
            local ai = require("99")
            local config = vim.env.XDG_CONFIG_HOME or vim.fn.expand("~/.config")
            -- Let 99 handle #skills and @files without requiring blink.compat.
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "99prompt",
                callback = function(event) vim.b[event.buf].completion = false end,
            })
            ai.setup({
                provider = ai.Providers.OpenCodeProvider,
                completion = {
                    source = "native",
                    custom_rules = { vim.fs.joinpath(config, "opencode", "skills") },
                },
                md_files = { "AGENTS.md" },
                in_flight_options = { enable = true },
            })

            local function map(mode, key, action, desc)
                vim.keymap.set(mode, "<leader>9" .. key, action, { desc = "99: " .. desc })
            end
            map("x", "v", ai.visual, "edit selection")
            map("x", "vv", ai.visual, "edit selection")
            map("x", "vp", ai.visual_prompt or ai.visual, "prompt for selection")
            map("n", "s", ai.search, "background search")
            map("n", "x", ai.stop_all_requests, "stop requests")
            map("n", "m", function() require("99.extensions.telescope").select_model() end, "select model")
            map("n", "i", ai.info, "inspect requests and skills")
            map("n", "l", ai.view_logs, "choose request log")

            -- Public 99 currently has a log picker but no next/previous actions.
            -- Its in-memory cache is newest first. Match the open log by its first entry.
            local function cycle_log(step)
                local ok, logger = pcall(require, "99.logger.logger")
                if not ok or not logger.logs then return ai.view_logs() end
                local logs = logger.logs()
                if #logs == 0 then return vim.notify("99: no cached request logs") end
                local first = vim.api.nvim_buf_get_lines(0, 0, 1, false)[1]
                local index = 1
                for i, lines in ipairs(logs) do
                    if lines[1] == first then
                        index = (i - 1 + step) % #logs + 1
                        break
                    end
                end
                require("99.window").display_full_screen_message(logs[index])
            end
            map("n", "n", ai.next_request_logs or function() cycle_log(-1) end, "next request log")
            map("n", "p", ai.prev_request_logs or function() cycle_log(1) end, "previous request log")
        end,
    },
}
