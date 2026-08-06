#!/bin/zsh
# Symlinks dotfiles from this repo into $HOME so future edits here stay in
# sync, and makes sure the chosen shell actually sources .aliases.

script_dir="$(cd "$(dirname "$0")" && pwd)"
source "$script_dir/.shell_choice.sh"

echo "🔗 linking dotfiles..."
ln -sf "$script_dir/.aliases" ~/.aliases
ln -sf "$script_dir/.hushlogin" ~/.hushlogin

if [ "$SHELL_CHOICE" = "fish" ]; then
	mkdir -p ~/.config/fish/functions
	SHELL_CONFIG=~/.config/fish/config.fish
	GREETING_LINE='set -g fish_greeting'
	grep -qxF "$GREETING_LINE" "$SHELL_CONFIG" 2>/dev/null || echo "$GREETING_LINE" >>"$SHELL_CONFIG"
	ln -sf "$script_dir/fish_prompt.fish" ~/.config/fish/functions/fish_prompt.fish
else
	SHELL_CONFIG=~/.zshrc
fi

ALIASES_LINE='source ~/.aliases'
grep -qxF "$ALIASES_LINE" "$SHELL_CONFIG" 2>/dev/null || echo "$ALIASES_LINE" >>"$SHELL_CONFIG"
