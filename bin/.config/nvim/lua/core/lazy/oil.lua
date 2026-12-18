-- Oil remains the editable filesystem view. Telescope searches the currently
-- selected directory; Neo-tree remains the separate project tree.
return {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons", "benomahony/oil-git.nvim", "JezerM/oil-lsp-diagnostics.nvim" },
    lazy = false,
    config = function()
        local oil = require("oil")
        local detail = false
        local function current_directory()
            local cwd = oil.get_current_dir()
            if not cwd then return end
            local entry = oil.get_cursor_entry()
            if entry and entry.type == "directory" then return vim.fs.joinpath(cwd, entry.name) end
            return cwd
        end
        oil.setup({
            delete_to_trash = true,
            keymaps = {
                ["gd"] = {
                    desc = "Toggle file details",
                    callback = function()
                        detail = not detail
                        oil.set_columns(detail and { "icon", "permissions", "size", "mtime" } or { "icon" })
                    end,
                },
                ["<leader>ff"] = {
                    desc = "Find files in directory",
                    callback = function()
                        local dir = current_directory()
                        if dir then require("telescope.builtin").find_files({ cwd = dir }) end
                    end,
                },
                ["<leader>fg"] = {
                    desc = "Grep directory",
                    callback = function()
                        local dir = current_directory()
                        if dir then require("telescope.builtin").live_grep({ cwd = dir }) end
                    end,
                },
            },
        })
        vim.keymap.set("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory" })
    end,
}
