# Neovim config review TODO

Findings from a read-through of the config. Nothing here was run or tested in Neovim.

Last checked against `91c5a7a` (nvim: lazy update).

## Worth a look

- [ ] **`nvim-jdtls` is installed but unused** (`lua/plugins/jdtls.lua`)

  Since `a709f4f`, jdtls starts from nvim-lspconfig's `lsp/jdtls.lua` through `vim.lsp.enable`. Nothing calls `require("jdtls")`, so the plugin only adds load time.

  Fix: remove `lua/plugins/jdtls.lua`, or drop `"jdtls"` from `vim.lsp.enable` and start it with nvim-jdtls if you want its extras (test runner, debug bundles). The `runtimes` and `google-java-format` settings dropped in `f974dc9` can go in an `after/lsp/jdtls.lua` if still wanted.

- [ ] **Missing treesitter parsers** (`lua/plugins/treesitter.lua:4-25`)

  Fix: add `"typescript"`, `"tsx"`, `"rust"`, `"zig"`, `"terraform"` and `"dockerfile"` to the install list.

- [ ] **`nvim-treesitter-textobjects` does nothing** (`lua/plugins/treesitter.lua:47-56`)

  The `main` branch defines no keymaps.

  Fix: either add the `select` / `move` keymaps from its README, or remove the plugin.

- [ ] **Formatters conform expects but mason doesn't install** (`lua/plugins/conform.lua`, `lua/plugins/mason.lua`)

  Fix: add `"shfmt"` and `"prettierd"` to `ensure_installed`, or drop `prettierd` from the `prettier` list.

- [ ] **Diagnostics show three ways at once** (`lua/config/autocommands.lua:48-59`)

  The `CursorHold` float duplicates `virtual_text = true` and opens over hover docs.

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

- [ ] Delete `lua/config/options.lua:49`. The `shortmess` tweak was for Metals, which is removed.

## Done

- [x] Cleanup pass: removed `lsp/nginx_ls.lua` and its commented entries, unused helpers and icon groups, the overwritten normal-mode arrow `<Nop>`s, `[d` / `]d` (0.11 defaults), `spectre_panel` / `lir` from the `q`-to-close list, and lua_ls `globals` / `library` (lazydev). Fixed `<leader>bD`, `<leader>m` and `<leader>q` descriptions. Colorizer loads on `ft`.
- [x] Snacks keymaps: `desc` is a named field on every entry (`f9bd207`)
- [x] Buffer-close maps moved to `<leader>bd` / `<leader>bD`, `W` motion restored (`1d069d6`)
- [x] ESLint: local config dropped, nvim-lspconfig's `lsp/eslint.lua` supplies `before_init` and the `eslint/*` handlers (`b56ff3b`, `a709f4f`)
- [x] jdtls config: nvim-lspconfig ships `lsp/jdtls.lua` (`a709f4f`)
- [x] Server configs come from nvim-lspconfig, local overrides in `after/lsp/` (`a709f4f`). The OmniSharp and Pyright fixes below now live upstream; Pyright's commands are `:LspPyrightOrganizeImports` and `:LspPyrightSetPythonPath`.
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
