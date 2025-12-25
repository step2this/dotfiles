return {
  'nvim-tree/nvim-tree.lua',
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  config = function()
    -- disable netrw at the very start (required by nvim-tree)
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1

    require('nvim-tree').setup {
      view = {
        width = 30,
        side = 'left',
      },
      renderer = {
        group_empty = true,
        icons = {
          glyphs = {
            default = '',
            symlink = '',
            folder = {
              default = '',
              open = '',
              empty = '',
              empty_open = '',
              symlink = '',
            },
            git = {
              unstaged = '✗',
              staged = '✓',
              unmerged = '',
              renamed = '➜',
              untracked = '★',
              deleted = '',
              ignored = '◌',
            },
          },
        },
      },
      filters = {
        dotfiles = false,
      },
      actions = {
        open_file = {
          quit_on_open = false,
        },
      },
      git = {
        enable = true,
        ignore = false,
      },
    }

    -- Keymap to toggle nvim-tree
    vim.keymap.set('n', '<leader>e', '<cmd>NvimTreeToggle<CR>', { desc = 'Toggle file [E]xplorer' })
    vim.keymap.set('n', '<leader>tf', '<cmd>NvimTreeFindFile<CR>', { desc = '[T]oggle [F]ind file in tree' })

    -- Auto-open on startup
    vim.api.nvim_create_autocmd('VimEnter', {
      callback = function()
        require('nvim-tree.api').tree.open()
      end,
    })
  end,
}
