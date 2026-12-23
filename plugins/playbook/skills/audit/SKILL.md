---
name: audit
description: Audit what sets up Claude in a project, on the owner's request. On its first run it adopts the project. Then `auditor` agents read the wiki against the code, what loads into context against the documentation's limits, the tools for collisions and updates, and the runtime and dependencies for known vulnerabilities; one table of findings follows, for the owner to resolve. Argument: wiki, setup, tools, or security runs that part alone; none runs all.
argument-hint: "[wiki|setup|tools|security]"
background: false
---

## When to use

- The owner runs `/playbook:audit` or asks for an audit, or says yes when you offer one: when the session start recommends it, before a release, when `close` suggests it, or after installing or removing a tool (agent-runs-skills-1).
- The argument picks the parts (one-audit-9): `wiki`, `setup`, `tools`, or `security` runs that part alone, with one explorer; with no argument, run all four (code-security-6).

## Rules

- Explore first, propose after (one-audit-6). The explorers change nothing in the project: they run only commands that read, apart from those the brief allows, such as `npx skills check`, which writes only to npm's cache (audit-2026-12-18-15), and the command of the line `Security audit:` of `technology.md`, which the owner allowed when the line was written (code-security-5); the owner is asked only when all of them have ended.
- Change nothing tied to a finding until the owner resolves it. Fix what the check lists when it is light, such as a broken link, and, when the wiki part ran, write the line "Last audit" without asking.
- The wiki part reports contradictions, statements of a shared page that the code, another page, or a newer decision says otherwise, and the missing definitions of its step 3. Skip style and wording. The setup part also reports the limits of the documentation that a piece passes, and proposals to load content on demand.
- Quote both sides with file and line. Say when a side is inferred rather than read.
- Suggest; the owner decides. Turn off or remove no tool unless the owner says so.
- What belongs to the project changes on the owner's yes, with Claude Code's own commands and settings. The level of a piece is the one `startup-context.sh` gives: the project's `MEMORY.md` belongs to the project, though it lives under `~/.claude/projects/`. What belongs to the user's level, such as `~/.claude/CLAUDE.md` or `~/.claude/skills/`, is checked and proposed for, and changed only when the owner asks for it explicitly (one-audit-5).
- Say nothing of a tool that does not collide, and keep no list of tools in the wiki: Claude Code knows what is on.
- Ask one question at a time, with a recommendation, then stop and wait. Ask it with `AskUserQuestion` when available, one question per dialog, recommended option first; ask in text a question that has no options to offer. Its `header` is the question's type, one of these words copied as they are in any language: Session, Accept, Delivery, Load, Record, Finding, Remote, Setup, Product, Technical, Design, Scope, Problem, Clarify; the question and its options stay in the owner's language. When a question asks the owner to approve or judge something they have not seen in this conversation, such as a file, an image, or a list of steps, put its full path or link, or its content, in the question.

## Steps

