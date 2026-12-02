# Playbook wiki

The source of truth for this repository: what the product is, the decisions behind it, and the work in progress. It holds only what the code does not say; for how the code is built, read the code.

Project owner: Andres Frei.

Every statement is Decided (a row of a work's `decisions.md`, with the decider's words), Proposed (waiting for the owner), or Open.

## The product

Playbook is a Claude Code plugin that helps a person build software fast with Claude: it defines each change with the person before code, records their decisions in their words, and learns from its own mistakes (basics-2, basics-4). [product.md](product.md) says what it does.

## Open work

- Translated dialog headers: an owner may ask for the `AskUserQuestion` header in their own language (selfbase, platform-definition-61, 2026-12-02: Sesión, Aceptar, Entrega, Carga, Registro, Hallazgo, Remoto, Configuración, Producto, Técnica, Diseño, Alcance, Problema, Aclarar). `scripts/dialog-table.sh` types a question only by the fourteen English words, so every such question becomes untyped and `audit-learning` must classify it with subagents. Open: define it with `define` (accept translated type words in the table, or another way).

Last audit: 2026-11-30, after work driven-self-answer. Contradictions: 1 found, 1 resolved.

## Pages

| Page | What it holds |
|------|---------------|
| [product.md](product.md) | What the product does, for whom, and the rules decided |
| [technology.md](technology.md) | Each technology, why it was chosen, and the Claude Code version last evaluated (audit-2026-11-22-2) |
| [skills.md](skills.md) | The skill the agent uses for each job of this repository |
| `works/<work>/` | Per work: `spec.md`, its definition and units, and `decisions.md` |
| [works/history/decisions.md](works/history/decisions.md) | The decisions from before works (`D#`, `TD#`) |

The works before `basics` keep their older format as history; their links may point to pages that git keeps.
