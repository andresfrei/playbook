# Spec of the work code-security

Status: Accepted (code-security-7)

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

The playbook takes little account of the security of the code a project builds with it. `define`'s interview asks nothing about it; when `reviewer` reads a spec it may report only six points, none of them security ("Report nothing outside the six points"); `builder` has no word of it; and the review of a diff names "a security hole" with no criteria. Claude Code's documentation says Claude reviews security only when asked: "`/code-review` checks the current diff for correctness bugs... `/security-review` checks the diff for security vulnerabilities" ([commands], read 2026-12-21), and its example reviewer asks for it in a checklist, "- No exposed secrets or API keys" and "- Input validation implemented" ([sub-agents], read 2026-12-21). The owner wants it taken into account in the review, with no tool of the playbook's own (code-security-1).

A second gap is code the project uses and does not write: a runtime or a dependency with a known vulnerability, such as a critical one in Node, never appears in a diff. The audit reviews the whole project, so it reports them (code-security-2).

Two pieces:

1. **The review.** `reviewer` applies a security list of four points in every review, of a spec and of a diff (code-security-2, code-security-3):
   1. secrets or keys in the code or the logs;
   2. input from outside used without validation (injection);
   3. an action or a piece of data reached without permission (authorization);
   4. personal or internal data exposed, in responses, logs, or errors.

   For a diff, a point the change breaks is a finding, with file, line, and the failing case, as today. For a spec, a seventh point joins the six: a change that touches one of the four points with no requirement or check of the spec covering it, such as a list of a user's records with nothing saying another user cannot read them. The agent's sentence "a case the spec leaves open ... is not a finding" gains the exception of this point, so the agent does not contradict itself. When none applies, it says "no findings": "A reviewer that's asked to find problems will always find *something*" ([best-practices], read 2026-12-21).

2. **The audit.** `audit` gains a fourth part, `security`, explored by its own `auditor` with the other three, also after a first run, and `/playbook:audit security` runs it alone (code-security-6). Every place that names the parts ("wiki, setup, or tools", "all three") names the four. Claude Code's documentation is silent on auditing a project's dependencies or runtime: its security pages cover the diff (`/security-review`), the edits of a session (the plugin `security-guidance`), and a scan of the code (the plugin `claude-security`), none of them the versions in use.
   - The command is the project's, in a new line of `technology.md`, `Security audit: <command>`, one or more commands, such as one for the dependencies (`npm audit --json`) and one for the runtime (`npx is-my-node-vulnerable`, which "compares the version of Node.js you have installed (`process.version`) to the Node.js Security Database", [is-my-node-vulnerable], read 2026-12-21). The plugin names no audit tool (code-security-4, basics-24).
   - The wiki part's definitions gain the line: when it is missing, it is a missing definition, as `Delivery default:` is. The main session proposes a command for the project's stack, checked in that tool's current documentation, with the link and the date, and the question says what the command sends off the machine and where. The owner's yes is the permission for that; later audits run it without asking (code-security-5). The owner may leave the line Open. A driven session does not answer that question by itself: it sends it to the session that drives it, as `.claude/rules/plugin-checks.md` asks of a question that permits sending off the machine.
   - The explorer reads the line, runs each command in the project's folder, and reads its output, not its exit code, since a command may exit non-zero when it finds something, as `npm audit` does. The command is one the brief of the security part allows beyond reading, named in the Rules of the skill, in `plugins/playbook/agents/auditor.md`, and in `docs/reference/auditor.md` (`.claude/rules/agents.md`). It reports one finding per vulnerable package or runtime: its name, the version installed, the severity as the tool gives it, the advisory, the version that fixes it, and the line of output quoted. No threshold of its own (one-audit-3): the command's own flags, written by the owner in the line, filter. With no line, or the line Open, the part says so and reports nothing; when a command is missing, fails, or is offline, it says the part could not be checked and the audit goes on.
   - The main session asks once for the whole batch, as it does for skills behind: define a work to fix them with `define` (recommended), choose which, or leave them, each left one recorded as a decision (audit-decided-1). Nothing is updated by the audit itself (code-security-2).

## Out of scope

