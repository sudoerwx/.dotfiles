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
-- Harpoon loads after core.keymaps: ensure plugin setup cannot steal split navigation.
do
    local selected, replaced
    local list = {
        select = function(_, slot) selected = slot end,
        replace_at = function(_, slot) replaced = slot end,
    }
    package.loaded.harpoon = {
        setup = function() end,
        list = function() return list end,
    }
    require("core.lazy.harpoon")[1].config()
    for _, direction in ipairs({ "h", "j", "k", "l" }) do
        assert(vim.fn.maparg("<leader>" .. direction, "n"):lower() == "<cmd>wincmd " .. direction .. "<cr>",
            "Harpoon must preserve split navigation: " .. direction)
    end
    local left = vim.api.nvim_get_current_win()
    vim.cmd("rightbelow vsplit")
    assert(vim.api.nvim_get_current_win() ~= left)
    vim.api.nvim_feedkeys(vim.g.mapleader .. "h", "mx", false)
    assert(vim.api.nvim_get_current_win() == left, "Space+h must focus the left split")
    vim.cmd("only")
    for slot, key in ipairs({ "h", "t", "n", "s" }) do
        vim.fn.maparg("<M-" .. key .. ">", "n", false, true).callback()
        assert(selected == slot)
        vim.fn.maparg("<leader><M-" .. key .. ">", "n", false, true).callback()
        assert(replaced == slot)
    end
    assert(vim.fn.maparg("<leader>m", "n") == "" and vim.fn.maparg("<leader>M", "n") == "")
    package.loaded.harpoon = nil
end
local blink = require("core.lazy.blink").opts()
local copilot = vim.tbl_contains(blink.sources.default, "copilot")
assert(copilot == (profile.name == "work"))
if copilot then assert(blink.sources.providers.copilot.score_offset < 0) end
local ai = require("core.lazy.ai")
assert(ai[1].enabled == (profile.name == "work"))
assert(ai[2].enabled == (profile.name ~= "minimal"))
assert(ai[4].enabled == (profile.name == "personal"))
if ai[4].enabled then
    -- Exercise the public 99 API without loading plugins or sending prompts.
    local opts
    local plugin = {
        Providers = { OpenCodeProvider = {} },
        setup = function(value) opts = value end,
        visual = function() end, search = function() end, stop_all_requests = function() end,
        info = function() end, view_logs = function() end,
    }
    package.loaded["99"] = plugin
    ai[4].config()
    assert(opts.provider == plugin.Providers.OpenCodeProvider and opts.in_flight_options.enable)
    assert(opts.completion.source == "native" and opts.md_files[1] == "AGENTS.md")
    assert(opts.completion.custom_rules[1] == vim.env.XDG_CONFIG_HOME .. "/opencode/skills")
    local function action(mode, key)
        return assert(vim.fn.maparg("<leader>9" .. key, mode, false, true).callback, key)
    end
    for _, key in ipairs({ "v", "vv", "vp" }) do assert(action("x", key) == plugin.visual) end
    assert(action("n", "i") == plugin.info and action("n", "l") == plugin.view_logs)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_call(buf, function()
        vim.bo.filetype = "99prompt"
        assert(vim.b.completion == false)
        package.loaded["99.logger.logger"] = { logs = function() return { { "new" }, { "old" } } end }
        package.loaded["99.window"] = { display_full_screen_message = function(lines)
            vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
        end }
        vim.api.nvim_set_current_line("new")
        action("n", "p")()
        assert(vim.api.nvim_get_current_line() == "old")
        action("n", "n")()
        assert(vim.api.nvim_get_current_line() == "new")
    end)
    assert(vim.b.completion ~= false)
end
if ai[2].enabled then
    local opts = ai[2].opts()
    assert(opts.interactions.chat.adapter == profile.ai)
    assert(opts.interactions.inline.adapter == profile.ai)
end
print(profile.name .. ": parsed " .. #files .. " Lua files; native settings and plugin specs PASS")
