local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
        formatters = {
            isort = {
                prepend_args = { "--profile", "black" },
            },
            stylua = {
                prepend_args = { "--indent-type", "Spaces" },
            },
        },
        -- https://github.com/stevearc/conform.nvim?tab=readme-ov-file#formatters
        formatters_by_ft = {
            cs = { "csharpier" },
            css = prettier,
            go = { "goimports", "gofumpt" },
            html = prettier,
            java = { "google-java-format" },
            javascript = prettier,
            javascriptreact = prettier,
            json = prettier,
            lua = { "stylua" },
            markdown = prettier,
            python = { "isort", "black" },
            sass = prettier,
            scala = { "scalafmt" },
            scss = prettier,
            sh = { "shfmt", "shellcheck" },
            sql = { "sql_formatter" },
            terraform = { "terraform_fmt" },
            typescript = prettier,
            typescriptreact = prettier,
            xml = { "xmlformatter" },
            yaml = prettier,
        },
        format_on_save = {
            timeout_ms = 2000,
            lsp_format = "fallback",
        },
    },
}
