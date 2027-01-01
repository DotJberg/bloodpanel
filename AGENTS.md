# BloodPanel

A fast, lightweight, cross-platform text editor, built first for **reading** code and data, much of it written by AI agents. Written in [Blood](https://github.com/anomalyco/blood).

Status: 0.1.0 is out, since January 1, 2027. It opens a file or a folder, in color, can edit, undo and save, shows what changed since Git's `HEAD`, shows data files as tables and records, points out their format errors, finds files and text, replaces text in a file or a folder, and shows Markdown as a page with its pictures. It has tabs, settings, and a dark and a light theme. Update this file when a decision changes or a command starts working. Don't document commands that haven't been run.

## Commands

```sh
blood check && blood test && blood lint
blood test --skip-tag slow & blood test --tag slow & wait    # the same tests, side by side
blood build -o bloodpanel
./bloodpanel                                         # the first screen, to choose a file or a folder
./bloodpanel FILE_OR_FOLDER
./bloodpanel [FILE_OR_FOLDER] --goto FILE:LINE:COLUMN     # both count from 1, and can be left out
./bloodpanel FILE_OR_FOLDER --screenshot out.png     # draw one frame offscreen, to check it without a window
blood build bloodpanel.bench.main -o /tmp/bloodpanel-bench && /tmp/bloodpanel-bench FILE [WIDTH]
/tmp/bloodpanel-bench FOLDER WORD     # times a folder search
release/mac.sh                        # BloodPanel.app and its .dmg, in release/out
release/linux.sh                      # the .deb, .AppImage and .tar.gz, in release/out (on Linux)
```

On Linux, the same commands work once these are installed (Ubuntu 26.04, with Clang 21), and the official `wgpu-native` v29 is unpacked into `/usr/local`:

```sh
sudo apt-get install -y libwayland-dev libxkbcommon-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev libxcb-randr0-dev zenity
# wgpu-linux-x86_64-release.zip from github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1:
# libwgpu_native.so into /usr/local/lib, webgpu.h and wgpu.h into /usr/local/include/webgpu, then
sudo ldconfig
```

On Windows 11, the same commands work in PowerShell or Git Bash once these are installed, all of them without an administrator except Visual Studio:

- Blood, from its own installer.
- LLVM's `clang` and `lld-link` (23.1.7), on the `PATH` while building. Blood finds the C++ tools and the Windows SDK from Visual Studio 2022 by itself.
- Inno Setup 6, only for the installer.

```powershell
blood build -o bloodpanel.exe
powershell -ExecutionPolicy Bypass -File release\windows.ps1     # makes release\out\BloodPanel-windows-x64-setup.exe
```

- `release/mac.sh` signs the app and has Apple check it when `SIGN` and `NOTARY` are set, as the script says. Apple's check takes a few minutes. The owner's Mac has both: the certificate (until January 31, 2028) and the profile `bloodpanel` are in its keychain. Without them the app only runs on the Mac that made it. `release/Info.plist` lists BloodPanel under Open With for text, data and folders, and never as the default.
- `release/linux.sh` also needs `sudo apt-get install -y patchelf dpkg-dev unzip desktop-file-utils appstream`. It downloads `wgpu-native`, `appimagetool` and the AppImage runtime, and checks them against the SHA-256 in the script. The same commit gives the same files.
- The Linux downloads need glibc 2.38: Ubuntu 24.04, Debian 13, or Fedora 39 and later. Tried in clean containers of Ubuntu 24.04 and 26.04, Debian 13 and Fedora 45. Ubuntu 22.04 and Debian 12 are too old, and apt refuses there. `__isoc23_strtol` in Blood's own C code and the bundled `libxkbcommon` are what ask for 2.38.
- They're built with `BLOOD_CPU=generic`, for every 64-bit Intel or AMD processor. Blood's default needs one from about 2013. In `bench.blood` both are equally fast, except that looking for a rare word in 83 MB takes 17-18 ms instead of 7.
- `libwgpu_native.so` is next to the program, which finds it by an rpath of `$ORIGIN`. Blood refuses that in `ld_flags` on Linux, so patchelf sets it. The AppImage and the .tar.gz also bring `libxkbcommon` and `libxcb-randr`, which AppImage's excludelist doesn't count on. The rest comes with every desktop, except perhaps a Vulkan driver, which `ui` can't do without.
- Linux has no way to say "only for Open With". Without a list of defaults, a system gives a file to the first `.desktop` name in the alphabet. So `bloodpanel.desktop` names no kinds of files, and a hidden `zz-bloodpanel-open-with.desktop` does. BloodPanel still gets kinds that no other program opens, such as Parquet.
- The window is `bloodpanel` on Wayland (from its first title) and `Bloodpanel` in X11's WM_CLASS (from the program's file name), so `bloodpanel.desktop` and the program have to keep their names.
- All three put the licences of Blood and what it's made from into the download, because those ask for it.
- Finder hands files to a running app, not on the command line. `hear_files` in `menu.blood` listens for them, and the main loop takes one each round (`next_heard`). To test it, `open -n --env HOME=OTHER -a APP FILE`.
- From a terminal, BloodPanel starts a copy of itself and gives the terminal back (`start`), because Ctrl+C would lose unsaved edits. `--wait` keeps it there, for programs such as Git. Without a terminal, as from T3 Code, it always stays. On Linux the copy's errors still reach the terminal, because that's where it says that there is no Vulkan driver. On Windows, `at_terminal` also recognises Git Bash's terminal, which is a pipe, because closing that one took unsaved edits with it. cmd never waits for a window program, so `--wait` only holds its prompt as `start /wait bloodpanel --wait FILE`. When testing Git's `core.editor`, clear `GIT_EDITOR`, which comes first.
- No I/O: `buffer.blood` (text, undo, lines and columns), `changes.blood` (comparing two versions, which row shows what, and conflict markers), `editor.blood` (one open file and its keys), `app.blood` (the window: open files, file list, closing).
- `data.blood` (no I/O): finding rows in CSV, TSV, JSONL and JSON, moving around tables and records, and laying a record out as a page. `parquet.blood`: our own Parquet reader. `problems.blood`: format errors, and the strip that shows them.
- `find.blood` (no I/O): finding and replacing text in one file, regexes, and `--goto`. `search.blood` (no I/O): the view that searches the folder and replaces in it. `seek.blood`: the thread that does it.
- `view.blood` draws the title strip, text and diff and takes raw input. `list.blood` draws the file list, and `table.blood` tables.
- `looks.blood`: both themes' colors, and the buttons and icons everything shares. `looks_tests.blood` checks that text has a contrast of at least 4.5:1 on everything it's drawn on, so add new pairs there. `page.blood`: Markdown as a page. `picture.blood`: the pictures on it.
- `scroll.blood` (no I/O): the strip on the right, with the handle and marks for changes, matches and problems. `menu.blood`: the Mac's menu bar.
- `tabs.blood` (no I/O): the tabs. `settings.blood` (no I/O): the settings popup.
- `start.blood` (no I/O): the first screen, and what shows beside the file list while no file is open.
- `disk.blood`: loading, saving, listing folders and the clipboard. `git.blood`: `HEAD`, changed files and the folder watcher. `main.blood`: startup and the window. `bench.blood`: timings.
- `release/`: what makes each download. `system.blood`: what differs between systems. `system_tests.blood` checks it. Everywhere else, keys and labels are written the Mac's way (`⌘`, `mods.cmd`), and `spell`, `mac_key`, `ctrl_and` and `wheel` turn them into what Linux and Windows have. A function that only one system has needs `std.os.target() is .MacOs` written out around it, because with `MAC` the other system's program still asks for it. To check the Mac version without a Mac, `blood build --emit ir --target aarch64-apple-darwin -o DIR` compiles it without linking, and its `declare` lines are the outside functions it needs.
- On the Mac, macOS keeps the top 32 points of the window for dragging it, so nothing there can be clicked. That strip (`TITLE_H`) only holds the title, which is the file's path (`App.title`), cut at the start when it's long. Every button goes below it.
- The file list has two tabs, Files and Changes. Changes groups what Git reports, and opening a file from it shows the text with its diff.
- Settings (Cmd+, or the button under the file list) holds the theme, which follows macOS unless someone chooses one, and whether pages show pictures from the web. Both are saved, with the text size, in `~/Library/Application Support/BloodPanel/settings.json`. Set `HOME` to another folder when testing, so the owner's settings stay as they are.
- On Linux the settings are in `$XDG_CONFIG_HOME/bloodpanel` or `~/.config/bloodpanel`. The theme follows GNOME's `color-scheme` or KDE's color scheme. When testing that with `gsettings`, start `dbus-run-session` itself with the other `HOME`, or it changes the real setting.
- Loading the icons (SF Symbols) takes about 35 ms, so the first frame leaves room for them and the second draws them (`App.icons`).
- `App.tabs` holds paths, and `App.files` what's open. Looking at a file puts it in one shared tab, in italics (`App.preview`), which the next file takes over. A second click or an edit keeps it. A file whose shared tab was taken over stays in `App.files` with its place, and closing a tab lets go of the file.
- `App.at` is `NO_FILE` when no file is open, so check it before using it. Closing something with unsaved edits asks first (`Closing`).
- Cmd+W closes the tab, or the window when no file is open, which is why the window is `tabbed`. Cmd+Shift+T opens the last closed one, and Ctrl+Tab, Cmd+Shift+[ and ], Cmd+Option+Left and Right, and Cmd+1 to 9 go to another.
- F7 and Shift+F7, or the arrows in the header, go through every change in the file and then on to the next file that Git lists (`App.next_file`), in the order of the Changes tab, and around the end. New and deleted files count as one stop, and a file that can't be opened is skipped. `App.left_off` is where to go on from after the file on screen stops being listed.
- A folder opens on its first change once Git has answered, unless someone has already gone somewhere (`App.starting`).
- The tabs and what belongs to the file share one row. Under 700 points (`ONE_ROW_W`) that gets a row of its own. It says less when there's less room, in four steps (`App.fit_controls`), which guess widths in `controls_w`, so change that together with `draw_controls`. Check it at 540 points.
- Opening a file unfolds its folders in the list and scrolls to it (`find_in_list`).
- The scroll strip only draws when a file doesn't fit. Each of its marks looks up what's in its part of the file with binary searches (`marks_in`), so a million matches cost as much as a few.
- Cmd+Plus, Cmd+Minus and Cmd+0 change the size of text, tables and pages (`App.pt`), which is saved in the settings. Everything around them keeps its size. Get heights from `Geo.line`, `row` and `head`, never from a constant.
- On Linux there is no menu bar, and no strip for the title (`TITLE_H` is 0): the path is in the window's own title bar. Blood names the app after the first title on Wayland, so the first one is always "BloodPanel".
- On Linux, Cmd is Ctrl and Option is Alt. Ctrl+Left and Right, and Ctrl+Backspace and Delete, go by words, Ctrl+Home and End go to both ends, and Ctrl+Y is redo. Shortcuts that differ: Ctrl+H replaces (also Ctrl+Alt+F), Shift+F3 finds the previous one (Ctrl+Shift+G opens Changes), Ctrl+O opens a file and Ctrl+Shift+O a folder, Ctrl+PageUp and PageDown change tabs, and Shift and the wheel scroll sideways.
- SF Symbols don't exist on Linux, so `lines_for` has a line drawing for each icon. A test fails when a new icon has none.
- `ui` draws only the fonts it's given, so `font_files` asks `fc-match` for an italic and a Chinese, Japanese and Korean one, and `face_for` picks it for text that needs it. There are no color emoji.
- `ui.desktop` does nothing on Linux (Blood 0.0.30). `zenity` or `kdialog` asks for a file or a folder, on a thread of its own, and `xdg-open` opens links.
- GNOME gives Wayland windows no title bar, and `ui` can't draw or drag its own, so there BloodPanel goes through X11 (`choose_display`). Everywhere else it uses Wayland when there is one.
- glibc gives memory over 32 MB back after every edit, which made each key take 53 ms in an 83 MB file. `keep_memory` raises that to 512 MB, and it takes 10 ms. It has to run just before the window opens, because Blood sets its own limit until there are threads.
- Inside the app every path has forward slashes, on Windows too. `slashed` turns what comes in from Windows around, and `native` writes a path the Windows way to show it or hand it over. A whole drive is `C:`, which means something else to Windows, so give folders to the system through `folder_at`. `full_path` also finds the real upper and lower case, because Windows opens a file under any.
- The Windows settings are in `%APPDATA%\BloodPanel`, and the theme follows `AppsUseLightTheme`. When testing, set `APPDATA` and `USERPROFILE` to other folders.
- On Windows the program belongs to no console, so none opens with it. `find_terminal` joins the one it was started from to show an error there.
- On Windows, saving writes a new file next to the old one and has `ReplaceFileW` swap them, which keeps permissions, attributes and streams. Hard links, and files that another program holds open, are written in place. Making a symlink there needs an administrator or Developer Mode, so tests use `linked_to` and go on without.
- With `core.autocrlf`, Git status lists files that only differ in line endings. `drop_endings` leaves those out on Windows, whatever the setting is.
- A page can only name pictures and files on its own drive or share on Windows (`on_drive`), because Windows sends the person's login along to any computer that it asks for a file.
- Windows' file dialog can't choose files and folders at once, so Ctrl+O is for files and Ctrl+Shift+O for folders, as on Linux.
- `package.blood` links `libvcruntime`, because a new Windows doesn't have `VCRUNTIME140.dll`. Everything else the program needs comes with Windows 10 and 11.
- Blood builds for processors with AVX2 unless told otherwise, and crashes on others. `release/windows.ps1` sets `BLOOD_CPU=generic`, which was as fast in every timing below.
- The installer (`release/windows.iss`) is for one person, adds its folder to their `PATH`, and refuses to run while BloodPanel is open, so nobody loses an edit. Settings stay when it's uninstalled. It isn't signed, so a downloaded one shows "Windows protected your PC", and "Run anyway" is behind "More info".
- What `ui` can't do on Linux yet: scroll sideways with a touchpad, screen readers, and typing Chinese, Japanese or Korean with an input method on Wayland.
- Every item in the menu bar presses its own shortcut, so menus and keys can't differ. A test checks that each one does something. `menu.blood` talks to Objective-C's library directly, because Blood 0.0.28 refuses its `objc` package in other projects.
- Cmd+O asks for a file or a folder (`App.pick`, with `ui.desktop.open_files`, which only macOS can do for both at once). A folder takes over a window with nothing open. Otherwise it gets its own window, which is another process (`another`), so `App.root` is only ever set once.
- `recent`, next to `settings.json`, holds the last eight files and folders that were opened, one on each line. Folders end in a slash.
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
- `.md` and `.markdown` files open as a page, up to 4 MB (`PAPER_BYTES`). Larger ones open as text, with the same switch. From Changes, a folder search or `--goto`, they open as text. The page is a locked `Editor` in `Data.page`, and `Paper.spots` ties places on it to places in the file, so switching keeps the place.
- The page is parsed by the official `md` package. Bold italic shows as bold, and HTML tags other than the common ones are left out.
- A second BloodPanel process reads each picture (`--picture`, only for itself), because one that crashed this process would lose unsaved edits. Six run at once. A picture's description shows until it's here, and when it can't be shown. Text stays where it was when a picture arrives above it.
- The `image` package reads PNG, JPEG, GIF, WebP and BMP. macOS's `sips` turns SVG, HEIC and the rest into PNG. On Linux the `svg` package draws SVG, except drawings with text, a stylesheet or a picture inside (most badges), which would lose them, so they keep their description. So do AVIF, ICO and HEIC. Only the first frame of a GIF shows.
- Pictures from the web always come over HTTPS, with the system's `curl`, because Blood's own HTTPS says it isn't ready for production. Pictures are at most 32 MB.
- `App.todo` is `LookAround` once a second, which also fetches pictures again when their file changed.
- Laying out a page needs the window to measure text, so `App.ready_page` does it after `App.ready`.
- Links on a page open headings, other files, and `http`, `https` and `mailto` in their own app. Any other kind is refused, because the file may come from anywhere. Back is Cmd+[.
- Drawing does no I/O. `App.ready` runs after every message and fetches the rows and columns about to show, which is why `App` knows the window's size. Anything that calls `App.on` without `App.perform`, such as `bench.blood`, has to call both.
- The official `parquet` package can't return rows and refuses nested columns, so `parquet.blood` reads the format itself. It only reads the pages it needs. Files can be damaged, so check every number read from one: a crash would lose unsaved edits in other files. It can't read Brotli, LZ4 or encrypted files.
- Find (Cmd+F, then Enter, Cmd+G or F3) always looks through the file's text. In a table or a record, `show_hit` turns a match into a row and column, and `find_in_page` marks it on the record's page. In a table, each step goes to another cell.
- Replace (Cmd+Option+F) only works on text, so it switches a table or record to text. Replace all is one edit, so it's one undo step. Undo forgets an edit over 1 GB (`HISTORY_BYTES`), so replace all refuses those.
- Parquet is searched by `seek`, for the find bar and the folder. `Find.hits` then holds rows and columns instead of bytes, and `take_cells` adds matches as they arrive. In a folder, Parquet files go last because they take longer.
- `find_all` runs from `App.ready`, so matches are found again after every edit.
- Cmd+P searches file names and text, and Cmd+Shift+F only text. With no folder open, Cmd+P and Cmd+Shift+F find in the file. `name:12:5` opens a file at a line and column.
- `App.ask` leaves a question in `Search.ask`. The main loop sends it to `seek`, which answers in parts with the question's number. It drops a question as soon as there's a newer one, and lists the folder again only when the box opens.
- Folder search follows `.gitignore`, uses unsaved edits, and skips binary files and files over 512 MB (and says how many were too big). It lists one result for each line, at most 200 for a file and 5,000 altogether.
- Searching ignores case in every alphabet, unless Match case is on. `Needle` does it with Unicode's simple case folding, so a match can be longer or shorter than the search. In records, and in JSON and JSONL files in a folder search, it also finds characters written as `\u00e9`. A regex only sees what's in the file.
- `Needle` also holds a regex, from the official `regex` package. Matches with nothing in them count. Use `Needle.each` to go through matches, because `seek` is only for plain text.
- A regex sees one line at a time, so `\s` never reaches into the next line, unless it has a `\n` outside `[ ]` (`over_lines`). Then it sees the whole file, and `\n` also matches `\r\n`. A folder search lists such a match on its first line, with ↵ for line breaks.
- Lookahead, lookbehind and `\1` need the package's second engine (`Needle.slow`), which is only used when the first refuses a regex. It gives up on text that takes too long, and after five of those on the whole file, and the view says so (`gave_up`). Where one choice starts another (`a|ab`), the first engine takes the longer one and the second takes the first one. `\K` isn't supported.
- In a regex replacement, `filled_in` follows VS Code: `$1`, `$<name>`, `$0`, `$&`, `\n` and `\t`. Any other dollar sign is just a dollar sign.
- Replacing in a folder (Replace above the file list, or Cmd+Shift+H) shows the old and new text on every line, with ticks. `App.swap_ticked` only changes lines that are ticked and still the way they were shown, and leaves the files open and unsaved. Undo takes it back in every file that hasn't been edited since. Save all is Cmd+Option+S.
- Saving waits for the disk, so `save_all` only starts it, and the main loop saves four more files each round (`App.saving`). Closing the window while that runs waits for the rest.
- Ticks survive reopening the view, an edit to the file and Undo (`Search.remember`). Losing one would replace a line that someone left out.
- "Only in" limits a folder search (`globs_in`, `is_wanted`): `src, *.json, !tests`. A name matches a file or folder at any depth, `./src` only at the top, `.rs` means `*.rs`, and `!` leaves something out.
- While replacing, a folder search lists up to 20,000 lines, and leaves out Parquet.
- A line in a folder search always shows its first match and what replaces it, starting with … when it has to. `fit_spot` counts the matches that don't fit whole, and the line ends with "2 more", or "2+ more" when `Spot.rest` says there are others past the text it keeps. Totals get a + too when a file has more lines than are listed.
- In one `ui` node, every `paint_rect` is drawn under every `paint_text`, so a rectangle can't cover text. Draw only the part that should show (`draw_part`).
- Match case, Regex and Replace are symbols, as in VS Code. In a pane under 560 points (`SCOPES_W`), All, Files and Text move down next to "Only in". The window can't be smaller than 540 x 320.
- Every `icon_button` shows its name and shortcut when the pointer rests on it (`App.tip`). Write them as `Name  ⌘X`, with two spaces. Screen readers get the name.
- A table cuts numbers after six decimals (`Cell.stop`). Copying, searching and the record use all of them.
- Shortcuts for the whole window go in `draw` and in `window_key`, or the text takes them first.
- Tests that call `Editor.key` directly skip tables and records. Send a `Msg.Key` instead.
- Timings from `bench.blood` on the owner's Apple silicon Mac, 1000 x 720 at 2x, three runs each. A 120 Hz frame allows 8.3 ms.

| File | First frame | Scroll, median | Scroll, 99th percentile | Typing at the top, median | Typing, 99th percentile |
|---|---|---|---|---|---|
| Rust, 102,000 lines, 7 MB | 24 ms | 0.6 ms | 1.6 ms | 0.6 ms | 0.9-1.0 ms |
| The same, with 34,000 changes showing | 38-39 ms | 0.8 ms | 1.5-2.3 ms | 1.0 ms | 2.8-3.2 ms |
| JSONL, 20,000 lines, 86 MB | 61-69 ms | 0.7 ms | 0.8-0.9 ms | 2.4-2.5 ms | 5.4-6.3 ms |
| The same, in Git with 2 changes showing | 110 ms | 0.7 ms | 1.1-2.0 ms | 2.5 ms | 6.0-6.1 ms |
| CSV table, 700,000 rows, 83 MB | 82-90 ms | 0.6 ms | 1.8-2.0 ms | | |
| Parquet table, 200,000 chats, 5 MB | 33-40 ms | 0.6 ms | 1.5-2.1 ms | | |
| Parquet table, 300 columns, 15 MB | 32-40 ms | 0.6 ms | 1.9-2.1 ms | | |
| Markdown page, 220 KB | 33-36 ms | 0.5 ms | 1.9-2.3 ms | | |
| Markdown page, 3.9 MB | 81-85 ms | 0.5 ms | 1.8-2.1 ms | | |

The icons come 34-45 ms after the first frame, or 2 ms where there are only a few.

Going to the next record of that JSONL file takes 0.6 ms (median) and 2.2-2.5 ms (99th percentile).

Typing with the find bar open takes 0.8 ms (median) in the Rust file and 4.7 ms in the JSONL file when nothing matches, 5.5 ms with 492,000 matches, and 12-13 ms with the most it keeps, a million.

Searching Blood's source (8,049 files, 253 MB) for `parse_row` takes 91-97 ms for 65 lines, and the regex `fn \w+_row\(` takes 112-155 ms for 592, after 37-68 ms to list the files when the box opens.

Replacing in 4,287 of those files takes 1.1-1.2 s. Saving takes 6-9 ms a file. The longest round of four took 47 ms, so scrolling isn't smooth until it's done.

A lookbehind and lookahead (`(?<=fn )\w+_row(?=\()`) takes 117-178 ms in the same folder, `\{\n\n` takes 96-119 ms, and `(\w+) \1\b` takes 336-414 ms for 23,804 lines.

Searching a folder with two Parquet files (200,000 chats, and 5,000 rows of 300 columns; 20 MB, about 256 MB unpacked) for a word that isn't there takes 237-253 ms.

On Linux (Ubuntu 26.04, AMD Renoir laptop chip with its built-in graphics, 14 GB), 1000 x 720 at 2x, three runs each, with generated files of about the same size:

| File | First frame | Scroll, median | Scroll, 99th percentile | Typing at the top, median | Typing, 99th percentile |
|---|---|---|---|---|---|
| Rust, 102,000 lines, 4.6 MB | 92-94 ms | 1.2-1.4 ms | 2.0-3.1 ms | 2.1 ms | 4.6-5.2 ms |
| The same, with 34,000 changes showing | 113-114 ms | 2.8-3.0 ms | 4.5-4.7 ms | 4.2-4.4 ms | 5.6-6.4 ms |
| JSONL, 20,000 lines, 83 MB | 199-201 ms | 1.9-2.2 ms | 3.1-4.5 ms | 9.7-10.0 ms | 45-47 ms |
| CSV table, 700,000 rows, 75 MB | 260-263 ms | 1.7-1.9 ms | 2.5-3.3 ms | | |
| Markdown page, 220 KB | 97-101 ms | 1.2-1.4 ms | 2.2 ms | | |
| Markdown page, 3.9 MB | 227-230 ms | 1.4 ms | 2.2-2.4 ms | | |

About 85 ms of each first frame is there for the smallest file too. Going to the next record takes 1.6-1.7 ms. The same two folder searches take 18-20 ms and 63-67 ms, after 10 ms to list the files.

On Windows 11 (Ryzen 7 7700X, RTX 3060 Ti, 32 GB), 1000 x 720 at 2x, three runs each, with generated files:

| File | First frame | Scroll, median | Scroll, 99th percentile | Typing at the top, median | Typing, 99th percentile |
|---|---|---|---|---|---|
| Rust, 102,000 lines, 2.2 MB | 75-76 ms | 1.6 ms | 1.7-1.8 ms | 1.9 ms | 2.1-2.3 ms |
| The same, with 34,000 changes showing | 84-86 ms | 2.4 ms | 2.6-2.7 ms | 3.6-4.1 ms | 4.5-4.6 ms |
| JSONL, 20,000 lines, 82 MB | 128-133 ms | 2.3 ms | 2.5 ms | 14 ms | 15-19 ms |
| CSV table, 700,000 rows, 66 MB | 154-161 ms | 2.0-2.1 ms | 2.2 ms | | |
| Markdown page, 220 KB | 85-87 ms | 1.7 ms | 1.8-1.9 ms | | |
| Markdown page, 3.9 MB | 147-154 ms | 1.7 ms | 1.9 ms | | |

The first start of a new build takes 325-366 ms. Going to the next record takes 2.0 ms. The same two folder searches (8,299 files) take 130-149 ms and 168-177 ms, after 42-68 ms to list the files, and 1.1 s the very first time.

These are times inside the process, drawn offscreen, so they leave out process launch and the display.

## Product rules

- Reading comes first, but it is a real text editor: typing, undo, find and save must work the way people expect. No extensions or debugger.
- It is for people. No AI features for now: no chat, no sending comments to agents.
- It follows Git. Changes show against `HEAD` in the gutter, the file list and a diff view, like VS Code, and update when files change on disk.
- It reads the data formats used with LLMs well: JSON, JSONL/NDJSON, CSV, TSV, YAML, TOML, XML, Markdown and Parquet. Large files must stay fast.
- Speed is the main feature: startup, scrolling and search. Measure before claiming a number, and record how it was measured.
- Every text file opens. Unsupported languages show as plain text, never as an error.
- Only write to a file when the user saves it. Never lose unsaved edits, and never silently overwrite a file that changed on disk. Never change Git state.
- macOS on Apple silicon first, then Windows and Linux. Blood's Windows support is experimental. No mobile versions. Build the features first, then settle the looks, then work on other platforms.
- It is a standard desktop app, installed like VS Code: a normal download from the website, or on the Mac also a Homebrew cask from our own tap, which adds the `bloodpanel` command. Not in the Mac App Store, and not in winget, Scoop, the AUR, Snap or Flathub.

## Build order

1. **Prove the text view.** Open one real file from the command line, in color, in a monospace font, with smooth scrolling, selection and copy.
2. Editing: typing, undo, paste, save, and files that change on disk.
3. Folder view and Git: file tree, changed files, gutter marks and diffs.
4. Data views: tables for CSV, TSV and Parquet, and one record at a time for JSONL.
5. Search for files and text, and `--goto file:line:col` so other apps, such as T3 Code, can open a line.
6. Release, when the owner says it's ready: signed macOS build with a Homebrew cask, a Windows installer and a Linux build. See Releasing.

Finish and check each step before starting the next.

GitHub Actions minutes are limited. There are no workflows, and releases are built on the owner's own computers. A workflow may only have a manual trigger (`workflow_dispatch`), and nobody should start one unless the owner asks.

A `ui` text node has one color ([blood#12612](https://github.com/anomalyco/blood/issues/12612)), so `draw_code` places each colored piece with `View.paint_text`. Painted text has no selection, copy or screen reader support, so BloodPanel adds its own. Screen readers only get the visible text so far.

## Releasing

Only when the owner asks. 0.1.0 went like this:

1. Set `version` in `package.blood`, and push that commit to `main`. Everything is built from that one commit, after the tests and lint pass on each system.
2. Build with `release/mac.sh` (with `SIGN` and `NOTARY`), `release/linux.sh` and `release\windows.ps1`, each on its own system.
3. `gh release create vVERSION --draft --target COMMIT`, signed in as DotJberg, and put all five files on it. Compare their SHA-256 with the builds, and only then publish it. The download page links to `releases/latest/download/NAME`, so the names have to stay the same.
4. Put the new version and the SHA-256 of the .dmg in `Casks/bloodpanel.rb` in `DotJberg/homebrew-tap`, and try `brew upgrade --cask bloodpanel`.
5. The sizes on the download page are in `src/bloodpanel.ts` in `DotJberg/dotjberg.com`. Cloudflare publishes each push to its `main`.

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
- In the app, a red button is the one main thing to do, and the cursor is red. Removed text and errors have their own reds. What's selected, ticked or switched on is gray, and matches are amber. Keywords in code stay red.
- This is an independent project. Don't suggest that it is made or endorsed by Anomaly.
