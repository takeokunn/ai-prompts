(skill "implementation"
  :description "Procedure behind /execute: implement a task, verify it with scenarios the implementer never reads, and land it. Use when /execute runs or the user asks to implement a specification."
  (section "Prepare"
    (ol
      (item "When /define wrote a specification file for this task (the path its " (ref :skill "specification" "Specification file") " names), read that file and treat its decisions as settled: follow its task breakdown, and leave a task it lists as blocked undone until the
user resolves the blocker.")
      (item "Read no other file in the specification's directory, and do not list or search it. The specification may name a scenarios file (`*.scenarios.md`): its scenarios are held out from you (" (principle "Holdout scenarios") "), and only the verification agent and the user read them. A file that starts with a `CANARY-` line is such a file; stop reading it and report that you opened it, without quoting it.")
      "When the specification or plan folder cites an Open Design artifact, inspect its source files (HTML, CSS, tokens,
assets) and reference screenshot before writing UI code. Read the saved `design/` bundle first; when absent, pull it
via the open-design skill (`get_artifact` or `open-design export`). If the cited artifact cannot be retrieved, stop
and report the blocker instead of building the UI from prose."
      "Run `jj status` first when you will need to tell your changes apart from existing ones at the end."
      (item "When the work will ship as a pull request, size the planned diff as the pull-request skill's " (ref :skill "pull-request" "Size") "
says; select a split to recommend, implement that split, and report it.")))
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
      "When a UI change has an Open Design contract, match its layout, hierarchy, colors, typography, spacing, borders,
components, states, and copy; depart only for substitutions the specification lists or a target-stack constraint you
verify and report. Decide only details left open by both the specification and that artifact. Render every changed
screen and specified data state, compare screenshots beside the reference image, check computed styles against the
artifact source, and fix every undocumented difference before finishing. When no Open Design artifact is cited, decide
what the specification left open, render the result, and inspect it before calling the work done."))
  (section "Verify"
    (ol
      (item "Before each check or probe whose result decides the next step, write the result you predict and the result that would refute the prediction (" (principle "Falsifiability") "). Afterwards put the observation beside it. When they differ, verify the premise before taking the next step.")
      (item "Run the check each task names, then the repository's canonical gate, as the execution-workflow skill's
" (ref :skill "execution-workflow" "Verifiable units") " describes. Stop at the unit whose check fails and fix it there (" (principle "Jidoka") ").")
      "For behavior this machine cannot run, search the existing helpers, scripts, and configuration for a fixture,
in-memory adapter, or substitute backend, and report the search and the remaining gap."
      (item "Brief the verifier that " (ref :instructions "main" "delegation") " calls for as the review skill's " (ref :skill "review" "Reviewer brief") " describes, with the
lenses from " (ref :skill "review" "Lenses") " that the change touches (security for a security or data change). Reviewers on different
lenses may run together. For a UI governed by an Open Design contract, supply the reference artifact, reference
screenshot, and rendered implementation screenshots in the verifier brief so undocumented visual or style differences
are flagged. Fix each finding they return, or have an independent checker refute it as the
review skill's " (ref :skill "review" "Refutation") " describes, and rerun the checks after each fix.")
      (item "Count an acceptance criterion as met only when you observed it on the built or running artifact, as the
investigation skill's " (ref :skill "investigation" "Checking a completion claim against the artifact") " describes; report a criterion that only a
passing test covers as unobserved. When the request names no specification and only asks to land or open a pull
request, state the acceptance criteria you derived from the diff before verifying.")))
  (section "Run the scenarios"
    "When the specification names a scenarios file, call a verification agent with the file's path, the set to run, and, for the test set, which query this is and the cap on queries. The cap is the one the specification states, or three when it states none. Name the path in no other brief, and put neither the path, the file's contents, nor its canary line in the brief of any agent that writes code (" (principle "Holdout scenarios") "). Do not repeat them in your reply."
    (ul "Verification set: the agent reports every scenario with its ID, a verdict, and what it saw. Use that to fix the work."
        (item "Test set: it reports a pass count and a total only. Query it no more often than the cap, count each query, and when the cap is spent stop and report that the specification needs a new test set (" (principle "Reusable holdout") ")."))
    "After the last fix, run both sets again. Count the work complete only when every scenario passes and still passes on that rerun. When the specification names no scenarios file, say \"no holdout\" in the reply.")
  (section "Finish"
    "Run `prose-lint` on prose you wrote, and run the technical-writing skill's " (ref :skill "technical-writing" "Cold read") " when prose
for other readers changed, then land the work.

Reply with the changed paths, the checks run with their results (including new files), the review lenses checked,
any acceptance criterion left uncovered, and the weakest consequential claim with what would confirm it. Add the scenario verdict: sets run, passed over total, test-set queries used, or \"no holdout\". Add a table of each prediction beside its observation, with whether they matched."))
