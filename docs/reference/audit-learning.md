# audit-learning

The skill `/playbook:audit-learning` finds what repeats across the project's works and proposes a delegation, a rule, a skill, or an agent for the owner to accept. It also reads the dialogs the owner answered, by type.

## When it runs

- The owner runs `/playbook:audit-learning` or asks for it, or says yes when [close](close.md) offers it after a whole work closes.
- A repetition is the same thing in two different works; once is not enough.

## What it reads

- The works under `docs/playbook/works/` that have a `spec.md` and no line `Learned:`. Audit folders (`audit-<YYYY-MM-DD>`) are left out. Works with no `spec.md` are history, only searched with `git grep`. When no work is pending it says so and goes on to the dialogs.
- A subagent reads the `decisions.md` of each pending work and searches the other works for the same subjects, looking at the owner's words, decisions marked "Replaced by" or "Replaces", and reviewer findings. It returns each subject that appears in two works, with both quotes and any line of `CLAUDE.md`, `.claude/rules/`, or a skill that already covers it.
- Then the answered dialogs, the lines of the [capture](capture.md) hook (dialog-learning-6). Without `jq` or a data folder it says so and reads only the works. On the first run, when the data folder has no marker `imported`, it runs the import and shows its result; the import writes that marker, so it runs once.
- It runs the table script into a temporary folder and splits the questions whose header is not one of the fourteen types (the Spanish words of translated-headers-1 count as their types) into batches of 300; one subagent per batch, all at once, classifies them by reading, never by keywords (dialog-learning-7). The table script runs again with those types and shows the table by type (times asked, share that took the first option, projects), the count of answers in the owner's own words, the departures of this project, and the share of untyped lines among the hook's. The lines stay on the machine; no step copies them into a repository.

## What it does with a line that did not hold

- In the works, a line of `CLAUDE.md` or `.claude/rules/` did not hold when the same correction repeats in a work dated after the line; the subagent returns the line's date, written in it or the date of the decision whose ID it names, and the dates of the two decisions. A line with no date is not judged and is named in the output.
- In the dialogs, for each delegation line of the project's `CLAUDE.md` and of `~/.claude/CLAUDE.md`, the count runs in batches (rule-promotion-7): one command writes the questions asked after the earliest date, one line each, into batches of 300; one subagent per batch counts the questions the line answers that were asked after its date, by project, and returns the counts and the first and last day, never the questions (dialog-learning-6); the session adds the batches. A line with no date is skipped and named.
- It proposes no second line of text, no `allow` rule, no Claude Code hook, and not [suggest](suggest.md). It proposes by what the line covers:
  - A correction about code that a deterministic check can verify exactly, such as a linter rule, a test, or a type: that check, before "cause not known" (verifiable-work-1). It drafts the check and sees it fail on the corrected case and pass on the repository as it is; when the repository does not pass it, it fixes the old cases or narrows the scope first, and on a no it removes the draft. It goes where the project already runs its checks without Claude: the linter's configuration, the test suite, CI, or a pre-commit hook (verifiable-work-5). A project with none gets it in the line `Checks` of `CLAUDE.md`, and the proposal says it runs only when Claude runs it. It is written only on the owner's yes, as shown.
  - A command or a path a permission rule can match: an `ask` or `deny` rule in the project's `.claude/settings.json`, written with `settings-write.sh` where [permissions](permissions.md) writes them, only on the owner's yes and with the exact rule shown.
  - A question or a step that a rule or a skill of the playbook makes: nothing to write, a decision with the counts that names the plugin's rule as the cause (rule-promotion-3).
  - Neither: nothing to write, a decision with the counts and "cause not known".

## What it writes

- Only what the owner accepts: a line in the project's `CLAUDE.md` for the same answer, a rule for the same correction, a skill (written with `skill-creator`) for the same procedure, an agent for a repeated task with long output. For a subject replaced twice, no tool: a warning for [define](define.md), recorded as a decision. A piece already covering the subject is adjusted instead, except for a line that did not hold, above.
- From the dialogs, one proposal at a time and never by a number alone: a delegation for a type only when its questions are one question asked again and again, the first option was taken almost every time, and git undoes a wrong answer, never for Delivery or Remote, and never for a question a delegation line already answers; in the project's `CLAUDE.md`, or in `~/.claude/CLAUDE.md` when the same answer repeats across projects. A departure that is a fact the agent did not have becomes a line for the wiki or `CLAUDE.md`; a recommendation that missed more than once, a correction of its rule or skill; an idea outside the options is only counted.
- For a line that did not hold, a check in the file shown, a permission rule in the project's `.claude/settings.json`, or only a decision with the counts.
- Each answer, yes or no, as a decision with the owner's words, in the open work's `decisions.md` or in `docs/playbook/works/audit-<date>/decisions.md`.
- The line `Learned: <date>` in each pending work's `spec.md`, under `Status:`, whether or not anything was proposed.
- It runs the [wiki](wiki.md) check and fixes what it lists. It keeps no record of its own: the dialogs file is the hook's, and the skill writes into it only through the import.

## What it asks the owner

- One proposal at a time: the kind, both decision IDs with their quotes, the exact line or the piece's name and job, where it goes, and a recommendation. The table is shown first. A new piece is a medium step, so nothing is written without the owner's yes.

## Connects to

- [close](close.md), which offers it.
- [define](define.md), [rules](rules.md), and [wiki](wiki.md).

Source: [plugins/playbook/skills/audit-learning/SKILL.md](../../plugins/playbook/skills/audit-learning/SKILL.md)
