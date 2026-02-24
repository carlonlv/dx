---
description: Initialize CLAUDE.md files recursively for repos with submodules and nested structure
argument-hint: "[--depth=N] [--include-folders=LIST] [--exclude-folders=LIST] [--existing=skip|update] [--dry-run]"
allowed-tools: ["Bash", "Read", "Write", "Glob", "Grep", "Task", "AskUserQuestion"]
---

# Recursive CLAUDE.md Initialization

## Task

Initialize CLAUDE.md files in a nested, hierarchical fashion throughout the repository.

### Step 1: Gather Repository Context

First, run these commands to understand the repository:

1. List root structure: `ls -la | head -20`
2. Check for git submodules: `git submodule status` (if git repo)
3. Find existing CLAUDE.md files: `find . -name "CLAUDE.md" -type f | head -20`

### Arguments
- `--depth=N`: Maximum directory depth to traverse (default: 3)
- `--include-folders=LIST`: Force include specific folders that would otherwise be skipped. Accepts comma-separated folder names or relative paths:
  - Folder names: `--include-folders=vendor,generated` (matches anywhere)
  - Relative paths: `--include-folders=./vendor,./src/generated` (matches exact paths)
  - Mixed: `--include-folders=vendor,./libs/external`
- `--exclude-folders=LIST`: Exclude specific folders from CLAUDE.md generation. Accepts comma-separated folder names or relative paths:
  - Folder names: `--exclude-folders=legacy,deprecated` (matches anywhere)
  - Relative paths: `--exclude-folders=./src/legacy,./old` (matches exact paths)
  - These folders will be skipped entirely (no CLAUDE.md created, not traversed)
- `--existing=skip|update`: How to handle directories that already have CLAUDE.md files:
  - `skip`: Skip directories with existing CLAUDE.md (only create new files)
  - `update`: Update existing CLAUDE.md files while preserving `<!-- MANUAL NOTES -->` sections
  - If not specified: **Prompt user for confirmation** when existing files are found
- `--dry-run`: Show what would be created/updated without writing files

### Excluded Directories (Always Skip)

These directories are excluded by default (can be overridden with `--include-folders`):
- `node_modules`, `.npm`, `.yarn`
- `venv`, `.venv`, `.tox`, `__pycache__`, `.pytest_cache`, `.mypy_cache`, `*.egg-info`
- `target` (Rust), `dist`, `build`, `out`
- `.git`, `.github`, `.gitlab`
- `vendor` (unless explicitly included)
- `.idea`, `.vscode` (IDE configs)

Additional exclusions via `--exclude-folders` are applied after default exclusions.

### Step 2: Identify Directories Needing CLAUDE.md

Create CLAUDE.md if directory meets ANY criteria:

1. **Is a package/module**:
   - Contains `__init__.py` (Python package)
   - Contains `package.json` (Node package)
   - Contains `Cargo.toml` (Rust crate)
   - Contains `go.mod` (Go module)
   - Contains `pom.xml` or `build.gradle` (Java)

2. **Is a significant source directory**:
   - Named: `src`, `lib`, `pkg`, `internal`, `cmd`, `app`, `core`, `api`, `services`, `models`, `utils`, `helpers`, `common`

3. **Contains substantial code**:
   - More than 3 source files of the same language
   - Has its own test directory or test files

4. **Is explicitly included**:
   - Listed in `--include-folders` argument
   - Listed in `.gitmodules` (git submodules)

5. **Has special purpose**:
   - Named: `tests`, `test`, `spec`, `scripts`, `tools`, `bin`, `config`, `deploy`, `infra`

6. **Is explicitly important**:
   - Contains a README.md but no CLAUDE.md

### Step 3: Generate CLAUDE.md Content

For each directory, create contextually appropriate content:

