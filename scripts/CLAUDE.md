# scripts/

> Deployment and version management scripts for the DX plugin.

## Purpose

This directory contains shell scripts for managing plugin versions, cleaning up cached installations, and ensuring the plugin registry stays in sync. These scripts prevent the common issue where Claude Code's plugin cache becomes out of sync with the actual plugin source.

## Key Files

| Script | Purpose |
|--------|---------|
| `deploy.sh` | Full deployment workflow: bump version + cleanup + reinstall |
| `bump-version.sh` | Increment version number in plugin.json |
| `reinstall.sh` | Clean orphaned caches and update plugin registry |

## Quick Usage

```bash
# Development: reinstall without version change
./scripts/deploy.sh

# Release: bump patch and reinstall
./scripts/deploy.sh patch

# Release with commit
./scripts/deploy.sh minor --commit

# Test cache-based installation
./scripts/deploy.sh --cache
```

## Script Details

### deploy.sh

Main entry point for deployments. Combines version bumping and reinstallation.

**Arguments:**
- `major|minor|patch` - Version bump type (optional)
- `x.y.z` - Explicit version (optional)
- `--commit`, `-c` - Commit version change to git
- `--cache` - Use cache-based installation
- `--symlink` - Use symlink-based installation (default)

### bump-version.sh

Updates the version field in `.claude-plugin/plugin.json`.

**Arguments:**
- `major` - Bump major version (1.0.0 → 2.0.0)
- `minor` - Bump minor version (1.0.0 → 1.1.0)
- `patch` - Bump patch version (1.0.0 → 1.0.1)
- `x.y.z` - Set explicit version

**Output:** Prints the new version number to stdout.

### reinstall.sh

Handles cache cleanup and registry updates.

**What it does:**
1. Removes orphaned cache entries (directories with `.orphaned_at` files)
2. Creates/updates symlink at `~/.claude/plugins/dx`
3. Updates `~/.claude/plugins/installed_plugins.json` with correct path
4. Ensures plugin is enabled in `~/.claude/settings.json`

**Arguments:**
- `--symlink` - Point registry to symlink (default, for development)
- `--cache` - Copy files to cache directory (for testing releases)

## Claude Code Plugin Internals

### Registry Files

| File | Purpose |
|------|---------|
| `~/.claude/plugins/installed_plugins.json` | Maps plugin IDs to install paths |
| `~/.claude/settings.json` | Contains `enabledPlugins` map |
| `~/.claude/plugins/cache/` | Cached plugin installations |

### Common Issues These Scripts Solve

1. **Version mismatch**: `installed_plugins.json` references old version path
2. **Orphaned cache**: Old versions marked with `.orphaned_at` but not cleaned
3. **Missing symlink**: Registry points to cache but symlink is preferred
4. **Plugin not enabled**: Entry missing from `settings.json`

## Dependencies

- `jq` - JSON processor (`sudo apt install jq`)
- `rsync` - File synchronization (for `--cache` mode)
- Standard POSIX utilities: `bash`, `find`, `readlink`, `date`

## Related Documentation

- **Parent**: [../CLAUDE.md](../CLAUDE.md)
- **Config**: [../.claude-plugin/plugin.json](../.claude-plugin/plugin.json)

<!-- MANUAL NOTES -->
<!-- Add custom notes below this line - they will be preserved on updates -->
