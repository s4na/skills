# Skills

Portable instructions for AI coding assistants. Each directory contains a skill and its documentation.

| Skill | Purpose |
|---|---|
| [skill-eval](skill-eval/README.md) · [日本語](skill-eval/README.ja.md) | Find instruction defects, compare independent responses and optionally check workflow models with Lean 4. |

## Install from a checkout

Copy the entire skill directory, including its supporting files. From the root of this checkout, choose your client. These commands leave an existing installation untouched.

```sh
# Codex
mkdir -p "$HOME/.agents/skills"
test -e "$HOME/.agents/skills/skill-eval" || cp -R skill-eval "$HOME/.agents/skills/"

# Claude Code
mkdir -p "$HOME/.claude/skills"
test -e "$HOME/.claude/skills/skill-eval" || cp -R skill-eval "$HOME/.claude/skills/"
```

Start a new session. Ask for a static audit of the [fictional notification procedure](skill-eval/examples/notification.md) to try the skill without installing any extra tools. Keep your own inputs and reports private.
