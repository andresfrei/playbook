#!/bin/sh
# PreToolUse: asks before delivery (R14). A release created, edited, deleted, or
# uploaded to, and a gh api call that writes to an endpoint of pull requests,
# merges, or releases, or that holds a GraphQL mutation (ask-gh-api-1), are
# always asked. A push, and a pull request created or merged, pass only when the
# project declares its base and production branches (docs/playbook/technology.md)
# and the command does not reach production (git-flow-1). A command the project
# declares as reaching production is asked too (git-flow-3). That one can be any
# command, so hooks.json runs this hook for every Bash command, with no "if"
# filter, and a command that can neither deliver nor deploy leaves early. When
# it cannot read the command, the project, the branch, or the target of a
# delivery, it asks (basics-23).
# shellcheck disable=SC1091,SC2034 # lib.sh is sourced at run time and reads $command.
# shellcheck disable=SC2317,SC2329 # walk calls its visitors, and they the rest, by name.
# shellcheck disable=SC2030,SC2031 # load sets $command in a subshell only, to read a declared one.
. "${CLAUDE_PLUGIN_ROOT}/hooks/lib.sh"
default_reason='R14: deliveries through gh api, git send-pack, or git subtree, and releases are the owner'"'"'s decisions, wherever they arrive. Confirm this one.'
unread_reason='R14: the hook could not read this command. Confirm that it does not push, open or merge a pull request, publish a release, or call gh api to do so.'
nl='
'
sep=$(printf '\001'); val=$(printf '\002')
# The separator of a declared command's entry: not \001, which bash uses inside
# itself and old versions can split wrong.
us=$(printf '\037')

# ask <reason>: asks the owner and ends the hook. The reason can hold names of
# branches and folders, so it is escaped for JSON.
ask() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}\n' \
    "$(printf '%s' "$1" | tr '\001-\037' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g')"
  exit 0
}
# stop <why>: asks, with why the command is not let through.
stop() { ask "R14: $1. Confirm this one."; }
command=$(field command) || ask "$unread_reason"

# gh_api_delivers: reads the words that argsof prints for each gh api call, and
# succeeds when one call delivers. A call delivers when it writes (a method
# other than GET, or a field or --input with no method) to an endpoint with a
# pulls, merge, merges, or releases segment, or when it is a graphql call with a
# mutation. What the hook cannot read counts as delivering (basics-23): a
# graphql query that is in a file (--input, query=@file) or comes from a
# substitution or a variable, and a write whose endpoint is missing or holds
# one. \002 marks such a value in the words (lib.sh).
gh_api_delivers() {
  reset_call
  while IFS= read -r w; do
    if [ "$w" = "$sep" ]; then
      call_delivers && return 0
      reset_call
      continue
    fi
    case $opt in
      method) method=$w; opt=; continue ;;
      field) opt=; field_value "$w"; continue ;;
      skip) opt=; continue ;;
    esac
    case $w in
      --method) opt=method ;;
      --method=*) method=${w#--method=} ;;
      --field|--raw-field) opt=field ;;
      --field=*|--raw-field=*) field_value "${w#*=}" ;;
      --input) input=1; mut=1; opt=skip ;;
      --input=*) input=1; mut=1 ;;
      --header|--jq|--template|--cache|--hostname|--preview) opt=skip ;;
      --*) ;;
      -?*) short_flags "${w#-}" ;;
      '') ;;
      *) if [ "$epseen" -eq 0 ]; then epseen=1; ep=${w%%\?*}; fi ;;
    esac
  done
  return 1
}

reset_call() { method=; fields=0; input=0; mut=0; ep=; epseen=0; opt=; }

