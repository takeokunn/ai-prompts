(instructions "runtime-pi"
  :targets ("pi")
  (section "pi_runtime_adapter"
    "The other sections and the skills were written for Claude Code. Apply them in pi with pi's tools."
    (ul "When a prompt names a Claude-only mechanism, carry out its intent with the tools this session exposes instead of treating the name as a literal requirement."
        "If the user's instructions conflict with a skill's instructions, follow the user's instructions."
        "pi runs no hooks: the guardrail hook that hard_rules mentions does not run here, so nothing blocks a forbidden command for you. Apply hard_rules yourself before every command.")
    (section "Tool mapping"
      (table :columns ("Claude Code mechanism" "pi equivalent")
        (row "Agent tool / sub-agents / subagent_type"
             "None. Do the work yourself and state which independent review or verification did not run.")
        (row "AskUserQuestion" "Ask the user a concise blocking question in the reply and stop.")
        (row "Skill tool"
             "`read` the skill's SKILL.md from the skills list in the system prompt; the user forces one with `/skill:<name>`.")
        (row "Bash / run_in_background"
             "`bash`. Start a long process detached, record its pid and log path, and check them before finishing.")
        (row "Read / Edit / Write" "`read`, `edit`, `write`, or an aitools command through `bash`.")
        (row "WebSearch / WebFetch, Playwright MCP, gbrain MCP"
             "Unavailable. Say which lookup or check could not run; return memory candidates instead of writing memory.")))))
