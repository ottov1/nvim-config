# AGENTS.md

Neovim config, Lua, managed by lazy.nvim. Target: Neovim 0.13. See README.md for layout and keys.

## Where things go

- Global keymaps: `lua/keys.lua`. LSP keys: the `LspAttach` autocmd in `lua/lsp.lua`. Plugin-local keys: that plugin's `on_attach` or `opts` in `lua/plugins.lua`.
- Colors: only in `lua/colors.lua`, as hex (`termguicolors` is on). Don't use 256-color indices: some terminals don't render the standard palette.
- New language server: `vim.lsp.config` if it needs settings, then add it to `vim.lsp.enable` in `lua/lsp.lua`. Servers are installed outside Neovim (no Mason); add them to the README table.
- Before adding a key, check it's free in `keys.lua`, `lsp.lua` and every `on_attach`. Buffer-local maps silently shadow global ones (e.g. `<Tab>` in nvim-tree and diffview is removed on purpose so window cycling works).

## Gotchas

- `apply()` in `colors.lua` reruns on `VimEnter`, `OptionSet background` and `ColorScheme`: Neovim resets default groups when the terminal reports its background. New overrides go inside `apply()`.
- Plugins that link highlights with `default = true` (nvim-tree, gitsigns, virt-column) keep our overrides. diffview force-sets `DiffviewDiffAddAsDelete`, so it is reapplied on `User DiffviewViewOpened`.
- `options.lua` runs before plugins load; the startup `chdir` relies on that order.
- Telescope tracks `master`: the `0.1.x` branch breaks LSP pickers on Neovim 0.13.

## Plugins and lockfile

- Install new plugins with `:Lazy! install`; update one with `:Lazy! update <name>`. Don't run `sync` / update-all unless asked: it bumps every pin in `lazy-lock.json`.
- Commit `lazy-lock.json` changes with the spec change that caused them.

## Verify changes

Test headless and assert on state; defer until after startup, since `-c` commands run before `VimEnter`:

```sh
nvim --headless some/file "+lua vim.defer_fn(function()
  print(vim.bo.filetype, #vim.lsp.get_clients({ bufnr = 0 }))
  vim.cmd('qa!')
end, 2000)"
```

- Language servers need several seconds to attach; wait before LSP requests.
- `nvim_feedkeys(keys, 'x', ...)` leaves insert mode when typeahead ends, so a picker opened that way reports normal mode. Call the function directly to check the mode.
- Inspect resolved colors with `vim.api.nvim_get_hl(0, { name = group, link = false })`.

## Style

- Lua, 4 spaces. Early returns, no nested pyramids. Function names under 30 characters.
- Name meaningful values with constants (see `colors.lua`).
- Comment what a block does and why, briefly. Leave unrelated code untouched; keep diffs minimal.
- Commits: Conventional Commits (`feat(scope): ...`), short. Never commit or push unless asked.