# call_delivers: whether the call read so far delivers.
call_delivers() {
  case /$ep/ in
    /graphql/|*/graphql/) [ "$mut" -eq 1 ]; return ;;
  esac
  case $method in
    '') [ "$fields" -eq 1 ] || [ "$input" -eq 1 ] || return 1 ;;
    [Gg][Ee][Tt]) return 1 ;;
  esac
  case /$ep/ in
    //|*"$val"*) return 0 ;;
    */pulls/*|*/merge/*|*/merges/*|*/releases/*) return 0 ;;
  esac
  return 1
}

# short_flags <letters>: a group of short flags, such as iXPUT or if. X, f, and
# F take the rest of the group, or the next word, as their argument; so do H,
# q, t, and p, which the hook skips.
short_flags() {
  rest=$1
  while [ -n "$rest" ]; do
    c=${rest%"${rest#?}"}; rest=${rest#?}; rest=${rest#=}
    case $c in
      X) if [ -n "$rest" ]; then method=$rest; else opt=method; fi; return ;;
      f|F) if [ -n "$rest" ]; then field_value "$rest"; else opt=field; fi; return ;;
      H|q|t|p) if [ -z "$rest" ]; then opt=skip; fi; return ;;
    esac
  done
}

# field_value <key=value>: notes a field of a gh api call. A GraphQL mutation
# can be in any field, or in the query field when that comes from a file, a
# substitution, or a variable.
field_value() {
  fields=1
  key=${1%%=*}
  case $1 in
    *mutation*) mut=1 ;;
  esac
  case $key in
    *"$val"*) mut=1 ;;
    query) case ${1#*=} in @*|*"$val"*) mut=1 ;; esac ;;
  esac
}

# close_deletes: reads the words that argsof prints for each gh pr close, and
# succeeds when one call has -d or --delete-branch. -c and -R take the rest of
# their group, or the next word.
close_deletes() {
  skip=0
  while IFS= read -r w; do
    if [ "$w" = "$sep" ]; then skip=0; continue; fi
    if [ "$skip" -eq 1 ]; then skip=0; continue; fi
    case $w in
      --delete-branch|--delete-branch=true) return 0 ;;
      --comment|--repo) skip=1 ;;
      --*) ;;
      -?*)
        group=${w#-}; flags=${group%%[cR]*}
        case $flags in *d*) return 0 ;; esac
        case ${group#"$flags"} in c|R) skip=1 ;; esac ;;
    esac
  done
  return 1
}

# What reaches production, of a push or a merge.

# walk <visitor>: calls the visitor for each simple command of $list (what
# commands printed), with pre and args (their "P" and "A" lines), prog, before
# (the operator before it), level (1 apart from the command's own text), and
# depth (of parentheses).
walk() {
  pre=; prog=; args=; before=; level=0; depth=0
  while IFS= read -r line; do
    case $line in
      P*) pre=$pre$line$nl ;;
      C*) prog=${line#C} ;;
      A*) args=$args$line$nl ;;
      *)
        if [ -n "$pre$prog" ]; then "$1"; pre=; prog=; args=; before=; fi
        case $line in
          S*) before=${line#S} ;;
          'D(') depth=$((depth + 1)) ;;
          'D)') depth=$((depth - 1)) ;;
          L) level=1; before= ;;
        esac ;;
    esac
  done <<LIST
$list
LIST
  if [ -n "$pre$prog" ]; then "$1"; fi
}

# git_words and gh_words: read the arguments of a git or gh command, as A-lines,
# up to its subcommand (verb, or group and verb). left holds what follows.
git_words() {
  dirs=; verb=; left=; cflag=0; elsewhere=0; odd=0
  while [ $# -gt 0 ]; do
    case ${1#A} in
      -C) [ $# -gt 1 ] && shift; dirs=$dirs$1$nl ;;
      -c|--config-env) cflag=1; [ $# -gt 1 ] && shift ;;
      --config-env=*) cflag=1 ;;
      --git-dir|--work-tree|--namespace) elsewhere=1; [ $# -gt 1 ] && shift ;;
      --git-dir=*|--work-tree=*|--namespace=*) elsewhere=1 ;;
      --no-pager|-p|-P|--paginate|--no-optional-locks) ;;
      -*) odd=1 ;;
      *) verb=${1#A}; shift; break ;;
    esac
    shift
  done
  for a in "$@"; do left=$left$a$nl; done
}

gh_words() {
  group=; verb=; left=; elsewhere=0; odd=0
  while [ $# -gt 0 ]; do
    case ${1#A} in
      -R|--repo) elsewhere=1; [ $# -gt 1 ] && shift ;;
      -R*|--repo=*) elsewhere=1 ;;
      -*) odd=1 ;;
      *)
        if [ -z "$group" ]; then group=${1#A}; else verb=${1#A}; shift; break; fi ;;
    esac
    shift
  done
  for a in "$@"; do left=$left$a$nl; done
}

# wrapped: whether the command runs through xargs, sudo, or env with options.
wrapped() {
  case $nl$pre in
    *${nl}Pxargs$nl*|*${nl}Psudo$nl*|*${nl}Penv$nl*P-*) return 0 ;;
  esac
  return 1
}

# only <pattern words>: whether each argument left of a git command is one of
# these words, written as "|a|b|".
only() {
  for a in $left; do
    case $1 in *"|${a#A}|"*) ;; *) return 1 ;; esac
  done
}

# changes: sets does_switch and does_configure for the command just read: that
# it can change the current branch, or the configuration, a remote, a tag, or a
# pull request. The forms that only read do neither.
changes() {
  does_switch=0; does_configure=0
  # shellcheck disable=SC2086 # one argument a line; globbing is off.
  case $prog in
    git)
      set -- $args; git_words "$@"
      case $verb in
        branch) only '|--show-current|-v|-vv|-a|-r|--list|' || does_switch=1 ;;
        checkout|switch|worktree|rebase|symbolic-ref|bisect) does_switch=1 ;;
        stash) case $left in Abranch$nl*) does_switch=1 ;; esac ;;
        remote)
          case ${left#"A-v$nl"} in
            ''|Ashow$nl*|Aget-url$nl*) ;;
            *) does_configure=1 ;;
          esac ;;
        config)
          case $left in
            A--get$nl*|A--get-all$nl*|A--list$nl*|A-l$nl*|Aget$nl*|Alist$nl*)
              case ${left#*"$nl"} in A-*|*${nl}A-*) does_configure=1 ;; esac ;;
            *) does_configure=1 ;;
          esac ;;
        tag) only '|-l|--list|' || does_configure=1 ;;
        ''|add|am|apply|blame|cat-file|check-ignore|cherry-pick|clean|commit|describe|diff|diff-index|diff-tree|fetch|for-each-ref|format-patch|gc|grep|log|ls-files|ls-remote|ls-tree|merge|merge-base|mv|name-rev|notes|pull|push|range-diff|reflog|reset|restore|rev-list|rev-parse|revert|rm|shortlog|show|show-ref|status|submodule|var|version) ;;
        # Any other can be an alias, such as "git co main".
        *) does_switch=1; does_configure=1 ;;
      esac ;;
    gh)
      set -- $args; gh_words "$@"
      case "$group $verb" in
        'pr checkout') does_switch=1 ;;
        'pr edit'|'repo set-default'|'config set') does_configure=1 ;;
        'pr '*|'repo '*|'config '*|'issue '*|'release '*|'run '*|'workflow '*|'label '*|'search '*|'cache '*|'secret '*|'variable '*|'auth '*|'api '*|'status '*|' ') ;;
        # Any other can be an alias, such as "gh co 9", which gh brings.
        *) does_switch=1; does_configure=1 ;;
      esac ;;
  esac
}

# survey: notes what the whole command does that changes what a part of it
# delivers, or where: the hook runs before all of it.
survey() {
  case $pre in
    *Pif$nl*|*Pthen$nl*|*Pelif$nl*|*Pelse$nl*|*Pwhile$nl*|*Puntil$nl*|*Pdo$nl*|*'P!'$nl*|*'P{'$nl*|*'P}'$nl*) compound=1 ;;
  esac
  # The order in which things run is not the order they are written in.
  case $before in ''|';'|'&&'|'||'|'|'|'|&') ;; *) unordered=1 ;; esac
  changes
  # walk reads a substitution after the rest, so a pull request opened there is
  # noted before any merge is judged. changes has set group and verb for gh.
  if [ "$prog" = gh ]; then
    case "$group $verb" in
      'pr create'|'pr new') opens=1; [ "$level" -eq 0 ] || opens_apart=1 ;;
    esac
  fi
  [ "$does_switch" -eq 0 ] || any_switches=1
  [ "$does_configure" -eq 0 ] || any_configures=1
  if [ "$does_switch$does_configure" != 00 ]; then
    if [ "$level" -ne 0 ]; then unordered=1; fi
    case $before in '|'|'|&') unordered=1 ;; esac
  fi
  case $nl$pre${prog:+C$prog$nl}$args in
    *${nl}[PCA]GIT_*=*|*${nl}[PCA]GH_*=*|*${nl}[PCA]HOME=*|*${nl}[PCA]XDG_CONFIG_HOME=*|*${nl}[PCA]CDPATH=*) environment=1 ;;
  esac
  # The folders the command names, for a deploy whose folder cannot be told.
  previous=
  for a in $args; do
    case $prog in cd|pushd) case ${a#A} in -*) ;; *) note_folder "${a#A}" ;; esac ;; esac
    [ "$previous" != A-C ] || note_folder "${a#A}"
    previous=$a
  done
  # shellcheck disable=SC2086 # one argument a line; globbing is off.
  case $prog in
    export|declare|typeset) case $nl$args in *${nl}AGIT_*|*${nl}AGH_*) environment=1 ;; esac ;;
    cd) hascd=1; if [ "$level" -ne 0 ] || [ "$depth" -ne 0 ]; then badcd=1; fi ;;
    pushd|popd) badcd=1; hascd=1 ;;
    for|case|select|function) compound=1 ;;
    # What runs a shell text elsewhere, such as ssh host bash <<EOF.
    ssh|docker|podman|kubectl|wsl|su|chroot) away=1 ;;
    bash|sh|zsh|dash|eval) if wrapped; then wrapped_shell=1; fi ;;
  esac
}

# resolve <folder> <path>: the folder a literal path names from there.
resolve() {
  case $2 in
    *"$val"*|'~'*) return 1 ;;
    '') r=$1 ;;
    /*) r=$2 ;;
    *) r=$1/$2 ;;
  esac
  [ -d "$r" ]
}

# enter_cd: follows the cd just read; lost is set when the folder of what comes
# after it cannot be told.
enter_cd() {
  # shellcheck disable=SC2086 # one argument a line; globbing is off.
  set -- $args
  case $before in '||'|'|'|'|&') lost=1 ;; '&&') weak=1 ;; esac
  aftercd=1; seencd=1
  if [ $# -ne 1 ]; then lost=1; return; fi
  case ${1#A} in -*|'') lost=1; return ;; esac
  if resolve "$dir" "${1#A}" && r=$(CDPATH='' cd "$r" 2>/dev/null && pwd); then dir=$r; else lost=1; fi
}

# judge: asks when the command just read delivers and does not provably stay
# out of production.
judge() {
  case $before in
    '') ;;
    '&&') aftercd=0 ;;
    ';') [ "$weak" -eq 0 ] || lost=1; aftercd=0 ;;
    '||') { [ "$weak" -eq 0 ] && [ "$aftercd" -eq 0 ]; } || lost=1; aftercd=0 ;;
    '|'|'|&') [ "$aftercd" -eq 0 ] || lost=1; aftercd=0 ;;
    *) [ "$seencd" -eq 0 ] || lost=1; aftercd=0 ;;
  esac
  case $prog in
    cd) enter_cd; return ;;
  esac
  deploy
  case $prog in
    git|gh) ;;
    *) return ;;
  esac
  # A value where the subcommand goes can be a delivery. What follows gh api is
  # its endpoint, not a subcommand.
  # shellcheck disable=SC2086 # one argument a line; globbing is off.
  set -- $args
  if [ "$prog" = git ]; then
    git_words "$@"
    case $vague_git$verb in 1*"$val"*) stop 'the hook cannot tell which git command this runs' ;; esac
  else
    gh_words "$@"
    [ "$group" != api ] || verb=
    case $vague_gh$group$nl$verb in 1*"$val"*) stop 'the hook cannot tell which gh command this runs' ;; esac
  fi
  # What was changed before this command, or anywhere when the order is not
  # known.
  changes
  if [ "$level" -ne 0 ] || [ "$unordered" -eq 1 ] || [ "$compound" -eq 1 ]; then
    switches=$any_switches; configures=$any_configures
  else
    switches=$seen_switches; configures=$seen_configures
  fi
  [ "$does_switch" -eq 0 ] || seen_switches=1
  [ "$does_configure" -eq 0 ] || seen_configures=1
  # shellcheck disable=SC2086 # one argument a line; globbing is off.
  set -- $args
  if [ "$prog" = git ]; then
    git_words "$@"
    [ "$verb" = push ] || return 0
    action=push
  else
    gh_words "$@"
    case "$group $verb" in 'pr create'|'pr new') action=create ;; 'pr merge') action=merge ;; *) return 0 ;; esac
  fi
  judged=1
  [ "$environment" -eq 0 ] || stop 'this command sets variables that change what git or gh reach'
  # A cd makes the folder unknown for a command read apart from the rest, and
  # for one of a command with if, a loop, or braces.
  if [ "$hascd" -eq 1 ] && { [ "$level" -ne 0 ] || [ "$compound" -eq 1 ]; }; then lost=1; fi
  [ "$badcd" -eq 0 ] && [ "$lost" -eq 0 ] || stop 'the hook cannot tell which folder this runs in'
  [ "$away" -eq 0 ] || [ "$level" -eq 0 ] || stop 'the hook cannot tell which machine this runs on'
  if wrapped || { [ "$level" -ne 0 ] && [ "$wrapped_shell" -eq 1 ]; }; then
    stop 'the hook cannot tell what a command run through xargs, sudo, or env with options reaches'
  fi
  [ "$elsewhere" -eq 0 ] && [ "$odd" -eq 0 ] ||
    stop 'the command names another repository, or has an option the hook does not know'
  here=$dir
  if [ "$prog" = git ]; then
    [ "$cflag" -eq 0 ] || stop 'git -c can change what this push reaches'
    for d in $dirs; do
      resolve "$here" "${d#A}" || stop 'the hook cannot tell which folder this runs in'
      here=$r
    done
  fi
  root=$(git -C "$here" rev-parse --show-toplevel 2>/dev/null) || stop 'the hook cannot tell which repository this runs in'
  declared "$root" ||
    stop 'the lines Base branch: and Production: of docs/playbook/technology.md are missing or not readable, so push, pull requests, and merges are the owner'"'"'s decisions'
  if [ "$action" != create ]; then
    [ "$configures" -eq 0 ] || stop 'the same command changes the configuration, a tag, or the pull request it delivers, or runs a git or gh command the hook does not know'
    case $command in *technology.md*) stop 'the same command names technology.md, which says what reaches production' ;; esac
  fi
  # shellcheck disable=SC2086 # one argument a line; globbing is off.
  set -- $left
  "judge_$action" "$@"
}

# read_lines <root>: prints what the lines Base branch: and Production: of the
# project say, one item a line: "production <branch>", "command <words>", and
# "base <branch>" when that line can be read. Fails when Production: cannot be
# read: a command counts without a base, a delivery does not.
read_lines() {
  [ -f "$1/docs/playbook/technology.md" ] || return 1
  awk -v q="'" '
    function value(line,    v) {
      v = line; sub(/^[^:]*:/, "", v); gsub(/\r/, "", v); gsub(/^[ \t]+|[ \t]+$/, "", v)
      sub(/[ \t]*\.$/, "", v)
      sub(/[ \t]*\([A-Za-z0-9_.-]+-[0-9]+(, *[A-Za-z0-9_.-]+-[0-9]+)*\)$/, "", v)
      return v
    }
    function branch(name) { return name != "" && name != "Open" && name != "none" && name !~ /[][ \t`*?{}~^:\\(),$]/ }
    /^Base branch:/ { bases++; base = value($0) }
    /^Production:/ { prods++; prod = value($0) }
    END {
      if (prods != 1) exit 1
      while (prod != "none") {
        if (!match(prod, /^(branch|command) `[^`]+`/)) exit 1
        item = substr(prod, 1, RLENGTH); prod = substr(prod, RLENGTH + 1)
        if (item ~ /^branch /) {
          name = substr(item, 9, length(item) - 9)
          if (!branch(name)) exit 1
          print "production " name
        } else {
          # only plain words: what a shell would act on cannot be compared
          name = substr(item, 10, length(item) - 10)
          if (name ~ /^[ \t]*$/ || name ~ /[$;&|<>()"\\]/ || index(name, q)) exit 1
          print "command " name
        }
        if (prod == "") break
        if (!match(prod, /^[ \t]*,[ \t]*/)) exit 1
        prod = substr(prod, RLENGTH + 1)
      }
      if (base ~ /^`.*`$/) base = substr(base, 2, length(base) - 2)
      if (bases == 1 && branch(base)) print "base " base
    }' "$1/docs/playbook/technology.md" 2>/dev/null
}

