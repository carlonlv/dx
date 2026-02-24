---
description: Show DX plugin documentation, supported commands, workflows, and customization guide
argument-hint: "[command-name] [--fetch] [--customize]"
allowed-tools: ["WebFetch", "WebSearch", "Read", "Write"]
---

# DX Plugin - Developer Experience Toolkit

## Task

Show comprehensive help for the DX plugin. If a specific command name is provided as $1, show detailed help for that command.

### Arguments
- `[command-name]`: Show detailed help for specific command (pull-commit-pr, lint-test, init-claude-md, code-review-docs)
- `--fetch`: Fetch latest documentation from Claude Code official sources
- `--customize`: Show detailed customization instructions for extending the plugin

---

## Supported Commands Overview

| Command | Purpose | Quick Example |
|---------|---------|---------------|
| `/dx:pull-commit-pr` | Update CLAUDE.md files and create PR | `/dx:pull-commit-pr my-branch` |
| `/dx:lint-test` | Run language-aware linters and tests | `/dx:lint-test --fix` |
| `/dx:init-claude-md` | Initialize CLAUDE.md hierarchy | `/dx:init-claude-md --exclude-folders=legacy` |
| `/dx:code-review-docs` | Generate code review report | `/dx:code-review-docs --aspects=dead,gaps` |
| `/dx:help` | This documentation | `/dx:help lint-test` |

---

# Command Documentation

## 1. `/dx:pull-commit-pr` - Documentation PR Creator

### Purpose
Automates the workflow of updating all CLAUDE.md files in a repository with current project state, committing the changes, and creating a pull request.

### Workflow Steps
```
1. PULL         → Fetch latest changes from default branch (main/master)
2. BRANCH       → Create new branch: docs/update-claude-md-<name>
3. DISCOVER     → Find all existing CLAUDE.md files recursively
4. ANALYZE      → For each CLAUDE.md, analyze its directory:
                  - Read current content
                  - Check git log for recent changes
                  - Identify key files and structure
5. UPDATE       → Update each CLAUDE.md with current state
                  - Preserve <!-- MANUAL --> sections
                  - Update structure, dependencies, recent changes
6. INDEX        → Update root CLAUDE.md with Documentation Index
7. COMMIT       → Stage and commit all CLAUDE.md changes
8. PR           → Push branch and create pull request via gh CLI
```

### Arguments

| Argument | Required | Description | Default |
|----------|----------|-------------|---------|
| `branch-name` | No | Name for the documentation branch | `docs/update-claude-md-<timestamp>` |

### Configuration Options
None - this command uses sensible defaults. To skip certain directories, they should be listed in `.gitignore`.

### Prerequisites
- Git repository
- `gh` CLI installed and authenticated
- Remote configured (origin)

### Examples
```bash
# Use auto-generated branch name
/dx:pull-commit-pr

# Specify branch name
/dx:pull-commit-pr quarterly-docs-update

# After running, you'll see:
# - Branch created: docs/update-claude-md-20240115
# - Files updated: 12
# - PR created: https://github.com/user/repo/pull/123
```

### Output
- Modified CLAUDE.md files in place
- New git branch
- Pull request on GitHub

---

## 2. `/dx:lint-test` - Smart Project Checker & Test Runner

### Purpose
Automatically detects your project type(s) and runs the appropriate linters, type checkers, formatters, and test suites. Generates a quality report.

### Workflow Steps
```
1. DETECT       → Identify project type(s) by config files:
                  - Python: pyproject.toml, setup.py, requirements.txt
                  - Rust: Cargo.toml
                  - JavaScript/TypeScript: package.json
                  - Go: go.mod
                  - Java: pom.xml, build.gradle
2. ENVIRONMENT  → Set up environment:
                  - Python: poetry shell / conda activate / venv
                  - Node: detect npm/yarn/pnpm/bun
3. CHECKERS     → Run available checkers (skip if not installed):
                  - Type checking (mypy, tsc, cargo check)
                  - Linting (ruff, eslint, clippy, golangci-lint)
                  - Formatting (black, prettier, cargo fmt)
4. TESTS        → Run test suite:
                  - pytest, cargo test, npm test, go test, etc.
5. REPORT       → Generate CODE_QUALITY_REPORT.md with findings
```

### Arguments

| Argument | Required | Description | Default |
|----------|----------|-------------|---------|
| `--check-only` | No | Run only static analysis, skip tests | false |
| `--test-only` | No | Run only tests, skip checkers | false |
| `--fix` | No | Auto-fix issues where possible | false |
| `--report` | No | Generate CODE_QUALITY_REPORT.md | true |
| `--top=N` | No | Limit report to top N issues per category | 20 |
| `--top=all` | No | Show all issues in report | - |

