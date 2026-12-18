local highlights = {}
for _, group in ipairs({
    "background", "buffer_selected", "buffer_visible", "close_button",
    "close_button_selected", "close_button_visible", "diagnostic", "diagnostic_selected",
    "diagnostic_visible", "duplicate", "duplicate_selected", "duplicate_visible",
    "error", "error_diagnostic", "error_diagnostic_selected", "error_diagnostic_visible",
    "error_selected", "error_visible", "fill", "hint",
    "hint_diagnostic", "hint_diagnostic_selected", "hint_diagnostic_visible", "hint_selected",
    "hint_visible", "indicator_selected", "indicator_visible", "info",
    "info_diagnostic", "info_diagnostic_selected", "info_diagnostic_visible", "info_selected",
    "info_visible", "modified", "modified_selected", "modified_visible",
    "numbers", "numbers_selected", "numbers_visible", "offset_separator",
    "pick", "pick_selected", "pick_visible", "separator",
    "separator_selected", "separator_visible", "tab", "tab_close",
    "tab_selected", "tab_separator", "tab_separator_selected", "trunc_marker",
    "warning", "warning_diagnostic", "warning_diagnostic_selected", "warning_diagnostic_visible",
    "warning_selected", "warning_visible",
}) do
    highlights[group] = { bg = "none" }
end

return {
    "akinsho/bufferline.nvim",
    dependencies = "nvim-tree/nvim-web-devicons",
    opts = {
        options = { diagnostics = "nvim_lsp", separator_style = "thin" },
        highlights = highlights,
    },
}
