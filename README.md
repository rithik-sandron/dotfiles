# My 🖥️ Mac Setup Automation and Dotfiles 🚀

## If you wish to use it, follow these steps:

1. Run `./init.sh` ⚙️  
2. Pick `zsh` or `fish` when prompted 🐚🐟

## This will:

- Install Xcode Command Line Tools, Homebrew, IDEs & other necessary packages 📦  
- Set your chosen shell as the default and wire up its config 🐚🐟  
- Add useful aliases for generic terminal commands ⌨️  
- Disable telemetry & other analytics 🚫📊  
- Show file extensions (which are off by default on Mac) 📂  
- Import VSCode settings and install recommended extensions 🖥️✨  

## Which files get touched, per shell

`./init.sh` runs `xcode.sh` first (installs Xcode Command Line Tools — shell-agnostic), then hands off to `.shell_choice.sh`, which asks once for `zsh` or `fish` and exports `SHELL_CHOICE` so every later script reuses the same answer instead of asking again. From there, each script below reads `SHELL_CHOICE` and writes to a different shell config file:

```
                              ./init.sh
                                  |
                                  v
                  .shell_choice.sh (prompt: zsh or fish?)
                                  |
                    +-------------+-------------+
                    | zsh                       | fish
                    v                           v
      zsh selected                   fish selected
      -------------------------      -------------------------
      dotfiles.sh                    dotfiles.sh
        ln -sf .aliases ~/.aliases     ln -sf .aliases ~/.aliases
        appends 'source ~/.aliases'    appends 'source ~/.aliases'
                                        appends 'set -g fish_greeting'
                                        ln -sf fish_prompt.fish
                                          ~/.config/fish/functions/
              |                               |
              v                               v
      homebrew.sh                    homebrew.sh
        appends eval brew shellenv     appends eval (brew shellenv fish)
              |                               |
              v                               v
      packages.sh                    packages.sh
        brew install git, gh, just...  brew install fish, git, gh, ...
        (zsh ships with macOS)               |
              |                               v
              v                       terminal.sh
      terminal.sh                       chsh -s .../fish
        chsh -s /bin/zsh                     |
              |                               v
              v                       vscode.sh
      vscode.sh                         fish_add_path + terminal profile
        appends PATH + terminal profile      |
              |                               v
              v                       ~/.config/fish/config.fish
      ~/.zshrc + ~/.zprofile            fish set as default shell
        zsh set as default shell
```

Either way, `~/.aliases` (this repo's `.aliases`, symlinked) ends up sourced by whichever config file was written, so the same aliases work no matter which shell you picked.
