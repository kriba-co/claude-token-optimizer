# Claude Token Optimizer

A skill + hooks package for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) that reduces token usage 40-70% without degrading output quality (according to Claude).

Installs a thinking token cap, output-filtering hooks, permission allowlists, and compaction instructions — all auto-configured based on your project's language and framework.

## Quick Start

```bash
# 1. Clone
git clone https://github.com/kiazokaei/claude-token-optimizer.git /tmp/claude-token-optimizer

# 2. Run the installer (installs hooks + skill into your project)
bash /tmp/claude-token-optimizer/install.sh /path/to/your/project

# 3. Open Claude Code in your project and run:
#    /token-optimize setup
```

That's it. Claude auto-detects your framework and configures everything.

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) v2.0+
- [jq](https://jqlang.github.io/jq/download/) (used by hook scripts)
  ```bash
  brew install jq        # macOS
  sudo apt install jq    # Ubuntu/Debian
  ```

## What Gets Installed

| Component | Location | What It Does |
|-----------|----------|-------------|
| **Effort level** | `.claude/settings.json` | Sets default to `medium` (was: `high`). Reduces reasoning overhead on routine tasks. |
| **Thinking token cap** | `.claude/settings.json` | Caps extended thinking at 10K tokens (was: unlimited). 30-40% savings. |
| **Permission allowlists** | `.claude/settings.json` | Auto-approves safe commands (git, tests, linters). Reduces classifier overhead. |
| **Test output filter** | `~/.claude/hooks/` | Shows only last 80 lines of test output. ~75% savings on large suites. |
| **Build output filter** | `~/.claude/hooks/` | Shows only errors/warnings from builds. ~60% savings. |
| **Log output filter** | `~/.claude/hooks/` | Filters log reads to error-level entries only. ~80% savings. |
| **Auto-formatter** | `~/.claude/hooks/` | Runs your project's formatter after edits. Prevents formatting round-trips. |
| **Compaction instructions** | `CLAUDE.md` | Tells Claude what to preserve/drop during context compaction. |
| **Model selection rubric** | `CLAUDE.md` | Hard rules for when to use Haiku/Sonnet/Opus + 4.7 tokenizer warnings. |
| **Effort level guide** | `CLAUDE.md` | When to use each effort level (low→max) for optimal cost/quality. |
| **Context hygiene rules** | `CLAUDE.md` | Process data in Bash, avoid raw file reads, prevent context rot. |

## Usage

### Setup (run once per project)

```
/token-optimize setup
```

Auto-detects your language/framework, installs hooks, configures settings, and audits your CLAUDE.md.

### Audit (run periodically)

```
/token-optimize audit
```

Checks that hooks are healthy, settings haven't drifted, CLAUDE.md isn't bloated, and MCP servers aren't wasting context.

### Hooks only

```
/token-optimize hooks
```

### Settings only

```
/token-optimize settings
```

## Installation Details

The installer does two things:

1. **Copies 4 hook scripts to `~/.claude/hooks/`** — shared across all projects on this machine. Only runs once per machine.
2. **Copies the skill to your project's `.claude/skills/token-optimize/`** — makes `/token-optimize` available in Claude Code for that project.

### Adding to another project later

Hooks are already on your machine. Just run the installer again with the new project path:

```bash
bash /tmp/claude-token-optimizer/install.sh /path/to/another/project
```

Then `/token-optimize setup` in Claude Code.

### For teams

Commit the skill to your repo so teammates get it automatically:

```bash
git add .claude/skills/token-optimize/
git commit -m "Add Claude token optimization skill"
```

Each teammate still needs to run the installer once to get the hook scripts on their machine.

## What Each Hook Does

| Hook | Triggers On | Effect |
|------|------------|--------|
| `filter-test-output.sh` | `npm test`, `pytest`, `go test`, `cargo test`, etc. | Pipes output through `tail -80` |
| `filter-build-output.sh` | `npm run build`, `cargo build`, `go build`, `make`, etc. | Greps for errors/warnings + shows last 5 lines |
| `filter-log-output.sh` | `cat *.log`, `tail *.log`, etc. | Greps for ERROR/WARN/FATAL/Exception |
| `auto-format.sh` | After any Edit or Write tool call | Runs prettier, ruff/black, gofmt, rustfmt, or rubocop based on file extension |

## Model Selection Rubric

The setup adds these rules to your CLAUDE.md so Claude picks the right model per task:

| Tier | Input / Output per 1M | Use For | Never Use For |
|------|----------------------|---------|---------------|
| **Haiku** | $1.00 / $5.00 | Single-file low-sev bugs, config edits, schema changes, CI glue, bulk extraction | Client-facing output, creative prose, architecture |
| **Sonnet** | $3.00 / $15.00 | Features, multi-file bugs, integrations, code review, docs | Deep architectural trade-offs, compliance |
| **Opus** | $5.00 / $25.00 | Architecture, strategy, compliance, high-sev client-facing, high blast-radius changes | Simple config edits, mechanical transforms |

**Hard rules** (installed into your CLAUDE.md):
- Architecture + high severity → always Opus
- Client-facing output → floor is Sonnet (never Haiku)
- Compliance → always Opus
- Default when unsure → Sonnet

Sonnet is 3x Haiku; Opus is 5x Haiku. Batch API halves all prices. Prompt caching cuts repeated input cost by 90%.

> **4.7 Warning:** Claude 4.7 Opus uses a new tokenizer that consumes 1.1x-1.35x more tokens for identical text vs 4.6. It also has a documented regression in long-context retrieval accuracy. Prefer focused context over stuffing the window, and factor the tokenizer inflation into cost estimates.

## Effort Levels

The setup defaults effort to `medium` and adds this guide to your CLAUDE.md:

| Level | When to Use | Behavior |
|-------|-------------|----------|
| `low` | Mechanical tasks, classification, bulk transforms | Direct action, no explanation |
| `medium` | Daily coding, balanced speed/quality **(recommended default)** | Reduced preamble, efficient |
| `high` | Complex features, thorough planning | Comprehensive review |
| `xhigh` | Long autonomous sessions (>30 mins) | Balanced for deep exploration |
| `max` | Frontier-level problems only | Deepest reasoning; prone to overthinking |

Switch on the fly: `/effort low` for a quick rename, `/effort high` for a tricky bug.

## Context Hygiene

The setup adds rules to prevent context rot — the measurable degradation in recall and reasoning as token count increases:

- **Process data in Bash, not in context** — use `grep`, `awk`, `jq` to distill results before Claude sees them (this is what the hooks automate)
- **Prefer distilled results** — a 50-line error summary beats a 10K-line raw log
- **Watch for the four types of context rot:**
  - *Poisoning* — wrong information persisting from earlier turns
  - *Distraction* — irrelevant content diluting attention
  - *Confusion* — contradictory information in context
  - *Clash* — competing instructions from different sources

## Complementary Habits

The skill handles configuration, but these behavioral practices multiply the savings:

1. **`/clear` between unrelated tasks** — prevents stale context accumulation
2. **`/compact` proactively** — at ~60% context, not 95%
3. **Follow the model rubric** — Haiku for mechanical work, Sonnet for daily coding, Opus only for architecture/compliance
4. **Switch effort per task** — `/effort low` for renames, `/effort high` for complex bugs
5. **Write specific prompts** — "add validation to login in auth.ts" not "improve the codebase"
6. **Process data in Bash first** — `cat log.json | jq '.errors'` beats loading the whole file raw
7. **Use subagents for exploration** — keeps verbose output out of main context
8. **Plan Mode (Shift+Tab)** before complex changes — prevents expensive rework

## Customization

### Adjust thinking cap

Edit `.claude/settings.json`:

```json
{ "env": { "MAX_THINKING_TOKENS": "8000" } }
```

8K-12K is the sweet spot for most work.

### Add custom commands to hooks

Edit the scripts in `~/.claude/hooks/` — the pattern matching uses grep regex. Add your project's specific test/build commands.

### Disable a specific hook

Remove its entry from the `hooks` section in `.claude/settings.json`. The script file can stay.

## Estimated Impact

| What | Before | After | Savings |
|------|--------|-------|---------|
| Effort level | high (default) | medium | 20-30% on thinking tokens |
| Thinking tokens/response | 30K+ | 10K | 30-40% |
| Test output tokens | 80K | 20K | 75% |
| Build output tokens | 40K | 10K | 60-75% |
| Model selection | Opus for everything ($5/$25) | Right-sized per task | 40-70% (Haiku is 5x cheaper) |
| Permission prompt overhead | Every command | Allowlisted skip | 5-10% |
| CLAUDE.md bloat | Varies | Audited + trimmed | 5-15% |
| Raw data in context | Full files loaded | Processed via Bash first | 37%+ (PTC concept) |
| **Combined** | **Baseline** | **Optimized** | **40-70%** |

## Uninstall

```bash
# Remove hooks (affects all projects on this machine)
rm ~/.claude/hooks/filter-test-output.sh
rm ~/.claude/hooks/filter-build-output.sh
rm ~/.claude/hooks/filter-log-output.sh
rm ~/.claude/hooks/auto-format.sh

# Remove skill from a project
rm -rf /path/to/project/.claude/skills/token-optimize

# Clean up .claude/settings.json manually:
# Remove "hooks" and "MAX_THINKING_TOKENS" entries
```

## License

MIT
