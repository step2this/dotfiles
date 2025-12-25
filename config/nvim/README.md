# Neovim Configuration

My personal Neovim configuration based on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) with custom enhancements.

## Features

- 🌳 **VS Code-like File Tree** - nvim-tree with auto-open on startup
- 🤖 **Claude Code Integration** - Direct AI assistance from within nvim
- 💻 **Full LSP Support** - TypeScript, JavaScript, React, Lua with auto-completion
- 🎨 **Syntax Highlighting** - TreeSitter for JS/TS/TSX/JSON/CSS
- ✨ **Auto-formatting** - Prettier/Prettierd for web development
- 🔍 **Fuzzy Finding** - Telescope for files, text, and LSP symbols

## Custom Commands

### Claude Code Integration

| Command | Keybinding | Description |
|---------|-----------|-------------|
| `:Claude {question}` | - | Ask Claude a basic question |
| `:ClaudeContext {question}` | `<leader>cc` | Ask Claude with full file and line context |
| `:ClaudeFixDiagnostics` | `<leader>cf` | Fix lint warning/error at cursor |
| `:ClaudeVisualSelect {question}` | `<leader>cc` (visual) | Ask Claude about selected text |

**Features:**
- Progress indicator with real-time updates
- Automatic file refresh when closing modal
- Context includes file path, line number, and diagnostics
- Close with `q` or `Esc`

### File Explorer (nvim-tree)

| Keybinding | Description |
|-----------|-------------|
| `<leader>e` | Toggle file explorer |
| `<leader>tf` | Find current file in tree |

**Inside nvim-tree:**
- `a` - Create new file/directory
- `d` - Delete file/directory
- `r` - Rename file/directory
- `x` - Cut (mark for move)
- `p` - Paste
- `y` - Copy file/directory
- `R` - Refresh tree
- `?` - Help menu with all keybindings

### LSP Commands

All LSP keybindings use the `gr` prefix (go to reference):

| Keybinding | Description |
|-----------|-------------|
| `grd` | Go to definition |
| `grD` | Go to declaration |
| `grr` | Find references (Telescope) |
| `gri` | Go to implementation |
| `grt` | Go to type definition |
| `grn` | Rename symbol |
| `gra` | Code action |
| `gO` | Document symbols (Telescope) |
| `gW` | Workspace symbols (Telescope) |
| `<leader>th` | Toggle inlay hints |

### Formatting

| Keybinding | Description |
|-----------|-------------|
| `<leader>f` | Format current buffer |

**Auto-formatting on save** for:
- JavaScript, TypeScript, JSX, TSX
- JSON, CSS, HTML

### Telescope (Fuzzy Finder)

| Keybinding | Description |
|-----------|-------------|
| `<leader>sf` | Search files |
| `<leader>sg` | Search by grep (live grep) |
| `<leader>sw` | Search current word |
| `<leader>sd` | Search diagnostics |
| `<leader>sr` | Resume last search |
| `<leader>s.` | Search recent files |
| `<leader>sh` | Search help |
| `<leader>sk` | Search keymaps |
| `<leader>sn` | Search Neovim config files |
| `<leader>/` | Fuzzy search in current buffer |
| `<leader><leader>` | Find existing buffers |

### Other Useful Commands

| Keybinding | Description |
|-----------|-------------|
| `<Esc>` | Clear search highlights |
| `<leader>q` | Open diagnostic quickfix list |
| `<C-h/j/k/l>` | Navigate between windows |

## Installed Language Servers

- **ts_ls** - TypeScript/JavaScript/React
- **eslint** - JavaScript/TypeScript linting
- **lua_ls** - Lua (for nvim config)

## Installed Formatters

- **prettierd** - Fast Prettier daemon
- **prettier** - Fallback formatter
- **stylua** - Lua code formatter

## File Structure

```
~/.config/nvim/
├── init.lua                              # Main config file
├── lua/
│   └── custom/
│       ├── plugins/
│       │   ├── nvim-tree.lua            # File explorer config
│       │   └── claude-integration.lua   # Claude Code plugin loader
│       └── claude-code/
│           ├── init.lua                 # Claude integration setup
│           ├── utils.lua                # Utility functions
│           └── commands.lua             # Claude commands
└── README.md                            # This file
```

## Setup

### Prerequisites

- Neovim >= 0.10
- Node.js >= 20
- pnpm >= 9
- Git
- [Claude Code CLI](https://claude.com/claude-code)
- A Nerd Font (optional, for icons)

### Installation

1. Clone this config:
```bash
git clone <your-repo> ~/.config/nvim
```

2. Start Neovim:
```bash
nvim
```

3. Lazy.nvim will automatically install all plugins

4. Install language servers:
```bash
:Mason
```

5. Enable Nerd Font icons (optional):
Edit `~/.config/nvim/init.lua` line 94:
```lua
vim.g.have_nerd_font = true
```

## Customization

### Add New Language Server

Edit `init.lua` around line 687:

```lua
local servers = {
  -- Add your server here
  pyright = {},  -- Example: Python LSP

  -- Existing servers...
  ts_ls = { ... },
}
```

### Add New Formatter

Edit `init.lua` around line 810:

```lua
formatters_by_ft = {
  python = { 'black' },  -- Example: Python formatter

  -- Existing formatters...
  javascript = { 'prettierd', 'prettier', stop_after_first = true },
}
```

Then add the formatter to `ensure_installed` around line 753:

```lua
vim.list_extend(ensure_installed, {
  'stylua',
  'prettierd',
  'prettier',
  'black',  -- Add your new formatter
})
```

### Modify Claude Code Keybindings

Edit `lua/custom/claude-code/init.lua` around line 27:

```lua
-- Change keybindings here
vim.keymap.set('n', '<leader>ai', function()
  vim.cmd 'ClaudeContext'
end, vim.tbl_extend('force', opts, { desc = 'AI assistance' }))
```

## Troubleshooting

### LSP Not Working

1. Check if language server is installed:
```vim
:Mason
```

2. Restart LSP:
```vim
:LspRestart
```

3. Check LSP status:
```vim
:LspInfo
```

### ESLint Errors

If you see missing plugin errors, install peer dependencies:
```bash
cd /path/to/your/project
pnpm add -D eslint-plugin-react-hooks eslint-plugin-react eslint-plugin-jsx-a11y eslint-plugin-import @next/eslint-plugin-next
```

### Claude Code Not Working

1. Verify Claude Code is installed:
```bash
claude --version
```

2. Check permissions in Claude Code settings

3. Reload nvim config:
```vim
:source ~/.config/nvim/init.lua
```

## Best Practices

### Using Claude Code Integration

1. **For quick fixes**: Position cursor on error → `<leader>cf`
2. **For explanations**: `<leader>cc` → Ask your question
3. **For code review**: Select code (visual mode) → `<leader>cc` → "Review this code"

### Using tmux with Claude Code

For the best experience, use tmux with split panes:

```bash
# Create new session
tmux new-session -s dev

# Split vertically (nvim left, claude right)
tmux split-window -h

# In left pane
nvim

# In right pane
claude
```

Switch between panes with `Ctrl+b` then arrow keys.

## Credits

- Base configuration: [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)
- File explorer: [nvim-tree](https://github.com/nvim-tree/nvim-tree.lua)
- LSP: [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)
- Fuzzy finder: [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)
- Syntax highlighting: [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
- AI integration: [Claude Code](https://claude.com/claude-code)
