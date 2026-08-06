#!/bin/zsh

script_dir="$(cd "$(dirname "$0")" && pwd)"
source "$script_dir/.shell_choice.sh"

# packages.sh installs the visual-studio-code cask; this just makes sure
# the `code` CLI it ships with is on PATH.
if [ "$SHELL_CHOICE" = "fish" ]; then
	mkdir -p ~/.config/fish
	VSCODE_PATH_LINE='fish_add_path "/Applications/Visual Studio Code.app/Contents/Resources/app/bin"'
	SHELL_CONFIG=~/.config/fish/config.fish
else
	VSCODE_PATH_LINE='export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"'
	SHELL_CONFIG=~/.zprofile
fi

# terminal.sh sets the macOS login shell via chsh, but that only takes
# effect on a fresh login session, and VS Code's integrated terminal
# doesn't automatically pick up the new $SHELL until then. Set the
# default profile explicitly so it's correct immediately.
if [ "$SHELL_CHOICE" = "fish" ]; then
	SHELL_BIN="$(command -v fish 2>/dev/null)"
	if [ -z "$SHELL_BIN" ]; then
		for candidate in /opt/homebrew/bin/fish /usr/local/bin/fish; do
			if [ -x "$candidate" ]; then
				SHELL_BIN="$candidate"
				break
			fi
		done
	fi
else
	SHELL_BIN="$(command -v zsh 2>/dev/null)"
	if [ -z "$SHELL_BIN" ]; then
		for candidate in /bin/zsh /opt/homebrew/bin/zsh /usr/local/bin/zsh; do
			if [ -x "$candidate" ]; then
				SHELL_BIN="$candidate"
				break
			fi
		done
	fi
fi
TERMINAL_PROFILE_SETTINGS="\"terminal.integrated.defaultProfile.osx\": \"${SHELL_CHOICE}\",
	\"terminal.integrated.profiles.osx\": {
		\"${SHELL_CHOICE}\": { \"path\": \"${SHELL_BIN}\" }
	},"

if ! grep -qxF "$VSCODE_PATH_LINE" "$SHELL_CONFIG" 2>/dev/null; then
	cat <<EOF >>"$SHELL_CONFIG"
# Add Visual Studio Code (code)
$VSCODE_PATH_LINE
EOF
fi

echo -n 'Do you want to setup visual studio code config [y/n]: '
read vflag

if [ "y" = "$vflag" ] || [ "Y" = "$vflag" ]; then
  brew install visual-studio-code

  SETTINGS_PATH="$HOME/Library/Application Support/Code/User/settings.json"
	SETTINGS_PATH="$HOME/Library/Application Support/Code/User/settings.json"

  # Write custom theme JSON config to settings.json
  cat >"$SETTINGS_PATH" <<EOF
	{
	"workbench.colorTheme": "Ryuu Blaze",
	"editor.fontSize": 13,
	"terminal.integrated.fontSize": 12,
	$TERMINAL_PROFILE_SETTINGS
	"editor.formatOnSave": true,
	"editor.formatOnSaveMode": "file",
	"files.autoSave": "afterDelay",
	"files.autoSaveDelay": 2000,
	"workbench.colorCustomizations": {
		"editor.background": "#171717",
		"editor.foreground": "#ebdbb2",
		"editor.lineHighlightBackground": "#32302f",
		"editor.selectionBackground": "#504945",
		"editorCursor.foreground": "#fabd2f",
		"editor.inactiveSelectionBackground": "#1d2021",
		"editorIndentGuide.background": "#504945",
		"editorIndentGuide.activeBackground": "#fabd2f",
		"sideBar.background": "#171717",
		"sideBar.foreground": "#ebdbb2",
		"statusBar.background": "#121212",
		"statusBar.foreground": "#ebdbb2",
		"activityBar.background": "#171717",
		"activityBar.foreground": "#ebdbb2",
		"titleBar.activeBackground": "#1a1a1a",
		"titleBar.activeForeground": "#ebdbb2",
		"tab.activeBackground": "#171717",
		"tab.inactiveBackground": "#1d2021",
		"tab.activeForeground": "#ebdbb2",
		"tab.inactiveForeground": "#7c6f64"
	},
	"editor.tokenColorCustomizations": {
		"textMateRules": [
		{
			"scope": ["comment", "punctuation.definition.comment", "string.comment"],
			"settings": { "foreground": "#928374", "fontStyle": "italic" }
		},
		{
			"scope": ["keyword", "storage.type", "storage.modifier"],
			"settings": { "foreground": "#df4934", "fontStyle": "bold" }
		},
		{
			"scope": ["constant", "variable.language", "entity.name.constant"],
			"settings": { "foreground": "#fb4934" }
		},
		{
			"scope": ["string", "entity.name.tag", "markup.changed"],
			"settings": { "foreground": "#b8bb26" }
		},
		{
			"scope": ["support.function", "keyword.operator"],
			"settings": { "foreground": "#fe8019" }
		},
		{
			"scope": ["variable", "parameter", "entity.name.variable"],
			"settings": { "foreground": "#ebdbb2" }
		},
		{
			"scope": ["invalid", "invalid.illegal"],
			"settings": { "foreground": "#fb4934", "fontStyle": "underline" }
		}
		]
	},
	"[shellscript]": {
			"editor.defaultFormatter": "mkhl.shfmt",
			"editor.formatOnSave": true,
			"editor.tabSize": 4
	}
	}
EOF

	# make sure `code` is on PATH for this process, regardless of shell choice
	export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"

	# install extensions
	code --install-extension mkhl.shfmt
	code --install-extension esbenp.prettier-vscode
	code --install-extension redhat.vscode-yaml
	code --install-extension nefrob.vscode-just-syntax
	code --install-extension OpenTofu.vscode-opentofu
	code --install-extension ms-kubernetes-tools.vscode-kubernetes-tools
	code --install-extension jdinhlife.gruvbox
	code --install-extension golang.go
	echo "VS Code settings.json updated."

fi
