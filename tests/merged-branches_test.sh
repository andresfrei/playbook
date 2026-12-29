#!/bin/sh
# Tests the script that lists the merged branches: what it lists, what it never
# lists, and that a run changes no ref. It uses throwaway repositories, a local
# bare remote, and a stand-in for gh. Run from the repository root. SCRIPT
# overrides the input.
SCRIPT=${SCRIPT:-plugins/playbook/scripts/merged-branches.sh}
SCRIPT=$(cd "$(dirname "$SCRIPT")" && pwd)/$(basename "$SCRIPT")

tmp=$(mktemp -d) || exit 1
tmp=$(cd "$tmp" && pwd -P)
trap 'rm -rf "$tmp"' EXIT

# Isolated from the user's git configuration.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null HOME=$tmp
export GIT_CONFIG_GLOBAL GIT_CONFIG_SYSTEM HOME

failed=0
ok() { printf 'ok %s\n' "$1"; }
not_ok() { printf 'not ok %s: %s\n' "$1" "$2"; failed=1; }

# new_repo <folder>: a repository on main with one commit.
new_repo() {
  git init -q "$1"
  git -C "$1" symbolic-ref HEAD refs/heads/main
  git -C "$1" config user.name Test
  git -C "$1" config user.email test@example.com
  git -C "$1" config commit.gpgsign false
  git -C "$1" commit -q --allow-empty -m start
}

# commit <file>: commits a new file in the current repository.
commit() {
  echo "$1" > "$(basename "$1")" && git add "$(basename "$1")" && git commit -qm "$1"
}

# branch <name>: a branch from main with one commit, left on main and pushed.
branch() {
  git checkout -q -b "$1" main && commit "$1" && git push -q origin "$1" && git checkout -q main
}

tip() { git rev-parse "$1"; }

# The stand-in gh: merged pull requests are lines "<head branch> <commit>
# <base>" of $GH_PRS; GH_FAIL makes it fail. It logs each call.
mkdir "$tmp/bin"
cat > "$tmp/bin/gh" <<'EOF'
#!/bin/sh
echo "$*" >> "$GH_LOG"
[ -z "${GH_FAIL:-}" ] || exit 1
[ "$GH_PROMPT_DISABLED" = 1 ] || exit 1
state=; head=; base=
while [ $# -gt 0 ]; do
  case $1 in --state) state=$2; shift ;; --head) head=$2; shift ;; --base) base=$2; shift ;; esac
  shift
done
[ "$state" = merged ] || exit 0
awk -v h="$head" -v b="$base" '$1 == h && (b == "" || $3 == b) { print $2 }' "$GH_PRS"
EOF
chmod +x "$tmp/bin/gh"
PATH=$tmp/bin:$PATH
GH_PRS=$tmp/prs GH_LOG=$tmp/gh.log
export PATH GH_PRS GH_LOG
: > "$GH_PRS"

git init -q --bare "$tmp/remote.git"
git -C "$tmp/remote.git" symbolic-ref HEAD refs/heads/main
new_repo "$tmp/repo"
cd "$tmp/repo" || exit 1
git remote add origin "$tmp/remote.git"
mkdir -p docs/playbook
# shellcheck disable=SC2016 # the backticks are literal text of the page
printf 'Base branch: `main` (x-1).\nProduction: branch `live`, command `deploy`\n' > docs/playbook/technology.md
git add docs && git commit -qm wiki && git push -q -u origin main
git remote set-head origin main

# merged with a merge commit; one name has slashes and characters of a shell
# shellcheck disable=SC2016 # the dollar is part of the name
odd='feat/a/$b;c&(d)'
git checkout -q -b "$odd" main && commit odd && git push -q origin "$odd" && git checkout -q main
git merge -q --no-ff --no-edit "$odd"
branch feat/merged
git merge -q --no-ff --no-edit feat/merged
branch live
git merge -q --no-ff --no-edit live
branch here
git merge -q --no-ff --no-edit here
branch tree
git merge -q --no-ff --no-edit tree
git push -q origin main
# squashed: the merged pull request ends in the same commit
branch feat/squash
echo "feat/squash $(tip feat/squash) main" >> "$GH_PRS"
# its pull request was merged into another branch, not the base
branch feat/stacked
echo "feat/stacked $(tip feat/stacked) feat/work" >> "$GH_PRS"
# squashed, then one more commit
branch feat/more
echo "feat/more $(tip feat/more) main" >> "$GH_PRS"
git checkout -q feat/more && commit later && git push -q origin feat/more && git checkout -q main
# work not merged, and a pull request closed with no merge (gh lists none)
branch feat/work
branch feat/closed
# a remote branch that moved on after the last fetch
branch feat/moved
git checkout -q feat/moved && commit moved2 && git checkout -q main
git merge -q --no-ff --no-edit 'feat/moved~1'
git push -q origin main
before_move=$(tip 'feat/moved~1')
git branch -q -f feat/moved "$before_move"
git clone -q "$tmp/remote.git" "$tmp/other"
( cd "$tmp/other" && git config user.name Test && git config user.email test@example.com &&
  git config commit.gpgsign false && git checkout -q feat/moved && commit elsewhere && git push -q origin feat/moved )
# merged only in the local base, not pushed
branch feat/local-only
git merge -q --no-ff --no-edit feat/local-only
# just created, at the local base's last commit and at the remote's
git branch fresh
git branch fresh-remote origin/main
# the current branch, and one in a worktree
git worktree add -q "$tmp/wt" tree
git checkout -q here

# run [args]: runs the script and keeps its output in out, its status in rc.
run() {
  : > "$GH_LOG"
  out=$(sh "$SCRIPT" "$@" 2>&1); rc=$?
}

