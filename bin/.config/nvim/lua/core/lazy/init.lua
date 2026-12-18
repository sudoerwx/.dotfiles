return {
    -- ── Editing and text objects ─────────────────────────────────────────
    "sudoerwx/vim-gitcommit-issue-id",
    "tpope/vim-repeat",
    "tpope/vim-abolish",
    { "gbprod/cutlass.nvim", opts = {} },
    "wellle/targets.vim",
    "unblevable/quick-scope",
    "machakann/vim-sandwich",
    "nvim-tree/nvim-web-devicons",
    { "sudoerwx/vim-ray-so-beautiful", keys = { { "<F2>", "<cmd>Ray<cr>", mode = "x", desc = "Code screenshot" } } },
    { "folke/which-key.nvim", version = "^3.17.0", event = "VeryLazy", opts = {
        spec = {
            { "<leader>f", group = "Find" }, { "<leader>g", group = "Git" },
            { "<leader>a", group = "AI" }, { "<leader>c", group = "Code" },
            { "<leader>v", group = "Debug" }, { "<leader>t", group = "Tests/toggles" },
            { "<leader>=", group = "Format" }, { "<leader>9", group = "99" },
        },
    } },
}
