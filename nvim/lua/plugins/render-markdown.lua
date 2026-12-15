-- Renders Markdown inside the buffer: headings, tables, code blocks, checkboxes
-- and callouts. Insert mode and the cursor line always show the raw text.
--
-- Uses the markdown, markdown_inline and yaml parsers from plugins/treesitter.lua.
-- It sets 'conceallevel' only in the windows it renders.

return {
  'MeanderingProgrammer/render-markdown.nvim',
  dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
  ft = { 'markdown' },
  cmd = 'RenderMarkdown',
  keys = {
    { '<leader>m', nil, desc = 'Markdown' },
    { '<leader>mm', '<cmd>RenderMarkdown buf_toggle<cr>', desc = 'Markdown: toggle rendering', ft = 'markdown' },
    { '<leader>mp', '<cmd>RenderMarkdown preview<cr>', desc = 'Markdown: preview to the side', ft = 'markdown' },
  },
  opts = {},
}
