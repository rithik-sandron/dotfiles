#!/bin/zsh
# Resolves $SHELL_CHOICE to "zsh" or "fish", prompting once if it isn't
# already set. init.sh sources this and exports the answer so packages.sh
# and terminal.sh (run as child processes) reuse it instead of asking again.
# Running either of those scripts standalone still prompts on its own.

if [ -z "${SHELL_CHOICE:-}" ]; then
	while true; do
		echo -n "Which shell do you want to use? [zsh/fish]: "
		read -r choice
		case "$choice" in
		zsh | Zsh | ZSH)
			SHELL_CHOICE="zsh"
			break
			;;
		fish | Fish | FISH)
			SHELL_CHOICE="fish"
			break
			;;
		*)
			echo "please answer 'zsh' or 'fish'."
			;;
		esac
	done
fi

export SHELL_CHOICE
