#!/usr/bin/env bash
#
# Update dotfiles from current system
#

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Updating dotfiles from current system..."

# Copy config files
cp ~/.zshrc "$DOTFILES_DIR/config/.zshrc"
cp ~/.p10k.zsh "$DOTFILES_DIR/config/.p10k.zsh"
cp ~/.tmux.conf "$DOTFILES_DIR/config/.tmux.conf"
cp ~/.claude.json "$DOTFILES_DIR/config/.claude.json"

# Sync nvim config
rsync -av --delete ~/.config/nvim/ "$DOTFILES_DIR/config/nvim/"

echo "✓ Dotfiles updated successfully"
echo ""
echo "Next steps:"
echo "  cd $DOTFILES_DIR"
echo "  git add ."
echo "  git commit -m 'Update dotfiles'"
echo "  git push"
