# Decisions of the work options-in-skills

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| options-in-skills-1 | 2026-12-19 | The owner accepts the spec: `define` step 11 and `close` step 4 read the option Clean sessions with `${user_config.clean_sessions}` in the step itself; two independent units, define-step and close-step, each with an offline test and a live check of three sessions with `auto` and one with the option unset. | Andres Frei | Chose "Sí, acepto (Recomendado)" |
| options-in-skills-2 | 2026-12-19 | The units define-step and close-step are built at the same time, one `builder` each, with their offline test in a file of its own (`tests/define-options_test.sh`, `tests/close-options_test.sh`); their live checks run after both, one after the other, since both would write the plugin's data in `~/.claude/plugins/data/playbook-inline/`. | Claude, by the playbook option Builder questions | The option Builder questions is `auto` (builder-load-3) |
