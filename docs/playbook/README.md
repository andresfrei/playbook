# Playbook wiki

The source of truth for this repository: what the product is, the decisions behind it, and the work in progress. It holds only what the code does not say; for how the code is built, read the code.

Project owner: Andres Frei.

Every statement is Decided (a row of a work's `decisions.md`, with the decider's words), Proposed (waiting for the owner), or Open.

## The product

Playbook is a Claude Code plugin that helps a person build software fast with Claude: it defines each change with the person before code, records their decisions in their words, and learns from its own mistakes (basics-2, basics-4). [product.md](product.md) says what it does.

## Open work

Last audit: 2026-12-29, after work git-flow. Contradictions: 6 found, 5 resolved.

Open work: a small fix, not started: the two faults of audit-2026-12-29-5 (`close/delivery.md` without `gh`, and the counts of `startup-context.sh`), with their tests, on the branch `fix/audit-faults`, PATCH 5.14.1.

Waiting for playstyle: its gate checks the files written through Bash (remove this line when its result arrives, not on a receipt)

When playstyle releases its work `local-design`, define two changes here: the Design step of the skill `define` leaves typeface, colours, and layout to `playstyle:init` when playstyle is installed, since both ask the same; and `product.md` stops calling the wiki flat, since playstyle adds the folder `docs/playbook/design/`.

## Pages

| Page | What it holds |
|------|---------------|
| [product.md](product.md) | What the product does, for whom, and the rules decided |
| [technology.md](technology.md) | Each technology, why it was chosen, and the Claude Code version last evaluated (audit-2026-11-22-2) |
| [skills.md](skills.md) | The skill the agent uses for each job of this repository |
| `works/<work>/` | Per work: `spec.md`, its definition and units, and `decisions.md` |
| [works/history/decisions.md](works/history/decisions.md) | The decisions from before works (`D#`, `TD#`) |

The works before `basics` keep their older format as history; their links may point to pages that git keeps.
