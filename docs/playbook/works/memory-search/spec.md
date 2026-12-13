# Spec of the work memory-search

Status: Accepted (memory-search-7)

Learned: 2026-12-13

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

The owner wants playbook to use a memory search tool when one is available, and to work exactly as today when none is. Such a tool is an MCP server that searches notes saved across sessions and repositories.

- Decided (memory-search-1): playbook stays tool-agnostic. It names no product. A memory tool ships its own plugin, and there is no dependency between the two plugins.
- Decided (memory-search-2): there is no `userConfig` option. Disabling or uninstalling the tool's MCP server turns the behaviour off.
- Decided (memory-search-5): the rule names the tool by its capability with one example: "a memory search tool, such as `mem_search`".
- Decided (memory-search-8): only `define` and `close` use the memory; R6 has no memory line, since it made 0 of 6 sessions search in the live check.
- Decided (memory-search-7): Claude detects the tool, since tool names load at session start even when tool search defers the tools (mcp.md), and a hook sees no MCP server (hooks.md). When no such tool is loaded, the rule does nothing and costs only its words. The session-start hook does not change.
- Decided (memory-search-8): step 4 of `define` first calls a memory search tool, such as `mem_search`, when one is loaded, with the change's topic; a result is a hint to check against `decisions.md`.
- Decided (memory-search-3, memory-search-4): `close` saves each new decision of the work to the memory when a memory tool is available. Each decision is one entry: its ID, the decision, and the owner's words. Its stable key is `project/<repo>/<decision-id>`, so a second close updates the entry instead of duplicating it. A tool with no keys gets the key as the title. `<repo>` is the name of the remote `origin`, or with no remote the main checkout's folder (memory-search-9).

## Out of scope

- Anything in memorycard or in any other memory tool, its plugin included.
- `audit-learning` searching repetitions across projects in the memory (memory-search-6). It stays an open idea.
- A hook part: the hook reads no MCP server.

## Units

| Unit | What | Check | State |
|------|------|-------|-------|
| U1 | R6 in `plugins/playbook/rules.md` gains the memory search line, worded as short as possible; U3 removes it (memory-search-8). | Every test passes. `rules.md` plus the wiki README stay under the 9,000-character budget (`tests/startup-context_test.sh`, `tests/hooks_test.sh`). | Done |
| U2 | `close` step 4 saves the work's new decisions to the memory tool when one is available, with the key of memory-search-4. The plugin's README gains a short section "Memory", saying a memory search tool is used when present and how to turn it off (memory-search-2). | Every test passes, and `sh plugins/playbook/scripts/check-wiki.sh docs/playbook` is clean. | Done |
| U3 | `define` calls the memory search tool before its questions, named in its rules and first in step 4; the memory line leaves R6, and the plugin's README says `define` searches the memory (memory-search-8). | Every test passes; in the live check with `mem_search` loaded, `define` calls it before its first question. | Done |

U1 and U2 change different files and neither uses what the other builds. U3 follows the live check.

## Check that says it is done

- Every test passes, `shellcheck` is clean, and `claude plugin validate .` passes.
- Live check without a memory tool: `claude -p --plugin-dir plugins/playbook` in a throwaway repository asks as today and saves nothing.
- Live check with a memory tool loaded (Engram's `mem_search` is installed on the owner's machine): `define` searches the memory before its first question. A close saves one entry per new decision with the key `project/<repo>/<decision-id>`, and a second close updates the entries instead of duplicating them. Remove what the check writes to the memory and to `~/.claude/plugins/data/playbook-inline/`.
