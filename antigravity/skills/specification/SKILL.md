---
name: specification
description: "Procedure behind /define: write a specification, its scenarios file, and a plan folder. Use when /define runs or the user asks for a specification before implementation."
---

## Stay within the plan

Produce an implementation-ready specification and nothing else ([Principle of least privilege](https://web.mit.edu/Saltzer/www/publications/protection/Basic.html), [Command-Query Separation](https://martinfowler.com/bliki/CommandQuerySeparation.html)): write only the specification file, scenarios file, plan folder, "Investigate" Open Design project, and external scratch probes, leaving repo files, VCS, settings, services, and memory untouched (returning memory candidates).

- Treat every request or later message to fix, change, or ship something as a requirement to record; execute work beyond the plan only when explicitly named. When intent is ambiguous, ask before starting with "write it into the specification as a requirement" recommended first.
- Obtain "hard_rules" approval before running any paid planning probe.

Answer factual or diagnostic requests via `/ask`; direct already-specified work to `/execute`.

## Separate the problem

1. Separate the underlying problem from the proposed solution, recording proposals as desired behavior and seeking simpler mechanisms ([Occam's razor](https://plato.stanford.edu/entries/simplicity/)).
2. Resolve scope signals: `all` (explicit scope and exclusions), `just`/`simple` (downstream callers, migrations, APIs, tests), regressions (introducing commit and sibling sites), new capabilities (dependencies, cost, existing primitives), and desired behavior (owner, threshold, constraints).

## Investigate

1. Verify every required capability at `file:line` on the target revision or record bounded failed searches ([Closed-world assumption](https://plato.stanford.edu/entries/logic-nonmonotonic/)).
2. Verify external libraries, services, and standards via investigation's "Checking external claims".
3. Trace callers, migrations, API compatibility, tests, scope boundaries, and technical blockers.
4. When the specification adds or changes a screen or user interaction, load the ui-design skill first to settle the task and object model ("Task and object model"), screen boundaries ("Screen boundaries and navigation"), one-sentence purpose, and sum-type display plus mutation states ("Display and interaction states"). When it needs a visual design and the Open Design MCP tools are available, explore structural candidates when layout is open ("Structural exploration") and produce and refine the design following the open-design skill. Record the project ID and artifact file paths, and copy the accepted bundle and measured screenshots into `design/` inside the plan folder when a plan folder is prepared. When the user supplies an existing Open Design project, record its ID and paths and save its bundle and screenshots the same way. Without those tools, apply ui-design to specify sum-type states, layout constraints, and rejected structural options, and name the missing visual artifact as a gap.

## Decide the design

1. Compare at least two viable shapes (including no-op or existing primitives) per code-design's "Comparing design shapes".
2. Settle empirical branches (performance, unfamiliar APIs, UX feel) with two or three scratch prototypes; for UX feel, follow ui-design's "Structural exploration", render across desktop and narrow viewports, and compare captures side by side.
3. When the testing skill's "Choosing the method" calls for model checking a design, write the TLA+ model in the scratch directory and run TLC ([Temporal logic of actions](https://lamport.azurewebsites.net/pubs/lamport-actions.pdf), [Model checking](https://www.cs.cmu.edu/~emc/papers/Books%20and%20Edited%20Volumes/Model%20Checking.pdf)) before writing the specification. Include stateful UI mutation, undo, and focus flows in TLC, and check multi-rule or UI layout and token-contrast constraints with `z3` for counterexamples ([Satisfiability modulo theories](https://en.wikipedia.org/wiki/Satisfiability_modulo_theories)). Save the model beside the spec, record TLC invariants, bounds, state counts, and counterexamples, and add a task committing model and check.
4. Cut unrequested additions lacking concrete user loss ([YAGNI](https://martinfowler.com/bliki/Yagni.html)) and generalize only at three cases.
5. Specify observable behavior, contracts, and constraints; leave internal names and algorithms to implementers.

## Resolve every unknown

Eliminate all open questions before writing ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/)), ranking user questions by shape impact, reversal cost, and scope:

- Repo facts: verify at `file:line`.
- External claims: "Checking external claims".
- Runtime behavior: scratch probe.
- Reversible design choices: adopt recommended option and record tradeoffs.
- Irreversible designs, user-only facts, or "hard_rules"-gated actions: ask now with the recommended option first, executing approved probes immediately.
- User-declined choices or unrunnable probes: encode "Conditional decisions".

## Conditional decisions

Pre-commit all outcomes so implementers never pause to ask ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/)): state the unsettled question and blocker, the deciding observation/command, the next action for every outcome, and a first task whose check exits 0 only once the observation is recorded.

## Acceptance criteria and scenarios

Format every criterion as `Criterion:` and `Falsification:` with a concrete disproving observation (never `none` or `not applicable`; [Falsifiability](https://plato.stanford.edu/entries/popper/)), and run its check on the base revision first to confirm failure for the missing behavior ([Severe testing](https://errorstatistics.com/2018/10/16/tour-guide-mementos-excursion-1-tour-i-of-how-to-get-beyond-the-statistics-wars/)).

Keep user-side acceptance scenarios out of the specification and hidden from implementers ([Holdout scenarios](https://factory.strongdm.ai/)):

1. Dispatch a fresh-context subagent given only the specification, repository, and format below (never write scenarios yourself).
2. It writes `<YYYYMMDD>-<slug>.scenarios.md` beside the spec starting with `CANARY-<16 random hex>`, split into a verification set (`V1`, `V2`, ...) and a test set (`T1`, `T2`, ...; [Reusable holdout](https://arxiv.org/abs/1506.02629)) with title, steps, and pass/fail observation.
3. Receive only IDs and titles, verify non-empty existence via `test -s` without reading the file, and cite the path and per-task test-set query cap (default three) in the specification.

## Write the specification

Omit empty sections:

- Summary (one-sentence request, problem, outcome, rationale) and Current state (verified capabilities/limits).
- Functional requirements (`FR-001`, mandatory/optional with reason, `Criterion:`/`Falsification:`; for stateful/concurrent/recovery rules, specify states, invariants, allowed transitions, concrete [Refinement mapping](https://lamport.azurewebsites.net/pubs/refinement.pdf), and for each invariant the simplest broken implementation it must reject) and measurable Non-functional requirements.
- Technical specification (decisions, rationale, scope, rejected alternatives, contract changes), Constraints, and Decisions (user answers, reversible defaults, conditional decisions).
- Visual design contract (when Open Design exists): project ID, artifact paths, and `<plan>/design/` paths as the binding visual source ([Design by Contract](https://se.inf.ethz.ch/~meyer/publications/computer/contract.pdf)), planned substitutions, and a visual-fidelity acceptance criterion whose falsification is any undocumented layout, style, component, state, or copy diff.
- Test requirements (observable checks per requirement in the form "Choosing the method" selects) and "Fact-check" table.
- Parallel task breakdown: phases, non-overlapping owned files, dependencies, check commands, references (`design/` for Open Design UIs), constraints, and the proof it needs: a test in the form the testing skill's "Choosing the method" selects, an artifact check, or a measurement. Size PR splits per pull-request's "Size".

## Fact-check

Independently verify every factual claim (`file:line`, counts, commands, URLs, quotes, revisions, absence claims) in the specification and plan folder ([ICD 203 analytic standards](https://archive.dni.gov/files/documents/ICD/ICD-203.pdf)):

1. Tabulate `ID | claim | source | evidence tag | verdict`.
2. Have a fresh verification agent re-check every source/command (using independent sources via [Lateral reading](https://stacks.stanford.edu/file/druid:yk133ht8603/Wineburg%20McGrew_Lateral%20Reading%20and%20the%20Nature%20of%20Expertise.pdf) for external claims and reporting absence search commands), returning `verified`, refuted with correction, or `unverifiable`.
3. Correct refuted claims, resolve `unverifiable` ones per "Resolve every unknown", re-verify edits, and report total, verified, refuted, and unverifiable counts.

## Check before returning

1. Confirm verified premises (or explicit task blockers), considered simpler alternatives, observable criteria, zero `open`/`unresolved`/`TBD` items, and complete conditional decisions.
2. Run a fresh-context [Premortem](https://hbr.org/2007/09/performing-a-project-premortem) refuting load-bearing premises against source ("Refutation"), folding surviving objections into the specification.
3. Complete "Fact-check", then run `prose-lint` and technical-writing's "Cold read" on the specification, naming both in your reply.

## Specification file

Write `${XDG_STATE_HOME:-$HOME/.local/state}/specs/<repo-without-dot-git>/<YYYYMMDD>-<slug>.md` outside all repositories as the plan of record, except that the plan folder supersedes it for the run it prepares ([DRY](https://www.artima.com/articles/orthogonality-and-the-dry-principle)); report both specification and scenarios absolute paths.

## Plan folder

For every git repository, prepare `<git-common-dir>/.reinloom/plan/<slug>/`; the run reads and updates the folder in place of the specification, satisfying L1-L9:

1. L1: all run state lives in plan files (`progress.md` tracks position) and every round rereads them ([DRY](https://www.artima.com/articles/orthogonality-and-the-dry-principle), [Crash-only software](https://www.usenix.org/legacy/events/hotos03/tech/full_papers/candea/candea.pdf)).
2. L2: every item has an idempotent check command failing on base and exiting 0 when done ([Idempotence](https://www.rfc-editor.org/rfc/rfc9110#section-9.2.2)).
3. L3: only the operator edits check commands and `done.sh`, stated in README and brief ([Goodhart's law](https://www.rba.gov.au/publications/rdp/1983/pdf/rdp8301.pdf)).
4. L4: before the run, `preregistration.md` fixes hypothesis, metric, numeric stop caps (daily cost cap and rounds-without-progress cap), and control-limit derivation ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/)).
5. L5: each round appends one line with model, prompt rev, base rev, and metrics to `log-YYYY-MM.md`; new control intervals start only on model changes ([Control chart](https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc31.htm)).
6. L6: out-of-limit metrics halt adoption and queue special-cause investigation in `pending.md` ([Jidoka](https://global.toyota/en/company/vision-and-philosophy/production-system/)).
7. L7: every merge and daily check reruns finished item checks and scenarios, returning immediately to any failed item.
8. L8: scenarios split verification and capped test sets, logging query counts each round ([Reusable holdout](https://arxiv.org/abs/1506.02629)).
9. L9: stages isolate one change class with a number of days of measurement before the next (or justify one stage; [Method of difference](https://www.gutenberg.org/cache/epub/27942/pg27942.txt), [PDSA cycle](https://deming.org/explore/pdsa/)).

Setup: `cp -RL` `${XDG_DATA_HOME:-$HOME/.local/share}/reinloom-long-run/template/` to a fresh `<git-common-dir>/.reinloom/plan/<slug>/` (`git -C <repo> rev-parse --path-format=absolute --git-common-dir`) and `chmod -R u+w` (reporting if template is absent while still stating L1-L9). Populate `README.md` (purpose, workdir, completion, settled decisions, constraints, spec path, Open Design paths/substitutions), stage-prefixed `items.md`, operator-only `preflight.md`, `preregistration.md` (leaving `control-limits.md` for round 10), and `brief.md` (omitting scenarios path from implementer kickoffs). Run `done.sh <working directory>` and confirm it exits nonzero, then report the plan folder's absolute path.
