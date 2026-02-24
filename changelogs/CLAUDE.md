# changelogs/

> Version history and schema definitions for incremental CLAUDE.md updates.

## Purpose

This directory contains changelog files that track version history for each dx command. These changelogs enable incremental updates to CLAUDE.md files by applying only the delta changes between versions, rather than full regeneration.

## Key Files

| File | Purpose |
|------|---------|
| `README.md` | Documentation of changelog format and usage |
| `init-claude-md.changelog.yaml` | Version history for init-claude-md command |
| `pull-commit-pr.changelog.yaml` | Version history for pull-commit-pr command |
| `lint-test.changelog.yaml` | Version history for lint-test command |
| `code-review-docs.changelog.yaml` | Version history for code-review-docs command |
| `help.changelog.yaml` | Version history for help command |

## Directory Structure

```
changelogs/
├── CLAUDE.md                           # This file
├── README.md                           # Format documentation
├── schemas/                            # CLAUDE.md structure definitions
│   ├── claude-md-root.schema.yaml      # Root-level CLAUDE.md schema
│   └── claude-md-subdirectory.schema.yaml  # Subdirectory schema
└── *.changelog.yaml                    # Per-command changelogs
```

## Changelog Format

Each changelog file follows this YAML structure:

```yaml
command: command-name
current_version: 1.0.0
current_schema_version: 1.0.0

changelog:
  - version: 1.0.0
    date: 2025-01-18
    schema_version: 1.0.0
    summary: "Brief description of changes"
    changes:
      sections:
        added: []
        removed: []
        modified: []
      consolidation: []
    migration:
      from_version: "0.0.0"
      strategy: "full_regeneration"
```

## Schema Files

Schema files define the expected structure of CLAUDE.md files:

- **`claude-md-root.schema.yaml`**: For repository root CLAUDE.md
  - Includes Documentation Index, Design Requirements sections

- **`claude-md-subdirectory.schema.yaml`**: For subdirectory CLAUDE.md
  - Standard sections: Purpose, Key Files, Architecture, etc.

## Usage

### During Updates

When `init-claude-md` runs with `--existing=update`:

1. Read existing file's version from `<!-- dx-metadata -->`
2. Load changelog for the command
3. Find all versions between old and current
4. Apply section changes sequentially
5. Run consolidation rules

### Legacy File Migration

Files without `<!-- dx-metadata -->` are treated as version `0.0.0`:
- Full regeneration with consolidation
- Version metadata embedded after generation

## Dependencies

### Internal
- Used by: [`../commands/init-claude-md.md`](../commands/init-claude-md.md)
- Used by: [`../agents/claude-md-writer.md`](../agents/claude-md-writer.md)

### External
- YAML parser (for reading changelog/schema files)

## Related Documentation

- **Parent**: [../CLAUDE.md](../CLAUDE.md)
- **Related**: [../commands/CLAUDE.md](../commands/CLAUDE.md)

<!-- MANUAL NOTES -->
<!-- Add custom notes below this line - they will be preserved on updates -->
