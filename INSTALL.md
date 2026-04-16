# Claude Token Optimizer — How to Install

## What You Need First

- Claude Code (already installed)
- jq: run `brew install jq` (macOS) or `sudo apt install jq` (Linux)

## Install

Open your terminal and run this one command. Replace `VAULT_PATH` with the actual path to wherever you saved the `claude-token-optimizer` folder:

```bash
VAULT_PATH=~/path/to/your/obsidian-vault  # <-- CHANGE THIS

bash "$VAULT_PATH/claude-token-optimizer/install.sh" /path/to/your/project
```

That's it for the terminal. Now open Claude Code in your project and type:

```
/token-optimize setup
```

Claude handles everything else — detects your framework, configures settings, wires up hooks, and audits your CLAUDE.md.

## What Just Happened

The install script did two things:

1. Copied 4 hook scripts to `~/.claude/hooks/` — these filter noisy output from tests, builds, and logs to save tokens. Shared across all your projects. Only needs to happen once per machine.
2. Copied the skill into your project at `.claude/skills/token-optimize/` — this is what makes `/token-optimize` available inside Claude Code. Needs to happen once per project.

## Adding to Another Project

The hooks are already on your machine. You just need the skill:

```bash
bash "$VAULT_PATH/claude-token-optimizer/install.sh" /path/to/another/project
```

Then in Claude Code: `/token-optimize setup`

## Setting Up a New Machine

Same as the first install — run `install.sh` once with any project path. It handles both the hooks and the skill.

## Verify Everything Works

In Claude Code, type:

```
/token-optimize audit
```

This checks that hooks exist, settings are correct, and flags anything misconfigured.

## Uninstall

```bash
# Remove hooks (all projects on this machine)
rm ~/.claude/hooks/filter-test-output.sh
rm ~/.claude/hooks/filter-build-output.sh
rm ~/.claude/hooks/filter-log-output.sh
rm ~/.claude/hooks/auto-format.sh

# Remove skill from a specific project
rm -rf /path/to/project/.claude/skills/token-optimize

# Clean up settings — open .claude/settings.json in the project
# and remove the "hooks" and "MAX_THINKING_TOKENS" entries
```
