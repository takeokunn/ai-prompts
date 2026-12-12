# ai-prompts

Instructions, skills, slash commands, subagent definitions, and the output style that Claude Code, Codex, pi,
and dsh load. [nixos-configuration](https://github.com/takeokunn/nixos-configuration) reads this repository
as the flake input `ai-prompts` and installs each file for every agent.

| Path | Installed as |
|---|---|
| `instructions/CLAUDE.md` | Global instructions: Claude Code's `CLAUDE.md`, and the body of `AGENTS.md` for Codex, pi, and dsh |
| `skills/<name>/SKILL.md` | Agent skills for every agent |
| `commands/<name>/SKILL.md` | Claude Code slash commands; skills for Codex and pi |
| `agents/<name>.md` | Subagent definitions |
| `output-styles/<name>.md` | Claude Code output style; appended to `AGENTS.md` for the others |

The global instructions live under `instructions/` so that an agent working in this repository does not load
them a second time as project instructions.

The Markdown is generated. Each file has a source under `src/` at the same path with `.lisp` in place of `.md`,
written in [prompt-generator](https://github.com/nerima-lisp/prompt-generator)'s
[source format](https://nerima-lisp.github.io/prompt-generator/guide/source-format/). `src/project.lisp` holds the
description budget and the facts, values that configuration also needs; `facts.json` is generated from it.

## Changing a prompt

1. Edit the source under `src/`, never the Markdown.
2. Run `nix run . -- generate src .` to rewrite the Markdown and `facts.json`.
3. Run `nix flake check path:.`. A plain `nix flake check` sees only files Git tracks, so it skips a new
   source until the file is committed.
4. Commit the source and the generated files together and push to `main`.

Adding or removing a skill, command, or agent also means updating its expected set in `tests/check.py`.

A reference to another section is written as `(ref :skill "testing" "Choosing the method")`; the check fails
when that section is renamed or removed, and when the Markdown differs from what the sources generate.

## Checks

`nix flake check` runs two checks, and CI runs it on pushes to `main`, on pull requests, and on demand:

- `generated`: prompt-generator checks references, frontmatter, size limits, the description budget, and
  facts, and that the committed Markdown is what `src/` generates.
- `content`: `tests/check.py` checks the expected sets of skills, commands, and agents, the commands'
  argument hints, and phrases that other files and tools depend on.

nixos-configuration separately checks that the GitHub owner list in `instructions/CLAUDE.md` matches the owners
its guards trust.

## Deploying a change

nixos-configuration's `ai-prompts` workflow polls this repository every 15 minutes. When `main` has moved, it
updates the `ai-prompts` input, runs this repository's checks and its own `nix flake check`, and pushes the
lockfile commit only if both pass. GitHub may start a scheduled run late. Each machine receives the change
when it next pulls nixos-configuration and switches.
