-- Currently this is a opt in. Watch for later
-- when this is default and can be removed
vim.loader.enable()

require("config.options")
require("config.plugin-bootstrap")
require("config.keymaps")
require("config.autocommands")
require("config.diagnostics")

vim.lsp.enable({
    "bashls",
    "cssls",
    "eslint",
    "docker_compose_language_service",
    "dockerls",
    "gopls",
    "html",
    "jdtls",
    "jqls",
    "jsonls",
    "lua_ls",
    "ocamllsp",
    "omnisharp",
    "postgres_lsp",
    "pyright",
    "rust_analyzer",
    "terraformls",
    "ts_ls",
    "yamlls",
    "zls",
})
