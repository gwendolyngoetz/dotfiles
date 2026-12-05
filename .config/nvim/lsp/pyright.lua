local function get_clients(bufnr)
    return vim.lsp.get_clients({ bufnr = bufnr, name = "pyright" })
end

local function organize_imports()
    local bufnr = vim.api.nvim_get_current_buf()
    for _, client in ipairs(get_clients(bufnr)) do
        client:exec_cmd({
            title = "Organize Imports",
            command = "pyright.organizeimports",
            arguments = { vim.uri_from_bufnr(bufnr) },
        }, { bufnr = bufnr })
    end
end

local function set_python_path(opts)
    local path = vim.fn.expand(opts.args)
    for _, client in ipairs(get_clients(vim.api.nvim_get_current_buf())) do
        client.settings = vim.tbl_deep_extend("force", client.settings or {}, {
            python = { pythonPath = path },
        })
        -- pyright re-pulls config via workspace/configuration, which reads client.settings
        client:notify("workspace/didChangeConfiguration", { settings = nil })
    end
end

---@type vim.lsp.Config
return {
    cmd = { "pyright-langserver", "--stdio" },
    filetypes = { "python" },
    root_markers = {
        "pyproject.toml",
        "setup.py",
        "setup.cfg",
        "requirements.txt",
        "Pipfile",
        "pyrightconfig.json",
        ".git",
    },
    settings = {
        python = {
            analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly",
            },
        },
    },
    on_attach = function(_, bufnr)
        vim.api.nvim_buf_create_user_command(bufnr, "PyrightOrganizeImports", organize_imports, {
            desc = "Organize Imports",
        })
        vim.api.nvim_buf_create_user_command(bufnr, "PyrightSetPythonPath", set_python_path, {
            desc = "Reconfigure pyright with the provided python path",
            nargs = 1,
            complete = "file",
        })
    end,
}
