# DX - Developer Experience Toolkit

> Claude Code plugin for documentation, testing, code review, and workflow automation.

## Quick Start

This is a Claude Code plugin. To use it:

1. **Local development**: The plugin is already configured in `.claude-plugin/`
2. **Invoke commands**: Use `/dx:<command>` in Claude Code

```bash
# Run linters and tests
/dx:lint-test

# Initialize CLAUDE.md documentation
/dx:init-claude-md

# Update docs and create PR
/dx:pull-commit-pr

# Generate code review report
/dx:code-review-docs

# Show help
/dx:help
```

## Documentation Index

This repository uses hierarchical CLAUDE.md documentation.

### Core Modules
| Path | Description |
|------|-------------|
| [commands/CLAUDE.md](commands/CLAUDE.md) | Slash commands for developer workflows |
| [agents/CLAUDE.md](agents/CLAUDE.md) | Specialized sub-agents for analysis tasks |
| [changelogs/CLAUDE.md](changelogs/CLAUDE.md) | Version history and schemas for incremental updates |
| [hooks/CLAUDE.md](hooks/CLAUDE.md) | Pre-commit hooks for version management |
| [scripts/](scripts/) | Deployment and version management scripts |

## Architecture

### System Overview

This is a Claude Code plugin that provides developer workflow automation through slash commands and specialized agents.

- **Type**: Claude Code Plugin
- **Structure**: Commands + Agents
- **Integration**: Claude Code CLI

### Component Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    DX Plugin                            │
├─────────────────────────────────────────────────────────┤
│  ┌─────────────────┐      ┌─────────────────┐          │
│  │    Commands     │      │     Agents      │          │
│  │  (/dx:*)        │─────▶│  (Task tool)    │          │
│  └─────────────────┘      └─────────────────┘          │
│         │                        │                      │
│         ▼                        ▼                      │
│  ┌─────────────────────────────────────────┐           │
│  │         External Tools                   │           │
│  │  (git, gh, pytest, eslint, cargo, etc.) │           │
│  └─────────────────────────────────────────┘           │
└─────────────────────────────────────────────────────────┘
```

### Layer Responsibilities

| Layer | Location | Responsibility |
|-------|----------|----------------|
| Commands | `commands/` | User-facing workflows invoked via `/dx:*` |
| Agents | `agents/` | Autonomous sub-tasks spawned by commands |
| Changelogs | `changelogs/` | Version history and schema definitions |
| Hooks | `hooks/` | Pre-commit automation for version management |
| Config | `.claude-plugin/` | Plugin metadata, versions, and feature flags |

### Data Flow

1. **Command Invocation**: User runs `/dx:lint-test` → Command loaded from `commands/lint-test.md`
2. **Agent Spawning**: Command may spawn agents via Task tool → Agent loaded from `agents/`
3. **Tool Execution**: Commands/agents use allowed tools (Bash, Read, Write, etc.)
4. **Output**: Results displayed to user, files written if needed

## Commands

| Command | Purpose |
|---------|---------|
| `/dx:help` | Show plugin documentation and customization guide |
| `/dx:lint-test` | Run language-aware linters and test suites |
| `/dx:init-claude-md` | Initialize hierarchical CLAUDE.md structure |
| `/dx:pull-commit-pr` | Update documentation and create pull request |
| `/dx:code-review-docs` | Generate multi-aspect code review report |

## Agents

| Agent | Purpose |
|-------|---------|
| `project-detector` | Detect project type, language, and build system |
| `code-reviewer` | Analyze code across multiple review aspects |
| `claude-md-writer` | Write contextual CLAUDE.md documentation |
| `consolidator` | Deduplicate and merge similar content during updates |

## Configuration

Plugin configuration is in `.claude-plugin/plugin.json`:

```json
{
  "name": "dx",
  "version": "1.1.0",
  "description": "Developer experience toolkit",
  "commandVersions": {
    "init-claude-md": "1.0.0"
  },
  "featureFlags": {
    "incrementalUpdates": { "enabled": true },
    "consolidation": { "enabled": true }
  }
}
```

## Development

### Adding a New Command

1. Create `commands/my-command.md`:
```markdown
---
description: What this command does
argument-hint: "[--flag] [arg]"
allowed-tools: Bash, Read, Write
---

