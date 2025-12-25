#!/usr/bin/env bash
# Install system packages

set -e

echo "Installing system packages..."

# Update package lists
sudo apt-get update

# Install essential build tools
sudo apt-get install -y \
    build-essential \
    git \
    curl \
    wget \
    unzip \
    software-properties-common

# Install search tools
sudo apt-get install -y \
    ripgrep \
    fd-find

# Install tmux
sudo apt-get install -y tmux

# Install clipboard tools
sudo apt-get install -y xclip xsel

# Clean up
sudo apt-get autoremove -y
sudo apt-get clean

echo "System packages installed successfully"
