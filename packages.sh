#! /bin/zsh

set -uo pipefail

script_dir="$(cd "$(dirname "$0")" && pwd)"
source "$script_dir/.shell_choice.sh"

# packages to be installed
PACKAGES=(
	git
	gh
	shfmt
	fzf

	# devops
	just
	kind
	podman
	opentofu
	terragrunt
	helm
	kubectl
	argocd
	hey
	
	# includes ctx and ns
	kubectx
)

brew tap hashicorp/tap
brew install hashicorp/tap/terraform

if [ "$SHELL_CHOICE" = "fish" ]; then
	PACKAGES+=(fish)
fi

# casks to be installed
CASKS=(
	visual-studio-code
	google-cloud-sdk
	zed
)

FAILED=()

for package in "${PACKAGES[@]}"; do
	formula_name="${package##*/}"
	if brew list --formula "$formula_name" &>/dev/null; then
		echo "✅ ${formula_name} already installed."
		continue
	fi
	echo "🔸 installing ${package}..."
	if ! brew install "$package"; then
		echo "⚠️  failed to install ${package}"
		FAILED+=("$package")
	fi
done

for cask in "${CASKS[@]}"; do
	if brew list --cask "$cask" &>/dev/null; then
		echo "✅ ${cask} already installed."
		continue
	fi
	echo "🔹 installing ${cask}..."
	if ! brew install --cask "$cask"; then
		echo "⚠️  failed to install ${cask}"
		FAILED+=("$cask")
	fi
done

echo "🧹 cleaning up homebrew..."
brew cleanup

if [ ${#FAILED[@]} -gt 0 ]; then
	echo "⚠️  some installs failed:"
	printf '  - %s\n' "${FAILED[@]}"
	exit 1
fi

echo "✅ all packages installed successfully."
