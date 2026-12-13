# Spec of the work install-update

Status: Accepted (install-update-5)

Learned: 2026-12-13

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

The evaluation of Claude Code 2.1.337 (technology.md) left two items: whether `/plugin install andresfrei/playbook` installs in one step, and an option to update playbook ("ademas de una opcion playbook-update"). The owner added a third: a person who installs playbook with an older Claude Code should not run it unknowingly (install-update-1).

- **Minimum Claude Code.** `plugins/playbook/.claude-plugin/plugin.json` declares `"engines": { "claude-code": ">=2.1.337" }` (install-update-2). Claude Code's documentation: "`engines` | Object | The Claude Code versions that the plugin works on, as a semver range under the `claude-code` key ... Requires Claude Code v2.1.323 or later. To keep the plugin working on v2.0.15 through v2.1.75, omit `engines`. Those versions reject the manifest with an `Unrecognized key` error" (https://code.claude.com/docs/en/plugins-reference.md, read 2026-12-04). The changelog of 2.1.323: "plugins outside their stated Claude Code version range are not installed, updated or loaded, and install and update pick the newest version that fits" (https://code.claude.com/docs/en/changelog.md, read 2026-12-04). What Claude Code shows the person when it refuses is not documented: the live check finds it out, and the README says the requirement either way.
- **`/playbook:update`.** A skill with one job: read the installed version from `claude plugin list --json`, the latest release with `gh release view` from the marketplace's GitHub source, and, when behind, offer to run `claude plugin marketplace update <marketplace>` and `claude plugin update playbook@<marketplace>`, run them on the person's yes, and recommend `/reload-plugins`. The audit's tools part keeps finding "playbook behind" but resolves it by offering `/playbook:update`, instead of its own copy of the procedure (install-update-3, replacing that part of audit-plugin-updates-3).
- **One-step install.** The changelog of 2.1.337: "type or paste a `git@`, `https://` or `owner/repo` address to install a plugin and use it right away". The README shows it first only if a live check confirms that `/playbook:update` and the marketplace's automatic update work on a plugin installed that way; otherwise the two steps stay and the reason is written in technology.md (install-update-4).

## Out of scope

- A notice or hook at session start (audit-plugin-updates-2).
- Raising the minimum version automatically at each evaluation: the floor changes only by a new decision.
- Turning on automatic update from the agent: only `/plugin` toggles it.

## Check

- `claude plugin validate .` passes with `engines`.
- Live: a throwaway copy of the plugin with a range above the running version (such as `>=2.1.400`) is refused, and what Claude Code says is recorded in technology.md.
- Live: `claude -p --plugin-dir plugins/playbook "/playbook:update"` in a throwaway repository reports the version and offers the update when behind.
- Live: in a throwaway config, `/plugin install andresfrei/playbook`; then `claude plugin list --json` and `known_marketplaces.json` show whether the plugin belongs to a marketplace `/playbook:update` can update.
- Every test, `check-wiki.sh`, and `shellcheck`, as `CLAUDE.md` lists them; the live checks remove what they create in `~/.claude/plugins/data/playbook-inline/`.

## Units

| Unit | What | Check | Status |
|------|------|-------|--------|
| engines | `engines` in `plugin.json`; the requirement in the root README, the plugin README, and technology.md, with what Claude Code shows when it refuses | validate passes; the live refusal is recorded | Done |
| update-skill | `skills/update/SKILL.md`, `docs/reference/update.md`, the reference index, the README's Updates section; the audit's tools part offers `/playbook:update` | `reference_test.sh` and the live `/playbook:update` run | Done |
| one-step-install | The live install check, then the README's install lines per install-update-4; also a marketplace install of a copy with a range above the running version, since `--plugin-dir` does not enforce `engines` (install-update-6) | The live install checks, their results in technology.md | Done |

The units run one after the other: engines and update-skill both change the README, and one-step-install checks `/playbook:update`.
