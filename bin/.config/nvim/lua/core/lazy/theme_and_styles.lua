return {
    -- ── Selected theme ──────────────────────────────────────────────────
    {
        "rebelot/kanagawa.nvim", lazy = false, priority = 1000,
        opts = { transparent = true, undercurl = true, theme = "wave" },
        config = function(_, opts)
            require("kanagawa").setup(opts)
            vim.cmd.colorscheme("kanagawa")
            vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
            vim.api.nvim_set_hl(0, "LineNr", { fg = "#5eacd3" })
            vim.api.nvim_set_hl(0, "Comment", { fg = "#A3A3B5", italic = true })
        end,
    },
    "HiPhish/rainbow-delimiters.nvim",
    { "norcalli/nvim-colorizer.lua", main = "colorizer", opts = { "*" } },
    { "folke/todo-comments.nvim", dependencies = "nvim-lua/plenary.nvim", opts = {} },
    { "lukas-reineke/indent-blankline.nvim", main = "ibl", opts = {} },
}
