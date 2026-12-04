# Spec of the work audit-plugin-updates

Status: Accepted (audit-plugin-updates-4)

Learned: 2026-12-04

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

On 2026-12-02 the owner's machine had playbook 5.8.5 installed while v5.8.6 was released, and no marketplace in `~/.claude/plugins/known_marketplaces.json` had the field `autoUpdate`. Claude Code's documentation says automatic update is "Off by default: every other marketplace, including the community marketplace, third-party marketplaces, and local development marketplaces" (https://code.claude.com/docs/en/discover-plugins.md, read 2026-12-02), so playbook's own marketplace is not updated unless the person turns it on. plugin-update-1 left this to the person; the owner wants the audit to say it (audit-plugin-updates-1, -2).

The tools part of the audit gains two findings:

- **Playbook behind.** The installed version, from `claude plugin list --json` ("Each `--json` object has `id`, `version`, `scope`, `enabled`, and `installPath`", https://code.claude.com/docs/en/plugins/cli-reference.md), against the latest release of the GitHub repository that `known_marketplaces.json` gives as the source of playbook's marketplace, read with `gh release view`. The plugin already declares `github.com` and `api.github.com` in `network.hosts`.
- **Automatic update off.** Each marketplace whose automatic update is off, following the documentation's order: "`autoUpdate` on its `extraKnownMarketplaces` entry in a settings file", then "`autoUpdate` on its `known_marketplaces.json` entry", then the default: on for Anthropic's official marketplaces and those added from claude.ai, off for the rest (https://code.claude.com/docs/en/plugins/loading.md, read 2026-12-02). When `DISABLE_UPDATES`, `DISABLE_AUTOUPDATER`, or `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` is set without `FORCE_AUTOUPDATE_PLUGINS`, "the whole pass is off": one finding says so instead of one per marketplace.

The main session resolves them as audit-plugin-updates-3 says. Both pieces are of the user's level; the owner's yes to the offer is the explicit request one-audit-5 asks for.

When `gh` is missing, not signed in, or offline, the explorer says the version could not be checked and the part goes on.

## Out of scope

- A notice or hook at session start (audit-plugin-updates-2).
- The version of any plugin other than playbook (audit-plugin-updates-1).
- Turning on automatic update from the agent: only `/plugin` toggles it.

## Check

- `plugins/playbook/skills/audit/SKILL.md`, tools part, holds both findings and how the main session resolves them; `docs/reference/audit.md` and the plugin README, if it says updates are the person's job alone, say the same.
- A live check in a throwaway repository, `claude -p --plugin-dir plugins/playbook "/playbook:audit tools"`, with playbook installed older than its latest release, reports both findings; its data under `~/.claude/plugins/data/playbook-inline/` is removed after.
- Every test, `check-wiki.sh`, `shellcheck`, and `claude plugin validate .` pass (the project's `CLAUDE.md`).
- No mention of plugin-update-1's "no command of our own" outside `docs/playbook/works/` contradicts the change (`git grep`).

## Units

| Unit | What | Check | State |
|------|------|-------|-------|
| update-findings | The tools part of the audit checks playbook's version and the marketplaces' automatic update; the reference and README say so | The check above | Done |
