---
description: Generate comprehensive code review documentation covering architecture, dead code, duplicates, DB queries, implementation gaps, simplifications, TODOs, magic values, and deprecated code
argument-hint: "[path] [--aspects=all|arch,dead,dup,db,gaps,simple,todo,magic,deprecated] [--output=markdown|json] [--priority=P0,P1,P2] [--top=N]"
allowed-tools: ["Bash", "Read", "Write", "Glob", "Grep", "Task"]
---

# Comprehensive Code Review Documentation Generator

## Task

Generate a comprehensive code review document analyzing the codebase across multiple dimensions. Output to `CODE_REVIEW_REPORT.md`.

### Step 1: Gather Repository Context

First, collect information about the repository:

1. Check recent changes: `git log --oneline -20`
2. Detect languages: Find files by extension (.py, .rs, .ts, .js, .go, .java) and count

### Arguments
- `path`: Directory or file to analyze (default: entire repository, excluding node_modules, venv, target, etc.)
- `--aspects`: Comma-separated list of aspects to analyze (default: all)
  - `arch` - Architecture violations
  - `dead` - Dead code
  - `dup` - Duplicated code
  - `db` - Database query issues
  - `gaps` - Implementation gaps
  - `simple` - Simplification opportunities
  - `todo` - TODO/FIXME tracking
  - `magic` - Magic/hardcoded values
  - `deprecated` - Deprecated code not removed
- `--output`: Output format (default: markdown)
- `--priority`: Filter to show only specified priorities (e.g., `--priority=P0,P1`)
- `--top=N`: Limit findings per aspect (default: 50)

---

## Priority Classification System

ALL findings MUST be assigned a priority level:

| Priority | Label | Description | Action Timeline |
|----------|-------|-------------|-----------------|
| P0 | [CRIT] **Critical** | Security vulnerabilities, data loss risk, blocking bugs | Immediate |
| P1 | [HIGH] **High** | Breaking changes, overdue deprecations, failing functionality | This sprint |
| P2 | [MED] **Medium** | Performance issues, code quality, maintainability | Next sprint |
| P3 | [LOW] **Low** | Style issues, minor improvements, suggestions | Backlog |
| P4 | [INFO] **Info** | Observations, metrics, non-actionable notes | No action needed |

---

## Analysis Aspects

### A. Architecture Violations (`arch`)

**Goal**: Identify where implementation deviates from documented architecture.

**Process**:
1. Read architecture documentation: `CLAUDE.md`, `ARCHITECTURE.md`, `DESIGN.md`, `docs/`
2. Extract documented patterns: layer separation, module boundaries, dependency rules
3. Scan for violations: wrong imports, boundary crossings, naming mismatches

**Priority Assignment**:
- P0: Security boundary violations
- P1: Layer violations causing bugs or circular dependencies
- P2: Dependency direction issues
- P3: Minor naming inconsistencies

**Output**:
```markdown
### Architecture Violations

#### [CRIT] P0 - Critical
| File | Violation | Expected | Reference |
|------|-----------|----------|-----------|

#### [HIGH] P1 - High
| File | Violation | Expected | Reference |
|------|-----------|----------|-----------|
| src/api/user.py:45 | Direct DB import in API layer | Use service layer | ARCHITECTURE.md:L30 |
```

---

### B. Dead Code (`dead`)

**Goal**: Find code that is never executed or referenced.

**Detection**:
1. Unreferenced functions/methods (defined but never called)
2. Unreachable code (after return/raise/break)
3. Unused imports
4. Unused variables
5. Commented-out code blocks (>10 lines)
6. Orphan files (not imported anywhere)

**CRITICAL: Distinguishing from Implementation Gaps**:
- Dead code: WAS used, no longer is (has git history of being referenced)
- Implementation gap: Was MEANT to be used, never was (has TODO, raises NotImplementedError)

**Evidence for Dead Code**:
- Git blame shows it was previously called
- Marked with `@deprecated` or `# deprecated`
- In files named with "old", "backup", "legacy"
- Complete implementation with no callers

**Priority Assignment**:
- P0: Dead code with security implications (old auth, disabled validation)
- P1: Entire unused modules/files
- P2: Unused functions >20 lines
- P3: Unused imports, small functions

---

### C. Duplicated Code (`dup`)

