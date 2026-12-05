local settings = {
    FormattingOptions = {
        -- Enables support for reading code style, naming convention and analyzer
        -- settings from .editorconfig.
        EnableEditorConfigSupport = true,
    },
    Sdk = {
        -- Specifies whether to include preview versions of the .NET SDK when
        -- determining which version to use for project loading.
        IncludePrereleases = true,
    },
}

-- OmniSharp reads options as CLI args: Section:Key=value
local function flatten(tbl, prefix, out)
    out = out or {}
    for k, v in pairs(tbl) do
        local key = prefix and (prefix .. ":" .. k) or k
        if type(v) == "table" then
            flatten(v, key, out)
        else
            table.insert(out, key .. "=" .. tostring(v))
        end
    end
    return out
end

-- cmd lists replace rather than merge, so this repeats nvim-lspconfig's cmd
-- with the settings appended.
---@type vim.lsp.Config
return {
    cmd = vim.list_extend({
        vim.fn.executable("OmniSharp") == 1 and "OmniSharp" or "omnisharp",
        "-z", -- https://github.com/OmniSharp/omnisharp-vscode/pull/4300
        "--hostPID",
        tostring(vim.fn.getpid()),
        "DotNet:enablePackageRestore=false",
        "--encoding",
        "utf-8",
        "--languageserver",
    }, flatten(settings)),
}
