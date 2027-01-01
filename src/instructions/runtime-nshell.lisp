(instructions "runtime-nshell"
  :targets ("claude-code" "codex")
  :max-bytes 900
  (section "nshell_runs"
    "nshell MCP `run` takes only `lang=sh`. Each run starts in the session's start directory, and `cd` and `export` do not persist. When working elsewhere, such as in a worktree, start the input with `cd /absolute/path &&` and keep it in the foreground. Pass `timeout` (seconds, at most 1200) for work over five minutes. Work over 1200 seconds is the exception that runs in the native shell's background.

A refusal reading \"nshell runs in … start the input with `cd <absolute path> &&`\" names only the working directory: add that `cd` and run once more. This exception covers that message alone; every other refusal follows the refusal rules."))
