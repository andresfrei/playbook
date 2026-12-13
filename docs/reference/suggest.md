# suggest

The skill `/playbook:suggest` sends a well-founded suggestion or bug about playbook to the plugin's repository as a GitHub issue, from inside the user's own project (user-suggestions-1).

## When it runs

- The user runs `/playbook:suggest` or asks, in their words, to send a suggestion or report a bug about playbook. Never on its own: [close](close.md) and [audit-learning](audit-learning.md) do not offer it.

## What it reads

- The field `repository` of the plugin's `plugin.json`, for the repository the issue goes to (user-suggestions-4), and its field `version` for a Bug. With no field, or one that is not a GitHub URL, it says so and stops.
- `claude --version`, for a Bug.
- `gh auth status`, and the repository's open issues with `gh issue list --search`, to find a similar one (user-suggestions-2).

## What it writes

- It writes no file of the project but the `CLAUDE.md` line below. On the user's yes to the full text, it runs `gh issue create` or, for a similar issue, `gh issue comment`, with the text from a temp file and no label (user-suggestions-7).
- The issue is in English, with the title starting `Bug: ` or `Idea: `, and the fields of the repository's templates `bug.yml` and `idea.yml` as headings. Nothing of the user's project goes in it: no code, paths, names, or data; in an error text, the project's paths and names are replaced with placeholders.
- Without `gh`, or not signed in, it gives a link to the repository's new-issue page with `template` and `title`, never `labels` (user-suggestions-9), and the body to paste, field by field.

## What it asks the owner

- Each of the six rules of user-suggestions-6 the conversation does not already answer, one question at a time: what happened, the piece of playbook quoted, why it is a problem, what it proposes and solves. A case that holds only for the user's project is not sent; it proposes a line for the user's `CLAUDE.md` instead, written only on the user's yes. Two subjects are two issues.
- Whether to send to the repository it names, after showing the English text with a translation into the user's language (user-suggestions-3). Nothing is sent without the yes; a driven session sends this question to the session that drives it.

## Connects to

- [wiki](wiki.md).

Source: [plugins/playbook/skills/suggest/SKILL.md](../../plugins/playbook/skills/suggest/SKILL.md)
