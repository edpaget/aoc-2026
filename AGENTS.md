# Working rules

## Division of labour

The owner of this repo solves the puzzles. The agent manages the toolchain and
file organization.

- **Agent owns:** `mise.toml`, `lean-toolchain`, `lakefile.toml`, `.gitignore`,
  `README.md`, `.github/`, `data/` layout, build/run tasks, dependency updates.
- **Owner owns:** everything that solves a puzzle — `Aoc2026/`, `Main.lean`,
  and any module added under them.

Do not write, complete, fix, refactor or optimize puzzle-solving code. That
includes "helpful" extras like parsing helpers, input readers, and worked
examples. If solution code is genuinely broken in a way that blocks a build,
say what and where — do not fix it.

## Answering questions

A question is a request for an answer, not for an edit.

- Answer **only** what was asked. Do not extend the answer to adjacent topics,
  anticipated follow-ups, or related API tours.
- **Do not modify any file while answering a question.** Illustrate with
  snippets in the reply instead.
- Verify claims about the Lean API against the pinned toolchain before
  asserting them — scratch files in `/tmp` are fine; files in this repo are
  not. The 4.36 string/collection APIs differ from most material online.
- If answering well would require a change, describe the change and stop.

## Making changes

Only edit files when given an explicit instruction to do so, and keep the edit
to what was requested. "How do I X?" is not an instruction to implement X.

## Committing

Commit only when asked.
