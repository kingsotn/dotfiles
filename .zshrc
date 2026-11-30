# Symlinked to ~/.zshrc by install.sh.
# DOTFILES is the repo dir: the real path of this file, not of the symlink.
export DOTFILES=${${(%):-%x}:A:h}

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="eastwood"

# plugins and fpath must be set before oh-my-zsh runs compinit.
# zsh-syntax-highlighting must stay last in the list.
plugins=(git zsh-autosuggestions zsh-completions zsh-syntax-highlighting)
fpath+=${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src

source $ZSH/oh-my-zsh.sh

# Everything else lives in dotfiles/zsh/. (N) keeps an empty dir from erroring.
for _f in "$DOTFILES/zsh"/*.zsh(N); do source "$_f"; done
# Personal-only modules (rig). Only on a Mac where `./install.sh personal` ran.
if [[ -f "$HOME/.dotfiles-personal" ]]; then
  for _f in "$DOTFILES/personal/zsh"/*.zsh(N); do source "$_f"; done
fi
unset _f

fpath+=~/.zfunc; autoload -Uz compinit; compinit

zstyle ':completion:*' menu select
export PATH="$HOME/.local/bin:$PATH"

# Private machine overrides (work tools, tokens, project paths). Not in the repo.
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
