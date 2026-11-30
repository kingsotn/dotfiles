# dotfiles

Config for my Macs, plus a Linux (Ubuntu/i3) port.

No file in this repo holds an account, a login, a token, or an email address.
Personal-only files are in `personal/` and `linux/`. A work Mac never gets them.

## Work Mac

### 1. Clone without the personal files

This clone uses HTTPS on a public repo, so it needs no GitHub login.
The sparse checkout keeps `personal/` and `linux/` off the disk. Their contents are never downloaded.

```sh
xcode-select --install
git clone --filter=blob:none --no-checkout https://github.com/kingsotn/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
git sparse-checkout set --no-cone '/*' '!/personal/' '!/linux/'
git checkout main
```

### 2. Run the installer

```sh
./install.sh --dry-run   # look first: it prints each change and makes none
./install.sh             # brew, shell, git, claude, karabiner
```

If MDM blocks an app, the `brew` step stops the script. Then run the other steps alone:
`./install.sh shell git claude karabiner`.

Do not run `./install.sh personal` on a work Mac.

### 3. Exactly what lands on the work Mac

**Apps and tools (`brew` step, from `Brewfile`)**

| Kind | Items |
|---|---|
| CLI | git, gh, jq, fzf, ripgrep, tree, uv, go, rustup, ffmpeg, poppler, typos-cli, bun |
| Apps | iTerm2, Karabiner-Elements, Rectangle, Raycast, Stats, Cursor, cursor-cli, Claude Code |
| Font | Hack |

The script installs `gh`, Cursor, and Claude Code, but it logs in to none of them. You log in with your work accounts.

**Files in your home folder**

| Step | Change | Content |
|---|---|---|
| `shell` | `~/.oh-my-zsh` + 3 plugins | Downloaded from GitHub (oh-my-zsh, zsh-users) |
| `shell` | `~/.zshrc` → link | oh-my-zsh, then `zsh/*.zsh`, then `~/.zshrc.local` |
| `shell` | `~/.zprofile` → link | Homebrew setup, `bin/` on `PATH` |
| `git` | Adds `[include]` at the top of `~/.gitconfig` | `git/gitconfig`: aliases and `defaultBranch = main` only |
| `git` | Sets `core.excludesfile` only if unset | `git/gitignore_global`: `.DS_Store`, `settings.local.json` |
| `claude` | `~/.claude/CLAUDE.md` → link | Global writing and git-worktree rules |
| `claude` | `~/.claude/output-styles/concise.md` → link | Concise output style |
| `claude` | Sets `statusLine` in `~/.claude/settings.json` | Points at `claude/statusline.sh` |
| `karabiner` | `~/.config/karabiner` → link | Key remaps and app hotkeys |

**Shell modules (`zsh/`):** `env.zsh` (`EDITOR`, nvm, bun, uv, `PATH`), `aliases.zsh` (`python`, `pip`, `cog`),
`prompt.zsh`, `completion.zsh`.

**Helpers (`bin/`):** `cu` (runs `claude /usage`) and `agent` (runs `cursor-agent`).

**What the git step does not touch:** your name, email, credential helper, and any company settings in `~/.gitconfig`.
Settings below the include win over the shared ones. Set up your work git identity as usual.

**Karabiner note:** some hotkeys open personal apps (Spotify, WeChat). If the app is missing, the hotkey does nothing.

The script backs up each file it replaces to `~/.dotfiles-backup/<time>/`. It never deletes a file.

### 4. Manual steps

- **Karabiner-Elements:** open the app once and allow the input monitoring prompts.
- **Rectangle:** Settings → Import → `RectangleConfig.json`.
- **iTerm2:** Settings → Profiles → Other Actions → Import JSON Profiles → `iterm2_config.json`.
  Then Colors → Color Presets → Import → `DimmedMonokai.itermcolors`. Set the font to Hack.
- Put work-only shell settings in `~/.zshrc.local`. It is not in the repo.

## Personal Mac

Clone the whole repo, then run all steps plus `personal`:

```sh
git clone https://github.com/kingsotn/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles && ./install.sh && ./install.sh personal
```

`personal` creates the marker file `~/.dotfiles-personal` and installs `personal/Brewfile`.
`.zshrc` and `.zprofile` load `personal/` only if that marker exists:
`personal/zsh/rig.zsh` (`rig` command) and `personal/bin/` (`cao`, `cou`).

### Mac set up before `personal/` existed

If `rig`, `cao`, or `cou` stop working after a pull, the old `~/.zshrc` does not load `personal/`.
Link the repo's shell files and create the marker. Skip the `personal` step to skip its brew install.

```sh
cd ~/dev/dotfiles && ./install.sh shell && touch ~/.dotfiles-personal
```

The script saves the old `~/.zshrc` and `~/.zprofile` in `~/.dotfiles-backup/<time>/`. Open a new terminal after it runs.

Claude Code skills in `~/.claude/skills/` link to other repos (`mattpocock-skills`, `cursor-plugins`).
Clone those repos, then make the links again.

## Layout

- `bin/`, `zsh/`, `git/`, `claude/`, `karabiner/` — shared, safe for a work Mac
- `personal/` — personal Mac only: personal apps, `rig`, `cao`, `cou`
- `linux/` — Ubuntu/i3 port of the Mac keyboard and window setup (personal rig)
- `sketchybar/`, `skhd/`, `yabai/` — old window manager setup, not in use and not installed