```markdown
# [Directory Name]

> [One-line description based on analysis]

## Purpose

[2-3 sentences explaining what this module does, derived from:
- README if exists
- Main file docstrings
- File names and structure
- Parent context]

## Key Files

| File | Purpose |
|------|---------|
| `main.py` | [Derived from docstring or analysis] |
| `utils.py` | [Derived from docstring or analysis] |

## Structure

[If has subdirectories, list them with brief descriptions]

## Implementation Overview

[Describe how the module works internally:
- Core algorithm or approach used
- Data flow through the module
- Key abstractions and their responsibilities
- State management approach (if applicable)]

## Implementation Details & Gotchas

[Document non-obvious, niche, or project-specific details that developers need to know:
- Unusual patterns or conventions used in this module
- Performance considerations or optimizations
- Edge cases that are handled specially
- Known limitations or technical debt
- Threading/concurrency considerations
- Error handling strategies
- Any "magic" values or thresholds and why they exist
- Compatibility quirks (browser, OS, library versions)
- Order-dependent operations or initialization sequences]

Example format:
- **[Topic]**: [Explanation of the non-obvious detail]

## Dependencies

- **Internal**: [List imports from other project modules]
- **External**: [List third-party dependencies]

## Usage

```[language]
# Example usage if determinable from tests or main files
```

## Testing

```bash
# How to test this module specifically
pytest tests/test_<module>.py
```

## Related

- **Parent**: [../CLAUDE.md](../CLAUDE.md)
- **Children**: [List subdirectories with CLAUDE.md]
- **Related**: [Sibling modules that interact with this one]

<!-- MANUAL NOTES -->
<!-- Add your custom notes below this line - they will be preserved on updates -->
```

### Step 4: Create Root CLAUDE.md with Documentation Index

The ROOT `CLAUDE.md` (at repository root) MUST include a Documentation Index:

```markdown
# [Project Name]

> [Project description from README or package metadata]

## Quick Start

[Setup instructions derived from README, Makefile, or package files]

## Documentation Index

This repository uses hierarchical CLAUDE.md documentation.

### Core Modules
| Path | Description |
|------|-------------|
| [src/CLAUDE.md](src/CLAUDE.md) | Source code overview |
| [src/core/CLAUDE.md](src/core/CLAUDE.md) | Core business logic |

### Supporting
| Path | Description |
|------|-------------|
| [tests/CLAUDE.md](tests/CLAUDE.md) | Testing documentation |
| [scripts/CLAUDE.md](scripts/CLAUDE.md) | Utility scripts |

### Submodules
| Path | Description |
|------|-------------|
| [vendor/lib/CLAUDE.md](vendor/lib/CLAUDE.md) | External library (submodule) |

## Architecture

### System Overview

[Describe the overall system architecture - what type of application is this?]
- Monolith / Microservices / Serverless / CLI / Library
- Primary runtime: Python/Node/Rust/Go/JVM
- Deployment target: Cloud/On-prem/Edge/Desktop

### Component Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    [Application Name]                    │
├─────────────────────────────────────────────────────────┤
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐   │
│  │   API   │  │  Core   │  │  Data   │  │  Utils  │   │
│  │  Layer  │──│  Logic  │──│  Layer  │  │         │   │
│  └─────────┘  └─────────┘  └─────────┘  └─────────┘   │
│       │            │            │                       │
│       ▼            ▼            ▼                       │
│  [External]   [Internal]   [Database]                   │
└─────────────────────────────────────────────────────────┘
```

### Layer Responsibilities

| Layer | Location | Responsibility | Can Depend On |
|-------|----------|----------------|---------------|
| API/Interface | `src/api/` | HTTP handlers, CLI commands | Core, Utils |
| Core/Domain | `src/core/` | Business logic, models | Data, Utils |
| Data/Persistence | `src/data/` | Database, external APIs | Utils only |
| Utils/Common | `src/utils/` | Shared utilities | Nothing (leaf) |

### Data Flow

1. **Request Flow**: Entry point → Validation → Core Logic → Data Layer → Response
2. **Error Handling**: [How errors propagate through layers]
3. **Authentication**: [Where auth is checked, how context is passed]

### Key Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Database | PostgreSQL/SQLite/MongoDB | [Why this was chosen] |
| API Style | REST/GraphQL/gRPC | [Why this was chosen] |
| State Management | [Approach] | [Why this was chosen] |

### Dependencies

#### External Services
- [Service 1]: Purpose, how it's used
- [Service 2]: Purpose, how it's used

#### Key Libraries
- [Library 1]: Why it's used, version constraints
- [Library 2]: Why it's used, version constraints

### Constraints & Rules

1. **Dependency Direction**: Higher layers depend on lower layers, never reverse
2. **No Circular Dependencies**: Modules must form a DAG
3. **Interface Boundaries**: Cross-layer communication via defined interfaces
4. **[Project-specific rule]**: [Description]

## Design Requirements & Standards

**IMPORTANT**: All new code MUST adhere to these requirements. Violations will cause CI failures or code review rejection.

### Required Libraries & Frameworks
[List libraries that MUST be used for specific purposes - do not introduce alternatives]

