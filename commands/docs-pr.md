---
description: Pull latest changes, update CLAUDE.md files recursively with documentation, commit and create PR
argument-hint: "[branch-name]"
allowed-tools: ["Bash", "Read", "Write", "Edit", "Glob", "Grep", "Task"]
---

# Documentation Update & PR Workflow

## Task

Execute the following workflow to update documentation and create a PR.

### Step 1: Check Current State

First, gather information about the repository:

1. Check git status: `git status --short`
2. Get current branch: `git branch --show-current`
3. Check remote: `git remote -v | head -1`
4. Identify default branch: `git symbolic-ref refs/remotes/origin/HEAD | sed 's@^refs/remotes/origin/@@'` (fallback to "main")

### Arguments
- `branch-name`: Optional name for the documentation branch (default: `docs/update-claude-md-<timestamp>`)

### Step 2: Pull Latest Changes
- Fetch and pull the latest changes from the default branch (main/master)
- If there are uncommitted changes, stash them first with `git stash`
- Pull with `git pull origin <default-branch>`

### Step 3: Create Documentation Branch
- Create a new branch named: `docs/update-claude-md-$1` (use timestamp like `docs/update-claude-md-$(date +%Y%m%d-%H%M%S)` if $1 not provided)
- Branch from the latest main/master

### Step 4: Find and Update All CLAUDE.md Files
- Use Glob to find ALL `CLAUDE.md` files recursively in the repository
- For each CLAUDE.md file found:
  1. Read the current content
  2. Analyze the directory it's in to understand the module/component
  3. Check for recent changes in that directory using `git log --oneline -10 -- <directory>`
  4. Update the CLAUDE.md with:
     - Current project structure (list key files)
     - Key files and their purposes
     - Recent significant changes (summarize from git log)
     - Dependencies (if applicable - check imports, Cargo.toml, package.json, etc.)
     - Build/test instructions specific to that module
  5. Preserve any existing content marked with `<!-- MANUAL -->` or `<!-- MANUAL NOTES -->`
  6. For the ROOT CLAUDE.md, ensure it has a **Documentation Index** section listing all other CLAUDE.md files with relative paths

### Step 5: Commit Changes
- Stage all modified CLAUDE.md files: `git add **/CLAUDE.md`
- Create a commit with message: `docs: update CLAUDE.md files with latest project state`

### Step 6: Push and Create PR
- Push the branch to remote: `git push -u origin <branch-name>`
- Create a pull request using `gh pr create` with:
  - Title: `docs: Update CLAUDE.md documentation`
  - Body: Summary of what was updated in each CLAUDE.md file, including:
    - Number of files updated
    - List of files modified
    - Brief description of changes per file

### Important Guidelines
- Do NOT modify any code files, only CLAUDE.md files
- If a directory lacks a CLAUDE.md but seems significant, note it in the PR description but don't create one (suggest using `/dx:init-claude-md` for that)
- Preserve existing manual notes sections
- Include the count of files updated in the PR description
- If no changes are needed (all CLAUDE.md files are up to date), report that and don't create an empty PR
