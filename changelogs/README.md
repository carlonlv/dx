# DX Command Changelogs

This directory contains version changelogs for dx commands, enabling incremental CLAUDE.md updates.

## Structure

```
changelogs/
├── README.md                           # This file
├── init-claude-md.changelog.yaml       # Changelog for init-claude-md command
├── pull-commit-pr.changelog.yaml              # Changelog for pull-commit-pr command
├── lint-test.changelog.yaml           # Changelog for lint-test command
├── code-review-docs.changelog.yaml     # Changelog for code-review-docs command
├── help.changelog.yaml                 # Changelog for help command
└── schemas/
    ├── claude-md-root.schema.yaml      # Schema for root CLAUDE.md files
    └── claude-md-subdirectory.schema.yaml  # Schema for subdirectory CLAUDE.md files
```

## Changelog Format

Each command has a YAML changelog file with this structure:

```yaml
command: <command-name>
current_version: <semantic-version>
current_schema_version: <semantic-version>

changelog:
  - version: 1.1.0
    date: 2025-01-18
    schema_version: 1.0.0
    type: minor  # major|minor|patch
    summary: "Brief description of changes"
    changes:
      sections:
        added:
          - path: "## New Section"
            after: "## Previous Section"
            template: |
              ## New Section
              [Content template]
        removed:
          - path: "## Deprecated Section"
        modified:
          - path: "## Existing Section"
            change: "Description of modification"
      instructions:
        added:
          - "New instruction for content generation"
        removed:
          - "Removed instruction"
      consolidation:
        - type: "duplicate_detection"
          threshold: 0.85
```

## How Incremental Updates Work

1. **Version Detection**: When updating a CLAUDE.md file, the system reads its embedded `<!-- dx-metadata -->` to find the version that generated it.

2. **Delta Calculation**: The changelog is consulted to find all entries between the old version and the current version.

3. **Delta Application**: Changes are applied in order:
   - Added sections are inserted at specified positions
   - Removed sections are deleted
   - Modified sections are transformed

4. **Consolidation**: Duplicate content is detected and merged.

5. **Preservation**: Content in `<!-- MANUAL NOTES -->` sections is always preserved.

## Version Metadata in Generated Files

Generated CLAUDE.md files include metadata:

```markdown
<!-- dx-metadata
command: init-claude-md
command-version: 1.0.0
schema-version: 1.0.0
generated-at: 2025-01-18T10:30:00Z
update-history:
  - 1.0.0:2025-01-18
-->
```

## Adding a New Version

1. Edit the command file in `commands/`
2. Run `/dx:bump-version` or manually:
   - Update `version` in command frontmatter
   - Add changelog entry describing changes
   - Update `current_version` in changelog file

## Schema Files

Schema files define the expected structure of CLAUDE.md files:

- `claude-md-root.schema.yaml`: Root-level project documentation
- `claude-md-subdirectory.schema.yaml`: Module/package documentation

Schemas specify:
- Required vs optional sections
- Section ordering
- Content types (prose, table, list, code_block)
- Preservation rules for manual content