1. **First run.** When `docs/playbook/README.md` is missing, or has no line that starts with `Last audit:`, read [first-run.md](first-run.md) and do its steps first, in the main session, before any explorer. It writes files, so no explorer does it. After it, go on with step 2 for all four parts, whatever the argument, so that the adoption leaves the tools in order too (one-audit-11).
2. **Explore.** Launch the `auditor` agent for each part chosen (one-audit-8): with no argument, the four in ONE message (wiki, setup, tools, security); with an argument, only that one. Each brief names the part, copies its steps from the part below, with any command a step says the brief allows, and asks for findings in this form: a finding between two sources with both quotes, each with file and line; a finding of one source with its quote, file and line, and the number or the limit. The brief of the setup explorer also asks it to return the table of `/context` verbatim, apart from the findings: it is not a finding. Wait until all of them have ended.
3. **Cross.** Join the findings, remove duplicates, and keep the rest. For each finding, search `docs/playbook/works/*/decisions.md` for a decision that already resolves it; an explorer reads decisions only to check a page against the newest one, and the main session crosses. When its quote is the same, the finding stays in the one table with "Already decided: <ID>" and is not asked; when the quote changed, it is a new finding (audit-decided-1). When an explorer failed, say so, go on with the others' findings, and offer to run that part again.
4. **Show.** One table with every finding: the part, the quote or quotes with file and line, the number or the limit, and your recommendation. Say why a finding is dropped; hide none. A finding marked "Already decided" is shown, not asked. When nothing was found, say so in one line. After the table, when the setup part ran, show its table of categories from `/context`; when the setup part did not run, or its `/context` failed, advise the owner to run `/context` (context-measure-1).
5. **Ask.** Resolve each finding with the owner, one at a time, as the part says. Skip those marked "Already decided". When the owner leaves a finding as it is, record it as a decision: in the open work's `decisions.md`, or in `docs/playbook/works/audit-<date>/decisions.md` when none is open; the decision quotes the finding with its file, as the explorer gave it (audit-decided-1).
6. **Apply.** Make the light fixes, and the changes the owner said yes to. When the wiki part ran (no argument, `wiki`, or a first run), write in `docs/playbook/README.md` one line that starts with `Last audit:`, as `Last audit: <date>, after work <last closed work>. Contradictions: <found>, <resolved>.`, replacing the previous one, without asking. Run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/check-wiki.sh" docs/playbook` again.
   On a first run, after writing the line "Last audit", offer the permissions wizard once with `AskUserQuestion`: run `/playbook:permissions` now (recommended), or not. On a yes, follow the skill `permissions`. Later audits do not offer it: the first run happens only once, since it writes the "Last audit" line (permissions-wizard-4).

## Wiki part

The explorer:

1. Runs `sh "${CLAUDE_PLUGIN_ROOT}/scripts/check-wiki.sh" docs/playbook` and lists what it reports; it fixes nothing.
2. For each shared page (`docs/playbook/*.md`), reads each statement and checks it against the code: versions against the manifests, rules of the product against the behaviour, technology against the dependencies. Checks it also against the other pages and the newest decision on the same subject.
3. **Definitions.** Checks that the wiki defines each item below, in `docs/playbook/README.md`, `product.md`, `technology.md`, or the line `Checks` of the project's `CLAUDE.md`. Reports each item missing. An item marked Open on its page is not reported (delivery-versioning-1, -3, session-cost-7):
   - the product and its owner;
   - the technology and its versions;
   - how a change is checked;
   - the versioning policy: the line `Versioning:` of `technology.md`;
   - the default way of delivery: the line `Delivery default:` of `technology.md`;
   - the security audit: the line `Security audit:` of `technology.md` (code-security-4).

   An item stays on this list only while a skill of the playbook reads it.

The main session, after the table, in step 5:

- For a missing definition, proposes to define it, one at a time; the owner may leave it Open, marked Open on its page.
- For a missing `Security audit:`, the proposal is a command for the project's stack, checked in that tool's current documentation, with the link and the date. The question says what the command sends off the machine and where. The owner's yes is the permission for that, and later audits run it without asking (code-security-5). A driven session does not answer this question by itself: it sends it to the session that drives it.
- For each contradiction, asks the owner to resolve it, one at a time:
  - The code is right: record the owner's answer as a decision, in the open work's `decisions.md` or, when none is open, in `docs/playbook/works/audit-<date>/decisions.md`. In the same edit, update the page, write "Replaced by <ID>" at the start of the old decision's cell, and move the page's citation to the new ID.
  - The wiki is right: the code has a bug; propose the fix, to be built as any change.
  - Not known: mark the statement Open on the page.
- When a kind of contradiction was found before, such as a version bumped without `technology.md`, proposes the line that prevents it, as `close` does in its learning step.

## Setup part

