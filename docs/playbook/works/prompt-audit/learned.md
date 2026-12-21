# Learned in the work prompt-audit

## texts

- `request/SKILL.md` states the consent rule twice, in the rules of "The session that receives" and in step 1 of its steps; a change to one must change the other.
- `import-dialogs.sh` writes the marker `imported` only after its checks for `jq`, `CLAUDE_PLUGIN_DATA`, and `redact.sed` pass, so a run that fails on one of those leaves no marker and is tried again.
