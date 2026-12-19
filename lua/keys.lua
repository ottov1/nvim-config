local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>o', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>r', builtin.oldfiles, { desc = 'Telescope recent files' })
vim.keymap.set('n', '<leader>g', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = 'Telescope buffers' })

vim.keymap.set('n', '<leader>w', function()
    vim.wo.wrap = not vim.wo.wrap
end, { desc = 'Toggle line wrap' })

vim.keymap.set('n', '<leader>c', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })

vim.keymap.set('n', '<leader>e', '<cmd>NvimTreeToggle<CR>', { desc = 'Toggle file explorer' })

-- same key opens and closes a diffview tab
local function diffview_toggle(cmd)
    return function()
        if require('diffview.lib').get_current_view() then
            vim.cmd('DiffviewClose')
            return
        end

        vim.cmd(cmd)
    end
end

vim.keymap.set('n', '<leader>d', diffview_toggle('DiffviewOpen'), { desc = 'Review uncommitted changes' })
vim.keymap.set('n', '<leader>h', diffview_toggle('DiffviewFileHistory'), { desc = 'Commit history' })

vim.keymap.set('n', '<Tab>', '<C-w>w', { desc = 'Next window' })
vim.keymap.set('n', '<S-Tab>', '<C-w>W', { desc = 'Previous window' })
