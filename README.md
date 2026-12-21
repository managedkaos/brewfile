# Brewfile

This repository tracks Homebrew-managed packages and related local maintenance
tasks for a macOS workstation. The `Brewfile` is the primary package inventory,
with generated snapshot files for formulas, taps, casks, and VS Code extensions.

The `Makefile` provides shortcuts for routine Homebrew updates, package checks,
Docker cleanup, and local backup scripts.

## Files

- `Brewfile`: Homebrew bundle definition.
- `Brewfile.formulas`: Sorted formula entries generated from `Brewfile`.
- `Brewfile.taps`: Sorted tap entries generated from `Brewfile`.
- `Brewfile.casks`: Sorted cask entries generated from `Brewfile`.
- `Brewfile.vscode`: Sorted VS Code extension entries generated from `Brewfile`.
- `uninstalled-casks.md`: Casks intentionally tracked as uninstalled.
- `scripts/`: Helper scripts used by Make targets.

## Usage

Run `make help` to list available targets.

```sh
make help
```

Run the full Homebrew maintenance workflow with:

```sh
make all
```

Preview the portable backup to `/Volumes/T7_Shield/RSYNC_BACKUP`,
then apply it when you're ready.

```sh
make mac-backup
make mac-backup APPLY=1
```

Set `PERSONAL_BACKUP_LOCATION` to use a different folder directly under
`/Volumes/T7_Shield`. Reuse the same folder for incremental runs.
`make backups` runs the separate profile, package, dotfile, Zoom, and Bash
tasks, which can write to Google Drive or OneDrive and push to Git remotes.

## Make Targets

| Target | Description |
| --- | --- |
| `help` | Display available targets |
| `outdated` | List outdated Homebrew formulas and casks |
| `descriptions` | List packages with their Brewfile descriptions |
| `check-uninstalled` | Check Brewfile entries against uninstalled casks |
| `update` | Update Homebrew package metadata |
| `upgrade` | Upgrade installed Homebrew formulas |
| `casks` | Upgrade installed Homebrew casks |
| `strata` | Regenerate Brewfile category snapshots |
| `backups` | Run profile, package, dotfile, Zoom, and Bash backups |
| `mac-backup` | Preview the T7 backup, or copy files with `APPLY=1` |
| `vim-plugins` | Upgrade vim-plug, Neovim plugins, and coc.nvim extensions |
| `rust` | Update Rust toolchains and components, including rust-analyzer |
| `npm` | Update global npm packages |
| `prune` | Prune all unused Docker resources |
| `prune-%` | Prune unused Docker resources by type |
| `nocask` | Update Homebrew and upgrade formulas without casks |
| `all` | Run full Homebrew maintenance, including `vim-plugins` and `rust` |
