# How BloodPanel works

Only what spans several files. The rest is in the comments next to the code.

## One round

The main loop in `main.blood` does the same thing for every key, click and piece of news:

1. Raw input becomes a `Msg` (`view.blood`, `table.blood` and `list.blood`).
2. `App.on` changes the state. It does no I/O, and leaves outside work in `App.todo` or `Editor.todo`.
3. `App.perform` in `disk.blood` carries that out straight away, so typing and pasting stay in order. It ends by calling `App.ready`, which fetches the rows, columns and matches that are about to show, and lays out a page.
4. `draw` only draws what's there. This is why `App` knows the window's size.

Tests and `bench.blood` do the same without a window.

## Threads and processes

- **Git and the folder** (`follow` in `git.blood`): looks at Git status again when something changes, because that takes too long for a frame.
- **Searching** (`seek.blood`): answers in parts, and drops a question as soon as there's a newer one.
- **Pictures** (`picture.blood`): a second BloodPanel process reads each one (`--picture`), because a broken picture that crashed this one would lose unsaved edits.
- **Requests from the command line** (`hear_calls` in `call.blood`): `bp` leaves a note for the window that has the folder open, and ends once the window has taken it. A lock on a file says which folders are open.
- **Dialogs on Linux** (`ask_for` in `system.blood`): `zenity` or `kdialog`, which would otherwise freeze the window.

Each sends what it found through a channel and wakes the window, and the main loop turns that into a `Msg`.

Every window is a process of its own, so `App.root` is only ever set once. A folder that is already open gets no second window from the command line, unless that has `--wait`. Started from a terminal or by an agent, BloodPanel starts a copy of itself and ends, because Ctrl+C, or an agent that gives up waiting, would lose unsaved edits. `--wait` keeps it there, for programs such as Git. On Windows, `bp.exe` is the same program marked as a console program (`release/windows.ps1`), because shells only wait for what those print.

## One file, several views

`Editor` is one open file, and `Editor.data.view` is text, a table, a record or a page. Only text can be edited. A record and a page are each a second, locked `Editor` in `Data.page`, so scrolling, selecting, copying and searching are the same code.

Parquet has no text, so `parquet.blood` reads only the parts that show, and searching it gives rows and columns in place of bytes.

## What the official packages can't do yet

Look here again after upgrading Blood. Something may have become unnecessary.

- A `ui` text node has one color ([blood#12612](https://github.com/anomalyco/blood/issues/12612)), so `draw_code` paints each piece. Painted text has no selection, copying or screen reader support, so BloodPanel adds its own. Screen readers only get the text that shows.
- On Linux, `ui` can't scroll sideways with a touchpad, and has no screen reader support, no color emoji, and no input methods on Wayland. It can't draw a title bar either, which GNOME leaves to the program, so there BloodPanel goes through X11.
- `ui.desktop` does nothing on Linux.
- `objc` is refused outside Blood itself, so `menu.blood` talks to Objective-C's library directly.
- `parquet` can't return rows and refuses nested columns. Ours can't read Brotli, LZ4 or encrypted files.
- `git.status` fails for a whole folder when a tracked file over 64 MB has been touched, so `look` then falls back to `look_closely`.
- `svg` leaves out text, stylesheets and pictures, so on Linux and Windows a drawing with any of those shows its description instead. `image` can't read AVIF, ICO or HEIC, which only the Mac can turn into something else.
- Blood's own HTTPS isn't ready for production, so pictures come through the system's `curl`.
