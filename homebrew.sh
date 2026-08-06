#!/bin/zsh
# Bootstraps Homebrew and persists its shellenv into the chosen shell's
# config. Meant to be `source`d (by init.sh) rather than executed, so the
# PATH/env it sets up reaches every script run afterwards in the same
# process tree.

BREW_PREFIX="/opt/homebrew"

if ! command -v brew &>/dev/null; then
	echo "🍺 installing homebrew..."
	if ! /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; then
		echo "❌ homebrew install failed, aborting."
		exit 1
	fi
else
	echo "✅ homebrew already installed."
fi

# Always make sure the shellenv is persisted, even when brew was already
# installed (e.g. fish was just added and never got this line).
if [ "$SHELL_CHOICE" = "fish" ]; then
	mkdir -p ~/.config/fish
	BREW_SHELLENV="eval (${BREW_PREFIX}/bin/brew shellenv fish)"
	grep -qxF "$BREW_SHELLENV" ~/.config/fish/config.fish 2>/dev/null || echo "$BREW_SHELLENV" >>~/.config/fish/config.fish
else
	BREW_SHELLENV="eval \"\$(${BREW_PREFIX}/bin/brew shellenv)\""
	grep -qxF "$BREW_SHELLENV" ~/.zprofile 2>/dev/null || echo "$BREW_SHELLENV" >>~/.zprofile
fi

eval "$(${BREW_PREFIX}/bin/brew shellenv)"

echo "🚫 disabling homebrew analytics..."
brew analytics off

echo "🔄 updating homebrew..."
brew update