### Supported Languages & Tools

#### Python
| Tool | Purpose | Install Check |
|------|---------|---------------|
| mypy | Type checking | `which mypy` |
| ruff | Fast linting | `which ruff` |
| black | Code formatting | `which black` |
| pylint | Comprehensive linting | `which pylint` |
| flake8 | Style checking | `which flake8` |
| pytest | Testing | `which pytest` |

**Environment Detection Order:**
1. Poetry (`pyproject.toml` + `poetry.lock`) → `poetry run`
2. Conda (`environment.yml`) → `conda activate`
3. Virtualenv (`venv/`, `.venv/`) → `source activate`
4. System Python

#### Rust
| Tool | Purpose | Install Check |
|------|---------|---------------|
| cargo fmt | Code formatting | Built-in |
| cargo check | Fast compilation check | Built-in |
| cargo clippy | Linting | `cargo clippy --version` |
| cargo test | Testing | Built-in |

#### JavaScript/TypeScript
| Tool | Purpose | Install Check |
|------|---------|---------------|
| eslint | Linting | package.json deps |
| prettier | Formatting | package.json deps |
| tsc | Type checking | package.json deps |
| jest/vitest/mocha | Testing | package.json deps |

**Package Manager Detection:**
1. `pnpm-lock.yaml` → pnpm
2. `yarn.lock` → yarn
3. `bun.lockb` → bun
4. Default → npm

#### Go
| Tool | Purpose | Install Check |
|------|---------|---------------|
| go fmt | Formatting | Built-in |
| go vet | Static analysis | Built-in |
| staticcheck | Extended checks | `which staticcheck` |
| golangci-lint | Comprehensive linting | `which golangci-lint` |
| go test | Testing | Built-in |

#### Java (Maven)
| Tool | Purpose | Command |
|------|---------|---------|
| checkstyle | Style checking | `mvn checkstyle:check` |
| maven test | Testing | `mvn test` |

#### Java (Gradle)
| Tool | Purpose | Command |
|------|---------|---------|
| checkstyle | Style checking | `./gradlew check` |
| gradle test | Testing | `./gradlew test` |

### Examples
```bash
# Run everything with defaults
/dx:lint-test

# Only run linters, skip tests
/dx:lint-test --check-only

# Auto-fix formatting issues
/dx:lint-test --fix

# Show all issues (no truncation)
/dx:lint-test --top=all

# Quick iteration: tests only
/dx:lint-test --test-only
```

### Output
- Console output with progress
- `CODE_QUALITY_REPORT.md` in project root

---

## 3. `/dx:init-claude-md` - Recursive CLAUDE.md Initializer

### Purpose
Creates a hierarchical documentation structure by initializing CLAUDE.md files throughout your repository, including a root index that links to all documentation.

### Workflow Steps
```
1. SCAN         → Build tree of all directories
2. PARSE        → Parse --include-folders and --exclude-folders lists
3. FILTER       → Apply exclusions (default + --exclude-folders)
                  Apply inclusions (--include-folders overrides defaults)
4. CANDIDATES   → Select directories needing CLAUDE.md:
                  - Package roots (has __init__.py, package.json, etc.)
                  - Significant dirs (src, lib, tests, scripts, etc.)
                  - Dirs with >3 source files
                  - Explicitly included folders
5. EXISTING     → Handle existing CLAUDE.md files:
                  - --existing=skip: Only process new directories
                  - --existing=update: Update existing (preserve manual notes)
                  - No flag: Prompt user for choice
6. ANALYZE      → For each candidate:
                  - Read existing README, source files
                  - For updates: Extract manual notes section
                  - Identify purpose, structure, dependencies
7. GENERATE     → Create new or update existing CLAUDE.md
8. INDEX        → Create/update root CLAUDE.md with full index
9. REPORT       → Summary of created/updated files
```

### Arguments

| Argument | Required | Description | Default |
|----------|----------|-------------|---------|
| `--depth=N` | No | Maximum directory depth to traverse | 3 |
| `--include-folders=LIST` | No | Force include folders (comma-separated names or ./paths) | - |
| `--exclude-folders=LIST` | No | Exclude folders (comma-separated names or ./paths) | - |
| `--existing=skip\|update` | No | Handle existing CLAUDE.md: `skip` or `update` (preserves manual notes) | prompt |
| `--dry-run` | No | Preview without creating/updating files | false |

### Directory Selection Criteria

