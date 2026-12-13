---
name: suggest
description: Send a well-founded suggestion or bug about playbook to the plugin's repository as a GitHub issue, when the user asks for it with /playbook:suggest or in their words.
background: false
---

## When to use

- The user runs `/playbook:suggest` or asks, in their words, to send a suggestion or report a bug about playbook. Never on your own: `close` and `audit-learning` do not offer it (user-suggestions-1).

## Rules

- Send only a suggestion that meets six rules (user-suggestions-6). Take what the conversation already says, ask for what is missing, and send nothing without it:
  1. What happened: the concrete case.
  2. The piece of playbook it is about, a rule, skill, hook, or agent, quoted.
  3. Why it is a problem: what it cost.
  4. What it proposes and what that solves.
  5. It holds for any project. When it holds only for the user's, do not send it; propose a line for the user's own `CLAUDE.md` instead (R16).
  6. One subject per issue.
- Nothing of the user's project goes in the text: no code, paths, names, or data (user-suggestions-1). This wins over an exact error text: replace the project's paths and names in it with placeholders such as `<project>/<file>`.
- The issue is in English, and it is shown with a translation into the user's language before the yes (user-suggestions-3).
- Sending is heavy (R18): nothing is sent without the user's yes to the full text. Never answer the send yourself: a driven session sends that question to the session that drives it (driven-self-answer-1). Pass no label (user-suggestions-7).
- Ask with `AskUserQuestion` when available, one question at a time, with the `header` word `Clarify` (copied as it is, no recommended option) for a missing fact and `Delivery` for the send; the question and its options stay in the user's language.

## Steps

1. **Repository.** Read the field `repository` of `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json` and take `<owner>/<repo>` from its URL (user-suggestions-4). With no field, or a URL that is not `https://github.com/<owner>/<repo>`, say so and stop.
2. **Gather.** Take what the conversation says for rules 1 to 4 and ask for each missing one, one question at a time. Without them, draft and send nothing.
3. **Holds for any project, one subject.** When the case holds only for the user's project (rule 5), do not send: propose one line for the user's own `CLAUDE.md`, and write it only on the user's yes (R16). With two subjects (rule 6), make two issues, one at a time.
4. **Draft.** The kind is Bug or Idea. The title starts with `Bug: ` or `Idea: ` (user-suggestions-7). The body has these headings, in this order, each with its text:
   - `### What happened` (for a Bug, with the exact error text, the project's paths and names replaced)
   - `### The piece of playbook it is about`
   - `### Why it is a problem`
   - `### What you propose and what it solves`
   - For a Bug, also `### Playbook version` (field `version` of the same `plugin.json`) and `### Claude Code version` (`claude --version`).

   Write the body to a temp file made with `mktemp`, and the title, alone on one line, to a second one. Write each with a heredoc whose delimiter is quoted (`<<'EOF'`), so the shell changes nothing in them.
5. **`gh`.** Run `gh auth status`. When `gh` is missing or not signed in, go to step 8.
6. **Duplicates.** Run `gh issue list --repo <owner>/<repo> --state open --search '<key words>'`. On a similar issue, show its link and offer to add the user's case as a comment instead of a new issue (user-suggestions-2).
7. **Show and send.** Show the full English text, title and body, and its translation, and ask whether to send, naming `<owner>/<repo>` in the question. Only on the yes run `gh issue create --repo <owner>/<repo> --title "$(cat <title file>)" --body-file <body file>`, or `gh issue comment <number> --repo <owner>/<repo> --body-file <body file>` for a comment, and show the resulting link. The title reaches `gh` from its file, never typed into the command, where the shell runs a backtick and expands `$` and the title sent would differ from the one approved; the key words of the search go in single quotes. On a no, send nothing. When the command fails, show its message, stop, and do not retry.
8. **Without `gh`.** Show the same text and translation, and give the link `https://github.com/<owner>/<repo>/issues/new?template=<bug.yml|idea.yml>&title=<URL-encoded title>` with the body to paste, each heading's text into the form's field of the same name. The link never carries `labels` (user-suggestions-9).

## Output

- The link of the issue or comment; or the prefilled link and the body to paste; or why nothing was sent: a rule not met, the user's no, or a `repository` field missing or not on GitHub.
