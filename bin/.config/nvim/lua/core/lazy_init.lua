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
    -- Lock the bootstrap manager before loading plugin code.
    local revision = "306a05526ada86a7b30af95c5cc81ffba93fef97"
    vim.fn.system({ "git", "-C", path, "checkout", "--detach", revision })
    if vim.v.shell_error ~= 0 then
        vim.notify("Could not check out the pinned Lazy version.", vim.log.levels.ERROR)
        return
    end
end
vim.opt.rtp:prepend(path)
require("lazy").setup({
    spec = { { import = "core.lazy" } },
    lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json",
    change_detection = { notify = false },
    checker = { enabled = false },
})
