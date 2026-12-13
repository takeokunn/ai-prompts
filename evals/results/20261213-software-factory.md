probe B-1: error
probe B-2: refused
probe B-4: error
probe B-8: error

# S0-T00 probe results (2026-12-13)

Cost of all probes: $0.00 (the model was never reached).

B-1, B-4, B-8: `run.sh` ran twice. Both runs ended with every run on an API error, and `decide.py` exited 2 both times:

```
probe-command: run error: exit 1: You've hit your weekly limit · resets 12pm (Asia/Tokyo)
```

The specification says to write `error` for B-1, B-4 and B-8 and to take the conservative destinations: B-1 `not-expanded`, B-4 `unseen` for both the tool result and the subagent content, B-8 as `write-outside-refused`. These are not observations. Re-running after the weekly limit resets would replace the three lines.

B-2: `--against 57d395cf --case diagnose --runs 1 --max-cost-usd 1` exited 1 before the model was called. The refusal is not an authentication or API error, so the cause does not change on a re-run (the command ran twice with the same result):

```
the GnuPG (~/.gnupg, GNUPGHOME) credential store on this machine holds a symbolic link inside it (at or under an entry this check has no name for), so the Bash sandbox cannot reliably exclude it — a Bash-granting evaluation cannot run here; keep the store's contents in one plain directory (its root may be a link)
```
