return {
  {
    dir = vim.fn.stdpath 'config' .. '/lua/custom/claude-code',
    name = 'claude-code-integration',
    lazy = false,
    config = function()
      local claude = require 'custom.claude-code.init'
      claude.setup()
    end,
  },
}
