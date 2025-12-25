#!/usr/bin/env bash
# Install Neovim

set -e

echo "Installing Neovim..."

# Add Neovim PPA for latest stable
sudo add-apt-repository -y ppa:neovim-ppa/unstable
sudo apt-get update

# Install Neovim
sudo apt-get install -y neovim

# Install language servers will be handled by Mason in Neovim
echo "Neovim installed successfully"
echo "Language servers will be auto-installed by Mason when you first run nvim"
