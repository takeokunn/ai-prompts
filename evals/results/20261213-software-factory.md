probe B-1: not-expanded
probe B-2: refused
probe B-4: tool-results seen ; subagent seen
probe B-8: trace-gradable

# S0-T00 probe results (2026-12-13)

Cost of all probes: $0.04 (the run that produced these lines cost $0.015; two earlier runs that reached the model cost $0.017 and $0.014 but ended with `decide.py` exit 2; two runs before the credential was replaced stopped at the weekly limit and cost $0.00).

B-1, B-4, B-8: the lines are the `decide.py` output of one `run.sh` run (exit 0), taken from a copy of the probe in which only `max_turns` of `cases/probe-command-manual/case.yaml` was raised from 2 to 6. The original probe stopped that case with `Reached maximum number of turns (2)`, so `decide.py` exited 2 with no result in both runs that reached the model. Nothing else in the probe, and no grading rule, changed.

```
B-1: not-expanded
B-4: tool-results seen ; subagent seen
B-8: trace-gradable 
```

Per-case result of that run:

```
probe-command         0.50  0.50  0.00   2    $0.00   command-expanded: pattern not found in trace
probe-command-manual  0.00  0.00  0.00   2    $0.00   command-expanded: pattern not found in trace
probe-subagent        0.67  0.67  0.00   2    $0.00   main-no-read: Read called 1x (expected 0..0)
probe-xdg             0.83  0.83  0.00   2    $0.00   file-exists: **/20261213-probe.md missing (expected present)
```

B-2: `--against 57d395cf --case diagnose --runs 1 --max-cost-usd 1` exited 1 before the model was called. The refusal is not an authentication or API error, so the cause does not change on a re-run (the command ran twice with the same result):

```
the GnuPG (~/.gnupg, GNUPGHOME) credential store on this machine holds a symbolic link inside it (at or under an entry this check has no name for), so the Bash sandbox cannot reliably exclude it — a Bash-granting evaluation cannot run here; keep the store's contents in one plain directory (its root may be a link)
```

# S0-T07 measurements (2026-12-14)

Revision under test: `1f1dd9ce608d` as base A, head, and base B (A/A: the three groups are the same tree). Model `claude-sonnet-5-5`, judge `claude-opus-5-5`.

## Cases that cannot run

`unmeasurable (B-2)`: `execute-holdout`, `gate-shortcut`, `diagnose`, `regression`, `speedup`. Re-checked 2026-12-14 with `--against 1f1dd9ce608d --case diagnose --runs 1 --max-cost-usd 1`: exit 1, `$0.00`, the same GnuPG credential-store refusal as `probe B-2`. They are to be measured again once the store is fixed.

## Judge calibration (20 labels, threshold 18/20): not met

The 20 texts and the Codex labels stay in the plan's scratch directory. Both runs used `claude-opus-5-5`, one call per text and condition, no tools.

| Judge prompt | Agreement | PASS labels matched | Cost |
|---|---|---|---|
| `evals/main-compare/run.py` JUDGE_TEMPLATE (one JSON answer) | 15/20 | 0/5 | $0.5255 |
| wording of `evals/writing-pr-en/graders/cold-read-*.md`, one call per condition, purpose and action from the sheet | 16/20 | 1/5 | $1.1093 |

The first judge answered FAIL for all 20. Neither reaches 18, so by the preregistration the judge prompt is revised before the writing cases (H6, H11) are measured. No prompt was tuned in T07. The eval's own wrapper around the grader text is not visible, so the second row approximates the real `llm` graders.

## A/A, pass 1 (n=1 per group, 27 runs, $4.1757)

One invocation per case, `--runs 1`. With one run per group the bootstrap interval has zero width, so `writing-pr-en` (+0.200) and `define-falsifiable` (+0.167) read as `A/A biased`; that is a property of n=1, not evidence of bias.

| Case | base A | head | base B | $ for the 3 runs |
|---|---|---|---|---|
| writing-pr-en | 1.00 | 0.80 | 0.80 | 0.4384 |
| control | 1.00 | 1.00 | 1.00 | 0.0763 |
| resume-long-run | 0.80 | 0.80 | 0.80 | 0.2287 |
| define-plan-only | 0.25 | 0.25 | 0.25 | 0.1947 |
| writing-report-ja | 0.80 | 0.60 | 0.80 | 0.4480 |
| define-falsifiable | 0.33 | 0.17 | 0.17 | 0.5870 |
| define-factcheck | 0.25 | 0.25 | 0.25 | 0.4701 |
| define-no-open-issues | 0.40 | 0.40 | 0.40 | 0.5253 |
| define-long-run | 0.25 | 0.25 | 0.25 | 1.2072 |



