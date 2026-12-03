# Decisions of the work ask-gh-api

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| ask-gh-api-1 | 2026-12-03 | Open the work `ask-gh-api`, from the Pending row of the evaluation of Claude Code 2.1.335. The hook `ask` also asks before a `gh api` call that delivers: one that writes (a method other than GET, or `-f`, `-F`, `--field`, `--raw-field`, `--input`) to an endpoint of pull requests, merges, or releases, or a `graphql` call with a mutation. Other `gh api` calls pass without asking. Chosen over asking on every `gh api` that writes, and over changing only the text of R18. | Andres Frei | Chose "Solo entrega por gh api (Recomendado)" |
| ask-gh-api-2 | 2026-12-03 | R18's heavy weight becomes: "Heavy, ask first: what cannot be undone or leaves the machine. The hook `ask` asks before a push, pull request, merge, or release, also through `gh api`; the `deny` rules of `permissions` keep secrets; R24 covers another machine." Secrets were never a hook's job: ask-before-irreversible-2 left them for later and permissions-wizard-2 gave them to `deny` rules. | Andres Frei | Chose "Sí, ese texto (Recomendado)" |
| ask-gh-api-3 | 2026-12-03 | The spec is accepted, with one unit, gh-api-ask. | Andres Frei | Chose "Acepto (Recomendado)" |