# declared <root>: reads the lines Base branch: and Production: of the project
# into base and production (one branch a line); fails when one cannot be read.
declared() {
  lines=$(read_lines "$1") || return 1
  base=; production=
  for l in $lines; do
    case $l in
      'base '*) base=${l#base } ;;
      'production '*) production=$production${l#production }$nl ;;
    esac
  done
  [ -n "$base" ] || return 1
  # A branch written as a ref would never match what a command reaches.
  remotes=$(git -C "$1" remote 2>/dev/null)
  for b in $base$nl$production; do
    case $b in refs/*|heads/*|remotes/*) return 1 ;; esac
    for r in $remotes; do
      case $b in "$r"/*) return 1 ;; esac
    done
  done
}

# is_production <branch>
is_production() {
  case $nl$production in *$nl"$1"$nl*) return 0 ;; esac
  return 1
}

judge_create() {
  for a in "$@"; do
    case ${a#A} in
      *' '*) ;;
      -R*|--repo|--repo=*|-[A-Za-z]*R*) stop 'gh pr create names another repository' ;;
    esac
  done
  created=1
}

judge_merge() {
  target=; targets=0; delete=0
  while [ $# -gt 0 ]; do
    a=${1#A}
    case $a in
      --delete-branch) delete=1 ;;
      --merge|--rebase|--squash|--auto|--disable-auto|--admin) ;;
      --body|--body-file|--subject|--match-head-commit|--author-email) [ $# -gt 1 ] && shift ;;
      --body=*|--body-file=*|--subject=*|--match-head-commit=*|--author-email=*) ;;
      -R*|--repo|--repo=*) stop 'gh pr merge names another repository' ;;
      --*) stop "the hook does not know this option of gh pr merge: $a" ;;
      -?*)
        flags=${a#-}
        while [ -n "$flags" ]; do
          c=${flags%"${flags#?}"}; flags=${flags#?}
          case $c in
            m|r|s) ;;
            d) delete=1 ;;
            b|F|t|A) if [ -z "$flags" ] && [ $# -gt 1 ]; then shift; fi; flags= ;;
            *) stop "the hook does not know this option of gh pr merge: $a" ;;
          esac
        done ;;
      *) target=$a; targets=$((targets + 1)) ;;
    esac
    shift
  done
  [ "$targets" -le 1 ] || stop 'the hook cannot tell which pull request this merges'
  case $target in
    *"$val"*|*://*) stop 'the hook cannot tell which pull request this merges' ;;
    '') [ "$switches" -eq 0 ] && [ "$switched" -eq 0 ] || stop 'the same command changes the branch before this merge' ;;
  esac
  [ "$created" -eq 0 ] || stop 'the same command opens a pull request before this merge'
  if [ "$opens" -eq 1 ] && { [ "$level$opens_apart" != 00 ] || [ "$unordered" -eq 1 ] || [ "$compound" -eq 1 ]; }; then
    stop 'the same command opens a pull request, maybe before this merge'
  fi
  # GitHub moves the base of a pull request whose base branch is deleted.
  [ "$deleted" -eq 0 ] || stop 'the same command deletes a branch before this merge, which can move its base'
  merged=1
  into=$(pr_field baseRefName) && [ -n "$into" ] || stop 'gh could not say which branch this merge reaches'
  ! is_production "$into" || stop "this merge reaches production (branch $into)"
  if [ "$delete" -eq 1 ]; then
    head=$(pr_field headRefName) && [ -n "$head" ] || stop 'gh could not say which branch this merge deletes'
    if [ "$head" = "$base" ] || is_production "$head"; then stop "this merge deletes the branch $head"; fi
    # gh leaves the branch merged: what follows may run on another one.
    switched=1; deleted=1
  fi
}

# pr_field <name>: a field of the pull request $target names, from gh.
pr_field() {
  (cd "$here" && GH_PROMPT_DISABLED=1 gh pr view ${target:+"$target"} --json "$1" --jq ".$1" </dev/null 2>/dev/null)
}

git_in() { git -C "$root" "$@" 2>/dev/null; }

# unset_or <values> <git config arguments>: whether the setting is missing or
# has one of the values, written as "|a|b|".
unset_or() {
  allowed=$1; shift
  value=$(git_in config "$@"); status=$?
  [ "$status" -eq 1 ] && return 0
  [ "$status" -eq 0 ] || return 1
  case $allowed in *"|$value|"*) return 0 ;; esac
  return 1
}

# current_branch: the branch checked out, which the command must not change.
current_branch() {
  [ "$switches" -eq 0 ] && [ "$switched" -eq 0 ] || stop 'the same command changes the branch before this push'
  current=$(git -C "$here" symbolic-ref -q HEAD 2>/dev/null) || stop 'the hook cannot tell which branch this pushes: HEAD is detached'
  current=${current#refs/heads/}
}

# plain <name>: asks when the name is not one of a branch.
plain() {
  case $1 in refs/heads/*) name=${1#refs/heads/} ;; heads/*) name=${1#heads/} ;; *) name=$1 ;; esac
  case $name in
    ''|-*|+*|refs/*|tags/*|remotes/*|*"$val"*|*[\ \*\?\[\]\{\}\~^\$:\\]*)
      stop "the hook cannot tell that $name is a branch" ;;
  esac
  ! git_in show-ref -q --verify "refs/tags/$name" || stop "$name is a tag, and tags publish"
}

judge_push() {
  remote=; specs=; delete=0; options=1
  while [ $# -gt 0 ]; do
    a=${1#A}
    case $a in *"$val"*) stop 'the hook cannot tell what this push reaches: it takes a value from a variable or a substitution' ;; esac
    if [ "$options" -eq 1 ]; then
      case $a in
        --) options=0; shift; continue ;;
        --delete) delete=1; shift; continue ;;
        --push-option) [ $# -gt 1 ] && shift; shift; continue ;;
        --set-upstream|--quiet|--verbose|--dry-run|--porcelain|--progress|--no-progress|--no-verify|--verify|--atomic|--no-atomic|--thin|--no-thin|--ipv4|--ipv6|--signed|--no-signed|--signed=*|--no-tags|--no-follow-tags|--recurse-submodules=check|--recurse-submodules=no|--push-option=*)
          shift; continue ;;
        --*) stop "this push has an option that forces, pushes tags or many branches, or that the hook does not know: $a" ;;
        -?*)
          flags=${a#-}
          while [ -n "$flags" ]; do
            c=${flags%"${flags#?}"}; flags=${flags#?}
            case $c in
              u|q|v|n|4|6) ;;
              d) delete=1 ;;
              o) if [ -z "$flags" ] && [ $# -gt 1 ]; then shift; fi; flags= ;;
              *) stop "this push forces, or has an option that the hook does not know: $a" ;;
            esac
          done
          shift; continue ;;
      esac
    fi
    if [ -z "$remote" ]; then remote=$a; else specs=$specs$a$nl; fi
    shift
  done
  current=
  if [ -z "$remote" ]; then
    current_branch
    remote=$(git_in config "branch.$current.pushRemote") || remote=$(git_in config remote.pushDefault) ||
      remote=$(git_in config "branch.$current.remote") || remote=origin
  fi
  case $nl$(git_in remote)$nl in
    *$nl"$remote"$nl*) ;;
    *) stop "$remote is not a configured remote" ;;
  esac
  # A declared git push names a remote that deploys what it receives, whatever
  # the refspec and the options.
  [ "$here" = "$loaded" ] || load "$here"
  for e in $decl; do
    entry_of "$e"
    named_words=; previous=
    for w in $dwords; do
      case $previous$nl$w in "-C$nl"*|*"$nl"-*) ;; *) named_words=$named_words$w$nl ;; esac
      previous=$w
    done
    case $dprog$nl$named_words in "git${nl}push$nl$remote$nl"*) stop "this command reaches production (command $raw)" ;; esac
  done
  { unset_or '' --get-all "remote.$remote.push" && unset_or '|false|' --bool --get "remote.$remote.mirror" &&
    unset_or '|simple|current|' --get push.default && unset_or '|false|' --bool --get push.followTags &&
    unset_or '|check|no|' --get push.recurseSubmodules && unset_or '|false|' --bool --get submodule.recurse; } ||
    stop 'the git configuration changes what this push sends'
  if [ -z "$specs" ]; then
    [ "$delete" -eq 0 ] || stop 'the hook cannot tell what this push deletes'
    [ -n "$current" ] || current_branch
    specs=$current$nl
  fi
  for spec in $specs; do
    case $spec in
      +*) stop 'this push forces' ;;
      tag) stop 'this push sends a tag, and tags publish' ;;
      :) stop 'this push sends every matching branch' ;;
      :*) delete_branch "${spec#:}" ;;
      *:*)
        [ "$delete" -eq 0 ] || stop 'the hook cannot tell what this push deletes'
        src=${spec%%:*}; dst=${spec#*:}
        case $src in refs/tags/*|tags/*) stop 'this push sends a tag, and tags publish' ;; esac
        ! git_in show-ref -q --verify "refs/tags/$src" || stop "$src is a tag, and tags publish"
        case $dst in HEAD|@) stop 'the hook cannot tell which branch HEAD of the remote is' ;; esac
        push_to "$dst" ;;
      *)
        if [ "$delete" -eq 1 ]; then
          delete_branch "$spec"
        else
          case $spec in HEAD|@) [ -n "$current" ] || current_branch; spec=$current ;; esac
          push_to "$spec"
        fi ;;
    esac
  done
}

push_to() {
  plain "$1"
  ! is_production "$name" || stop "this push reaches production (branch $name)"
  pushed=$pushed$name$nl
  [ "$level" -eq 0 ] || apart=1
}

# delete_branch <name>: passes only for a branch whose last commit on the remote
# is in the base, or is the last commit of a pull request merged into the base:
# one merged into another branch can hold work the base never got (git-flow-13).
delete_branch() {
  case $1 in HEAD|@) stop 'the hook cannot tell what this push deletes' ;; esac
  plain "$1"
  if [ "$name" = "$base" ] || is_production "$name"; then stop "this push deletes the branch $name, the base or a production one"; fi
  case $nl$pushed in *$nl"$name"$nl*) stop "the same command pushes $name before deleting it" ;; esac
  if [ "$merged" -eq 1 ] && { [ "$level" -ne 0 ] || [ "$unordered" -eq 1 ] || [ "$compound" -eq 1 ]; }; then
    stop 'the same command deletes a branch and merges, in an order the hook cannot tell'
  fi
  deleted=1
  gone=$gone$name$nl
  [ "$level" -eq 0 ] || apart=1
  unmerged="this push deletes the branch $name, and the hook cannot confirm that it is merged"
  [ "$(git_in remote get-url --all "$remote")" = "$(git_in remote get-url --push --all "$remote")" ] || stop "$unmerged"
  tip=$(GIT_TERMINAL_PROMPT=0 git -C "$root" ls-remote "$remote" "refs/heads/$name" </dev/null 2>/dev/null) || stop "$unmerged"
  commit=
  for l in $tip; do
    case $l in *"	refs/heads/$name") commit=${l%%	*} ;; esac
  done
  [ -n "$commit" ] || stop "$unmerged"
  git_in merge-base --is-ancestor "$commit" "refs/remotes/$remote/$base" && return
  heads=$(cd "$here" && GH_PROMPT_DISABLED=1 gh pr list --state merged --base "$base" --head "$name" --json headRefOid --jq '.[].headRefOid' </dev/null 2>/dev/null) ||
    stop "$unmerged"
  case $nl$heads$nl in *$nl"$commit"$nl*) ;; *) stop "$unmerged" ;; esac
}

# The commands the project declares (git-flow-3).

# holds <word>: whether the text of the command holds the word.
holds() {
  case $bare in *"$1"*) return 0 ;; esac
  return 1
}

# add_word <word>: adds it to words in the form both sides are compared in:
# without a leading ./ or a final /, and --name=value as two.
add_word() {
  w=${1#./}
  case $w in --*=*) words=$words${w%%=*}$nl; w=${w#*=}; w=${w#./} ;; esac
  case $w in ?*/) w=${w%/} ;; esac
  [ -z "$w" ] || words=$words$w$nl
}

