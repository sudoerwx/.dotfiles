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
    {
        "sainnhe/gruvbox-material",
        init = function() vim.g.gruvbox_material_transparent_background = 2 end,
    },
    {
        "shaunsingh/nord.nvim",
        init = function() vim.g.nord_disable_background = true end,
    },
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
    {
        "norcalli/nvim-colorizer.lua",
        config = function() require("colorizer").setup({ "*" }, { css = true }) end,
    },
    {
        "folke/todo-comments.nvim", dependencies = "nvim-lua/plenary.nvim",
        opts = {
            colors = {
                default = { "#A387D8", "Identifier", "#7C3AED" },
                error = { "#DB4B4B", "DiagnosticError", "ErrorMsg", "#DC2626" },
                hint = { "#12B981", "DiagnosticHint", "#10B981" },
                info = { "#0EB9D7", "DiagnosticInfo", "#2563EB" },
                warning = { "#E0AF68", "DiagnosticWarning", "WarningMsg", "#FBBF24" },
            },
            keywords = {
                FIX = { alt = { "fixme", "bug", "fixit", "issue" } },
                HACK = { alt = { "hack" } },
                NOTE = { alt = { "note", "info" } },
                PERF = { alt = { "perf", "optim", "performance", "optimize" } },
                TODO = { alt = { "todo" } },
                WARN = { alt = { "warn", "warning", "xxx" } },
            },
        },
    },
    {
        "lukas-reineke/indent-blankline.nvim", main = "ibl",
        config = function()
            local palette = {
                { "RainbowRed", "#E06C75" }, { "RainbowYellow", "#E5C07B" }, { "RainbowBlue", "#61AFEF" },
                { "RainbowOrange", "#D19A66" }, { "RainbowGreen", "#98C379" },
                { "RainbowViolet", "#C678DD" }, { "RainbowCyan", "#56B6C2" },
            }
            local groups = vim.tbl_map(function(color) return color[1] end, palette)
            local hooks = require("ibl.hooks")
            hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
                for _, color in ipairs(palette) do
                    vim.api.nvim_set_hl(0, color[1], { fg = color[2] })
                end
            end)
            vim.g.rainbow_delimiters = { highlight = groups }
            require("ibl").setup({ scope = { highlight = groups } })
            hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
        end,
    },
}
