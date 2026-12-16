(command "execute"
  :targets ("claude-code" "codex" "pi" "antigravity")
  :argument-hint "[task-description]"
  :description "Implement a task and verify it. Use when the scope is understood."
  :claude-code (("disable-model-invocation" :true))
  :codex (("policy" (("allow_implicit_invocation" :false))))
  :pi (("disable-model-invocation" :true))
  "Follow the implementation skill to implement the requested task, verify it, and land it as " (ref :instructions "main" "hard_rules") " allows.")