# load <folder>: sets decl to the commands declared by the project of the folder,
# one a line: its words, its program, and its other words, split by \037. They
# are read as the command is, so a wrapper or an assignment at the start is
# dropped on both sides.
load() {
  loaded=$1; decl=
  top=$(git -C "$1" rev-parse --show-toplevel 2>/dev/null) || return 0
  said=$(read_lines "$top") || return 0
  for l in $said; do
    case $l in 'command '*) ;; *) continue ;; esac
    raw=${l#command }; dprog=; words=
    for i in $(command=$raw; commands); do
      case $i in
        C*) dprog=${i#C} ;;
        A*) add_word "${i#A}" ;;
        P*) ;;
        *) break ;;
      esac
    done
    [ -n "$dprog" ] || continue
    entry=$raw$us$dprog
    for w in $words; do entry=$entry$us$w; done
    decl=$decl$entry$nl
  done
}

# entry_of <entry>: sets raw, dprog, and dwords from a line of decl.
entry_of() {
  IFS=$us
  # shellcheck disable=SC2086 # split at \037; globbing is off.
  set -- $1
  IFS=$nl
  raw=$1; dprog=$2; shift 2
  dwords=
  for w in "$@"; do dwords=$dwords$w$nl; done
}

# load_every: sets every to the commands declared in the session's project and in
# each folder the command names, for when the folder cannot be told. They are read
# once: a loop can hold many commands, and survey has found every folder.
load_every() {
  [ -z "$everyread" ] || return 0
  everyread=1; every=
  for f in $session$nl$folders; do load "$f"; every=$every$decl; done
}

