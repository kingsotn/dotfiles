# dotfiles

Config for my Macs, plus a Linux (Ubuntu/i3) port.

## New Mac

1. Install the Xcode command line tools: `xcode-select --install`.
2. Clone the repo. Any path works.
   ```sh
   git clone https://github.com/kingsotn/dotfiles.git ~/dev/dotfiles
   ```
3. Look at what the script does, then run it.
   ```sh
   cd ~/dev/dotfiles
   ./install.sh --dry-run
   ./install.sh
   ```
   To run only some steps, name them: `./install.sh shell git claude`.
   On a personal Mac, also run `./install.sh personal`.
4. Set up git for this Mac as usual (work email, work credentials).
   The script does not touch your identity or credentials. It only adds your aliases.
5. Put work-only shell settings in `~/.zshrc.local` (tokens, work paths, aliases).
6. Do the manual steps below. Then open a new terminal.

The script moves each file it replaces to `~/.dotfiles-backup/<time>/`.
It is safe to run again.

### What `install.sh` links

| Step | Target | Source in repo |
|---|---|---|
| `brew` | Homebrew packages | `Brewfile` |
| `personal` | Personal apps (only if named) | `Brewfile.personal` |
| `shell` | `~/.zshrc`, `~/.zprofile`, oh-my-zsh and plugins | `.zshrc`, `.zprofile`, `zsh/` |
| `git` | Adds `[include]` to `~/.gitconfig`; sets `core.excludesfile` only if unset | `git/` |
| `claude` | `~/.claude/CLAUDE.md`, output style, `statusLine` | `claude/` |
| `karabiner` | `~/.config/karabiner/` | `karabiner/` |

`.zprofile` puts `bin/` on `PATH`. `.zshrc` sources every `zsh/*.zsh` file.

### Manual steps

- **Karabiner-Elements:** open the app once and allow the input monitoring prompts.
- **Rectangle:** Settings → Import → `RectangleConfig.json`.
- **iTerm2:** Settings → Profiles → Other Actions → Import JSON Profiles → `iterm2_config.json`.
  Then Colors → Color Presets → Import → `DimmedMonokai.itermcolors`. Set the font to Hack.
- **Claude Code skills:** `~/.claude/skills/` links to other repos (`mattpocock-skills`, `cursor-plugins`).
  Clone those repos first, then make the links again.
- **Claude Code plugins:** add them again with `/plugin`.

### Work Mac notes

- MDM can block Karabiner or Homebrew casks. If so, skip that step: `./install.sh shell git claude`.
- `zsh/rig.zsh` only works with SSH access to the rig. Without it, it does nothing.

## Layout

- `claude/` — Claude Code status line, global `CLAUDE.md`, output style
- `zsh/` — shell modules: env, aliases, prompt, completion, rig
- `bin/` — small CLI helpers (usage limits for Claude, Codex, Antigravity)
- `git/` — shared git aliases and global ignore (included, never replaces `~/.gitconfig`)
- `karabiner/` — key remapping
- `linux/` — Ubuntu/i3 port of the Mac keyboard and window setup (keyd, i3, kitty, zsh)
- `sketchybar/`, `skhd/`, `yabai/` — old window manager setup, not in use and not installed
