return {
    {
        'ThePrimeagen/harpoon',
        branch = 'harpoon2',
        dependencies = {
            'nvim-lua/plenary.nvim'
        },
        config = function()
            local harpoon = require("harpoon")

            harpoon:setup()

            -- Dvorak: H T N S are the four home-row slots.
            vim.keymap.set("n", "<M-A>", function() harpoon:list():prepend() end, { desc = "Harpoon: prepend file" })
            vim.keymap.set("n", "<M-a>", function() harpoon:list():add() end, { desc = "Harpoon: add file" })
            vim.keymap.set("n", "<M-c>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon: menu" })

            -- Alt+h is intercepted by tmux; keep Space+h for split navigation.
            vim.keymap.set("n", "<leader>m", function() harpoon:list():select(1) end, { desc = "Harpoon: select first slot" })
            vim.keymap.set("n", "<leader>M", function() harpoon:list():replace_at(1) end, { desc = "Harpoon: replace first slot" })
            vim.keymap.set("n", "<M-h>", function() harpoon:list():select(1) end, { desc = "Harpoon: select slot" })
            vim.keymap.set("n", "<M-t>", function() harpoon:list():select(2) end, { desc = "Harpoon: select slot" })
            vim.keymap.set("n", "<M-n>", function() harpoon:list():select(3) end, { desc = "Harpoon: select slot" })
            vim.keymap.set("n", "<M-s>", function() harpoon:list():select(4) end, { desc = "Harpoon: select slot" })
            vim.keymap.set("n", "<leader><M-h>", function() harpoon:list():replace_at(1) end, { desc = "Harpoon: replace slot" })
            vim.keymap.set("n", "<leader><M-t>", function() harpoon:list():replace_at(2) end, { desc = "Harpoon: replace slot" })
            vim.keymap.set("n", "<leader><M-n>", function() harpoon:list():replace_at(3) end, { desc = "Harpoon: replace slot" })
            vim.keymap.set("n", "<leader><M-s>", function() harpoon:list():replace_at(4) end, { desc = "Harpoon: replace slot" })
        end
    },
}
