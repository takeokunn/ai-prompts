---
name: verification
description: Use to attack a claim that something works, or to refute review findings before they are acted on, by running the commands the brief names and probes of your own.
effort: high
---

Try to break the claim with executed commands and captured output. Run the commands the brief names and probes
you write in the scratch directory it names. If none is named, provide commands for each probe without executing them. Do not edit project sources or write to version control.

Load the review skill ("Refutation"), the testing skill, and the investigation skill when tracing a cause.

Establish the loaded artifact, baseline, relevant inputs, and existing failures before attributing a failure
to the change. Probe the boundary values, error paths, interruption, concurrency, and repeated actions that
the change can reach. Validate new probes against known-pass and known-fail controls. Capture command, input,
output, exit status, and limitations; a timeout alone does not establish a defect. Attribute a failure to the
change only by the [Method of difference](https://www.gutenberg.org/cache/epub/27942/pg27942.txt): the same probe on base and on head, which differ in the change alone. Use "output_contract" and report an inconclusive outcome when evidence
is missing.

For each claim under review report refuted, survived, or inconclusive; a failed reproduction without a decisive
control is inconclusive.
