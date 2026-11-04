-- Gestión automática de sesiones por directorio y rama de Git
-- https://github.com/folke/persistence.nvim

vim.pack.add {
  { src = 'https://github.com/folke/persistence.nvim', version = vim.version.range '*' },
}

require('persistence').setup {}

vim.keymap.set('n', '<leader>qs', function() require('persistence').load() end, { desc = 'Restaurar sesión del directorio actual' })
vim.keymap.set('n', '<leader>ql', function() require('persistence').load { last = true } end, { desc = 'Restaurar última sesión' })
vim.keymap.set('n', '<leader>qS', function() require('persistence').select() end, { desc = 'Seleccionar sesión' })
vim.keymap.set('n', '<leader>qd', function() require('persistence').stop() end, { desc = 'No guardar la sesión actual' })

-- vim: ts=2 sts=2 sw=2 et
