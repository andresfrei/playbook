# audit

The skill `/playbook:audit` audits what sets up Claude in a project. On its first run it adopts the project; afterwards it reports each contradiction, limit passed, and collision for the owner to resolve.

## When it runs

- The owner runs `/playbook:audit` or asks for an audit, or says yes when one is offered: when the session start recommends it ([adopt](adopt.md)), before a release, when [close](close.md) suggests it, or after installing or removing a tool.
- The argument `wiki`, `setup`, `tools`, or `security` runs that part alone; with none it runs all four.
- The first run happens when `docs/playbook/README.md` is missing or has no line starting with `Last audit:`. It does the adoption first, in the main session, and then runs all four parts whatever the argument.

## What it reads

- First run: the project's README files, `docs/` (including a 4.x wiki in `docs/wiki/`), `CLAUDE.md`, `AGENTS.md`, `.claude/rules/`, `.claude/skills/`, records of decisions, and other coding tools' rules or memory files. Outside the repository it only reports `~/.claude/CLAUDE.md` and the auto memory index.
- Wiki part: the shared pages of `docs/playbook/` against the code, the other pages, and the newest decision on each subject; it also runs the [wiki](wiki.md) check and looks for the missing definitions (product and owner, technology and versions, how a change is checked, `Versioning:`, `Delivery default:`, `Security audit:`, and `Base branch:` and `Production:`, which the hook [ask](ask.md) reads: a line it cannot read counts as missing, unless it is Open).
- Wiki part, the repository's state: the script `merged-branches.sh`, which only reads. It reports a repository with no remote, a base with commits not pushed, and, as one finding, the branches already merged, local and remote, with their commits. A branch is merged when its last commit is in the base of the remote as last fetched (the local base with no remote), or is the last commit of a pull request merged into the base (git-flow-13); a branch whose name holds a character a shell reads is never confirmed. The script also says how many branches it could not confirm, and when `gh` or the remote could not be read. It never lists the base, a production branch, a branch checked out here or in another worktree, the remote's default branch, or a local branch at the base's last commit.
- Setup part: the output of `startup-context.sh`, `claude -p "/skill-doctor"`, and `claude -p "/context"`, and the files they list, against the documentation's limits; and the project's auto memory, `MEMORY.md` and every topic file it links, for lines written as orders.
- Tools part: `claude plugin list`, `claude mcp list`, `.mcp.json`, and the skills, agents, and hooks under `.claude/`, for collisions with the playbook. It also names the installed playbook's version against its latest GitHub release (`gh release view`) and each marketplace's automatic update. When the project or the machine holds a skills.sh lock, it runs `npx skills check` (telemetry off) and reports the skills behind; without `npx` it says they could not be checked. For each skill of the project's own under `.claude/skills/` listed in `skills.md`, it reports the skill as older than its technology when the last commit of that technology's line in `technology.md` is newer than the skill's last commit; a skill linked from another repository is left to that repository's audit, and one listed in `skills-lock.json` to `skills check`.
- Security part: the line `Security audit:` of `docs/playbook/technology.md`, one or more commands of the project (such as `npm audit --json` and `npx is-my-node-vulnerable`). It runs each in the project's folder and reads its output, not its exit code, and reports one finding per vulnerable package or runtime, with its installed version, severity, advisory, fixed version, and the line of output. With no line, or the line Open, it says the part was not checked; when a command is missing, fails, or is offline, it says the part could not be checked.
- Each part is explored by an [auditor](auditor.md) agent; the main session reads every `decisions.md` to cross each finding with decisions already taken.

## What it writes

- First run: `docs/playbook/` (`README.md`, `product.md`, `technology.md`, `skills.md`, `design.md` when there is an interface), the works of a 4.x wiki moved unchanged into `docs/playbook/works/`, a cleaned `CLAUDE.md`, `AGENTS.md`, and `.claude/rules/`, and the files the owner chose to delete. It starts only from a clean git tree inside a git repository.
- On the owner's yes, the lines `Base branch:` and `Production:`, and the deletion of the merged branches, local and remote.
- A decision for each answer the owner gives, in the open work's `decisions.md` or in `docs/playbook/works/audit-<date>/decisions.md`.
- Light fixes (such as a broken link) and each change the owner says yes to.
- When the wiki part ran, the line `Last audit:` in `docs/playbook/README.md`, without asking.
- The first run ends by offering the [permissions](permissions.md) wizard once; later audits do not.
- On the owner's yes to a memory order, the line at its destination (`CLAUDE.md` or `.claude/rules/`) and its removal from the memory file, in the same change; an index line of `MEMORY.md` becomes a neutral pointer that keeps its link.
- It changes nothing at the user's level (such as `~/.claude/CLAUDE.md`) unless the owner asks for it explicitly; choosing `~/.claude/CLAUDE.md` as the destination of a memory order is that request.

## What it asks the owner

- On the first run, the order for each file (keep, merge, move into the wiki, delete), one topic at a time, and each reason it proposes to record as a decision.
- Then one question per finding, one at a time, after the single table of findings is shown: which side of a contradiction is right, whether to define a missing item or leave it Open, what to do with each collision or limit passed, whether to hide skills never used, and where to move each order found in the auto memory. When playbook is behind its latest release, whether to run [update](update.md) now. A marketplace with automatic update off is pointed to `/plugin`, since no command toggles it. When skills are behind, one question for the whole batch, with each diff link and the user's-level skills named apart; on the yes it runs `npx skills update` and shows any security warning it prints. A skill older than its technology is asked about one at a time: on the yes it reads the technology's current documentation and proposes the changes to the skill. For a missing `Security audit:`, it proposes a command for the project's stack, checked in that tool's current documentation with link and date, and says what the command sends off the machine and where; the yes is the permission, so later audits run it without asking, and a driven session sends the question to the session that drives it. For vulnerable dependencies or runtime, one question for the whole batch: define a work to fix them with [define](define.md) (recommended), choose which, or leave them, each left one recorded as a decision. The audit updates nothing. For a missing `Base branch:` or `Production:`, it shows the exact lines it proposes, from what the repository shows, and says that with both, what does not reach production is no longer asked. For merged branches, once the two lines are resolved, one question for the whole project with the list, which names apart, to keep, a branch that looks long-lived; on the yes it runs the script again and deletes only the branches both runs list with the same commit, and says each one with its commit, which brings it back when the local repository holds it. A driven session sends these two questions to the session that drives it. For commits not pushed, it offers the push; when the base is a production branch, the prompt of the hook [ask](ask.md) is that question, with what goes up in the `description` of the call (git-flow-16); for no remote, it reports it and creates none.

## Connects to

- [auditor](auditor.md), the agent that explores each part.
- [adopt](adopt.md), the hook that recommends it, and [close](close.md) and [define](define.md), which offer it.
- [wiki](wiki.md), [rules](rules.md), [audit-learning](audit-learning.md), and [permissions](permissions.md).

Source: [plugins/playbook/skills/audit/SKILL.md](../../plugins/playbook/skills/audit/SKILL.md), [first-run.md](../../plugins/playbook/skills/audit/first-run.md), [merged-branches.sh](../../plugins/playbook/scripts/merged-branches.sh)
