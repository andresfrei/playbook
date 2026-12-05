# update

The skill `/playbook:update` compares the installed playbook with the latest release of its marketplace and, on the owner's yes, runs the marketplace and plugin update (install-update-3).

## When it runs

- The owner runs `/playbook:update` or asks to update playbook, or says yes when [audit](audit.md) offers it. Never on its own.

## What it reads

- `claude plugin list --json`: every installed `playbook@<marketplace>`, with its version and scope.
- `~/.claude/plugins/known_marketplaces.json`, for the marketplace's GitHub `source.repo`, and the latest release of that repository with `gh release view --repo <repo> --json tagName`, compared with the installed version as semver (a leading `v` stripped).
- When `gh` is missing, not signed in, or offline, or the marketplace has no GitHub source, it says the version could not be checked and stops.

## What it writes

- On the owner's yes, and only when an install is behind, it runs `claude plugin marketplace update <marketplace>` and then `claude plugin update playbook@<marketplace>`, with `--scope <scope>` when the install is not of user scope. Both change the plugin installed on the machine, the user's level: the owner's run of the skill or yes is the explicit request one-audit-5 asks for.
- It writes no file of the project.

## What it asks the owner

- Whether to run the two commands, when playbook is behind its latest release. Up to date, it says so and asks nothing.
- It then recommends `/reload-plugins` in open sessions; without it the new version loads on the next launch.

## Connects to

- [audit](audit.md), whose tools part finds "playbook behind" and offers this skill on its yes.
- [wiki](wiki.md).

Source: [plugins/playbook/skills/update/SKILL.md](../../plugins/playbook/skills/update/SKILL.md)
