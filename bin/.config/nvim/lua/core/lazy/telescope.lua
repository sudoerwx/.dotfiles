local mappings = {
    ff = { "find_files", "Find files" },
    fg = { "live_grep", "Grep project" },
    fw = { "grep_string", "Grep word/selection" },
    fb = { "current_buffer_fuzzy_find", "Search buffer" },
    fo = { "buffers", "Open buffers" },
    fh = { "help_tags", "Help tags" },
    fr = { "resume", "Resume picker" },
    fd = { "diagnostics", "Workspace diagnostics" },
    fk = { "keymaps", "Keymaps" },
    fc = { "commands", "Commands" },
    fp = { "pickers", "Previous pickers" },
    fs = { "lsp_document_symbols", "Document symbols" },
    fS = { "lsp_dynamic_workspace_symbols", "Workspace symbols" },
    ["f<leader>"] = { "builtin", "All pickers" },
}
local keys = {
    { "<C-p>", function() require("telescope.builtin").oldfiles() end, desc = "Recent files" },
}
for key, item in pairs(mappings) do
    keys[#keys + 1] = { "<leader>" .. key, function() require("telescope.builtin")[item[1]]() end, desc = item[2] }
end

return {
    "nvim-telescope/telescope.nvim",
    version = "^0.2.2",
    cmd = "Telescope", keys = keys,
    dependencies = {
        "nvim-lua/plenary.nvim",
        { "nvim-telescope/telescope-fzf-native.nvim", build = "make", cond = function() return vim.fn.executable("make") == 1 end },
    },
    config = function()
        local telescope = require("telescope")
        telescope.setup({
            defaults = {
                layout_strategy = "vertical",
                preview = { treesitter = false },
                file_ignore_patterns = { "^%.git/", "/%.git/", "node_modules/", "%.next/", "dist/", "target/" },
            },
            pickers = { find_files = { hidden = true }, live_grep = { additional_args = { "--hidden", "--glob", "!.git/**" } } },
        })
        -- Native sorter is an acceleration only, not a startup requirement.
        pcall(telescope.load_extension, "fzf")
    end,
}
