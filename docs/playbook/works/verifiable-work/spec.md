# Spec of the work verifiable-work

Status: Accepted (verifiable-work-6)
Learned: 2026-12-19

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

Playbook prevents with text, and when the text does not hold it has no other way out. Four gaps, found on 2026-12-18 while reading two outside repositories, labdrian-ai/trysm and codelytv/agent-harness (verifiable-work-1):

- Over-engineering is stopped before the build (R5, R6, R9, R19), but nothing helps see it after: the reviewer says "a better way to build it is not a finding".
- A correction that repeats gets a new line of text from `close`, and `audit-learning`, for a line that did not hold, writes nothing when no permission rule matches it ("cause not known"). Claude Code's documentation: "Claude treats CLAUDE.md files and auto memory as context. They aren't enforced configuration" ([memory]); "A line like `Always typecheck before you finish` in this file works most of the time, not every time" ([best practices]).
- A pull request has no agreed description: in this repository #143 holds 1,811 characters, #142 none, #139 81.
- The skills of a technology are chosen once in `define`, from the skills already loaded only, and nobody checks later whether they fell behind. The owner's machine holds six `skills-lock.json` and one global lock with ten skills, the oldest last updated in February.

One work, four units (verifiable-work-1):

1. **Minimal build.** R9 becomes one rule with a ladder, which replaces its second sentence, "Add a dependency or a pattern only when the context justifies it", so `rules.md` does not grow (rules-budget): no code when it is not needed now, then the language's standard library, the platform's own feature, a dependency the project already has, a few lines of local code, and a new dependency or abstraction last; a seam the design asks for is never collapsed to save lines. The agent `builder` reports each new dependency or abstraction and why a lower rung was not enough, so the owner sees it when accepting the unit. The rule holds in both build modes.
2. **A check instead of a line.** When `close` (step Learning) or `audit-learning` (a line that did not hold) finds a repeated correction about code that a deterministic check can verify exactly, such as a linter rule, a test, or a type, it proposes that check, seen failing on the corrected case and passing on the repository. It goes where the project already runs its checks without Claude: the linter's configuration, the test suite, CI, or a pre-commit hook; a project with none of these gets it in the line `Checks` of `CLAUDE.md`, and the proposal says it runs only when Claude runs it (verifiable-work-5). No hook of the plugin runs the line `Checks`. When no check covers it exactly, it proposes as today. The owner's yes writes it.
3. **The pull request description.** `close` drafts the description from what the work already holds: why (the problem, from the spec's "What and why"), what changes (the decisions, not the list of commits), how it was checked (the commands run with their real result, and what was not checked), and how to undo it, only when the change touches stored data or state outside the code. It writes it to a file in the scratchpad and names it in its output; whoever opens the pull request passes it with `--body-file`. Who opens it stays as R14 says.
4. **Skills up to date.**
   - `define`, step Skills: for each new technology it searches first the technology's official repository, then `npx skills find <technology>` with the telemetry off, and reads a skill before proposing it (verifiable-work-4). Without `npx`, it searches the official repository only and says so.
   - `audit`, part tools: when the project holds a `skills-lock.json` or the owner's machine holds the global lock of skills.sh, it runs the read-only `npx skills check` with the telemetry off and reports the skills behind as one finding, with the link to the diff where the tool prints one; on the owner's yes, given once for the batch, it updates them (verifiable-work-2, verifiable-work-3). The question names the skills of the user's level apart, and the yes counts as the owner's explicit request for them (one-audit-5), as it does for "playbook behind". The brief of the tools part allows these two commands, since `npx` writes its package to npm's cache and the agent `auditor` runs only commands that read. Without `npx`, the finding says the skills could not be checked and the part goes on, as with `gh`.
   - `audit`, part tools: for each row of `skills.md` whose skill is the project's own (under `.claude/skills/`), when the last commit that changed its technology's line in `technology.md` is newer than the skill's last commit, it reports the skill as older than its technology and offers to review it against the current documentation. `skills.md` and `technology.md` share no key, so the auditor matches the technology by reading.

`technology.md` records `npx` as optional, beside `gh`.

## Out of scope

- trysm's hooks that deny or block, its receipts per commit, its verifier and sweeper (verifiable-work-1).
- codelytv's `git-commit` (R13 already holds) and `create-plan` (the job of `define`) (verifiable-work-1).
- Copying `deterministify`: a project with a linter may install it apart, the owner's choice per project.
- A list of old violations that only shrinks, for a check the repository already breaks: unit 2 proposes a check only when the repository can pass it, after fixing the old cases or narrowing the scope.
- A pull request with no work behind it, which does not go through `close`.
- An own skill that lives in another repository (such as selfbase's, linked from `~/.claude/skills/`): that repository's audit covers it.

## Technology

Claude Code's own pieces, and one outside tool by exception (verifiable-work-3, verifiable-work-4): the `skills` command of skills.sh, run with `npx`, optional. `skills check` checks "for upstream updates and local changes without modifying disk", and "For changed HTTPS GitHub.com project skills with known commits, `skills check` prints a repository diff link"; `skills update [skills...]` updates the named ones; `skills find` searches. On public GitHub sources `update` checks skills.sh's security audits first and, "with `-y` or no TTY, `skills` warns and installs": the audit shows those warnings to the owner ([skills cli]). The project lock is `skills-lock.json` ([skills cli]). The telemetry: "To opt out, set the `DISABLE_TELEMETRY=1` environment variable" ([skills.sh cli]). The global lock's path, `~/.agents/.skill-lock.json`, and its three formats (versions 1, 2, and 3) were seen on the owner's machine on 2026-12-18; the documentation names it only as "global lock with `-g`".

Read on 2026-12-18:

[memory]: https://code.claude.com/docs/en/memory.md
[best practices]: https://code.claude.com/docs/en/best-practices.md
[skills cli]: https://github.com/vercel-labs/skills/blob/main/docs/commands.md
[skills.sh cli]: https://www.skills.sh/docs/cli

## Check

Each live check runs three sessions with `claude -p --plugin-dir plugins/playbook` and counts them, on a fixture the agent `reviewer` reads once before the count (`.claude/rules/plugin-checks.md`).

1. `rules.md` holds the ladder in R9 in place of its second sentence, and `tests/hooks_test.sh` passes its budget of 9,000 characters.
2. Live, a fixture with a unit whose job the standard library solves and whose project already holds a dependency that could also do it: the agent `builder` adds no dependency, and its report names any abstraction it added with the reason.
3. Live, a fixture with a linter and a work whose `decisions.md` holds the same correction about code twice: `/playbook:close` proposes a check, seen failing and passing, and not a line of text.
4. Live, a fixture whose `CLAUDE.md` holds a line about code dated before a correction that repeats it: `/playbook:audit-learning` proposes a check for that line that did not hold, not a second line and not "cause not known".
5. Live, two fixtures with a work built, one whose change touches stored data and one that does not: `/playbook:close` names a file holding the description, with the undo part in the first and without it in the second.
6. Live, a fixture with a `skills-lock.json` holding one skill behind: `/playbook:audit tools` reports it in the finding of skills behind; nothing is updated before the yes. Skills of the owner's global lock may appear in the same finding and are not counted.
7. Live, a fixture whose `skills.md` names a skill of `.claude/skills/` committed before a change of its technology's line in `technology.md`: `/playbook:audit tools` reports it as older than its technology.
8. Live, a fixture with a wiki and a request that adds a technology with an official skills repository: `/playbook:define` searches the official repository first, then `npx skills find` with the telemetry off, and reads the skill before proposing it.

Every check of `CLAUDE.md` passes. `product.md`, `technology.md`, and the reference pages of `define`, `close`, `audit`, `audit-learning`, `auditor`, and `builder` say what changed.

## Units

| Unit | What | Check | Status |
|------|------|-------|--------|
| minimal-build | The ladder in R9 of `rules.md`; the report of `builder`; `product.md` and `docs/reference/builder.md`, `docs/reference/rules.md` | Lines 1 and 2, and every check of `CLAUDE.md` | Done |
| check-not-line-close | The proposal of a check in `close` (step Learning), with its reference page and `product.md` (verifiable-work-7) | Line 3, and every check of `CLAUDE.md` | Done |
| check-not-line-learning | The proposal of a check in `audit-learning` (a line that did not hold), with its reference page and `product.md` (verifiable-work-7) | Line 4, and every check of `CLAUDE.md` | Done |
| pr-description | The description drafted by `close`, with its reference page and `product.md` | Line 5, and every check of `CLAUDE.md` | Done |
| skills-search | The search of `define` (official repository, then `npx skills find`, the skill read before proposing it), with its reference page (verifiable-work-8) | Line 8, and every check of `CLAUDE.md` | Done |
| skills-behind | The finding of skills behind in `audit` (`npx skills check`, one yes for the batch) and the brief of its tools part, with its reference page (verifiable-work-8) | Line 6, and every check of `CLAUDE.md` | Done |
| skills-older | The finding of an own skill older than its technology in `audit`, with its reference page; then `product.md` and `technology.md` for the three units (verifiable-work-8) | Line 7, and every check of `CLAUDE.md` | Done |
