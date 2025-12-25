#!/usr/bin/env bash
#
# Dotfiles setup script
# Quickly set up a new development environment
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
print_header() {
    echo -e "\n${BLUE}==>${NC} ${1}"
}

print_success() {
    echo -e "${GREEN}✓${NC} ${1}"
}

print_error() {
    echo -e "${RED}✗${NC} ${1}"
}

print_warning() {
    echo -e "${YELLOW}!${NC} ${1}"
}

# Get the dotfiles directory
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

print_header "Dotfiles Setup"
echo "Installing dotfiles from: $DOTFILES_DIR"

# Check if running on Ubuntu/Debian
if [[ ! -f /etc/os-release ]] || ! grep -q "ubuntu\|debian" /etc/os-release; then
    print_warning "This script is designed for Ubuntu/Debian. Continue anyway? (y/n)"
    read -r response
    if [[ ! "$response" =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Ask which components to install
print_header "Select components to install:"
echo "1) All (recommended for new boxes)"
echo "2) System packages only"
echo "3) Zsh + Oh My Zsh"
echo "4) Neovim"
echo "5) Node.js + pnpm"
echo "6) Claude Code"
echo "7) Custom selection"
read -p "Choice [1-7]: " choice

install_all=false
install_system=false
install_zsh=false
install_nvim=false
install_nodejs=false
install_claude=false

case $choice in
    1)
        install_all=true
        ;;
    2)
        install_system=true
        ;;
    3)
        install_zsh=true
        ;;
    4)
        install_nvim=true
        ;;
    5)
        install_nodejs=true
        ;;
    6)
        install_claude=true
        ;;
    7)
        read -p "Install system packages? (y/n) " -n 1 -r && echo
        [[ $REPLY =~ ^[Yy]$ ]] && install_system=true

        read -p "Install Zsh + Oh My Zsh? (y/n) " -n 1 -r && echo
        [[ $REPLY =~ ^[Yy]$ ]] && install_zsh=true

        read -p "Install Neovim? (y/n) " -n 1 -r && echo
        [[ $REPLY =~ ^[Yy]$ ]] && install_nvim=true

        read -p "Install Node.js + pnpm? (y/n) " -n 1 -r && echo
        [[ $REPLY =~ ^[Yy]$ ]] && install_nodejs=true

        read -p "Install Claude Code? (y/n) " -n 1 -r && echo
        [[ $REPLY =~ ^[Yy]$ ]] && install_claude=true
        ;;
    *)
        print_error "Invalid choice"
        exit 1
        ;;
esac

# Run install scripts
if [ "$install_all" = true ] || [ "$install_system" = true ]; then
    print_header "Installing system packages..."
    bash "$DOTFILES_DIR/install/01-system.sh"
    print_success "System packages installed"
fi

if [ "$install_all" = true ] || [ "$install_zsh" = true ]; then
    print_header "Installing Zsh and Oh My Zsh..."
    bash "$DOTFILES_DIR/install/02-zsh.sh"
    print_success "Zsh installed"
fi

if [ "$install_all" = true ] || [ "$install_nvim" = true ]; then
    print_header "Installing Neovim..."
    bash "$DOTFILES_DIR/install/03-nvim.sh"
    print_success "Neovim installed"
fi

if [ "$install_all" = true ] || [ "$install_nodejs" = true ]; then
    print_header "Installing Node.js and pnpm..."
    bash "$DOTFILES_DIR/install/04-nodejs.sh"
    print_success "Node.js and pnpm installed"
fi

if [ "$install_all" = true ] || [ "$install_claude" = true ]; then
    print_header "Installing Claude Code..."
    bash "$DOTFILES_DIR/install/05-claude.sh"
    print_success "Claude Code installed"
fi

# Link dotfiles
print_header "Linking dotfiles..."

# Backup existing files
backup_file() {
    if [ -f "$1" ] || [ -d "$1" ]; then
        print_warning "Backing up existing $1 to $1.backup"
        mv "$1" "$1.backup"
    fi
}

# Link Zsh config
if [ "$install_all" = true ] || [ "$install_zsh" = true ]; then
    backup_file "$HOME/.zshrc"
    backup_file "$HOME/.p10k.zsh"
    ln -sf "$DOTFILES_DIR/config/.zshrc" "$HOME/.zshrc"
    ln -sf "$DOTFILES_DIR/config/.p10k.zsh" "$HOME/.p10k.zsh"
    print_success "Zsh config linked"
fi

# Link tmux config
backup_file "$HOME/.tmux.conf"
ln -sf "$DOTFILES_DIR/config/.tmux.conf" "$HOME/.tmux.conf"
print_success "Tmux config linked"

# Link Neovim config
if [ "$install_all" = true ] || [ "$install_nvim" = true ]; then
    backup_file "$HOME/.config/nvim"
    ln -sf "$DOTFILES_DIR/config/nvim" "$HOME/.config/nvim"
    print_success "Neovim config linked"
fi

# Link Claude Code config
if [ "$install_all" = true ] || [ "$install_claude" = true ]; then
    backup_file "$HOME/.claude.json"
    ln -sf "$DOTFILES_DIR/config/.claude.json" "$HOME/.claude.json"
    print_success "Claude Code config linked"
fi

print_header "Setup complete!"
echo ""
print_success "Dotfiles installed successfully"
echo ""
echo "Next steps:"
echo "  1. Restart your terminal or run: source ~/.zshrc"
echo "  2. If you installed Zsh, set it as default: chsh -s \$(which zsh)"
echo "  3. Start Neovim and let plugins install: nvim"
echo "  4. Configure Powerlevel10k theme: p10k configure"
echo ""
echo "For the best development experience, use tmux:"
echo "  tmux new-session -s dev"
echo "  # Split with Ctrl+b %, then run nvim in left pane and claude in right"
echo ""
print_success "Happy coding!"
