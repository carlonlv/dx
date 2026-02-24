# agents/

> Specialized sub-agents for automated code analysis and documentation tasks.

## Purpose

This directory contains agent definitions that are spawned by commands to handle specific autonomous tasks. Each agent has its own set of allowed tools and specialized instructions for deep analysis work.

## Key Files

| File | Purpose |
|------|---------|
| `project-detector.md` | Detects project type, language, build system, and environment requirements |
| `code-reviewer.md` | Multi-aspect code review analyzer for comprehensive review documentation |
| `claude-md-writer.md` | Specialized agent for analyzing directories and writing contextual CLAUDE.md files |
| `consolidator.md` | Deduplicates and consolidates CLAUDE.md content during updates |

## Agent Structure

Each agent file uses YAML frontmatter to define:
- `description`: What the agent does (shown in agent selection)
- `tools`: List of tools the agent can use (Bash, Read, Write, Glob, Grep)

The markdown body contains:
- System prompt with detailed instructions
- Analysis strategies and heuristics
- Output format specifications
- Quality checklists

## Usage

Agents are invoked by commands via the Task tool:
```
Task(subagent_type="dx:project-detector", prompt="Analyze /path/to/project")
```

## Dependencies

### Internal
- Used by: [`../commands/`](../commands/CLAUDE.md) - Commands spawn these agents

### External
- Claude Code Task tool system
- Standard file system tools (Read, Write, Glob, Grep, Bash)

## Related Documentation

- **Parent**: [../CLAUDE.md](../CLAUDE.md)
- **Related**: [../commands/CLAUDE.md](../commands/CLAUDE.md)

<!-- MANUAL NOTES -->
<!-- Add custom notes below this line - they will be preserved on updates -->
