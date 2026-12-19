# nvim-config

Personal Neovim setup: VS Code-style file tree, Telescope search, LSP for Go, Python, Rust, TypeScript and Svelte, and git review with diffview and gitsigns. Light colors, sent as exact hex.

Built and tested on Neovim 0.13, macOS.

## Install

```sh
git clone https://github.com/ottov1/nvim-config ~/.config/nvim
nvim   # lazy.nvim bootstraps itself and installs the plugins pinned in lazy-lock.json
```

Requirements:

- git, [ripgrep](https://github.com/BurntSushi/ripgrep) (text search)
- A [Nerd Font](https://www.nerdfonts.com) in the terminal (file icons)
- A terminal with true color
- Language servers on `PATH`, only for the languages you use:

| Language | Server | Install |
|---|---|---|
| Go | `gopls` | `go install golang.org/x/tools/gopls@latest` |
| Python | `basedpyright` | `pipx install basedpyright` |
| Rust | `rust-analyzer` (+ clippy, rustfmt) | `rustup component add rust-analyzer clippy rustfmt` |
| TypeScript | `vtsls` | `brew install vtsls` |
| Svelte | `svelteserver` | `npm i -g svelte-language-server` |

## Keys

`<leader>` is `,`.

| Key | Action |
|---|---|
| `,o` / `,r` / `,g` | Find file / recent files / search text |
| `,,` | Open buffers |
| `,e` | Toggle file tree |
| `<Tab>` / `<S-Tab>` | Next / previous window |
| `,w` / `,c` | Toggle wrap / clear search highlight |
| `gd` | Go to definition |
| `grr` / `gri` | References / implementations |
| `gO` / `,s` | Symbols in file / project |
| `K` | Hover docs |
| `,d` / `,h` | Toggle diff of uncommitted changes / commit history |
| `]c` / `[c` | Next / previous git change |
| `,p` / `,R` | Show change inline / revert change |
| `<C-j>` `<C-k>` / `<C-h>` `<C-l>` | In Telescope: move / scroll results sideways |

## Behavior

- The tree opens at startup and closes with the last file window.
- `nvim path/to/file` from outside its folder switches to that folder.
- Go and Rust files are formatted on save.
- Copilot is configured but disabled (`enabled = false` in `lua/plugins.lua`).

## Layout

```
init.vim          loads the modules below, in order
lua/options.lua   editor options, startup folder
lua/colors.lua    every highlight override (hex)
lua/plugins.lua   lazy.nvim plugin specs
lua/lsp.lua       language servers, LSP keys, format on save
lua/keys.lua      global keymaps
lazy-lock.json    pinned plugin commits
```

## License

[MIT](LICENSE)
