-- Claude Code IDE integration: Neovim runs the same WebSocket server as the VS Code
-- extension, so Claude sees the current file, the selection and LSP diagnostics,
-- and proposed edits open as diffs here (:w accepts, :q rejects).
--
-- Claude itself runs in a tmux pane next to Neovim (provider = 'none'): start it in
-- the same directory with `claude --ide`, or run `/ide` in a session already open.

-- Focus the tmux pane running Claude in this window, after a send.
local function focus_claude_pane()
  if not vim.env.TMUX or not vim.env.TMUX_PANE then
    return
  end
  local panes = vim.fn.systemlist { 'tmux', 'list-panes', '-t', vim.env.TMUX_PANE, '-F', '#{pane_id} #{pane_tty}' }
  for _, line in ipairs(panes) do
    local id, tty = line:match '^(%S+) (%S+)$'
    if id and id ~= vim.env.TMUX_PANE then
      for _, comm in ipairs(vim.fn.systemlist { 'ps', '-o', 'comm=', '-t', tty }) do
        if vim.trim(comm) == 'claude' then
          vim.fn.system { 'tmux', 'select-pane', '-t', id }
          return
        end
      end
    end
  end
end

return {
  'coder/claudecode.nvim',
  -- Load at startup so the server is up (and the lock file in ~/.claude/ide exists)
  -- before Claude looks for an IDE.
  event = 'VeryLazy',
  cmd = {
    'ClaudeCodeAdd',
    'ClaudeCodeSend',
    'ClaudeCodeTreeAdd',
    'ClaudeCodeStatus',
    'ClaudeCodeStart',
    'ClaudeCodeStop',
    'ClaudeCodeDiffAccept',
    'ClaudeCodeDiffDeny',
    'ClaudeCodeCloseAllDiffs',
  },
  opts = {
    terminal = { provider = 'none' },
  },
  keys = {
    { '<leader>a', nil, desc = 'AI/Claude Code' },
    { '<leader>ab', '<cmd>ClaudeCodeAdd %<cr>', desc = 'Claude: add current buffer' },
    { '<leader>as', '<cmd>ClaudeCodeSend<cr>', mode = 'v', desc = 'Claude: send selection' },
    {
      '<leader>as',
      '<cmd>ClaudeCodeTreeAdd<cr>',
      desc = 'Claude: add file',
      ft = { 'neo-tree' },
    },
    { '<leader>aa', '<cmd>ClaudeCodeDiffAccept<cr>', desc = 'Claude: accept diff' },
    { '<leader>ad', '<cmd>ClaudeCodeDiffDeny<cr>', desc = 'Claude: deny diff' },
    { '<leader>ax', '<cmd>ClaudeCodeCloseAllDiffs<cr>', desc = 'Claude: close all diffs' },
    { '<leader>ai', '<cmd>ClaudeCodeStatus<cr>', desc = 'Claude: connection status' },
  },
  config = function(_, opts)
    require('claudecode').setup(opts)

    vim.api.nvim_create_autocmd('User', {
      pattern = 'ClaudeCodeSendComplete',
      group = vim.api.nvim_create_augroup('claudecode-tmux-focus', { clear = true }),
      callback = focus_claude_pane,
    })
  end,
}
