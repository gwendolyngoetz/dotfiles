-- Play reverse routes (controllers.routes.HomeController.index()) are generated
-- classes, so LSP go-to-definition lands in them instead of the controller.
-- goto_definition() spots a reverse route under the cursor and jumps to the
-- controller action instead, and falls back to the normal picker otherwise.

local M = {}

local SymbolKind = vim.lsp.protocol.SymbolKind

local function fallback()
    require("snacks.picker").lsp_definitions()
end

--- Finds `[pkg.]routes.Controller[.action]` around the cursor.
local function route_at_cursor()
    local line = vim.api.nvim_get_current_line()
    local col = vim.api.nvim_win_get_cursor(0)[2] + 1
    local init = 1

    while true do
        local s, e, pkg, controller, action =
            line:find("([%w_%.]-)%f[%w_]routes%.([%a_][%w_]*)%.?([%w_]*)", init)

        if not s then
            return nil
        end

        if col >= s and col <= e then
            return {
                package = pkg:gsub("%.$", ""),
                controller = controller,
                action = action,
            }
        end

        init = e + 1
    end
end

local function find_class(symbols, route)
    for _, symbol in ipairs(symbols or {}) do
        local in_project = vim.startswith(symbol.location.uri, "file://")
        local package_matches = route.package == "" or symbol.containerName == route.package

        if symbol.kind == SymbolKind.Class and symbol.name == route.controller and in_project and package_matches then
            return symbol
        end
    end
end

-- jdtls names methods with their parameter types, e.g. "index(String)".
local function find_method(symbols, action)
    for _, symbol in ipairs(symbols or {}) do
        local name_matches = symbol.name == action or vim.startswith(symbol.name, action .. "(")

        if symbol.kind == SymbolKind.Method and name_matches then
            return symbol
        end

        local found = find_method(symbol.children, action)
        if found then
            return found
        end
    end
end

local TOP = { start = { line = 0, character = 0 }, ["end"] = { line = 0, character = 0 } }

local function jump(client, uri, range)
    vim.lsp.util.show_document({ uri = uri, range = range or TOP }, client.offset_encoding, { focus = true })
end

function M.goto_definition()
    local route = route_at_cursor()
    local client = vim.lsp.get_clients({ bufnr = 0, name = "jdtls" })[1]

    if not route or not client then
        return fallback()
    end

    local bufnr = vim.api.nvim_get_current_buf()

    client:request("workspace/symbol", { query = route.controller }, function(err, symbols)
        local class = not err and find_class(symbols, route)

        if not class then
            return fallback()
        end

        local uri = class.location.uri

        if route.action == "" then
            return jump(client, uri, class.location.range)
        end

        client:request("textDocument/documentSymbol", { textDocument = { uri = uri } }, function(doc_err, doc_symbols)
            local method = not doc_err and find_method(doc_symbols, route.action)
            local range = method and (method.selectionRange or method.location.range) or class.location.range

            jump(client, uri, range)
        end, bufnr)
    end, bufnr)
end

return M
