-- Highlight overrides as exact hex (needs termguicolors): the terminal's
-- 256-color palette isn't standard everywhere, e.g. rex renders 194 dark olive.
-- Shades follow GitHub's light diff theme.
local GREEN_BG = "#dafbe1" -- added lines
local RED_BG = "#ffebe9" -- removed lines
local YELLOW_BG = "#fff8c5" -- changed lines
local YELLOW_TEXT_BG = "#f8e3a1" -- changed characters within a line
local FAINT_FG = "#d0d7de" -- diff filler, 120-column guide
local SELECTION_BG = "#e1e4e8" -- current row in the file tree
local GREEN_FG = "#2da44e" -- margin bar: added lines
local YELLOW_FG = "#d4a72c" -- margin bar: changed lines
local RED_FG = "#cf222e" -- margin mark: removed lines

local function hl(group, spec)
    vim.api.nvim_set_hl(0, group, spec)
end

-- diffview recomputes this group whenever it loads, so reapply on every view
vim.api.nvim_create_autocmd("User", {
    pattern = "DiffviewViewOpened",
    callback = function()
        hl("DiffviewDiffAddAsDelete", { bg = RED_BG })
    end,
})

-- Neovim reloads its default colors when 'background' changes (the terminal
-- reports light/dark after startup), wiping these overrides: reapply then too
local function apply()
    -- keep the terminal's own background instead of Neovim's grey
    hl("Normal", { fg = vim.api.nvim_get_hl(0, { name = "Normal" }).fg })

    -- diff mode (diffview and :diffthis): VS Code-like green/red/yellow
    hl("DiffAdd", { bg = GREEN_BG })
    hl("DiffChange", { bg = YELLOW_BG })
    hl("DiffText", { bg = YELLOW_TEXT_BG })
    hl("DiffDelete", { fg = FAINT_FG })
    hl("DiffviewDiffDeleteDim", { fg = FAINT_FG }) -- diffview's filler, linked to Comment by default

    -- plugins only link these by default, so the overrides stick
    hl("NvimTreeCursorLine", { bg = SELECTION_BG })
    hl("VirtColumn", { fg = FAINT_FG })

    -- gitsigns: margin bars, and removed lines on red in the inline preview
    -- (its fallback, DiffDelete, is the faint filler above)
    hl("GitSignsAdd", { fg = GREEN_FG })
    hl("GitSignsChange", { fg = YELLOW_FG })
    hl("GitSignsDelete", { fg = RED_FG })
    hl("GitSignsDeletePreview", { bg = RED_BG })
    hl("GitSignsDeleteVirtLn", { bg = RED_BG })
end

apply()
vim.api.nvim_create_autocmd("VimEnter", { callback = apply }) -- OptionSet is silent during startup
vim.api.nvim_create_autocmd("OptionSet", { pattern = "background", callback = apply })
vim.api.nvim_create_autocmd("ColorScheme", { callback = apply })
