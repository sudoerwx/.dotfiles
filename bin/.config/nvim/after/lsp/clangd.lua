-- Keep PlatformIO's compiler discovery and normal PATH resolution.
local home = vim.env.HOME
return {
    cmd = {
        "clangd", "--background-index",
        "--query-driver=" .. home .. "/.platformio/packages/toolchain-*/bin/*," ..
            home .. "/**/.pio-core/packages/toolchain-*/bin/*",
    },
}
