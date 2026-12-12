local group = vim.api.nvim_create_augroup("user-autocmds", { clear = true })
local autocmd = function(event, opts)
    vim.api.nvim_create_autocmd(event, vim.tbl_extend("force", { group = group }, opts))
end

-- Docker compose filetype (detection, not an autocmd)
vim.filetype.add({
    filename = {
        ["compose.yaml"] = "yaml.docker-compose",
        ["compose.yml"] = "yaml.docker-compose",
        ["docker-compose.yaml"] = "yaml.docker-compose",
        ["docker-compose.yml"] = "yaml.docker-compose",
    },
})

-- Use 'q' to close helper windows
autocmd("FileType", {
    pattern = { "qf", "help", "man", "checkhealth" },
    callback = function(ev)
        vim.bo[ev.buf].buflisted = false
        vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = ev.buf, silent = true })
    end,
})

-- Wrap and spell for prose
autocmd("FileType", {
    pattern = { "gitcommit", "markdown" },
    callback = function()
        vim.opt_local.wrap = true
        vim.opt_local.spell = true
    end,
})

-- Don't continue comments on new lines (runs after ftplugins reset it)
autocmd("BufWinEnter", {
    callback = function()
        vim.opt_local.formatoptions:remove({ "c", "r", "o" })
    end,
})

-- Highlight yanked and put text
autocmd({ "TextYankPost", "TextPutPost" }, {
    callback = function()
        vim.hl.hl_op({ higroup = "Visual", timeout = 200 })
    end,
})

-- LSP
autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if not client then
            return
        end

        local picker = require("snacks.picker")
        local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = ev.buf, desc = "LSP: " .. desc })
        end

        map("gd", picker.lsp_definitions, "Goto definition")
        map("gD", vim.lsp.buf.declaration, "Goto declaration")
        map("grr", picker.lsp_references, "Goto references")
        map("gri", picker.lsp_implementations, "Goto implementation")
        map("grt", picker.lsp_type_definitions, "Goto type definition")
        map("<leader>ds", picker.lsp_symbols, "Document symbols")
        map("<leader>ws", picker.lsp_workspace_symbols, "Workspace symbols")

        if client:supports_method("textDocument/foldingRange") then
            -- LspAttach runs in the attached buffer's context, even when ev.win shows another buffer.
            local win = vim.wo[0][0]
            win.foldmethod = "expr"
            win.foldexpr = vim.lsp.foldexpr
            win.foldtext = vim.lsp.foldtext
        end
    end,
})