The explorer runs `sh "${CLAUDE_PLUGIN_ROOT}/scripts/startup-context.sh"` in the project and reads the files it lists. It also runs `claude -p "/skill-doctor"` in the project, a command that reads, and reports the skills the report flags as loaded but never used, with no threshold of its own (one-audit-3). It also runs `claude -p "/context"` in the project, a command that reads, and returns its table of categories (system prompt, tools, MCP, custom agents, memory files, skills) and its lists of memory files, skills, and custom agents with their tokens. These numbers are not findings: no threshold of its own (one-audit-3, context-measure-1). Each finding says the level the script's table gives its piece: project, user, or plugin. For each piece it reports (one-audit-3, one-audit-5):

1. **Collisions between pieces**, with both quotes: an instruction that another file negates, a generated file whose source no longer exists (memory-rules-3).
2. **A limit of the documentation passed**, with the number: 200 lines per `CLAUDE.md`, 200 lines or 25KB of `MEMORY.md`, 9,000 characters of `docs/playbook/README.md`, what its hook loads. The playbook sets no threshold of its own.
3. **Content that applies only sometimes**, with a proposal of the documentation's way to load it on demand: a skill, `paths:` in a rule, a `CLAUDE.md` in a subfolder, or a memory topic file. A memory topic file is proposed only for a fact, never for an order, which is an instruction Claude must always follow (memory-rules-3).
4. **Skills never used**, one finding per source of the report that has them (claude.ai sync, user, project, plugin), each listing the skills, their context cost, and the report's verdict line as the quote. The level follows the source: a plugin's skills are plugin, a project's are project, the rest are user (skill-usage-1, skill-usage-2).
5. **Orders in the auto memory.** The explorer reads the project's `MEMORY.md` and every topic file `MEMORY.md` links. Topic files do not load at startup, so it opens them itself; `startup-context.sh` does not change (memory-rules-2, memory-rules-3). It reports each line written as an order Claude must always follow (always, never, do not do X), with its quote, file, and line. Soft preferences, corrections, and facts stay in memory and are not reported; the form decides, so a correction or a memory of type feedback written as an order is reported (memory-rules-1). Claude Code 2.1.348 no longer presents `MEMORY.md` as instructions it must follow exactly, and strict rules go in `CLAUDE.md`. The proposal follows the levels (memory-rules-3): a rule for this project goes to the project's `CLAUDE.md`, or to `.claude/rules/` with `paths:` when it applies to some files only; a rule for every project is proposed for `~/.claude/CLAUDE.md`, and changed there only when the owner asks for it explicitly: choosing that destination in the question is the explicit request (one-audit-5, memory-rules-4). When the same rule is already in a `CLAUDE.md` or a rule file, the finding quotes both and proposes deleting the memory line.

When either report fails (`/skill-doctor` or `/context`), such as in a session that skips feature flags, the explorer says so and the part goes on.

These are not findings: a `[[link]]` in a memory file that matches no file (memory allows it), and an instruction of the project's `CLAUDE.md` or of `~/.claude/CLAUDE.md` that differs from a rule of the plugin when it is a delegation, as R6 says, since the owner's and the project's rules win (audit-decided-1, audit-2026-11-29-3).

The main session asks about each finding, one at a time, and applies the answer: a piece of the project changes on the owner's yes; a piece of the user's level is proposed for and changed only when the owner asks for it explicitly.

On the owner's yes to a memory order, it writes the line at the destination and removes it from the memory file, in the same change; when the rule is already at the destination, it only removes the memory line (memory-rules-1, memory-rules-3). When the order is a `MEMORY.md` index line, which is also the only link to its topic file, it rewrites the line as a neutral pointer that keeps the link, instead of removing it; when the topic file held only that order, it offers to delete the file with the line, in the same yes (memory-rules-5).

