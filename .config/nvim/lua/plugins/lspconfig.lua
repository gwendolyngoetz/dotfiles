return {
    {
        -- Server configs only (lsp/*.lua on the runtimepath); enabled in init.lua.
        -- Local overrides live in after/lsp/ so they win over the plugin's.
        "neovim/nvim-lspconfig",
        lazy = false,
    },
}
