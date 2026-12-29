#!/bin/sh
# Lists the branches already merged, for the skill audit to delete on the owner's
# yes (git-flow-4, git-flow-12). It only reads: no fetch, no deletion, no ref
# written.
#
# Usage: sh merged-branches.sh [project-root] [base]
#   With no argument the project is the current folder's repository. The base is
#   the argument; else the line "Base branch:" of docs/playbook/technology.md at
#   the repository's root; else the remote's default branch; else main or master,
#   when only one of them is there.
# The remote is the base's upstream, else origin, else the only one. There may be
# none.
#
# A branch is merged when its last commit is in <remote>/<base> as last fetched
# (the local base with no remote), or is the last commit of a pull request merged
# into the base (gh, git-flow-13), never by its name or its content. The tips of the remote's branches are
# read from the remote (git ls-remote). Never listed: the base, the production
# branches of the line "Production:", a branch checked out here or in another
# worktree (and its namesake on the remote), the remote's default branch, and a
# local branch at the base's last commit, probably just created.
#
# Prints "base:", "remote:", "base commits not pushed:", one line per merged
# branch, "merged: <local|remote> <name> <commit> <how>", then "merged branches:"
# and "branches not confirmed:", and a "note:" for what could not be read. Exits
# non-zero when it cannot tell the repository or the base.
fail() { printf 'merged-branches: %s\n' "$1" >&2; exit 1; }

cd "${1:-.}" 2>/dev/null || fail "no folder ${1:-.}"
root=$(git rev-parse --show-toplevel 2>/dev/null) || fail 'not a git repository'
cd "$root" || fail "no folder $root"
page=docs/playbook/technology.md

remotes=$(git remote)
# has_remote <name>
has_remote() { printf '%s\n' "$remotes" | grep -qxF -e "$1"; }
# the remote to use when the base names none: origin, else the only one
fallback=
if has_remote origin; then
  fallback=origin
elif [ -n "$remotes" ] && [ "$(printf '%s\n' "$remotes" | wc -l)" -eq 1 ]; then
  fallback=$remotes
fi

# read_live <remote>: the remote's branches and its HEAD, as they are now.
read=
live=
unread=
read_live() {
  read=$1; unread=
  live=$(GIT_TERMINAL_PROMPT=0 git ls-remote --symref "$1" HEAD 'refs/heads/*' </dev/null 2>/dev/null) ||
    { live=; unread=1; }
}
# live_head: the remote's default branch, from what read_live read.
live_head() { printf '%s\n' "$live" | awk '$1 == "ref:" && $3 == "HEAD" { sub("^refs/heads/", "", $2); print $2 }'; }

