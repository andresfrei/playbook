# reviewer

The agent `reviewer` is a read-only second reader of a change or of a spec: it checks the change against its spec, or the spec against the decisions and the code, from a context that did not write it.

## When it runs

- On a risky change before delivery: stored data, security, an interface others use, concurrency, delivery, or untested code. [close](close.md) runs it for a risky change, The rules ask for it on a risky change (R20), with the path of a file that holds the diff, since it has no shell to run `git` (readme-budget-2).
- On a risky spec with no diff, before its acceptance: [define](define.md) runs it once, after writing the spec (spec-review-1, spec-review-4).
- Its tools are Read, Glob, and Grep. It opens no documentation on the web (spec-review-2).

## What it reads

- The brief: the spec (or the request) and a file that holds the diff; or, for a spec, the work's name and the paths of its `spec.md` and `decisions.md`, with no diff.
- For a change: the spec and the diff, then the files the diff touches, as far as it needs.
- For a spec: the spec and the work's `decisions.md`, against the code, the wiki's shared pages (`product.md`, `technology.md`, `skills.md`, `design.md`, those that exist), and the project's rules (`CLAUDE.md` and `.claude/rules/`). The `decisions.md` of other works stay out (spec-review-3).

## What it writes

- Nothing: it changes no file.
- It reports only gaps that affect correctness: a requirement not met, a case that fails, data lost, a point of the security list broken, a broken interface. For each, the file and line, the failing case (input or state, then the wrong result), and how sure it is. It skips style. When nothing affects correctness, it says "no findings".
- For a spec it reports only seven points: a decision the spec does not carry or contradicts; a statement of a shared page or a project rule the spec contradicts (spec-review-3); a statement about the repository that is false; a unit with no check that can be run, that does not test the result, or that cannot work as written; two statements that contradict each other, or a unit that needs something no unit builds; a statement about an outside technology with no link and date; and a change that touches a point of the security list with no requirement or check of the spec covering it, such as a list of a user's records with nothing saying another user cannot read them (code-security-2, code-security-3). It does not check an outside technology: it reports it as not checked, for the caller to check (spec-review-2). For each, it gives the spec's line, what it contradicts, and how sure it is.
- In every review, of a spec and of a diff, it applies a security list of four points: secrets or keys in the code or the logs; input from outside used without validation (injection); an action or a piece of data reached without permission (authorization); personal or internal data exposed, in responses, logs, or errors (code-security-2, code-security-3). For a diff, a point the change breaks is a finding, with file, line, and failing case; for a spec, it is the seventh point.
- It ends with a list "Learned" naming the work's `learned.md`: for a spec, the work the brief names; for a change with its diff, the open work, or `docs/playbook/learned.md` when no work is open. The main session writes the lines and [close](close.md) sorts them; with nothing learned it says "Learned: none" (subagent-learning-4, subagent-learning-5).

## What it asks the owner

- Nothing.

## Connects to

- [close](close.md), which runs it on a risky change and shows its findings.
- [define](define.md), which runs it on a risky spec and shows its findings.
- [builder](builder.md), whose work it may read, and [build-mode](build-mode.md).
- [rules](rules.md).

Source: [plugins/playbook/agents/reviewer.md](../../plugins/playbook/agents/reviewer.md)
