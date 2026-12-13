# Spec of the work memory-scope

Status: Accepted (memory-scope-10)

Learned: 2026-12-13

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

From issue #128. With a memory tool, the memory only grows, and much of what reaches it is already in the wiki: on 2026-12-13 this repository's memory held 143 active entries, 9 of them decisions `close` saved with the text of `decisions.md`, about 30 saved by Claude on its own (work progress, next steps, loose decisions), and 56 copies of the playbook's rules captured by the tool itself. Each entry costs an embedding. Playbook decides what goes to the memory and what does not; keeping the memory, such as auditing or archiving entries, is the tool's job, so playbook stays tied to no tool (memory-scope-6).

- Decided (memory-scope-7): `close` no longer saves the work's decisions to the memory; they live only in `decisions.md`. It still saves the learned lines sorted as "what happened and the cause found" (subagent-learning-8).
- Decided (memory-scope-8, memory-scope-12): `rules.md` gains one line, naming no tool: "When a memory search tool is available, save to it only what happened and the cause found, which the wiki and git do not keep: never a decision, the progress of a work, or what a page of the wiki says."
- Decided (memory-scope-9): `close` neither searches nor marks older entries.
- `define` keeps searching the memory before its questions (memory-search-8).

## Out of scope

- An audit of the memory, a `memory` part of `audit`, and a topic index: the memory tool's job (memory-scope-3, memory-scope-6).
- Marking, archiving, or deleting entries already in the memory, including the decisions saved before this work.
- What the memory tool captures on its own, such as copies of the rules injected at session start: the owner takes it to that tool.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| close-no-decisions | Step 4 of `close` saves no decision to the memory; `product.md`, `docs/reference/close.md`, and the plugin's `README.md` (section Memory) say the memory gets only the "cause" lines | All tests and `check-wiki.sh` pass; `git grep "project/<repo>"` outside `docs/playbook/works/` finds nothing | Done |
| memory-rule | The line of memory-scope-8 in `plugins/playbook/rules.md`; `product.md` says it | All tests (the session-start budget included) pass; live check in a throwaway repository with a memory tool on a scratch database (memorycard's `MEMORYCARD_DB`), 3 sessions that define and decide a small change: count the sessions that save a decision, a work's progress, or a wiki page's content | Done: on 2026-12-13, 0 of 3 sessions saved to the memory themselves (no `mem_save`, no `memorycard save`); the 20 entries were the tool's own capture of subagent reports, out of scope |