**Goal**: Find code duplication that could be refactored.

**Detection**:
1. Exact duplicates (>5 identical lines)
2. Near duplicates (same logic, minor variations)
3. Pattern duplicates (same algorithm, different data)
4. Copy-paste signatures (similar variable names)

**Priority Assignment**:
- P0: Duplicated security/validation logic (inconsistent = vulnerability)
- P1: Large duplicates >50 lines
- P2: Medium duplicates 20-50 lines
- P3: Small duplicates <20 lines

---

### D. Database Query Issues (`db`)

**Goal**: Identify database performance and security issues.

**Detection Patterns**:
1. N+1 queries (query in loop)
2. SELECT * (fetching unnecessary columns)
3. Missing pagination (unbounded results)
4. Raw string queries (SQL injection risk)
5. Missing eager loading (ORM-specific)
6. Long transactions

**ORM Checks**:
- SQLAlchemy: Missing `joinedload`, `selectinload`
- Django: Missing `select_related`, `prefetch_related`
- Prisma: Missing `include`

**Priority Assignment**:
- P0: SQL injection vulnerabilities
- P1: N+1 in hot paths, missing indexes on large tables
- P2: SELECT *, missing eager loading
- P3: Minor optimization opportunities

---

### E. Implementation Gaps (`gaps`)

**Goal**: Find incomplete or missing implementations.

**CRITICAL: This is NOT dead code**. These are things that SHOULD work but DON'T.

**Detection Signals**:
1. `raise NotImplementedError`
2. `pass` in non-abstract methods
3. `# TODO: implement`
4. `return None` where value expected
5. Partial CRUD (Create exists, Delete missing)
6. API endpoints returning 501
7. Config options not respected
8. Empty event handlers
9. Placeholder return values

**Priority Assignment**:
- P0: Security features not implemented
- P1: Core features incomplete, documented features missing
- P2: Secondary features incomplete
- P3: Nice-to-have features missing

---

### F. Simplification Opportunities (`simple`)

**Goal**: Find overly complex code.

**Patterns**:
1. Deep nesting (>3 levels) - use early returns
2. Long functions (>50 lines) - extract methods
3. Complex conditionals - simplify logic
4. Manual null checks - use optional chaining
5. Verbose loops - use map/filter/comprehensions
6. Premature abstraction - inheritance where composition works

**Priority Assignment**:
- P0: Complexity hiding bugs
- P1: Cyclomatic complexity >15
- P2: Cyclomatic complexity 10-15
- P3: Minor simplifications

---

### G. TODO/FIXME Tracking (`todo`)

**Goal**: Catalog and prioritize TODO items.

**Detection**:
- `TODO:`, `FIXME:`, `HACK:`, `XXX:`, `BUG:`, `SECURITY:`
- `@todo`, `@fixme` in docstrings
- `// TODO`, `# TODO`, `/* TODO */`

**Enrichment**:
- Extract author from git blame
- Extract date/age
- Categorize by keyword

**Priority Assignment**:
- P0: `FIXME`, `BUG`, `SECURITY` tags
- P1: TODOs older than 1 year
- P2: TODOs 6-12 months old
- P3: Recent TODOs (<6 months)

---

### H. Magic/Hardcoded Values (`magic`)

**Goal**: Find hardcoded values that should be configurable.

**Detection**:
1. Numeric literals (timeouts, limits, ports)
2. String literals (URLs, paths, API keys)
3. Repeated literals (same value in multiple places)
4. Environment-specific values (localhost, dev URLs)

**Exclusions** (NOT magic values):
- 0, 1, -1 (common indices/flags)
- Empty string, empty array
- Mathematical constants

**Priority Assignment**:
- P0: Hardcoded secrets/credentials/API keys
- P1: Environment-specific hardcoding (prod URLs in code)
- P2: Repeated magic numbers
- P3: Single-use literals that could be constants

---

### I. Deprecated Code Not Removed (`deprecated`)

**Goal**: Find deprecated code that should have been removed.

**Detection**:
1. **Explicit markers**:
   - `@deprecated` decorator/annotation
   - `@Deprecated` (Java)
   - `#[deprecated]` (Rust)
   - `warnings.warn("deprecated", DeprecationWarning)`

