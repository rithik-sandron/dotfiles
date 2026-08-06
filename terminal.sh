#!/bin/zsh

set -uo pipefail

script_dir="$(cd "$(dirname "$0")" && pwd)"
source "$script_dir/.shell_choice.sh"

if [ "$SHELL_CHOICE" = "fish" ]; then
	TARGET_PATH="$(command -v fish 2>/dev/null)"
	[ -z "$TARGET_PATH" ] && [ -x /opt/homebrew/bin/fish ] && TARGET_PATH="/opt/homebrew/bin/fish"
	ICON="🐟"
else
	TARGET_PATH="$(command -v zsh 2>/dev/null)"
	[ -z "$TARGET_PATH" ] && [ -x /opt/homebrew/bin/zsh ] && TARGET_PATH="/opt/homebrew/bin/zsh"
	[ -z "$TARGET_PATH" ] && [ -x /bin/zsh ] && TARGET_PATH="/bin/zsh"
	ICON="🐚"
fi

if [ -z "$TARGET_PATH" ]; then
	echo "❌ ${SHELL_CHOICE} is not installed."
	exit 1
fi

if ! grep -qxF "$TARGET_PATH" /etc/shells 2>/dev/null; then
	echo "${ICON} adding ${TARGET_PATH} to /etc/shells..."
	echo "$TARGET_PATH" | sudo tee -a /etc/shells >/dev/null
fi

if [ "$SHELL" = "$TARGET_PATH" ]; then
	echo "✅ ${SHELL_CHOICE} is already the default shell."
else
	echo "${ICON} setting ${SHELL_CHOICE} as the default shell..."
	if chsh -s "$TARGET_PATH"; then
		echo "✅ default shell set to ${SHELL_CHOICE} (takes effect on next login)."
	else
		echo "❌ failed to set ${SHELL_CHOICE} as the default shell."
		exit 1
	fi
fi
