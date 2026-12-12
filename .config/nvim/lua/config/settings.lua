local M = {}

M.directory_excludes = {
    [".git"] = true,
    [".DS_Store"] = true,
    ["thumbs.db"] = true,
    node_modules = true,
}

M.icons = {
    files = {
        dir = "",
        dir_open = "",
        file = "󰈙",
    },
    git = {
        add = "▎",
        change = "▎",
        changedelete = "▎",
        delete = "󰐊",
        topdelete = "󰐊",
        branch = "",
        staged = "",
        unmerged = "",
        renamed = "➜",
        untracked = "",
        ignored = "",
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
