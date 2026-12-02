#!/usr/bin/env bash
# Installed by yrProject v0.10.2 (https://github.com/y-rosenthal/yrProject): the templates and
# the tool that give a project one base for AI-assisted work (rules for AI agents, skills, hooks, GitHub issues
# for work to do later, project docs). This file belongs to the tool: do not edit it by hand, and do not change
# it without the tool. "yrProject.sh update" replaces it with each new version (if you change it, update leaves
# it alone, and it gets no newer versions); "yrProject.sh remove" removes it.
# This repository uses yrProject. What yrProject is, which files come from it and which belong to this repository:
# .yrProject/README.md. The yrProject version and the installed parts, with bash and git only:
#   bash .claude/skills/yrProject/scripts/yrProject-notice.sh facts
#
# yrUpdateDocsSkillsRulesEtc.sh - the hooks of the yrUpdateDocsSkillsRulesEtc skill: the agent updates the
# project's docs, skills and rules before a push and before the user leaves a chat (see SKILL.md). The review is
# recorded as the marker file docs-reviewed in .git/ (never committed).
#
# Which files need the review (v0.10.0 on): only the files that a push sends. A push needs the review when one
# of the files changed by the commits that it sends (the commits that no remote has yet) changed after the
# marker (its modification time is newer), or when no review was recorded yet. A file that is not in the
# working tree (a commit deleted it, or the push sends another branch than the current one) counts when the
# newest pushed commit that changes it was made after the review. So a push that sends no new commits (deleting
# a branch, a tag of a pushed commit, a branch that is already pushed) goes through. The paths of the optional
# file .yrUpdateDocsSkillsRulesEtc-ignore at the top of the repository (the project owns it; the same syntax as
# .gitignore, for example "projects/") never need the review.
#
# Usage: bash yrUpdateDocsSkillsRulesEtc.sh COMMAND
#   check          for the PreToolUse hook on Bash: reads the hook's JSON on stdin. If the command runs "git push"
#                  and a file that the push sends needs the review (above), prints why on stderr and exits 2
#                  (Claude Code then refuses the command and shows the agent the reason). Otherwise prints
#                  nothing and exits 0. The pushed commits are those of the branches or tags that the command
#                  names (--all: every branch; --tags: every tag), else of the current branch; -d, --delete and
#                  :BRANCH delete a branch, and send nothing
#   done           record the review now (touch the marker). The skill runs it after its edits
#   status         "current" (exit 0), or "files changed since the docs, skills and rules were last updated" and
#                  the first such file (exit 1): a file of the commits that no remote has yet, or a file with
#                  uncommitted changes (what the next push could send)
#   session-start  JSON for the SessionStart hook, when status is not current: a line for the user, and for
#                  the agent the chat to read: the transcript (in the folder of the current transcript, from the
#                  hook's JSON) that holds one of the last five commit hashes, or else the newest other one.
#                  Prints nothing when the review is current
#   -h, --help     show this help and stop
#
# Only bash and git are needed, so this also works in Git Bash on Windows. Outside a git repository, every
# command prints nothing and exits 0 (there is nothing to track).

set -uo pipefail
case "${1:-}" in -h|--help) sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0 ;; esac

SKILL=".claude/skills/yrUpdateDocsSkillsRulesEtc/SKILL.md"
NAME="yrUpdateDocsSkillsRulesEtc"
cmd="${1:-status}"
input=""
case "$cmd" in check|session-start) input="$(cat)" ;; esac

here="$(cd "$(dirname "$0")" && pwd)"
root="${CLAUDE_PROJECT_DIR:-}"
[ -n "$root" ] && [ -d "$root" ] || root="$(git -C "$here" rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root" || exit 0
gitdir="$(git rev-parse --git-dir 2>/dev/null)" || exit 0
marker="$gitdir/docs-reviewed"
ignore_file="$root/.yrUpdateDocsSkillsRulesEtc-ignore"

