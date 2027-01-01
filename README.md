<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo/wordmark-dark.svg">
  <img src="assets/logo/wordmark-light.svg" alt="BloodPanel" width="520">
</picture>

**A fast, lightweight text editor for reading code you didn't write.**

</div>

> [!NOTE]
> This is an early version, written in a language that is itself very new. If something doesn't work, please [open an issue](https://github.com/DotJberg/bloodpanel/issues).

## Download

Get it from **[dotjberg.com/bloodpanel/download](https://dotjberg.com/bloodpanel/download)**, for macOS 15 or later on Apple silicon, 64-bit Windows, and Linux. On a Mac with Homebrew:

```sh
brew install --cask dotjberg/tap/bloodpanel
```

Then `bp .` opens the folder you're in, and `bp --help` shows the rest.

## Why

AI agents write more of our code, so we spend less time typing it and more time checking it. Most editors are still built around typing. BloodPanel is built for reading first: open a project, see what changed, understand it, fix what needs fixing, and get back to work.

## What it does

- Opens files, folders and lines from the command line or another app, in the window that already has the project open
- Shows syntax colors for common languages, and plain text for everything else
- Shows Git changes in the file list, beside each line and as a diff
- Edits and saves when you need to
- Shows JSON, JSONL, CSV, TSV and Parquet files as tables and records, even large ones
- Points out mistakes in JSON, JSONL, CSV, TSV, YAML, TOML and XML files
- Shows Markdown as a page, with its pictures
- Finds and replaces text in a file or a whole folder, with or without a regex
- Has one search box for files and text
- Has tabs, and a dark and a light theme
- Runs on macOS, Linux and Windows

It won't have AI features, extensions or a debugger.

## Let your agent show you code

Ask your agent "where do we check the password?" and have it open the answer in BloodPanel, with the lines lit up. Any agent that can run commands can do it:

```sh
bp . src/login.ts:40-62 src/session.ts:12
```

`bp --skill` prints the instructions for it. To install them for Claude Code:

```sh
mkdir -p ~/.claude/skills/bp && bp --skill > ~/.claude/skills/bp/SKILL.md
```

For other agents, put one line in your `AGENTS.md`: "To show me code, use `bp`. Run `bp --skill` to see how."

## Built with Blood

BloodPanel is written in [Blood](https://github.com/anomalyco/blood), a new language that is still in early pre-alpha.

This is an independent project. It is not affiliated with or endorsed by Anomaly, the makers of Blood.

## License

[MIT](LICENSE)
