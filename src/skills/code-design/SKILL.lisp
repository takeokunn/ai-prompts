(skill "code-design"
  :description "Use when comparing design alternatives or shaping domain state, types, shared state, and idempotent operations before implementation."
  (section "Comparing design shapes"
    "Describe at least two viable shapes against the same requirements, ownership boundaries, failure cases, and evidence. Give each piece of mutable state one owner. Trace dependencies from actual calls and data flows, including external consumers, rather than directory names. Count observable behavior, not only the documented contract, as what consumers depend on (" (principle "Hyrum's Law") "). Name the tradeoffs, unknowns, and a discriminating experiment when evidence does not select a shape. When two shapes meet the requirements equally, choose the simpler one (" (principle "Occam's razor") ").")
  (section "Types and paths before logic"
    "Before implementing behavior, identify the types, entrypoints, data path, persistence, and observable outcomes. Establish invariants and the point at which each operation commits. Map retry, partial failure, and recovery paths to their owner; an indeterminate result is not proof that an operation did not happen.")
  (section "Modeling the domain"
    "Represent domain states as data with explicit valid transitions. " (principle "Make illegal states unrepresentable") ": a field that exists in only one state lives only in that state's variant.")
  (section "Parsing at the boundary"
    (principle "Parse, don't validate") ": at the boundary, return the more precise domain type instead of a checked copy of the input. Use the trust-boundaries skill for validation and authority.")
  (section "Reader load"
    "Inline a wrapper called from one place when it adds no meaningful contract or independently useful name. Extract a repeated pattern at its third occurrence, not before (" (principle "Rule of three") ").")
  (section "Removing code"
    "Before removing a guard, a check, or an apparently unused definition, learn its purpose from the history and the commit body, and record that purpose with the removal (" (principle "Chesterton's fence") "). Remove it when the reason no longer holds or the state it guards cannot occur.")
  (section "Failures"
    "Let a failure surface at once and in the open instead of hiding it behind a broad catch, a default, or a made-up result (" (principle "Fail fast") ").")
  (section "Separating shared state"
    "Give concurrent writers separate state when their work can be partitioned, then combine results through an explicit owner. When sharing is necessary, define serialization, isolation, and recovery for interruption and concurrent updates. Check that readers cannot observe an invalid intermediate state.")
  (section "Idempotent operations"
    "Compute the required change from current observed state, not an assumption about the previous attempt. Make retries converge, including after interruption or an unknown outcome. For file replacement, write and validate a temporary file on the target filesystem, then rename it into place; define cleanup and durability when required by the contract."))
