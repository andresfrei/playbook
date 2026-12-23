# Decisions of the work readme-budget

| ID | Date | Decision | Who decided | Their words |
|----|------|----------|-------------|-------------|
| readme-budget-1 | 2026-12-23 | Replaces audit-2026-11-22-1. The wiki's README loads from a hook of its own, `wiki-readme.sh`, up to 9,000 characters, and no longer shares the 10,000 characters of a hook's output with the rules. The internal audit of 2026-12-23 found that with the options `auto` a README over about 1,550 characters did not load: 15 of the 31 projects of the owner's machine, and 235 of 1,767 recorded sessions. | Andres Frei | Asked whether to start with the patch of findings 1 (the wiki does not load) and 2 (the reviewer works without the diff): "sí, arrancá con el parche del README y el reviewer" |
| readme-budget-2 | 2026-12-23 | Rule R20 and the description of the agent `reviewer` ask for the path of a file that holds the diff. The agent keeps no shell, so its read-only limit stays enforced by its tools. 215 of 521 recorded reports (41%) said they had no shell or could not run `git`. | Andres Frei | "sí, arrancá con el parche del README y el reviewer" |
