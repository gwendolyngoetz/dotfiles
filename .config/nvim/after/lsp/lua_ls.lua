---@type vim.lsp.Config
return {
    settings = {
        Lua = {
            completion = {
                callSnippet = "Replace",
            },
            diagnostics = {
                disable = {
                    "missing-fields",
                },
            },
            runtime = {
                version = "LuaJIT",
                -- Resolve modules the way Neovim does (:h lua-module-load)
                path = {
                    "lua/?.lua",
                    "lua/?/init.lua",
                },
            },
            workspace = {
                checkThirdParty = false,
                -- The vim.* type annotations live in Neovim's runtime files
                library = {
                    vim.env.VIMRUNTIME,
                    "${3rd}/luv/library",
                },
            },
            telemetry = {
                enable = false,
            },
        },
    },
}