| Purpose | Required Library | Notes |
|---------|------------------|-------|
| Data validation | Pydantic | All API inputs/outputs must use Pydantic models |
| Database ORM | SQLAlchemy | No raw SQL except in migrations |
| HTTP client | httpx | Not requests - we need async support |
| Testing | pytest | With pytest-asyncio for async tests |

### Required Tooling (Must Pass)
[List tools that must pass before merge - these run in CI]

| Tool | Command | Requirement |
|------|---------|-------------|
| Type checker | `mypy .` | Zero errors, strict mode |
| Linter | `ruff check .` | Zero errors |
| Formatter | `ruff format --check .` | Must be formatted |
| Tests | `pytest` | 100% pass, >80% coverage |

### Design Patterns (Enforced)
[List patterns that MUST be followed - include rationale]

- **Dependency Injection**: All services receive dependencies via constructor, no global imports of concrete implementations
- **Repository Pattern**: Data access only through repository interfaces, not direct ORM queries in business logic
- **Result Types**: Return `Result[T, Error]` instead of raising exceptions for expected failures
- **DTOs at Boundaries**: Use DTOs/Pydantic models at API boundaries, domain models internally

### Coding Conventions
[Project-specific conventions that may differ from language defaults]

- **Naming**: Use `snake_case` for all Python, `_private` prefix for internal methods
- **Imports**: Absolute imports only, no relative imports except within same package
- **Error messages**: All user-facing errors must be i18n-ready (use error codes)
- **Logging**: Use structured logging with `structlog`, include correlation IDs
- **Async**: Prefer async for I/O operations, sync only for CPU-bound code

### Anti-patterns (Explicitly Forbidden)
[List things that MUST NOT be done]

- ❌ No `print()` statements - use logging
- ❌ No `# type: ignore` without justification comment
- ❌ No hardcoded secrets/URLs - use config
- ❌ No `SELECT *` - always specify columns
- ❌ No business logic in API handlers - delegate to services

## Development

[Development workflow, how to contribute]

<!-- MANUAL NOTES -->
```

### Index Generation

After creating all CLAUDE.md files, update root CLAUDE.md with the index:

1. Find all CLAUDE.md files: `find . -name "CLAUDE.md" -type f | sort`
2. Generate relative paths from root
3. Extract description from each file's first line after `# ` or `> `
4. Categorize:
   - **Core**: `src/`, `lib/`, `pkg/`, `app/`, `internal/`, `cmd/`
   - **Supporting**: `tests/`, `scripts/`, `tools/`, `docs/`, `config/`
   - **Included**: Folders from `--include-folders` and git submodules
5. Update only the Documentation Index section (preserve rest of file)

### Incremental Update System (Version-Aware Updates)

When `--existing=update` is used, the system performs **incremental updates** based on version deltas instead of full regeneration.

#### Version Detection

1. **Check for `<!-- dx-metadata -->` comment** at the top of existing CLAUDE.md
2. **Extract version info**:
   ```
   <!-- dx-metadata
   command: init-claude-md
   command-version: 1.0.0
   schema-version: 1.0.0
   generated-at: 2025-01-18T10:30:00Z
   update-history:
     - 1.0.0:2025-01-18
   -->
   ```
3. **Legacy files without metadata**: Treat as version `0.0.0` (full regeneration with consolidation)

#### Delta Application (for versioned files)

1. **Load changelog**: Read `changelogs/init-claude-md.changelog.yaml`
2. **Find applicable deltas**: All entries between existing version and current version
3. **Apply section changes in order**:
   - **Added sections**: Insert at specified position
   - **Removed sections**: Delete (warn if has custom content)
   - **Modified sections**: Apply transformation
4. **Refresh dynamic content**: Update Key Files, Dependencies from current analysis
5. **Run consolidation**: Remove duplicates, merge similar content

#### Legacy File Migration (0.0.0 → Current)

Files without version metadata are treated as legacy (`0.0.0`):

1. **Analyze existing structure**: Identify which sections exist
2. **Map to current schema**: Match existing headings to schema sections
3. **Add missing sections**: Insert new required sections from current schema
4. **Preserve all existing content**: Keep user-written content intact
5. **Add version metadata**: Embed `<!-- dx-metadata -->` at top
6. **Run consolidation**: Clean up any duplicates

#### Consolidation Rules

| Rule | Threshold | Action |
|------|-----------|--------|
| Duplicate paragraphs | >85% similarity | Keep more complete version |
| Similar code examples | >70% similarity | Merge into single example |
| Cross-section duplicates | Exact match | Keep in primary section only |
| Duplicate dependencies | Exact match | Single listing |

### Execution Steps

