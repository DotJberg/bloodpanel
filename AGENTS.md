# BloodPanel

A fast, lightweight, cross-platform desktop app for **reading** code, mostly code written by AI agents. Written in [Blood](https://github.com/anomalyco/blood).

Status: no code yet. Update this file when a decision changes or a command starts working. Don't document commands that haven't been run.

## Product rules

- It is a reader, not an editor. No text editing, extensions or debugger.
- Speed is the main feature: startup, scrolling and search. Measure before claiming a number, and record how it was measured.
- Every text file opens. Unsupported languages show as plain text, never as an error.
- Never modify files in the project being viewed.
- macOS on Apple silicon first, then Linux. Windows comes later, because Blood's support there is experimental.

## Build order

1. **Prove the text view.** Open one real file from the command line, in color, in a monospace font, with smooth scrolling.
2. Changed files, diffs and search.
3. Open at a given line from other apps, such as T3 Code.
4. Explain selected code, and send comments back to an agent.

Finish and check each step before starting the next.

**Main risk, in step 1:** the README for Blood's `ui` package doesn't document several text colors on one line, or choosing a monospace font. Settle this before building anything on top of it.

## Working in Blood

Blood is pre-alpha and changes often, so don't write it from memory.

- Read Blood's own [guide](https://github.com/anomalyco/blood/tree/dev/docs/guide) and [agent skill](https://github.com/anomalyco/blood/tree/dev/skills/blood) first. `blood guide` has the same topics offline.
- Run `blood pkg search` before writing a helper. Likely packages: `ui`, `syntax`, `tree_sitter` (alpha), `git`, `diff`, `watch`, `walk`.
- Pin the compiler version, and upgrade it in its own commit.
- Run `blood check` and `blood test` before calling work done.

## Conventions

- The product is **BloodPanel**. The command, package and repo are `bloodpanel`.
- Prefer the simplest thing that works. No new dependency for something a few lines can do.
- Logo files are in `assets/logo`. Sizes from 16 to 48 px are separate drawings, so don't scale the large icon down to make them.
- Colors: red `#E0222F`, off-white `#F4EFEA`, black `#0F0E10`.
- This is an independent project. Don't suggest that it is made or endorsed by Anomaly.
