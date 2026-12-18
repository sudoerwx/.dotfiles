return {
    "nvim-lualine/lualine.nvim",
    opts = function()
        local theme = vim.deepcopy(require("lualine.themes.gruvbox-material"))
        for _, mode in ipairs({ "inactive", "insert", "normal", "replace", "visual" }) do
            if theme[mode] and theme[mode].c then theme[mode].c.bg = "transparent" end
        end
        return {
            options = { globalstatus = true, theme = theme, component_separators = "" },
            sections = {
                lualine_a = { { "mode", right_padding = 2 } },
                lualine_b = { "branch", "diff" },
                lualine_c = { "filename" },
                lualine_x = { "filetype" },
                lualine_y = {
                    { "diagnostics", colored = false, symbols = { error = " ", warn = " ", hint = " ", info = " " } },
                    "fileformat", "encoding",
                },
                lualine_z = { "location" },
            },
            extensions = { "quickfix", "neo-tree", "nvim-dap-ui" },
        }
    end,
}