For skills never used of the user, the project, or claude.ai sync, it proposes hiding them from this project's listing with the menu `/skills`, which writes `skillOverrides` to `.claude/settings.local.json`; the state `user-invocable-only` takes a skill out of the listing and keeps `/name`. For a plugin's skill it proposes `/plugin`, since plugin skills are not affected by `skillOverrides`. One finding at a time: hide all, pick which, or leave them; a "leave it" is recorded like any other (audit-decided-1).

## Tools part

The explorer:

1. Lists what is on for this repository: the plugins, with `claude plugin list`; the MCP servers and their status, with `claude mcp list`; `.mcp.json`; the skills, agents, and hooks under `.claude/`; and the rules files of other coding tools. Leaves out the playbook and what Claude Code has built in, for collisions; steps 4 and 5 are the exception and do look at the playbook.
2. Reads what each one says it does: its description, its instructions, and its hooks. A tool collides when it:
   - keeps the project's decisions or knowledge somewhere other than the wiki;
   - defines, closes, audits, or releases work in its own way, as a skill with the job of one of the playbook's;
   - gives instructions that contradict the playbook's rules or the project's;
   - asks or blocks at the same moments, such as a hook on commit or push.
3. Reports each collision with the quote of what the tool does, what of the playbook it collides with, and a suggestion: turn it off for this repository, keep both with the jobs split, or leave it. Reports each server that does not connect.
4. **Playbook behind.** Reads the installed playbook's version from `claude plugin list --json`: the object whose `id` starts with `playbook@`, its `version`. Finds that marketplace's `source.repo` in `~/.claude/plugins/known_marketplaces.json` and reads its latest release with `gh release view --repo <repo> --json tagName`. Reports "playbook behind" when the installed version is lower than the release tag, with a leading `v` stripped. When `gh` is missing, not signed in, or offline, says the version could not be checked and goes on with the part (audit-plugin-updates-1, audit-plugin-updates-2).
5. **Automatic update off.** For each marketplace in `known_marketplaces.json`, decides whether automatic update is on, in the documentation's order: `autoUpdate` on its `extraKnownMarketplaces` entry in a settings file (`~/.claude/settings.json`, `.claude/settings.json`, `.claude/settings.local.json`); then `autoUpdate` on its `known_marketplaces.json` entry; then the default, which is on for Anthropic's official marketplaces (such as `claude-plugins-official`) and those added from claude.ai, and off for the rest. Reports each one that is off. When `DISABLE_UPDATES`, `DISABLE_AUTOUPDATER`, or `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` is set, in the environment or in `env` of a settings file, without `FORCE_AUTOUPDATE_PLUGINS`, reports one finding that the whole pass is off, instead of one per marketplace (audit-plugin-updates-1).
6. **Skills behind.** When the project holds `skills-lock.json` or the machine holds `~/.agents/.skill-lock.json` (the locks of skills.sh), runs in the project folder `DISABLE_TELEMETRY=1 npx -y skills check` when the project holds the lock, and `DISABLE_TELEMETRY=1 npx -y skills check -g` when the machine holds the global one: each reads one lock and changes no skill. For the `↑ <skill> has an update` lines of both, reports one finding "skills behind", one row, listing each skill, those of the user's level (global lock) named apart, with the diff link where the tool prints one. The "new skills available" lines are not skills behind: leave them out. Without `npx`, or when the command fails or is offline, says the skills could not be checked and goes on. The brief of the tools part allows this command, since `npx` writes its package to npm's cache; the explorer never runs `skills update`: the main session does, after the yes (verifiable-work-2, verifiable-work-3).
7. **Skills older than their technology.** When the project holds `docs/playbook/skills.md` and `docs/playbook/technology.md`, takes each row of `skills.md` whose skill is the project's own, a folder under `.claude/skills/` that is not a symlink to another repository and is not named in `skills-lock.json` (leaves those out: their repository's audit, or `skills check`, covers them). `skills.md` and `technology.md` share no key, so it matches by reading: the technology the row names, to its row in `technology.md`. Reads the time of the last commit that changed that row with `git log -1 -s --format=%ct -L<n>,<n>:docs/playbook/technology.md`, `<n>` being the row's line, and the time of the last commit of the skill with `git log -1 --format=%ct -- .claude/skills/<name>/`, both in seconds, since `close` often writes `technology.md` the same day a work changes the skill. When the technology's time is later, reports one finding "skill older than its technology" per skill, with both dates and the quote of the technology's row, file and line. A skill with no matching row in `technology.md`, or with no commit yet, is not a finding. Both commands only read (verifiable-work-1).

