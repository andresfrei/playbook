# Spec of the work subagent-learning

Status: Accepted (subagent-learning-8)

Learned: 2026-12-13

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

From issue #126. Subagents learn things while they build or review, and nothing in the playbook decides what each one is worth: a memory tool that keeps everything fills with entries never opened again, many of which describe how the system works and belong in the wiki. Subagents propose, `close` sorts (subagent-learning-1).

- Decided (subagent-learning-4): `builder` and `reviewer` end their report with the lines they learned, if any. `auditor` and Claude Code's own agents do not.
- Decided (subagent-learning-3, subagent-learning-5): the main session writes those lines to `docs/playbook/works/<work>/learned.md`; when `reviewer` reads a change with no open work, to `docs/playbook/learned.md`. `builder` changes no wiki file.
- Decided (subagent-learning-6): the Learning step of `close` reads both files, sorts each line, and empties them.
- Decided (subagent-learning-1, subagent-learning-7): `close` shows one table, each line with its place, and the owner accepts it in one dialog or changes some rows:

  | What was learned | Where it goes |
  |---|---|
  | How the system works | A shared page of the wiki |
  | A decision of the owner | `decisions.md`, as today |
  | A mistake that repeats | A rule, as today |
  | What happened and the cause found | The memory search tool, when one is available; otherwise nowhere |
  | A detail the code already shows | Nowhere |

- Decided (subagent-learning-2): with a memory search tool, `close` saves the work's decisions, as before, and each line sorted as "what happened and the cause found"; nothing sorted to the wiki or a rule is saved to the memory.
- Decided (subagent-learning-8): a learned line saved to the memory gets no stable key, only a title from its text: it leaves `learned.md` once sorted, so no second close saves it again (memory-search-4's key exists to stop that).
- Decided (subagent-learning-8): the instruction to write the lines to `learned.md` lives in the agents' report format, which names the file, and in the step of `close` that runs `reviewer`; no line is added to `rules.md`. Since it makes Claude write a file, its live check runs three sessions and counts how many write it (plugin-checks).

## Out of scope

- What a memory plugin captures by itself from subagent reports: that tool needs its own way to turn it off (subagent-learning-1).
- Lines learned by `auditor`, Explore, or any agent playbook does not write (subagent-learning-4).
- Reviewing what the memory already holds, and `close` searching it before saving to replace the entry a line corrects: issue #128, a work of its own after this one (subagent-learning-9).

## Units

| Unit | Result | Check | Status |
|------|--------|-------|--------|
| agents-report | `builder.md` and `reviewer.md` end their report with a "Learned" list, one line each, naming the file the caller writes them to | All tests and `claude plugin validate .` pass; live check in a throwaway repository in builder mode, 3 sessions building one unit: count the sessions whose `learned.md` gets the builder's lines | Done |
| close-sorts | `close` writes the reviewer's lines to the work's `learned.md`, sorts that file and `docs/playbook/learned.md` in one table accepted in one dialog, writes each line to its place, saves the "cause" lines to a memory search tool when one is available, and empties both files; `product.md` and the plugin's `README.md` say so | All tests and `check-wiki.sh` pass; live check in a throwaway repository with a work holding a `learned.md` of one line of each kind and a general `learned.md`: the table shows each with its place, the wiki line is written after the yes, and both files end empty | Done |