**Always Create CLAUDE.md For:**
| Criterion | Examples |
|-----------|----------|
| Package roots | Contains `__init__.py`, `package.json`, `Cargo.toml`, `go.mod` |
| Source directories | Named `src`, `lib`, `pkg`, `internal`, `cmd`, `app`, `core` |
| Utility directories | Named `utils`, `helpers`, `common`, `shared` |
| API directories | Named `api`, `services`, `handlers`, `routes` |
| Test directories | Named `tests`, `test`, `spec`, `__tests__` |
| Script directories | Named `scripts`, `tools`, `bin` |
| Config directories | Named `config`, `configs`, `settings` |
| Substantial code | More than 3 source files of same language |

**Default Exclusions** (can be overridden with `--include-folders`):
```
node_modules, .npm, .yarn
venv, .venv, .tox, __pycache__, .pytest_cache, .mypy_cache
target (Rust), dist, build, out
.git, .github, .gitlab
.idea, .vscode
*.egg-info
```

Additional folders can be excluded with `--exclude-folders`.

### Root CLAUDE.md Index Structure
```markdown
## Documentation Index

### Core Modules
| Path | Description |
|------|-------------|
| [src/CLAUDE.md](src/CLAUDE.md) | Main source code |
| [src/core/CLAUDE.md](src/core/CLAUDE.md) | Core business logic |

### Supporting
| Path | Description |
|------|-------------|
| [tests/CLAUDE.md](tests/CLAUDE.md) | Test documentation |

### Included Folders
| Path | Description |
|------|-------------|
| [vendor/lib/CLAUDE.md](vendor/lib/CLAUDE.md) | External dependency |
```

### Examples
```bash
# Initialize with default depth (3) - prompts if existing files found
/dx:init-claude-md

# Go deeper into nested structures
/dx:init-claude-md --depth=5

# Preview what would be created/updated
/dx:init-claude-md --dry-run

# Skip existing CLAUDE.md files (only create new ones)
/dx:init-claude-md --existing=skip

# Update existing CLAUDE.md files (preserves manual notes)
/dx:init-claude-md --existing=update

# Include specific folders (by name - matches anywhere)
/dx:init-claude-md --include-folders=vendor,generated

# Include specific folders (by path - exact match)
/dx:init-claude-md --include-folders=./vendor/lib,./src/generated

# Exclude specific folders
/dx:init-claude-md --exclude-folders=legacy,deprecated

# Exclude by path
/dx:init-claude-md --exclude-folders=./src/old,./experiments

# Combined: include vendor, exclude legacy, update existing
/dx:init-claude-md --include-folders=vendor --exclude-folders=legacy --existing=update

# Full initialization with all options
/dx:init-claude-md --depth=4 --include-folders=./vendor --exclude-folders=experimental --existing=skip
```

### Output
- Created new CLAUDE.md files in qualifying directories
- Updated existing CLAUDE.md files (if `--existing=update`)
- Root CLAUDE.md with Documentation Index
- Summary report distinguishing new vs updated files

---

## 4. `/dx:code-review-docs` - Multi-Aspect Code Review

### Purpose
Generates a comprehensive code review report analyzing the codebase across 9 different aspects, with prioritized findings and actionable recommendations.

### Workflow Steps
```
1. SCOPE        → Determine analysis scope (path or full repo)
2. ASPECTS      → Select which aspects to analyze
3. ANALYZE      → For each aspect:
                  - Scan codebase for patterns
                  - Collect evidence
                  - Assign priority levels
4. CORRELATE    → Cross-reference findings
5. PRIORITIZE   → Sort by P0 > P1 > P2 > P3 > P4
6. REPORT       → Generate CODE_REVIEW_REPORT.md
7. ACTIONS      → Create recommended action plan
```

### Arguments

| Argument | Required | Description | Default |
|----------|----------|-------------|---------|
| `path` | No | Directory or file to analyze | Repository root |
| `--aspects=LIST` | No | Comma-separated aspects | all |
| `--output=FORMAT` | No | Output format (markdown/json) | markdown |
| `--priority=LIST` | No | Filter by priority levels | all |
| `--top=N` | No | Limit findings per aspect | 50 |

### Analysis Aspects

| Aspect | Flag | Description |
|--------|------|-------------|
| Architecture | `arch` | Violations of documented architecture |
| Dead Code | `dead` | Unreferenced, unreachable code |
| Duplicated Code | `dup` | Copy-paste and near-duplicate code |
| Database Queries | `db` | N+1, SQL injection, missing indexes |
| Implementation Gaps | `gaps` | NotImplementedError, TODOs, stubs |
| Simplification | `simple` | Overly complex code |
| TODOs | `todo` | TODO/FIXME/HACK tracking |
| Magic Values | `magic` | Hardcoded values needing config |
| Deprecated | `deprecated` | Deprecated code not removed |

