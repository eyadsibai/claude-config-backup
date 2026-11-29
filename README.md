# claude-config-backup

Back up your Claude Code configuration (`~/.claude`, `~/.claude.json`, and `~/.agents`) to a tiny, timestamped `.tar.zst` archive — **without** archiving 5+ GB of cloned plugin caches, session transcripts, or machine telemetry.

## What It Captures (and What It Skips)

- **Captures:**
  - `CLAUDE.md`, `settings.json`, `settings.local.json`, `keybindings.json`, `.mcp.json`
  - `rules/`, `shared/`, `hooks/`, `bin/`, `patches/`, `themes/`, `agents/`, `commands/`, `local-plugins/`, `skills/`, `buddy/`, `plans/`
  - Plugin manifests (`installed_plugins.json`, `known_marketplaces.json`, `blocklist.json`, `config.json`) so plugins can be re-cloned cleanly
  - Per-project `memory/` directories across `~/.claude/projects/*/memory`
  - `~/.agents/skills` and `~/.agents/.skill-lock.json`
  - **Filtered `~/.claude.json`:** keeps `mcpServers`, `githubRepoPaths`, `favoritePlugins`, `autoUpdates`, `installMethod`, and per-project trust/MCP settings while stripping caches, session telemetry, and `machineID`
  - **Symlink targets under `$HOME`:** if a skill or local plugin in `~/.claude/skills` symlinks to a folder in `~/dev/...` (under 50 MB), the target content is mirrored at its `$HOME`-relative path inside the archive and documented in `SYMLINKS.txt`
  - Generates `MANIFEST.txt` and step-by-step `RESTORE.md` inside every archive
- **Skips by default:**
  - Cloned plugin repos (`~/.claude/plugins/{cache,marketplaces}`) and session transcripts (`*.jsonl`)
  - OAuth credentials (`.credentials.json` and `oauthAccount`/`userID`), unless `--include-credentials` is passed (which automatically enables `age` passphrase encryption)

## Requirements

- `bash`, `python3`, `tar` with `zstd`, `jq`
- Optional: `age` (for `--encrypt` / `--include-credentials`), `trash-cli` (`trash`, used before `rm` during `--keep` retention pruning)

Works on Linux and macOS.

## Install

```sh
git clone https://github.com/eyadsibai/claude-config-backup.git ~/dev/claude-config-backup
~/dev/claude-config-backup/install.sh
```

Or with GNU Stow (`stow -t ~ .`) from the repo root.

## Usage

```sh
backup-claude-config                        # -> ~/.local/share/claude-config-backups/claude-config-<stamp>.tar.zst
backup-claude-config -d ~/Backups -k 5      # custom destination, keep newest 5 archives
backup-claude-config --encrypt              # encrypt archive with age passphrase
backup-claude-config --include-credentials  # include OAuth credentials (implies --encrypt)
```

Every archive includes `RESTORE.md` with exact unpack, `rsync --backup`, and `~/.claude.json` merge commands.
