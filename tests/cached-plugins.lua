-- Optional: PLUGIN_CACHE=/path/to/cached/lazy nvim -u NONE --headless -l thisfile
-- Run with a temporary HOME and XDG paths. This checks the versions actually
-- present on disk, not remote revisions that have not yet been downloaded.
local root = vim.fn.getcwd() .. "/bin/.config/nvim"
vim.opt.rtp:prepend(root)
assert(vim.env.PLUGIN_CACHE, "Set PLUGIN_CACHE to an existing plugin cache")
for _, path in ipairs(vim.fn.glob(vim.env.PLUGIN_CACHE .. "/*", false, true)) do
    if vim.fn.isdirectory(path .. "/lua") == 1 then vim.opt.rtp:append(path) end
end
require("core.profile")
require("core.options")
require("core.keymaps")
require("core.autocommands")
local function check(name, run)
    local ok, err = pcall(run)
    if ok then print(name .. ": PASS")
    else print(name .. ": FAIL: " .. tostring(err)); vim.g.check_failed = true end
end
check("Oil", function() require("core.lazy.oil").config() end)
check("Telescope cached", function() require("core.lazy.telescope").config() end)
check("Conform", function() require("conform").setup(require("core.lazy.conform").opts) end)
check("DAP and DAP UI", function()
    local spec = require("core.lazy.dap")
    spec[1].config(); spec[2].config()
    assert(vim.fn.maparg("<F8>", "n") ~= "")
end)
check("Kanagawa", function()
    local spec = require("core.lazy.theme_and_styles")[1]
    spec.config(nil, spec.opts)
end)
if vim.g.check_failed then vim.cmd.cquit() end
