# skills

s4na's personal collection of agent skills, distributed as an
[APM (Agent Package Manager)](https://github.com/microsoft/apm) package.

## Install

In an APM project (one that has its own `apm.yml`):

```bash
apm install s4na/skills
```

This pulls every skill under `.apm/skills/` in this repository and deploys them to
your configured agent harness (Claude Code, Copilot, Codex, …) via `apm compile`.

To pin a version, install at a tag:

```bash
apm install s4na/skills#v0.1.0
```

## Verify the install

After installing, ask your agent to run `hello-skill`. It should respond with:

```
s4na/skills インストール確認: OK (hello-skill v0.1.0)
```

If that comes back, the bundle is wired up correctly.

## Repository layout

```
.
├── apm.yml                       # APM manifest (name, version, deps, includes)
├── plugin.json                   # Claude Code plugin identifier
├── LICENSE                       # MIT
├── README.md
└── .apm/
    └── skills/
        └── <skill-name>/
            ├── SKILL.md          # required: frontmatter (name, description) + body
            ├── scripts/          # optional helpers the skill invokes
            ├── references/       # optional supporting docs
            └── assets/           # optional static assets
```

`includes: auto` in `apm.yml` causes every directory under `.apm/skills/` to be
picked up automatically, so adding a new skill only requires creating a new
`<skill-name>/SKILL.md`.

## Adding a new skill

1. Pick a `kebab-case` name (1–64 chars, lowercase + hyphens).
2. Create `.apm/skills/<name>/SKILL.md` with this frontmatter:

   ```markdown
   ---
   name: <name>
   description: Use when <situation>. <Additional context, ≤ 1024 chars.>
   ---

   # <name>

   <body — when to invoke, what to do, what not to do>
   ```

3. The `name` field MUST equal the directory name.
4. The `description` should be imperative-verb-first ("Use when …") so the agent
   knows exactly when to invoke it.
5. Bump `version` in both `apm.yml` and `plugin.json`, then tag the release.

## Releasing

```bash
# sanity check
apm pack --dry-run

# tag and push
git tag v0.1.0
git push origin v0.1.0
```

Consumers then resolve `s4na/skills#v0.1.0` against the tag.
