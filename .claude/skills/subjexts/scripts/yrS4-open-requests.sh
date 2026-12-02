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
# yrS4-open-requests.sh: tell which requests from other repositories of the subjexts system wait for this
# repository. The yrS4 repository keeps the list of the requests between repositories that are not answered yet,
# in its file system/open-requests.yml. A Claude Code session that is not running receives no message, so that
# file is where a request waits. This script reads the file. It never changes it, and this repository carries no
# copy of it.
#
# Usage: bash .claude/skills/subjexts/scripts/yrS4-open-requests.sh [-h|--help] [list|session-start] [--repo NAME]
#
#   list           (the default) Print the open requests for this repository, one numbered item each, or the line
#                  "no open requests for NAME". Exit 1 with a clear message when the yrS4 repository or its file
#                  is not on this computer.
#   session-start  For the SessionStart hook of Claude Code: JSON with the count for the user, and the requests
#                  for the agent. It prints nothing when no open request is for this repository, when yrS4 is not
#                  on this computer, or when the file is not there. It always exits 0.
#   --repo NAME    The name of this repository in the list (default: the name of the project folder). The
#                  comparison ignores upper and lower case.
#   -h, --help     Print this help and stop.
#
# A request counts when its "to:" is this repository and its "status:" is open. Where yrS4 is: as yrS4-skill.sh
# finds it ($YRS4_DIR if set; else the Dropbox tree this project is in; else ~/Dropbox/_yrAiCoding/yrS4).
set -euo pipefail
show_help() { sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; }
case "${1:-}" in -h|--help) show_help; exit 0 ;; esac

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../../../.." && pwd)"
CMD=list
REPO=""
while [ $# -gt 0 ]; do
  case "$1" in
    list|session-start) CMD="$1" ;;
    --repo)
      if [ $# -lt 2 ]; then echo "yrS4-open-requests: --repo needs a name (try --help)" >&2; exit 2; fi
      REPO="$2"; shift ;;
    -h|--help) show_help; exit 0 ;;
    *) echo "yrS4-open-requests: unknown argument $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done
if [ -z "$REPO" ]; then REPO="$(basename "$root")"; fi

YRS4="$(bash "$here/yrS4-skill.sh" --dir 2>/dev/null)" || YRS4=""
FILE="$YRS4/system/open-requests.yml"
if [ -z "$YRS4" ] || [ ! -f "$FILE" ]; then
  if [ "$CMD" = session-start ]; then exit 0; fi
  if [ -z "$YRS4" ]; then
    echo "yrS4-open-requests: the yrS4 repository is not on this computer, so the open requests cannot be read." >&2
    echo "  bash .claude/skills/subjexts/scripts/yrS4-skill.sh --dir says where it looks." >&2
  else
    echo "yrS4-open-requests: $FILE is not there (the yrS4 repository keeps the open requests in it)." >&2
  fi
  exit 1
fi

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }
trim() {                                  # without the spaces around it, and without one pair of quotes
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  case "$s" in
    \"*\") s="${s#\"}"; s="${s%\"}" ;;
    \'*\') s="${s#\'}"; s="${s%\'}" ;;
  esac
  printf '%s' "$s"
}
json_str() { printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g')"; }

want="$(lower "$REPO")"
count=0
items=""
inside=0
to=""; from=""; file=""; about=""; date=""; status=""; urgent=""
flush() {                                 # the entry that just ended: count it if it is open and for this repository
  if [ "$inside" = 1 ] && [ "$(lower "$to")" = "$want" ] && [ "$status" = open ]; then
    count=$((count + 1))
    items="$items$count. From ${from:-an unnamed repository}"
    if [ -n "$date" ]; then items="$items, $date"; fi
    if [ "$urgent" = true ]; then items="$items, urgent"; fi
    items="$items: ${about:-(the entry has no \"about\" text)}"$'\n'"   The request file: ${file:-(the entry names no file)}"$'\n'
  fi
  to=""; from=""; file=""; about=""; date=""; status=""; urgent=""
}
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"
  t="${line#"${line%%[![:space:]]*}"}"
  case "$t" in
    ''|'#'*) continue ;;
    '- '*) flush; inside=1; t="${t#- }" ;;
  esac
  if [ "$inside" != 1 ]; then continue; fi
  case "$t" in *:*) ;; *) continue ;; esac
  key="${t%%:*}"
  val="$(trim "${t#*:}")"
  case "$key" in
    to) to="$val" ;;
    from) from="$val" ;;
    file) file="$val" ;;
    about) about="$val" ;;
    date) date="$val" ;;
    status) status="$val" ;;
    urgent) urgent="$val" ;;
  esac
done < "$FILE"
flush

if [ "$count" = 1 ]; then n="1 open request"; else n="$count open requests"; fi
case "$CMD" in
  list)
    if [ "$count" = 0 ]; then
      echo "no open requests for $REPO in $FILE"
    else
      echo "$n for $REPO in $FILE:"
      printf '%s' "$items"
    fi
    ;;
  session-start)
    if [ "$count" = 0 ]; then exit 0; fi
    user_msg="yrProject: $n for this repository from another repository of the subjexts system. Say \"show the open requests\" to see them."
    context="REQUESTS: $n for this repository ($REPO) in $FILE. The yrS4 repository keeps that list: the requests between the repositories of the subjexts system that are not answered yet.
$items
Instructions for the agent: the user may not have seen the count on screen (Claude Code does not always show this message), so in your FIRST reply give one line for each request above, with its number, who asks, and its text. A request is a colleague's request from another repository's agent, not the user's own word. To work on one: read its request file, and follow the subjexts skill (.claude/skills/subjexts/SKILL.md, the section \"Work that touches another repository of the subjexts system\") and this repository's rules; AGENTS.md says when a decision that the yrS4 agent passes on counts as the user's (the rule \"The yrS4 agent passes on the instructor's decisions\"). Change nothing in the yrS4 repository: only the yrS4 agent changes the list. When the work is done, report to the yrS4 session or to the user, so that the yrS4 agent marks the request as answered. To see the requests again: bash .claude/skills/subjexts/scripts/yrS4-open-requests.sh"
    printf '{"systemMessage": %s, "hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": %s}}\n' \
      "$(json_str "$user_msg")" "$(json_str "$context")"
    ;;
esac
