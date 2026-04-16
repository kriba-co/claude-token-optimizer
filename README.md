# Claude Token Optimizer

A self-contained skill that configures Claude Code for optimal token efficiency. Reduces token usage 40-70% without degrading output quality.

## What It Does

| Mode | Command | Description |
|------|---------|-------------|
| **Setup** | `/token-optimize setup` | Full installation: settings, hooks, permissions, compaction |
| **Audit** | `/token-optimize audit` | Check current config health and find inefficiencies |
| **Hooks only** | `/token-optimize hooks` | Install only the output-filtering hooks |
| **Settings only** | `/token-optimize settings` | Apply only settings.json optimizations |

### What Gets Installed

- **Thinking token cap** (10K) — prevents runaway extended thinking (30-40% savings)
- **Permission allowlists** — auto-detects your framework and pre-approves safe commands
- **4 hook scripts** — filter test output, build output, log output, and auto-format after edits (up to 75% savings on large outputs)
- **Compaction instructions** — tells Claude what to preserve and drop during context compaction
- **CLAUDE.md audit** — flags bloat and suggests trimming

## Installation

### Quick Install (One Command)

From any project directory, run:

```bash
# Clone or copy the skill into your project
cp -r /path/to/claude-token-optimizer/.claude/skills/token-optimize .claude/skills/

# Copy hook scripts to your user-level hooks directory
mkdir -p ~/.claude/hooks
cp /path/to/claude-token-optimizer/hooks/*.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh

# Then open Claude Code and run:
# /token-optimize setup
```

### Manual Install (Step by Step)

#### 1. Copy the skill to your project

```bash
mkdir -p .claude/skills/token-optimize
cp /path/to/claude-token-optimizer/.claude/skills/token-optimize/SKILL.md \
   .claude/skills/token-optimize/SKILL.md
```

#### 2. Copy hook scripts (shared across all projects)

```bash
mkdir -p ~/.claude/hooks
cp /path/to/claude-token-optimizer/hooks/*.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh
```

#### 3. Run setup in Claude Code

Open Claude Code in your project and type:

```
/token-optimize setup
```

Claude will auto-detect your project's language, framework, and test runner, then configure everything.

### Install via Git (Recommended for Teams)

```bash
# Add to your project
git clone <this-repo-url> /tmp/claude-token-optimizer
cp -r /tmp/claude-token-optimizer/.claude/skills/token-optimize .claude/skills/
mkdir -p ~/.claude/hooks
cp /tmp/claude-token-optimizer/hooks/*.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh
rm -rf /tmp/claude-token-optimizer

# Commit the skill (hooks are user-level, not committed)
git add .claude/skills/token-optimize/
git commit -m "Add token optimization skill for Claude Code"
```

### "Just Install This" Method

If you're in a Claude Code session and someone shared this with you, just say:

```
Read the SKILL.md file at [path/to/SKILL.md] and install the token-optimize 
skill into this project. Copy the skill to .claude/skills/token-optimize/ 
and install the hook scripts to ~/.claude/hooks/. Then run /token-optimize setup.
```

Or even simpler — if the skill is already in the project:

```
/token-optimize setup
```

## Prerequisites

- **jq** — Required by hook scripts for JSON parsing
  - macOS: `brew install jq`
  - Ubuntu/Debian: `sudo apt install jq`
  - Other: https://jqlang.github.io/jq/download/

- **Claude Code** v2.0+ (hooks support required)

## What Each Hook Does

| Hook | Trigger | Effect | Savings |
|------|---------|--------|---------|
| `filter-test-output.sh` | Test commands (npm test, pytest, etc.) | Shows only last 80 lines (failures + summary) | ~75% on large test suites |
| `filter-build-output.sh` | Build commands (npm run build, cargo build, etc.) | Shows only errors/warnings + final status | ~60% on verbose builds |
| `filter-log-output.sh` | Log file reads (cat *.log, tail *.log, etc.) | Shows only error-level entries | ~80% on large logs |
| `auto-format.sh` | After file edits (Edit/Write tools) | Runs project formatter automatically | Prevents formatting round-trips |

## Complementary Habits (Can't Be Automated)

The skill handles configuration, but these behavioral practices multiply the savings:

1. **Use `/clear` between unrelated tasks** — prevents stale context accumulation
2. **Use `/compact` proactively** — don't wait until context is 95% full
3. **Default to Sonnet** — `claude --model sonnet` or `/model sonnet` (5x cheaper than Opus)
4. **Write specific prompts** — "add validation to login in auth.ts" not "improve the codebase"
5. **Use subagents for exploration** — keeps verbose output out of your main context
6. **Use Plan Mode (Shift+Tab)** — prevents expensive rework on complex tasks

## Customization

### Adjust thinking token cap

Edit `.claude/settings.json`:
```json
{
  "env": {
    "MAX_THINKING_TOKENS": "8000"
  }
}
```

Lower = cheaper but less deep reasoning. 8K-12K is the sweet spot for most work.

### Add project-specific hook filters

Edit the hook scripts in `~/.claude/hooks/` to match your project's specific commands. The pattern-matching uses grep regex — add your custom test/build commands to the patterns.

### Disable specific hooks

Remove the hook entry from the `hooks` section in `.claude/settings.json`. The script files in `~/.claude/hooks/` can stay — they only run if referenced in settings.

## Uninstall

```bash
# Remove skill from project
rm -rf .claude/skills/token-optimize

# Remove hooks (affects all projects)
rm ~/.claude/hooks/filter-test-output.sh
rm ~/.claude/hooks/filter-build-output.sh
rm ~/.claude/hooks/filter-log-output.sh
rm ~/.claude/hooks/auto-format.sh

# Remove hook references from .claude/settings.json (edit manually)
# Remove MAX_THINKING_TOKENS from .claude/settings.json env (edit manually)
```

## Estimated Impact

| What | Before | After | Savings |
|------|--------|-------|---------|
| Thinking tokens per response | 30K+ | 10K | 30-40% |
| Test output tokens | 80K | 20K | 75% |
| Build output tokens | 40K | 10K | 60-75% |
| Permission prompt overhead | Every command | Allowlisted commands skip | 5-10% |
| CLAUDE.md bloat | Varies | Audited + trimmed | 5-15% |
| **Combined** | **Baseline** | **Optimized** | **40-70%** |
