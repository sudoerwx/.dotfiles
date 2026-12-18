return {
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim", "bit", "it", "describe", "before_each", "after_each" } },
        },
    },
}
