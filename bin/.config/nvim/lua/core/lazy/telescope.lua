return {
    "nvim-telescope/telescope.nvim",
    version = "v0.2.2",
    dependencies = {
        "nvim-lua/plenary.nvim",
        { "nvim-telescope/telescope-fzf-native.nvim", build = "make", cond = function() return vim.fn.executable("make") == 1 end },
    },
    config = function()
        local telescope = require("telescope")
        local builtin = require("telescope.builtin")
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
        local mappings = {
            ff = { builtin.find_files, "Find files" },
            fg = { builtin.live_grep, "Grep project" },
            fw = { builtin.grep_string, "Grep word/selection" },
            fb = { builtin.current_buffer_fuzzy_find, "Search buffer" },
            fo = { builtin.buffers, "Open buffers" },
            fh = { builtin.help_tags, "Help tags" },
            fr = { builtin.resume, "Resume picker" },
            fd = { builtin.diagnostics, "Workspace diagnostics" },
            fk = { builtin.keymaps, "Keymaps" },
            fc = { builtin.commands, "Commands" },
            fp = { builtin.pickers, "Previous pickers" },
            fs = { builtin.lsp_document_symbols, "Document symbols" },
            fS = { builtin.lsp_dynamic_workspace_symbols, "Workspace symbols" },
            ["f<leader>"] = { builtin.builtin, "All pickers" },
        }
        for key, item in pairs(mappings) do vim.keymap.set("n", "<leader>" .. key, item[1], { desc = item[2] }) end
        vim.keymap.set("n", "<C-p>", builtin.oldfiles, { desc = "Recent files" })
    end,
}
