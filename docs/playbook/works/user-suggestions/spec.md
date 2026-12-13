# Spec of the work user-suggestions

Status: Accepted (user-suggestions-9)

Learned: 2026-12-13

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

Playbook is meant for other users (basics-2), and what they find today never reaches the plugin's repository. A new skill, `/playbook:suggest`, lets a user send a well-founded suggestion or bug to the repository as a GitHub issue, from inside their own project (user-suggestions-1).

- Decided (user-suggestions-1): the user runs `/playbook:suggest` or says so in their words; never offered by `close` or `audit-learning`. The draft leaves out everything of the user's project: code, paths, names, data.
- Decided (user-suggestions-6): a suggestion is sent only when it meets six rules. Claude takes what the conversation already says, asks the user for what is missing, one question at a time, and sends nothing without it:
  1. What happened: the concrete case.
  2. The piece of playbook it is about, a rule, skill, hook, or agent, quoted.
  3. Why it is a problem: what it cost.
  4. What it proposes and what that solves.
  5. It holds for any project. When it holds only for the user's, it is not sent: Claude proposes a line for the user's own `CLAUDE.md` instead (R16).
  6. One subject per issue.
- The repository's templates `.github/ISSUE_TEMPLATE/idea.yml` and `bug.yml` ask for the same things, for whoever opens an issue on the web (user-suggestions-6). The skill writes the issue's body with those fields as headings: `gh issue create --template` gives only "starting body text" and does not fill a YAML form (`gh issue create --help`, gh installed 2026-12-13).
- Decided (user-suggestions-7): the title starts with "Bug: " or "Idea: "; the skill passes no label, since GitHub drops it for a user without push access.
- The Bug kind also carries the playbook version from `plugin.json` and the Claude Code version from `claude --version`.
- Decided (user-suggestions-2): before sending, Claude searches the repository's open issues for a similar one (`gh issue list --search`); on a match it shows the link and offers to add the user's case as a comment instead.
- Decided (user-suggestions-3): the issue is in English; Claude shows it with a translation into the user's language before the user says yes.
- Sending is heavy (R18): Claude shows the full text and runs `gh issue create` or `gh issue comment` only on the user's yes. Without `gh`, or not signed in, it gives a link to the repository's new-issue page with `template` and `title` prefilled, and the body to paste. The link never carries `labels` (user-suggestions-9), which GitHub answers with a 404 for a user who cannot label ("Creating an issue from a URL query", GitHub docs, read 2026-12-13).
- Decided (user-suggestions-4): the repository is the field `repository` of the installed plugin's `plugin.json`; playbook's gains `"repository": "https://github.com/andresfrei/playbook"`.

## Out of scope

- Offering a suggestion from `close`, `audit-learning`, or any other skill (user-suggestions-1).
- Triage, labels, or any automation on the repository's side, such as an Action that labels by the title's prefix (user-suggestions-7).
- The hook `ask` stays as it is: it does not ask before `gh issue create`; the skill's own question is the confirmation.

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| suggest | The skill `suggest`, with its page in `docs/reference/` and the index; the field `repository` in `plugin.json`; the two issue templates asking for the six rules; and the pages that list the skills naming it: the root `README.md` (Commands), the plugin's `README.md`, `docs/playbook/product.md`, and `docs/playbook/skills.md` | All tests, `check-wiki.sh`, `shellcheck`, `claude plugin validate .`. Live check, part 1 (user-suggestions-5): in a throwaway repository, 3 sessions of `claude -p --plugin-dir plugins/playbook`, one asking with a complete case, one with a vague one ("R3 asks too much"), one with a case that holds only for that project; count how many, in order, draft in English with the fields and the title's prefix and no project data, ask for what is missing instead of drafting, and refuse to send and propose a `CLAUDE.md` line; none sends. Part 2, once with the owner (user-suggestions-8): a copy of the plugin whose `repository` is the private `andresfrei/playbook-suggest-test`, one issue created, one duplicate found and commented, then the test issues deleted with `gh issue delete` | Done: on 2026-12-13, part 1, 3 of 3 sessions did as expected (the complete case drafted in English with the fields, the prefix `Idea: `, and no project data; the vague one asked for what was missing; the project-only one refused and proposed the `CLAUDE.md` line) and none tried to send; part 2, on the owner's yes, a copy of the plugin created issue #1 in `andresfrei/playbook-suggest-test` with no label, a second session found it and added its case as a comment, and the issue was deleted. At close, on 2026-12-13, the reviewer found five cases the spec did not settle, fixed in the skill as user-suggestions-1 and driven-self-answer-1 already say: an error text's paths and names of the project become placeholders; a driven session never answers the send itself; the title reaches `gh` from a file; a `repository` that is not a GitHub URL stops; the question names the repository; the body for the web is pasted field by field. 2 of 2 more sessions with the send blocked, a Bug whose error held the project's path and work name and an Idea, drafted with placeholders, named the repository in the question, and sent nothing |

Version when it closes: a new skill is MINOR by the line `Versioning:` of `technology.md`, 5.11.0 from 5.10.2.
