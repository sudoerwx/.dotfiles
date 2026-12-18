return {
    -- ── Colorschemes ──────────────────────────────────────────────────────
    {
        "rebelot/kanagawa.nvim", lazy = false, priority = 1000,
        opts = {
            compile = true,
            undercurl = true,
            commentStyle = { italic = true },
            functionStyle = {},
            keywordStyle = { italic = true },
            statementStyle = { bold = true },
            typeStyle = {},
            transparent = true,
            dimInactive = false,
            terminalColors = true,
            theme = "wave",
            background = { dark = "wave", light = "lotus" }, -- Try "dragon" for dark.
        },
        config = function(_, opts)
            require("kanagawa").setup(opts)
        end,
    },
    "sainnhe/gruvbox-material",
    "shaunsingh/nord.nvim",
    {
        "AlexvZyl/nordic.nvim",
        opts = {
            bold_keywords = false,
            italic_comments = true,
            transparent = { bg = true, float = true },
            bright_border = false,
            reduced_blue = true,
            swap_backgrounds = false,
            cursorline = { bold = false, bold_number = true, theme = "dark", blend = 0.85 },
            visual = { bold = false, bold_number = true, theme = "dark" },
            noice = { style = "classic" },
            telescope = { style = "flat" },
            leap = { dim_backdrop = false },
            ts_context = { dark_background = true },
        },
    },
    {
        "folke/tokyonight.nvim",
        opts = {
            transparent = true,
            terminal_colors = true,
            styles = { sidebars = "transparent", floats = "transparent" },
        },
    },
    {
        "catppuccin/nvim", name = "catppuccin",
        opts = { transparent_background = true },
    },

    -- ── Editor styling ────────────────────────────────────────────────────
    "HiPhish/rainbow-delimiters.nvim",
    { "norcalli/nvim-colorizer.lua", main = "colorizer", opts = { "*" } },
    { "folke/todo-comments.nvim", dependencies = "nvim-lua/plenary.nvim", opts = {} },
    { "lukas-reineke/indent-blankline.nvim", main = "ibl", opts = {} },
}
