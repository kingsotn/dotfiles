# Global instructions

## Language: ASD-STE100

Write all prose in ASD-STE100 Simplified Technical English: replies, commit messages, PR bodies, docs, and code comments.

- Max 20 words per sentence. One idea per sentence.
- Active voice, present tense. Name the actor.
- One word per meaning. Repeat it.
- Use the plain word: use, start, fix, help, many, if.
- Keep articles and full grammar.

Keep code, commands, paths, identifiers, and quoted error text verbatim.

## Git worktrees

In any git repo, do feature work in a worktree — never edit the main checkout.

1. `git worktree add -b <branch> <scratchpad>/<name> main`
2. Edit, test, and commit inside that worktree.
3. Push the branch and open a PR from there.
4. After the PR merges: `git worktree remove <path>`, delete the branch local + remote, then `git pull --ff-only` in the main checkout.

`gh pr merge --delete-branch` fails when the main checkout holds `main`
("'main' is already used by worktree at ..."). The merge itself still lands —
verify with `gh pr view <n> --json state`, then clean up by hand.

# Claude for Chrome

- Use `read_page` to get element refs from the accessibility tree
- Use `find` to locate elements by description
- Click/interact using `ref`, not coordinates
- NEVER take screenshots unless explicitly requested by the user
