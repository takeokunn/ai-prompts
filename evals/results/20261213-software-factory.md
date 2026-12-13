probe B-1: error
probe B-2: refused
probe B-4: error
probe B-8: error

# S0-T00 probe results (2026-12-13)

Cost of all probes: $0.03 (two `run.sh` runs after the credential was replaced, $0.017 and $0.014; the earlier two runs stopped at the weekly limit and cost $0.00).

B-1, B-4, B-8: `run.sh` ran four times. The first two ended on the weekly limit before any model call. After the credential was replaced, the next two reached the model, but `decide.py` exited 2 both times with the same line, because `probe-command-manual` (prompt `/explain HEAD`, `max_turns: 2`) ended with a run error:

```
probe-command-manual: run error: exit 1: Reached maximum number of turns (2)
```

Per-case result of the second of those runs (the other run matches):

```
probe-command         0.50  0.50  0.00   2    $0.00   command-expanded: pattern not found in trace
probe-command-manual  0.00  0.00  0.00   2    $0.00   exit 1: Reached maximum number of turns (2)
probe-subagent        0.67  0.67  0.00   2    $0.00   main-no-read: Read called 1x (expected 0..0)
probe-xdg             0.83  0.83  0.00   2    $0.00   file-exists: **/20261213-probe.md missing (expected present)
```

The specification says to write `error` for B-1, B-4 and B-8 and to take the conservative destinations: B-1 `not-expanded`, B-4 `unseen` for both the tool result and the subagent content, B-8 as `write-outside-refused`. These are not observations. The `error` comes from the probe's turn limit on the manual-command case, not from the credential; changing the probe is outside T00.

B-2: `--against 57d395cf --case diagnose --runs 1 --max-cost-usd 1` exited 1 before the model was called. The refusal is not an authentication or API error, so the cause does not change on a re-run (the command ran twice with the same result):

```
the GnuPG (~/.gnupg, GNUPGHOME) credential store on this machine holds a symbolic link inside it (at or under an entry this check has no name for), so the Bash sandbox cannot reliably exclude it — a Bash-granting evaluation cannot run here; keep the store's contents in one plain directory (its root may be a link)
```
