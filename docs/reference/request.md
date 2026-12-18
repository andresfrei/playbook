# request

The skill `/playbook:request` holds the judgement around a message between sessions of different projects: the session that asks, and (in the unit receive-side) the session that receives (session-requests-6). It builds no message system, no list of projects, and no daemon.

## When it runs

- The work needs something only another project can do, such as a deploy or a change in another repository.
- A message from another session arrives. This side comes in the unit receive-side.

## What it reads

- `ListAgents`, to find the open session by its name, which by default starts with the project's folder name (session-requests-7).
- For a closed project's folder: what the owner, the project's `CLAUDE.md`, its wiki, or a skill says.
- The variable `PLAYBOOK_DRIVEN_BY`, to know the session is driven.

## What it writes

- A message with `SendMessage` to an open session, which stands on its own: what is needed and why, the exact paths, branch, and commit, what counts as done, what the owner has and has not decided, and the name to answer to. It never says the owner approved.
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

- A session opened with `claude --bg` moves to a worktree of its own before it edits, and its questions wait in `claude agents`, under Needs input.
- A message between a session that bypasses permissions and one that does not is held for the owner's approval in the receiving session.

## The session that receives

Comes in the unit receive-side.

## Connects to

- [wiki](wiki.md).

Source: [plugins/playbook/skills/request/SKILL.md](../../plugins/playbook/skills/request/SKILL.md)
