---
description: Run appropriate checkers and tests based on project type (Python/Rust/JS/Go/etc), generate quality report
argument-hint: "[--check-only | --test-only | --fix] [--report] [--top=N]"
allowed-tools: ["Bash", "Read", "Write", "Glob", "Grep", "Task"]
---

# Smart Project Checker & Test Runner with Quality Report

## Task

Run appropriate checkers and tests for this project, generating a quality report.

### Step 1: Detect Project Type

First, gather information about the project environment by running these commands:

1. Check for config files: `ls -la package.json Cargo.toml pyproject.toml setup.py go.mod pom.xml build.gradle Makefile 2>/dev/null`
2. Check Python: `which python3 && python3 --version`
3. Check Poetry: `which poetry && poetry --version`
4. Check Conda: `which conda && conda info --envs | head -5`
5. Check Cargo: `which cargo && cargo --version`
6. Check Node: `which node && node --version`
7. Check Go: `which go && go version`

Based on the results, determine the project type and available tools.

### Arguments
- `--check-only`: Only run static analysis/linting, skip tests
- `--test-only`: Only run tests, skip checkers
- `--fix`: Attempt to auto-fix issues where possible (black, ruff --fix, cargo fmt, etc.)
- `--report`: Generate a `CODE_QUALITY_REPORT.md` file with findings (default: enabled)
- `--top=N`: Limit report to top N issues per category (default: 20). Use `--top=all` for full output
- No argument: Run both checkers and tests, generate report

### Step 2: Run Language-Specific Workflows

#### Python Projects
**Detection**: `pyproject.toml`, `setup.py`, `requirements.txt`, or `*.py` files

**Environment Setup (in order of preference):**
1. If `pyproject.toml` exists AND poetry is available: `poetry install` (if needed), then use `poetry run`
2. If conda environment file exists (`environment.yml` or `environment.yaml`): activate with `conda activate <env-name>`
3. If `venv`/`.venv` exists: `source venv/bin/activate` or `source .venv/bin/activate`
4. Fall back to system Python

**Checkers (run all that are available, skip gracefully if not installed):**
1. **mypy** (type checking): `poetry run mypy .` or `mypy .` or `python -m mypy .`
2. **ruff** (fast linter): `ruff check .` (add `--fix` if --fix flag passed)
3. **black** (formatter): `black --check .` (remove --check if --fix flag passed)
4. **pylint** (if installed): `pylint **/*.py` or `pylint src/`
5. **flake8** (if installed): `flake8 .`

**Tests:**
1. **pytest** (preferred): `poetry run pytest` or `pytest` or `python -m pytest`
   - With coverage: `pytest --cov` if pytest-cov installed
2. **unittest** (fallback): `python -m unittest discover`

#### Rust Projects
**Detection**: `Cargo.toml` exists

**Checkers:**
1. `cargo fmt --check` (remove --check if --fix flag passed)
2. `cargo check` (fast compilation check)
3. `cargo clippy -- -D warnings` (if clippy installed)

**Build:**
1. `cargo build` (debug build)
2. `cargo build --release` (only if explicitly requested)

**Tests:**
1. `cargo test`
2. `cargo test -- --nocapture` (to see println! output)

#### JavaScript/TypeScript Projects
**Detection**: `package.json` exists

**Package Manager Detection (check in order):**
1. If `pnpm-lock.yaml` exists: use `pnpm`
2. If `yarn.lock` exists: use `yarn`
3. If `bun.lockb` exists: use `bun`
4. Default: `npm`

**Checkers:**
1. `<pm> run lint` (if "lint" script exists in package.json)
2. `<pm> run typecheck` or `<pm> run tsc` (if TypeScript project)
3. `npx eslint .` (if no lint script but eslint in deps)
4. `npx prettier --check .` (if prettier in deps, remove --check if --fix)

**Tests:**
1. `<pm> run test` or `<pm> test`
2. Detect framework: jest, vitest, mocha from package.json

