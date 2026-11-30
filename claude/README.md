# Claude Code

## statusline.sh

Two-line status line for Claude Code.

```
~/dev/app │ feat/my-branch │ Opus 5 │ ███░░░░░░░ 32%/200K
cost:41¢ │ +210-63(147) │ 4m12s
```

Line 1: session name, ~-relative dir, branch (yellow with `wt` in a linked worktree), model, context bar
(green <50%, yellow ≥50%, red ≥80%). Line 2: session cost, lines added/removed/net, duration.

Requires `jq` and `bc`.

### Install

`./install.sh claude` sets `statusLine` in `~/.claude/settings.json` to this script.
