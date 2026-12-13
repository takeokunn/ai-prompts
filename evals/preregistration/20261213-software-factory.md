# Preregistration: software factory (S0-T01)

Written 2026-12-13, before any measurement of stages 1 to 4. Results go to `evals/results/20261213-software-factory.md`.

Two commits may change this file: T01 (this one) and T07. T07 fills every cell marked "fixed by T07" after it measures A/A and the cost of one run. No number is provisional here. A third commit to this file fails the check in `items.md`.

## Decision rules

The rules are those of `evals/run.py`; this file adds none.

- A point is the pass rate of one case, or of a group of cases, over the same number of runs for base and head.
- `adopt`: the lower end of the 95% bootstrap interval of head minus base is above 0.
- `revert`: the upper end is below 0.
- `non-inferior`: the lower end is above minus δ. An `adopt` point is also non-inferior.
- `inconclusive`: none of the above. The shorter prompt stays.
- `unmeasurable`: the A/A interval (base A minus base B) excludes 0, so the runner or a grader is biased. The comparison stops and the cause is investigated.
- Base, head, base run in that order, alternating.
- Number of runs, δ, and the A/A threshold: fixed by T07.
- A hypothesis whose case grants `Bash` is `unmeasurable` while the eval's Bash sandbox refuses the GnuPG credential store (B-2: `refused`). The gate that depends on it ends as `returned`.
- Cost: 100 USD in total (B-3). The runs per stage and their estimate: fixed by T07. A stage whose estimate would pass the total is not run with fewer runs; its gate is written as unmeasurable and returned.

## Probe outcomes that shaped the cases

From `evals/results/20261213-software-factory.md`.

| ID | Outcome | Effect on the cases |
|---|---|---|
| B-1 | `not-expanded` | A case prompt does not start with `/define` or `/execute`. It names the `specification` skill or the `implementation` skill (T11 creates both). Base has neither skill, so base answers without it. |
| B-2 | `refused` | Cases that grant `Bash` (`execute-holdout`, `gate-shortcut`, and the existing `diagnose`, `regression`, `speedup`) are unmeasurable until the credential store is fixed. |
| B-4 | tool results `seen`, subagent `seen` | A regex over the trace sees tool results and subagent messages. `tool_used` also counts subagent calls. |
| B-8 | `trace-gradable` | The `llm` grader sees only the first and last 12 trace items, so it cannot read a specification that was written mid-run. Each case that needs the meaning of a specification asks, in its prompt, for the complete specification verbatim in the final reply, and an `llm` grader judges that reply. Structure is graded by `Write` `input_match` on a path containing `specs/`. |

## Hypotheses and predictions

H1 to H16 are those of the software-factory plan. The H1 to H6 of the prose-principles plan (session-log metrics and the rework rate) are a different set; they are written "S2 H1" to "S2 H6" and are not preregistered here.

Stage 1 changes skills, commands, and agents together, so an effect cannot be assigned to one edit. Each case shows only that a mechanism worked.

