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
