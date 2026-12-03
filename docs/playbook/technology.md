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

The product is not listed in Anthropic's plugin directory, which accepts command hooks only from a Verified organization (plugin-directory-9).

## Claude Code versions

The project skill `.claude/skills/evaluate-cli-releases/` reads and writes this section when the owner asks to evaluate Claude Code (claude-code-versions-5).

Last version evaluated: 2.1.335

| Date | Versions read | Proposals | Where each went |
|------|---------------|-----------|-----------------|
| 2026-11-20 | 2.1.326 to 2.1.330 | None (claude-code-versions-12) | |
| 2026-11-23 | 2.1.331 | None | |
| 2026-11-25 | 2.1.332 | 2: check the `computer-use` skill override; check the `sonnet` alias of `builder` on Bedrock | computer-use: dropped; sonnet alias: dropped |
| 2026-11-30 | 2.1.333 | 1: check `claude plugin validate`'s new `Runs` list (passed); 1 found by validate: declare `network.hosts` in `plugin.json` | Runs list: nothing; network.hosts: pending |
| 2026-12-01 | none (2.1.333 still installed) | 0 new; Pending network.hosts answered | network.hosts: done in fix network-hosts, `plugin.json` declares `github.com` and `api.github.com` (plugins-reference: "The hosts your plugin reaches ... The field doesn't allow or block any host. Requires Claude Code v2.1.328 or later") |
| 2026-12-01 | 2.1.334 | None: 12 entries touch plugin hooks, options, install, and rule paths; each is a fix the plugin needs no change for | |
| 2026-12-03 | 2.1.335 | 1: check `rules.md` with `/claude-api prompt-audit`, which now flags broad ask-first, always-delegate, and "treat earlier answers as done" lines (it flagged none); 3 found by it: R18 says "a hook asks" for secrets and no hook does, nor for a pull request opened or merged with `gh api`; R19's "Scale the effort to the task" is filler; the resume word "seguí" is fixed in Spanish in a rule for every language. 12 other entries touch hooks, agents, skills, and the manifest with no change needed | prompt-audit check: done; R18 hooks: pending; R19: dropped; "seguí": pending |

### Pending

| Proposal | From | What to define |
|----------|------|----------------|
| R18 promises a hook for secrets and every pull request | 2.1.335, `/claude-api prompt-audit` | `plugins/playbook/rules.md` R18 says "Heavy, a hook asks: ... Push, pull request, merge, release, secrets", but `hooks/ask.sh` asks on `git push`, `gh pr create`, `gh pr merge`, and `gh release` only: not on secrets, not on another machine (R24), and not on `gh api` calls that open or merge a pull request. Define with `define` whether to change R18's text or add hooks |
| A resume word in the owner's language | 2.1.335, `/claude-api prompt-audit` | `plugins/playbook/rules.md`, the rule of clean sessions (ask-to-clear-2), and `plugins/playbook/README.md` tell the owner to type `/clear` and "seguí", a Spanish word fixed for every user; the agent could say it in the owner's language. Mind that `session-start.sh` greps the line by `(ask-to-clear-2)` |
