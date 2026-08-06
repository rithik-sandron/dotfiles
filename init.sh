#! /bin/zsh

# get current username of the mac
username=$(id -un)

script_dir="$(cd "$(dirname "$0")" && pwd)"
source "$script_dir/.shell_choice.sh"
echo "👉 setting things up for ${SHELL_CHOICE}."

chmod u+x *.sh

./xcode.sh
./dotfiles.sh
source "$script_dir/homebrew.sh"
./packages.sh
./terminal.sh
./vscode.sh

# Show filename extensions by default
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

echo "✅ "$username"'s mac setup completed!"
