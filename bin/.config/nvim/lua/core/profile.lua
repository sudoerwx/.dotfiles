-- Machine-local selections are non-secret. Private Lua is never deployed.
local M = {}
local base = (vim.env.XDG_CONFIG_HOME or vim.fn.expand("~/.config")) .. "/dotfiles"
local function read(name)
    local file = io.open(base .. "/" .. name, "r")
    if not file then return "" end
    local value = file:read("*a")
    file:close()
    return vim.trim(value)
end

M.name = vim.env.DOTFILES_PROFILE or read("profile")
if not vim.tbl_contains({ "personal", "work", "minimal" }, M.name) then M.name = "minimal" end
local modules = vim.env.DOTFILES_MODULES or read("modules")
M.modules = {}
for module in modules:gmatch("%S+") do M.modules[module] = true end
function M.has(module) return M.modules[module] == true end

-- Existing home override is supported during migration. Do not print contents.
for _, file in ipairs({ base .. "/secrets.lua", vim.fn.expand("~/localnvimvariables.lua") }) do
    if vim.uv.fs_stat(file) then
        local ok = pcall(dofile, file)
        if not ok then vim.notify("Private override failed; inspect it locally.", vim.log.levels.ERROR) end
        break
    end
end
-- The terminal shortcut can select OpenCode independently of the editor adapter.
local preferred = M.name == "work" and { "copilot", "codex" } or { "codex", "copilot" }
for _, adapter in ipairs(preferred) do
    if M.has(adapter) then M.ai = adapter; break end
end
return M
