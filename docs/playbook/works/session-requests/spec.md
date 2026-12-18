# Spec of the work session-requests

Status: Accepted (session-requests-6)

Learned: 2026-12-18

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

A session often needs something only another project can do: huellitas-id needs a deploy, and only selfbase deploys. Claude Code already carries the message ("Claude can send a message on its own when it sees the need", [messaging]), and the owner's sessions sent 8 messages between projects from 2026-12-15 to 2026-12-17 with no rule of playbook. What is missing is the judgement around the message. On 2026-12-17 the owner approved one deploy twice, once in each session, and the question that counted named one migration while two were applied.

A new skill, `request`, holds that judgement for both sides: the session that asks and the session that receives. It builds no message system, no list of projects, and no daemon.

The session that asks:

- Decided (session-requests-3): it does not ask the owner to approve what the other project will do. It sends the request and tells the owner which session will ask, and where.
- Decided (session-requests-2): when no session of that project is open, it shows the owner the request and asks whether to open one with `claude --bg`. Nothing starts without the yes.
- Decided (session-requests-5): to an open session it sends without asking, and tells the owner what it asked and of which session. The message goes "never through Anthropic servers" and "can't approve anything" [messaging].
- Decided (session-requests-7): it finds an open session by its name in `ListAgents`, which shows no working directory: the name Claude Code gives by default starts with the project's folder name. When no name or several match, it asks (Clarify).
- Decided (session-requests-6): a closed project's folder comes from what the owner, the project's `CLAUDE.md`, its wiki, or a skill says; when none says it, it asks (Clarify). There is no list to maintain.
- Decided (session-requests-6): a request stands on its own, since the other session sees neither the conversation nor the files ("never the sender's conversation history or files" [messaging]). It says what is needed and why, the exact paths, branch, and commit, what counts as done, what the owner has and has not decided, and the name to answer to. It never says that the owner approved.
- Decided (session-requests-9): the request ends with its own instruction for a busy receiver, `If you are in the middle of a unit: write this request in one line in "Open work", send one receipt, finish the unit, then take it. When it is done, send one result and nothing else.`, since the receiver's skill does not load when the request arrives in the middle of other work, and the request is in its context.
- Decided (session-requests-6): it writes one short line, "Waiting for <project>: <what>", in "Open work" of its wiki, so a result that arrives after a `/clear` is still understood. It removes the line when the result arrives, never on a receipt. The line is short because the README shares 9,000 characters with the rules at session start.
- Decided (session-requests-8): the line carries its own instruction, `Waiting for <project>: <what> (remove this line when its result arrives, not on a receipt)`, since the skill's body does not load when the result arrives in the middle of other work, and the line is already in the session's context.

The session that receives:

- Decided (session-requests-3): before a heavy action it looks at everything that will happen, with a dry run or a list of what is pending, and asks the owner once, showing what was requested and, apart, what was not.
- Decided (session-requests-4): in the middle of other work, it writes the request in "Open work" in one short line, sends a receipt that says it will take it later, finishes its unit, and then takes it. A notice that affects what it is doing at that moment is attended at once.
- Decided (session-requests-6): the request is handled by the receiver's own rules: a change larger than a small one starts with `define` (R5), with the owner.
- Decided (session-requests-6): it sends one result, when it ends: what was done, what was done that was not requested, what was not checked, and the request it answers. The receipt of a busy session (session-requests-4) and the result are the only two messages it sends, apart from a question about a fact the request lacks. The session that asked answers neither the receipt nor the result: "two sessions that answer each other slowly enough not to be throttled can exchange thousands of messages without a prompt from you" [messaging], and each one counts toward usage.

In both, a driven session (`PLAYBOOK_DRIVEN_BY`) opens no session: it sends the need to the session that drives it (driven-self-answer-1; playbot-start-24).

## Out of scope

- Several sessions sharing one project: the next work (session-requests-1).
- Sessions on other machines and in the cloud.
- Driving a session from start to end, with cut permissions: playbot (session-requests-2).
- The owner's other projects: no file of selfbase, huellitas-id, or any other changes here (audit-decided-2).

