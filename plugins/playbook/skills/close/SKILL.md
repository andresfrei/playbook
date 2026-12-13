---
name: close
description: Close a work when it is built, or a unit of it. Checks the build against its spec, has the reviewer read a risky change, proposes one line for each repeated mistake or decision, sorts what the subagents learned, and updates the wiki's shared pages.
background: false
---

## When to use

- The owner says a work, or a unit of it, is built and asks to close it, finish it, or check it before delivery.

Do not use it for a small change with no work: run its tests and commit.

## Rules

- Ask one question at a time, with a recommendation, then stop and wait. Ask it with `AskUserQuestion` when available, one question per dialog, recommended option first; ask in text a question that has no options to offer. Its `header` is the question's type, one of these words copied as they are in any language: Session, Accept, Delivery, Load, Record, Finding, Remote, Setup, Product, Technical, Design, Scope, Problem, Clarify; the question and its options stay in the owner's language. When a question asks the owner to approve or judge something they have not seen in this conversation, such as a file, an image, or a list of steps, put its full path or link, or its content, in the question.
- Do each light step without asking, and ask each medium one, by the weights of the rules (R18). A finding is fixed only when it affects correctness.
- Push, pull requests, merges, and releases are the owner's decisions.

## Steps

1. Read the work's `spec.md`, whose line `Delivery:` says how it is delivered, and run the check it names for what is being closed. Report what fails and stop until it passes.
2. When the change is risky (stored data, security, an interface others use, concurrency, delivery, untested code), write the diff to a file in the scratchpad and give the agent `reviewer` the spec's path and that file. Show its findings. Fix each finding that breaks the spec or a recorded decision, a light step, and ask about each one that needs a choice they do not settle. Run the check again. Write the lines of the "Learned" list that ends its report to the work's `docs/playbook/works/<work>/learned.md`, or to `docs/playbook/learned.md` with no open work, one line each (subagent-learning-3, subagent-learning-5).
3. **Learning.** List each mistake of this work that happened twice, each correction the owner had to repeat, and each finding Claude should have known about the project. For each, propose one concrete line and where it goes:
   - the project's `CLAUDE.md`, for what holds in every session;
   - `.claude/rules/<topic>.md` with `paths:`, for one part of the code;
   - a skill's gotchas, for a procedure.
   Also list each decision of this work that repeats the answer of an earlier one, and propose the rule, or the delegation in the project's `CLAUDE.md`, that stops it being asked, citing both IDs.
   Write each line the owner accepts. When there is none, say so in one line.
   Also read the work's `learned.md` and `docs/playbook/learned.md` (subagent-learning-6); skip this when both are missing or empty, and create neither. Propose a place for each line and show one table, `| What was learned | Where it goes |`, with one of five places: a shared page of the wiki (how the system works); `decisions.md` (a decision of the owner); a rule (a mistake that repeats); the memory search tool when one is available, otherwise nowhere (what happened and the cause found); nowhere (a detail the code already shows). Ask with one `AskUserQuestion` dialog whether to accept the table or change some rows (subagent-learning-7). Write each line to its place, also when closing a unit: a line sorted to the memory is saved now as one entry with no stable key, only a title from its text; a line sorted to the wiki or a rule is not saved to the memory (subagent-learning-2, subagent-learning-8). Then empty both files.
4. For a unit, mark it done in `spec.md`, update the next unit in the line "Open work" of `docs/playbook/README.md`, and ask with `AskUserQuestion` whether to close here; the next unit is already written in the README, so on a yes commit and tell the owner to type `/clear` naming the next unit. Ask in both build modes: in `builder` the main session still grows with each brief and summary (session-cost-1, session-cost-8, build-mode-6, ask-to-clear-1). For the whole work, write what it decided into the shared pages (`product.md`, `technology.md`, `skills.md`, `design.md`), each statement citing its decision, and clear the open work in `docs/playbook/README.md`. For each decision of the work that starts with "Replaces <ID>", write "Replaced by <its ID>" at the start of the old decision's cell and move each shared page's citation of the old ID to the new one, in the same edit. Reread each shared page you changed against the work's decisions, and show any contradiction to the owner to resolve. For the whole work, when a memory search tool (such as `mem_search`) is available, save each new decision of the work to it: one entry per decision with its ID, the decision, and the owner's words, under the stable key `project/<repo>/<decision-id>`, such as `project/playbook/subagent-learning-2`, where `<repo>` is the repository name of the remote `origin`, or with no remote the folder of the main checkout, the same from any worktree (memory-search-9), so a second close updates the entry instead of duplicating it; a tool with no keys gets the key as the title (subagent-learning-2, memory-search-4). `decisions.md` stays the source of truth. With no such tool, nothing changes.
5. Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/check-wiki.sh" docs/playbook` and fix what it lists.
6. For the whole work, read the line "Last audit" in `docs/playbook/README.md`. When works closed since then, there is none, or you found a contradiction, offer in one line to run the skill `audit`, and run it on a yes (agent-runs-skills-1).
7. For the whole work, offer in one line to run the skill `audit-learning`, which looks for what repeats across works, and run it on a yes (cross-work-learning-4).
8. For the whole work, read the line `Versioning:` of `docs/playbook/technology.md` (delivery-versioning-3). When it says never, say so and recommend no version. When it says after several works together, do not recommend a version; list the works closed since the last tag (`git describe --tags --abbrev=0`) by name, as "Not released since <tag>: <work>, <work>" (release-cadence-1). A work counts when a file of its folder `docs/playbook/works/<work>/` changed in `git log <last tag>..HEAD`; with no tag, every closed work counts. Recommend a version only if the owner asks, and on a yes run the skill `release` (agent-runs-skills-1). Otherwise, or with no line, recommend whether the work needs a new version, MAJOR, MINOR, or PATCH by Semantic Versioning, naming the number that kind gives from the current version (the manifest or last tag) next to it, such as "PATCH: 5.5.1" from 5.5.0 (audit-decided-4), and ask the owner. On a yes, run the skill `release` with that version (agent-runs-skills-1).

## Output

- The check's result, the reviewer's findings and what was fixed, the lines proposed and accepted, the pages changed, whether `audit-learning` ran, and the version recommended, or the works not released since the last tag when the project releases after several works together.
