# Neovim config review TODO

Findings from a read-through of the config. Nothing here was run or tested in Neovim.

Last checked against `575978d` (nvim: cleanup autocommands).

## Bugs

- [ ] **Snacks keymaps have no descriptions** (`lua/plugins/snacks.lua:8-101`)

  `desc` is wrapped in a third positional table, which lazy.nvim drops.

  Fix: make `desc` a named field on every entry.

  ```lua
  {
      "<leader>ff",
      function()
          require("snacks.picker").files()
      end,
      desc = "Find Files",
  },
  ```

## Worth a look

- [ ] **Check jdtls still attaches** (`init.lua:27`, `lua/plugins/jdtls.lua`)

  `f974dc9` deleted both `lsp/jdtls.lua` and the body of `after/ftplugin/java.lua`, and enabled `"jdtls"` in `vim.lsp.enable`. Nothing in this repo defines a jdtls config any more, so it depends on the `lsp/jdtls.lua` that nvim-jdtls ships.

  Fix: open a Java file and run `:checkhealth vim.lsp`. If jdtls has no config, either pin nvim-jdtls to a version that ships one or restore a small `lsp/jdtls.lua`.

  The removed ftplugin also carried the `runtimes`, `google-java-format` settings and debug bundles. If any of that is still wanted, put it in `vim.lsp.config("jdtls", { ... })`.

- [ ] **`W` motion is overridden** (`lua/config/keymaps.lua:40-41`)

  `<S-w>` is `W`, so the normal-mode WORD motion runs `Bdelete`.

  Fix: move the buffer-close maps under leader, for example `<leader>bd` for `Bdelete` and `<leader>bD` for `Bdelete!`.

- [ ] **ESLint config is missing lspconfig's runtime setup** (`lsp/eslint.lua`)

  The nvim-lspconfig version sets `settings.workspaceFolder` and detects flat config in `before_init`, and registers `eslint/*` handlers.

  Fix: first check whether diagnostics work in a flat-config repo and a monorepo. If not, port `before_init` and `handlers` from nvim-lspconfig's `lsp/eslint.lua`.

- [ ] **Missing treesitter parsers** (`lua/plugins/treesitter.lua:4-25`)

  Fix: add `"typescript"`, `"tsx"`, `"rust"`, `"zig"`, `"terraform"` and `"dockerfile"` to the install list.

- [ ] **`nvim-treesitter-textobjects` does nothing** (`lua/plugins/treesitter.lua:47-56`)

  The `main` branch defines no keymaps.

  Fix: either add the `select` / `move` keymaps from its README, or remove the plugin.

- [ ] **Formatters conform expects but mason doesn't install** (`lua/plugins/conform.lua`, `lua/plugins/mason.lua`)

  Fix: add `"shfmt"` and `"prettierd"` to `ensure_installed`, or drop `prettierd` from the `prettier` list.

- [ ] **Diagnostics show three ways at once** (`lua/config/autocommands.lua:48-59`)

  The `CursorHold` float duplicates `virtual_text = true` and `[d` / `]d` with `float = true`, and opens over hover docs.

  Fix: delete the `CursorHold` autocmd and use `<leader>m` for the float on demand.

- [ ] **lualine shows the same icon for every LSP client** (`lua/plugins/lualine.lua:43-52`)

  The filetype icon always wins, so the client name is never used.

  Fix: list names, and drop the devicons lookup.

  ```lua
  local names = vim.iter(clients)
      :map(function(client)
          return (client.name:gsub("language.server", "ls"))
      end)
      :totable()
  ```

- [ ] **Fold text eats the first character** (`lua/config/options.lua:63-66`)

  An unindented `function foo()` folds to `unction foo()`.

  Fix: only replace the first character when it is whitespace (`icon` is the existing glyph).

  ```lua
  function _G.custom_foldtext()
      local line = vim.fn.getline(vim.v.foldstart)

      if line:match("^%s") then
          return icon .. line:sub(2)
      end

      return icon .. " " .. line
  end
  ```

## Cleanup

- [ ] Delete `lsp/nginx_ls.lua`, plus its commented entries at `init.lua:31` and `mason.lua:21`. It isn't enabled.
- [ ] Delete `get_from_data_path` and `is_empty` from `lua/config/helpers.lua`. Both are unused.
- [ ] Delete the unused icon groups in `lua/config/settings.lua`: `kind`, `debugging`, `telescope`, `cmp`, `winbar`, `ui`. Keep the top-level `M.ui`, which holds the border setting.
- [ ] Delete `lua/config/keymaps.lua:2-5`. The normal-mode arrow `<Nop>`s are overwritten at lines 17-20.
- [ ] Fix descriptions at `lua/config/keymaps.lua:56-57`: `<leader>m` should read "Show diagnostic float", and `<leader>q` should read "Open diagnostic location list".
- [ ] Delete `lua/config/options.lua:49`. The `shortmess` tweak was for Metals, which is removed.
- [ ] Remove `"spectre_panel"` and `"lir"` from `lua/config/autocommands.lua:18`.
- [ ] Remove the `[d` / `]d` maps (`keymaps.lua:54-55`). They duplicate 0.11 defaults.
- [ ] Remove `diagnostics.globals` and `workspace.library` from `lsp/lua_ls.lua`. lazydev covers both.
- [ ] Add `ft = { "css", "javascript", "html" }` to `lua/plugins/colorizer.lua` so it attaches on open rather than only after the first `<C-c>`.

## Done

- [x] OmniSharp root detection: `root_dir` matches `.sln` / `.csproj` by extension (`4ff933b`)
- [x] `:PyrightSetPythonPath` reads the path from `opts.args` (`4ff933b`)
- [x] Pyright uses colon-call client methods and the `bufnr` from `on_attach` (`4ff933b`)
- [x] ocamllsp installed through mason as `"ocaml-lsp"`, lua_ls `settings` paste removed (`21babc1`, `4ff933b`)
- [x] Scrollbar mark colours come from `tokyonight.colors.setup()` (`8ce2331`)
- [x] `<A-j>` / `<A-k>` no longer end in `gi` (`b10bf1a`)
- [x] Autocomment autocmd removes `c`, `r`, `o` individually with `opt_local` (`575978d`)
- [x] `gr` delay: references moved to `grr`, with `gri` and `grt` alongside (`575978d`)
- [x] `K` map removed from the `LspAttach` autocmd (`575978d`)
- [x] `lsp/jdtls.lua` deleted (`f974dc9`)
- [x] Moot after `f974dc9` emptied `after/ftplugin/java.lua`: misplaced jdtls settings, empty-string bundles, and all seven Java portability items
