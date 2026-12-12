# ai-prompts

Instructions, skills, slash commands, subagent definitions, and the output style that Claude Code, Codex, pi,
and dsh load, written as [prompt-generator](https://github.com/nerima-lisp/prompt-generator) sources in
[its source format](https://nerima-lisp.github.io/prompt-generator/guide/source-format/).
[nixos-configuration](https://github.com/takeokunn/nixos-configuration) installs the Markdown generated from
them for every agent.

`main` holds only the sources. CI generates the Markdown and pushes it to the `generated` branch, which
nixos-configuration reads as the flake input `ai-prompts`. Each source under `src/` produces the file at the
same path with `.md` in place of `.lisp`:

| Generated path | Installed as |
|---|---|
| `instructions/CLAUDE.md` | Global instructions: Claude Code's `CLAUDE.md`, and the body of `AGENTS.md` for Codex, pi, and dsh |
| `skills/<name>/SKILL.md` | Agent skills for every agent |
| `commands/<name>/SKILL.md` | Claude Code slash commands; skills for Codex and pi |
| `agents/<name>.md` | Subagent definitions |
| `output-styles/<name>.md` | Claude Code output style; appended to `AGENTS.md` for the others |
| `facts.json` | Values from `src/project.lisp` that configuration also reads |

## Changing a prompt

1. Edit the source under `src/`.
2. Run `nix flake check path:.`. A plain `nix flake check` sees only files Git tracks, so it skips a new
   source until the file is committed.
3. Commit and push to `main`.

`nix build path:.` writes the generated tree to `result/` for a look at the Markdown before pushing.

A reference to another section is written as `(ref :skill "testing" "Choosing the method")`; generating fails
when that section is renamed or removed.

## Checks

`nix flake check` generates the tree, and generating fails on any problem in the sources. CI runs it on pushes
to `main`, on pull requests, and on demand.

- References, frontmatter, size limits, the description budget, and facts.
- Rules. A permission in the text is wrapped in a `rule` form that names its action, the situation it covers, and
  its verdict:

  ```lisp
  (rule "other-push-default" :action :push :when ((:owner :other) (:branch :default)) :verdict :ask
    "before pushing to the default branch")
  ```

  Generating fails when two rules give different verdicts in one situation and neither names the other in
  `:overrides`, and when an action listed under `:exhaustive` in `src/project.lisp` has a situation no rule
  covers. `src/project.lisp` declares the actions and the dimensions of a situation.
- Phrases. `:require` in `src/project.lisp` lists phrases a document must keep, and `:forbid` lists phrases no
  document may contain. Matching ignores case and line wrapping.

nixos-configuration separately checks that the GitHub owner list in `instructions/CLAUDE.md` matches the owners
its guards trust.

## Deploying a change

After the checks pass on `main`, CI commits the generated tree to `generated`, with the source commit in the
message, and pushes nothing when the tree is unchanged. nixos-configuration's `ai-prompts` workflow polls
`generated` every 15 minutes. When it has moved, the workflow updates the `ai-prompts` input, runs
`nix flake check`, and pushes the lockfile commit only if the check passes. GitHub may start a scheduled run
late. Each machine receives the change when it next pulls nixos-configuration and switches.
