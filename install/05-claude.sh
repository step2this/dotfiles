#!/usr/bin/env bash
# Install Claude Code CLI

set -e

echo "Installing Claude Code CLI..."

# Check if Claude Code is already installed
if command -v claude &> /dev/null; then
    echo "Claude Code already installed: $(claude --version)"
    read -p "Reinstall/update? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 0
    fi
fi

# Install Claude Code
echo "Installing Claude Code via npm..."
npm install -g @anthropic-ai/claude-code

echo "Claude Code installed successfully: $(claude --version)"
echo ""
echo "Next steps:"
echo "  1. Run 'claude' to authenticate and set up"
echo "  2. Configure permissions in ~/.claude.json"
echo ""
