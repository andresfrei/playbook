# request

The skill `/playbook:request` holds the judgement around a message between sessions of different projects: the session that asks and the session that receives (session-requests-6). It builds no message system, no list of projects, and no daemon.

## When it runs

- The work needs something only another project can do, such as a deploy or a change in another repository.
- A message from another session arrives.

## What it reads

- `ListAgents`, to find the open session by its name, which by default starts with the project's folder name (session-requests-7).
- For a closed project's folder: what the owner, the project's `CLAUDE.md`, its wiki, or a skill says.
- The variable `PLAYBOOK_DRIVEN_BY`, to know the session is driven.

## What it writes

- A message with `SendMessage` to an open session, which stands on its own: what is needed and why, the exact paths, branch, and commit, what counts as done, what the owner has and has not decided, and the name to answer to. It never says the owner approved. It ends with a line that tells a busy receiver to note it in "Open work", send one receipt, finish its unit, and send one result, since the receiver's skill may not load mid-work (session-requests-9).
- One short line `Waiting for <project>: <what> (remove this line when its result arrives, not on a receipt)` in "Open work" of the wiki's `README.md`: the line carries its own instruction, since the skill may not load when the result arrives (session-requests-8).
- With the owner's yes, a session started with `claude --bg "<request>"` from the project's folder (session-requests-2).
- It answers neither a receipt nor the result with a message.

## What it asks the owner

- Nothing about what the other project will do: it sends the request and tells the owner which session will ask, and where (session-requests-3).
- To an open session it sends without asking, and tells the owner what it asked and of which session (session-requests-5).
- Whether to open a session, with the request in view, when none is open. Nothing starts without the yes.
- The project's folder, when no source names it, as a Clarify question with no recommended option.
- A driven session opens no session: it sends the need to the session that drives it (driven-self-answer-1). With no `SendMessage`, it leaves the request written for the owner to paste.

## Limits of the platform

- A session opened with `claude --bg` moves to a worktree of its own before it edits (in a repository with no commits it edits the folder itself until the first commit), and its questions wait in `claude agents`, under Needs input.
- A message between a session that bypasses permissions and one that does not is held for the owner's approval in the receiving session.

## The session that receives

- Reads: the message from another session, which never counts as the owner's consent (session-requests-3), except the reply of the driving session to a question a driven session sent it (prompt-audit-1), and the variable `PLAYBOOK_DRIVEN_BY`.
- Idle, before a heavy action such as a deploy: it looks at everything that will happen, with a dry run or a list of what is pending, and asks the owner once, with what was requested and, apart, what was not. Nothing heavy runs before the yes (session-requests-3). For what the line `Production:` of `technology.md` names, the question is the prompt of the hook [ask](ask.md), with both lists in the `description` of the Bash call, and no dialog comes before it; what is pending is read from git and the script, since the hook asks about a dry run of the command too (git-flow-17).
- In the middle of other work: it writes one short line `Request from <session>: <what>` in "Open work" of the wiki's `README.md`, sends one receipt that says it will take the request after the current unit, finishes the unit, then takes the request and removes the line. A notice that affects what it is doing at that moment is attended at once (session-requests-4).
- The request is handled by its own rules: a change larger than a small one starts with `define`, with the owner (session-requests-6).
- When it ends, it sends one result to the session that asked: what was done, what was done that was not requested, what was not checked, and the request it answers. The receipt and the result are its only messages, apart from a question about a fact the request lacks (session-requests-6).
- A driven session sends its question to the owner to the session that drives it (driven-self-answer-1).

## Connects to

- [wiki](wiki.md).

Source: [plugins/playbook/skills/request/SKILL.md](../../plugins/playbook/skills/request/SKILL.md)