The main session asks the owner about each collision, one at a time, and applies the answer. A split of jobs is a line in the project's `CLAUDE.md` and, when the project has a wiki, a decision: in the open work's `decisions.md`, or in `docs/playbook/works/audit-<date>/decisions.md` when none is open.

On playbook behind, it offers `/playbook:update` and, on the owner's yes, follows the skill `update`, which runs the marketplace and plugin update and recommends `/reload-plugins`; the audit keeps no copy of those commands (install-update-3). On a marketplace with automatic update off, it tells the owner to turn it on in `/plugin`, Marketplaces tab, since no CLI command toggles it. Both are of the user's level; the owner's yes to the offer is the explicit request one-audit-5 asks for.

On skills behind, it shows the list with each diff link and asks once for the whole batch whether to update them, naming the skills of the user's level apart; the yes is the explicit request one-audit-5 asks for, as for playbook behind. Nothing is updated before the yes. On the yes it runs `DISABLE_TELEMETRY=1 npx -y skills update <skills...>`, with `-g` for the global skills and `-p` for the project ones, and shows the owner any warning of skills.sh's security audit it prints, since with `-y` or no TTY `skills` warns and installs (verifiable-work-2, verifiable-work-3).

On a skill older than its technology, it asks whether to review the skill against the technology's current documentation. On the yes it reads that documentation, with its link and date as `define` does, and proposes the changes to the skill, which the owner accepts or not. A skill is the project's level, so no explicit request of one-audit-5 is needed (verifiable-work-8).

## Security part

The explorer:

1. Reads the line `Security audit:` in `docs/playbook/technology.md`: one or more commands of the project, such as `npm audit --json` for the dependencies and `npx is-my-node-vulnerable` for the runtime (code-security-4). With no line, or the line Open, it says the part was not checked and reports nothing.
2. Runs each command of the line in the project's folder, and reads its output, not its exit code, since a command may exit non-zero when it finds something, as `npm audit` does. The brief of the security part allows these commands, which the owner allowed when the line was written (code-security-5). When a command is missing, fails, or is offline, says that command could not be checked, goes on with the others, and the audit goes on.
3. Reports one finding "vulnerable dependency or runtime" per vulnerable package or runtime: its name, the version installed, the severity as the tool gives it, the advisory, the version that fixes it, and the line of output quoted. No threshold of its own (one-audit-3): the command's own flags in the line filter.

With no line, or the line Open, the main session says the part was not checked and asks nothing about it, not even whether to run the wiki part: the wiki part reports the missing line as a definition. With findings, the main session asks once for the whole batch: define a work to fix them with the skill `define` (recommended), choose which, or leave them. Each one left is recorded as a decision (audit-decided-1). The audit updates nothing (code-security-2).

## Output

- The check's result, the one table of findings (contradictions, definitions missing, limits passed, on-demand proposals, skills never used, memory orders, tools that collide, servers that do not connect, playbook behind, automatic update off, skills behind, skills older than their technology, vulnerable dependencies or runtime), a note for each part that failed or was not checked, how the owner resolved each, what changed and in which file, the lines proposed, and the line "Last audit".
- The table of categories from `/context` when the setup part ran; otherwise the advice to run `/context`.
- A first run ends with the offer of the permissions wizard and the owner's answer.