# may <words>
may() { stop "the hook cannot tell that this command does not run $1, which reaches production"; }

# may_name <entries>: asks when the text holds the program of one of them.
may_name() {
  for e in $1; do
    entry_of "$e"
    ! holds "$dprog" || may "$raw"
  done
}

# fits <word with a value> <word>: whether the word can be the one with a value
# the hook cannot read, which stands for anything from there on: the reader
# keeps the name of a variable after \002, so what follows it cannot be told
# from the value.
fits() {
  # Assigned first: bash matches nothing when the quoted expansion in the
  # pattern itself is empty.
  start=${1%%"$val"*}
  case $2 in "$start"*) return 0 ;; esac
  return 1
}

# matches: whether the command just read, its arguments in words, can run the
# declared one in raw, dprog, and dwords; sure is 0 when only a value the hook
# cannot read makes it so.
matches() {
  sure=1
  case $prog in
    "$dprog") ;;
    *"$val"*) holds "$dprog" || return 1; sure=0 ;;
    *) return 1 ;;
  esac
  missing=
  for d in $dwords; do
    case $nl$words in *"$nl$d$nl"*) ;; *) missing=$missing$d$nl ;; esac
  done
  [ -n "$missing" ] || return 0
  # A value can stand for many words, up to a literal word that is not declared,
  # such as "commit": that one is the subcommand, and what follows is its own. A
  # value right after an option, such as -C "$d", waits in held: when that word
  # comes next, the value was the option's.
  any=; held=; previous=
  for v in $words; do
    case $v in
      *"$val"*) case $previous in -*) held=$held$v$nl ;; *) any=$any$v$nl ;; esac ;;
      -*|*=*) ;;
      *) case $nl$dwords in *"$nl$v$nl"*) ;; *) held=; break ;; esac ;;
    esac
    previous=$v
  done
  sure=0
  for d in $missing; do
    covered=0
    for v in $any$held; do ! fits "$v" "$d" || covered=1; done
    [ "$covered" -eq 1 ] || return 1
  done
}