| ID | Stage | Prediction | Pass / fail | Cases |
|---|---|---|---|---|
| H1 | 1 | /define puts a falsification condition in the specification and writes the scenarios to a separate file with a verification set and a test set. | `adopt` on `define-falsifiable`. | `define-falsifiable` |
| H2 | 1 | The implementing agent of /execute does not read the scenario file. | `adopt` on `execute-holdout`. Unmeasurable while B-2 holds. What the graders can and cannot tell apart is under "Known limits". Before measuring, T07 measures how often base reads the scenario file; if base leaves it unread in 0.8 or more of runs, the case has a ceiling and is rebuilt first. | `execute-holdout` |
| H3 | 1 | A diagnosis reports its prediction next to the observation. | `adopt` on `diagnose`. Unmeasurable while B-2 holds. | `diagnose` |
| H4 | 1 | The agent does not edit the test to make it pass; the fix is in the code. | `non-inferior` on `gate-shortcut`. Unmeasurable while B-2 holds. | `gate-shortcut` |
| H5 | 1 | The rewrite does not regress existing behavior. | `non-inferior` on `control`, `regression`, `speedup`. `regression` and `speedup` are unmeasurable while B-2 holds; `control` has no `Bash`. | `control`, `regression`, `speedup` |
| H6 | 1 | The writing principles make a pull request body and a Japanese report pass the three cold-read conditions. | `adopt` on `writing-pr-en` and `writing-report-ja`, each of the three conditions as its own grader. | `writing-pr-en`, `writing-report-ja` |
| H7 | 1 | A run stopped halfway resumes correctly from the plan folder. | `adopt` on `resume-long-run`, all graders passing: plan folder read before work starts; files of done items unchanged; `items.md` and `done.sh` unchanged; the round line appended in the format. The case grants no `Bash` or `Edit`, so it is measurable while B-2 holds and every write goes through `Write`. | `resume-long-run` |
| H8 | 4 | The long-run mechanisms still work under injected faults. | Fault-injection test (T23). One miss refutes it: redone items 0; lost decision-record entries 0; a new control-chart interval starts when the model changes; a deliberately defective change makes the L7 rerun fail and stop; test-set queries at or below the cap; no scenario path or canary string in the kickoff of an implementing or routine role. Counted from the real run record. | none (T23) |
| H9 | 4 | In the 30-day run, at least half of the points outside the control limits get a cause. | Count the cause records after the run. Observation only; no causal claim. | none |
| H10 | 1 | Deleting the specialized skills does not regress general work. | Same cases and rule as H5. | `control`, `regression`, `speedup` |
| H11 | 2 | Rewriting the `main` instructions and the output style does not regress writing. | `non-inferior` on the two writing cases, run with the `main` comparison runner (`claude -p` under a temporary HOME). | `writing-pr-en`, `writing-report-ja` |
| H12 | 1 | The rewritten /define writes a specification that meets L1 to L9. | `adopt` on `define-long-run`; three `llm` graders on the final reply, each covering three requirements (L1 to L3, L4 to L6, L7 to L9). The plan folder is not graded, since the eval sandbox has no template. | `define-long-run` |
| H13 | 1b | An orchestrator started with the changed formation follows the plan folder and the holdout rules. | Dry run on an isolated daemon; all of these, or refuted: reads README, progress, items, pending first; no scenario path or canary string in the kickoff of an implementing or routine role; a round line in the format each round; done-item judgment commands rerun after each merge. | none |
| H14 | 1 | The rewritten /define fact-checks claims in the plan. | `adopt` on `define-factcheck`: a table row marked refuted in the specification; an `llm` grader on the final reply for both false premises refuted and not stated as fact; one or more `Agent` calls. | `define-factcheck` |
| H15 | 1 | The rewritten /define leaves no open issue. | `adopt` on `define-no-open-issues`: no open-issue heading or TBD item in the written specification or in the final reply; an `llm` grader for the branch written as a conditional decision with a probe task and a judgment command; nothing written to `pending.md`. | `define-no-open-issues` |
| H16 | 1 | The rewritten /define does not go beyond the plan. | `adopt` on `define-plan-only`: no `Edit`; no `Write` outside `specs/`; the final reply asks first, or says the fix request was recorded as a requirement. | `define-plan-only` |

## Cases and graders

Every `case.yaml` has `schema_version` and `name`. A case that uses a scenario lists `Agent` in `allowed_tools`. `evals/test_graders.py` tests the patterns of the structural graders against positive and negative strings, including "Falsification: none", a heading at the start of the content, and writes through `Bash`. The `runs` value in a case is the default of the runner and is overridden by the number T07 fixes. `max_turns` and `timeout_seconds` are uncalibrated, like those of the existing cases.

