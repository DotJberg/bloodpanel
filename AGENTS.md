# BloodPanel

A fast, lightweight, cross-platform text editor, built first for **reading** code and data, much of it written by AI agents. Written in [Blood](https://github.com/anomalyco/blood).

Status: steps 1 to 4 work: it opens a file or a folder, in color, can edit, undo and save, shows what changed since Git's `HEAD`, and shows data files as tables and records and points out their format errors. Update this file when a decision changes or a command starts working. Don't document commands that haven't been run.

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
- `data.blood` (no I/O): finding rows in CSV, TSV, JSONL and JSON, moving around tables and records, and laying a record out as a page. `parquet.blood`: our own Parquet reader. `problems.blood`: format errors, and the strip that shows them.
- `view.blood` draws the text and diff and takes raw input. `list.blood` draws the file list, and `table.blood` tables.
- `disk.blood`: loading, saving, listing folders and the clipboard. `git.blood`: `HEAD`, changed files and the folder watcher. `main.blood`: startup and the window. `bench.blood`: timings.
- Rows and lines differ while a diff shows, because removed lines take up rows. Convert with `row_of`, `place_of` and `Editor.line_at`.
- Git status takes 0.1-0.2 s on 8,000 files, so `follow` runs it on its own thread, sends a `Fresh` and wakes the window.
- The `git` package reads files up to 64 MB unless told otherwise. `head_text` raises that to 512 MB. `git.status` can't be told, and fails for the whole folder when a bigger tracked file has been touched, so `look` then falls back to `look_closely`.
- After an edit, `compare_again` only compares the edited lines and the changes they touch. A new base compares everything.
- Outside work is left in `App.todo` and `Editor.todo`, and `App.perform` carries it out straight after each message, so typing and pasting stay in order.
- `Editor.data.view` is text, table or record. Only text can be edited. A record is a second, locked `Editor` in `Data.page`, so scrolling, selecting and copying are the same code. `Editor.soft` marks line breaks and indentation that copying leaves out.
- CSV, TSV, JSON, JSONL, YAML, TOML and XML are checked on opening, and again once typing has paused (`check_format`, on `Tick`). A file that's too broken for its table or records (`Data.blocked`) opens as text on the first problem. Once fixed, it goes back on saving or when the fix came from disk, never while someone is typing. A file someone chose to see as text stays text.
- Uneven CSV rows and single bad JSONL lines keep the table or records, with the problems marked. JSON only reports its first error. JSON with comments, `tsconfig`, `jsconfig` and `.vscode` files aren't called broken.
- YAML, TOML and XML are only checked (`Source.Checked`), with the official packages, and always show as text. Each reports its first error. Templates (`{{ }}`, `{% %}`) aren't checked, and a YAML `]` or quoted line that isn't indented far enough isn't an error, because most software accepts it. Compared with Ruby's Psych, Python's `tomllib` and expat on about 7,690 files from Homebrew and Blood's source, there were no false errors. The slowest took under 1 ms.
- Files that can show in more than one way have a Text, Table and Record switch in the top right corner (`draw_toggles`), and Cmd+Shift+V. Everything opens as its table or records when it can. Cmd+Shift+M, or Hide, turns the strip and marks for problems off and on.
- Drawing does no I/O. `App.ready` runs after every message and fetches the rows and columns about to show, which is why `App` knows the window's size. Anything that calls `App.on` without `App.perform`, such as `bench.blood`, has to call it too.
- The official `parquet` package can't return rows and refuses nested columns, so `parquet.blood` reads the format itself. It only reads the pages it needs. Files can be damaged, so check every number read from one: a crash would lose unsaved edits in other files. It can't read Brotli, LZ4 or encrypted files.
- Tests that call `Editor.key` directly skip tables and records. Send a `Msg.Key` instead.
- Timings from `bench.blood` on the owner's Apple silicon Mac, 1000 x 720 at 2x, three runs each. A 120 Hz frame allows 8.3 ms.

| File | First frame | Scroll, median | Scroll, 99th percentile | Typing at the top, median | Typing, 99th percentile |
|---|---|---|---|---|---|
| Rust, 102,000 lines, 7 MB | 24-44 ms | 0.6 ms | 1.6-1.8 ms | 0.6 ms | 0.9-1.6 ms |
| The same, with 34,000 changes showing | 37-47 ms | 0.9 ms | 2.4-2.6 ms | 1.0 ms | 2.8-3.2 ms |
| JSONL, 20,000 lines, 86 MB | 58-64 ms | 0.9 ms | 1.0-1.1 ms | 2.7 ms | 5.4-6.0 ms |
| The same, in Git with 2 changes showing | 108-116 ms | 0.8 ms | 1.4-2.0 ms | 2.6 ms | 5.6-5.9 ms |
| CSV table, 700,000 rows, 83 MB | 79-85 ms | 0.7 ms | 1.4-1.9 ms | | |
| Parquet table, 200,000 chats, 5 MB | 32-35 ms | 0.8 ms | 2.0-2.1 ms | | |
| Parquet table, 300 columns, 15 MB | 32-34 ms | 0.8 ms | 1.1-2.1 ms | | |

These were taken before files were checked for format errors. The check adds about 5 ms to opening the 86 MB JSONL file, measured while the Mac was busy. Retake the table when it's idle.

Going to the next record of that JSONL file takes 0.7 ms (median) and 2.0-2.3 ms (99th percentile).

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
