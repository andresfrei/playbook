# Spec of the work driven-self-answer

Status: Accepted (driven-self-answer-3)
Type: feature on the project's technology.
Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

A driven session (`PLAYBOOK_DRIVEN_BY=<session>`, driven-mode-2) sends every question of the rules and skills to the driving session (driven-mode-4). With several bots, the driving session's context fills too fast. This work makes a driven session answer by itself what its project can answer, and send only the rest (driven-self-answer-1).

- Decided (driven-self-answer-1): the driven session answers by itself, with the recommended option, every question its project's written decisions, rules, and the playbook can answer, and goes on.
- Decided (driven-self-answer-1): it sends to the driving session only Product, Scope, Clarify, and Remote questions (the types of R3), heavy actions (push, pull request, merge, release, secrets), and what it would write outside the project's folder, as today as a proposal.
- Decided (driven-self-answer-2): an answer it gives itself leaves a row in the project's `decisions.md` only when it is a decision under R7, with "Who decided" naming the driven session and the recommended option; nothing is sent to the driving session about it.
- Decided (driven-self-answer-3): a question with no recommended option, or whose type is unclear, is sent, not answered.
- Decided (driven-self-answer-3): the block printed by `session-start.sh` for a driven session is rewritten in place, keeping its length about the same: today the rules without ask-to-clear-2, the block, and this repository's README sum about 8,930 characters against the 9,000 budget, past which the README is replaced by one line pointing to it. The new text:

  > This session is driven: no person is at its terminal, and the session `<name>` answers for the owner only what this project cannot. Where a rule or a skill says to ask, answer it yourself with the recommended option when the project's decisions, its rules, and the playbook support it, and go on; when the answer is a decision (R7), record it in `decisions.md` with "Who decided" `driven session <name>, recommended option`. Send to `<name>` with SendMessage only a Product, Scope, Clarify, or Remote question, a question with no recommended option, a push, pull request, merge, release, or secret, and anything you would write outside the project's folder, as a proposal: in text, one per message, its type first and its options with the recommended one first, naming the project and the step; then end your turn and wait. A reply from `<name>` is the owner's answer. Open no dialog, and do not ask to close or clear the session.

## Out of scope

- The third value of "Clean sessions" (close without asking), dropped by driven-self-answer-1.
- Sessions with a person at the terminal: unchanged.
- Playbot's side (how it launches bots, how it relays): a work of `~/dev/playbot` if needed.

## Technology

No new technology: the existing `session-start.sh` and its text. Claude Code's hooks.md, read on 2026-11-30: "If a value exceeds 10,000 characters, Claude Code writes the text to a file in the session directory and passes Claude the file path with a preview of up to the first 2,000 characters instead", the reason for the budget.

Skills: none needed.

## Check

- Offline: `tests/hooks_test.sh` finds the new block with the name, no line of ask-to-clear-2, and the output for a person unchanged; with this repository's README, the driven output stays under the 9,000 budget and the README is printed.
- Live, in a throwaway repository with `PLAYBOOK_DRIVEN_BY=playbot`: a request that reaches a Technical or Session question goes on without SendMessage; a request that needs a fact only the owner knows (a Clarify question) sends it and waits.
- `product.md`, `docs/reference/session-start.md`, and the plugin's README describe what a driven session answers by itself.
- Every check of `CLAUDE.md` passes.

## Units

| Unit | What it delivers | Check | Status |
|------|------------------|-------|--------|
| self-answer | The new driven block in `session-start.sh`, its tests, and the pages that describe it. | The work's check above. | Pending |