# says <case> <line>: the output holds the line.
says() {
  if printf '%s\n' "$out" | grep -qxF -e "$2"; then ok "$1"; else not_ok "$1" "$out"; fi
}

# listed <case> <kind> <name>: the output lists the branch.
listed() {
  if printf '%s\n' "$out" | grep -qF -e "merged: $2 $3 "; then ok "$1"; else not_ok "$1" "$out"; fi
}

# unlisted <case> <name>: the output lists the branch neither local nor remote.
unlisted() {
  if printf '%s\n' "$out" | grep -qF -e "local $2 " -e "remote $2 "; then not_ok "$1" "$out"; else ok "$1"; fi
}

git for-each-ref > "$tmp/before"
run "$tmp/repo"
git for-each-ref > "$tmp/after"
if [ "$rc" -eq 0 ]; then ok runs; else not_ok runs "$rc $out"; fi
if cmp -s "$tmp/before" "$tmp/after"; then ok no-ref-changes; else not_ok no-ref-changes "$(diff "$tmp/before" "$tmp/after")"; fi
says base 'base: main (the line Base branch: of docs/playbook/technology.md)'
says remote 'remote: origin'
says ahead 'base commits not pushed: 2'
says merge-commit-local "merged: local feat/merged $(tip feat/merged) in origin/main"
says merge-commit-remote "merged: remote feat/merged $(tip feat/merged) in origin/main"
unlisted odd-name "$odd"
if printf '%s\n' "$out" | grep -q '^note: a branch whose name holds'; then ok odd-name-said; else not_ok odd-name-said "$out"; fi
unlisted merged-into-another feat/stacked
says squash-local "merged: local feat/squash $(tip feat/squash) merged pull request"
says squash-remote "merged: remote feat/squash $(tip feat/squash) merged pull request"
listed moved-local local feat/moved
if printf '%s\n' "$out" | grep -qF 'remote feat/moved '; then not_ok moved-remote "$out"; else ok moved-remote; fi
unlisted one-more-commit feat/more
unlisted not-merged feat/work
unlisted closed-not-merged feat/closed
unlisted merged-only-locally feat/local-only
unlisted base main
unlisted production live
unlisted current here
unlisted worktree tree
unlisted just-created fresh
if printf '%s\n' "$out" | grep -qF 'local fresh-remote '; then not_ok just-created-at-remote "$out"; else ok just-created-at-remote; fi
says count 'merged branches: 5'
# odd, stacked, more, work, closed, local-only (local and remote each), and moved
# on the remote
says not-confirmed 'branches not confirmed: 13'
if grep -qF -- '--head feat/merged' "$GH_LOG"; then not_ok no-call-for-base "$(cat "$GH_LOG")"; else ok no-call-for-base; fi
if [ "$(grep -cF -- '--head feat/squash ' "$GH_LOG")" -eq 1 ]; then ok one-call-a-name; else not_ok one-call-a-name "$(cat "$GH_LOG")"; fi

# gh failing, and gh missing
GH_FAIL=1; export GH_FAIL
run
unset GH_FAIL
unlisted gh-fails-squash feat/squash
listed gh-fails-in-base local feat/merged
if printf '%s\n' "$out" | grep -q '^note: gh could not be read'; then ok gh-fails-said; else not_ok gh-fails-said "$out"; fi

mkdir "$tmp/nogh"
for p in sh git sed awk sort grep wc tr; do ln -s "$(command -v "$p")" "$tmp/nogh/$p"; done
: > "$GH_LOG"
out=$(env PATH="$tmp/nogh" sh "$SCRIPT" 2>&1)
unlisted gh-missing-squash feat/squash
listed gh-missing-in-base local feat/merged
if printf '%s\n' "$out" | grep -q '^note: gh could not be read'; then ok gh-missing-said; else not_ok gh-missing-said "$out"; fi

# the argument wins over the line, and the line's base stays out
run "$tmp/repo" live
says base-argument 'base: live (the argument)'
unlisted declared-base-kept main

# no line: the remote's default branch
mv docs/playbook/technology.md "$tmp/technology.md"
run
says default-branch 'base: main (the default branch of origin)'
# read from the remote when git has not set it here
git remote set-head origin --delete
run
says default-branch-live 'base: main (the default branch of origin)'
mv "$tmp/technology.md" docs/playbook/technology.md

# a remote that cannot be read
git remote set-url origin "$tmp/gone.git"
run
listed unread-local local feat/merged
if printf '%s\n' "$out" | grep -q '^merged: remote '; then not_ok unread-no-remote-branch "$out"; else ok unread-no-remote-branch; fi
if printf '%s\n' "$out" | grep -q '^note: the remote origin could not be read'; then ok unread-said; else not_ok unread-said "$out"; fi

# no remote: in the local base
new_repo "$tmp/alone"
cd "$tmp/alone" || exit 1
git checkout -q -b feat/x && commit x && git checkout -q main && git merge -q --no-ff --no-edit feat/x
git checkout -q -b feat/y && commit y && git checkout -q main
run "$tmp/alone"
says only-main 'base: main (the only one of main and master)'
says only-main-merged "merged: local feat/x $(tip feat/x) in main"
git branch master feat/y
run "$tmp/alone"
if [ "$rc" -ne 0 ] && printf '%s\n' "$out" | grep -q 'base cannot be told'; then ok base-cannot-be-told; else not_ok base-cannot-be-told "$rc $out"; fi
says no-remote-still-said 'remote: none'
git branch -q -D master
run "$tmp/alone" main
says no-remote 'remote: none'
says no-remote-merged "merged: local feat/x $(tip feat/x) in main"
unlisted no-remote-work feat/y
run "$tmp/alone" nothing
if [ "$rc" -ne 0 ]; then ok no-such-base; else not_ok no-such-base "$out"; fi

exit $failed