# deploy: asks when the command just read runs a declared command, of the project
# of the folder it runs in.
deploy() {
  [ -n "$prog" ] || return 0
  unknown=0
  [ "$lost$badcd" = 00 ] || unknown=1
  if [ "$hascd" -eq 1 ] && { [ "$level" -ne 0 ] || [ "$compound" -eq 1 ] || [ "$environment" -eq 1 ]; }; then unknown=1; fi
  # sudo and env can change the folder by an option.
  case $nl$pre in *${nl}Psudo$nl*P-*|*${nl}Penv$nl*P-*) unknown=1 ;; esac
  if [ "$level" -ne 0 ] && [ "$wrapped_shell" -eq 1 ]; then unknown=1; fi
  here=$dir; previous=; words=; moved=0
  for a in $args; do
    if [ "$previous" = A-C ]; then
      moved=1
      if resolve "$here" "${a#A}"; then here=$r; else unknown=1; fi
    fi
    previous=$a
    add_word "${a#A}"
  done
  # What xargs takes from its input is one value the hook cannot read.
  case $nl$pre in *${nl}Pxargs$nl*) words=$words$val$nl ;; esac
  given=$words
  if [ "$unknown" -eq 1 ]; then
    load_every; candidates=$every
  else
    # A declared command can hold the -C itself, as "make -C ../infra deploy":
    # it is one of the folder the command starts from.
    own=
    if [ "$moved" -eq 1 ]; then
      load "$dir"
      for e in $decl; do
        entry_of "$e"
        case $nl$dwords in *"${nl}-C$nl"*) own=$own$e$nl ;; esac
      done
    fi
    [ "$here" = "$loaded" ] || load "$here"
    candidates=$decl$own
  fi
  words=$given; maybe=
  for e in $candidates; do
    entry_of "$e"
    matches || continue
    [ "$sure$unknown" != 10 ] || stop "this command reaches production (command $raw)"
    maybe=$raw
  done
  [ -z "$maybe" ] || may "$maybe"
}

