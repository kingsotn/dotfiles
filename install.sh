#!/usr/bin/env bash
# Set up this Mac from the dotfiles repo.
#
#   ./install.sh                 run all core steps
#   ./install.sh shell git       run only the named steps
#   ./install.sh --dry-run ...   print what each step does, change nothing
#
# Steps: brew shell git claude karabiner   (core, run by default)
#        personal                          (Brewfile.personal, only if named)
#
# The script is safe to run again. It moves a file it replaces to
# ~/.dotfiles-backup/<time>/ and never deletes it.
set -euo pipefail

DOTFILES=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
DRY=0

say() { printf '\033[1m==>\033[0m %s\n' "$*"; }
run() { if (( DRY )); then echo "    would run: $*"; else "$@"; fi; }

# link <file in repo> <target path>
link() {
  local src="$DOTFILES/$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "    ok      $dst"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    local rel=${dst#"$HOME"/}
    echo "    backup  $dst -> $BACKUP/$rel"
    run mkdir -p "$(dirname "$BACKUP/$rel")"
    run mv "$dst" "$BACKUP/$rel"
  fi
  echo "    link    $dst -> $src"
  run mkdir -p "$(dirname "$dst")"
  run ln -s "$src" "$dst"
}

step_brew() {
  say "Homebrew + Brewfile"
  if ! command -v brew >/dev/null && [[ ! -x /opt/homebrew/bin/brew ]]; then
    run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  (( DRY )) || eval "$(/opt/homebrew/bin/brew shellenv)"
  run brew bundle --file="$DOTFILES/Brewfile"
}

step_personal() {
  say "Personal apps (Brewfile.personal)"
  run brew bundle --file="$DOTFILES/Brewfile.personal"
}

step_shell() {
  say "zsh + oh-my-zsh"
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    run env ZSH="$HOME/.oh-my-zsh" sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
  fi
  local custom="$HOME/.oh-my-zsh/custom/plugins" p
  for p in zsh-autosuggestions zsh-completions zsh-syntax-highlighting; do
    [[ -d "$custom/$p" ]] || run git clone --depth 1 "https://github.com/zsh-users/$p" "$custom/$p"
  done
  link .zshrc "$HOME/.zshrc"
  link .zprofile "$HOME/.zprofile"
}

step_git() {
  say "git"
  # Keep the current identity: link replaces ~/.gitconfig, so copy it to the local file first.
  if [[ ! -f "$HOME/.gitconfig.local" ]]; then
    local name email
    name=$(git config --global user.name 2>/dev/null || true)
    email=$(git config --global user.email 2>/dev/null || true)
    echo "    create  ~/.gitconfig.local (user.name=${name:-unset}, user.email=${email:-unset})"
    if (( ! DRY )); then
      {
        echo "# Machine-only git settings. Not in the repo."
        echo "[user]"
        echo "	name = ${name:-CHANGE_ME}"
        echo "	email = ${email:-CHANGE_ME}"
      } > "$HOME/.gitconfig.local"
    fi
  fi
  link git/gitconfig "$HOME/.gitconfig"
  link git/gitignore_global "$HOME/.gitignore_global"
  if grep -q CHANGE_ME "$HOME/.gitconfig.local" 2>/dev/null; then
    echo "    TODO    set user.name and user.email in ~/.gitconfig.local"
  fi
}

step_claude() {
  say "Claude Code"
  link claude/CLAUDE.md "$HOME/.claude/CLAUDE.md"
  link claude/output-styles/concise.md "$HOME/.claude/output-styles/concise.md"
  local settings="$HOME/.claude/settings.json" cmd="$DOTFILES/claude/statusline.sh"
  if ! command -v jq >/dev/null; then
    echo "    skip    statusLine: jq is missing (run the brew step first)"
    return
  fi
  if [[ -f "$settings" ]] && jq -e --arg c "$cmd" '.statusLine.command == $c' "$settings" >/dev/null; then
    echo "    ok      statusLine"
    return
  fi
  echo "    set     statusLine in $settings"
  if (( ! DRY )); then
    mkdir -p "$(dirname "$settings")"
    [[ -f "$settings" ]] || echo '{}' > "$settings"
    local tmp; tmp=$(mktemp)
    jq --arg c "$cmd" '.statusLine = {type: "command", command: $c}' "$settings" > "$tmp" && mv "$tmp" "$settings"
  fi
}

step_karabiner() {
  say "Karabiner-Elements"
  # Link the whole dir: Karabiner replaces karabiner.json on save, which breaks a file symlink.
  link karabiner "$HOME/.config/karabiner"
  if (( ! DRY )) && pgrep -q karabiner_console_user_server; then
    launchctl kickstart -k "gui/$(id -u)/org.pqrs.service.agent.karabiner_console_user_server" 2>/dev/null || true
  fi
}

steps=()
for arg in "$@"; do
  case $arg in
    -n|--dry-run) DRY=1 ;;
    -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit ;;
    brew|personal|shell|git|claude|karabiner) steps+=("$arg") ;;
    *) echo "unknown step: $arg" >&2; exit 1 ;;
  esac
done
(( ${#steps[@]} )) || steps=(brew shell git claude karabiner)
(( DRY )) && say "Dry run: no changes"

for s in "${steps[@]}"; do "step_$s"; done

say "Done. Manual steps are in README.md under \"New Mac\"."
