(command "execute"
  :targets ("claude-code" "codex" "pi")
  :argument-hint "[task-description]"
  :description "Implement a task and verify it. Use when the scope is understood."
  :claude-code (("disable-model-invocation" :true))
  :codex (("policy" (("allow_implicit_invocation" :false))))
  :pi (("disable-model-invocation" :true))
  "Implement the requested task, verify it, and land it as CLAUDE.md " (ref :instructions "main" "hard_rules") " allows."
  (section "Prepare"
    (ol
      (item "When /define wrote a specification file for this task (the path its " (ref :command "define" "Specification file") " names), read it and
treat its decisions as settled: follow its task breakdown, and leave a task it lists as blocked undone until the
user resolves the blocker.")
      "Run `jj status` first when you will need to tell your changes apart from existing ones at the end."
      "When the work will ship as a pull request, compare the planned diff with the repository's PR size guideline, or
the median of its recent merged pull requests. When it is larger, propose a split and wait for the user's
decision before implementing."))
  (section "Implement"
    (ol
      (item "Settle types and data paths before logic, as the code-design skill's " (ref :skill "code-design" "Types and paths before logic") " describes.")
      (item "Before removing or migrating a definition, search for the identifier itself, including declarations, comments,
and test doubles. Before adding a member to a family, follow the investigation skill's " (ref :skill "investigation" "Tracing registration before concluding absence") ".")
      (item "Verify behavior in the form the testing skill's " (ref :skill "testing" "Choosing the method") " selects, including any model check or proof
it requires. For a defect a test can reproduce cheaply, write that test first and watch it fail (the testing
skill, " (ref :skill "testing" "Failing test first") "). Before a refactor, pin the current behavior (the testing skill, " (ref :skill "testing" "Pinning behavior before a refactor") "). A user instruction not to write tests takes precedence. Document changed public behavior.")
      (item "When the task commits, put structural changes (refactors) and behavior changes in separate commits: reverting a
structural commit must leave behavior unchanged. Create and split commits with jj, passing explicit paths. The
pull-request skill's " (ref :skill "pull-request" "Commits") " governs how a whole pull request is split.")
      (item "When the change alters a UI, decide what the specification left open with the ui-design skill, and check the
result through its " (ref :skill "ui-design" "Rendering and looking") " and " (ref :skill "ui-design" "Handing off for review") " before calling the work done.")))
  (section "Verify"
    (ol
      (item "Run the check each task names, then the repository's canonical gate, as the execution-workflow skill's
" (ref :skill "execution-workflow" "Verifiable units") " describes.")
      "For behavior this machine cannot run, search the existing helpers, scripts, and configuration for a fixture,
in-memory adapter, or substitute backend, and report the search and the remaining gap."
      (item "Brief the verifier that CLAUDE.md delegation calls for as the review skill's " (ref :skill "review" "Reviewer brief") " describes, with the
lenses from " (ref :skill "review" "Lenses") " that the change touches (security for a security or data change). Reviewers on different
lenses may run together. Fix each finding they return, or have it refuted by an independent checker as the
review skill's " (ref :skill "review" "Refutation") " describes, and rerun the checks after each fix.")
      (item "Count an acceptance criterion as met only when you observed it on the built or running artifact, as the
investigation skill's " (ref :skill "investigation" "Checking a completion claim against the artifact") " describes; report a criterion that only a
passing test covers as unobserved. When the request names no specification and only asks to land or open a pull
request, state the acceptance criteria you derived from the diff before verifying.")))
  (section "Finish"
    "Run the ai-slop-detector skill over everything you wrote, and the technical-writing skill's " (ref :skill "technical-writing" "Cold read") " when prose
for other readers changed, then land the work.

Reply with the changed paths, the checks run with their results (including new files), the review lenses checked,
any acceptance criterion left uncovered, and the weakest consequential claim with what would confirm it."))