json_str() { printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g')"; }
field() { printf '%s' "$input" | sed -n "s/.*\"$1\": *\"\([^\"]*\)\".*/\1/p" | head -n 1; }

# The first file that git does not ignore and that changed after the marker; nothing if the review is current.
# The paths on stdin (one per line) without those of .yrUpdateDocsSkillsRulesEtc-ignore (git's own matching).
without_ignored() {
  local all
  all="$(sed '/^$/d' | sort -u)"
  [ -n "$all" ] || return 0
  if [ -f "$ignore_file" ]; then
    printf '%s\n' "$all" | grep -vxF -f <(printf '%s\n' "$all" |
      git -c core.excludesFile="$ignore_file" check-ignore --no-index --stdin 2>/dev/null)
  else
    printf '%s\n' "$all"
  fi
}

# The time of the marker, in seconds (GNU date: Linux, Git Bash; stat -f on macOS).
marker_time() { date -r "$marker" +%s 2>/dev/null || stat -f %m "$marker" 2>/dev/null || echo 0; }

# The first of the paths on stdin that changed after the review (or the first one, if no review was recorded).
# A path in the working tree: its modification time. A path that is not there: the time of the newest commit of
# REFS (the arguments; default HEAD) that no remote has and that changes it; none: not counted.
first_changed() {
  local f ct mt
  [ ! -f "$marker" ] || mt="$(marker_time)"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if [ ! -f "$marker" ]; then echo "$f (no review recorded yet)"; return; fi
    if [ -e "$f" ]; then
      if [ "$f" -nt "$marker" ]; then echo "$f"; return; fi
    else
      ct="$(git log -1 --format=%ct "${@:-HEAD}" --not --remotes -- "$f" 2>/dev/null)"
      if [ -n "$ct" ] && [ "$ct" -gt "$mt" ]; then echo "$f"; return; fi
    fi
  done
}

# The files of the commits of REFS (default: the current branch) that no remote has yet.
unpushed_files() {
  git log --format= --name-only "${@:-HEAD}" --not --remotes 2>/dev/null
}

# What the next push could send: the files of the unpushed commits and the files with uncommitted changes.
changed_since() {
  { unpushed_files; git diff --name-only HEAD 2>/dev/null; git ls-files -o --exclude-standard; } |
    without_ignored | first_changed
}

# The file of one "git push ..." (its arguments in $1) that needs the review, or nothing.
push_needs_review() {
  local args=" $1 " w b refs=()
  case "$args" in *" -d "*|*" --delete "*|*" :"*) return 0 ;; esac      # deleting a branch sends nothing
  for w in $1; do
    case "$w" in
      --all|--mirror|--branches) refs+=(--branches) ;;
      --tags) refs+=(--tags) ;;
      -*) ;;
      *) b="${w#+}"; b="${b%%:*}"
         if git show-ref -q --verify "refs/heads/$b" || git show-ref -q --verify "refs/tags/$b"; then refs+=("$b"); fi ;;
    esac
  done
  [ "${#refs[@]}" -gt 0 ] || refs=(HEAD)
  unpushed_files "${refs[@]}" | without_ignored | first_changed "${refs[@]}"
}

case "$cmd" in
  status)
    f="$(changed_since)"
    if [ -z "$f" ]; then echo "current: no file changed since the docs, skills and rules were last updated"; exit 0; fi
    echo "files changed since the docs, skills and rules were last updated: $f ..."; exit 1 ;;

  done)
    touch "$marker" && echo "recorded: the docs, skills and rules were reviewed now ($marker)" ;;

  check)
    pushes="$(printf '%s' "$input" | grep -Eo 'git[[:space:]]+push([^;&|"\\]|\\[^"n])*' | sed -E 's/^git[[:space:]]+push//')"
    [ -n "$pushes" ] || printf '%s' "$input" | grep -Eq 'git[[:space:]]+push' || exit 0
    f=""
    while IFS= read -r args; do
      f="$(push_needs_review "$args")"
      [ -z "$f" ] || break
    done <<< "$pushes"
    [ -n "$f" ] || exit 0
    echo "yrProject: $f is in this push and changed after the docs, skills and rules were last updated. Follow the $NAME skill ($SKILL) first, then push again. If the user said to skip the review: bash .claude/skills/yrUpdateDocsSkillsRulesEtc/scripts/yrUpdateDocsSkillsRulesEtc.sh done, then push." >&2
    exit 2 ;;

  session-start)
    [ -n "$(changed_since)" ] || exit 0
    tp="$(field transcript_path)"
    file=""; hash=""
    if [ -n "$tp" ] && [ -d "$(dirname "$tp")" ]; then
      for h in $(git log -5 --format=%h 2>/dev/null); do
        f="$(grep -ls -- "$h" "$(dirname "$tp")"/*.jsonl 2>/dev/null | grep -vF "$tp" | head -n 1)"
        [ -n "$f" ] && { file="$f"; hash="$h"; break; }
      done
    fi
    if [ -n "$file" ]; then
      where="The chat that made commit $hash is $file: /resume brings it back, or read the lines whose \"type\" is \"user\" or \"assistant\" (the text is in message.content)."
      user_msg="yrProject: files changed since the docs, skills and rules were last updated. Say \"update the docs\"; the chat that made commit $hash can be brought back with /resume."
    else
      where="No saved chat holds one of the last five commit hashes (the commits were quiet, or made outside Claude); /resume lists the recent chats."
      user_msg="yrProject: files changed since the docs, skills and rules were last updated. Say \"update the docs\"."
    fi
    context="DOCS: files changed since the docs, skills and rules were last updated (the $NAME skill, $SKILL). In your FIRST reply, offer the review in one short line, unless the user is already asking for it. $where Then follow the skill."
    printf '{"systemMessage": %s, "hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": %s}}\n' \
      "$(json_str "$user_msg")" "$(json_str "$context")" ;;

  *) echo "usage: bash $NAME.sh {check|done|status|session-start|--help}" >&2; exit 2 ;;
esac
