local M = {}
local utils = require('custom.claude-code.utils')
local commands = require('custom.claude-code.commands')

function M.setup()
  -- Create custom commands
  vim.api.nvim_create_user_command('Claude', function(opts)
    commands.ask_claude(opts.args)
  end, { nargs = '?' })

  vim.api.nvim_create_user_command('ClaudeContext', function(opts)
    commands.ask_claude_with_context(opts.args)
  end, { nargs = '?' })

  vim.api.nvim_create_user_command('ClaudeFixDiagnostics', function(opts)
    commands.fix_diagnostics(opts.args)
  end, { nargs = '?' })

  vim.api.nvim_create_user_command('ClaudeVisualSelect', function(opts)
    commands.ask_claude_visual(opts.args)
  end, { nargs = '?', range = true })

  -- Set up keybindings
  local opts = { noremap = true, silent = true }
  vim.keymap.set('n', '<leader>cc', function()
    vim.cmd 'ClaudeContext'
  end, vim.tbl_extend('force', opts, { desc = 'Ask Claude with context' }))

  vim.keymap.set('n', '<leader>cf', function()
    vim.cmd 'ClaudeFixDiagnostics'
  end, vim.tbl_extend('force', opts, { desc = 'Fix diagnostics with Claude' }))

  vim.keymap.set('v', '<leader>cc', function()
    vim.cmd "'<,'>ClaudeVisualSelect"
  end, vim.tbl_extend('force', opts, { desc = 'Ask Claude about selection' }))

  vim.notify('Claude Code integration loaded. Use :Claude, :ClaudeContext, :ClaudeFixDiagnostics', vim.log.levels.INFO)
end

return M
