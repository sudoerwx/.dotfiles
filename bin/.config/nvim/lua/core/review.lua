local M = {}
function M.setup()
    vim.api.nvim_create_user_command("PRDiff", function(args)
        if vim.fn.executable("gh") ~= 1 then vim.notify("Install GitHub CLI first.", vim.log.levels.WARN); return end
        local argv = { "gh", "pr", "diff" }
        if args.args ~= "" then
            if not args.args:match("^%d+$") then vim.notify("Use a numeric PR number.", vim.log.levels.ERROR); return end
            table.insert(argv, args.args)
        end
        vim.system(argv, { text = true }, function(result)
            vim.schedule(function()
                if result.code ~= 0 then vim.notify("PR diff failed. Check gh auth and repository.", vim.log.levels.ERROR); return end
                local buf = vim.api.nvim_create_buf(false, true)
                vim.bo[buf].filetype = "diff"
                vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(result.stdout or "", "\n", { plain = true }))
                vim.bo[buf].modifiable = false
                vim.cmd("botright new")
                vim.api.nvim_win_set_buf(0, buf)
                vim.notify("Review the diff locally. Select relevant hunks and use <leader>aa to add them to an explicitly opened AI chat.")
            end)
        end)
    end, { nargs = "?", desc = "Read-only GitHub PR diff (optional PR number)" })
    vim.keymap.set("n", "<leader>gpf", ":PRDiff ", { desc = "PR: read-only diff" })
end
return M
