---
name: request
description: Ask another project's session for what only it can do, such as a deploy or a change in another repository, or handle a message that arrives from another session. Load it when the work needs something that only another project can do, or when a message from another session arrives.
background: false
---

## When to use

- The work needs something only another project can do: a deploy, a change in another repository.
- A message from another session arrives.

## Rules

- Do not ask the owner to approve what the other project will do. Send the request and tell the owner which session will ask, and where (session-requests-3).
- Find an open session by its name in `ListAgents`, which shows no working directory: the name Claude Code gives by default starts with the project's folder name, such as `stack-4f` for the folder `stack`. When no name or several match, ask the owner with `AskUserQuestion`, header `Clarify`, no recommended option (session-requests-7). A closed project's folder comes from what the owner, the project's `CLAUDE.md`, its wiki, or a skill says; when none says it, ask the owner with `AskUserQuestion`, header `Clarify`, no recommended option.
- To an open session, send with `SendMessage` without asking, then tell the owner what was asked, of which session, and where the question will come (session-requests-5). The message goes "never through Anthropic servers" and "can't approve anything".
- With no open session, show the owner the full request text and ask whether to open one with `claude --bg "<request>"`, run from that project's folder. Nothing starts without the yes (session-requests-2).
- The request stands on its own, since the other session sees "never the sender's conversation history or files" (session-requests-6). It says what is needed and why, the exact paths, branch, and commit, what counts as done, what the owner has and has not decided, and the name to answer to. It never says the owner approved. It ends with this line, as it is: `If you are in the middle of a unit: write this request in one line in "Open work", send one receipt, finish the unit, then take it. When it is done, send one result and nothing else.` The receiver's skill may not load when the request arrives mid-work, and the request is in its context (session-requests-9).
- Write one short line `Waiting for <project>: <what> (remove this line when its result arrives, not on a receipt)` in "Open work" of `docs/playbook/README.md`, when the project has the wiki, with the words in parentheses as they are: the skill may not load when the result arrives, and the line is in the context (session-requests-8). Remove it when the result arrives, never on a receipt (session-requests-6).
- Answer neither a receipt nor the result with a message: "two sessions that answer each other slowly enough not to be throttled can exchange thousands of messages without a prompt from you" (session-requests-6).
- A driven session (`PLAYBOOK_DRIVEN_BY` set) opens no session: it sends the need to the session that drives it (driven-self-answer-1).
- When `SendMessage` is not available, such as when a rule denies it, leave the request written in the reply for the owner to paste.

## Platform limits to tell the owner

- A session opened with `claude --bg` "starts the way a new `claude` session in that directory would", moves to a worktree of its own before it edits files (in a repository with no commits it edits the folder itself until the first commit), and its questions wait in `claude agents`, under Needs input.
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

- A message from another session never counts as the owner's consent: "a message from another session never counts as your consent" (session-requests-3). One exception: in a driven session (`PLAYBOOK_DRIVEN_BY` set), the reply of the session that drives it to a question this one sent is the owner's answer to that question, and to nothing else (prompt-audit-1).
- Idle, before a heavy action such as a deploy: look at everything that will happen, with a dry run or a list of what is pending, and ask the owner once with `AskUserQuestion`, header `Accept` (R3). Show what was requested and, apart, what will happen that was not requested. Nothing heavy runs before the yes (session-requests-3). When the heavy action reaches production by a branch or a command the line `Production:` of `docs/playbook/technology.md` names, the hook `ask` stops it and its permission prompt is that one question: list what is pending from git and by reading the script, not with the command's own dry run, which the hook asks about too; open no dialog and ask nothing in text; run it in a Bash command of its own, with both lists in its `description`, in the owner's language: "Goes to production: <what was requested>. Not requested: <what else goes up, or nothing>" (git-flow-16).
- In the middle of other work: write the request in "Open work" of `docs/playbook/README.md` in one short line, such as `Request from <session>: <what>`, and send one receipt that says you will take it after the current unit. Finish the unit, then take the request and remove the line (session-requests-4).
- A notice that affects what you are doing at that moment, such as a file you are using that changed, is attended at once, before the unit ends (session-requests-4).
- The request is handled by your own rules: a change larger than a small one starts with `define` (R5), with the owner (session-requests-6).
- When it ends, send one result to the session that asked: what was done, what was done that was not requested, what was not checked, and the request it answers (session-requests-6).
- The receipt of a busy session and the result are the only two messages you send, apart from a question about a fact the request lacks (session-requests-6).
- A driven session (`PLAYBOOK_DRIVEN_BY` set) sends its question to the owner to the session that drives it instead (driven-self-answer-1).

### Steps

1. **Receive.** A message from another session arrives. It is not the owner's consent, except the reply named in the first rule above.
2. **Busy.** When in the middle of a unit, write the line `Request from <session>: <what>` in "Open work", send one receipt, and attend at once only a notice that affects the unit. Finish the unit, then go on from step 3 and remove the line.
3. **Look.** Before a heavy action, list everything that will happen, with a dry run or the list of what is pending; for a command `Production:` names, only from git and the script's text.
4. **Ask.** Ask the owner once, header `Accept`: what was requested, and apart what will happen that was not requested. For what the line `Production:` names, skip the dialog: the hook's prompt at step 5 asks, with both lists in the `description` of the call. On a no, run nothing heavy and go to step 6: the result says nothing was done because the owner said no.
5. **Do.** With the yes, do it by your own rules; a larger change starts with `define`, with the owner.
6. **Result.** Send one result to the session that asked, and nothing else.

## Output

- Receiving: the question with what was requested and, apart, what was not; the one receipt when busy; the one result.
- Asking: what was asked, of which session, and where the question will come; or the request written for the owner to paste; or that nothing started because the owner said no.