#### Go Projects
**Detection**: `go.mod` exists

**Checkers:**
1. `go fmt ./...` (always formats in place, check with `gofmt -l .` first)
2. `go vet ./...`
3. `staticcheck ./...` (if installed)
4. `golangci-lint run` (if installed)

**Tests:**
1. `go test ./...`
2. With coverage: `go test -cover ./...`
3. With race detection: `go test -race ./...`

#### Java Projects (Maven)
**Detection**: `pom.xml` exists

**Checkers:**
1. `mvn validate`
2. `mvn checkstyle:check` (if checkstyle plugin configured)

**Build & Test:**
1. `mvn clean compile`
2. `mvn test`

#### Java Projects (Gradle)
**Detection**: `build.gradle` or `build.gradle.kts` exists

**Checkers & Build & Test:**
1. `./gradlew check` (includes checkstyle, tests)
2. Or separately: `./gradlew build` then `./gradlew test`

### Step 3: Execution Guidelines

1. **Detect project type first** - Check for config files at root and in subdirectories
2. **Handle monorepos** - If multiple project types found (e.g., Python + Rust), run checks for each
3. **Graceful degradation** - If a tool isn't installed, skip it with a warning, don't fail the whole run
4. **Capture output** - Save stdout/stderr for report generation
5. **Exit codes** - Track which checks passed/failed

### Step 4: Generate Report

Generate `CODE_QUALITY_REPORT.md` with this structure:

```markdown
# Code Quality Report

**Generated**: [timestamp]
**Project**: [project name from git or directory]
**Branch**: [current branch]

## Executive Summary

| Category | Issues | Status |
|----------|--------|--------|
| Type Errors (mypy) | 12 | [WARN] Needs attention |
| Lint Warnings (ruff) | 45 | [WARN] Needs attention |
| Format Issues (black) | 3 | 🔧 Auto-fixable |
| Test Failures | 2 | [FAIL] Critical |
| Test Coverage | 78% | [i] Info |

**Overall Status**: [PASS [PASS] | WARN [WARN] | FAIL [FAIL]]

---

## Type Errors

**Total**: X errors | **Showing**: Top N

| File | Line | Error | Code |
|------|------|-------|------|
| path/to/file.py | 45 | Error message | [error-code] |

---

## Lint Issues

**Total**: X issues | **Showing**: Top N

### Critical/Security
| File | Line | Rule | Message |
|------|------|------|---------|

### Warnings
| File | Line | Rule | Message |
|------|------|------|---------|

---

## Test Results

**Framework**: pytest/cargo test/jest/etc
**Total**: X | **Passed**: Y | **Failed**: Z | **Skipped**: W

### Failed Tests
| Test | File | Error |
|------|------|-------|

### Coverage (if available)
| Module | Coverage |
|--------|----------|

---

## Action Items

### Immediate (Blocking)
1. [ ] Fix failing tests
2. [ ] Resolve type errors

### Recommended
1. [ ] Address lint warnings
2. [ ] Format code with --fix

---
*Generated by `/dx:check-test`*
```

### Top-K Filtering

When `--top=N` is specified (default 20):
1. Show ALL critical/security issues regardless of limit
2. Show top N errors by severity
3. Show top N warnings
4. Always show ALL test failures
5. Truncate style/info issues first
6. Include totals even when truncated: "Showing 20 of 156 issues"

### Output Display

During execution, show progress:
```
=== Project Detection ===
Type: Python (Poetry)
Environment: poetry shell

=== Running Checkers ===
[1/4] mypy... [OK] 0 errors
[2/4] ruff... [WARN] 23 warnings
[3/4] black... [OK] formatted
[4/4] pylint... skipped (not installed)

=== Running Tests ===
pytest... [OK] 42 passed, 0 failed

=== Report Generated ===
CODE_QUALITY_REPORT.md written (45 issues documented)
```