### Priority Levels

| Level | Label | Description | Examples |
|-------|-------|-------------|----------|
| P0 | [CRIT] Critical | Security, data loss, blocking | Hardcoded secrets, SQL injection |
| P1 | [HIGH] High | Breaking, overdue | Overdue deprecations, failing features |
| P2 | [MED] Medium | Performance, quality | N+1 queries, complexity |
| P3 | [LOW] Low | Style, minor | Unused imports, small duplicates |
| P4 | [INFO] Info | Observations | Metrics, counts |

### Aspect Details

#### `arch` - Architecture Violations
- Reads: CLAUDE.md, ARCHITECTURE.md, DESIGN.md
- Checks: Layer boundaries, dependency directions, naming
- P0: Security boundary violations
- P1: Circular dependencies, wrong layer access

#### `dead` - Dead Code
- Detects: Unused functions, unreachable code, orphan files
- Distinguishes from implementation gaps by git history
- P1: Entire unused modules
- P2: Unused functions >20 lines

#### `dup` - Duplicated Code
- Detects: Exact matches, near-duplicates, pattern copies
- P0: Duplicated security logic
- P2: 20-50 line duplicates

#### `db` - Database Issues
- Detects: N+1, SELECT *, missing eager loading, raw queries
- ORM-aware: SQLAlchemy, Django, Prisma
- P0: SQL injection
- P1: N+1 in hot paths

#### `gaps` - Implementation Gaps
- Detects: NotImplementedError, pass statements, placeholder returns
- NOT dead code - these were never completed
- P1: Core features incomplete

#### `simple` - Simplification
- Detects: Deep nesting, long functions, complex conditionals
- P1: Cyclomatic complexity >15

#### `todo` - TODO Tracking
- Detects: TODO, FIXME, HACK, XXX, BUG comments
- Enriches: Author (git blame), age
- P0: SECURITY/BUG tags
- P1: >1 year old

#### `magic` - Magic Values
- Detects: Hardcoded numbers, strings, URLs
- P0: Exposed secrets/credentials
- P2: Repeated magic numbers

#### `deprecated` - Deprecated Code
- Detects: @deprecated, deprecation warnings, overdue removals
- P0: Security-related overdue removal
- P1: Past removal date/version

### Examples
```bash
# Full analysis
/dx:code-review-docs

# Analyze specific directory
/dx:code-review-docs src/

# Only check for dead code and gaps
/dx:code-review-docs --aspects=dead,gaps

# Only critical and high priority
/dx:code-review-docs --priority=P0,P1

# Quick scan of most actionable issues
/dx:code-review-docs --aspects=dead,gaps,deprecated --priority=P0,P1,P2

# JSON output for CI integration
/dx:code-review-docs --output=json
```

### Output
- `CODE_REVIEW_REPORT.md` with:
  - Executive summary
  - Findings by priority
  - Findings by aspect
  - Recommended action plan

---

# Customization Guide

If `--customize` is specified, show the following:

## Plugin Location
```bash
# Find installed plugin
~/.claude/plugins/dx/          # User scope
./.claude/plugins/dx/          # Project scope
```

## Adding a New Language

Edit `commands/lint-test.md`:

1. Add detection in context section using the bash execution syntax (exclamation mark followed by backtick-wrapped command):
```text
Ruby status: [!][`]which ruby && ruby --version 2>/dev/null || echo "Not found"[`]
```
(Replace [!] with ! and [`] with actual backticks)

2. Add language workflow section:
```markdown
#### Ruby Projects
**Detection**: `Gemfile` exists
**Checkers**: rubocop, sorbet, reek
**Tests**: rspec, minitest
```

## Adding a New Command

Create `commands/my-command.md`:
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

## Modifying Arguments

Edit the command's frontmatter:
```yaml
argument-hint: "[--new-flag] [--another=value]"
```

Then document in the command body.

## Skip Steps via Arguments

Most commands support flags to skip steps:
- `--check-only`: Skip tests
- `--test-only`: Skip checkers
- `--dry-run`: Preview only

---

## Fetching Latest Documentation

If `--fetch` is specified:
1. Search for "Claude Code plugin documentation 2024"
2. Fetch from https://docs.anthropic.com/en/docs/claude-code
3. Summarize updates relevant to plugin development
4. Note any breaking changes

---

*DX Plugin v1.0.0*
*Run `/dx:help <command>` for detailed help on a specific command*
