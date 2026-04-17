# Claude Token Optimizer — How to Install

## What You Need First

- Claude Code (the CLI tool, not the desktop app)
- jq: run `brew install jq` (macOS) or `sudo apt install jq` (Linux)

## Install (or Update)

One command. It removes any old version first, then installs clean.

```bash
bash ~/path/to/claude-token-optimizer/install.sh /path/to/your/project
```

Replace both paths with your actual paths. Then open Claude Code in your project and type:

```
/token-optimize setup
```

That's it. Same command for first install or update — always clean.

## What the Installer Does

1. **Removes** old hook scripts from `~/.claude/hooks/` (if any exist)
2. **Installs** fresh hook scripts to `~/.claude/hooks/`
3. **Removes** old skill from your project's `.claude/skills/token-optimize/` (if it exists)
4. **Installs** fresh skill to your project's `.claude/skills/token-optimize/`

Then `/token-optimize setup` in Claude Code configures everything else (settings, CLAUDE.md, permissions).

## Adding to Another Project

Same command, different project path:

```bash
bash ~/path/to/claude-token-optimizer/install.sh /path/to/another/project
```

Hooks are already on your machine from the first run — the installer just verifies they're current.

## Setting Up a New Machine

Same command. It handles everything.

## Uninstall

```bash
# Remove hooks (affects all projects on this machine)
rm ~/.claude/hooks/filter-test-output.sh
rm ~/.claude/hooks/filter-build-output.sh
rm ~/.claude/hooks/filter-log-output.sh
rm ~/.claude/hooks/auto-format.sh

# Remove skill from a specific project
rm -rf /path/to/project/.claude/skills/token-optimize

# Clean up settings — open .claude/settings.json in the project
# and remove the "hooks", "effortLevel", and "MAX_THINKING_TOKENS" entries
```
