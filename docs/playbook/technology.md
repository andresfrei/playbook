# Technology

| Need | Technology | Why | Decision |
|------|------------|-----|----------|
| Run inside the person's agent | A Claude Code plugin, `playbook`, published from this repository's marketplace | Claude Code only; one plugin, since no user takes half of it | TD1, basics-3, basics-9 |
| Hooks and checks | Plain shell, with no extra tool | A person who installs the plugin installs nothing else, except `jq` for the skills `permissions` and `presets`, and for the reading of the answered dialogs in `audit-learning`; the hook `capture` stores its input unparsed and needs none | audit-2026-11-25-1, presets-6, dialog-learning-6 |
| Writing Claude Code's settings | `jq`, used by `settings-write.sh` for the skills `permissions` and `presets`, and by `presets.sh`; without it the skill writes nothing | Adds rules without duplicating or removing any, atomically, with an offline test | permissions-wizard-5, presets-6 |
| Versions | Semantic Versioning in the plugin's `plugin.json` only, a tag `v<version>` per release, and a release on GitHub titled `playbook <version>` | Users know what changed; a MAJOR version says how to move from the one before | TD22, github-release-1 |
| Close of a work | The agent recommends whether it needs a version and which one, and asks the owner | | github-release-2 |

Delivery default: one branch and one pull request per work (delivery-versioning-2).

Versioning: the plugin's version in `plugins/playbook/.claude-plugin/plugin.json` only; after the merge of each work, `close` recommends whether it needs a tag and the owner decides (delivery-versioning-3, TD22, github-release-2). PATCH when a work only changes rules, skills, the README text of the plugin, or the behaviour of an existing hook or script; MINOR for a new skill, agent, hook, or script; removing or renaming a skill is MINOR, not MAJOR (audit-2026-11-24-7, audit-2026-11-24-16).

Install: `claude plugin marketplace add andresfrei/playbook`, then `claude plugin install playbook@playbook`. A marketplace added from a local clone loads the plugin in place: a change applies to the next session, or after `/reload-plugins`.

Minimum Claude Code: `plugin.json` declares `"engines": { "claude-code": ">=2.1.337" }` (install-update-2), the version last evaluated, which brings skills' `background: false` and the one-step `/plugin install owner/repo`. The changelog of 2.1.323: "plugins outside their stated Claude Code version range are not installed, updated or loaded, and install and update pick the newest version that fits"; versions 2.1.76 to 2.1.322 do not know the field, and 2.0.15 to 2.1.75 reject the manifest with `Unrecognized key` (plugins-reference). Both READMEs say the requirement.

Live check of 2026-12-05, on Claude Code 2.1.337, with `--plugin-dir` only (install from the marketplace was not tested here): a copy of the plugin with `"claude-code": ">=2.1.400"` was **not refused**. `claude plugin validate <copy>` printed `✔ Validation passed` with no mention of `engines`; `claude -p --plugin-dir <copy> "/playbook:define"` ran the skill and asked its first question; and a listing of the skills showed all seven. A copy renamed to a unique plugin name, with the range above and with the range `>=2.1.337`, behaved the same, so the copy loaded, not the installed playbook. Claude Code printed no error or warning. So this outcome differs from the changelog's wording for `--plugin-dir`: the range is not enforced for a plugin loaded that way, and what Claude Code shows when install or update refuses stays unrecorded.

The product is not listed in Anthropic's plugin directory, which accepts command hooks only from a Verified organization (plugin-directory-9).

## Claude Code versions

The project skill `.claude/skills/evaluate-cli-releases/` reads and writes this section when the owner asks to evaluate Claude Code (claude-code-versions-5).

Last version evaluated: 2.1.337

| Date | Versions read | Proposals | Where each went |
|------|---------------|-----------|-----------------|
| 2026-11-20 | 2.1.326 to 2.1.330 | None (claude-code-versions-12) | |
| 2026-11-23 | 2.1.331 | None | |
| 2026-11-25 | 2.1.332 | 2: check the `computer-use` skill override; check the `sonnet` alias of `builder` on Bedrock | computer-use: dropped; sonnet alias: dropped |
| 2026-11-30 | 2.1.333 | 1: check `claude plugin validate`'s new `Runs` list (passed); 1 found by validate: declare `network.hosts` in `plugin.json` | Runs list: nothing; network.hosts: pending |
| 2026-12-01 | none (2.1.333 still installed) | 0 new; Pending network.hosts answered | network.hosts: done in fix network-hosts, `plugin.json` declares `github.com` and `api.github.com` (plugins-reference: "The hosts your plugin reaches ... The field doesn't allow or block any host. Requires Claude Code v2.1.328 or later") |
| 2026-12-01 | 2.1.334 | None: 12 entries touch plugin hooks, options, install, and rule paths; each is a fix the plugin needs no change for | |
| 2026-12-03 | 2.1.335 | 1: check `rules.md` with `/claude-api prompt-audit`, which now flags broad ask-first, always-delegate, and "treat earlier answers as done" lines (it flagged none); 3 found by it: R18 says "a hook asks" for secrets and no hook does, nor for a pull request opened or merged with `gh api`; R19's "Scale the effort to the task" is filler; the resume word "seguí" is fixed in Spanish in a rule for every language. 12 other entries touch hooks, agents, skills, and the manifest with no change needed | prompt-audit check: done; R18 hooks: done in work ask-gh-api (ask-gh-api-1, ask-gh-api-2); R19: dropped; "seguí": pending |
| 2026-12-03 | 2.1.336 | None: 13 entries touch plugin validate, plugin update and list, hooks after `/reload-plugins`, MCP, status line, and Glob; each is a fix the plugin needs no change for, or uses nothing it changes; Pending "seguí" answered | "seguí": done in fix resume-word (resume-word-1) |
| 2026-12-04 | 2.1.337 | 2: check whether a skill run in the background (new "Run in background", `background: false` keeps it in the conversation) can still ask with `AskUserQuestion`, for define, close, permissions, presets, audit, and audit-learning; check whether `/plugin install andresfrei/playbook` installs in one step, and the owner added "ademas de una opcion playbook-update". 9 other entries touch hooks' MCP details, worktree paths, plugin loading, `/plugin`, `claude -p` exit codes, MCP after compaction, desktop rules, `userConfig`, and `allowedMcpServers`, with no change needed | skill background: done in fix skill-background (skill-background-1); one-step install and playbook-update: work install-update |

### Pending

None.
