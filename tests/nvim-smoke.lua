local root = vim.fn.getcwd() .. "/bin/.config/nvim"
vim.opt.rtp:prepend(root)
local files = vim.fn.glob(root .. "/**/*.lua", false, true)
for _, file in ipairs(files) do assert(loadfile(file)) end
local profile = require("core.profile")
assert(profile.name == vim.env.DOTFILES_PROFILE)
assert(profile.ai == ({ personal = "codex", work = "copilot" })[profile.name])
require("core.options")
require("core.keymaps")
require("core.autocommands")
require("core.review").setup()
assert(vim.o.undofile and vim.o.swapfile and vim.o.updatetime == 250)
assert(vim.fn.exists(":PRDiff") == 2)
for _, filename in ipairs(vim.fn.glob(root .. "/lua/core/lazy/*.lua", false, true)) do
    local spec = assert(loadfile(filename))()
    assert(type(spec) == "table", filename)
end
local blink = require("core.lazy.blink").opts()
local copilot = vim.tbl_contains(blink.sources.default, "copilot")
assert(copilot == (profile.name == "work"))
if copilot then assert(blink.sources.providers.copilot.score_offset < 0) end
local ai = require("core.lazy.ai")
assert(ai[1].enabled == (profile.name == "work"))
assert(ai[2].enabled == (profile.name ~= "minimal"))
assert(ai[4].enabled == (profile.name == "personal"))
if ai[2].enabled then
    local opts = ai[2].opts()
    assert(opts.interactions.chat.adapter == profile.ai)
    assert(opts.interactions.inline.adapter == profile.ai)
end
print(profile.name .. ": parsed " .. #files .. " Lua files; native settings and plugin specs PASS")
