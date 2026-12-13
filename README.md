# ai-prompts

[prompt-generator](https://github.com/nerima-lisp/prompt-generator) sources, in
[its source format](https://nerima-lisp.github.io/prompt-generator/guide/source-format/), for the instructions,
skills, commands, agents, and output style of Claude Code, Codex, pi, and dsh. `main` holds only the sources; CI
pushes the generated Markdown to the `generated` branch, which
[nixos-configuration](https://github.com/takeokunn/nixos-configuration) reads as the flake input `ai-prompts`.

`src/project.lisp` declares one target per agent, each written to its own directory (`claude-code/`, `codex/`,
`pi/`, `dsh/`). dsh's `skills/` is not installed: dsh reads `claude-code/skills/`. `facts.json` holds values from
`src/project.lisp` that nixos-configuration also reads. A source's `:targets` limits which agents get it. Each
`AGENTS.md` joins `src/instructions/main.lisp`, the instruction sources for that target in path order, and the
output style; text shared by Codex, pi, and dsh goes once in `src/instructions/runtime-all.lisp`.

## Changing a prompt

Edit `src/`, run `nix flake check path:.`, and push to `main`. Without `path:`, Nix sees only files Git tracks
and skips a new source until Git tracks it. `nix build path:.` writes the generated tree to `result/`.

For a claimed behavior change, run `nix run path:.#eval-prompts -- --against <previous-revision>` and record
the per-case results in the commit body. The static checks do not establish behavior. The eval covers skills,
not `CLAUDE.md` or the output style. It uses Claude credentials and incurs charges; `--max-cost-usd` defaults
to 5 for the entire `eval-prompts` invocation, including both base runs and the head run with `--against`.
A running case can exceed the ceiling. Use `--runs` to override the five runs per case,
and `--model` and `--judge-model` (default `claude-opus-5-5`, not the writer's model) to choose models. The output
directory is printed and stays outside the repo.

To pass the credential without typing it in a command, create `${XDG_CONFIG_HOME:-$HOME/.config}/ai-prompts/eval.env`
with mode 600 and one line that sets `CLAUDE_CODE_OAUTH_TOKEN`. Then run `evals/eval-prompts-env.sh` with the same
arguments as `nix run path:.#eval-prompts --`. It reads the file with `set -a`, hands the variables to that command
only, and prints neither the values nor the file's contents. It exits 1 when the file is missing, when its mode
is looser than 600, or when the file is not `KEY=value` lines.

With `--against`, the groups run base, head, base, one invocation per case. `run.py` prints a 95% bootstrap interval
(fixed seed) of head minus the pooled base runs for each case, and for each `--group NAME=CASE,CASE` that pools
the runs of several cases: `adopt` when the lower bound exceeds 0, `revert` when the upper bound is below 0, and
`non-inferior` when `--delta` is given and the lower bound exceeds `-delta`; anything else is `inconclusive`. With
`--delta`, every point also carries a `non-inferior` field that is true whenever the lower bound exceeds `-delta`, so an
`adopt` point is non-inferior too; a gate that asks for non-inferior reads that field. It
first checks that the interval of base A minus base B contains 0, and reports `unmeasurable` and exits 1 when it
does not. Each invocation grants `Bash`, `Write`, and `Edit` only to a case whose `allowed_tools` lists it.

The diagnose, speedup, and regression cases have not been run in an environment with a working Claude Code Bash
sandbox; their `max_turns` and `timeout_seconds` limits are uncalibrated. On the machine where the sandbox rejects
a symbolic link in the GnuPG credential store, those cases cannot run until the environment is fixed. The control
case lists no Bash and gets none; select it with `--case control`.

The `eval` workflow (`.github/workflows/eval.yml`) runs the same `eval-prompts` app on a GitHub runner, where
that credential store does not exist. It starts only with `workflow_dispatch`. The repository secret
`ANTHROPIC_API_KEY` must exist; register it with `gh secret set ANTHROPIC_API_KEY`. Start it with
`gh workflow run eval.yml -f case=<name> -f runs=<n> -f max_cost_usd=<usd> -f against=<revision>`; every input
is optional. An empty `against` runs with/without on the dispatched commit, and a revision runs the base, head,
base comparison described above. Whether the sandbox works on a runner is not yet known. `run.py` exits 1 when any
run has an `error`, is aborted, has no score, or is missing, and the `Per-run result` summary lists
`<case> <arm> <n>: error=<error>` for each run and the `verdict` lines, so read the errors before comparing
scores. `Sandbox prerequisites` records the runner's user-namespace state beside them.

Paid runs total at most $10: one `against` run and one with/without run, each with `max_cost_usd` 5 (the default),
so the two sum to $10. The workflow rejects a value above 10. When a run looks likely to pass the ceiling, stop it
and report; raising the ceiling needs the operator's approval again.

`nix flake check` runs four checks. `generate` runs every check in prompt-generator's
[checks reference](https://nerima-lisp.github.io/prompt-generator/reference/checks/); the rules, phrase lists,
and sentence limits are in `src/project.lisp`, and `src/instructions/main.lisp` sets its own byte and line limits.
Name another section with `(ref :skill "testing" "Choosing the method")`, not in quotes, so renaming it fails the
build.

`mutants` seeds one defect at a time and fails when a defect passes the check meant for it, or when the sources
give a class of defect nowhere to go; the classes are in the
[command line reference](https://github.com/nerima-lisp/prompt-generator/blob/main/docs/src/reference/cli.md#mutants).
Fix the check or the source text the defect slipped through, not the `mutants` check.

`test_run` runs `evals/test_run.py`, which also seeds one defect at a time into the decision rule of `evals/run.py`
and fails when the tests let one through.

`main-compare` runs the unit tests of `evals/main-compare/run.py`, which measures `CLAUDE.md` and the output style
that `eval-prompts` does not load. It takes `--against <revision>`, `--prompts <dir of name/{prompt,purpose,action}.md>`,
`--runs`, and `--max-cost-usd`, and runs `claude -p` in a temporary home that holds only the generated `CLAUDE.md`
and output style, in the order base, head, base. A judge with no instructions answers the three cold-read conditions
for each output, and `run.py` reports the verdict per condition by the same rule as `eval-prompts`. Each run incurs
charges.

The `nix flake check` sandbox has no network, so the `links` CI job checks the URLs in `claude-code/` with
`nix run .#check-links`. A dead link fails that job but does not block publishing.

nixos-configuration also checks that the GitHub owners in each instruction file match the owners its guards trust,
and that the skills it installs from `claude-code/skills/` match each target's copy.

## Deploying a change

CI publishes `generated` after the checks pass on `main`. nixos-configuration's daily `update` workflow
(02:00 JST) updates the flake inputs and commits the lockfile only when its `nix flake check` passes. A machine
gets the change at its next switch.
