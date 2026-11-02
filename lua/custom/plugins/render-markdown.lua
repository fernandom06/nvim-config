-- Renderizado de Markdown (y otros formatos) en el buffer
-- https://github.com/MeanderingProgrammer/render-markdown.nvim

vim.pack.add {
  { src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim', version = vim.version.range '*' },
}

require('render-markdown').setup {
  -- opciones
}

-- vim: ts=2 sts=2 sw=2 et
