-- One explicit command installs the editor tools relevant to the selected
-- modules. It never upgrades installed packages or changes machine profiles.
local M = {}
function M.setup()
    vim.api.nvim_create_user_command("DotfilesTools", function()
        local profile = require("core.profile")
        local packages = { "stylua" }
        if profile.has("web") then vim.list_extend(packages, { "prettierd", "eslint_d", "shellcheck", "shfmt" }) end
        if profile.has("embedded") then vim.list_extend(packages, { "clang-format", "clang-tidy", "codelldb" }) end
        if profile.has("python") then vim.list_extend(packages, { "ruff", "debugpy" }) end
        if profile.has("go") then table.insert(packages, "delve") end
        if profile.has("rust") then table.insert(packages, "codelldb") end
        if profile.has("web") then table.insert(packages, "js-debug-adapter") end
        if profile.ai == "codex" then table.insert(packages, "codex-acp") end
        local registry = require("mason-registry")
        registry.refresh(function()
            vim.schedule(function()
                for _, name in ipairs(packages) do
                    if registry.has_package(name) then
                        local package = registry.get_package(name)
                        if not package:is_installed() and not package:is_installing() then
                            package:install()
                        end
                    else vim.notify("Mason package unavailable: " .. name, vim.log.levels.WARN) end
                end
                vim.cmd.Mason()
            end)
        end)
    end, { desc = "Install selected formatters, debug adapters and ACP bridge" })
end
return M
