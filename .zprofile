# Symlinked to ~/.zprofile by install.sh.
eval "$(/opt/homebrew/bin/brew shellenv)"

# On PATH here rather than in .zshrc so non-interactive shells inherit it too.
export PATH="${${(%):-%x}:A:h}/bin:$PATH"
# Personal-only helpers. Only on a Mac where `./install.sh personal` ran.
[[ -f "$HOME/.dotfiles-personal" ]] && export PATH="${${(%):-%x}:A:h}/personal/bin:$PATH"