# The line Base branch:, read as the hook ask reads it; empty when it cannot.
declared=
prods=
if [ -f "$page" ]; then
  declared=$(awk '
    /^Base branch:/ {
      n++; v = $0; sub(/^[^:]*:/, "", v); gsub(/\r/, "", v); gsub(/^[ \t]+|[ \t]+$/, "", v)
      sub(/[ \t]*\.$/, "", v)
      sub(/[ \t]*\([A-Za-z0-9_.-]+-[0-9]+(, *[A-Za-z0-9_.-]+-[0-9]+)*\)$/, "", v)
      if (v ~ /^`.*`$/) v = substr(v, 2, length(v) - 2)
    }
    END {
      if (n == 1 && v != "" && v != "Open" && v != "none" && v !~ /[][ \t`*?{}~^:\\(),$]/) print v
    }' "$page")
  case $declared in refs/*|heads/*|remotes/*) declared= ;; esac
  for r in $remotes; do
    case $declared in "$r"/*) declared= ;; esac
  done
  # Every branch the line Production: names, even when the rest of it cannot be
  # read: leaving out too many only keeps a branch.
  prods=$(awk '
    /^Production:/ {
      line = $0
      while (match(line, /branch `[^`]+`/)) {
        print substr(line, RSTART + 8, RLENGTH - 9)
        line = substr(line, RSTART + RLENGTH)
      }
    }' "$page")
fi

if [ -n "${2:-}" ]; then
  base=${2#refs/heads/}; from='the argument'
elif [ -n "$declared" ]; then
  base=$declared; from="the line Base branch: of $page"
else
  base=; from="the default branch of $fallback"
  if [ -n "$fallback" ]; then
    read_live "$fallback"
    base=$(live_head)
    [ -n "$base" ] || base=$(git symbolic-ref -q "refs/remotes/$fallback/HEAD" | sed "s|^refs/remotes/$fallback/||")
  fi
  if [ -z "$base" ]; then
    # no remote to ask: main or master, when the repository has only one of them
    from='the only one of main and master'
    base=$(git for-each-ref --format='%(refname)' refs/heads/main refs/heads/master | sed 's|^refs/heads/||')
    case $base in main|master) ;; *) base= ;; esac
  fi
  if [ -z "$base" ]; then
    # still said, since it is a finding of its own
    [ -n "$remotes" ] || echo 'remote: none'
    fail "the base cannot be told: no line Base branch: in $page, no default branch of a remote, and not one of main and master; give it as the second argument"
  fi
fi

remote=$(git config "branch.$base.remote")
{ [ -n "$remote" ] && has_remote "$remote"; } || remote=$fallback
[ -z "$remote" ] || [ "$remote" = "$read" ] || read_live "$remote"

ltip=$(git rev-parse -q --verify "refs/heads/$base^{commit}")
rtip=
[ -z "$remote" ] || rtip=$(git rev-parse -q --verify "refs/remotes/$remote/$base^{commit}")
[ -n "$ltip$rtip" ] || fail "the base cannot be told: there is no branch $base"

printf 'base: %s (%s)\n' "$base" "$from"
if [ -n "$remote" ]; then
  printf 'remote: %s\n' "$remote"
  # where "in the base" is looked for
  where=$remote/$base; into=$rtip
  if [ -z "$ltip" ]; then
    echo 'base commits not pushed: 0 (there is no local base branch)'
  elif [ -z "$rtip" ]; then
    printf 'base commits not pushed: %s (%s/%s was never fetched or pushed)\n' "$(git rev-list --count "$ltip")" "$remote" "$base"
  else
    printf 'base commits not pushed: %s\n' "$(git rev-list --count "$rtip..$ltip")"
  fi
else
  if [ -z "$remotes" ]; then
    echo 'remote: none'
  else
    printf 'remote: none picked (several, none is origin: %s)\n' "$(printf '%s' "$remotes" | tr '\n' ' ')"
  fi
  where=$base; into=$ltip
  echo 'base commits not pushed: no remote to compare with'
fi

# Names never listed, local or remote.
skip() {
  printf '%s\n' "$base" "$declared" "$prods"
  git worktree list --porcelain | sed -n 's|^branch refs/heads/||p'
  git symbolic-ref -q HEAD | sed 's|^refs/heads/||'
  if [ -n "$remote" ]; then
    git symbolic-ref -q "refs/remotes/$remote/HEAD" | sed "s|^refs/remotes/$remote/||"
    live_head
  fi
}

# One line per branch that can be listed: name, local or remote, commit, and
# whether the commit is in the base. A ref name holds no space. One walk of the
# base answers for all of them, with no process per branch. A name that holds a
# character a shell reads is never confirmed: whoever pushes a branch chooses its
# name, and the skill writes it in a command.
branches=$(
  {
    [ -z "$into" ] || git rev-list "$into" | sed 's/^/R /'
    skip | sed 's/^/S /'
    git for-each-ref --format='L %(objectname) %(refname)' refs/heads
    printf '%s\n' "$live" | sed -n '/^ref:/!s/^/H /p'
  } | awk -v ltip="$ltip" -v rtip="$rtip" -v q="'" '
    $1 == "R" { reach[$2] = 1; next }
    $1 == "S" { skip[$2] = 1; next }
    $3 ~ /^refs\/heads\// {
      name = substr($3, 12)
      if (name in skip) next
      if ($1 == "L" && ($2 == ltip || $2 == rtip)) next
      state = $2 in reach ? "in" : "out"
      if (name ~ /[$`"\\;&|<>(){}!#]/ || index(name, q)) state = "odd"
      print name, ($1 == "L" ? "local" : "remote"), $2, state
    }' | LC_ALL=C sort
)

gh_down=
command -v gh >/dev/null 2>&1 || gh_down=1
asked=
heads=
merged=0
unconfirmed=0
needed_gh=
odd=
while read -r name kind commit state; do
  [ -n "$name" ] || continue
  how=
  if [ "$state" = in ]; then
    how="in $where"
  elif [ "$state" = odd ]; then
    odd=1
  else
    needed_gh=1
    # sorted by name, so a local branch and the remote's share one call
    if [ -z "$gh_down" ] && [ "$name" != "$asked" ]; then
      asked=$name
      heads=$(GH_PROMPT_DISABLED=1 gh pr list --state merged --base "$base" --head "$name" --json headRefOid --jq '.[].headRefOid' </dev/null 2>/dev/null) ||
        { gh_down=1; heads=; }
    fi
    if [ "$name" = "$asked" ] && printf '%s\n' "$heads" | grep -qxF -e "$commit"; then how='merged pull request'; fi
  fi
  if [ -n "$how" ]; then
    printf 'merged: %s %s %s %s\n' "$kind" "$name" "$commit" "$how"
    merged=$((merged + 1))
  else
    unconfirmed=$((unconfirmed + 1))
  fi
done <<EOF
$branches
EOF

printf 'merged branches: %s\n' "$merged"
printf 'branches not confirmed: %s\n' "$unconfirmed"
[ -z "$unread" ] || printf 'note: the remote %s could not be read, so none of its branches is listed or counted\n' "$remote"
[ -z "$odd" ] || echo 'note: a branch whose name holds a character a shell reads, such as $ or &, is among those not confirmed'
if [ -n "$gh_down" ] && [ -n "$needed_gh" ]; then
  echo 'note: gh could not be read, so a branch merged by a pull request with squash or rebase may be among those not confirmed'
fi
exit 0
