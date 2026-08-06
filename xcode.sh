#!/bin/zsh
# Installs Xcode Command Line Tools if missing, and waits for the
# installer to finish before returning (brew needs these present).

echo "🕘 checking xcode command line tools..."
if ! xcode-select -p &>/dev/null; then
	echo "🕘 installing xcode command line tools, please complete the prompted installation..."
	xcode-select --install
	until xcode-select -p &>/dev/null; do
		sleep 5
	done
fi
echo "✅ xcode command line tools ready."
