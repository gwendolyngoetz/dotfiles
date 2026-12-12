local M = {}

M.icons = {
    git = {
        add = "▎",
        change = "▎",
        changedelete = "▎",
        delete = "󰐊",
        topdelete = "󰐊",
        branch = "",
    },
    indent = {
        blankline_char = "▏",
    },
    diagnostics = {
        error = " ",
        warn = " ",
        hint = "󰌵",
        info = "",
    },
    diff = {
        added = " ",
        modified = " ",
        removed = " ",
    },
    lualine = {
        language_server = "󰒋 ",
        spaces = "",
    },
    truncation_character = "…", -- character to use when truncating the tab label
    lazy_nvim = {
        cmd = " ",
        config = "",
        event = "",
        ft = " ",
        init = " ",
        import = " ",
        keys = " ",
        lazy = "󰒲 ",
        loaded = "●",
        not_loaded = "○",
        plugin = " ",
        runtime = " ",
        source = " ",
        start = "",
        task = "✔ ",
        list = {
            "●",
            "➜",
            "★",
            "‒",
        },
    },
}

M.ui = {
    border = "rounded",
}

return M
