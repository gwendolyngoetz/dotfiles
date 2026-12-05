local language_id_of = {
    ocaml = "ocaml",
    ocamlinterface = "ocaml.interface",
    ocamllex = "ocaml.ocamllex",
    menhir = "ocaml.menhir",
    reason = "reason",
    dune = "dune",
}

---@type vim.lsp.Config
return {
    cmd = { "ocamllsp" },
    filetypes = vim.tbl_keys(language_id_of),
    get_language_id = function(_, ft)
        return language_id_of[ft] or ft
    end,
    root_dir = function(bufnr, on_dir)
        local root = vim.fs.root(bufnr, "dune-workspace")
            or vim.fs.root(bufnr, "dune-project")
            or vim.fs.root(bufnr, function(name)
                return name:match("%.opam$") ~= nil
            end)
            or vim.fs.root(bufnr, { "esy.json", "package.json", ".git" })
        if root then
            on_dir(root)
        end
    end,
}
