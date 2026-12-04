# Spec of the work memory-search

Status: Accepted (memory-search-7)

Delivery: one branch and one pull request per work (delivery-versioning-2).

## What and why

The owner wants playbook to use a memory search tool when one is available, and to work exactly as today when none is. Such a tool is an MCP server that searches notes saved across sessions and repositories.

- Decided (memory-search-1): playbook stays tool-agnostic. It names no product. A memory tool ships its own plugin, and there is no dependency between the two plugins.
- Decided (memory-search-2): there is no `userConfig` option. Disabling or uninstalling the tool's MCP server turns the behaviour off.
- Decided (memory-search-5): the rule names the tool by its capability with one example: "a memory search tool, such as `mem_search`".
- Decided (memory-search-6): only R6 and `close` use the memory.
- Decided (memory-search-7): Claude detects the tool, since tool names load at session start even when tool search defers the tools (mcp.md), and a hook sees no MCP server (hooks.md). When no such tool is loaded, the rule does nothing and costs only its words. The session-start hook does not change.
- Decided (memory-search-7): R6 gains "Before asking, also search a memory search tool, such as `mem_search`, when one is available. A result is a hint: check it against `decisions.md` before acting, since a decision never lives only in the memory."
- Decided (memory-search-3, memory-search-4): `close` saves each new decision of the work to the memory when a memory tool is available. Each decision is one entry: its ID, the decision, and the owner's words. Its stable key is `project/<repo>/<decision-id>`, so a second close updates the entry instead of duplicating it. A tool with no keys gets the key as the title.

## Out of scope

- Anything in memorycard or in any other memory tool, its plugin included.
- `define` searching past works, and `audit-learning` searching repetitions across projects (memory-search-6). These stay an open idea.
- A hook part: the hook reads no MCP server.

## Units

| Unit | What | Check | State |
|------|------|-------|-------|
| U1 | R6 in `plugins/playbook/rules.md` gains the memory search line, worded as short as possible. | Every test passes. `rules.md` plus the wiki README stay under the 9,000-character budget (`tests/startup-context_test.sh`, `tests/hooks_test.sh`). | Pending |
| U2 | `close` step 4 saves the work's new decisions to the memory tool when one is available, with the key of memory-search-4. The plugin's README gains a short section "Memory", saying a memory search tool is used when present and how to turn it off (memory-search-2). | Every test passes, and `sh plugins/playbook/scripts/check-wiki.sh docs/playbook` is clean. | Pending |

U1 and U2 change different files and neither uses what the other builds.

## Check that says it is done

- Every test passes, `shellcheck` is clean, and `claude plugin validate .` passes.
- Live check without a memory tool: `claude -p --plugin-dir plugins/playbook` in a throwaway repository asks as today and saves nothing.
- Live check with a memory tool loaded (Engram's `mem_search` is installed on the owner's machine): before a question, the session searches the memory. A close saves one entry per new decision with the key `project/<repo>/<decision-id>`, and a second close updates the entries instead of duplicating them. Remove what the check writes to the memory and to `~/.claude/plugins/data/playbook-inline/`.
