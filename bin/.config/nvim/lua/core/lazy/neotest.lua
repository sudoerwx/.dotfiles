local profile = require("core.profile")
local enabled = profile.has("go") or profile.has("python") or profile.has("web")
local deps = { "nvim-neotest/nvim-nio", "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" }
if profile.has("go") then table.insert(deps, "fredrikaverpil/neotest-golang") end
if profile.has("python") then table.insert(deps, "nvim-neotest/neotest-python") end
if profile.has("web") then table.insert(deps, "nvim-neotest/neotest-jest") end
return {
    "nvim-neotest/neotest", enabled = enabled, dependencies = deps,
    config = function()
        local test = require("neotest")
        local adapters = {}
        if profile.has("go") then table.insert(adapters, require("neotest-golang")({ dap = { justMyCode = false } })) end
        if profile.has("python") then table.insert(adapters, require("neotest-python")({})) end
        if profile.has("web") then table.insert(adapters, require("neotest-jest")({})) end
        test.setup({ adapters = adapters })
        local keys = {
            tr = { function() test.run.run() end, "Run nearest test" },
            ts = { function() test.run.run(vim.fn.expand("%")) end, "Run file tests" },
            td = { function() test.run.run({ strategy = "dap" }) end, "Debug nearest test" },
            ta = { function() test.run.run(vim.fn.getcwd()) end, "Run project tests" },
            tv = { test.summary.toggle, "Test summary" },
            to = { test.output.open, "Test output" },
        }
        for key, item in pairs(keys) do vim.keymap.set("n", "<leader>" .. key, item[1], { desc = item[2] }) end
    end,
}
