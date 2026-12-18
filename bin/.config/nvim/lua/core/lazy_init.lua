local path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(path) then
    local output = vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", path,
    })
    if vim.v.shell_error ~= 0 then
        vim.notify("Lazy bootstrap failed: " .. output, vim.log.levels.ERROR)
        return
    end
end
vim.opt.rtp:prepend(path)
-- Seed once. Lazy updates are machine-local and survive configuration deploys.
local state = vim.fn.stdpath("state")
local lockfile = state .. "/dotfiles-lazy-lock.json"
if not vim.uv.fs_stat(lockfile) then
    vim.fn.mkdir(state, "p")
    local copied, err = vim.uv.fs_copyfile(vim.fn.stdpath("config") .. "/lazy-lock.json", lockfile)
    if not copied then vim.notify("Could not seed the Lazy lockfile: " .. tostring(err), vim.log.levels.WARN) end
end
require("lazy").setup({
    spec = { { import = "core.lazy" } },
    lockfile = lockfile,
    change_detection = { notify = false },
    checker = { enabled = false },
})
