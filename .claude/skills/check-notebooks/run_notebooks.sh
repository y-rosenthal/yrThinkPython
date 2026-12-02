#!/usr/bin/env bash
# Execute chapter notebooks top to bottom in a scratch directory and report errors.
# Usage: run_notebooks.sh chapters/chap03.ipynb [chapters/chap04.ipynb ...]   or   run_notebooks.sh all
# (all: every chapter, every page of a chapter in yr/ that is not a review page, and every chapter of the course
# in the part "Additional material", yr/extra_NAME.ipynb)
#
# Cells are run with errors allowed, then the executed copy is inspected:
#   - an error in a cell BEFORE the "## Exercises" heading fails the notebook (real bug);
#   - errors AFTER it are reported but expected, because exercise cells depend on
#     "# Solution goes here" cells that are intentionally empty.
#   - a "%%expect SomeError" cell that raises exactly SomeError is a pass (the magic re-raises
#     the traceback as an error output under nbconvert);
#   - a cell tagged "raises-exception" may raise anything (used by the yr/ review questions
#     that ask what error a piece of code produces);
#   - input() is replaced by a stub returning a non-numeric string (IPython startup file), so
#     the chapter 5 input() cells and the "%%expect ValueError / int(speed)" cell behave as in the book.
#     A cell with "input_replies" in its metadata gets those replies, one for each input() call, and a cell
#     with "random_seed" gets that seed, as in the build (jb/execute_notebooks.py; yr/README.md, "Code that
#     calls input()"). So a loop that asks until the reply is right ends here too.
# download() cells fetch files from upstream GitHub into the scratch dir, never into the repo.
# Additions, more-review and the other pages in the additions format run like chapters. The pages in the review
# format (yr/chapNN_review.ipynb, and any other page written in that format: `yr/tools/review.sh pages` lists
# them) are skipped: `yr/tools/review.sh check` runs them on the pinned Colab-like kernel.
# -h, --help: show this help and stop.
set -euo pipefail
case "${1:-}" in -h|--help) sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0 ;; esac
ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "$0")/../../.." && pwd))"
cd "$ROOT"
source "$ROOT/.claude/skills/build-book/ensure_venv.sh"

if [ $# -eq 0 ]; then echo "usage: $0 <notebook.ipynb ...|all>" >&2; exit 2; fi
review_format_page() { python3 -c 'import sys; sys.path.insert(0, "yr/tools"); import review_format; sys.exit(0 if review_format.uses_review_format(sys.argv[1]) else 1)' "$1"; }
if [ "$1" = "all" ]; then set -- chapters/chap[01][0-9].ipynb; for nb in yr/chap*_*.ipynb; do review_format_page "$nb" || set -- "$@" "$nb"; done; for nb in yr/extra_*.ipynb; do [ -e "$nb" ] && set -- "$@" "$nb"; done; fi

WORK="${THINKPYTHON_RUN_DIR:-${TMPDIR:-/tmp}/yrThinkPython-run}"
mkdir -p "$WORK"
cp thinkpython.py diagram.py structshape.py words.txt photos.zip yr/tiny_book.txt yr/yrdiagram.py "$WORK"/ 2>/dev/null || true
if [ -f Turtle.py ]; then cp Turtle.py "$WORK"/; fi
export IPYTHONDIR="$WORK/ipython"
mkdir -p "$IPYTHONDIR/profile_default/startup"
cat > "$IPYTHONDIR/profile_default/startup/00-fake-input.py" <<'PY'
# ipykernel re-binds builtins.input to Kernel.raw_input before every cell, so patch the
# kernel method itself rather than builtins.
import builtins
from ipykernel.kernelbase import Kernel
builtins._input_replies = []  # set at the start of a cell that has "input_replies" in its metadata
def _fake_raw_input(self, prompt=""):
    print(prompt, end="")
    if builtins._input_replies:
        reply = builtins._input_replies.pop(0)
        print(reply)
        return reply
    return "an African or a European swallow?"
Kernel.raw_input = _fake_raw_input
Kernel.getpass = _fake_raw_input
PY

fail=0
for nb in "$@"; do
  if [[ "$nb" == */chap[0-9][0-9]_*.ipynb ]] && review_format_page "$nb"; then echo ">> skipping $nb (review format: use yr/tools/review.sh check)"; continue; fi
  name="$(basename "$nb")"
  cp "$nb" "$WORK/$name"
  # give the replies and the seed of a cell's metadata to the cell, in the scratch copy only: one line at the
  # start of the cell (after a %%magic line), so that the cell numbers in the report stay the same
  python - "$WORK/$name" <<'PY'
import json, sys
path = sys.argv[1]
nb = json.load(open(path, encoding="utf-8"))
changed = False
for c in nb["cells"]:
    md = c.get("metadata", {})
    if c["cell_type"] != "code" or not (md.get("input_replies") or md.get("random_seed") is not None):
        continue
    src = "".join(c["source"])
    line = "import builtins, random; builtins._input_replies = %r" % (list(md.get("input_replies") or []),)
    if md.get("random_seed") is not None:
        line += "; random.seed(%r)" % (md["random_seed"],)
    head, sep, rest = src.partition("\n") if src.startswith("%%") else ("", "", src)
    c["source"] = head + sep + line + "\n" + rest
    changed = True
if changed:
    json.dump(nb, open(path, "w", encoding="utf-8"), indent=1)
PY
  printf '>> running %s ... ' "$nb"
  if ! (cd "$WORK" && jupyter nbconvert --to notebook --execute --inplace --allow-errors \
        --ExecutePreprocessor.timeout=300 --ExecutePreprocessor.kernel_name=python3 \
        "$name" >"$WORK/$name.log" 2>&1); then
    echo "nbconvert itself FAILED (kernel died or timed out); see $WORK/$name.log"; fail=1; continue
  fi
  python - "$WORK/$name" <<'PY' || fail=1
import json, re, sys
path = sys.argv[1]
nb = json.load(open(path, encoding="utf-8"))
cells = nb["cells"]
ex_start = next((i for i, c in enumerate(cells)
                 if c["cell_type"] == "markdown" and "".join(c["source"]).lstrip().startswith("## Exercises")),
                len(cells))
ansi = re.compile(r"\x1b\[[0-9;]*m")
real, expected = [], []
for i, c in enumerate(cells):
    if c["cell_type"] != "code" or "raises-exception" in c["metadata"].get("tags", []):
        continue
    first = "".join(c["source"]).split("\n", 1)[0].split()
    declared = first[1] if len(first) == 2 and first[0] == "%%expect" else None
    for o in c.get("outputs", []):
        if o.get("output_type") == "error":
            if declared and o.get("ename") == declared:
                break  # %%expect got the exception it declared
            msg = f"cell {i}: {o.get('ename')}: {ansi.sub('', o.get('evalue', ''))[:120]}"
            if declared:
                msg += f"  (%%expect {declared} declared)"
            (expected if i >= ex_start else real).append(msg)
            break
if real:
    print("FAILED")
    for m in real:
        print("   ", m)
        src = "".join(cells[int(m.split()[1].rstrip(':'))]["source"]).splitlines()
        print("      " + "\n      ".join(src[:6]))
else:
    print("ok" + (f"  ({len(expected)} expected error(s) in exercise cells after cell {ex_start})" if expected else ""))
if expected:
    for m in expected:
        print("    exercises:", m)
sys.exit(1 if real else 0)
PY
done
echo ">> executed copies and logs are in $WORK (the repo notebooks were not modified)"
exit $fail
