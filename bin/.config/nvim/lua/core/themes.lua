-- Choose catppuccin, kanagawa, nord, gruvbox-material, nordic, or tokyonight.
local colorscheme = "gruvbox-material"

-- Clear panel backgrounds while retaining the theme's text and focus colors.
local transparent_groups = {
    "Normal", "NormalNC", "NormalFloat", "FloatBorder", "FloatTitle", "EndOfBuffer",
    "StatusLine", "StatusLineNC", "WinBar", "WinBarNC", "WinSeparator",
    "TelescopeNormal", "TelescopePromptNormal", "TelescopeResultsNormal", "TelescopePreviewNormal",
    "TelescopeBorder", "TelescopePromptBorder", "TelescopeResultsBorder", "TelescopePreviewBorder",
    "NeoTreeNormal", "NeoTreeNormalNC", "NeoTreeFloatNormal", "NeoTreeFloatBorder", "NeoTreeEndOfBuffer",
    "WhichKeyNormal", "WhichKeyBorder",
}

local function clear_panel_backgrounds()
    for _, group in ipairs(transparent_groups) do
        local highlight = vim.api.nvim_get_hl(0, { name = group, link = false, create = false })
        if highlight.bg or highlight.ctermbg or highlight.reverse then
            highlight.bg, highlight.ctermbg, highlight.reverse = nil, nil, nil
            vim.api.nvim_set_hl(0, group, highlight)
        end
    end
end

local function apply_highlights()
    vim.cmd([[
        highlight CursorLineNr guifg=#5eacd3 guibg=NONE ctermbg=NONE gui=bold
        highlight HighlightedyankRegion term=bold ctermbg=0 guibg=#EEE8A9
        highlight LineNr guifg=#5eacd3 guibg=NONE ctermbg=NONE
        highlight LineNrAbove guifg=#5eacd3 guibg=NONE ctermbg=NONE
        highlight LineNrBelow guifg=#5eacd3 guibg=NONE ctermbg=NONE
        highlight SignColumn guibg=NONE

        highlight DiagnosticSignError guibg=NONE
        highlight DiagnosticSignHint guibg=NONE
        highlight DiagnosticSignInfo guibg=NONE
        highlight DiagnosticSignWarn guibg=NONE

        highlight GitSignsAdd guifg=#00b894 ctermfg=2 guibg=NONE ctermbg=NONE
        highlight GitSignsChange guifg=#fdcb6e ctermfg=3 guibg=NONE ctermbg=NONE
        highlight GitSignsChangeDelete guifg=#ff7675 ctermfg=1 guibg=NONE ctermbg=NONE
        highlight GitSignsDelete guifg=#ff7675 ctermfg=1 guibg=NONE ctermbg=NONE

        highlight QuickScopePrimary guibg=#434C5E gui=underline cterm=underline
        highlight QuickScopeSecondary gui=underline cterm=underline
        highlight TelescopeBorder guifg=#5eacd3 guibg=NONE
        " Alternative comment colors were #8e95a0 and #8e9ea0.
        highlight Comment guifg=#A3A3B5 guibg=NONE gui=italic
        highlight CopilotSuggestion guifg=#AFB5A6 guibg=NONE
        highlight Pmenu guibg=#2b2b3c
        highlight PmenuSel guifg=#cdd6f4 guibg=#45475a
    ]])
    local diff_highlights = {
        DiffAdd = { bg = "#24382b" },
        DiffDelete = { bg = "#422a30" },
        DiffChange = { bg = "#393124" },
        DiffText = { bg = "#624a2b", bold = true },
        DiffviewRemovedText = { bg = "#703a43", bold = true },
        DiffviewAddedText = { bg = "#365e42", bold = true },
    }
    for group, highlight in pairs(diff_highlights) do
        vim.api.nvim_set_hl(0, group, highlight)
    end
    clear_panel_backgrounds()
end

vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("DotfilesThemeHighlights", { clear = true }),
    callback = apply_highlights,
})
vim.cmd.colorscheme(colorscheme)
