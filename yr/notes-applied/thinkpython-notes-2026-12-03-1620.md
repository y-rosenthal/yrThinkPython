---
yrS4-packet: author-notes
package: y-rosenthal/thinkpython
source_repo: y-rosenthal/yrThinkPython
exported: 2026-12-03T16:20:49Z
notes: 3
---

# Instructions for the AI applying these editorial notes

You are editing the source of the book "Think Python (Rosenthal edition)" in the repo above. Each editorial note below was written by the author while reading the published book (an in-place edit is the author's rewrite of a block). For each note:

1. Find the passage in the given source file. Search for the quote; the rendered text may differ from the source in Markdown syntax, callout fences, shortcodes and chapter numbers. If the entry says the passage is program output, find the code cell or chunk that produces it. If the quote isn't in the named file, search the whole repo: it may come from an included file or a shortcode.
2. Read all the notes for a file before editing it; some notes interact (moves, inserts).
3. Make the change the note asks for, following the repo's AGENTS.md and skills.
4. If a note is unclear, needs a decision from the author, or the passage can't be found, don't guess: mark it `needs-author` with a one-line question.
5. A note with an "Author's answer" line is clear now: do what the answer says. A note with a "Reviewer: redo" line was applied once and sent back: do it again the way the reviewer says.
6. Record what you did on each note: with the yrS4 CLI as you go (`yrS4 notes run note ID --state …`, the subjexts-apply-notes skill), or, if you cannot run it, write `yrS4-results.json` next to this file when done (format at the end). For each applied note give `comment` (one or two sentences on what you did and why), `files`, `change` (the diff of that change, or the new text when a diff says little, under 20,000 characters) and `commit` when you committed. The author reads these on the note in the panel, so they are the feedback. Don't commit on the author's branch: one commit per note on a branch `yrS4-notes-<date>` is the default (the repo's own rules may say otherwise).

## yr/chap09_palindromes.html

### N-bdf2 · rewrite (in-place edit) · priority 
- Page: https://y-rosenthal.github.io/yrThinkPython/yr/chap09_palindromes.html#yrS4=bdf229f7-ea65-4833-8bc1-eed080c7473e
- Id: bdf229f7-ea65-4833-8bc1-eed080c7473e
- Where: 9e. Review: Palindromes › Practice questions › Question 4 (medium): write a function
- Written against: y-rosenthal/thinkpython@2026-11-05T00:03:58Z (the site has been rebuilt since: y-rosenthal/thinkpython@2026-12-03T06:27:07Z)
- Passage: "… sun.txt has these three lines: **[The neon sun was hot. Eve did not see the radar. Would you like a cold drink?]** then: findPalindromesInFile('su…"
- Block: code

> Replace this block with the proposed text below (the teacher edited it in place on the published page).
>
> The block as the teacher saw it (reconstructed Markdown):
>
> ```
> The neon sun was hot.
> Eve did not see the radar.
> Would you like a cold drink?
> ```
>
> Proposed text:
>
> ```
> The noon sun was hot.
> Eve did not see the radar.
> Would you like a cold drink?
> ```

### N-9c99 · rewrite (in-place edit) · priority 
- Page: https://y-rosenthal.github.io/yrThinkPython/yr/chap09_palindromes.html#yrS4=9c996af0-9989-40b9-8d50-ac997e76dfd9
- Id: 9c996af0-9989-40b9-8d50-ac997e76dfd9
- Where: 9e. Review: Palindromes › Practice questions › Question 4 (medium): write a function
- Written against: y-rosenthal/thinkpython@2026-11-05T00:03:58Z (the site has been rebuilt since: y-rosenthal/thinkpython@2026-12-03T06:27:07Z)
- Passage: "…xt has these three lines: then: **[findPalindromesInFile('sun.txt') # ['did', 'a']]** 'Eve' is not in the result, bec…"
- Block: code

> Replace this block with the proposed text below (the teacher edited it in place on the published page).
>
> The block as the teacher saw it (reconstructed Markdown):
>
> ```
> findPalindromesInFile('sun.txt')
> # ['did', 'a']
> ```
>
> Proposed text:
>
> ```
> findPalindromesInFile('sun.txt')
> # ['noon', 'did', 'a']
> ```

### N-3983 · rewrite (in-place edit) · priority 
- Page: https://y-rosenthal.github.io/yrThinkPython/yr/chap09_palindromes.html#yrS4=39839450-f96f-4600-b58c-dd7d79c73cab
- Id: 39839450-f96f-4600-b58c-dd7d79c73cab
- Where: 9f. Review: Palindromes › Questions › Question 4 (medium): write a function
- Written against: y-rosenthal/thinkpython@2026-12-03T06:27:07Z
- Passage: "…od. noon.txt has this one line: **[At noon the level of the river was low.]** The third example counts the pa…"
- Block: prose

> Replace this block with the proposed text below (the teacher edited it in place on the published page).
>
> The block as the teacher saw it (reconstructed Markdown):
>
> > At noon the level of the river was low.
>
> Proposed text:
>
> ```
> At noon the level of the river was low.
> ```

## Results format
```json
{"packet": "thinkpython-notes-2026-12-03T16:20:49Z",
 "results": [{"id": "<full note id>", "status": "applied|needs-author|skipped", "comment": "what you did, or the question for the author", "files": ["…"], "change": "the diff or the new text"}]}
```
