local profile = require("core.profile")

local function time_machine()
    local file = vim.api.nvim_buf_get_name(0)
    local root = vim.fs.root(0, ".git")
    if not root or file == "" or vim.bo.buftype ~= "" then
        vim.notify("Open a file in a Git worktree to use the time machine.", vim.log.levels.WARN)
        return
    end
    local cwd = vim.uv.fs_realpath(vim.fn.getcwd()) or vim.fn.getcwd()
    local path = vim.fs.relpath(cwd, vim.uv.fs_realpath(file) or file)
    -- Agitator resolves Git history relative to cwd and expects a plain path.
    if vim.fs.root(cwd, ".git") == root and path and path:match("^[%w%._%-%/]+$") then
        require("agitator").git_time_machine()
    else
        vim.cmd.DiffviewFileHistory(vim.fn.fnameescape(file))
    end
end
return {
    -- Daily CLI Git remains the source of truth; these are editor conveniences.
    {
        "lewis6991/gitsigns.nvim",
        opts = {
            current_line_blame = true,
            signs = { add = { text = "▎" }, change = { text = "▎" }, delete = { text = "_" },
                topdelete = { text = "‾" }, changedelete = { text = "▎" } },
            on_attach = function(bufnr)
                local gs = require("gitsigns")
                local function map(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc }) end
                map("]h", function() gs.nav_hunk("next") end, "Next Git hunk")
                map("[h", function() gs.nav_hunk("prev") end, "Previous Git hunk")
                map("<leader>gP", gs.preview_hunk, "Preview Git hunk")
                map("<leader>gs", gs.stage_hunk, "Stage Git hunk")
                map("<leader>gB", function() gs.blame_line({ full = true }) end, "Blame line")
            end,
        },
    },
    { "tpope/vim-fugitive", keys = {
        { "<leader>gb", "<cmd>Git blame<cr>", desc = "Git blame" },
        { "<leader>gg", "<cmd>Git<cr>", desc = "Git status" },
    } },
    { "emmanueltouzery/agitator.nvim", keys = {
        { "<leader>gt", time_machine, desc = "Git time machine" },
    } },
    { "NeogitOrg/neogit", dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope.nvim" },
        opts = {}, keys = { { "<leader>gn", "<cmd>Neogit<cr>", desc = "Neogit" } } },
    {
        "sindrets/diffview.nvim", dependencies = "nvim-lua/plenary.nvim",
        cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
        opts = {
            enhanced_diff_hl = true,
            hooks = {
                diff_buf_win_enter = function(_, win, ctx)
                    vim.wo[win].wrap = true
                    if ctx.layout_name ~= "diff2_horizontal" and ctx.layout_name ~= "diff2_vertical" then return end
                    local old_side = ctx.symbol == "a"
                    local line = old_side and "DiffDelete" or "DiffAdd"
                    local text = old_side and "DiffviewRemovedText" or "DiffviewAddedText"
                    vim.wo[win].winhl = vim.wo[win].winhl
                        :gsub("DiffChange:DiffviewDiffChange", "DiffChange:" .. line)
                        :gsub("DiffText:DiffviewDiffText", "DiffText:" .. text)
                end,
            },
        },
        keys = {
            { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Review working-tree diff" },
            { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File history" },
            { "<leader>gD", ":DiffviewOpen ", desc = "Review revision/range" },
        },
    },
    -- PR list -> PR overview -> split review -> comments -> explicit submit.
    {
        "pwntester/octo.nvim", enabled = profile.has("review"),
        dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope.nvim", "nvim-tree/nvim-web-devicons" },
        cmd = "Octo", opts = { picker = "telescope" },
        keys = {
            { "<leader>gpl", "<cmd>Octo pr list<cr>", desc = "PRs: list" },
            { "<leader>gpo", ":Octo pr edit ", desc = "PR: open by number" },
            { "<leader>gpb", "<cmd>Octo review browse<cr>", desc = "PR: browse changed files" },
            { "<leader>gpr", "<cmd>Octo review start<cr>", desc = "PR: start review" },
            { "<leader>gpc", "<cmd>Octo review comments<cr>", desc = "PR: pending comments" },
            { "<leader>gpe", "<cmd>Octo review close<cr>", desc = "PR: close review" },
        },
    },
}
