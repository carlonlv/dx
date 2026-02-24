# hooks/

> Pre-commit and event hooks for automated version management and workflow enforcement.

## Purpose

This directory contains hook definitions that integrate with Claude Code's hook system and git workflows. Hooks automate version checking, changelog updates, and enforce consistency during development.

## Key Files

| File | Purpose |
|------|---------|
| `version-check.md` | Pre-commit hook that detects command changes and prompts for version bumps |

## Hook Structure

Each hook file uses YAML frontmatter to define:
- `description`: What the hook does
- `tools`: Tools the hook can use
- `event`: When the hook triggers (PreToolUse, PostToolUse, etc.)
- `match_tool`: Tool that triggers this hook
- `match_prompt`: Pattern to match in the command

## Configuration

Hooks are controlled by feature flags in `.claude-plugin/plugin.json`:

```json
{
  "featureFlags": {
    "autoVersionBumpOnCommit": {
      "enabled": false,
      "description": "Auto-detect command changes on commit and prompt for version bump"
    }
  }
}
```

## Usage

Hooks run automatically when their trigger conditions are met:

1. **version-check**: Triggers before `git commit` commands
   - Checks for staged command file changes
   - Compares content hashes to detect modifications
   - Prompts for version bump if changes detected

## Dependencies

### Internal
- Reads: [`.claude-plugin/plugin.json`](../.claude-plugin/plugin.json) - Feature flags
- Reads: [`.claude-plugin/command-hashes.json`](../.claude-plugin/command-hashes.json) - Stored hashes
- Updates: [`../changelogs/`](../changelogs/) - Changelog files

### External
- Git CLI - For diff and commit operations
- Claude Code hook system

## Related Documentation

- **Parent**: [../CLAUDE.md](../CLAUDE.md)
- **Related**: [../changelogs/CLAUDE.md](../changelogs/CLAUDE.md)

<!-- MANUAL NOTES -->
<!-- Add custom notes below this line - they will be preserved on updates -->
