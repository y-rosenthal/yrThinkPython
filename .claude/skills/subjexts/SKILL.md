---
name: subjexts
description: subjexts in this repository, in two halves. (1) In every repository of the subjexts system - work that touches another repository of the system: which repository is responsible for a thing (facts, questions, accounts, the database, a book, an app, the shared rules), how to use its material without a copy, how to ask its agent for something, and what to do when a message or a request from another repository's agent arrives. Use before you read, copy or ask for another repository's material, before you ask for a change in another repository, and when such a message arrives. (2) In a book - the subjexts teaching overlay in this book (labels on passages, a table of contents by label, in-place edits, the AI tutor) - what the two subjexts files are, how to switch the overlay on and off, and where the subjexts procedures are (apply a note packet of the author's notes and edits to the source, mark the book from a list, do anything the teacher does in the panel from the command line - labels, marks, notes, edits, replies, the switches - register the book). Use when the user mentions subjexts, labels, the overlay, "Table of contents by label", a note packet ("apply the notes in ..."), or asks to switch it on or off or to plug the book in, and right after the book was published (scan it: the scan reports orphaned marks).
---

<!-- Installed by yrProject v0.10.2 (https://github.com/y-rosenthal/yrProject): the templates
     and the tool that give a project one base for AI-assisted work (rules for AI agents, skills, hooks, GitHub
     issues for work to do later, project docs). This file belongs to the tool: do not edit it by hand, and do
     not change it without the tool. "yrProject.sh update" replaces it with each new version (if you change it,
     update leaves it alone, and it gets no newer versions); "yrProject.sh remove" removes it.
     This repository uses yrProject. What yrProject is, which files come from it and which belong to this repository:
     .yrProject/README.md. The yrProject version and the installed parts, with bash and git only:
       bash .claude/skills/yrProject/scripts/yrProject-notice.sh facts -->

# subjexts in this repository

This repository belongs to the subjexts system: the repositories that hold subjexts material (the platform
`yrS4`, the books, the facts, the apps). This skill has two halves:

- **In every repository:** work that touches another repository of the system (the next section).
- **In a book** (a folder with `_quarto.yml` or `jb/_config.yml`): the subjexts overlay in this book (all the
  sections after it). A repository that is not a book has no subjexts file: skip those sections there.

## Work that touches another repository of the subjexts system

The `yrS4` repository keeps the list of the repositories of the system and what each one is responsible for,
and the procedure: how to find the responsible repository, how to use its material without a copy, how to ask
its agent for something, and what to do when a message or a request from another agent arrives. This repository
carries no copy of the list or of the procedure, so nothing can go out of date here.

Read the procedure and follow it before you read, copy or ask for another repository's material, before you
ask for a change in another repository, and when a message or a request from another repository's agent arrives:

```bash
bash .claude/skills/subjexts/scripts/yrS4-skill.sh --cat system    # the procedure: yrS4's skill subjexts-system
bash .claude/skills/subjexts/scripts/yrS4-skill.sh --dir           # yrS4's folder; the list is system/repos.yml in it
```

If the script says that yrS4 is not on this computer, tell the user. Do not work out the procedure from memory,
and do not change a file in another repository.

**The requests that wait for this repository.** A session that is not running receives no message, so yrS4 keeps
the requests between repositories that are not answered yet in one list (`system/open-requests.yml` in yrS4). A
SessionStart hook tells you and the user how many of them are for this repository, when there is one. To see
them at any time:

```bash
bash .claude/skills/subjexts/scripts/yrS4-open-requests.sh          # the open requests for this repository
```

In your first reply, give the user one line for each request, with its number, who asks, and its text. To work
on one, read its request file and follow the procedure above. Change nothing in yrS4: only the yrS4 agent changes
the list. When the work is done, report to the yrS4 session or to the user.

**A decision of the user that the yrS4 agent passes on.** The block "yrProject setup" of `AGENTS.md` has the rule
"The yrS4 agent passes on the instructor's decisions": when such a decision counts as the user's own word here,
and for which actions the user's own word in this repository's chat is still needed. Follow it. Its text is
yrS4's; do not edit it.

## The overlay in a book

[subjexts](https://subjexts.github.io/) adds a teaching layer to this published book without changing its
source: instructors label passages ("Covered in class", "Read before the midterm"), students see thin colored
lines in the margin and a "Table of contents by label" page, teachers can edit a paragraph in place as a
proposal, and an AI tutor can answer questions about a passage. The platform (the `yrS4` repository; the
script below finds it) holds the data; this book only carries one script line and one page.

## The files that belong to subjexts

| File | Book | What it is |
|---|---|---|
| `subjexts-v001.html` | Quarto | One `<script>` line that loads the overlay from `https://subjexts.github.io/overlay/v1/yrS4.js` with `data-package="OWNER/NAME"`, the book's package name on the platform |
| `subjexts-labels-v001.qmd` | Quarto | The "Table of contents by label" page: a container the overlay fills when the book is viewed; hidden from the book's menu until a label exists |
| `jb/subjexts-labels.md` | Jupyter Book | The same page for a Jupyter Book |

**Who changes them: the tool.** Their content is the platform's (`book-files/` in yrS4, copied into yrProject's
template; `yrProject.sh update` keeps them current), and only the package name is this book's. Do not edit them,
and **never rename them**: the overlay hides the page from the book's menu until a label exists by matching
`subjexts-labels` in its path. To fix or change their content, change yrS4's `book-files/` (its README says
how a new yrProject template version follows).

They are wired in the book's own config, which yrProject never edits (print the lines to the user; do not
edit the config without asking):