2. **Deprecation comments**:
   - `// DEPRECATED:`, `# DEPRECATED:`
   - `// TODO: remove after version X`
   - `// Legacy - remove in next major`

3. **Version-based**:
   - Deprecated for version < current version
   - Past removal date

4. **Using deprecated external APIs**:
   - Deprecated library methods
   - Framework APIs marked deprecated

5. **Soft signals**:
   - `_legacy`, `_old`, `_deprecated` in names
   - Files in `deprecated/`, `legacy/` directories

**Priority Assignment**:
- P0: Overdue removal with security implications
- P1: Explicitly overdue (past removal date/version)
- P2: Using deprecated external APIs
- P3: Soft deprecation signals

---

## Output Document Structure

Generate `CODE_REVIEW_REPORT.md`:

```markdown
# Code Review Report

**Generated**: [timestamp]
**Repository**: [repo name]
**Branch**: [current branch]
**Scope**: [analyzed path]
**Aspects Analyzed**: [list]

---

## Executive Summary

### Issues by Priority

| Priority | Count | Breakdown |
|----------|-------|-----------|
| [CRIT] P0 Critical | 3 | 1 security, 2 deprecated |
| [HIGH] P1 High | 12 | 5 dead, 4 gaps, 3 deprecated |
| [MED] P2 Medium | 28 | 10 db, 8 dup, 10 simple |
| [LOW] P3 Low | 45 | Various |
| [INFO] P4 Info | 15 | Metrics |

### Critical Issues (Immediate Action)

| ID | Aspect | Location | Issue |
|----|--------|----------|-------|
| MAGIC-001 | Magic Values | config/api.py:12 | Hardcoded API key |
| DEPRECATED-001 | Deprecated | auth/old.py | 2 years overdue removal |

---

## Findings by Priority

### [CRIT] P0 - Critical (3 issues)

#### [MAGIC-001] Hardcoded API Key
- **Aspect**: Magic Values
- **File**: config/api.py:12
- **Code**: `api_key = "sk-live-..."`
- **Risk**: Credential exposure in source control
- **Fix**: Move to environment variable `API_KEY`

#### [DEPRECATED-001] Overdue Security Module Removal
- **Aspect**: Deprecated
- **File**: auth/legacy_auth.py (entire file)
- **Deprecated Since**: v1.0 (2022-01)
- **Removal Target**: v2.0 (2023-01)
- **Current Version**: v4.2
- **Risk**: Unmaintained security code still accessible
- **Fix**: Delete file, ensure oauth.py handles all cases

[Continue for all P0...]

### [HIGH] P1 - High (12 issues)
[Grouped by aspect with details]

### [MED] P2 - Medium (28 issues)
[Summary tables, less detail]

### [LOW] P3 - Low (45 issues)
[Compact tables only]

---

## Findings by Aspect

### Architecture Violations
[All findings for this aspect, sorted by priority]

### Dead Code
[...]

### Duplicated Code
[...]

### Database Queries
[...]

### Implementation Gaps
[...]

### Simplification Opportunities
[...]

### TODO/FIXME Items
[...]

### Magic/Hardcoded Values
[...]

### Deprecated Code
[...]

---

## Recommended Action Plan

### Sprint 0 (Immediate - P0)
- [ ] MAGIC-001: Remove hardcoded API key
- [ ] DEPRECATED-001: Delete legacy_auth.py
- [ ] ARCH-001: Fix auth bypass

### Sprint 1 (P1)
- [ ] DEAD-001 through DEAD-005: Remove unused modules
- [ ] GAP-001 through GAP-004: Complete implementations
- [ ] DEPRECATED-002 through DEPRECATED-004: Remove overdue code

### Backlog (P2/P3)
- [ ] Address as capacity allows
- [ ] Consider automation for style issues

---

## Metrics

- Total lines analyzed: X
- Files scanned: Y
- Time taken: Z seconds

---

*Generated by `/dx:code-review-docs`*
*Run with specific aspects: `--aspects=dead,gaps,deprecated`*
*Filter by priority: `--priority=P0,P1`*
```

---

## Execution Notes

1. Use Task tool to spawn specialized agents for large codebases
2. Show progress during analysis
3. Every finding MUST have file:line reference
4. Assign confidence scores when uncertain
5. Group related findings
6. Provide actionable fixes, not just observations
