# BloodPanel

A fast, lightweight, cross-platform text editor, built first for **reading** code and data, much of it written by AI agents. Written in [Blood](https://github.com/anomalyco/blood).

Status: steps 1 to 3 work: it opens a file or a folder, in color, can edit, undo and save, and shows what changed since Git's `HEAD`. Update this file when a decision changes or a command starts working. Don't document commands that haven't been run.

## Commands

```sh
blood check && blood test && blood lint
blood test --skip-tag slow & blood test --tag slow & wait    # the same tests, side by side
blood build -o bloodpanel
./bloodpanel FILE_OR_FOLDER
./bloodpanel FILE_OR_FOLDER --screenshot out.png     # draw one frame offscreen, to check it without a window
blood build bloodpanel.bench.main -o /tmp/bloodpanel-bench && /tmp/bloodpanel-bench FILE [WIDTH]
```

- No I/O: `buffer.blood` (text, undo, lines and columns), `changes.blood` (comparing two versions, which row shows what, and conflict markers), `editor.blood` (one open file and its keys), `app.blood` (the window: open files, file list, closing).
- `view.blood` draws the text and diff and takes raw input. `list.blood` draws the file list.
- `disk.blood`: loading, saving, listing folders and the clipboard. `git.blood`: `HEAD`, changed files and the folder watcher. `main.blood`: startup and the window. `bench.blood`: timings.
- Rows and lines differ while a diff shows, because removed lines take up rows. Convert with `row_of`, `place_of` and `Editor.line_at`.
- Git status takes 0.1-0.2 s on 8,000 files, so `follow` runs it on its own thread, sends a `Fresh` and wakes the window.
- The `git` package reads files up to 64 MB unless told otherwise. `head_text` raises that to 512 MB. `git.status` can't be told, and fails for the whole folder when a bigger tracked file has been touched, so `look` then falls back to `look_closely`.
- After an edit, `compare_again` only compares the edited lines and the changes they touch. A new base compares everything.
- Outside work is left in `App.todo` and `Editor.todo`, and `App.perform` carries it out straight after each message, so typing and pasting stay in order.
- Timings from `bench.blood` on the owner's Apple silicon Mac, 1000 x 720 at 2x, three runs each. A 120 Hz frame allows 8.3 ms.

| File | First frame | Scroll, median | Scroll, 99th percentile | Typing at the top, median | Typing, 99th percentile |
|---|---|---|---|---|---|
| Rust, 102,000 lines, 7 MB | 31-39 ms | 1.8-1.9 ms | 2.6-2.8 ms | 2.1 ms | 3.1-5.6 ms |
| The same, with 34,000 changes showing | 44-50 ms | 3.1 ms | 4.1 ms | 3.8 ms | 4.8-5.0 ms |
| JSONL, 20,000 lines, 86 MB | 66-77 ms | 2.2 ms | 3.1 ms | 6.1 ms | 7.7-10.5 ms |
| The same, in Git with 2 changes showing | 131-141 ms | 2.6 ms | 3.5-3.6 ms | 6.6 ms | 9.1-10.3 ms |

These are times inside the process, drawn offscreen, so they leave out process launch and the display.

## Product rules

- Reading comes first, but it is a real text editor: typing, undo, find and save must work the way people expect. No extensions or debugger.
- It is for people. No AI features for now: no chat, no sending comments to agents.
- It follows Git. Changes show against `HEAD` in the gutter, the file list and a diff view, like VS Code, and update when files change on disk.
- It reads the data formats used with LLMs well: JSON, JSONL/NDJSON, CSV, TSV, YAML, TOML, XML, Markdown and Parquet. Large files must stay fast.
- Speed is the main feature: startup, scrolling and search. Measure before claiming a number, and record how it was measured.
- Every text file opens. Unsupported languages show as plain text, never as an error.
- Only write to a file when the user saves it. Never lose unsaved edits, and never silently overwrite a file that changed on disk. Never change Git state.
- macOS on Apple silicon first, then Windows, then Linux. Blood's Windows support is experimental. No mobile versions. Build the features first, then settle the looks, then work on other platforms.
- It is a standard desktop app, installed like VS Code: a normal download or a Homebrew cask, which also adds the `bloodpanel` command. Not in the Mac App Store.

## Build order

1. **Prove the text view.** Open one real file from the command line, in color, in a monospace font, with smooth scrolling, selection and copy.
2. Editing: typing, undo, paste, save, and files that change on disk.
3. Folder view and Git: file tree, changed files, gutter marks and diffs.
4. Data views: tables for CSV, TSV and Parquet, and one record at a time for JSONL.
5. Search for files and text, and `--goto file:line:col` so other apps, such as T3 Code, can open a line.
6. Release, when the owner says it's ready: signed macOS build with a Homebrew cask, a Windows installer and a Linux build.

Finish and check each step before starting the next.

GitHub Actions minutes are limited. Until the first release, workflows may only have a manual trigger (`workflow_dispatch`), and nobody should start one.

A `ui` text node has one color ([blood#12612](https://github.com/anomalyco/blood/issues/12612)), so `draw_code` places each colored piece with `View.paint_text`. Painted text has no selection, copy or screen reader support, so BloodPanel adds its own. Screen readers only get the visible text so far.

## Working in Blood

Blood is pre-alpha and changes often, so don't write it from memory.

- Read Blood's own [guide](https://github.com/anomalyco/blood/tree/dev/docs/guide) and [agent skill](https://github.com/anomalyco/blood/tree/dev/skills/blood) first. `blood guide` has the same topics offline.
- Run `blood pkg search` before writing a helper. Likely packages: `ui`, `ui.doc` (text and undo), `syntax`, `git`, `diff`, `watch`, `walk`, `csv`, `parquet` (alpha).
- Saving: Blood's atomic writes replace symlinks and split hard links, and `Fs.write` does too. Use `write` in `disk.blood`, which handles both and keeps permissions.
- `Fs.stat` describes a link, not the file it points to. Use `stat_real` in `disk.blood` to check on a file.
- Pin the compiler version, and upgrade it in its own commit.
- Run `blood check` and `blood test` before calling work done.

## Conventions

- The product is **BloodPanel**. The command, package and repo are `bloodpanel`.
- Only use packages from `anomalyco/blood` itself (`source: .Blood` in `package.blood`). If it has nothing suitable, write it here. No packages from anyone else, because Blood is too new to rely on them.
- Prefer the simplest thing that works. No new dependency for something a few lines can do.
- Logo files are in `assets/logo`. Sizes from 16 to 48 px are separate drawings, so don't scale the large icon down to make them.
- Colors: red `#E0222F`, off-white `#F4EFEA`, black `#0F0E10`.
- This is an independent project. Don't suggest that it is made or endorsed by Anomaly.
