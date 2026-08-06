#!/bin/zsh

set -uo pipefail

script_dir="$(cd "$(dirname "$0")" && pwd)"
source "$script_dir/.shell_choice.sh"

# PATH may not include brew's bin yet (this runs as a non-login script),
# so fall back to the well-known install locations for both Apple Silicon
# and Intel Macs.
if [ "$SHELL_CHOICE" = "fish" ]; then
	TARGET_PATH="$(command -v fish 2>/dev/null)"
	if [ -z "$TARGET_PATH" ]; then
		for candidate in /opt/homebrew/bin/fish /usr/local/bin/fish; do
			if [ -x "$candidate" ]; then
				TARGET_PATH="$candidate"
				break
			fi
		done
	fi
	ICON="🐟"
else
	TARGET_PATH="$(command -v zsh 2>/dev/null)"
	if [ -z "$TARGET_PATH" ]; then
		for candidate in /bin/zsh /opt/homebrew/bin/zsh /usr/local/bin/zsh; do
			if [ -x "$candidate" ]; then
				TARGET_PATH="$candidate"
				break
			fi
		done
	fi
	ICON="🐚"
fi

if [ -z "$TARGET_PATH" ]; then
	echo "❌ ${SHELL_CHOICE} is not installed, run packages.sh first."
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
	chsh -s "$TARGET_PATH"
	echo "✅ default shell set to ${SHELL_CHOICE} (takes effect on next login)."
fi
