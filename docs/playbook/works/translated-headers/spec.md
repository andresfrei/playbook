# Spec of the work translated-headers

Status: Accepted (translated-headers-3)

Learned: 2026-12-04

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

An owner may ask for the `AskUserQuestion` header in their own language. On 2026-12-02 the owner wrote in `~/.claude/CLAUDE.md` that every question, the header included, is in Spanish, with the fourteen type words translated. The owner's rules win over the plugin's (basics-15), but `scripts/dialog-table.sh` typed a question only by the fourteen English words of dialog-learning-3, so every such question became untyped and `audit-learning` had to classify it with subagents (dialog-learning-7). On 2026-12-02 the dialogs captured that day held 35 Spanish headers and 69 English ones.

- Decided (translated-headers-1): the table script also types a question by the Spanish word of each type, mapped one to one and fixed in the plugin: Sesión (Session), Aceptar (Accept), Entrega (Delivery), Carga (Load), Registro (Record), Hallazgo (Finding), Remoto (Remote), Configuración (Setup), Producto (Product), Técnica (Technical), Diseño (Design), Alcance (Scope), Problema (Problem), Aclarar (Clarify). The table shows the English type. A header in any other language stays untyped and is classified by reading, as today.
- Decided (translated-headers-2): R3 does not change; English stays the plugin's default.

Since the script reads the header each time it builds the table, the Spanish dialogs already captured are typed too, with no migration.

Risk, accepted: "Configuración" has 13 characters and the tool describes the header as "max 12 chars". If Claude Code cuts it, that dialog stays untyped and is classified by reading; the share of untyped lines that `audit-learning` counts shows it.

## Out of scope

- Other languages, and a map the owner writes (translated-headers-1).
- The text of R3 (translated-headers-2).
- Reclassifying the types files already written by subagents: they keep working.

## Check

- `tests/dialog-table_test.sh` holds questions with Spanish headers, among them each of the fourteen, typed as their English word in the table; a header outside both lists, such as "Siguiente", still untyped.
- Every test, `check-wiki.sh`, and `shellcheck` pass (the project's `CLAUDE.md`).
- `docs/reference/audit-learning.md` and the header comment of the script say the Spanish words are accepted.

## Units

| Unit | What | Check | State |
|------|------|-------|-------|
| spanish-types | The script accepts the Spanish words and maps them to the English type; its test and its reference page say so | The check above | Done |
