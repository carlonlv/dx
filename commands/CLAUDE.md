# commands/

> Slash commands that automate developer workflows like testing, documentation, and code review.

## Purpose

This directory contains command definitions that users invoke with `/dx:<command>`. Each command provides a complete workflow for common developer tasks, integrating linting, testing, documentation generation, and Git operations.

## Key Files

| File | Purpose |
|------|---------|
| `help.md` | Show DX plugin documentation and customization guide |
| `lint-test.md` | Run language-aware linters, type checkers, and test suites |
| `init-claude-md.md` | Initialize hierarchical CLAUDE.md documentation structure |
| `pull-commit-pr.md` | Update CLAUDE.md files and create a pull request |
| `code-review-docs.md` | Generate comprehensive multi-aspect code review report |

## Command Structure

Each command file uses YAML frontmatter to define:
- `description`: Short description shown in command listings
- `argument-hint`: Usage hint for arguments (e.g., `[--flag] [arg]`)
- `allowed-tools`: Tools the command can use

The markdown body contains:
- Task description and workflow steps
- Argument documentation
- Examples and expected output

## Available Commands

| Command | Invocation | Purpose |
|---------|------------|---------|
| Help | `/dx:help [cmd]` | Show documentation |
| Check & Test | `/dx:lint-test` | Run linters and tests |
| Init Docs | `/dx:init-claude-md` | Create CLAUDE.md hierarchy |
| Docs PR | `/dx:pull-commit-pr` | Update docs and create PR |
| Code Review | `/dx:code-review-docs` | Generate review report |

## Usage

Invoke commands from Claude Code:
```
/dx:lint-test --fix
/dx:init-claude-md --depth=3
/dx:pull-commit-pr my-branch-name
```

## Dependencies

### Internal
- Spawns: [`../agents/`](../agents/CLAUDE.md) - Uses agents for complex analysis

### External
- Git CLI - For version control operations
- `gh` CLI - For GitHub PR creation
- Language-specific tools (pytest, eslint, cargo, etc.)

## Related Documentation

- **Parent**: [../CLAUDE.md](../CLAUDE.md)
- **Related**: [../agents/CLAUDE.md](../agents/CLAUDE.md)

<!-- MANUAL NOTES -->
<!-- Add custom notes below this line - they will be preserved on updates -->
