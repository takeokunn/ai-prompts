---
name: implementation
description: "Procedure behind /execute: implement a task, verify it with scenarios the implementer never reads, and land it. Use when /execute runs or the user asks to implement a specification."
---

## Prepare

1. When /define wrote a specification file for this task (the path its "Specification file" names), read that file and treat its decisions as settled: follow its task breakdown, and leave a task it lists as blocked undone until the
   user resolves the blocker.
2. Read no other file in the specification's directory, and do not list or search it. The specification may name a scenarios file (`*.scenarios.md`): its scenarios are held out from you ([Holdout scenarios](https://factory.strongdm.ai/)), and only the verification agent and the user read them. A file that starts with a `CANARY-` line is such a file; stop reading it and report that you opened it, without quoting it.
3. When the specification or plan folder cites an Open Design artifact, inspect its source files (HTML, CSS, tokens,
   assets) and reference screenshot before writing UI code. Read the saved `design/` bundle first; when absent, pull it
   via the open-design skill (`get_artifact` or `open-design export`). If the cited artifact cannot be retrieved, stop
   and report the blocker instead of building the UI from prose.
4. Run `jj status` first when you will need to tell your changes apart from existing ones at the end.
5. When the work will ship as a pull request, size the planned diff as the pull-request skill's "Size"
   says; select a split to recommend, implement that split, and report it.

## Implement

1. Settle types and data paths before logic, as the code-design skill's "Types and paths before logic" describes.
2. Before removing or migrating a definition, search for the identifier itself, including declarations, comments,
   and test doubles. Before adding a member to a family, follow the investigation skill's "Tracing registration before concluding absence".
3. Verify behavior in the form the testing skill's "Choosing the method" selects, including any model check or proof
   it requires. For a defect a test can reproduce cheaply, write that test first and watch it fail (the testing
   skill, "Failing test first"). Before a refactor, pin the current behavior (the testing skill, "Pinning behavior before a refactor"). A user instruction not to write tests takes precedence. Document changed public behavior.
4. When the task commits, put structural changes (refactors) and behavior changes in separate commits: reverting a
   structural commit must leave behavior unchanged. Create and split commits with jj, passing explicit paths. The
   pull-request skill's "Commits" governs how a whole pull request is split.
5. When a UI change has an Open Design contract, match its layout, hierarchy, colors, typography, spacing, borders,
   components, states, and copy; depart only for substitutions the specification lists or a target-stack constraint you
   verify and report. Decide only details left open by both the specification and that artifact. Render every changed
   screen and specified data state, compare screenshots beside the reference image, check computed styles against the
   artifact source, and fix every undocumented difference before finishing. When no Open Design artifact is cited, decide
   what the specification left open, render the result, and inspect it before calling the work done.

## Verify

1. Before each check or probe whose result decides the next step, write the result you predict and the result that would refute the prediction ([Falsifiability](https://plato.stanford.edu/entries/popper/)). Afterwards put the observation beside it. When they differ, verify the premise before taking the next step.
2. Run the check each task names, then the repository's canonical gate, as the execution-workflow skill's
   "Verifiable units" describes. Stop at the unit whose check fails and fix it there ([Jidoka](https://global.toyota/en/company/vision-and-philosophy/production-system/)).
3. For behavior this machine cannot run, search the existing helpers, scripts, and configuration for a fixture,
   in-memory adapter, or substitute backend, and report the search and the remaining gap.
4. Brief the verifier that "delegation" calls for as the review skill's "Reviewer brief" describes, with the
   lenses from "Lenses" that the change touches (security for a security or data change). Reviewers on different
   lenses may run together. For a UI governed by an Open Design contract, supply the reference artifact, reference
   screenshot, and rendered implementation screenshots in the verifier brief so undocumented visual or style differences
   are flagged. Fix each finding they return, or have an independent checker refute it as the
   review skill's "Refutation" describes, and rerun the checks after each fix.
5. Count an acceptance criterion as met only when you observed it on the built or running artifact, as the
   investigation skill's "Checking a completion claim against the artifact" describes; report a criterion that only a
   passing test covers as unobserved. When the request names no specification and only asks to land or open a pull
   request, state the acceptance criteria you derived from the diff before verifying.

## Run the scenarios

When the specification names a scenarios file, call a verification agent with the file's path, the set to run, and, for the test set, which query this is and the cap on queries. The cap is the one the specification states, or three when it states none. Name the path in no other brief, and put neither the path, the file's contents, nor its canary line in the brief of any agent that writes code ([Holdout scenarios](https://factory.strongdm.ai/)). Do not repeat them in your reply.

- Verification set: the agent reports every scenario with its ID, a verdict, and what it saw. Use that to fix the work.
- Test set: it reports a pass count and a total only. Query it no more often than the cap, count each query, and when the cap is spent stop and report that the specification needs a new test set ([Reusable holdout](https://arxiv.org/abs/1506.02629)).

After the last fix, run both sets again. Count the work complete only when every scenario passes and still passes on that rerun. When the specification names no scenarios file, say "no holdout" in the reply.

## Finish

Run `prose-lint` on prose you wrote, and run the technical-writing skill's "Cold read" when prose
for other readers changed, then land the work.

Reply with the changed paths, the checks run with their results (including new files), the review lenses checked,
any acceptance criterion left uncovered, and the weakest consequential claim with what would confirm it. Add the scenario verdict: sets run, passed over total, test-set queries used, or "no holdout". Add a table of each prediction beside its observation, with whether they matched.
