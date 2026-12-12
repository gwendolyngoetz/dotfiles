return {
    {
        "lukas-reineke/indent-blankline.nvim",
        tag = "v3.11.1",
        main = "ibl",
        opts = {
            indent = {
                char = require("config.settings").icons.indent.blankline_char,
            },
            exclude = {
                filetypes = {
                    "help",
                    "directory",
                },
                buftypes = {
                    "terminal",
                    "nofile",
                },
            },
            scope = {
                char = require("config.settings").icons.indent.blankline_char,
                show_start = false,
                show_end = false,
            },
        },
    },
}
