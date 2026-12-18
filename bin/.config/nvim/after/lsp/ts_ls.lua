local hints = {
    includeInlayParameterNameHints = "all",
    includeInlayFunctionParameterTypeHints = true,
    includeInlayVariableTypeHints = true,
    includeInlayFunctionLikeReturnTypeHints = true,
}
return { settings = { typescript = { inlayHints = hints }, javascript = { inlayHints = hints } } }
