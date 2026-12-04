# Playbook wiki

The source of truth for this repository: what the product is, the decisions behind it, and the work in progress. It holds only what the code does not say; for how the code is built, read the code.

Project owner: Andres Frei.

Every statement is Decided (a row of a work's `decisions.md`, with the decider's words), Proposed (waiting for the owner), or Open.

## The product

Playbook is a Claude Code plugin that helps a person build software fast with Claude: it defines each change with the person before code, records their decisions in their words, and learns from its own mistakes (basics-2, basics-4). [product.md](product.md) says what it does.

## Open work

Next: evaluate Claude Code 2.1.336 with the skill `evaluate-cli-releases` (2.1.335 is the last evaluated). Then define a work from the owner's review of 5.8 (2026-12-03): filter secrets before `capture` stores a dialog and document its path, content, retention, and how to turn it off; state the small-change criterion ("finished from the request and the diff alone") in the root README; document in `docs/reference/` what happens when two parallel builders need the same file, and how long the wiki check of `commit-check` takes (about 0.4 s). The website's wording (the small-change criterion, the 2026-11-22 measurement) lives in `~/dev/neuralmind`, outside this plugin.

Last audit: 2026-12-02, after work audit-plugin-updates. Contradictions: 0 found, 0 resolved.

## Pages

| Page | What it holds |
|------|---------------|
| [product.md](product.md) | What the product does, for whom, and the rules decided |
| [technology.md](technology.md) | Each technology, why it was chosen, and the Claude Code version last evaluated (audit-2026-11-22-2) |
| [skills.md](skills.md) | The skill the agent uses for each job of this repository |
| `works/<work>/` | Per work: `spec.md`, its definition and units, and `decisions.md` |
| [works/history/decisions.md](works/history/decisions.md) | The decisions from before works (`D#`, `TD#`) |

The works before `basics` keep their older format as history; their links may point to pages that git keeps.