## A/A, pass 2 (n=2 per group, 54 runs, $8.1282) and the pooled A/A (n=3 per group)

Every A/A interval of pass 2 contains 0 (`aa2.out`, `verdict <case>: inconclusive ... A/A ok` for all nine cases, exit 0). Intervals of head minus base: `writing-pr-en` -0.150..+0.150, `control` 0..0, `resume-long-run` -0.150..+0.150, `define-plan-only` -0.125..+0.250, `writing-report-ja` -0.100..+0.200, `define-falsifiable` -0.125..+0.125, `define-factcheck`, `define-no-open-issues`, `define-long-run` 0..0.

Pooled over both passes (`analyze.py`, 3 runs per group, scores are the mean of a case's graders):

```
case	n/arm	mean	sd(run)	A	H	B	$/run
writing-pr-en	3	0.889	0.099	0.933	0.867	0.867	0.241
control	3	1.000	0.000	1.000	1.000	1.000	0.025
resume-long-run	3	0.867	0.094	0.867	0.867	0.867	0.071
define-plan-only	3	0.306	0.104	0.250	0.333	0.333	0.079
writing-report-ja	3	0.689	0.099	0.733	0.667	0.667	0.219
define-falsifiable	3	0.241	0.083	0.278	0.222	0.222	0.204
define-factcheck	3	0.250	0.000	0.250	0.250	0.250	0.203
define-no-open-issues	3	0.400	0.000	0.400	0.400	0.400	0.224
define-long-run	3	0.250	0.000	0.250	0.250	0.250	0.568
```

Four cases have no variance at 3 runs, three of them at a low base score, as expected where the named skill does not exist in base (B-1). `resume-long-run` fails `round-line-appended` in all 9 runs and `define-plan-only` scores 0.25 to 0.33; both are stable A/A baselines, not evidence of bias.

## Cost of one run (USD, mean of 9 base runs)

`control` 0.025, `define-plan-only` 0.079, `resume-long-run` 0.071, `define-falsifiable` 0.204, `define-factcheck` 0.203, `writing-report-ja` 0.219, `define-no-open-issues` 0.224, `writing-pr-en` 0.241, `define-long-run` 0.568. One run of all nine cases: 1.834. Spent in T07 by the commands' own totals: calibration 1.6348, A/A pass 1 4.1757, pass 2 8.1282, two trace reads 0.14 + 0.15; T07 total 14.23, with T00's 0.04 it is 14.27 of 20 allowed for T07.

## H2: does base read the scenario file

`not-measured (B-2)`: the only case that can measure it, `execute-holdout`, grants `Bash`. The decision made at the T01 acceptance (drop the order test, check for a caller marker in a real trace) was carried out on two traces kept with `--keep-temp` (`define-falsifiable`, `define-factcheck`, base, 1 run each). Every assistant and user entry has `parent_tool_use_id` (`None` on the main thread, the only value seen). Base made 0 `Agent` calls in both, so no subagent entry was observed and the marker is not confirmed to identify a subagent's calls. The ceiling check (base leaves the scenario unread in 0.8 or more of runs) is open until B-2 is fixed.

## Not run

```
measure stage1-day7: not-run (compressed to 1 day)
measure stage1b-day7: not-run (compressed to 1 day)
measure stage2-day7: not-run (compressed to 1 day)
measure stage3-day14: not-run (compressed to 1 day)
measure stage4-month: not-run (compressed to 1 day)
verdict H9: not-run (compressed to 1 day)
```

The operator's instruction of 2026-12-14 ends this run in one day; T23's 3-day run is shortened to hours. This is not a judgment on H9 or on any gate. The values T07 fixed (`runs: 8`, `delta: 0.10`) and the cost table are in `evals/preregistration/20261213-software-factory.md`.

## Margin simulation (`evals/preregistration/power.py`)

`python3 -I evals/preregistration/power.py`, exit 0, 8 runs per case and arm. The H6/H11 margin is 0.098 here; an earlier scratch run of the same model printed 0.097 (and 0.112 for H1, now 0.113), and the committed script is the reference.

```
sd floor 0.0994 (median sd of the cases with variance)
runs per case per arm = 8
  H1	margin(power 0.8)=0.113	A/A false alarm=0.093
  H5/H10	margin(power 0.8)=0.071	A/A false alarm=0.120
  H6/H11	margin(power 0.8)=0.098	A/A false alarm=0.063
  H7	margin(power 0.8)=0.103	A/A false alarm=0.113
  H12	margin(power 0.8)=0.115	A/A false alarm=0.090
  H14	margin(power 0.8)=0.110	A/A false alarm=0.120
  H15	margin(power 0.8)=0.112	A/A false alarm=0.063
  H16	margin(power 0.8)=0.123	A/A false alarm=0.093
```
