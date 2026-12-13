---
name: technical-writing
description: Use when writing or auditing docs, READMEs, articles, reports, or PR and issue bodies in English or Japanese, and for a cold read of finished prose.
---

## Choosing the document type

Choose the [Diátaxis](https://diataxis.fr/) form for the reader: a tutorial teaches by doing, a how-to solves a task, a reference describes an interface, and an explanation develops understanding. A README directs readers to purpose, setup, usage, and further documentation. Adapt the depth and sections to the audience.

## Before writing

Write three sentences before drafting: who reads the document ([Write for your reader](https://digital.gov/guides/plain-language/principles/write-for-reader)), what that reader does afterwards, and the one point the document makes. Open the document with that point and place reasons and detail after it ([Put the most important information first](https://digital.gov/guides/plain-language/principles/organize)). If the reader or the action cannot be stated, ask the user instead of writing for everyone.

## Principles for English and Japanese

- Do not rely on context the reader lacks, such as the conversation, the session, or labels invented during the work ([Curse of knowledge](https://developers.google.com/tech-writing/one/audience)). Explain a symbol or abbreviation where it first appears, write a file as its path, and name the thing instead of writing "the earlier one".
- Write every fact the reader needs to act and nothing else ([Maxim of Quantity](https://plato.stanford.edu/entries/implicature/)). Padding such as previews and repetition, and clipping such as fragments and omitted premises, both depart from this standard, so correcting one must not produce the other.
- State as settled only what was checked, and say what was not checked ([Maxim of Quality](https://plato.stanford.edu/entries/implicature/)). A claim with its evidence needs no intensifier.
- Avoid ambiguity and obscurity, and keep to the order the reader needs ([Maxim of Manner](https://plato.stanford.edu/entries/implicature/)). A sentence with two readings sends the reader back to the writer.
- Cut a word or sentence when the reader loses nothing by its absence, and let every remaining word do work ([Omit needless words](https://www.gutenberg.org/cache/epub/37134/pg37134.txt)). The source asks for no short sentences, only for words that tell, so do not cut a sentence into fragments.
- Replace an evaluation with a measured value, an event, or the name of a mechanism ([Use definite, specific, concrete language](https://www.gutenberg.org/cache/epub/37134/pg37134.txt)). Verify facts from outside the repository with the investigation skill, "Checking external claims".
- Avoid familiar figures of speech, long words, the passive voice, and jargon, but break any of these rules before writing something awkward ([Orwell's rules](https://www.orwellfoundation.com/the-orwell-foundation/orwell/essays-and-other-works/politics-and-the-english-language/)). When two principles disagree, the sentence a reader finds natural wins.

Verify runnable examples, and mark illustrative fragments as such.

## Writing English

Use the active voice, a plain word where a plain word exists, and no em dash; an en dash marks a range or a compound name. These are the user's preference except where the principle above states them.

- Evaluation: "The retry logic is now significantly more robust." Corrected: "The retry loop stops after three failures and reports the last error."
- Missing context: "As discussed, the T-11 fix is applied." Corrected: "`src/cache.lisp` now keys entries by commit hash, because the old key returned stale entries after a branch switch."

## Writing Japanese

Follow [公用文作成の考え方](https://www.bunka.go.jp/seisaku/bunkashingikai/kokugo/hokoku/pdf/93651301_01.pdf), item by item. Keep one style, plain or polite, throughout a document, and use each symbol for one purpose. Do not end a sentence or heading with a fullwidth colon; this is the user's preference and the guidance does not state it. Apply the yomiyasu skill only when the user names it.

- 一文は短くし、一文に論点を一つだけ入れる。英語の構文を写して関係節をつなげない。
- 主語を省いたまま述語を遠くに置かない。係る語と受ける語は近くに置く。
- 「〜し、〜し」の中止法と接続助詞でつなぎ続けず、文を切る。修飾節が複数あるときは、長いものから示すか文を分ける。
- 受身と二重否定を必要なときだけ使い、動作主を書く。
- 専門用語やカタカナ語を、読み手に通じる言葉に置き換える。「〜と言えるでしょう」と言い切らず、主旨を明確に書く。
- 「X ではなく Y だ」の型や、締めの一文を入れない。

Evaluation: 「キャッシュまわりの処理を大幅に堅牢化しました。」 Corrected: 「キャッシュのキーを commit のハッシュにした。古いキーでは、ブランチを切り替えた後に古いエントリが返っていた。」

## Deciding length

Length follows the reader's action. Ask of each sentence whether the reader can already get it from something they will see, such as the title, the diff, a heading, or CI, and drop it when so. Add a sentence only when the reader cannot act without it or would have to ask the writer. A short text that omits a premise and a long text that repeats one both fail this test.

## Terminology

Use one term per concept and one concept per term, and replace a wrong term with the name of the thing itself, not with a more abstract word. Names the user gave or the project defines stand as given. When unsure whether a term is right, check maintained human-written documents in the field, such as official translations and widely used open source documentation; AI-generated text and other documents in the same repository do not show that a term is right. Quote a UI string exactly as the screen shows it, and tell the user about an error in it instead of correcting the quote. When the user flags a word or phrase, search the whole document for the same pattern and judge each instance in its sentence; do not apply a replacement table.

## Articles and long form

Choose the audience, question, and conclusion before drafting. Organize around reader decisions and connect evidence to claims. Keep each part of a series usable on its own and link its dependencies.

## Diagrams

Mark changes with `rect rgba(255, 210, 90, 0.25)` in sequence diagrams and `classDef changed` in flowcharts, with one legend. Write line breaks as `<br/>` and keep `;` and `#` out of messages. Follow each diagram with one to three sentences on what it omits or may mislead. Check the report with `qa-mermaid-check <report>`, correct all NG blocks, and state the count of blocks checked.

## Checking docs against the code

Trace each implementation claim to a reachable entry point and verify the named mechanism. Search for features described as unimplemented too. Classify claims as confirmed, over-claimed, under-claimed, wrong mechanism, or unresolved, and cite evidence. Pair retired names with similar names that remain current. When reversing a documented constraint, explain at the change site why the earlier rationale no longer applies if readers need that context.

## Cold read

Run once at task completion when reader-facing prose was written or revised, including docs and PR bodies.
A reader without the writer's context can test the text against three conditions.

- The purpose and the reader's action match what the writer intended.
- No place requires asking the writer, such as a private ID, an unexplained abbreviation, a reference by file name alone, or a phrase like "the earlier one".
- No sentence can be deleted without loss.

1. Collect each artifact; put a non-file artifact in a separate scratch file. For docs and code comments give
   the reviewer the working copy. For a PR body give the body and its diff. Supply the real audience's context,
   without the conversation or author rationale.
2. Ask a fresh context-free reviewer to state each artifact's purpose and reader action, list every place that would require asking the writer, and
   identify sentences whose deletion loses nothing for that audience. The artifact passes when the stated purpose and action match the writer's intent and both lists are empty. Require file and line citations, and
   prohibit file, version-control, and external writes and secrets in the report. If an independent reviewer is
   unavailable, perform a separate reader pass and report that limitation.
3. Apply the report once. Keep a proposed cut only if it would remove a reader decision, prerequisite, or
   warning, and name that loss. Anchor each confusion to a fact the reader can see. Add prose only for a
   reported confusion or information unavailable elsewhere. Rewrite from the survivors if most is cut.
4. For a procedure, tutorial, or setup guide supplied or trusted by the user, also have a fresh reader follow
   the steps in scratch space and report failures and missing prerequisites. Inspect commands first; report
   remote execution, credential or elevated access, version-control writes, and writes outside scratch as not
   run. A load-bearing document may have a second reader in the same pass for a different audience or evidence
   base. Judge each cut by information lost, not reviewer count.
