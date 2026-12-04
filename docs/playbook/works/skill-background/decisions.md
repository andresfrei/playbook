# Decisions of the work skill-background

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| skill-background-1 | 2026-12-04 | Every skill of the plugin runs inline, never with `context: fork`, since each asks the owner and a forked subagent has no `AskUserQuestion` (sub-agents.md) nor the conversation; each also sets `background: false`, which skills.md says "Only applies with `context: fork`" but the 2.1.337 changelog says "keeps it in the conversation" when "Run in background" is offered "for a running skill" in Desktop, cloud and Remote Control sessions. | Andres Frei | Asked what to do with `background`: "La pregunta es si deben correr inline o fork"; asked whether to also add `background: false`: "Inline + background: false (Recomendado)" |