1. **Scan repository structure**: Build tree of all directories
2. **Parse include/exclude lists**:
   - Parse `--include-folders` into folder names and relative paths
   - Parse `--exclude-folders` into folder names and relative paths
3. **Load existing .gitmodules**: Identify git submodules (treated as included)
4. **Filter candidates**:
   - Apply default exclusions (node_modules, venv, etc.)
   - Apply `--exclude-folders` exclusions
   - Apply `--include-folders` inclusions (overrides default exclusions)
   - Respect `--depth` limit
5. **Handle existing CLAUDE.md files**:
   - Find all existing CLAUDE.md files in candidate directories
   - **Extract version from `<!-- dx-metadata -->`** (or treat as `0.0.0` if missing)
   - If `--existing=skip`: Mark existing files as "skip", only process new directories
   - If `--existing=update`: Mark existing files for **incremental update**
   - If `--existing` not specified and existing files found:
     - Use `AskUserQuestion` to prompt user:
       - "Found N existing CLAUDE.md files. How should they be handled?"
       - Options: "Skip existing (only create new)" / "Update existing (preserve manual notes)"
6. **Analyze each candidate**:
   - Read existing README.md, source files
   - For updates: Read existing CLAUDE.md and extract `<!-- MANUAL NOTES -->` section
   - For updates: **Load changelog and compute delta from existing version**
   - Identify language and purpose
   - Determine dependencies
7. **Generate content**: Create or update CLAUDE.md
   - For new files: Generate full content with version metadata
   - For versioned updates: **Apply changelog deltas only**
   - For legacy updates (0.0.0): Full regeneration with consolidation
   - **Always preserve everything after `<!-- MANUAL NOTES -->`**
8. **Consolidation pass**: Deduplicate and merge similar content
9. **Handle included folders**:
   - For git submodules: init if needed (`git submodule update --init`)
   - Recurse into explicitly included folders
10. **Update root index**: Add Documentation Index to root CLAUDE.md
11. **Report summary**: Distinguish between created, updated (incremental), and updated (full)

### Dry Run Output

If `--dry-run`:
```
=== CLAUDE.md Initialization (Dry Run) ===

Would create 9 new files:
  ./CLAUDE.md (root - with index)
  ./src/CLAUDE.md
  ./src/core/CLAUDE.md
  ./src/api/CLAUDE.md
  ./src/utils/CLAUDE.md
  ./tests/CLAUDE.md
  ./scripts/CLAUDE.md
  ...

Would update 3 existing files (--existing=update):
  ./docs/CLAUDE.md (preserving manual notes)
  ./lib/CLAUDE.md (preserving manual notes)
  ./config/CLAUDE.md (preserving manual notes)

Would skip (--existing=skip): 3 files
  ./docs/CLAUDE.md
  ./lib/CLAUDE.md
  ./config/CLAUDE.md

Would skip (default exclusions): 45 directories
  ./node_modules/...
  ./venv/...

Would skip (--exclude-folders): 2 directories
  ./legacy/...
  ./src/deprecated/...

Explicitly included (--include-folders): 2
  ./vendor/lib-a
  ./generated/api

Git submodules found: 1
  ./vendor/external-lib

Run without --dry-run to create/update files.
```

### Final Output

```
=== CLAUDE.md Initialization Complete ===

Created: 9 new files (v1.0.0)
Updated (incremental): 2 files (v0.9.0 → v1.0.0)
Updated (full/legacy): 1 file (v0.0.0 → v1.0.0)
Skipped: 0 files
Excluded: node_modules, venv, .git, target

New files:
  [NEW] ./CLAUDE.md (root with Documentation Index)
  [NEW] ./src/CLAUDE.md
  [NEW] ./src/core/CLAUDE.md
  ...

Incremental updates (delta applied):
  [INC] ./docs/CLAUDE.md (v0.9.0 → v1.0.0)
        + Added: ## Implementation Details & Gotchas
        ~ Modified: ## Key Files (added Lines column)
  [INC] ./lib/CLAUDE.md (v0.9.0 → v1.0.0)
        + Added: ## Implementation Details & Gotchas

Legacy migrations (full regeneration):
  [MIG] ./config/CLAUDE.md (v0.0.0 → v1.0.0)
        Consolidation: Merged 2 duplicate paragraphs

Root Documentation Index updated with 12 entries.

Next steps:
  - Review generated/updated files
  - Add or update manual notes in <!-- MANUAL NOTES --> sections
  - Run '/dx:pull-commit-pr' to commit and create a PR
```
