"""Run the chapter notebooks copied into jb/ so the website shows their outputs.

The chapters/ notebooks are committed without outputs, and Jupyter Book's own execution is off
(_config.yml), so this step produces the outputs, as Downey's site has them. The additions pages
(yr/chapNN_additions.ipynb, copied to jb/yr/) and every other page of a chapter in the additions format
(yr/chapNN_KIND.ipynb: more_review, or any new kind) are committed without outputs too, and this step runs them
the same way. (The pages in the review format, yr/chapNN_review.ipynb and any other page written in that format
(review_format.uses_review_format), store their own outputs: this step does not run them.) The chapters of the
course in the part "Additional material" (yr/extra_NAME.ipynb) are in the additions format, and this step runs
them too. For each jb/chapNN.ipynb, each jb/yr/chapNN_KIND.ipynb that is not in the review format, and each
jb/yr/extra_NAME.ipynb:

1. Make a scratch copy in which each '# Solution goes here' cell holds a solution: ours from
   solutions/chapNN.ipynb if there is one, otherwise Downey's from soln_overlay.json. Then the
   exercise test cells work and draw their example pictures. The solution code is never shown:
   only outputs of the other cells are kept.
2. Execute it in a scratch folder that holds this repo's helper files (thinkpython.py,
   diagram.py, ...), a copy of jupyturtle.py that does not pause between steps, and an input()
   stub, so the download() cells find their files and nothing waits. A code cell can give the
   replies that a pretend user types, in its metadata: "input_replies": ["mary smith"]. Each
   input() call in that cell then shows its prompt and the next reply, as if a person typed it,
   and returns the reply. Without replies, input() returns a fixed string. A code cell whose code
   uses random numbers can also give "random_seed": 2 in its metadata: the build calls
   random.seed(2) just before the cell, so the cell makes the same random choices at each build
   and its input replies always fit (a game against the computer in yr/chap11_tictactoe.ipynb).
   In Colab, the metadata does nothing.
3. Copy the outputs back into jb/chapNN.ipynb, cell by cell (matched by id). An error output is
   kept only where it is meant to be (%%expect cells and cells tagged raises-exception);
   other errors are dropped and reported. A cell whose code is hidden (tag remove-input) and that
   draws a picture shows only the picture: its text value is dropped (for example, the list of
   numbers that adjust() returns in a diagram cell of chapter 9).

If a notebook cannot be executed at all, it is left without outputs and a warning is printed;
the build goes on. Run from jb/, after copying the chapters and before prep_notebooks.py:

    python execute_notebooks.py [chapNN.ipynb ...]
    (default: every chap*.ipynb in jb/, every chap*_KIND.ipynb in jb/yr/ that is not in the review format, and
    every extra_*.ipynb in jb/yr/)
"""
import copy
import json
import os
import re
import shutil
import sys
import tempfile
import time
import urllib.request
from glob import glob
from pathlib import Path

import nbformat as nbf
from nbclient import NotebookClient

JB = Path(__file__).resolve().parent
ROOT = JB.parent
sys.path.insert(0, str(ROOT / 'yr' / 'tools'))
import review_format  # noqa: E402  (stdlib only)
HELPERS = ['thinkpython.py', 'diagram.py', 'structshape.py', 'words.txt', 'photos.zip', 'yr/tiny_book.txt', 'yr/yrdiagram.py']
JUPYTURTLE = 'https://github.com/ramalho/jupyturtle/releases/download/2024-03/jupyturtle.py'
GITHUB = os.environ.get('GITHUB_ACTIONS') == 'true'

FAKE_INPUT = '''
# ipykernel re-binds builtins.input to Kernel.raw_input before every cell, so patch the method.
import builtins
from ipykernel.kernelbase import Kernel
builtins._input_replies = []  # set before a cell that has "input_replies" in its metadata
def _fake_raw_input(self, prompt=""):
    print(prompt, end="")
    if builtins._input_replies:
        reply = builtins._input_replies.pop(0)
        print(reply)  # show the reply, as the screen shows what a person types
        return reply
    return "an African or a European swallow?"
Kernel.raw_input = _fake_raw_input
Kernel.getpass = _fake_raw_input
'''


def warn(msg):
    print(f'::warning::{msg}' if GITHUB else f'  WARNING: {msg}')


def is_placeholder(cell):
    return cell.cell_type == 'code' and cell.source.startswith('# Solution')


