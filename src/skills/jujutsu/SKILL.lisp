(skill "jujutsu"
  :description "Use for jj version control, including shared workspaces, history edits, conflicts, recovery, and pushing."
  :frontmatter (("metadata" (("version" "2.0.0"))))
  (section "Workspaces"
    "Confirm `.jj` exists at the checkout root: a directory under a bare repository can resolve to the bare workspace. A Git-based check in a non-colocated workspace sees the bare repository or no files, so list files with `jj file list --ignore-working-copy -r @`. `jj workspace add` copies the current workspace's sparse patterns; pass `--no-colocate --sparse-patterns full` and confirm the new workspace has the expected files. In shared repositories, check `jj log --ignore-working-copy -r 'divergent()'` for concurrent rewrites of the same change.")
  (section "Unattended commands"
    "Commit selected paths with `jj commit -m <message> <paths>`. Give `jj split` paths and a message, and give `jj squash` `-m` or `-u`, so no editor opens. Read history with `jj log --ignore-working-copy --no-graph -r <revset> -T <template>` and diffs with `--git`. Before a first commit or rewrite, check `jj config get user.email` and `jj config get signing.key` (an empty key is valid when the repository does not require signing); Git's conditional configuration does not set jj's identity.")
  (section "Rewrites and recovery"
    "Choose a rebase scope explicitly: `jj rebase -r <rev> -o <dest>` moves one revision and reparents its descendants onto its former parent, `-s` includes descendants, and `-b` selects the branch relative to the destination. Wrap a revset that must name one commit as `exactly(<revset>, 1)`. Inspect hunks with `jj diff --git` before `jj absorb <paths>`, and the destinations with `jj op show -p` after it.

After an interrupted or unexpected operation, read `jj op log --ignore-working-copy` and `jj evolog --ignore-working-copy -r <change>`, and compare old and current content before `jj restore --from <old> --into <change> <paths>`. Omitting paths restores the entire tree.")
  (section "Conflicts"
    "A rewrite can record conflicts and exit 0: after each rewrite, inspect `jj log --ignore-working-copy --no-graph -r 'conflicts()'`. For a whole-file resolution, `jj resolve -r <rev> --tool :ours <path>` selects side 1 and `:theirs` side 2; check which side is which first. Resolve working-copy markers in the file; the next jj command snapshots the result.")
  (section "Pushing"
    "The target of `trunk()` depends on configuration; inspect it before using it as a range boundary. A bookmark stays on its commit when `jj commit` or `jj new` creates a child; move it with `jj bookmark set` before pushing. jj runs no Git hooks, so run the project's checks yourself. Preview with `jj git push --remote <remote> --bookmark <bookmark> --dry-run`. jj 0.48 rejects conflicted commits; do not bypass the rejection."))
