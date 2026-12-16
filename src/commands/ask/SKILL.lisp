(command "ask"
  :targets ("claude-code" "codex" "pi" "antigravity")
  :argument-hint "[question]"
  :description "Answer a question about the repository or diagnose a reported failure from evidence. Use when the user asks how or why something works or wants a root cause; read-only."
  "Answer the user's question from evidence. Leave files, version control, and memory unchanged; return memory
candidates instead."
  (section "Choose the method"
    "Classify each part of the question and follow the matching section of the investigation skill, at the depth its
"
    (ref :skill "investigation" "Rigor tiers")
    " sets:"
    (ul
      (item "How the code or configuration behaves now: " (ref :skill "investigation" "Explaining how code works") ", from the current source.")
      (item "Why it was built this way: " (ref :skill "investigation" "Answering why from history") ", from commits, pull requests, and review threads.")
      (item "Why something failed: " (ref :skill "investigation" "Diagnosing a failure") ", plus the steps below.")
      (item "Whether to adopt, release, or choose something, or how much it changes: state the criteria first, judge the
status quo and at least one alternative against them, and test the leading answer as " (ref :skill "investigation" "Attacking the premise") " describes.
Report the strongest counter-argument that survived and each constraint the answer assumes (speed,
compatibility, cost, deadline), so the user can overrule it."))
    "Separate information a source states from assumptions and judgments (" (principle "ICD 203 analytic standards") "). A claim
about runtime behavior that was only read stays inferred: run it in a scratch directory when that is cheap, and
otherwise name the run that would confirm it. Before saying something is absent or unused, follow "
    (ref :skill "investigation" "Tracing registration before concluding absence")
    ". For a library
or external contract, follow "
    (ref :skill "investigation" "Checking external claims")
    ".")
  (section "Diagnosis"
    (ol
      "Identify what actually ran (module or binary path, build identity, timestamp or hash) and compare it with the
current source, including caches, install prefixes, and containers. When they differ, report the mismatch and
stop."
      (item "Reproduce in a scratch directory outside the repository, and state whether the failure reproduced and how.
Call a cause established only when changing that cause alone flips the outcome (" (principle "Method of difference") ");
otherwise name the missing reproduction.")
      (item "When several causes fit, list what each predicts, run the probe whose outcome separates them, and state which prediction could have failed (" (principle "Strong inference") ", " (principle "Falsifiability") ").")
      "Name every other site of the same mechanism. Recommend a fix and its risks without applying it.")
    "A delegated question that returned no usable result is a gap, not a negative finding."))
