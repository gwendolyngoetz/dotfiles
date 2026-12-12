return {
    {
        "nvim-lua/plenary.nvim",
    },
    {
        "nvim-tree/nvim-web-devicons",
    },
    {
        "j-hui/fidget.nvim",
        opts = {
            -- Keep LSP progress clear of UI2's bottom-right messages.
            notification = { window = { align = "top" } },
        },
    },
}
