(instructions "runtime-codex"
  :targets ("codex")
  (section "codex_runtime_adapter"
    "The other sections and the skills were written for Claude Code. Apply them in Codex with Codex tool semantics."
    (ul "When a prompt names a Claude-only mechanism, translate the intent to the Codex tools available in the current session instead of treating the name as a literal requirement."
        "If the user's instructions conflict with a skill's instructions, follow the user's instructions.")
    (section "Tool mapping"
      (table :columns ("Claude Code mechanism" "Codex equivalent")
        (row "Agent tool / sub-agents / subagent_type"
             "`spawn_agent` with a role from the agent catalog, then `wait_agent`; `send_message` or `followup_task` continues one, `list_agents` and `interrupt_agent` manage them. If a requested role is unavailable, perform its checks yourself and identify that limitation; do not recreate a role that requires unavailable runtime restrictions.")
        (row "AskUserQuestion"
             "The `request_user_input` tool the session exposes, when the current mode permits it; otherwise ask the user a concise blocking question.")
        (row "run_in_background"
             "Start the process with `exec_command`, keep its session id, and poll it with `write_stdin` or `wait` before finishing.")
        (row "Bash / Read" "`exec_command`; file reads and searches follow environment_facts.")
        (row "Edit / Write" "`apply_patch`, or an aitools write.")
        (row "WebSearch / WebFetch" "`web.run`, when current external information is required.")
        (row "Reading an image" "`view_image`.")
        (row "Playwright MCP"
             "Use Playwright MCP for browser verification and interaction checks; take screenshots as the ui-design skill's references/rendering.md describes.")))
    (section "aitools forms"
      "aitools does not take grep, find, or sed flags. Patterns and paths are positional."
      (table :columns ("Task" "Form")
        (row "Read lines" "`aitools read <path> --range S:E --max-lines N` (no `--limit`, `--start-line`, `--offset`)")
        (row "List files" "`aitools find '<glob or substring>' [dir] --depth N --type file` (no `--name`, `--pattern`, `--max-depth`)")
        (row "Search" "`aitools search '<regex>' [path...] --glob '<glob>' --limit N`")
        (row "Replace" "`aitools replace '<regex>' '<replacement>' <path> --expect-count N`; `--fixed` for a literal pattern, `--dry-run` reports N (no `--old`, `--new`, `--pattern`)")))))
