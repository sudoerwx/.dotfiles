-- Tree view complements Oil's editable directory buffer. Native Nvim 0.13
-- dir.lua can be tried independently with :edit directory/ when applicable.
return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim", "nvim-tree/nvim-web-devicons" },
    keys = { { "<C-n>", "<cmd>Neotree toggle reveal<cr>", desc = "Toggle project tree" } },
    opts = function()
        local file_renderer = vim.deepcopy(require("neo-tree.defaults").renderers.file)
        for _, item in ipairs(file_renderer) do
            for _, component in ipairs(item.content or {}) do
                if component[1] == "git_status" then component.highlight = "NeoTreeDimText" end
            end
        end
        return {
            filesystem = {
                renderers = { file = file_renderer },
                filtered_items = { hide_gitignored = true, hide_dotfiles = false },
                window = { mappings = { ["l"] = "open", ["h"] = "close_node", ["o"] = "system_open",
                    ["<leader>ff"] = "find_here", ["<leader>fg"] = "grep_here" } },
                commands = {
                    system_open = function(state) vim.ui.open(state.tree:get_node():get_id()) end,
                    find_here = function(state)
                        local dir = state.tree:get_node():get_id()
                        if vim.fn.isdirectory(dir) == 0 then dir = vim.fs.dirname(dir) end
                        require("telescope.builtin").find_files({ cwd = dir })
                    end,
                    grep_here = function(state)
                        local dir = state.tree:get_node():get_id()
                        if vim.fn.isdirectory(dir) == 0 then dir = vim.fs.dirname(dir) end
                        require("telescope.builtin").live_grep({ cwd = dir })
                    end,
                },
            },
        }
    end,
}
