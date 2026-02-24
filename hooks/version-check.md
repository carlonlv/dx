---
description: Pre-commit hook that detects command changes and prompts for version bumps
tools: Bash, Read, Grep, Glob
event: PreToolUse
match_tool: Bash
match_prompt: "git commit"
---

# Version Check Hook

This hook runs before git commit operations to detect if any dx command files have been modified and prompts for version bumps when the `autoVersionBumpOnCommit` feature flag is enabled.

## When This Hook Runs

- **Event**: Before any `git commit` command
- **Condition**: Only when `autoVersionBumpOnCommit.enabled` is `true` in plugin.json

## Process

### Step 1: Check Feature Flag

Read `.claude-plugin/plugin.json` and check if auto version bump is enabled:

```json
{
  "featureFlags": {
    "autoVersionBumpOnCommit": {
      "enabled": true
    }
  }
}
```

If `enabled: false`, allow commit to proceed without intervention.

### Step 2: Detect Changed Command Files

Run:
```bash
git diff --cached --name-only | grep -E "^commands/.*\.md$"
```

If no command files are staged, allow commit to proceed.

### Step 3: For Each Changed Command

For each modified command file:

1. **Get current version** from frontmatter:
   ```bash
   grep "^version:" commands/changed-file.md | awk '{print $2}'
   ```

2. **Compute content hash** (excluding version line):
   ```bash
   grep -v "^version:" commands/changed-file.md | sha256sum | cut -d' ' -f1
   ```

3. **Compare to stored hash** in `.claude-plugin/command-hashes.json`

4. **If hash differs** (content changed):
   - Show what changed: `git diff --cached commands/changed-file.md`
   - Ask user for version bump type:
     - **Major** (breaking changes): 1.0.0 → 2.0.0
     - **Minor** (new features): 1.0.0 → 1.1.0
     - **Patch** (fixes): 1.0.0 → 1.0.1
     - **Skip** (no version bump needed)

### Step 4: Apply Version Bump

If user selects a bump type:

1. **Update command frontmatter**:
   ```yaml
   version: 1.1.0  # bumped from 1.0.0
   ```

2. **Update changelog file**:
   ```yaml
   # changelogs/command-name.changelog.yaml
   changelog:
     - version: 1.1.0
       date: 2025-01-18
       summary: "[User provides summary]"
       changes:
         # Auto-detected or user-provided
   ```

3. **Update plugin.json**:
   ```json
   {
     "commandVersions": {
       "command-name": "1.1.0"
     }
   }
   ```

4. **Update command hash**:
   ```json
   # .claude-plugin/command-hashes.json
   {
     "command-name": {
       "hash": "new-hash...",
       "version": "1.1.0"
     }
   }
   ```

5. **Stage the updated files**:
   ```bash
   git add commands/command-name.md
   git add changelogs/command-name.changelog.yaml
   git add .claude-plugin/plugin.json
   git add .claude-plugin/command-hashes.json
   ```

### Step 5: Allow Commit to Proceed

After version updates are applied (or skipped), the original commit proceeds.

## Output Messages

```
🔍 Checking for command changes...

📝 Modified commands detected:
  - commands/init-claude-md.md

📊 Content hash changed for init-claude-md:
  Previous: abc123...
  Current:  def456...

  Changes detected:
  + Added new --format flag
  - Removed deprecated --legacy option

? Select version bump type:
  ❯ Minor (1.0.0 → 1.1.0) - New feature
    Patch (1.0.0 → 1.0.1) - Bug fix
    Major (1.0.0 → 2.0.0) - Breaking change
    Skip - No version bump needed

? Provide a brief summary for the changelog:
> Added --format flag for output customization

✅ Version bumped: init-claude-md 1.0.0 → 1.1.0
✅ Changelog updated
✅ Files staged for commit

Proceeding with commit...
```

## Configuration

Enable/disable in `.claude-plugin/plugin.json`:

```json
{
  "featureFlags": {
    "autoVersionBumpOnCommit": {
      "enabled": false,
      "description": "Auto-detect command changes on commit and prompt for version bump",
      "applicableProjectTypes": ["python", "rust", "go", "node"],
      "detection": "content-hash"
    }
  }
}
```

## Manual Invocation

To manually check for version bumps without committing:

```bash
# Check all commands
/dx:check-versions

# Check specific command
/dx:check-versions init-claude-md
```

## Edge Cases

### New Command Files

If a new command file is added (not in command-hashes.json):
- Initialize with version 1.0.0
- Create new changelog file
- Add to plugin.json commandVersions
- Compute and store initial hash

### Version Line Only Changes

If only the version line changed (hash matches):
- Skip version bump prompt
- This handles manual version edits

### Multiple Commands Changed

If multiple commands are staged:
- Process each independently
- Show summary at the end:
  ```
  ✅ Version bumps applied:
    - init-claude-md: 1.0.0 → 1.1.0
    - pull-commit-pr: 1.0.0 → 1.0.1
  ⏭️  Skipped:
    - help (no content changes)
  ```
