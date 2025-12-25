# Dotfiles

My personal dotfiles for quickly setting up a new development environment.

## What's Included

- 🐚 **Zsh** with Oh My Zsh and Powerlevel10k theme
- 🖥️ **Tmux** configuration
- ⚡ **Neovim** with custom LSP setup and Claude Code integration
- 🤖 **Claude Code** settings and permissions

## Quick Setup

Run this one-liner to set up a new box:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/<your-username>/dotfiles/main/setup.sh)
```

Or manually:

```bash
git clone https://github.com/<your-username>/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh
```

## What Gets Installed

### Core Tools
- Git
- Zsh + Oh My Zsh
- Tmux
- Neovim (latest stable)
- Node.js (via nvm)
- pnpm

### Neovim Features
- VS Code-like file tree (nvim-tree)
- Claude Code integration for AI assistance
- Full TypeScript/JavaScript/React LSP support
- Auto-formatting with Prettier
- Fuzzy finding with Telescope
- TreeSitter syntax highlighting

### Optional Tools
- Claude Code CLI
- Ripgrep (for fast searching)
- fd-find (for fast file finding)

## File Structure

```
dotfiles/
├── setup.sh              # Main setup script
├── install/
│   ├── 01-system.sh     # System packages
│   ├── 02-zsh.sh        # Zsh and Oh My Zsh
│   ├── 03-nvim.sh       # Neovim setup
│   ├── 04-nodejs.sh     # Node.js and pnpm
│   └── 05-claude.sh     # Claude Code setup
├── config/
│   ├── .zshrc           # Zsh configuration
│   ├── .p10k.zsh        # Powerlevel10k theme
│   ├── .tmux.conf       # Tmux configuration
│   ├── .claude.json     # Claude Code settings
│   └── nvim/            # Complete Neovim config
└── README.md            # This file
```

## Manual Installation

If you prefer to install components individually:

### 1. System Packages
```bash
./install/01-system.sh
```

### 2. Zsh and Oh My Zsh
```bash
./install/02-zsh.sh
```

### 3. Neovim
```bash
./install/03-nvim.sh
```

### 4. Node.js and pnpm
```bash
./install/04-nodejs.sh
```

### 5. Claude Code
```bash
./install/05-claude.sh
```

## Customization

### Zsh Theme
The Powerlevel10k theme can be reconfigured:
```bash
p10k configure
```

### Neovim
See `config/nvim/README.md` for detailed Neovim customization options.

### Claude Code Permissions
Edit `config/.claude.json` to modify allowed tools and bash commands.

## Updating Dotfiles

To save your current configuration:

```bash
cd ~/dotfiles
./update.sh
git add .
git commit -m "Update dotfiles"
git push
```

## Tmux Cheat Sheet

| Command | Description |
|---------|-------------|
| `Ctrl+b %` | Split vertically |
| `Ctrl+b "` | Split horizontally |
| `Ctrl+b arrow` | Navigate panes |
| `Ctrl+b c` | Create new window |
| `Ctrl+b n/p` | Next/previous window |
| `Ctrl+b d` | Detach session |
| `tmux attach` | Reattach to session |

## Best Practice: Development Workflow

1. **Start tmux session:**
   ```bash
   tmux new-session -s dev
   ```

2. **Split for nvim + Claude:**
   ```bash
   # In tmux
   Ctrl+b %  # Split vertically
   ```

3. **Left pane: nvim, Right pane: claude:**
   ```bash
   # Left pane
   nvim

   # Right pane (Ctrl+b arrow to switch)
   claude
   ```

4. **Switch between panes:**
   ```bash
   Ctrl+b arrow keys
   ```

## Troubleshooting

### Zsh not default shell
```bash
chsh -s $(which zsh)
```

### Neovim plugins not installing
```bash
nvim
:Lazy sync
```

### Claude Code permissions
Check `~/.claude.json` and ensure allowed tools are configured.

### Node.js not found
```bash
source ~/.zshrc
nvm install --lts
```

## Credits

- [Oh My Zsh](https://ohmyz.sh/)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)
- [tmux](https://github.com/tmux/tmux)
- [Claude Code](https://claude.com/claude-code)
