local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>o', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>g', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = 'Telescope buffers' })

vim.keymap.set('n', '<leader>w', function()
    vim.wo.wrap = not vim.wo.wrap
end, { desc = 'Toggle line wrap' })

vim.keymap.set('n', '<leader>c', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight' })
