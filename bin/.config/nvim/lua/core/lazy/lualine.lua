return {
    "nvim-lualine/lualine.nvim",
    opts = {
        options = { globalstatus = true, theme = "auto", component_separators = "" },
        sections = {
            lualine_a = { "mode" }, lualine_b = { "branch", "diff" },
            lualine_c = { "filename" }, lualine_x = { "filetype" },
            lualine_y = { "diagnostics", "encoding" }, lualine_z = { "location" },
        },
        extensions = { "quickfix", "neo-tree", "nvim-dap-ui" },
    },
}
