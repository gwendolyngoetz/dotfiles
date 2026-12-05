local M = {}

M.icons = {
    git = {
        add = "▎",
        change = "▎",
        changedelete = "▎",
        delete = "󰐊",
        topdelete = "󰐊",
        branch = "",
        unstaged = "󰄱",
        staged = "",
        unmerged = "",
        renamed = "➜",
        untracked = "",
        deleted = "",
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
    chevron = {
        down = "",
        left = "",
        right = "",
        up = "",
    },
    file = {
        icon = "󰈙",
        modified = "",
    },
    folder = {
        arrow_open = "",
        arrow_closed = "",
        default = "",
        open = "",
        empty = "",
        empty_open = "",
        symlink = "",
        symlink_open = "",
    },
    lualine = {
        language_server = "󰒋 ",
        spaces = "",
    },
    truncation_character = "…", -- character to use when truncating the tab label
    neotree = {
        files = "󰉓",
        buffer = "",
        git = "󰊢",
    },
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
