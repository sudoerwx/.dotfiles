local M = {}

function M.setup()
    vim.api.nvim_create_user_command("PRDiff", function(args)
        if vim.fn.executable("gh") ~= 1 then
            vim.notify("Install GitHub CLI first.", vim.log.levels.WARN)
            return
        end
        local argv = { "gh", "pr", "diff" }
        if args.args ~= "" then
            if not args.args:match("^%d+$") then
                vim.notify("Use a numeric PR number.", vim.log.levels.ERROR)
                return
            end
            table.insert(argv, args.args)
        end
        vim.system(argv, { text = true }, vim.schedule_wrap(function(result)
            if result.code ~= 0 then
                local message = vim.trim(result.stderr or "")
                vim.notify(message ~= "" and message or "GitHub CLI could not fetch the PR diff.", vim.log.levels.ERROR)
                return
            end

            local buf = vim.api.nvim_create_buf(false, true)
            vim.bo[buf].bufhidden = "wipe"
            local lines = vim.split(result.stdout or "", "\n", { plain = true })
            if lines[#lines] == "" then table.remove(lines) end
            vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
            vim.bo[buf].modifiable = false
            vim.cmd("botright sbuffer " .. buf)
            vim.bo[buf].filetype = "diff"
        end))
    end, { nargs = "?", desc = "Read-only GitHub PR diff (optional PR number)" })
    vim.keymap.set("n", "<leader>gpf", ":PRDiff ", { desc = "PR: read-only diff" })
end

return M
