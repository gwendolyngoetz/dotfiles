local config = function(_, opts)
    require("nvim-treesitter").setup()

    require("nvim-treesitter").install({
        "bash",
        "c_sharp",
        "cmake",
        "css",
        "dockerfile",
        "go",
        "hcl",
        "html",
        "java",
        "javascript",
        "json",
        "lua",
        "markdown",
        "markdown_inline",
        "ocaml",
        "python",
        "rust",
        "scala",
        "sql",
        "terraform",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "yaml",
        "zig",
    })

    local no_highlight = { css = true }
    local no_indent = { python = true, css = true }

    vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
            local lang = vim.treesitter.language.get_lang(args.match)
            if not lang or not vim.treesitter.language.add(lang) then
                return
            end
            if not no_highlight[lang] then
                vim.treesitter.start(args.buf, lang)
            end
            if not no_indent[lang] then
                vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end,
    })
end

return {
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
        },
        init = function()
            -- Filetype plugins (python, rust, go, ...) set buffer-local ]m / ]] maps
            -- that would shadow the ones below.
            vim.g.no_plugin_maps = true
        end,
        config = function()
            require("nvim-treesitter-textobjects").setup({
                select = {
                    lookahead = true,
                },
                move = {
                    set_jumps = true,
                },
            })

            local select = require("nvim-treesitter-textobjects.select")
            local move = require("nvim-treesitter-textobjects.move")

            local selects = {
                af = { "@function.outer", "Around function" },
                ["if"] = { "@function.inner", "Inside function" },
                ac = { "@class.outer", "Around class" },
                ic = { "@class.inner", "Inside class" },
                aa = { "@parameter.outer", "Around parameter" },
                ia = { "@parameter.inner", "Inside parameter" },
            }

            for lhs, spec in pairs(selects) do
                vim.keymap.set({ "x", "o" }, lhs, function()
                    select.select_textobject(spec[1], "textobjects")
                end, { desc = spec[2] })
            end

            local moves = {
                ["]m"] = { move.goto_next_start, "@function.outer", "Next function start" },
                ["]M"] = { move.goto_next_end, "@function.outer", "Next function end" },
                ["[m"] = { move.goto_previous_start, "@function.outer", "Previous function start" },
                ["[M"] = { move.goto_previous_end, "@function.outer", "Previous function end" },
                ["]]"] = { move.goto_next_start, "@class.outer", "Next class start" },
                ["]["] = { move.goto_next_end, "@class.outer", "Next class end" },
                ["[["] = { move.goto_previous_start, "@class.outer", "Previous class start" },
                ["[]"] = { move.goto_previous_end, "@class.outer", "Previous class end" },
            }

            for lhs, spec in pairs(moves) do
                vim.keymap.set({ "n", "x", "o" }, lhs, function()
                    spec[1](spec[2], "textobjects")
                end, { desc = spec[3] })
            end
        end,
    },
    {
        "JoosepAlviste/nvim-ts-context-commentstring",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
        },
    },
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        branch = "main",
        build = ":TSUpdate",
        config = config,
    },
}
