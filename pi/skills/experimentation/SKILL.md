---
name: experimentation
description: "Use when comparing conditions by measurement: eval, benchmark, speedup or regression claims, staged rollout, and a long run's metrics against control limits."
---

## Registering the experiment

Before the first measurement, write the registration where the caller says to keep it ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/)). Leave it unedited once measuring starts; a changed registration starts a new experiment. It states:

- The hypothesis, the result it predicts, and the observation that would refute it (
- [Falsifiability](https://plato.stanford.edu/entries/popper/)
- ).
- The metric, how it is measured, and which direction is an improvement: higher is better for throughput and pass rate, lower is better for latency, cost, and counts of defects.
- The decision rule and its threshold, set above the noise floor that "Measuring the noise floor" produces, how an interval that crosses the threshold counts, and what makes a result invalid.
- The one change under test, with everything else held fixed.
- The run count or duration.
- The stop conditions that end the experiment early, such as a regression or a spent budget.

Record the outcome against the registration: the observed metric, whether the rule was met, and how the result differs from the prediction. Judge a change by the outcome the metric stands for; a change that moves the metric without moving that outcome is a defect in the metric, so report it and keep the threshold ([Goodhart's law](https://www.rba.gov.au/publications/rdp/1983/pdf/rdp8301.pdf)).

## Measuring the noise floor

Run an [A/A test](https://exp-platform.com/Documents/puzzlingOutcomesInControlledExperiments.pdf) first: identical revisions in both groups, with the harness, machine, and workload the comparison will use. A difference below that floor is unmeasured, not proof of no effect. When the interval of the A/A difference excludes 0, the harness or the evaluator is biased; stop the comparison and find the cause.

## Running the groups

Confirm the harness loads rebuilt workspace sources, the fixture reaches the intended branch, and every sample produces the expected output signature. Use representative inputs. Record versions, machine, sample count, warmup, process topology, ordering, and uncertainty.

Run the groups in the order base, head, base so drift reaches both, and reproduce the direction of the result across runs. Generate scenarios from fixed seeds and run each group on the same ones ([Common random numbers](https://econpapers.repec.org/article/inmormnsc/v_3a38_3ay_3a1992_3ai_3a6_3ap_3a884-908.htm)), then report median paired differences, win counts, and the sample count. Use one worker when counters are process-global, and a timeout with a kill grace for processes that can ignore termination. Increase the sample when a rare event or a heavy tail can change the conclusion.

## Choosing the metric

Choose the metric that answers the decision: wall-clock time for user latency, throughput for volume, and allocation, subprocess, or operation counts for deterministic contracts. When timing is too noisy, report a stable count as the outcome and timing as an indicator. Record tradeoffs rather than converting a lower allocation count into a latency claim. Validate a caller-supplied wait budget as finite and positive.

Before proposing an optimization, profile the representative workload and name the limiting resource and hot path. Bound the claimed gain by the fraction of total time the hot path takes ([Amdahl's law](https://www3.cs.stonybrook.edu/~rezaul/Spring-2012/CSE613/reading/Amdahl-1967.pdf)). For a steady system, check that reported concurrency equals throughput times latency before trusting any of the three ([Little's law](https://people.cs.umass.edu/~emery/classes/cmpsci691st/readings/OS/Littles-Law-50-Years-Later.pdf)). A profile shows where time or allocation goes under that workload and nowhere else.

## Deciding

Take the difference in the registered improving direction: head minus base when higher is better, base minus head when lower is better. Then take its 95% bootstrap interval against the pooled base groups. A lower bound above 0 is adopt, an upper bound below 0 is revert, and anything else is inconclusive.

To claim that nothing regressed, use a [Non-inferiority trial](https://www.fda.gov/media/78504/download): the lower bound must exceed the registered −δ. A lower bound at or below −δ with no revert means the sample is too small; add runs and measure again. Count inconclusive as unknown, because a small sample returns it whatever happened. Test a hypothesis on the cases that share it, since one case's few pass/fail points give a wide interval.

An interval that crosses the threshold is inconclusive, and a missing required interval is invalid. For an aggregate, validate a manifest of expected nonempty rows before computing it. A required gate needs an explicit owner decision for a tradeoff; use advisory status otherwise, and record an advisory regression's non-blocking status.

## Checking a surprising result

A result far better or worse than the prediction calls for the measurement first: the harness, the fixture, the metric's definition, and the data ([Twyman's law](https://exp-platform.com/Documents/TwymansLaw.pdf)). Rerun the identical probe before reading meaning into it, and report the check beside the result.

## Reusing a holdout

A holdout queried repeatedly and adaptively stops being held out ([Reusable holdout](https://arxiv.org/abs/1506.02629)). Split held-out cases into a validation set, which returns each case's result with the observation, and a test set, which returns only the number passed and the total. Cap the test set's queries at the registered count, three by default; when the count is spent, have a new subagent write a new set. Record each query and rerun both sets after the last change.

## Staging a change

Change one kind of thing per stage and measure for the registered days before the next stage, so a shift in the metric has one candidate cause ([Method of difference](https://www.gutenberg.org/cache/epub/27942/pg27942.txt)). A stage that bundles several kinds of change reports that its effects cannot be separated.

## Monitoring a run

Record the metrics once per round and chart each against limits fixed beforehand ([Control chart](https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc31.htm)). Derive the limits from the first 10 rounds of an interval and start a new interval only when the model changes; record a prompt or base revision change without cutting the interval. Compute limits and flagged points with the plan folder's `control-chart.py`, not by hand. A point outside the limits is a special cause: stop adopting new changes, add an investigation item to `pending.md`, and record the cause found.

## Wording the claim

Report the workload, versions, output representation, environment, samples, noise floor, uncertainty, and known limitations beside the result. State what a speedup is measured against and give the base case's absolute time ([Hoefler and Belli rule 1](https://htor.inf.ethz.ch/publications/img/hoefler-scientific-benchmarking.pdf)). Scope comparisons to the implementations and equivalent work measured. Record a negative result with the change, the measurement, and the evidence needed to retry; identify the mechanism or say it is unknown.

For parallel results, report requested and effective worker counts and verify the parallel path ran. Describe a reported slowdown with its expected behavior, reproducible workload, environment, measurements, and profile evidence; separate observations from hypotheses.
