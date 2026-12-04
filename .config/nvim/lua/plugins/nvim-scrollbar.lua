local config = function()
    local helpers = require("config.helpers")

    local colors = helpers.require("tokyonight.colors")
    if not colors then
        return
    end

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
                "TelescopePrompt",
                "noice",
                "neo-tree",
                "NvimTree",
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
        config = config
    },
}
