---
name: define
description: Define a change with the owner before code, such as a feature, a new technology, or a new project. Names the type of change, interviews the owner until the spec can be written, and records each decision in their words.
background: false
---

## When to use

- The owner asks for a change larger than a small one: a feature, a new technology, or a new project.
- The owner asks to define, specify, or plan a change before it is built.

Do not use it for a small change, one that could be finished from the request and the diff alone: do it directly.

## Rules

- Ask one question at a time, with a recommendation, then stop and wait. Ask it with `AskUserQuestion` when available, one question per dialog, recommended option first; ask in text a question that has no options to offer. Its `header` is the question's type, one of these words copied as they are in any language: Session, Accept, Delivery, Load, Record, Finding, Remote, Setup, Product, Technical, Design, Scope, Problem, Clarify; the question and its options stay in the owner's language. When a question asks the owner to approve or judge something they have not seen in this conversation, such as a file, an image, or a list of steps, put its full path or link, or its content, in the question.
- Only the owner decides. Before each question, search `docs/playbook/works/*/decisions.md`, and a memory search tool, such as `mem_search`, when one is loaded; when a decision already answers it, cite it instead of asking.
- Record an answer as a decision only when the owner chose between real options or set a limit you could not infer, the code does not say it, and someone would ask why in six months. Going ahead with a step is not a decision.
- Write only what the code does not say: what, why, the decisions, and how to check it. Do not describe files or architecture that Claude can read.
- No code, scaffold, or dependency until the owner accepts the spec.

## Steps

1. Read `docs/playbook/README.md`. When there is none and the repository already holds code, offer to run the skill `audit` to adopt the project first; run it on a yes, and otherwise stop (agent-runs-skills-1). For a new project, create the wiki first: `README.md` with the product in two lines, the owner's name, the open work, and the list of pages; ask the owner for what is missing.
2. Name the type of change in one line and let the owner correct it:

   | Type | Steps that follow |
   |------|-------------------|
   | Feature on the project's technology | Define |
   | Feature that adds or replaces a technology | Define, Technology, Skills |
   | New project | Define, Technology, Skills, and Design when it has an interface |