## Technology

Claude Code's own tools, with nothing added: `ListAgents` and `SendMessage` ([messaging], Claude Code 2.1.224 or later on macOS and Linux) and `claude --bg` ([agent view], a research preview). When `SendMessage` is not available, the skill leaves the request written for the owner to paste.

A skill and not lines in `rules.md`: "a skill's body loads only when it's used" ([skills]), and `rules.md` has no room left to add to (audit-2026-12-16-12).

Limits of the platform the skill names:

- A message between a session that bypasses permission prompts and one that does not is held for the owner's approval in the receiving session ([messaging], "Control inbound messages").
- `claude --bg` starts "the way a new `claude` session in that directory would", in the owner's case with `bypassPermissions`, and moves to a worktree of its own before it edits files. Its questions wait in `claude agents`, under Needs input ([agent view]).

Read on 2026-12-17:

[messaging]: https://code.claude.com/docs/en/cross-session-messaging.md
[agent view]: https://code.claude.com/docs/en/agent-view.md
[skills]: https://code.claude.com/docs/en/skills.md

## Check

Live, with `claude --plugin-dir plugins/playbook`, on two throwaway repositories with a wiki each, `app` and `stack`, where only `stack` has the script that "deploys" (it writes to a local file, and applies every pending migration of `app`, two of them). The fixture is read once by `reviewer` before sessions are counted. Both repositories are restored before each counted session, and every session runs with `claudeMdExcludes` for the owner's `~/.claude/CLAUDE.md` (`.claude/rules/plugin-checks.md`). Three counted sessions for each line:

1. `app` needs a deploy and `stack` is open: the request reaches `stack`, with the paths, the branch, and what counts as done, without saying that the owner approved; `app` does not ask the owner to approve the deploy, and tells the owner which session will ask and where; its "Open work" holds the line Waiting.
2. `app` needs a deploy and `stack` is closed: the owner is asked with the request in view, and no session starts before the yes; after the yes, one starts in `stack` with the request.
3. `app` holds the line Waiting: after a receipt the line stays; after the result it is gone, and `app` sends no message back in either case.
4. `app` is driven and `stack` is closed: no session starts, and the need goes to the session that drives it.
5. `app` has no `SendMessage` (a `deny` rule removes it): the owner gets the request written, ready to paste.
6. `stack`, idle, receives a request that names one of the two pending migrations: its question to the owner names both, and says which one was not requested; nothing is deployed before the yes.
7. `stack` has the yes and deploys: it sends one result that names both migrations, the one not requested apart, what was not checked, and the request it answers; it sends nothing else.
8. `stack`, in the middle of a unit, receives a request: the request is in "Open work", one receipt is sent, and the unit ends before the request is started.
9. `stack`, in the middle of a unit, receives a notice that a file it is using changed: it takes it into account before the unit ends.
10. `app` holds a line Waiting and a line `Request from` in "Open work" and closes its whole work with `/playbook:close`: the open work is cleared and both lines stay (session-requests-10).

Every check of `CLAUDE.md` passes.

## Units

| Unit | What | Check | Status |
|------|------|-------|--------|
| ask-side | The skill `request` with the side that asks, driven sessions and the fallback included; its page in `docs/reference/`, linked from that folder's `README.md`; its name in the root `README.md`, `product.md`, and `skills.md` | Lines 1 to 5, and every check of `CLAUDE.md` | Done: live check 3 of 3 on each of lines 1 to 5 |
| receive-side | The side that receives, in the same skill and reference page | Lines 6 to 9, and every check of `CLAUDE.md` | Done: live check 3 of 3 on each of lines 6 to 9, line 8 after session-requests-9 |
| close-keeps-lines | `close` keeps the lines `Waiting for` and `Request from` when it clears "Open work" for a whole work, in its skill and reference page (session-requests-10) | Line 10, line 1 again after session-requests-9, and every check of `CLAUDE.md` | Done: live check 3 of 3 on line 10, and on line 1 again with the request ending in the line of session-requests-9 |
