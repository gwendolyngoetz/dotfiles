---@type vim.lsp.Config
return {
    -- postgrestools.jsonc is the config name from before the rename
    root_markers = { { "postgres-language-server.jsonc", "postgrestools.jsonc" } },
    workspace_required = false,
}