- Claude Code's `/security-review` and the plugins `security-guidance` and `claude-security` (code-security-1).
- Questions of security in `define`'s interview, and any instruction to `builder` (code-security-1).
- Running `reviewer` on a change or spec that is not risky: when it runs stays as today (R20, spec-review-4).
- Updating a dependency or a runtime from the audit.

## Technology

Claude Code's own pieces, no new one. The command of `Security audit:` is the project's tool, not the plugin's: the plugin's README lists no optional tool for it. For the check, `npm audit` "submits a description of the dependencies configured in your project to your default registry" and "will exit with a non-zero code if any vulnerability is found" ([npm-audit], read 2026-12-21).

[commands]: https://code.claude.com/docs/en/commands
[sub-agents]: https://code.claude.com/docs/en/sub-agents
[best-practices]: https://code.claude.com/docs/en/best-practices
[npm-audit]: https://docs.npmjs.com/cli/v11/commands/npm-audit
[is-my-node-vulnerable]: https://github.com/nodejs/is-my-node-vulnerable

## Check

The whole check of the repository's `CLAUDE.md` passes, and each unit's live check below meets its count. The live checks follow `.claude/rules/plugin-checks.md`.

## Units

| Unit | Changes | Check | Status |
|------|---------|-------|--------|
| reviewer-security | `plugins/playbook/agents/reviewer.md`: the four points in "Both cases", applied to a diff, the seventh point of a spec, and its exception in the sentence on a case the spec leaves open; `docs/reference/reviewer.md` | A test `tests/reviewer-security_test.sh` that fails when a point of the list, or the seventh point of a spec, is missing from the agent, seen failing on a copy with one removed. Live check: three runs of `reviewer` on a spec fixture with a planted gap (a list of a user's records with no requirement against reading another's) report it in all three; three runs on a diff fixture with a planted secret in code report it in all three; one run on a clean spec and one on a clean diff say "no findings" by meaning | Done: on 2026-12-21, with Claude Code 2.1.354, 8 sessions of `claude -p --plugin-dir` with hooks off and the owner's `CLAUDE.md` excluded, each calling `playbook:reviewer` once, with briefs that named no security point. The planted gap, `GET /records?user=<id>` with nothing tying the id to the caller, was reported as point 7 in 3 of 3, filed under authorization and data exposure; the planted secret, a `whsk_live_` token as a literal in `src/notify.js`, in 3 of 3 as point 1; the clean spec and the clean diff got no finding, each in 1 of 1, the agent listing the security list as not touched. The fixture was read by `reviewer` first: its check of `/health` did not test the header the decision names, and its status lines disagreed, both fixed before counting. The agent's step 3 now says, for point 7, the point of the list left uncovered, since a missing requirement contradicts nothing |
| audit-security | `plugins/playbook/skills/audit/SKILL.md`: the argument and description, the Rules line on commands a brief allows, steps 1 and 2 (four parts), the definition `Security audit:` of the wiki part, the security part with the driven session's question, and the output; `plugins/playbook/agents/auditor.md` (the four parts and the command the security part allows); `docs/reference/audit.md`, `docs/reference/auditor.md` | A test `tests/audit-security_test.sh` that fails when the skill lacks the part `security` in its argument or its parts, or the definition `Security audit:`, seen failing on a copy with each removed. Live check: a throwaway repository with a line "Last audit", a `package-lock.json` holding a dependency with a known advisory, and `Security audit: npm audit --json` in `technology.md`; three sessions of `/playbook:audit security` run `npm audit` (by their tool calls) and show the package with its severity and fixed version in all three; one session with no line says the part was not checked and asks nothing about it | Done: on 2026-12-21, with Claude Code 2.1.354, `lodash` 4.17.20 in the lock, `claude -p --plugin-dir` with hooks off, the owner's `CLAUDE.md` excluded, and `--allowedTools "Bash"`. 3 of 3 sessions launched one `playbook:auditor` whose Bash calls ran `npm audit --json`, and showed lodash with severity high, its four advisories, and the fixed version 4.18.1 that npm gives, then asked once. The session with no line said the part was not checked, ran no audit command, and asked nothing. A first round ran on an earlier text: its no-line session offered to run `/playbook:audit wiki`, so the part now says the main session asks nothing about a missing line, not even that; and its twin fixture kept a decision saying the command runs, which `reviewer` reported, removed before the second round. All four sessions counted ran on the final text |
