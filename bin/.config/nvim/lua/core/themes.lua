-- Choose catppuccin, kanagawa, nord, gruvbox-material, nordic, or tokyonight.
local colorscheme = "gruvbox-material"

local function apply_highlights()
    vim.cmd([[
        highlight SignColumn guibg=NONE
        highlight LineNr guifg=#5eacd3 guibg=NONE
        highlight HighlightedyankRegion term=bold ctermbg=0 guibg=#EEE8A9

        highlight GitGutterAdd guifg=#00b894 ctermfg=2 guibg=NONE ctermbg=NONE
        highlight GitGutterChange guifg=#fdcb6e ctermfg=3 guibg=NONE ctermbg=NONE
        highlight GitGutterDelete guifg=#ff7675 ctermfg=1 guibg=NONE ctermbg=NONE

        highlight DiagnosticSignError guibg=NONE
        highlight DiagnosticSignWarn guibg=NONE
        highlight DiagnosticSignHint guibg=NONE
        highlight DiagnosticSignInfo guibg=NONE

        highlight GitSignsAdd guifg=#00b894 ctermfg=2 guibg=NONE ctermbg=NONE
        highlight GitSignsChange guifg=#fdcb6e ctermfg=3 guibg=NONE ctermbg=NONE
        highlight GitSignsDelete guifg=#ff7675 ctermfg=1 guibg=NONE ctermbg=NONE
        highlight GitSignsChangeDelete guifg=#ff7675 ctermfg=1 guibg=NONE ctermbg=NONE

        highlight BufferOffset ctermbg=NONE guibg=NONE
        highlight BufferTabpageFill ctermbg=NONE guibg=NONE
        highlight BufferTabpagesSep ctermbg=NONE guibg=NONE
        highlight BufferScrollArrow ctermbg=NONE guibg=NONE
        highlight BufferTabpages ctermbg=NONE guibg=NONE

        highlight TelescopeBorder guifg=#5eacd3 guibg=NONE
        highlight Comment guifg=#A3A3B5 guibg=NONE gui=italic
        highlight CopilotSuggestion guifg=#AFB5A6 guibg=NONE
        highlight PmenuSel guifg=#cdd6f4 guibg=#45475a
        highlight Pmenu guibg=#2b2b3c
    ]])
end

vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("DotfilesThemeHighlights", { clear = true }),
    callback = apply_highlights,
})
vim.cmd.colorscheme(colorscheme)