# My Command

## Task
[Instructions for Claude]
```

### Adding a New Agent

1. Create `agents/my-agent.md`:
```markdown
---
description: What this agent does
tools: Bash, Read, Glob, Grep
---

# My Agent

[System prompt and instructions]
```

### Deployment Workflow

The plugin includes scripts for version management and deployment that prevent registry/cache sync issues.

#### Quick Reference

```bash
# Reinstall without version change (development)
./scripts/deploy.sh

# Bump patch version and reinstall
./scripts/deploy.sh patch

# Bump minor version, reinstall, and commit
./scripts/deploy.sh minor --commit

# Set explicit version
./scripts/deploy.sh 2.0.0 --commit

# Test cache-based installation (simulates marketplace install)
./scripts/deploy.sh --cache
```

#### Available Scripts

| Script | Purpose |
|--------|---------|
| `scripts/deploy.sh` | Full deployment: version bump + cleanup + reinstall |
| `scripts/bump-version.sh` | Increment version in plugin.json |
| `scripts/reinstall.sh` | Clean cache and update plugin registry |

#### How It Works

Claude Code plugins can have registry/cache sync issues when:
- Version in `plugin.json` changes without re-registration
- Cache entries become orphaned during updates
- `installed_plugins.json` points to non-existent paths

The deployment scripts solve this by:

1. **Version Bump** (`bump-version.sh`)
   - Updates `.claude-plugin/plugin.json` with new version
   - Supports `major`, `minor`, `patch`, or explicit `x.y.z`

2. **Cache Cleanup** (`reinstall.sh`)
   - Removes orphaned cache entries (`.orphaned_at` files)
   - Cleans up empty version directories

3. **Registry Update** (`reinstall.sh`)
   - Updates `~/.claude/plugins/installed_plugins.json`
   - Points to correct install path with current version

4. **Symlink Management** (`reinstall.sh`)
   - Ensures `~/.claude/plugins/dx` -> source directory
   - Symlink mode (default): changes reflect immediately
   - Cache mode (`--cache`): copies files for release testing

#### Installation Modes

**Symlink Mode** (default, recommended for development):
```bash
./scripts/deploy.sh           # Uses symlink
./scripts/deploy.sh --symlink # Explicit
```
- Changes to source code reflect immediately
- No need to reinstall after editing commands/agents
- Registry points to `~/.claude/plugins/dx` symlink

**Cache Mode** (for testing releases):
```bash
./scripts/deploy.sh --cache
```
- Copies files to `~/.claude/plugins/cache/local-dx/dx/<version>/`
- Simulates how marketplace plugins are installed
- Use to verify release before publishing

#### Typical Workflows

**Daily Development** (no version change needed):
```bash
# Edit commands/agents, then just restart Claude Code
# Symlink ensures changes are picked up automatically
```

**After Making Changes** (ensure clean state):
```bash
./scripts/deploy.sh
# Restart Claude Code
```

**Releasing a New Version**:
```bash
# 1. Make your changes to commands/agents
# 2. Bump version and commit
./scripts/deploy.sh patch --commit

# 3. Restart Claude Code to verify
# 4. Push to remote
git push
```

**Troubleshooting Installation Issues**:
```bash
# Full cleanup and reinstall
./scripts/reinstall.sh

# If commands still not found, check:
cat ~/.claude/plugins/installed_plugins.json | jq '.plugins["dx@local-dx"]'
ls -la ~/.claude/plugins/dx
```

#### Requirements

- `jq` - JSON processor (install: `sudo apt install jq`)
- `rsync` - For cache mode file copying

## Dependencies

### External Tools (Optional)
- `git` - Version control operations
- `gh` - GitHub CLI for PR creation
- Language tools: `pytest`, `eslint`, `cargo`, etc.

## Related Documentation

- [Claude Code Plugin Documentation](https://docs.anthropic.com/en/docs/claude-code)

<!-- MANUAL NOTES -->
<!-- Add custom notes below this line - they will be preserved on updates -->
