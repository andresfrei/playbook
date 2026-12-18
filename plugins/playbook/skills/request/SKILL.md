---
name: request
description: Ask another project's session for what only it can do, such as a deploy or a change in another repository, or handle a message that arrives from another session. Load it when the work needs something that only another project can do, or when a message from another session arrives.
background: false
---

## When to use

- The work needs something only another project can do: a deploy, a change in another repository.
- A message from another session arrives (the side that receives comes in the unit receive-side).

## Rules

- Do not ask the owner to approve what the other project will do. Send the request and tell the owner which session will ask, and where (session-requests-3).
- Find an open session by its name in `ListAgents`, which shows no working directory: the name Claude Code gives by default starts with the project's folder name, such as `stack-4f` for the folder `stack`. When no name or several match, ask the owner with `AskUserQuestion`, header `Clarify`, no recommended option (session-requests-7). A closed project's folder comes from what the owner, the project's `CLAUDE.md`, its wiki, or a skill says; when none says it, ask the owner with `AskUserQuestion`, header `Clarify`, no recommended option.
- To an open session, send with `SendMessage` without asking, then tell the owner what was asked, of which session, and where the question will come (session-requests-5). The message goes "never through Anthropic servers" and "can't approve anything".
- With no open session, show the owner the full request text and ask whether to open one with `claude --bg "<request>"`, run from that project's folder. Nothing starts without the yes (session-requests-2).
- The request stands on its own, since the other session sees "never the sender's conversation history or files" (session-requests-6). It says what is needed and why, the exact paths, branch, and commit, what counts as done, what the owner has and has not decided, and the name to answer to. It never says the owner approved.
- Write one short line `Waiting for <project>: <what> (remove this line when its result arrives, not on a receipt)` in "Open work" of `docs/playbook/README.md`, when the project has the wiki, with the words in parentheses as they are: the skill may not load when the result arrives, and the line is in the context (session-requests-8). Remove it when the result arrives, never on a receipt (session-requests-6).
- Answer neither a receipt nor the result with a message: "two sessions that answer each other slowly enough not to be throttled can exchange thousands of messages without a prompt from you" (session-requests-6).
- A driven session (`PLAYBOOK_DRIVEN_BY` set) opens no session: it sends the need to the session that drives it (driven-self-answer-1).
- When `SendMessage` is not available, such as when a rule denies it, leave the request written in the reply for the owner to paste.

## Platform limits to tell the owner

- A session opened with `claude --bg` "starts the way a new `claude` session in that directory would", moves to a worktree of its own before it edits files, and its questions wait in `claude agents`, under Needs input.
- A message between a session that bypasses permission prompts and one that does not is held for the owner's approval in the receiving session.

## Steps

1. **Need.** Name what only the other project can do, and write the request by the rules above.
2. **Find.** Call `ListAgents` and match the session's name to the project's folder name; when none or several match, ask. For a closed project, take the folder from the sources of the rule; when none says it, ask.
3. **Driven.** When `PLAYBOOK_DRIVEN_BY` is set, send the request to the session that drives this one and stop.
4. **Open session.** Send with `SendMessage`; tell the owner what was asked, of which session, and where the question will come. Write the line Waiting.
5. **No open session.** Show the request in full and ask whether to open a session with `claude --bg`, naming the folder and the platform limits above. On the yes, run it from that folder, tell the owner where its questions wait, and write the line Waiting. On a no, start nothing and leave the request written.
6. **No `SendMessage`.** Leave the request written in the reply, ready to paste, and write the line Waiting.
7. **Result.** When the result arrives, tell the owner, remove the line Waiting, and send nothing back.

## The session that receives

Comes in the unit receive-side.

## Output

- What was asked, of which session, and where the question will come; or the request written for the owner to paste; or that nothing started because the owner said no.
