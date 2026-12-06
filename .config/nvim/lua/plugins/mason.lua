return {
    {
        "mason-org/mason.nvim",
        dependencies = {
            {
                "WhoIsSethDaniel/mason-tool-installer.nvim",
                opts = {
                    ensure_installed = {
                        -- LSP -------------------
                        "bash-language-server",
                        "css-lsp",
                        "docker-compose-language-service",
                        "dockerfile-language-server",
                        "eslint-lsp",
                        "gopls",
                        "html-lsp",
                        "jdtls",
                        "jq-lsp",
                        "json-lsp",
                        "lua-language-server",
                        "ocaml-lsp",
                        "omnisharp",
                        "postgres-language-server",
                        "pyright",
                        "rust-analyzer",
                        "terraform-ls",
                        "typescript-language-server",
                        "yaml-language-server",
                        "zls",

                        -- Linter ----------------
                        "shellcheck",

                        -- Formatter -------------
                        "black",
                        "csharpier",
                        "gofumpt",
                        "goimports",
                        "google-java-format",
                        "isort",
                        "prettier",
                        "prettierd",
                        "shfmt",
                        "sql-formatter",
                        "stylua",
                        "xmlformatter",
                    },
                },
            },
        },
        opts = {
            -- lua/registry holds local package fixes and wins over the official registry.
            registries = {
                "lua:registry.index",
                "github:mason-org/mason-registry",
            },
            ui = {
                border = require("config.settings").ui.border,
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗",
                },
            },
        },
    },
}
