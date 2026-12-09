-- A Neovim plugin for advanced syntax highlighting and indentation using Tree-sitter.
-- Supports multiple languages, ensuring accurate parsing and improved code readability.
--
-- `main` branch (Neovim 0.12+): installs parsers and queries only; highlighting is
-- Neovim's own `vim.treesitter.start()`, enabled per FileType below. Building
-- parsers needs `tree-sitter` CLI >= 0.26.1 (brew install tree-sitter-cli) and a C compiler.

local parsers = {
  'lua',
  'go',
  'bash',
  'json',
  'dockerfile',
  'yaml',
  'make',
  'terraform',
  'markdown',
  'markdown_inline',
  'vim',
  'vimdoc',
}

return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false, -- does not support lazy-loading
  build = ':TSUpdate',
  config = function()
    require('nvim-treesitter').install(parsers)

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      callback = function(event)
        -- Fails quietly for filetypes without an installed parser.
        if pcall(vim.treesitter.start, event.buf) then
          vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
