local flat_config_files = {
    "eslint.config.js",
    "eslint.config.mjs",
    "eslint.config.cjs",
    "eslint.config.ts",
    "eslint.config.mts",
    "eslint.config.cts",
}

local legacy_config_files = {
    ".eslintrc",
    ".eslintrc.js",
    ".eslintrc.cjs",
    ".eslintrc.yaml",
    ".eslintrc.yml",
    ".eslintrc.json",
}

---@type vim.lsp.Config
return {
    cmd = { vim.fn.stdpath("data") .. "/mason/bin/vscode-eslint-language-server", "--stdio" },
    filetypes = {
        "javascript",
        "javascriptreact",
        "javascript.tsx",
        "typescript",
        "typescriptreact",
        "typescript.tsx",
    },
    -- Nested table gives all markers equal priority, so the nearest config wins
    root_markers = { vim.list_extend(vim.list_extend({}, flat_config_files), legacy_config_files) },
    settings = {
        codeAction = {
            disableRuleComment = {
                enable = true,
                location = "separateLine",
            },
            showDocumentation = {
                enable = true,
            },
        },
        codeActionOnSave = {
            enable = false,
            mode = "all",
        },
        experimental = {
            -- Set per project in before_init
            useFlatConfig = false,
        },
        format = true,
        nodePath = "",
        onIgnoredFiles = "off",
        problems = {
            shortenToSingleLine = false,
        },
        quiet = false,
        rulesCustomizations = {},
        run = "onType",
        useESLintClass = false,
        validate = "on",
        workingDirectory = {
            mode = "location",
        },
    },
    before_init = function(_, config)
        local root_dir = config.root_dir
        if not root_dir then
            return
        end

        -- The server uses workspaceFolder to bound config lookup and to
        -- resolve nodePath/workingDirectory. Without it, those settings are ignored.
        config.settings.workspaceFolder = {
            uri = vim.uri_from_fname(root_dir),
            name = vim.fn.fnamemodify(root_dir, ":t"),
        }

        for _, file in ipairs(flat_config_files) do
            if vim.uv.fs_stat(vim.fs.joinpath(root_dir, file)) then
                config.settings.experimental.useFlatConfig = true
                break
            end
        end
    end,
    handlers = {
        ["eslint/openDoc"] = function(_, result)
            if result then
                vim.ui.open(result.url)
            end

            return {}
        end,
        ["eslint/confirmESLintExecution"] = function(_, result)
            if not result then
                return
            end

            return 4 -- approved
        end,
        ["eslint/probeFailed"] = function()
            vim.notify("ESLint probe failed.", vim.log.levels.WARN)
            return {}
        end,
        ["eslint/noLibrary"] = function()
            vim.notify("Unable to find ESLint library.", vim.log.levels.WARN)
            return {}
        end,
    },
}
