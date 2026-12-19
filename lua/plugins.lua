-- mapleader must be set before lazy so plugin keymaps bind correctly
vim.g.mapleader = ","

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = function()
            local actions = require("telescope.actions")

            -- vim-style list navigation; h/l scroll long result lines sideways
            local nav = {
                ["<C-j>"] = actions.move_selection_next,
                ["<C-k>"] = actions.move_selection_previous,
                ["<C-h>"] = actions.results_scrolling_left,
                ["<C-l>"] = actions.results_scrolling_right,
            }

            -- lists open in normal mode; pickers that need a query open in insert
            local typing = { initial_mode = "insert" }

            return {
                defaults = { initial_mode = "normal", mappings = { i = nav, n = nav } },
                pickers = {
                    find_files = typing,
                    oldfiles = typing,
                    live_grep = typing,
                    lsp_dynamic_workspace_symbols = typing,
                },
            }
        end,
    },
    {
        "neovim/nvim-lspconfig",
    },
    {
        -- draws colorcolumn as a thin line instead of a solid block
        "lukas-reineke/virt-column.nvim",
        opts = { char = "│", highlight = "VirtColumn" }, -- color set in colors.lua
    },
    {
        "saghen/blink.cmp",
        version = "1.*", -- pulls the prebuilt fuzzy-matcher binary
        opts = {},
    },
    {
        -- VS Code-style file explorer side panel
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        lazy = false, -- must load at startup to replace netrw on `nvim <dir>`
        init = function()
            -- netrw would race nvim-tree for directory buffers
            vim.g.loaded_netrw = 1
            vim.g.loaded_netrwPlugin = 1

            -- open the tree at startup, keeping focus on the file
            -- skip when `nvim <dir>` already opened it
            vim.api.nvim_create_autocmd("VimEnter", {
                callback = function()
                    local api = require("nvim-tree.api")
                    if api.tree.is_visible() then
                        return
                    end

                    api.tree.open()
                    vim.cmd.wincmd("p")
                end,
            })

            -- :q on the last file window also closes the tree, so the tab (or nvim) exits
            -- instead of leaving the tree alone on screen
            vim.api.nvim_create_autocmd("QuitPre", {
                callback = function()
                    -- quitting the tree itself: plain :q handles it
                    if vim.bo.filetype == "NvimTree" then
                        return
                    end

                    local trees, others = {}, 0
                    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                        local is_float = vim.api.nvim_win_get_config(win).relative ~= ""
                        local is_tree = vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "NvimTree"
                        if is_tree then
                            table.insert(trees, win)
                        elseif not is_float then
                            others = others + 1
                        end
                    end

                    -- others counts the window being quit; 1 means it's the last one
                    if others ~= 1 then
                        return
                    end

                    for _, win in ipairs(trees) do
                        vim.api.nvim_win_close(win, true)
                    end
                end,
            })
        end,
        opts = {
            update_focused_file = { enable = true }, -- reveal current file, like VS Code

            -- drop the tree's buffer-local <Tab> (preview) so global window cycling works there too
            on_attach = function(bufnr)
                local api = require("nvim-tree.api")
                api.config.mappings.default_on_attach(bufnr)
                vim.keymap.del("n", "<Tab>", { buffer = bufnr })
            end,
        },
    },
    {
        -- git review: file/commit sidebar + large diff view
        "sindrets/diffview.nvim",
        cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
        opts = function()
            -- free <Tab>/<S-Tab> so the global window cycling works inside diffview
            local free_tab = { ["<tab>"] = false, ["<s-tab>"] = false }

            return {
                enhanced_diff_hl = true, -- removed lines red on the left, not green
                keymaps = {
                    view = free_tab,
                    file_panel = free_tab,
                    file_history_panel = free_tab,
                },
            }
        end,
    },
    {
        -- git change bars in the margin of normal edit windows, like VS Code
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = function()
            local bar = { text = "▎" }
            local signs = {
                add = bar,
                change = bar,
                changedelete = bar,
                delete = { text = "▁" }, -- removed lines sit between two rows
                topdelete = { text = "▔" },
                untracked = { text = "┆" },
            }

            return {
                signs = signs,
                signs_staged = signs,

                on_attach = function(bufnr)
                    local gs = require("gitsigns")
                    local function map(lhs, rhs, desc)
                        vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
                    end

                    -- ]c/[c jump between changes; keep the built-in motion inside diff mode
                    local function jump(dir, key)
                        return function()
                            if vim.wo.diff then
                                vim.cmd.normal({ key, bang = true })
                                return
                            end

                            gs.nav_hunk(dir)
                        end
                    end

                    map("]c", jump("next", "]c"), "Next change")
                    map("[c", jump("prev", "[c"), "Previous change")
                    map("<leader>p", gs.preview_hunk_inline, "Show change inline")
                    map("<leader>R", gs.reset_hunk, "Revert change")
                end,
            }
        end,
    },
    {
        "zbirenbaum/copilot.lua",
        enabled = false, -- off for now; delete this line to turn it back on
        cmd = "Copilot",
        event = "InsertEnter",
        opts = {
            suggestion = {
                auto_trigger = true,
                keymap = { accept = "<Tab>" },
            },
            panel = { enabled = false },
        },
    },
})
