---
name: execution-workflow
description: Use when coordinating independent work, running long or unattended work, using jj workspaces, commits, rewrites and pushes, handling CI failures, or judging completion.
---

## Dispatch briefs

Before dispatch, check the current tree for requirements already met and identify independent work. Give each agent a bounded objective, ownership and allowed paths, prohibited filesystem, version-control and external writes, secret handling, expected deliverable, and exact verification command. Name task decision and permission files, their precedence, and stop conditions; require rereading the files after compaction and reporting decisions. Give each concurrent writer a unique scratch path; record its base and recheck findings against the destination if bases differ. Collect and evaluate every report before finishing.

For an independent review use the review skill's brief. A fresh agent performing a correction receives the original brief and prior findings; resume an existing agent only when its retained state is needed. Runtime restrictions enforce scope where available; a prompt alone is not access control.

## Parallel shapes

A slice partitions independent work by nonoverlapping write sets. A race develops alternative solutions to the same problem in separate workspaces, then compares them against the same criteria. Size the group to the task. Shared-file edits and atomic multi-file changes remain one unit. Caller and callee can proceed independently only after their shared contract is written and their changes need not land atomically. Avoid parallel timing measurements when load can alter results.

## Reconciling reports

Check every report against its assigned question, source, and evidence. Resolve disagreements by reading the disputed artifact and testing competing claims, not by voting. Distinguish alternate implementations from composable changes. If a report is incomplete, inspect partial work and retry a narrow missing question within the task's limits; a missing report is not a clean review. For consequential conclusions use a different evidence base, not another persona over identical inputs.

## Verifiable units

State the unit's observable result, dependencies, and check before editing. Before an irreversible migration or infrastructure change, identify affected resources, rollback, and failure signals, and establish backup and compatibility evidence before destructive or incompatible steps. Where a compatible path exists, use [Parallel change](https://martinfowler.com/bliki/ParallelChange.html) (expand, migrate, contract) and validate each phase in staging before production; if rollback fails, report the state and manual recovery required. Freeze changes feeding a shared artifact before building it; a mixed-generation build cannot establish the result. Preserve shared build artifacts while other sessions use them. Run the narrowest check covering the changed contract, then the required integration or canonical gate.

## Work selection and evidence

Say when a request contradicts the source; do not do this can be the correct answer. Check whether the requested behavior already exists. Complete all in-scope work, including same-kind defects in touched code and review findings. Stop when the requested result is verified and report other improvements. An iteration or resource limit is not completion; report what remains. When delegated a choice, pick the ideal end state and state its cost.

After a tool fails, try its stated alternative once, then name the blocker. After a partial external operation, establish what took effect before retrying. Report checks the user asked to skip as gaps. For an unexpected check failure, establish the base, confirm the runner loaded the changed source, and rerun parallel failures alone before calling it a regression. A timeout or silence means only that the command did not finish. Report a failure with the evidence needed to resume.

Tag dismissed claims as well as other consequential claims with verified, inferred, or assumed and cite evidence. Estimate effort only when asked, from a measured rate, tagged inferred.

## Workspace isolation

Use jj for workspace and revision operations, following "Workspaces with jj". In Claude Code, omit automatic worktree isolation when assigning an existing checkout: it creates a different checkout. Inspect existing workspaces, ownership, base, and untracked changes before creating one. Use a verified base and an assigned destination, and establish the new workspace as the project root. Check inherited configuration and ignore rules. Distinguish ancestry from content when deciding whether work landed; squash merges may preserve content without ancestry.

Use the word for the property you mean; one directory can be several, as a jj workspace under `.worktrees/` is also a worktree:

- workspace: One checkout of the repository that jj tracks, with its own `@` revision; `jj workspace add` makes one.
- worktree: A directory under a ghq clone's `.worktrees/`, or the separate checkout that Claude Code's worktree isolation creates.
- working copy: The files of one workspace on disk, which jj snapshots into that workspace's `@` revision.
- project root: The directory the task is confined to: the repository or workspace the user named, the workspace an orchestrator assigns, or a workspace the task has you create and use as the root.

## Workspaces with jj

Confirm `.jj` exists at the project root: a directory under a bare repository can resolve to the bare workspace. A Git-based check in a non-colocated workspace sees the bare repository or no files, so list files with `jj file list --ignore-working-copy -r @`. `jj workspace add` copies the current workspace's sparse patterns; pass `--no-colocate --sparse-patterns full` and confirm the new workspace has the expected files. In shared repositories, check `jj log --ignore-working-copy -r 'divergent()'` for concurrent rewrites of the same change.

## Unattended jj commands

