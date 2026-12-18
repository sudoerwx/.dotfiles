return {
    "toppair/peek.nvim",
    enabled = require("core.profile").has("deno") and vim.fn.executable("deno") == 1,
    build = "deno task --quiet build:fast",
    cmd = { "PeekOpen", "PeekClose" },
    config = function()
        local peek = require("peek")
        peek.setup({ filetype = { "markdown", "conf" } })
        vim.api.nvim_create_user_command("PeekOpen", peek.open, {})
        vim.api.nvim_create_user_command("PeekClose", peek.close, {})
    end,
}
