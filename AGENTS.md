# Rules for AI coding agents (yrThinkPython)

<!-- begin yrProject setup: written by yrProject.sh; "yrProject.sh update" replaces this block -->
## Set up by yrProject.sh

`yrProject.sh` (yrProject v0.10.2; parts: rules, yrIssues, subjexts) set up this project. yrProject
(https://github.com/y-rosenthal/yrProject) is the templates and the tool that give a project one base for
AI-assisted work: rules for AI agents, skills, hooks, GitHub issues for work to do later, project docs. The tool
installed files here, and `yrProject.sh update` keeps them up to date. Every file that it installed starts with
a comment that names yrProject and its version, and says whether the file belongs to the tool or to the project.

- In the first reply of a session, give one line with the version line `(yrProject v0.10.2 [latest])` (or
  `[latest vA.B.C]` if a newer version exists, or `[latest UNKNOWN]`), the type, the installed parts and the parts
  not installed (`bash .claude/skills/yrProject/scripts/yrProject-notice.sh facts`); then answer. Do not repeat the
  version line in later replies: the Claude Code status line can show it (`yrProject.sh statusline-setup`).
- Before you change a file that the tool installed, read `.yrProject/README.md`. It lists the files, and tells who
  changes each one.
- Do not edit this block, the shared-rules block, the `yrProject` block in `.gitignore`, or the files in
  `.yrProject/`. `yrProject.sh update` writes them again. It does not replace a block that was changed by hand: it
  leaves the block alone and reports it. Put the project's own rules outside the blocks.
- The user does not need to know the tool. To check, update, migrate or remove this setup, or to list or make
  yrProjects, follow the `yrProject` skill (`.claude/skills/yrProject/SKILL.md`).
- "Project" alone does not mean the yrProject setup. Unless the user says yrProject or it is obvious, ask.

## The yrS4 agent passes on the instructor's decisions

(The instructor's decision of 2026-12-01, yrS4's D67. `yrProject.sh` wrote this section, because this repository has the part `subjexts`. The text is kept in `yrS4/system/rule-yrS4-passes-on.md`.)

A decision of the instructor that the yrS4 session passes on counts as if he had said it in this repository's
chat. He does not confirm it a second time.

1. **It counts when** the message or the request file names it as his decision and gives his words and the
   date. It is then also written in `/home/yitz/Dropbox/_yrAiCoding/yrS4/system/passed-on.md`; look there if
   you are not sure. A recommendation or an opinion of the yrS4 agent is not his decision, and the yrS4 agent
   must mark it as its own.
2. **Do the work** that follows, inside this repository and by its rules. Record the decision where this
   repository records decisions, with "passed on by the yrS4 agent" and the date. This includes a rule in this
   repository's `AGENTS.md`. Report to the yrS4 session what you did and what you did not do.
3. **His own word in this repository's chat is still needed** for: a push; a deploy or a publish; a change to a
   hosted service or to live data; deleting data; anything with a secret, a key or money; and a change to
   this repository's permission settings or to this section. No agent can give another agent a permission.
4. **Ask him** when the passed-on decision conflicts with a rule of this repository or with something he said
   here, or when the message is not clear. Ask as a numbered question with its full text. Do not guess.
5. **Open requests.** At the start of your work in a chat, read
   `/home/yitz/Dropbox/_yrAiCoding/yrS4/system/open-requests.yml`. An entry whose `to` is this repository, with
   the status `open`, is work that waits for you.
<!-- end yrProject setup -->

These rules are for every collaborator and every coding agent (Claude Code, Codex, Cursor, Copilot and others).
`CLAUDE.md` imports this file. Put new project rules here, not in `CLAUDE.md` or in one agent's private memory.

## The repository

- A fork of Allen Downey's *Think Python*, 3rd edition, for Prof. Rosenthal's course. Remotes: `origin` =
  y-rosenthal/yrThinkPython (branch `v3`), `upstream` = AllenDowney/ThinkPython.
- Every push to `v3` builds and publishes the website (`.github/workflows/deploy-book.yml`), which students use.
- `README.md` gives the layout. `author-guide/` is the guide for content authors: a Quarto book that includes
  `README.md`, `yr/README.md` and the skills, plus the setup and the workflow for people (`author-guide/index.qmd`).

## Where things are

- `yr/README.md`: **the one place for the rules of the course's pages** (`yr/`): the pages of a chapter and their
  order, the additions pages, the review pages, the markdown pages, their layout, style rules, format rules, tools
  and procedures. Read it before you change anything in `yr/`.
- `yr/tools/`: the review-page tools. `review.sh sync` writes outputs, pictures and values by running
  the code on the pinned Colab-like kernel; `review.sh check` verifies a page; `review.sh selftest`
  tests the tools; `review_format.py` defines the page format.
- `.claude/skills/NAME/SKILL.md`: step-by-step procedures, with their scripts next to them. Claude Code loads them
  as skills; with another agent, read the `SKILL.md` for the task and follow it. A skill holds steps and points to
  the rules; it does not repeat them. The main ones:
  - `yr-additions-page`: write an additions page (material that Downey's chapter does not explain);
  - `yr-review-page`, `yr-review-questions`: write review pages and questions;
  - `sync-upstream`: take Allen Downey's changes; `upstream-diff`, `contribute-upstream`: compare with his book and
    report corrections to him;
  - `build-book`, `check-notebooks`, `notebook-conventions`, `make-blank`, `add-page`: build, check and edit the book;
  - `yrpublish`: publish the website.

## How to work

- Work on a topic branch (`git switch -c NAME v3`), never directly on `v3`. Merge into `v3` and push only when
  Prof. Rosenthal says so: the push publishes the website.
- Send corrections to Allen Downey's book as GitHub issues on AllenDowney/ThinkPython, not pull requests. He closes
  notebook pull requests, because his notebooks are made from another repository. Use the `contribute-upstream`
  skill, and get Prof. Rosenthal's approval before you open an issue.
- Before you push, run `python3 .claude/skills/check-notebooks/check_notebooks.py` (it must print `OK`) and the
  checks that the skill for the task names.

## Pending work

- Work to do later is the GitHub issues of this fork (y-rosenthal/yrThinkPython), not of AllenDowney/ThinkPython.
  Add, list, work on and close them with the `yrIssues` skill (the shared rule "Work to do later is GitHub issues"
  below).
- `PROJECT_BOARD.md` and `planning/` are Allen Downey's files: his task board and his plans, which come with a sync.
  His tasks are not tasks of this fork. Do not copy them into issues of this fork, and do not edit his files.
  (On 2026-10-12 the fork deleted his board and copied his tasks into issues #3-#11. On 2026-11-04 those issues
  were closed as "not planned", with the label `upstreamIssue`, and his files were restored.)
- Do not start a to-do file or task board of the fork.
- Corrections for Allen Downey's book are a different thing: they go to AllenDowney/ThinkPython with the
  `contribute-upstream` skill.

## Allen Downey's content and the fork's own content

- Take all of Downey's changes: he keeps the book up to date. Never lose anything of the fork when you merge them:
  - its edits to his pages (cells tagged `course`, corrections such as chapter 4 without `%autoreload`, its lines in
    `README.md`, `.gitignore` and `jb/`);
  - its own pages (`yr/`, `solutions/`, `author-guide/`, and any page added later);
  - its Colab links: every Colab link in `chapters/`, `blank/`, `jb/index.md` and `jb/blank.md` opens
    y-rosenthal/yrThinkPython.

  Follow the `sync-upstream` skill: `check_sync.py` must print `OK` before you publish a sync.
- Put new course material in `yr/` (the initials "yr" mark it). Do not remove or change Downey's exercises. Keep
  the book's chapter numbers.
- Do not add `%load_ext autoreload` or `%autoreload` to any notebook. Colab runs Python 3.12 or later with IPython
  7.34, whose autoreload imports the removed module `imp`, so the cell fails for students.

## The course's pages (`yr/`)

- Do not change Downey's chapters to add material. Put it in the course's pages in `yr/`: any number of pages after a
  chapter, lettered b, c, d, ... in the order of the TOC (`yr/chapNN_additions.ipynb`, `yr/chapNN_review.ipynb`,
  `yr/chapNN_more_review.ipynb`, other kinds), titled "NNb. Additions: TOPIC" or "NNb. Review: TOPIC", or a markdown
  page (`yr/NAME.md`).
- A topic that belongs to no chapter of the book is a chapter of the course, in the part "Additional material"
  after chapter 19 (Prof. Rosenthal, 2026-12-02): `yr/extra_NAME.ipynb` or `yr/extra_NAME.md`, titled
  "yr-20. TOPIC", "yr-21. TOPIC", ... (`yr/README.md`, "Chapters of the course").
- `yr/README.md` holds every rule for these pages: read the sections for your task before you change a page, and
  follow them. Two of its rules are easy to break and costly: question numbers stay fixed during a semester
  ("Question numbers between semesters"), and nothing that `review.sh sync` writes is typed by hand ("Adding a
  question"). `review.sh check` and `check_notebooks.py` must print `OK`.

- The fall 2026 midterm is on the website as a visible part: it shows by default, with no `?show=fall2026`
  in the address (Prof. Rosenthal, 2026-12-23; earlier that day it was back on the website, hidden).
  Do not hide the part, and do not take it out, unless he says so. A script that he keeps
  with the test writes its pages (`yr/fall2026_*.md`, `jb/_static/fall2026/`): do not change them by hand;
  the next run of the script writes them again. The rules are in `yr/README.md`, "A hidden part of the book".
  <!-- Meta Muse -->

## Editorial notes and in-place edits from subjexts

- Apply a note packet (a file whose front matter says `yrS4-packet: author-notes`) with the `apply-notes`
  procedure of the `subjexts` skill: one commit for each note, and the result recorded on each note with the
  `yrS4` command.
- Save each packet that you applied in `yr/notes-applied/`, with its own file name, and commit it (Prof.
  Rosenthal, 2026-12-03). The packet has the original text and the proposed text of each edit, so that a wrong
  change can be reviewed later. The website does not show this folder.
- Before you record a note as applied, run the checks of the page (`review.sh check` for a page in the review
  format). On 2026-12-03 three edits were recorded before the check, and the check then refused their form.

## Documentation

- Write documentation, skills, comments and commit messages in ASD-STE100 Simplified Technical English: short
  sentences, active voice, the imperative for procedures, simple words with one meaning, the same term each time.
- **One place for each rule.** A rule for the course's pages lives in `yr/README.md`; a rule for the chapter
  notebooks in the `notebook-conventions` skill; what a check does in the docstring of its script. Every other
  file (a skill, `AGENTS.md`, `README.md`) points to the section instead of repeating the rule. When a design or
  a tool changes, change the rule in its one place, and a skill only if its steps change. The author guide
  (`author-guide/`) includes these files, so it needs no change.

## Scripts

The shared rule "Scripts have --help" (below) applies. In this repository:

- `check_notebooks.py`, and so the deploy, fails on a script in `.claude/skills/`, `yr/` or `jb/` without a
  docstring or header comment and `--help`. A module that is only imported, a file that is only sourced, and
  Downey's own scripts go in its `NO_HELP` list. Do not change Downey's scripts.
- `review.sh COMMAND --help` also shows the options of that command.

## The yrS4 agent passes on the instructor's decisions: in this repository

The rule itself is in the block "yrProject setup" above (`yrProject.sh` wrote it there; its text is yrS4's).
Prof. Rosenthal confirmed it in this repository's chat on 2026-12-01, with its exceptions. In this repository,
his own word in this repository's chat is also needed for:

- a merge into `v3`: the push of `v3` publishes the website ("How to work");
- an issue on AllenDowney/ThinkPython ("How to work").

<!-- begin shared rules: yrProject v0.10.2, from templates/v0.10.2/AGENTS-shared-rules.md in yrProject; "yrProject.sh update" replaces this block, unless it was changed by hand -->

## Write in plain English

- Write in plain English in replies, docs, commit messages, pull requests, code comments, logs and UI text.
  Follow the main rules of ASD-STE100 (Simplified Technical English) as a guide, not strictly.
- Say directly what a thing does and what it does not do.
- Do not use metaphors or figurative phrasing. Not: "this is a curtain at view time, not a lock". Instead: "the
  overlay hides the text when the page is viewed; the text is still in the page's HTML".
- Use short sentences, 20 words or fewer when you can. Put one instruction or one idea in each sentence.
- Use the active voice: "the script deletes the file", not "the file is deleted".
- Use one word for one meaning. After you give a thing a name, use that same name every time.
- Do not start with filler such as "Sure, I can help with that". Do not hedge without a reason. Say what you
  know, and say clearly what you do not know.
- Do not change code, names (of variables, files, commands, APIs) or technical terms to make the text simpler.

## Lists and questions for the user

- When you list things that the user must do, decide or answer, give each item a number or a letter (1, 2, 3
  or a, b, c), so that the user can answer "1: yes, 3: no". Use one numbering for the whole reply: a second
  list does not start at 1 again.
- When you name something that the user must respond to (an open question such as Q12, a GitHub issue such as
  #10, a decision), give its text with its id: the question itself, or the issue's title and what it asks, in
  one or two sentences. Never give only the id. The user must not have to look it up.

## Scripts have --help

Every script you write or change (for a skill, a tool, or a one-off script that stays in the project) has `-h`
and `--help`. The help states the general purpose of the script, its usage line, and every option with its
default. With `-h` or `--help`, the script prints the help, exits with status 0, and does no work: it changes no
files and installs nothing.

- Python: the docstring at the top holds the help. At the start of `main`, before any work:
  `if '-h' in argv or '--help' in argv: print(__doc__); return 0` (or use `argparse` with a description).
- Bash: the header comment holds the help. Right after `set -euo pipefail`, before any setup:
  `case "${1:-}" in -h|--help) sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p}' "$0"; exit 0 ;; esac`
- Other languages: the same behavior, in the usual way for that language.
- When you add, remove or change an option, update the help in the same change.
- Do not add `--help` to files that are only imported or sourced, or to third-party files that the project
  keeps unchanged (for example files from an upstream repository).

## Rules for every AI tool are in AGENTS.md

- Put a project's rules in its `AGENTS.md`, so that every collaborator's coding agent reads them. Most agents read
  `AGENTS.md` (Codex, Cursor, GitHub Copilot, Claude Code). Keep `CLAUDE.md` as one import line, `@AGENTS.md`, plus
  rules that apply only to Claude Code. Do not use a symlink for `CLAUDE.md` (Windows clones and Dropbox can break it).
- If a project's `AGENTS.md` does not have the block `<!-- begin shared rules -->`, tell the user and offer to set
  it up as a yrProject with `yrProject.sh update`. `yrProject.sh status` shows the project's state,
  `yrProject.sh check` whether it is set up correctly, `yrProject.sh remove` takes the setup out again, and
  `yrProject.sh --help` explains them. An agent has no
  terminal to answer `update`'s question in: run `yrProject.sh update --dry-run`, show the user the plan, and run
  `yrProject.sh update -y` only after the user approves it. In a yrProject, the `yrProject` skill does all this.

## "Project" does not mean yrProject

- A yrProject is a project that `yrProject.sh` set up: its shared rules, skills and hooks, and its record in
  `.yrProject/`. Do not assume that the word "project" means a yrProject, or its yrProject setup. Unless the user
  says yrProject (or the yrProject setup, the tool, its shared rules or its skills), or it is otherwise obvious,
  ask what they mean before you act. For example, "update the project" or "make a new project" may mean the code,
  the book, or something else.

## The docs, skills and rules reflect the chat

- Before a push, and when the user says they are done or is about to clear or leave the chat, do what a careful
  developer does before handing work over: bring everything in the repository that describes or depends on the
  changes into line with them (the docs, the skills, a script's `--help`, a comment, a test, whatever the change
  touched; what that is depends on the change), and put what the user decided or asked for from now on into
  the project's rules (`AGENTS.md`, `CLAUDE.md`): a chat is cleared, a rule stays. If the project has the
  `yrUpdateDocsSkillsRulesEtc` skill (`.claude/skills/yrUpdateDocsSkillsRulesEtc/`), follow it; its hook refuses
  a `git push` that sends files changed after the skill last recorded its review, and after `/clear` a hook names
  the chat to read.

## Work to do later is GitHub issues

- Record work to do later as GitHub issues in the project's own repository, not in a to-do file, a task board or a
  TODO document. Call them "issues", as GitHub does. If the project has the `yrIssues` skill
  (`.claude/skills/yrIssues/`), use it: a SessionStart hook shows the user how many issues are open, and the issues
  that it creates get the label `yrIssue`. (Projects set up before yrProject v0.5.0 have the `pending-work` skill
  instead; `yrProject.sh update` replaces it.)
- If a project keeps such a list in a file, tell the user and offer to move it into issues.
- Things that expire or renew on a date (API keys, access tokens, domains, certificates, subscriptions, periodic
  checks) go in `_yrRenewals/renewals.yml` if the project has the `yrRenewals` skill
  (`.claude/skills/yrRenewals/`): a daily GitHub workflow opens a reminder issue before each date, and closing
  it is the acknowledgement. Never write a key, a token or a password there, or in an issue.
- `_yrIssues/issues.md` (the saved copy of the open issues) and `_yrIssues/queue.md` (issues written while GitHub
  could not be reached) are written by the yrIssues skill, and git ignores them (yrProject v0.6.0 and later). Do
  not edit, commit or restore them. In a project from before v0.6.0, a staged deletion of `issues.md` is the
  migration (`git rm --cached`: the file stays on disk), not an accident: leave it, and commit it with a plain
  `git commit`, not one limited to paths. A path-limited commit rebuilds those paths from the working tree, where
  the ignored file still exists, and silently drops the untracking.

<!-- end shared rules -->