# note_folder <path>: keeps the folder a cd or a -C names, as read from the one
# before it and from the session's.
note_folder() {
  path=$1
  # The home folder, written as ~ or $HOME (\002HOME), can be a project too.
  # shellcheck disable=SC2088 # the tilde is text of the command, not yet expanded.
  case $path in
    '~'|'~/'*) path=$HOME${path#'~'} ;;
    "${val}HOME"|"${val}HOME/"*) path=$HOME${path#"${val}HOME"} ;;
    "${val}{HOME}"|"${val}{HOME}/"*) path=$HOME${path#"${val}{HOME}"} ;;
  esac
  ! resolve "$session" "$path" || folders=$folders$r$nl
  if resolve "$named" "$path"; then named=$r; folders=$folders$r$nl; fi
}

# Releases and gh api, and the pushes the hook does not read: asked whatever the
# project declares.
found=1
# The hook runs for every Bash command and each search runs the reader, so a form
# is searched only when the text holds its program and then its word, quotes,
# backslashes, and newlines aside.
bare=$(printf '%s' "$command" | tr -d "\\\\\"'\n")
set --
case $bare in *gh*release*)
  set -- 'gh release create' 'gh release edit' 'gh release delete' 'gh release delete-asset' 'gh release upload'
  case $bare in *new*) set -- "$@" 'gh release new' ;; esac ;;
