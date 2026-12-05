-- nvim-lspconfig and nvim-jdtls both ship an lsp/jdtls.lua with different cmd and
-- root_markers, and which one wins depends on runtimepath order. This file is
-- loaded last, so it pins both. nvim-jdtls's plugin/jdtls.lua still handles
-- jdt:// buffers and registers its commands when this client attaches.

local lombok = vim.fn.stdpath("data") .. "/mason/packages/jdtls/lombok.jar"

local root_markers = {
    -- Multi-module projects first, so a submodule's pom.xml doesn't win. build.sbt
    -- covers Play/sbt projects, which jdtls opens through the .project/.classpath
    -- files sbt-eclipse generates.
    { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts", "build.sbt" },
    { "pom.xml", "build.gradle", "build.gradle.kts", "build.xml" },
    { ".git" },
}

local ok, extended_capabilities = pcall(require, "jdtls.capabilities")

---@type vim.lsp.Config
return {
    ---@param dispatchers vim.lsp.rpc.Dispatchers
    ---@param config vim.lsp.ClientConfig
    cmd = function(dispatchers, config)
        -- One workspace per project, keyed on the full root path so two projects
        -- with the same directory name don't share index data.
        local root = config.root_dir or vim.fn.getcwd()
        local data_dir = vim.fn.stdpath("cache") .. "/jdtls/workspace/" .. root:gsub("[/\\:]", "%%")

        local cmd = { "jdtls", "-data", data_dir }

        if vim.uv.fs_stat(lombok) then
            table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok)
        end

        return vim.lsp.rpc.start(cmd, dispatchers, {
            cwd = config.cmd_cwd,
            env = config.cmd_env,
            detached = config.detached,
        })
    end,

    -- Takes precedence over the root_markers lists the two plugins merge. A lone
    -- .java file falls back to its own directory, which jdtls opens as an
    -- invisible project.
    root_dir = function(bufnr, on_dir)
        local root = vim.fs.root(bufnr, root_markers)

        on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
    end,

    -- Runs after the LspAttach autocmd, so this replaces its gd in Java buffers.
    on_attach = function(_, bufnr)
        vim.keymap.set("n", "gd", require("config.play").goto_definition, {
            buffer = bufnr,
            desc = "LSP: Goto definition (Play routes to controller)",
        })
    end,

    init_options = {
        extendedClientCapabilities = ok and extended_capabilities or nil,
    },

    settings = {
        java = {
            eclipse = { downloadSources = true },
            maven = { downloadSources = true },
            configuration = { updateBuildConfiguration = "interactive" },
            references = { includeDecompiledSources = true },
            contentProvider = { preferred = "fernflower" },
            signatureHelp = { enabled = true },

            -- conform runs google-java-format.
            format = { enabled = false },

            completion = {
                favoriteStaticMembers = {
                    "org.hamcrest.MatcherAssert.assertThat",
                    "org.hamcrest.Matchers.*",
                    "org.hamcrest.CoreMatchers.*",
                    "org.junit.jupiter.api.Assertions.*",
                    "java.util.Objects.requireNonNull",
                    "java.util.Objects.requireNonNullElse",
                    "org.mockito.Mockito.*",
                },
            },
            sources = {
                organizeImports = {
                    starThreshold = 9999,
                    staticStarThreshold = 9999,
                },
            },
            codeGeneration = {
                toString = {
                    template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
                },
                useBlocks = true,
            },
        },
    },
}
