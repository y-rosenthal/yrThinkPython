---
name: yr-additions-page
description: Create or change an "NNb. Additions: TOPIC" page (yr/chapNN_additions.ipynb, or yr/chapNN_additions_TOPIC.ipynb for another topic) - material that a Think Python chapter uses but does not explain, with examples and practice questions on the page - and put it before the chapter's review page (which becomes NNc). Use when asked to add missing material, extra explanations, "additions", or a topic the book does not cover, for a chapter, without changing Downey's chapter.
user-invocable: true
argument-hint: [chapter number] [topics]
---

# Create or change an additions page

The rules are in `yr/README.md`: "The pages of a chapter", "Additions pages" (layout, style rules) and
"Adding an additions page" (the steps). Read these sections first, and follow them. Do not repeat a rule here:
if a rule is missing or wrong, change `yr/README.md`.

Do not change Downey's chapter (`chapters/chapNN.ipynb`). Work on a topic branch, not `v3`. Leave committing
and pushing to the user unless asked.

## Steps for the agent

1. Read every cell of `chapters/chapNN.ipynb`
   (`python3 .claude/skills/notebook-conventions/nb_cells.py chapters/chapNN.ipynb`, then `--full`), and
   the reference examples named in `yr/README.md`.
2. Make or edit the notebook with a small `json` script or the NotebookEdit tool (never `sed` on the JSON),
   with the layout and the style rules of `yr/README.md`. For each example and each question that has a list,
   a tuple or another sequence with indexes, apply the rule "Values that look like indexes" ("Additions
   pages", "Style rules"): it is easy to break without noticing.
3. Add the page to the site and verify it: `yr/README.md`, "Adding an additions page", steps 3 and 4.
4. Report to the user what was added, what was verified, and what was not verified (for example, how the page
   looks in Colab, which needs the notebook on GitHub).