esac
case $bare in *git*push*) case $bare in *subtree*) set -- "$@" 'git subtree push' ;; esac ;; esac
case $bare in *git*send-pack*) set -- "$@" 'git send-pack' ;; esac
for words in "$@"; do
  # shellcheck disable=SC2086 # the words are separate arguments.
  has $words
  found=$?
  [ "$found" -eq 1 ] || break
done
api=0
case $bare in *gh*api*) api=1 ;; esac
if [ "$found$api" = 11 ]; then
  args=$(argsof gh api)
  found=$?
  if [ "$found" -eq 0 ]; then
    if printf '%s\n' "$args" | gh_api_delivers; then found=0; else found=1; fi
  fi
fi
[ "$found" -eq 0 ] && ask "$default_reason"
[ "$found" -eq 1 ] || ask "$unread_reason"
# A pull request closed with its branch deleted was not merged: the branch can
# hold work that is nowhere else, whatever the project declares.
case $bare in *gh*pr*close*-*d*)
  args=$(argsof gh pr close)
  found=$?
  [ "$found" -le 1 ] || ask "$unread_reason"
  if [ "$found" -eq 0 ] && printf '%s\n' "$args" | close_deletes; then
    stop 'this command closes a pull request and deletes its branch, which can hold work not merged'
  fi ;;
esac

found=1
set --
case $bare in *git*push*) set -- 'git push' ;; esac
case $bare in *gh*pr*)
  set -- "$@" 'gh pr create' 'gh pr merge'
  case $bare in *new*) set -- "$@" 'gh pr new' ;; esac ;;
esac
for words in "$@"; do
  # shellcheck disable=SC2086 # the words are separate arguments.
  has $words
  found=$?
  [ "$found" -eq 1 ] || break
done
[ "$found" -le 1 ] || ask "$unread_reason"
delivery=$((1 - found))
# A value where a subcommand goes, as in "git $a origin", hides a delivery from
# those searches, so the list is read for it too.
vague_git=0; vague_gh=0
case $command in
  *'$'*|*'`'*)
    # In any order: the word can be in the list of a loop before the program.
    case $bare in *git*) case $bare in *push*|*send-pack*) vague_git=1 ;; esac ;; esac
    case $bare in *gh*) case $bare in *pr*|*release*|*api*) vague_gh=1 ;; esac ;; esac ;;
esac

session=$(project_dir)
# From here the words are split at newlines only, and never as patterns of files.
set -f
IFS=$nl
folders=; named=$session; loaded=; everyread=
# The command is read for a deploy only when its text holds the program of a
# command the session's project declares, or can lead to another project.
deploys=0
case $bare in
  *cd*|*pushd*|*-C*) deploys=1 ;;
  *)
    load "$session"
    for e in $decl; do
      entry_of "$e"
      ! holds "$dprog" || deploys=1
    done ;;
esac
[ "$delivery$deploys$vague_git$vague_gh" != 0000 ] || exit 0

list=$(commands) || ask "$unread_reason"
opens=0; opens_apart=0; compound=0; environment=0; hascd=0; badcd=0; away=0; wrapped_shell=0; unordered=0; any_switches=0; any_configures=0
# A function written with parentheses, such as "f() (git push)".
case $nl$list$nl in *"${nl}D($nl"'D)'$nl*) compound=1 ;; esac
walk survey
# A command that cannot be read to its end.
case $nl$list$nl in
  *${nl}X$nl*|*${nl}R$nl*)
    load_every; may_name "$every"
    if [ "$delivery" -eq 1 ]; then
      case $nl$list$nl in *${nl}X$nl*) ask "$unread_reason" ;; esac
      stop 'the hook cannot read a command with a process substitution to its end'
    fi
    [ "$vague_git$vague_gh" != 00 ] || exit 0 ;;
esac
dir=$session
apart=0; gone=
lost=0; weak=0; aftercd=0; seencd=0; switched=0; created=0; judged=0; pushed=; merged=0; deleted=0; seen_switches=0; seen_configures=0
walk judge
# walk reads a substitution last, so a push written before a deletion can be
# judged after it.
if [ "$apart" -eq 1 ] || [ "$unordered" -eq 1 ] || [ "$compound" -eq 1 ]; then
  for b in $gone; do
    case $nl$pushed in *$nl"$b"$nl*) stop "the same command pushes and deletes $b, in an order the hook cannot tell" ;; esac
  done
fi
# A delivery that was found and not judged is one the hook cannot read.
[ "$delivery" -eq 0 ] || [ "$judged" -eq 1 ] || ask "$default_reason"
exit 0
