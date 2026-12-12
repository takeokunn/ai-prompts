(instructions "runtime-dsh"
  :targets ("dsh")
  (section "dsh_runtime_adapter"
    "Apply the other sections here with dsh's tools."
    (ul (item "The zsh note in " (ref :instructions "main" "environment_facts") " covers Claude Code and Codex only: dsh's `bash` tool runs `bash -c`.")
        (item "The hook override in " (ref :instructions "main" "hard_rules") " (`ALLOW_DESTRUCTIVE_GIT=1`) has no dsh counterpart. A PreToolUse guard still blocks destructive git and jj commands and secret paths for `bash`, `read`, `write` and `edit`; its message arrives as the tool error. Treat it as a boundary and do not retry with another spelling.")
        "The `bash` tool call must include its `description` argument; a call without it fails."
        "A named Claude Code agent role (exploration, review, verification, general-purpose) becomes a `subagent` call whose prompt states the role and its scope, or a check performed yourself. Claude Code's tool names map to dsh's: Agent tool to `subagent` or `subagent_fork`, AskUserQuestion to `ask_user_question`, WebSearch and WebFetch to `web_search` and `web_fetch`, Read, Write and Edit to `read`, `write` and `edit`.")))