- **Quarto, `_quarto.yml`:** `- subjexts-labels-v001.qmd` right after `index.qmd` in `book: chapters:`, and
  `- file: subjexts-v001.html` under `format: html: include-after-body:`. A new book from `yrProject.sh new
  --type book` has both lines; an existing book gets the files from `yrProject.sh update --with-subjexts
  --package OWNER/NAME`, and `yrProject.sh check` tells which lines are still missing.
- **Jupyter Book (the book in `jb/`), `jb/_config.yml`:** under `sphinx: config: html_js_files:` the line
  `- ["https://subjexts.github.io/overlay/v1/yrS4.js", {"data-package": "OWNER/NAME", "defer": "defer"}]`; and
  in `jb/_toc.yml` a first part `- caption: Table of contents by label` with `chapters: - file: subjexts-labels`.
  `update --with-subjexts` adds the page; `check` tells which lines are missing (yrProject v0.6.1 and later).

**The package name must be one the platform knows** (`packages/NAME.yml` in yrS4). `yrProject.sh check` looks it
up when yrS4 is on this computer and says so when it is not registered; a wrong name makes the overlay do
nothing, with only a console warning. The default name is `y-rosenthal/` plus the folder name without a trailing
`Src`, which is not always the registered name (`excelNotesSrc` is `y-rosenthal/excel`): pass `--package`.

## Switching it on and off

- **Off for everyone, from the source:** comment out the `- file: subjexts-v001.html` line and re-render. The
  page keeps working; the script fails silently when absent.
- **Off without a re-render:** the instructor's Teach bar in the panel has "Students see subjexts" per
  section and for the whole book, and "subjexts for me". These need no change to the book.
- **Feature by feature:** under those switches, with Teach on, the "What students see" table has one checkbox
  per feature per section (the subjexts button and panel, labels and margin lines, the table of contents by
  label, comments, Ask my instructor, reactions, highlights and private notes, What we covered); "→ all" copies
  one section's choices to the others. The table of contents by label is off for students by default. From the
  command line: `yrS4 teach features` (the `teach-book` procedure below).
- The line is safe to leave in place: the script holds no key and does nothing if the package is disabled on
  the platform.

## Registering the book on the platform (once)

Done from the yrS4 repository, which has the platform's keys; this book repo never holds them:

```bash
cd "$(bash .claude/skills/subjexts/scripts/yrS4-skill.sh --dir)"      # the yrS4 repository on this computer
scripts/plug-in-book.sh --manifest-only PROJECT_DIR NAME "TITLE" SITE_URL   # the manifest packages/NAME.yml
node cli/bin/yrS4.mjs packages push NAME  # register the package (owner handle must have a profile)
node cli/bin/yrS4.mjs scan OWNER/NAME     # after each publish: learn its pages and headings, and report orphaned marks
```

(`--manifest-only`, because this book's files come from yrProject; the script writes them only for books that
are not yrProjects.)

The platform's `subjexts-plug-in-book` skill has the full procedure (sections, the manifest's options). Local
previews (`quarto preview`) show the overlay before the book is published.

## The subjexts procedures live in yrS4, not here

The platform repository (`yrS4`) holds one copy of each subjexts skill; this repository carries none, so
nothing can go out of date here. To follow one, find it and read it:

```bash
bash .claude/skills/subjexts/scripts/yrS4-skill.sh                 # list the skills yrS4 has
bash .claude/skills/subjexts/scripts/yrS4-skill.sh apply-notes     # the path of that skill's SKILL.md
bash .claude/skills/subjexts/scripts/yrS4-skill.sh --cat apply-notes
```

| When the user asks to… | Read and follow |
|---|---|
| anything that touches another repository of the subjexts system (the section above) | `system` |
| "apply the notes in …", a file whose front matter says `yrS4-packet: author-notes` (the author's private notes and in-place edits, exported from the platform) | `apply-notes` |
| label or mark many passages of the book from a list | `mark-book` (run from yrS4, which has the platform's keys) |
| anything else a teacher does in the panel: make or publish a label, mark one passage, list a page's marks and find orphaned ones, remove a mark, an editorial note, an in-place edit, reply to a student, a join code, the tutor's settings, what students see | `teach-book` (`yrS4 teach`, one verb per panel action, or a teach packet; run from yrS4) |
| plug the book in, register it, scan it (this book: `--manifest-only`) | `plug-in-book` |
| the book was just published (its own publish skill ran), or "check for orphans" | `plug-in-book`: run `node cli/bin/yrS4.mjs scan OWNER/NAME` from yrS4. The scan ends with the orphan report: each mark whose passage is no longer in the book, with the reason, or the line "no orphaned marks" (`yrS4 teach marks OWNER/NAME --orphans` lists them again). `teach-book` says what to do with one |

The script finds yrS4 through `$YRS4_DIR`, else the Dropbox tree this project is in (`…/_yrAiCoding/yrS4`),
else `~/Dropbox/_yrAiCoding/yrS4`. If it says yrS4 is not on this computer, tell the user: the procedure needs
that repository (clone it and set `YRS4_DIR`); do not improvise the procedure from memory.

## Rules

- Never edit or rename the subjexts files (`subjexts-v001.html`, `subjexts-labels-v001.qmd`,
  `jb/subjexts-labels.md`); the platform owns their content, and `update` replaces them.
- The package name in `data-package` must match the platform's package (`packages/NAME.yml` in yrS4); a wrong
  name makes the overlay do nothing. `yrProject.sh check` reports a name the platform does not know.
- Publishing the book is the book's own procedure; subjexts never requires a re-render except to add or remove
  its line. After each publish, scan the book from yrS4 (the row above): the scan learns the new pages and
  headings, and reports the marks whose passage left the book.
- Using it: the platform's user guide, `docs/20-using.qmd` in yrS4 (sign in, Teach, checkboxes, labels, the
  switches).
