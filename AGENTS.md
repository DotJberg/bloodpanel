# BloodPanel

A fast, lightweight text editor for macOS, Windows and Linux, built first for **reading** code and data, much of it written by AI agents. Written in [Blood](https://github.com/anomalyco/blood). [README.md](README.md) lists what it does.

## Where things are

- **What a file is for:** its first lines say so: `head -n 3 *.blood`. Why something works the way it does is in the comment above it.
- **How the parts work together:** [docs/architecture.md](docs/architecture.md). Read it before moving code between files, or adding a thread or anything that reads or writes files.
- **Setting up a computer, building the downloads, releasing:** [docs/releasing.md](docs/releasing.md)
- **Blood itself:** it's pre-alpha and changes often, so don't write it from memory. Read its [guide](https://github.com/anomalyco/blood/tree/dev/docs/guide) (or `blood guide`) and [agent skill](https://github.com/anomalyco/blood/tree/dev/skills/blood) first.

Keep this file to about a page: rules, commands and links. Details go in a comment next to the code. Don't describe features, copy lists out of the code, or write down timings here or in `docs/`. Don't document commands that haven't been run.

## Commands

```sh
blood check && blood lint
blood test --skip-tag slow & blood test --tag slow & wait    # all the tests, side by side
blood build -o bloodpanel
./bloodpanel [FOLDER] [FILE:LINE:COLUMN | FILE:FIRST-LAST]...     # what people type as `bp`
./bloodpanel FILE_OR_FOLDER --screenshot out.png     # draws one frame, to look at without a window
blood build bloodpanel.bench.main -o /tmp/bloodpanel-bench && /tmp/bloodpanel-bench FILE     # or FOLDER WORD
```

Before calling work done, `blood check`, `blood lint` and all the tests have to pass. After changing how something looks, look at a screenshot in both themes, also at 540 points wide. After changing something that runs on every key or frame, time it with the bench before and after.

When running the app to test it, set `HOME` to another folder (on Windows `APPDATA` and `USERPROFILE`), so the owner's settings stay as they are.

## Product rules

- Reading comes first, but it is a real text editor: typing, undo, find and save must work the way people expect.
- No AI features, extensions or debugger. Agents can point at code through `bp`, but never edit, save or press anything in BloodPanel.
- Never lose unsaved edits. Only write to a file when the user saves it, and never silently overwrite one that changed on disk.
- Never change Git state.
- Every text file opens. What BloodPanel doesn't know shows as plain text, never as an error.
- Speed is the main feature: startup, scrolling and search. Large files must stay fast. Measure before claiming a number.
- Files and pages can come from anywhere, so don't trust what's in them. A crash would lose edits in every other open file.
- It's a normal download from the website, or on the Mac also a Homebrew cask from our own tap. No app stores or other package managers, and no mobile versions.

## Rules for the code

- Prefer the simplest thing that works. No new dependency for something a few lines can do.
- Only use packages from `anomalyco/blood` itself (`source: .Blood` in `package.blood`). Run `blood pkg search` before writing a helper. If there's nothing suitable, write it here. No packages from anyone else.
- Pin the compiler version, and upgrade it in its own commit.
- Files that say "No I/O" stay that way. They leave outside work in `App.todo` or `Editor.todo`, and drawing never reads or writes anything.
- Save through `write` in `disk.blood`. `Fs.write` and Blood's atomic writes replace symlinks and split hard links. Use `stat_real` to check on a file, because `Fs.stat` describes a link.
- What differs between systems goes in `system.blood`. Everywhere else, write keys and labels the Mac's way (`⌘`, `mods.cmd`) and paths with forward slashes.
- A function that only one system has needs `std.os.target() is .MacOs` (or the other system) written out around it. With `MAC`, the other systems' programs still ask for it.
- `App.at` is `NO_FILE` when no file is open, so check it before using it.
- Rows on screen and lines in the file differ while a diff shows. Convert with `place_of` and `Editor.line_at`.
- Shortcuts for the whole window go in both `draw` and `window_key`, or the text takes them first.
- In one `ui` node, every `paint_rect` is drawn under every `paint_text`, so a rectangle can't cover text. Draw only the part that should show.
- Tests send a `Msg.Key`. Calling `Editor.key` directly skips tables and records.

## Names and looks

- The product is **BloodPanel**. The command is `bp`, and the package, program file and repo are `bloodpanel`.
- This is an independent project. Don't suggest that it is made or endorsed by Anomaly.
- Brand colors: red `#E0222F`, off-white `#F4EFEA`, black `#0F0E10`. In the app, red is only for the one main thing to do, the cursor and keywords in code. `looks.blood` has the rest, and `looks_tests.blood` checks that text can be read on it, so add new pairs there.
- Logo files are in `assets/logo`. Sizes from 16 to 48 px are separate drawings, so don't scale the large icon down to make them.

## Only when the owner asks

- Releasing, or publishing anything.
- GitHub Actions: minutes are limited and there are no workflows. One may only have a manual trigger (`workflow_dispatch`).
