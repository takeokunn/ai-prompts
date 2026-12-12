# ai-prompts

Instructions, skills, slash commands, subagent definitions, and the output style that Claude Code, Codex, pi,
and dsh load, written as [prompt-generator](https://github.com/nerima-lisp/prompt-generator) sources in
[its source format](https://nerima-lisp.github.io/prompt-generator/guide/source-format/).
[nixos-configuration](https://github.com/takeokunn/nixos-configuration) installs the Markdown generated from
them for every agent.

`main` holds only the sources. CI generates the files and pushes them to the `generated` branch, which
nixos-configuration reads as the flake input `ai-prompts`. `src/project.lisp` declares one target per agent,
and each target writes its own directory in that agent's format:

| Directory | Format | Installed for |
|---|---|---|
| `claude-code/` | `CLAUDE.md`, `skills/`, `commands/<name>.md`, `agents/<name>.md`, `output-styles/` | Claude Code |
| `codex/` | `AGENTS.md`, `skills/` (commands included, with `agents/openai.yaml`), `agents/<name>.toml` | Codex |
| `pi/` | `AGENTS.md`, `skills/` (commands included) | pi |
| `dsh/` | `AGENTS.md`, `skills/` (not installed; dsh reads the shared skills from `claude-code/skills/`) | dsh |
| `facts.json` | Values from `src/project.lisp` that configuration also reads | nixos-configuration |

Each `AGENTS.md` joins `src/instructions/main.lisp`, the runtime notes written for that agent
(`src/instructions/runtime-<target>.lisp`), and the output style, in that order; instruction sources are joined in
path order. A source's `:targets` limits which agents get it; `:claude-code`, `:codex`, and `:pi` hold the
frontmatter fields only that agent reads.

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
  covers. It also fails on a rule that decides no situation, because other rules override it or reach the same
  verdict wherever it applies. `src/project.lisp` declares the actions and the dimensions of a situation.
- Constraints. `:constraints` in `src/project.lisp` fixes the four command names and their argument hints and
  forbids a `model` field in any agent, skill, or command.
- Phrases. `:require` in `src/project.lisp` lists phrases a document must keep, and `:forbid` lists phrases no
  document may contain. Matching ignores case and line wrapping.
- Principles. `:principles` in `src/project.lisp` pairs each named principle with its source URL, and the text
  cites one with `(principle "name")`. Generating fails on a citation of an undeclared name and on a declared
  principle no document cites.
- Repeated sentences. A sentence of eight or more words may appear in only one document
  (`:unique-sentence-words`); state shared text once, as `src/instructions/runtime-all.lisp` does.

The sandbox of `nix flake check` has no network, so the `links` CI job checks the URLs in the generated tree
with `nix run .#check-links`. A dead link fails that job but does not hold back publishing.

nixos-configuration separately checks that the GitHub owner list in each instruction file matches the owners
its guards trust, and that the skills it installs for every agent from `claude-code/skills/` match each
target's copy.

## Deploying a change

After the checks pass on `main`, CI commits the generated tree to `generated`, with the source commit in the
message, and pushes nothing when the tree is unchanged. nixos-configuration's daily `update` workflow (02:00 JST)
updates every flake input, `ai-prompts` included, runs `nix flake check`, and pushes the lockfile commit only if the
check passes. GitHub may start a scheduled run late. Each machine receives the change when it next pulls
nixos-configuration and switches.
