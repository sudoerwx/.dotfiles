local profile = require("core.profile")
local web_filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }

local function setup_js(dap)
    local host = "127.0.0.1"
    local adapter = {
        type = "server", host = host, port = "${port}",
        executable = { command = "js-debug-adapter", args = { "${port}", host } },
    }
    for _, name in ipairs({ "pwa-node", "pwa-chrome", "node", "chrome" }) do dap.adapters[name] = adapter end
    for _, ft in ipairs(web_filetypes) do
        dap.configurations[ft] = {
            { type = "pwa-node", request = "attach", name = "Node: attach", processId = require("dap.utils").pick_process, cwd = "${workspaceFolder}", sourceMaps = true },
            { type = "pwa-node", request = "attach", name = "Node/Next.js: attach to port 9229", port = 9229, cwd = "${workspaceFolder}", sourceMaps = true },
            { type = "pwa-chrome", request = "attach", name = "Browser: attach to port 9222", port = 9222, webRoot = "${workspaceFolder}", sourceMaps = true },
        }
    end
    table.insert(dap.configurations.javascript, 1, {
        type = "pwa-node", request = "launch", name = "Node: current file", program = "${file}", cwd = "${workspaceFolder}", sourceMaps = true,
    })
    -- nvim-dap automatically reads .vscode/launch.json when continuing.
    local vscode = require("dap.ext.vscode")
    for _, name in ipairs({ "pwa-node", "pwa-chrome", "node", "chrome" }) do
        vscode.type_to_filetypes[name] = web_filetypes
    end
end

return {
    {
        "mfussenegger/nvim-dap",
        keys = {
            { "<F8>", desc = "Debug: continue/start" },
            { "<F10>", desc = "Debug: step over" },
            { "<F11>", desc = "Debug: step into" },
            { "<F12>", desc = "Debug: step out" },
            { "<leader>b", desc = "Debug: breakpoint" },
            { "<leader>B", desc = "Debug: conditional breakpoint" },
            { "<leader>vt", desc = "Debug: terminate" },
            { "<leader>vr", desc = "Debug: REPL" },
        },
        cmd = {
            "DapSetLogLevel", "DapShowLog", "DapContinue", "DapToggleBreakpoint",
            "DapClearBreakpoints", "DapToggleRepl", "DapStepOver", "DapStepInto",
            "DapStepOut", "DapPause", "DapTerminate", "DapDisconnect", "DapRestartFrame", "DapNew", "DapEval",
        },
        event = {
            { event = "BufNewFile", pattern = "*/.vscode/launch.json" },
            { event = "BufReadCmd", pattern = { "dap-eval://*", "dap-src://*" } },
        },
        config = function()
            -- Set up installed adapters and UI listeners before the first session.
            if package.loaded["lazy"] then
                require("lazy").load({ plugins = { "mason-nvim-dap.nvim", "nvim-dap-ui" } })
            end
            local dap = require("dap")
            local function map(key, fn, desc) vim.keymap.set("n", key, fn, { desc = "Debug: " .. desc }) end
            map("<F8>", dap.continue, "continue/start")
            map("<F10>", dap.step_over, "step over")
            map("<F11>", dap.step_into, "step into")
            map("<F12>", dap.step_out, "step out")
            map("<leader>b", dap.toggle_breakpoint, "breakpoint")
            map("<leader>B", function() dap.set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, "conditional breakpoint")
            map("<leader>vt", dap.terminate, "terminate")
            map("<leader>vr", dap.repl.toggle, "REPL")
        end,
    },
    {
        "rcarriga/nvim-dap-ui",
        keys = {
            { "<leader>vu", desc = "Debug: toggle UI" },
            { "<leader>ve", mode = { "n", "x" }, desc = "Debug: evaluate" },
        },
        dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
        config = function()
            local dap, ui = require("dap"), require("dapui")
            ui.setup()
            dap.listeners.after.event_initialized.dotfiles = function() ui.open() end
            dap.listeners.before.event_terminated.dotfiles = function() ui.close() end
            dap.listeners.before.event_exited.dotfiles = function() ui.close() end
            vim.keymap.set("n", "<leader>vu", ui.toggle, { desc = "Debug: toggle UI" })
            vim.keymap.set({ "n", "x" }, "<leader>ve", ui.eval, { desc = "Debug: evaluate" })
        end,
    },
    {
        "jay-babu/mason-nvim-dap.nvim",
        cmd = { "DapInstall", "DapUninstall" },
        dependencies = { "mason-org/mason.nvim", "mfussenegger/nvim-dap" },
        config = function()
            local dap = require("dap")
            local adapters = {}
            if profile.has("web") then table.insert(adapters, "js") end
            if profile.has("python") then table.insert(adapters, "python") end
            if profile.has("go") then table.insert(adapters, "delve") end
            if profile.has("embedded") or profile.has("rust") then table.insert(adapters, "codelldb") end
            require("mason-nvim-dap").setup({
                ensure_installed = adapters,
                automatic_installation = false,
                handlers = {
                    function(config)
                        if config.adapters and config.filetypes then require("mason-nvim-dap").default_setup(config) end
                    end,
                    js = function() setup_js(dap) end,
                },
            })
            if profile.has("web") then setup_js(dap) end
        end,
    },
}