def our_solutions(name):
    path = ROOT / 'solutions' / name
    if not path.exists():
        return {}
    return {c.get('id'): c.source for c in nbf.read(path, nbf.NO_CONVERT).cells
            if c.cell_type == 'code' and c.source.strip() and not is_placeholder(c)}


def prepare_workdir(work):
    for f in HELPERS:
        if (ROOT / f).exists():
            shutil.copy(ROOT / f, work)
    with urllib.request.urlopen(JUPYTURTLE) as r:
        src = r.read().decode()
    # no pause after each step: same drawing, much faster
    (work / 'jupyturtle.py').write_text(src.replace('time.sleep(self.delay)', 'pass'))
    startup = work / 'ipython' / 'profile_default' / 'startup'
    startup.mkdir(parents=True)
    (startup / '00-fake-input.py').write_text(FAKE_INPUT)
    os.environ['IPYTHONDIR'] = str(work / 'ipython')


def execute(path, work, overlay):
    nb = nbf.read(path, nbf.NO_CONVERT)
    name = Path(path).name
    entry = overlay.get(Path(path).stem, {})
    tags = entry.get('tags', {})
    solutions = {**entry.get('solutions', {}), **our_solutions(name)}

    run = copy.deepcopy(nb)
    for cell in run.cells:
        if is_placeholder(cell) and cell.get('id') in solutions:
            cell.source = solutions[cell['id']]
    # before each cell that has input replies or a random seed, a cell that gives them to the input()
    # stub and to the random module
    cells = []
    for cell in run.cells:
        replies = cell.metadata.get('input_replies')
        seed = cell.metadata.get('random_seed')
        if cell.cell_type == 'code' and replies:
            cells.append(nbf.v4.new_code_cell(f'import builtins; builtins._input_replies = {list(replies)!r}'))
        if cell.cell_type == 'code' and seed is not None:
            cells.append(nbf.v4.new_code_cell(f'import random; random.seed({seed!r})'))
        cells.append(cell)
    run.cells = cells

    start = time.time()
    try:
        NotebookClient(run, timeout=600, kernel_name='python3', allow_errors=True,
                       resources={'metadata': {'path': str(work)}}).execute()
    except Exception as e:  # kernel died, a cell timed out, ...
        warn(f'{name}: not executed ({type(e).__name__}: {e}); the page will have no outputs')
        return

    ran = {c.get('id'): c for c in run.cells}
    dropped = []
    for cell in nb.cells:
        if cell.cell_type != 'code' or is_placeholder(cell) or cell.get('id') not in ran:
            continue
        cell_tags = cell.metadata.get('tags', []) + tags.get(cell.get('id'), [])
        expected = cell.source.startswith('%%expect') or 'raises-exception' in cell_tags
        outputs = []
        for o in ran[cell['id']].get('outputs', []):
            if o.output_type == 'error' and not expected:
                dropped.append(f"{cell['id']} ({o.ename})")
                continue
            outputs.append(o)
        if '%xmode' in cell.source:
            outputs = []  # "Exception reporting mode: ..." is noise on a web page
        if 'remove-input' in cell_tags and any('image/png' in o.get('data', {}) for o in outputs):
            # a hidden drawing cell: its last value (as adjust()'s list of numbers) is not for the reader
            outputs = [o for o in outputs
                       if not (o.output_type == 'execute_result' and 'image/png' not in o.get('data', {}))]
        cell.outputs = outputs
        cell.execution_count = ran[cell['id']].get('execution_count')
    nbf.write(nb, path)
    print(f'  {name}: executed in {time.time() - start:.0f}s')
    if dropped:
        warn(f'{name}: dropped unexpected error output in {len(dropped)} cell(s): {", ".join(dropped)}')


def main(paths):
    overlay_path = JB / 'soln_overlay.json'
    overlay = json.loads(overlay_path.read_text()) if overlay_path.exists() else {}
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        prepare_workdir(work)
        for path in paths:
            print('executing', path)
            execute(path, work, overlay)


if __name__ == '__main__':
    if '-h' in sys.argv or '--help' in sys.argv:
        sys.exit(print(__doc__))
    os.chdir(JB)
    main(sys.argv[1:] or sorted(glob('chap*.ipynb'))
         + sorted(p for p in glob('yr/chap*_*.ipynb') if not review_format.uses_review_format(p))
         + sorted(glob('yr/extra_*.ipynb')))
