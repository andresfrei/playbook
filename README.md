[![Playbook](docs/assets/playbook-banner.png)](https://playbook.neuralmind.lat/)

# Playbook

[![Latest release](https://img.shields.io/github/v/release/andresfrei/playbook?label=release&color=ff5a1f)](https://github.com/andresfrei/playbook/releases)
[![License: MIT](https://img.shields.io/github/license/andresfrei/playbook?color=ffb020)](LICENSE)

**[playbook.neuralmind.lat](https://playbook.neuralmind.lat/)** · Claude Code · by [NeuralMind](https://neuralmind.lat/)

## For AI agents

- Playbook is a Claude Code plugin: it defines each change with the owner before code, records decisions in the owner's words, and proposes rules from repeated mistakes.
- Install: `/plugin marketplace add andresfrei/playbook`, then `/plugin install playbook@playbook`. It needs Claude Code 2.1.337 or later.
- Commands: `/playbook:define`, `/playbook:close`, `/playbook:audit`, `/playbook:audit-learning`, `/playbook:release`, `/playbook:update`, `/playbook:suggest`, `/playbook:request`, `/playbook:permissions`, `/playbook:presets`.
- It writes `docs/playbook/` in the project, and lines it proposes for `CLAUDE.md`, `.claude/rules/`, or a skill, which the owner accepts or not. On the owner's yes, `permissions` writes permission rules to the project's `.claude/settings.json` and attribution to `~/.claude/settings.json`; `presets` keeps presets and their registry in `~/.claude/playbook/`, and applying one writes its rules to `.claude/settings.json` and copies its skills and agents into `.claude/skills/` and `.claude/agents/`.
- The source is `plugins/playbook/`. Each piece has a page in [docs/reference/README.md](docs/reference/README.md).

## What it is

Playbook is a free Claude Code plugin that helps you build fast without losing track. You decide what the software should do; Claude writes it down in your repository with your words, builds from it, and turns its repeated mistakes into project rules.

It adds only what Claude Code does not already do. Writing stays in your session, or goes to the agent [builder](docs/reference/builder.md) when you choose it, memory is Claude Code's auto memory, and one big mechanical change across many files is `/batch`.

## How a change goes

1. **Define.** [`/playbook:define`](docs/reference/define.md) names the type of change and runs only the steps it needs:

   | Type of change | Steps |
   |----------------|-------|
   | Small change, one that could be finished from your request and the diff alone | None: Claude just does it |
   | Feature on your current technology | Define |
   | Feature that adds or replaces a technology | Define, Technology, Skills |
   | New project | Define, Technology, Skills, and Design when it has an interface |

   It asks one question at a time, cites what you already decided instead of asking again, checks each technology in its current documentation, and writes a spec with how to check it. For a risky change it has the read-only [reviewer](docs/reference/reviewer.md) read the spec once. You accept the spec once.
2. **Build.** In your session, on the model you choose with `/model`; or, with the line `Build mode: builder`, the agent [builder](docs/reference/builder.md) on Sonnet builds each unit from a brief and your session verifies it. See [build mode](docs/reference/build-mode.md).
3. **Close.** [`/playbook:close`](docs/reference/close.md) runs the spec's check, has the read-only [reviewer](docs/reference/reviewer.md) read a risky change, and proposes one line for each mistake that happened twice, or each answer you gave twice: for `CLAUDE.md`, `.claude/rules/`, or a skill. When the repeated mistake is about code and a check such as a linter rule or a test can verify it exactly, it proposes that check instead of a line. You accept each one or not. In a project that declares its base branch and what reaches production, it also commits, pushes, merges the pull request, and deletes the branch.
4. **Audit**, when you adopt a project, before a release, or when `close` suggests it. [`/playbook:audit`](docs/reference/audit.md) reads the wiki against the code, checks what loads at startup and the repository's tools, reports the known vulnerabilities of your runtime and dependencies with the command you define, and shows each finding for you to resolve. [`/playbook:audit-learning`](docs/reference/audit-learning.md) finds what repeats across two works and proposes a delegation, a rule, a skill, or an agent.
5. **Release.** [`/playbook:release`](docs/reference/release.md) sets the version and drafts the notes. Publishing a release and reaching production always ask you first; so do a push and opening or merging a pull request, unless the project declares what reaches production and they do not ([ask](docs/reference/ask.md)).

Everything lives in `docs/playbook/` ([wiki](docs/reference/wiki.md)): the product, each work's spec, and its decisions with who decided and their words. Its `README.md` loads at the start of every session ([wiki-readme](docs/reference/wiki-readme.md)).

## Install

Playbook needs Claude Code 2.1.337 or later; check with `claude --version`. Its `plugin.json` declares `"engines": { "claude-code": ">=2.1.337" }`, and since Claude Code 2.1.323 a plugin outside its stated range is not installed or updated. In a check that installed an out-of-range copy cloned from a URL, Claude Code refused with `` it needs Claude Code >=2.1.337, this is <your version>. Run `claude update`. `` Claude Code 2.1.76 to 2.1.322 ignores the field, and versions before 2.1.76 reject the manifest with an `Unrecognized key` error, so update Claude Code first.

In a Claude Code session:

```text
/plugin marketplace add andresfrei/playbook
/plugin install playbook@playbook
```

Typed in a session, `/plugin install playbook@playbook` installs it at user scope, for you in every project on this machine, and loads it in the open session at once. For another scope, install it from the **Discover** tab of `/plugin`, which asks where to turn it on, or from your shell with `--scope`:

| Scope | Who gets it | Where it is recorded |
|-------|-------------|----------------------|
| User | You, in every project on this machine | `~/.claude/settings.json` |
| Project | Everyone who works in this repository | `.claude/settings.json`, which you commit; each collaborator installs it once with `--scope project` |
| Local | You, in this repository only | `.claude/settings.local.json` |

From your shell, `claude plugin install playbook --marketplace andresfrei/playbook` adds the marketplace and installs it in one command; once the marketplace is added, `claude plugin install playbook@playbook` does the same. Either installs it for you in every project; add `--scope project` or `--scope local` to choose another.

The `/playbook:permissions` wizard, `/playbook:presets`, and `/playbook:audit-learning`, to read the answered dialogs and to write a permission rule, need `jq` on your PATH. GitHub's `gh`, signed in, is optional: `/playbook:update` and the version check of `/playbook:audit` read the latest release with it, and `/playbook:suggest` sends with it; without it, `update` stops, `audit` goes on, and `suggest` gives you a link. In a project that declares its base branch and what reaches production, `/playbook:close` and `/playbook:release` open and merge the pull request with it; without it, both are left to you, and a branch merged with squash is not recognized as merged. `npx` is optional too: `/playbook:define` runs `npx skills find` to search skills for a new technology, and `/playbook:audit` runs `npx skills check` to report the skills of skills.sh behind, each with the latest `skills` package from npm and its telemetry off; without it, `define` searches the technology's official repository only and `audit` says the skills could not be checked.

Then start a new session in your project and run [`/playbook:audit`](docs/reference/audit.md). On its first run it adopts the project: it reads the documentation and rules the project already has, proposes how to order them, builds the wiki in `docs/playbook/`, cleans `CLAUDE.md`, and checks the repository's tools, asking you each choice. It starts from a clean git tree, so all it changes is one diff. Until a project is adopted, each session in its git repository recommends it ([adopt](docs/reference/adopt.md)).

## Updates

To get new versions, turn on auto-update: run `/plugin`, open the **Marketplaces** tab, select `playbook`, and turn auto-update on. Claude Code then installs each new version in the background and shows `Plugin updated: playbook · Run /reload-plugins to apply`; without the reload, the new version loads on the next launch. It is off by default for marketplaces other than Anthropic's, and a plugin cannot turn it on for you. To check and update now, run [`/playbook:update`](docs/reference/update.md): it compares the installed version with the latest release and, on your yes, runs the update. `/playbook:audit` (its tools part) reports every marketplace with auto-update off and, when playbook is behind its latest release, offers `/playbook:update`.

## Reference

- [Reference index](docs/reference/README.md): one page per skill, agent, hook, and concept.
- [Permissions](docs/reference/permissions.md): `/playbook:permissions`, a wizard that offers the presets that fit, then asks about attribution and allow, ask, and deny rules.
- [Presets](docs/reference/presets.md): `/playbook:presets`, saves a preset from a project and applies it to another of the same stack.
- [Upgrade from version 4](docs/reference/upgrade-from-4.md): moving from version 4 to 5.
- To make searches cheaper, copy [`plugins/playbook/extras/Explore.md`](plugins/playbook/extras/Explore.md) to `~/.claude/agents/`; see [sessions](docs/reference/sessions.md).

## Documentation

- [What is new](https://github.com/andresfrei/playbook/releases): the notes of every release.
- [The project wiki](docs/playbook/README.md): this repository builds Playbook with Playbook.

## Contributing

Issues and pull requests are welcome. Read the [contributing guide](CONTRIBUTING.md) first, and report vulnerabilities as [SECURITY.md](SECURITY.md) says.

Playbook is available under the [MIT License](LICENSE).
