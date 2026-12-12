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

## Checks

```sh
python3 tests/check.py
```

The script checks frontmatter, the expected sets of skills, commands, and agents, size budgets, and phrases
that other files depend on. CI runs it on every push. nixos-configuration separately checks that the GitHub
owner list in `instructions/CLAUDE.md` matches the owners its guards trust.

## Deploying a change

After a push to `main`, nixos-configuration picks up the change when its lockfile moves: the daily update
workflow does this, or run `nix flake update ai-prompts` there.
