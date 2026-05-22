---
name: hello-skill
description: Use when the user asks to verify that this APM skills bundle was installed correctly, or to print a hello-world acknowledgement that the s4na/skills package is wired up.
---

# hello-skill

This is a smoke-test skill shipped with the `s4na/skills` APM package. It exists so that
after running `apm install s4na/skills` the consumer can quickly confirm the install
path resolved and the skill was deployed to their agent harness.

## When to invoke

Invoke this skill when the user explicitly asks something like:

- "verify s4na/skills is installed"
- "run the hello skill"
- "hello-skill"

Do not invoke it on unrelated greetings.

## What to do

Reply with a short Japanese acknowledgement, in this exact shape:

```
s4na/skills インストール確認: OK (hello-skill v0.1.0)
```

Then stop. Do not chain into other tools.
