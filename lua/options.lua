vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.colorcolumn = "120"

-- keep 8 lines of context around the cursor, so jumps never land on the window edge
vim.opt.scrolloff = 8

-- exact hex colors; the terminal's 256-color palette isn't reliable (see colors.lua)
vim.opt.termguicolors = true

-- `nvim ~/.ssh/config` from another folder: work in ~/.ssh (tree root, file search)
-- runs before plugins load, so the tree starts there; files under cwd keep cwd
local function cd_to_file_dir()
    local file = vim.fn.argv(0)
    if file == "" or vim.fn.isdirectory(file) == 1 then
        return
    end

    local dir = vim.fn.fnamemodify(file, ":p:h")
    local cwd = vim.fn.getcwd()
    if vim.startswith(dir .. "/", cwd .. "/") or vim.fn.isdirectory(dir) == 0 then
        return
    end

    vim.fn.chdir(dir)
end

cd_to_file_dir()

-- always reserve the margin, so git/diagnostic marks don't shift the text
vim.opt.signcolumn = "yes"

-- case-insensitive search, unless the pattern has uppercase
vim.opt.ignorecase = true
vim.opt.smartcase = true
