# BloodPanel

A fast, lightweight, cross-platform text editor, built first for **reading** code and data, much of it written by AI agents. Written in [Blood](https://github.com/anomalyco/blood).

Status: step 1 works: one file, in color, with scrolling, selection and copy. It can't edit yet. Update this file when a decision changes or a command starts working. Don't document commands that haven't been run.

## Commands

```sh
blood check && blood test && blood lint
blood build -o bloodpanel
./bloodpanel FILE
./bloodpanel FILE --screenshot out.png     # draw one frame offscreen, to check it without a window
blood build bloodpanel.bench.main -o /tmp/bloodpanel-bench && /tmp/bloodpanel-bench FILE
```

- `buffer.blood`: text, lines and columns, with no I/O. `main.blood`: window, input and drawing. `bench.blood`: timings.
- Step 1 timings, from `bench.blood` on the owner's Apple silicon Mac, 1000 x 720 at 2x, three runs each. A 120 Hz frame allows 8.3 ms.

| File | First frame | Scroll, 99th percentile | Jump to end |
|---|---|---|---|
| Rust, 102,000 lines, 7 MB | 24-42 ms | 2.5-2.9 ms | 32-44 ms |
| JSONL, 20,000 lines, 86 MB | 74-82 ms | 3.2-3.3 ms | 2-3 ms |

These are times inside the process, drawn offscreen, so they leave out process launch and the display.

## Product rules

- Reading comes first, but it is a real text editor: typing, undo, find and save must work the way people expect. No extensions or debugger.
- It is for people. No AI features for now: no chat, no sending comments to agents.
- It follows Git. Changes show against `HEAD` in the gutter, the file list and a diff view, like VS Code, and update when files change on disk.
- It reads the data formats used with LLMs well: JSON, JSONL/NDJSON, CSV, TSV, YAML, TOML, XML, Markdown and Parquet. Large files must stay fast.
- Speed is the main feature: startup, scrolling and search. Measure before claiming a number, and record how it was measured.
- Every text file opens. Unsupported languages show as plain text, never as an error.
- Only write to a file when the user saves it. Never lose unsaved edits, and never silently overwrite a file that changed on disk. Never change Git state.
- macOS on Apple silicon first, then Windows, then Linux. Blood's Windows support is experimental, so test there early. No mobile versions.
- It is a standard desktop app, installed like VS Code: a normal download or a Homebrew cask, which also adds the `bloodpanel` command. Not in the Mac App Store.

## Build order

1. **Prove the text view.** Open one real file from the command line, in color, in a monospace font, with smooth scrolling, selection and copy.
2. Editing: typing, undo, paste, save, and files that change on disk.
3. Folder view and Git: file tree, changed files, gutter marks and diffs.
4. Data views: tables for CSV, TSV and Parquet, and one record at a time for JSONL.
5. Search for files and text, and `--goto file:line:col` so other apps, such as T3 Code, can open a line.
6. Release, when the owner says it's ready: signed macOS build with a Homebrew cask, a Windows installer and a Linux build.

Finish and check each step before starting the next.

A `ui` text node has one color ([blood#12612](https://github.com/anomalyco/blood/issues/12612)), so `draw_code` places each colored piece with `View.paint_text`. Painted text has no selection, copy or screen reader support, so BloodPanel adds its own. Screen readers only get the visible text so far.

## Working in Blood

Blood is pre-alpha and changes often, so don't write it from memory.

- Read Blood's own [guide](https://github.com/anomalyco/blood/tree/dev/docs/guide) and [agent skill](https://github.com/anomalyco/blood/tree/dev/skills/blood) first. `blood guide` has the same topics offline.
- Run `blood pkg search` before writing a helper. Likely packages: `ui`, `ui.doc` (text and undo), `syntax`, `git`, `diff`, `watch`, `walk`, `csv`, `parquet` (alpha).
- Pin the compiler version, and upgrade it in its own commit.
- Run `blood check` and `blood test` before calling work done.

## Conventions

- The product is **BloodPanel**. The command, package and repo are `bloodpanel`.
- Prefer the simplest thing that works. No new dependency for something a few lines can do.
- Logo files are in `assets/logo`. Sizes from 16 to 48 px are separate drawings, so don't scale the large icon down to make them.
- Colors: red `#E0222F`, off-white `#F4EFEA`, black `#0F0E10`.
- This is an independent project. Don't suggest that it is made or endorsed by Anomaly.