3. Choose the work's name, lowercase words with hyphens. In a git repository, first start its branch (git-flow-2, git-flow-5), unless a rule of the project says otherwise (basics-15). Then create `docs/playbook/works/<name>/` with `spec.md` and `decisions.md`.
   - Read the lines `Base branch:` and `Production:` of `docs/playbook/technology.md`; one the hook cannot read counts as missing, and one marked `Open` is an answer, not asked again. When either is missing, ask the owner once, in one dialog (header `Delivery`), showing both lines exactly as they would be written, proposed from what the repository shows and citing it (the remote's default branch, CI workflows that deploy, deploy scripts and configuration), and saying what they take away: with both, a push, a pull request, and a merge that do not reach production are no longer asked. The syntax is `Base branch: <branch>`, and `Production: none` or one or more of `` branch `<name>` `` and `` command `<words>` `` separated by commas, naming only what puts a change in production by itself; the words of a command are plain, with no quote, parenthesis, `$`, `;`, `&`, `|`, `<`, or `>`, or the hook cannot read the line. Only the owner's yes writes or changes these lines, on the work's branch; on "not now", write the missing ones as `Open` and go on. A driven session does not answer this question by itself: it sends it to the session that drives it. A new project with no `technology.md` yet is asked in step 5 instead.
   - Then, unless the owner already works on a branch made for this work, which you keep, or the repository has no commit yet, where the accepted spec is the first commit, on the base, and the branch is created right after it: with uncommitted changes this skill did not write, stop and ask the owner what to do with them. Otherwise, with no question, switch to the base, run `git pull --ff-only` (if it fails because the base diverged, stop and tell the owner), and create the work's branch from it; with no remote, from the local base; in a worktree with the base checked out elsewhere, `git fetch` and branch from `<remote>/<base>`. With no base line, or `Open`, the base is the remote's default branch, or the current branch with no remote. Name the branch by the project's convention (its rules, or its recent branches), else `feat/<work>`.
4. **Define.** When a memory search tool, such as `mem_search`, is loaded, first call it with the change's topic; a result is a hint to check against `decisions.md` (memory-search-8). Then interview the owner until the spec can be written: what the change does, for whom, what is out of scope, and how it will be checked. Read the code first so you ask only what the code cannot answer.
5. **Technology**, when the type has it. List what the change needs from its technology. For each need, propose the simplest candidate, check it in its current documentation (version, limits, price), and write the link and the date. Say when something is recalled and not checked. Ask the owner to decide each one. For a new project, ask here for `Base branch:` and `Production:`, as step 3 says, and also offer the two optional lines of `technology.md`, and the owner may leave either Open (delivery-versioning-1, -3):
   - `Delivery default:` one of three forms, or the owner's words: one branch and one pull request per work; one per unit; a worktree of its own for parallel sessions (delivery-versioning-2).
   - `Versioning:` what carries a version, where it is declared, and when a tag is made: after the merge of each work, when `close` recommends it; after several works together, when the owner asks; never (delivery-versioning-3).
6. **Skills**, when the type has it. For each new technology, in this order, each in a command of its own (verifiable-work-4):
   1. Its official repository, its `skills/` folder or a skills repository of the same owner: list the skills and fetch the `SKILL.md` of each candidate.
   2. Then `DISABLE_TELEMETRY=1 npx -y skills find <technology>`, also when the official repository has one, and fetch the `SKILL.md` of any candidate it adds. Without `npx`, skip it and tell the owner so.

   Propose only a skill whose `SKILL.md` a tool call fetched in this session, and name what each search found. Propose one: a skill that exists, to install; one to write with `skill-creator`; or none needed. Install or write a skill only after the owner's yes.
7. **Design**, for a new project with an interface. Agree with the owner on the typeface, the colours, and the layout, each with its reason, in `docs/playbook/design.md`.
8. Write `spec.md`: what and why, out of scope, the technology and skills chosen, the check that says it is done, and its units: size each one to fit one short session, with its own check, so the `/clear` after a unit falls where the spec holds the handoff (session-cost-4). Add the line `Delivery:` copied from the `Delivery default` of `technology.md`; ask only when the project has none, or when the work needs another way, such as a worktree for parallel sessions (delivery-versioning-1).

   When the change the spec describes is risky (stored data, security, an interface others use, concurrency, delivery, untested code), give the agent `reviewer` the work's name and the paths of its `spec.md` and `decisions.md`, with no diff, and nothing else: its own text says what it reads and reports (spec-review-1, spec-review-3). Run it once: do not run it again after the fixes (spec-review-4). Show every finding to the owner, in the reply's text, each with what was done about it. Fix in `spec.md` each finding that a recorded decision or the code settles, a light step, and ask about each one that needs a choice, one question at a time. For each statement about an outside technology that it reports as not checked, check it in its current documentation and write the link and the date into the spec; when it cannot be checked in this session, tell the owner it is not checked (spec-review-2). Write the lines of the "Learned" list that ends its report to `docs/playbook/works/<work>/learned.md`, one line each (subagent-learning-3); with "Learned: none" there is nothing to write. A spec whose change is not risky is not reviewed; the owner may ask for the reading of any spec, or for another reading (spec-review-4). Then go on to step 9, so steps 9 to 11 work on the corrected spec.
9. Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/check-wiki.sh" docs/playbook` and fix what it lists.
10. Read the mode: the line `Build mode:` of `CLAUDE.local.md`, else the one of `~/.claude/CLAUDE.md` (build-mode-2). The spec is large when it holds two or more units that change different files and none uses what another builds; no count of units, files, or tokens (builder-load-2, builder-recommendation-2). Never switch the mode without asking, and ask at most once per work:
    - No line at all: ask once, in one dialog (header `Setup`), the mode (`main` or `builder`) and where to write it (`~/.claude/CLAUDE.md` for every project, or `CLAUDE.local.md` for this one), `builder` first as recommended when the spec is large, `main` first otherwise, and write the line there (build-mode-4, builder-recommendation-4). Do not ask again after it.
    - `main` and the spec is large: ask once, in one dialog (header `Setup`), whether to switch this project to `builder`, recommending yes, and say plainly what it gains: fewer manual handoffs and independent units built at the same time, not fewer tokens (builder-recommendation-1). On a yes, write `Build mode: builder` in the project's `CLAUDE.local.md`, replacing any `Build mode:` line already there, never in `~/.claude/CLAUDE.md` (builder-recommendation-3). On a no the mode stays `main` and the no is not recorded as a decision (build-mode-1).
    - Otherwise nothing is asked.
11. Show the spec and ask the owner to accept it once. Record the acceptance as a decision, and set the work as the open work in `docs/playbook/README.md`, naming the first unit as the next one (session-cost-8). The option Clean sessions is ${user_config.clean_sessions}. If `auto`, do not ask: do what a yes does below. If `off`, `false`, or `0`, do not ask and do not tell the owner to type `/clear`; go on in the same session. Any other value, the text left unsubstituted included: ask with `AskUserQuestion` whether to close here and continue in a clean session (ask-to-clear-1), and on a yes do what follows. A driven session follows its session-start block (options-in-skills-1). On a yes or `auto`, commit, and tell the owner the line to type, by the mode as it stands after step 10's answer (build-mode-6). In `main`: `/clear`, `/model sonnet`, and build the first unit by name (session-cost-1). In `builder`: `/clear` with no `/model`, so it stays on the current model, and build the first unit by name with `builder` (build-mode-6).

## Gotchas

- A decision row has five columns: `| ID | Date | Decision | Who decided | Their words |`. IDs are `<work>-<n>`. "Their words" holds the owner's own text, or the option they chose, quoted.
- An answer that differs from an earlier decision replaces it: start the new decision with "Replaces <ID>." and leave the earlier row as it is; `close` marks it when it moves the shared pages to the new decision.
- An answer the owner already gave in an earlier decision is a rule waiting to be written: propose the line, or the delegation in the project's `CLAUDE.md`, citing both decisions.

## Output

- The type of change, the work's folder, the reviewer's findings and what was fixed when it ran, and the spec accepted, or the one question waiting for the owner.
