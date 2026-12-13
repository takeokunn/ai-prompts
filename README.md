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
and `--model` and `--judge-model` to choose models. The output directory is printed and stays outside the repo.

The diagnose, speedup, and regression cases have not been run in an environment with a working Claude Code Bash
sandbox; their `max_turns` and `timeout_seconds` limits are uncalibrated. On the machine where the sandbox rejects
a symbolic link in the GnuPG credential store, those cases cannot run until the environment is fixed. The control
case uses no Bash; select it with `--case control`.

`nix flake check` runs two checks. `generate` runs every check in prompt-generator's
[checks reference](https://nerima-lisp.github.io/prompt-generator/reference/checks/); the rules, phrase lists,
and sentence limits are in `src/project.lisp`, and `src/instructions/main.lisp` sets its own byte and line limits.
Name another section with `(ref :skill "testing" "Choosing the method")`, not in quotes, so renaming it fails the
build.

`mutants` seeds one defect at a time and fails when a defect passes the check meant for it, or when the sources
give a class of defect nowhere to go; the classes are in the
[command line reference](https://github.com/nerima-lisp/prompt-generator/blob/main/docs/src/reference/cli.md#mutants).
Fix the check or the source text the defect slipped through, not the `mutants` check.

The `nix flake check` sandbox has no network, so the `links` CI job checks the URLs in `claude-code/` with
`nix run .#check-links`. A dead link fails that job but does not block publishing.

nixos-configuration also checks that the GitHub owners in each instruction file match the owners its guards trust,
and that the skills it installs from `claude-code/skills/` match each target's copy.

## Deploying a change

CI publishes `generated` after the checks pass on `main`. nixos-configuration's daily `update` workflow
(02:00 JST) updates the flake inputs and commits the lockfile only when its `nix flake check` passes. A machine
gets the change at its next switch.
