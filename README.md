<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo/wordmark-dark.svg">
  <img src="assets/logo/wordmark-light.svg" alt="BloodPanel" width="520">
</picture>

**A fast, lightweight text editor for reading code you didn't write.**

</div>

> [!NOTE]
> Nothing to install yet. So far it opens a file or a folder, in color, can edit and save, shows what changed since the last Git commit, and shows CSV, TSV, JSON, JSONL and Parquet files as tables and records. It also points out mistakes in CSV, TSV, JSON, JSONL, YAML, TOML and XML files. It can find and replace text in a file or a whole folder, with or without a regex, and find files by name. Markdown files open as a formatted page with their pictures. There are tabs, and a dark and a light theme.

AI agents write more of our code, so we spend less time typing it and more time checking it. Most editors are still built around typing. BloodPanel is being built for reading first: open a project, see what changed, understand it, fix what needs fixing, and get back to work.

## What it does

- Opens a file or folder from the command line or another app
- Shows syntax colors for common languages, and plain text for everything else
- Shows Git changes in the file list, beside each line and as a diff
- Edits and saves when you need to
- Shows JSON, JSONL, CSV, TSV and Parquet files as tables and records, even large ones
- Has one search box for files and text
- Runs on macOS today. Windows and Linux are planned

It won't have AI features, extensions or a debugger.

## Built with Blood

BloodPanel is written in [Blood](https://github.com/anomalyco/blood), a new language that is still in early pre-alpha.

This is an independent project. It is not affiliated with or endorsed by Anomaly, the makers of Blood.

## License

[MIT](LICENSE)