Commit selected paths with `jj commit -m <message> <paths>`. Give `jj split` paths and a message, and give `jj squash` `-m` or `-u`, so no editor opens. Read history with `jj log --ignore-working-copy --no-graph -r <revset> -T <template>` and diffs with `--git`. Before a first commit or rewrite, check `jj config get user.email` and `jj config get signing.key` (an empty key is valid when the repository does not require signing); Git's conditional configuration does not set jj's identity.

## jj rewrites and recovery

Choose a rebase scope explicitly: `jj rebase -r <rev> -o <dest>` moves one revision and reparents its descendants onto its former parent, `-s` includes descendants, and `-b` selects the branch relative to the destination. Wrap a revset that must name one commit as `exactly(<revset>, 1)`. Inspect hunks with `jj diff --git` before `jj absorb <paths>`, and the destinations with `jj op show -p` after it.

After an interrupted or unexpected operation, read `jj op log --ignore-working-copy` and `jj evolog --ignore-working-copy -r <change>`, and compare old and current content before `jj restore --from <old> --into <change> <paths>`. Omitting paths restores the entire tree.

## jj conflicts

A rewrite can record conflicts and exit 0: after each rewrite, inspect `jj log --ignore-working-copy --no-graph -r 'conflicts()'`. For a whole-file resolution, `jj resolve -r <rev> --tool :ours <path>` selects side 1 and `:theirs` side 2; check which side is which first. Resolve working-copy markers in the file; the next jj command snapshots the result.

## Pushing with jj

The target of `trunk()` depends on configuration; inspect it before using it as a range boundary. A bookmark stays on its commit when `jj commit` or `jj new` creates a child; move it with `jj bookmark set` before pushing. jj runs no Git hooks, so run the project's checks yourself. Preview with `jj git push --remote <remote> --bookmark <bookmark> --dry-run`. jj 0.48 rejects conflicted commits; do not bypass the rejection.

## Concurrent sessions in one checkout

Avoid whole-tree formatting while others edit, inspect lockfile side effects, and commit only owned explicit paths. If a file interleaves another session's edits, leave it out and report it. Integrate scoped changes against current content rather than mirroring a worktree over a shared checkout. Confirm an earlier writer has stopped before reassigning its paths.

## Unattended loops

Before starting, define a checkable stop predicate, a no-regression condition, and an iteration limit. Make one change and one measurement per iteration. Discard only the loop's own candidate when it does not advance the predicate, and preserve the baseline and all other work. Never weaken the predicate to obtain a pass. A limit reached without the predicate is unfinished work.

## Long runs

A run prepared by the specification skill's "Plan folder" works from that folder and holds its requirements L1 to L9. If the folder lacks one, add the missing file before the next round and log the addition.

1. In each round, read the folder, run the check of the first unfinished item, do the work, run the check again, and append the round's line. A stop of any kind then needs no recovery step beyond the next round's reading ([Crash-only software](https://www.usenix.org/legacy/events/hotos03/tech/full_papers/candea/candea.pdf)).
2. Do not edit a check command or the completion script, even to fix a wrong one. Queue the report in `pending.md` and leave that item open ([Goodhart's law](https://www.rba.gov.au/publications/rdp/1983/pdf/rdp8301.pdf)).
3. After the run starts, change `preregistration.md` only by a dated new entry; an edited rule would let results choose their own threshold ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/)).
4. A metric outside its control limits suspends adopting changes until the special cause is explained ([Control chart](https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc31.htm)). A regression rerun that fails suspends new items until the failed one passes ([Jidoka](https://global.toyota/en/company/vision-and-philosophy/production-system/)).
5. At each stage's end compare the outcome with the prediction written before the stage, then adopt or revert the stage ([PDSA cycle](https://deming.org/explore/pdsa/)). A stage that mixes kinds of change cannot name what moved the metric, so split it ([Method of difference](https://www.gutenberg.org/cache/epub/27942/pg27942.txt)).

## Pausing and resuming a session

At pause, record the objective, changed paths, decisions and authority, checks with results, unresolved work, and the exact first action on resume. On resume, reread task-named decision and permission files and inspect live state; rederive important claims from artifacts rather than relying on a prior summary.

## CI failure triage

Identify the exact commit and job; check whether a cancelled run was superseded. Read the failing log and classify the cause as product, harness, infrastructure, or credentials. A successful retry alone does not establish a fix. Report a permission or credential blocker without repeated retries.

## Cleaning up merged workspaces

Follow "hard_rules" for cleanup. Establish ownership, merged content, and that the workspace is unused. Inspect tracked, untracked, and ignored files and confirm all work is preserved elsewhere before removal. Follow the repository's jj procedure and applicable approval rules; an empty tracked diff alone does not prove deletion is safe.

## Definition of done

Name the canonical gate and exact checks; report failed, skipped, or unavailable checks. Distinguish static inspection, partial load, local execution, and clean CI. Verify the bytes of each generated file and that the checks discover each new file. Report incomplete work and the next check rather than calling an iteration limit or a partial review complete.
