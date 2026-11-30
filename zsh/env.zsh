export EDITOR="cursor --wait"

# Each block is a no-op until the tool is actually installed.
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

export BUN_INSTALL="$HOME/.bun"
[ -d "$BUN_INSTALL/bin" ] && export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"   # uv

# Keg-only Homebrew formulae and rustup. Each line is a no-op if the dir is missing.
for _d in /opt/homebrew/opt/libpq/bin /opt/homebrew/opt/rustup/bin "$HOME/.cargo/bin"; do
  [ -d "$_d" ] && export PATH="$_d:$PATH"
done
unset _d
