#!/bin/bash
# Install Claude Code Academic & Shipping Skills

set -e

REPO_DIR="$HOME/.claude-code-skills"
CMD_DIR="$HOME/.claude/commands"

echo "Installing Claude Code Skills..."

# Clone or update repo
if [ -d "$REPO_DIR" ]; then
  echo "Updating existing installation..."
  cd "$REPO_DIR" && git pull
else
  echo "Cloning repository..."
  git clone https://github.com/zzhiyuann/claude-code-skills.git "$REPO_DIR"
fi

# Create commands directory if needed
mkdir -p "$CMD_DIR"

# Symlink commands
for cmd in write-paper review-panel shipit; do
  ln -sf "$REPO_DIR/commands/$cmd.md" "$CMD_DIR/$cmd.md"
  echo "  Installed /$cmd"
done

echo ""
echo "Done! Restart Claude Code and type / to see your new commands."
