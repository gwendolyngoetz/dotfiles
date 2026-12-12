local config = function()
    local ok, tokyonight_colors = pcall(require, "tokyonight.colors")
    if not ok then
        vim.notify("Missing module: tokyonight.colors")
        return
    end

    local colors = tokyonight_colors.setup()

    require("scrollbar").setup({
        marks = {
            Search = { highlight = { fg = colors.orange } },
            Error = { highlight = { fg = colors.error } },
            Warn = { highlight = { fg = colors.warning } },
            Info = { highlight = { fg = colors.info } },
            Hint = { highlight = { fg = colors.hint } },
            Misc = { highlight = { fg = colors.purple } },
        },
        providers = {
            cursor = false,
            gitsigns = true,
        },
        exclude = {
            filetypes = {
                "prompt",
                "directory",
                "mason",
            },
        },
        scrollbar = {
            thumb = {
                highlight = { bg = colors.bg_highlight },
            },
        },
    })
end

return {
    {
        "petertriho/nvim-scrollbar",
        dependencies = {
            "lewis6991/gitsigns.nvim",
        },
        config = config,
    },
}
