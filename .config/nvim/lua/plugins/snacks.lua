return {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    ---@type snacks.Config
    opts = {
        picker = {},
    },
    keys = {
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
