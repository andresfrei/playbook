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

Last version evaluated: 2.1.333

| Date | Versions read | Proposals | Where each went |
|------|---------------|-----------|-----------------|
| 2026-11-20 | 2.1.326 to 2.1.330 | None (claude-code-versions-12) | |
| 2026-11-23 | 2.1.331 | None | |
| 2026-11-25 | 2.1.332 | 2: check the `computer-use` skill override; check the `sonnet` alias of `builder` on Bedrock | computer-use: dropped; sonnet alias: dropped |
| 2026-11-30 | 2.1.333 | 1: check `claude plugin validate`'s new `Runs` list (passed); 1 found by validate: declare `network.hosts` in `plugin.json` | Runs list: nothing; network.hosts: pending |

### Pending

| Version | Change | What it touches | Proposal | Left on |
|---------|--------|-----------------|----------|---------|
| 2.1.333 | `claude plugin validate plugins/playbook` warns "Hosts not declared: list what these parts reach under `network.hosts` in plugin.json" for 3 hooks and 7 skills | `plugins/playbook/.claude-plugin/plugin.json` | Find the Claude Code docs page for `network.hosts`, quote it, then declare the hosts that `gh`, `curl`, and `git push` reach | 2026-11-30 |
