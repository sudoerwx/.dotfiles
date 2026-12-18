-- Keep the familiar buffer strip without maintaining dozens of highlights.
return {
    "akinsho/bufferline.nvim",
    dependencies = "nvim-tree/nvim-web-devicons",
    opts = { options = { diagnostics = "nvim_lsp", separator_style = "thin" },
        highlights = { fill = { bg = "none" }, background = { bg = "none" } } },
}
