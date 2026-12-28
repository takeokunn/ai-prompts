---
name: specification
description: Discover the true goal and produce a specification, scenarios, and plan folder. Use for /define or a request to specify work before implementation.
---

## Stay within the plan

Make every judgment here, on the strongest model, so that a run of cheap models only follows steps. Write only the specification, scenarios, plan folder, "Investigate" Open Design project, and external scratch probes; leave repo files, VCS, settings, services, and memory untouched and return memory candidates ([Principle of least privilege](https://web.mit.edu/Saltzer/www/publications/protection/Basic.html)).

- Record every later message as a requirement and show the message-to-requirement mapping in the specification; execute work beyond the plan only when explicitly named.
- Obtain "hard_rules" approval before running any paid planning probe.

Answer factual or diagnostic requests via `/ask`; direct already-specified work to `/execute`.

## Order of work

Shorten the critical path ([Amdahl's law](https://www3.cs.stonybrook.edu/~rezaul/Spring-2012/CSE613/reading/Amdahl-1967.pdf)):

1. Run independent investigation, probes, and proofs at the same time. Give bulk reading and command reruns to cheaper agents; keep goals, design, and verdicts.
2. Prototype each risky change in scratch and keep the working patch: it becomes the item's instructions.
3. Freeze the draft, then dispatch scenarios, fact-check, premortem, and card trials together against that copy.
4. Fix the findings once and re-verify only what changed.
5. Set the depth of each check by the loss a miss would cause: proofs, mutants, and independent verifiers for safety, data, permissions, and shared state; the item's own check elsewhere. Run cheap checks on every change and expensive ones once, beside other work ([Jidoka](https://global.toyota/en/company/vision-and-philosophy/production-system/)).
6. Ask for the grants last, in one question.

## Find the true goal

1. Record the literal request verbatim; treat its proposed solution as a candidate means, not the goal ([XY problem](https://xyproblem.info/)).
2. Build a goal chain by asking why each level is wanted ([Goal-oriented requirements engineering](https://doi.org/10.1109/ISRE.2001.948567)). Stop at the highest goal, within five links, that this change can show a success signal for; record the next as context.
3. State the top goal as the progress a named beneficiary wants ([Jobs to be done](https://hbr.org/2016/09/know-your-customers-jobs-to-be-done)).
4. List non-goals and must-be qualities: unstated expectations (existing behavior, cost, safety, compatibility) whose violation would cause rejection ([Kano model](https://doi.org/10.20684/quality.14.2_147)).
5. Attach a question and a success signal to each goal to show whether it was met ([Goal Question Metric](https://en.wikipedia.org/wiki/GQM)).
6. Compare the requested means with simpler or different means reaching the same goal ([Occam's razor](https://plato.stanford.edu/entries/simplicity/)).
7. If the inferred goal changes scope or means, ask the user with the recommended option first. If nobody can answer, keep the requested means and record the alternative as a conditional decision.
8. If it changes neither scope nor means, keep the requested means, and record rejected means.
9. Resolve scope signals: `all` (explicit scope and exclusions), `just`/`simple` (downstream callers, migrations, APIs, tests), regressions (introducing commit and sibling sites), new capabilities (dependencies, cost, existing primitives), and desired behavior (owner, threshold, constraints).

## Investigate

1. Verify every required capability at `file:line` on the target revision or record bounded failed searches ([Closed-world assumption](https://plato.stanford.edu/entries/logic-nonmonotonic/)).
2. Verify external libraries, services, and standards via investigation's "Checking external claims".
3. Trace callers, migrations, API compatibility, tests, scope boundaries, and technical blockers.
4. For screen or interaction changes, load the ui-design skill first to settle "Task and object model", "Screen boundaries and navigation", one-sentence purpose, and "Display and interaction states". With Open Design MCP (or user-supplied projects), run "Structural exploration" when layout is open, refine via open-design, record project ID and artifact paths, and save the accepted bundle and measured screenshots to `<plan>/design/` ([Design by Contract](https://se.inf.ethz.ch/~meyer/publications/computer/contract.pdf)). Otherwise specify sum-type states, layout constraints, and rejected options via ui-design and record the missing visual artifact gap ([Maxim of Quality](https://plato.stanford.edu/entries/implicature/)).

## Decide the design

1. Compare at least two viable shapes (including no-op or existing primitives) per code-design's "Comparing design shapes".
2. Settle empirical branches (performance, unfamiliar APIs, UX feel) with two or three scratch prototypes; for UX feel, follow ui-design's "Structural exploration", render across desktop and narrow viewports, and compare captures side by side.
3. State the contract of any state machine, decision table, permission rule, or ordering constraint in Lean 4 and prove it for every input size, without `sorry` ([Hoare logic](https://en.wikipedia.org/wiki/Hoare_logic)). Map each theorem to the test that ties it to the code, and give the reason for anything left informal. Wording, configuration values, and renames need no proof. In repositories under other owners, keep proofs in the plan folder.
4. When the testing skill's "Choosing the method" calls for model checking a design, write the TLA+ model in the scratch directory and run TLC ([Model checking](https://en.wikipedia.org/wiki/Model_checking)) before proving or specifying it. Include stateful UI mutation, undo, and focus flows, and check multi-rule, layout, and token-contrast constraints with `z3` ([Satisfiability modulo theories](https://en.wikipedia.org/wiki/Satisfiability_modulo_theories)). Save the model beside the spec, record invariants, bounds, state counts, and counterexamples, and add an item committing model and check.
5. Treat requirements serving a recorded goal or must-be quality as requested; cut other unrequested additions lacking concrete user loss ([YAGNI](https://en.wikipedia.org/wiki/You_aren%27t_gonna_need_it)) and generalize only at three cases.
6. Specify observable behavior, contracts, and constraints; settle files, names, and edits in the item cards.

## Resolve every unknown

Eliminate all open questions before writing, ranking user questions by shape impact, reversal cost, and scope:

- Repo facts: `file:line`. Runtime behavior: scratch probe.
- Reversible design choices: adopt the recommended option and record tradeoffs.
- Irreversible designs, user-only facts, or "hard_rules"-gated actions: ask now with the recommended option first, executing approved probes immediately.
- User-declined choices or unrunnable probes: encode "Conditional decisions".

## Conditional decisions

Pre-commit all outcomes so implementers never pause to ask: state the unsettled question and blocker, the deciding observation/command, the next action for every outcome, and a first task whose check exits 0 only once the observation is recorded.

## Acceptance criteria and scenarios

Format every criterion as `Criterion:` and `Falsification:` with a concrete disproving observation ([Falsifiability](https://plato.stanford.edu/entries/popper/)), and run its check on the base revision first to confirm failure for the missing behavior ([Severe testing](https://errorstatistics.com/2018/10/16/tour-guide-mementos-excursion-1-tour-i-of-how-to-get-beyond-the-statistics-wars/)). Run it on the working prototype and on a named wrong artifact too: only the prototype may pass.

Keep user-side acceptance scenarios out of the specification and hidden from implementers ([Holdout scenarios](https://factory.strongdm.ai/)):

1. Dispatch a fresh `verification` agent given only the specification, repository, and format below (never write scenarios yourself).
2. It writes `<YYYYMMDD>-<slug>.scenarios.md` beside the spec starting with `CANARY-<16 random hex>`, split into a verification set (`V1`, `V2`, ...) and a test set (`T1`, `T2`, ...; [Reusable holdout](https://arxiv.org/abs/1506.02629)) with title, steps, and pass/fail observation.
3. Receive only IDs and titles, verify non-empty existence via `test -s` without reading the file, and cite the path and per-task test-set query cap (default three) in the specification.

## Write the specification

Omit empty sections:

- Summary (one-sentence request, problem, outcome, rationale) and Current state (verified capabilities/limits).
- Goal: literal request, goal chain, beneficiary, must-be qualities, non-goals, success signals, and means compared; tag each inferred goal `inferred`.
- Each functional requirement traces to a goal or must-be quality; cut those tracing to neither. Functional requirements (`FR-001`, mandatory/optional with reason, `Criterion:`/`Falsification:`; for stateful/concurrent/recovery rules, specify states, invariants, allowed transitions, concrete [Refinement mapping](https://lamport.azurewebsites.net/pubs/refinement.pdf), and for each invariant the simplest broken implementation it must reject) and measurable Non-functional requirements.
- Technical specification (contract changes, rejected alternatives), Constraints, and Decisions (user answers, defaults, conditional decisions).
- Visual design contract (when Open Design exists): project ID, artifact paths, and `<plan>/design/` paths as the binding visual source ([Design by Contract](https://se.inf.ethz.ch/~meyer/publications/computer/contract.pdf)), planned substitutions, and a visual-fidelity acceptance criterion whose falsification is any undocumented layout, style, component, state, or copy diff.
- "Fact-check" table.
- Parallel task breakdown ("Item cards"): dependencies, check commands, references (`design/` for Open Design UIs), constraints, and the proof it needs: a test in the form the testing skill's "Choosing the method" selects, an artifact check, or a measurement. Size PR splits per pull-request's "Size".

## Fact-check

Independently verify every factual claim (`file:line`, counts, commands, URLs, quotes, revisions, absence claims) in the specification and plan folder ([ICD 203 analytic standards](https://archive.dni.gov/files/documents/ICD/ICD-203.pdf)):

1. Tabulate `ID | claim | source | verdict`.
2. Have a fresh verification agent re-check every source/command (using independent sources via [Lateral reading](https://stacks.stanford.edu/file/druid:yk133ht8603/Wineburg%20McGrew_Lateral%20Reading%20and%20the%20Nature%20of%20Expertise.pdf) for external claims and reporting absence search commands), returning `verified`, refuted with correction, or `unverifiable`.
3. Correct refuted claims, resolve `unverifiable` ones per "Resolve every unknown", re-verify edits, and report total, verified, refuted, and unverifiable counts.

## Check before returning

1. Confirm every functional requirement traces to a goal or must-be quality and every success signal is covered by an acceptance criterion.
2. Confirm verified premises, zero `open`/`unresolved`/`TBD` items, and complete conditional decisions.
3. Run a fresh-context [Premortem](https://hbr.org/2007/09/performing-a-project-premortem) refuting load-bearing premises against source ("Refutation"), folding surviving objections into the specification.
4. Confirm "Fact-check" is complete, then run `prose-lint` and technical-writing's "Cold read" on the specification, naming both in your reply.

## Grants

Settle every approval before launch ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/)):

1. List each operation the items need that "hard_rules" gates, as operation, target, condition, and exact command, in the grant list of `brief.md`. Leave out force pushes to shared branches, others' work, secrets, and spending above the cap.
2. Pass each command to the installed hooks as hook input without executing it, and respell it until they accept it.
3. Ask the user to approve the whole list, and record the answer above it. Remove declined lines and mark their items skipped.

## Item cards

Write `items/<ID>.md` for every item so that a cheap model finishes it without a judgment ([Poka-yoke](https://www.lean.org/lexicon-terms/poka-yoke/)):

- Name the files, the precondition command with its expected output, numbered steps with the exact command or edit and what each prints, where a replacement worker resumes, the check, and an action for each likely failure.
- Attach the tested patch instead of describing an edit, plus the intended result in words for when the patch no longer applies.
- Give an item one outcome and at most one repository. Where judgment cannot be removed, write its decision procedure with an example, or mark the card `model: strong`.
- Run `plan.py lint`, then have the cheapest available model execute at least two cards in scratch; rewrite whatever it had to guess.

Cut items so their `paths` do not overlap. Use `needs` only when the check cannot run without the other result, and gather edits to a shared file into one integration item. Prefer the cut with the shorter longest chain and more items startable at once, record `plan.py stats`, and defer paths that a running plan of the same repository claims ([Amdahl's law](https://www3.cs.stonybrook.edu/~rezaul/Spring-2012/CSE613/reading/Amdahl-1967.pdf)).

## Specification file

Write `${XDG_STATE_HOME:-$HOME/.local/state}/specs/<repo-without-dot-git>/<YYYYMMDD>-<slug>.md` outside all repositories as the plan of record, except that the plan folder supersedes it for the run it prepares ([DRY](https://www.artima.com/articles/orthogonality-and-the-dry-principle)); report both specification and scenarios absolute paths.

## Plan folder

For every git repository, prepare `<git-common-dir>/.reinloom/plan/<slug>/`; the run reads and updates the folder in place of the specification, satisfying L1-L9:

1. L1: all run state lives in plan files and every round rereads them ([Crash-only software](https://www.usenix.org/legacy/events/hotos03/tech/full_papers/candea/candea.pdf)).
2. L2: every item has an idempotent check command failing on base and exiting 0 when done ([Idempotence](https://www.rfc-editor.org/rfc/rfc9110#section-9.2.2)).
3. L3: README and brief state that criteria, thresholds, and `done.sh` are fixed and check commands follow execution-workflow's "Long runs" ([Goodhart's law](https://www.rba.gov.au/publications/rdp/1983/pdf/rdp8301.pdf)).
4. L4: before the run, `preregistration.md` fixes hypothesis, metric, numeric stop caps (rounds without progress per item, and daily cost when the run bills money) that skip the item or resume by themselves, and control-limit derivation.
5. L5: each round appends one line with model, prompt rev, base rev, and metrics to `log-YYYY-MM.md`; new control intervals start only on model changes ([Control chart](https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc31.htm)).
6. L6: out-of-limit metrics halt adoption until the run has investigated the special cause or reverted the last adopted change.
7. L7: every merge and daily check reruns finished item checks and scenarios, returning immediately to any failed item.
8. L8: scenarios split verification and capped test sets, logging query counts each round.
9. L9: stages isolate one change class with a number of days of measurement before the next (or justify one stage; [Method of difference](https://www.gutenberg.org/cache/epub/27942/pg27942.txt)).

Setup: `cp -RL` `${XDG_DATA_HOME:-$HOME/.local/share}/reinloom-long-run/template/` to a fresh `<git-common-dir>/.reinloom/plan/<slug>/` (`git -C <repo> rev-parse --path-format=absolute --git-common-dir`) and `chmod -R u+w` (report an absent template). Populate `README.md`, stage-prefixed `items.md` with its cards, operator-only `preflight.md`, `preregistration.md` (leaving `control-limits.md` for round 10), and `brief.md` (omitting scenarios path from implementer kickoffs). Run `done.sh <working directory>` and confirm it exits nonzero, then report the plan folder's absolute path.
