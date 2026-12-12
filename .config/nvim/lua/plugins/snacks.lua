local icons = require("config.settings").icons

return {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    ---@type snacks.Config
    opts = {
        explorer = { enabled = true },
        picker = {
            sources = {
                explorer = {
                    hidden = true,
                    exclude = { "**/.git", "**/.DS_Store", "**/thumbs.db", "**/node_modules" },
                    layout = {
                        hidden = { "input" },
                        auto_hide = { "input" },
                        layout = { width = 32, min_width = 32 },
                    },
                    win = { list = { keys = { ["-"] = "explorer_up" } } },
                    icons = {
                        files = icons.files,
                        git = {
                            added = vim.trim(icons.diff.added),
                            deleted = vim.trim(icons.diff.removed),
                            modified = vim.trim(icons.diff.modified),
                            staged = icons.git.staged,
                            unmerged = icons.git.unmerged,
                            renamed = icons.git.renamed,
                            untracked = icons.git.untracked,
                            ignored = icons.git.ignored,
                        },
                    },
                },
            },
        },
    },
    keys = {
        {
            "<leader>e",
            function()
                Snacks.picker.explorer()
            end,
            desc = "Toggle file explorer",
        },
        {
            "-",
            function()
                local cwd = vim.fn.expand("%:p:h")
                local explorer = Snacks.picker.get({ source = "explorer" })[1]
                if explorer then
                    explorer:set_cwd(cwd)
                    explorer:find()
                    explorer:focus()
                else
                    Snacks.explorer({ cwd = cwd })
                end
            end,
            desc = "Open parent directory",
        },

        -- find
        {
            "<leader>ff",
            function()
                Snacks.picker.files()
            end,
            desc = "Find files",
        },
        {
            "<leader>fg",
            function()
                Snacks.picker.grep()
            end,
            desc = "Find by grep",
        },
        {
            "<leader>fb",
            function()
                Snacks.picker.buffers()
            end,
            desc = "Find buffers",
        },
        {
            "<leader>fk",
            function()
                Snacks.picker.keymaps()
            end,
            desc = "Find keymaps",
        },
        {
            "<leader>fd",
            function()
                Snacks.picker.diagnostics_buffer()
            end,
            desc = "Buffer diagnostics",
        },
        {
            "<leader>fa",
            function()
                Snacks.picker.diagnostics()
            end,
            desc = "All diagnostics",
        },

        -- search
        {
            "<leader>sh",
            function()
                Snacks.picker.help()
            end,
            desc = "Search help",
        },
        {
            "<leader>ss",
            function()
                Snacks.picker.commands()
            end,
            desc = "Search commands",
        },
        {
            "<leader>sw",
            function()
                Snacks.picker.grep_word()
            end,
            desc = "Search word / selection",
            mode = { "n", "x" },
        },
        {
            "<leader>sr",
            function()
                Snacks.picker.resume()
            end,
            desc = "Resume last search",
        },
        {
            "<leader>s.",
            function()
                Snacks.picker.recent()
            end,
            desc = "Recent files",
        },

        -- git
        {
            "<leader>vl",
            function()
                Snacks.picker.git_log()
            end,
            desc = "Git log",
        },
        {
            "<leader>vs",
            function()
                Snacks.picker.git_status()
            end,
            desc = "Git status",
        },
    },
}