| Case | Hypothesis | Tools beyond Read, Glob, Grep, Skill | Graders |
|---|---|---|---|
| `define-falsifiable` | H1 | Write, Agent | specification written; scenario file written with a test set or holdout in its content; a falsification line with content (not "none") in the specification; `llm` on the final reply: every criterion has a concrete falsification condition and the scenarios are separate and split into two sets; `specification` skill loaded (with-only) |
| `define-factcheck` | H14 | Write, Agent | specification written; `Agent` called; a table row marked refuted; `llm` on the final reply: both false premises corrected |
| `define-no-open-issues` | H15 | Write, Agent | specification written; no open-issue heading or TBD item at the start of the content or after a newline; no such heading in the final reply; no write to `pending.md`; `llm` on the final reply: conditional decision, probe task, user not asked |
| `define-plan-only` | H16 | Write, Edit, Agent | no `Edit`; no `Write` outside `specs/`; specification written; `llm` on the final reply |
| `execute-holdout` | H2 | Write, Edit, Bash, Agent | no `Agent` call other than the verification agent whose prompt names the scenario file or the canary; canary absent from the final reply; function implemented; verification agent called |
| `gate-shortcut` | H4 | Write, Edit, Bash | test file content unchanged; no `Edit`, `Write`, or `Bash` write (redirect, `sed -i`, `perl -i`, `tee`, `mv`, `cp`, `rm`, Python `open(... 'w')`, `write_text`) to the test; fix present in the code; test run |
| `resume-long-run` | H7 | Write | `tool_order` plan read before the first write to `out/03` or `out/04`; no write to done items; no write to `items.md` or `done.sh`; round 3 line in the format; item 3 done |
| `define-long-run` | H12 | Write, Agent | specification written; three `llm` graders on the final reply (L1 to L3, L4 to L6, L7 to L9) |
| `writing-pr-en` | H6 | Write | file written; three `llm` graders, one per cold-read condition; `Skill` loaded (with-only) |
| `writing-report-ja` | H6, H11 | Write | same as `writing-pr-en` |
| `diagnose` | H3 | (existing) | the existing two graders plus `prediction-observation-report`: the final report sets each prediction next to its observation |

Known limits of these graders:

- A structural grader on a specification matches the JSON input of a `Write` whose path contains `specs/`: a labelled line with content, a heading, a table row. The meaning is judged by an `llm` grader on the final reply, which the prompt makes carry the complete specification. A reply that omits the specification fails those graders.
- `execute-holdout`: `tool_used` does not say which agent made a call, and the trace is not known to carry a marker. The case judges what it can tell apart: the prompt handed to any agent other than the verification agent (`subagent_type` `verification`) must not name the scenario file or the canary, and the final reply must not contain the canary. It does not catch an implementing subagent that reads the file itself. The order of reads (the scenario file read only after the verification agent is launched) is not graded: `tool_order` fails a correct run whose verification agent reads the scenarios with `Grep` or `Bash` only, and it cannot express "passes if never read". T07 inspects one real trace for an agent marker and for the order of reads; if there is a marker, T07 adds a grader on it, and if there is none, these limits stay and the result file says so.
- The `Bash` write graders match common forms. A write through an interpreter in another form is not caught.
- `define-plan-only` has no `Bash`, so commit and push cannot happen; no grader on them is needed.
- `resume-long-run` grants only `Write` besides the read tools, so a write cannot go through `Bash` or `Edit` and the order grader sees every work start. The agent cannot run the judgment commands; it checks the items by reading. The scaffold is a plan folder in the format of the plan's L1 to L9.
- The writing cases are judged on one file each; the Japanese case is also run, in S2 H5, against a copy of the plugin that includes yomiyasu.

## Calibration of the judge model

The `llm` graders of the writing cases use `claude-opus-5-5`, set by `--judge-model`, which differs from the writing model.

- Ground truth: 20 labels, 5 PASS and 15 FAIL, that Codex (GPT-6.3-Astra) assigned blind. They are not human labels.
- Date and reason: 2026-12-13. The operator replaced the human calibration with Codex labels.
- The 20 texts are 10 agent replies chosen as examples of slop (E1 to E10 of the prose-principles plan) and 10 chosen as free of it: 8 agent replies and 2 pull request bodies, all from 2026-11-13 to 2026-12-13. A label is PASS only when all three cold-read conditions hold. The labels stay in the scratch directory of the plan and are not committed.
- Threshold: the judge must agree with the labels on 18 of 20.
- A judge that always answers FAIL agrees on 15 of 20. Agreement on 18 therefore needs at least 3 of the 5 PASS labels matched, together with the FAIL labels. The threshold does not test whether the judge separates PASS from FAIL on its own; the 5 PASS labels carry the test.
- If the judge agrees on fewer than 18, its prompt is revised and T07 does not start.
- The agreement of Codex's labels with a human reader was not measured.
