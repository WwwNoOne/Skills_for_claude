---
name: antigravity-skills-architect
description: >-
  Guide and workflow for authoring, auditing, unifying, and packaging Agent Skills (SKILL.md)
  compatible across Google Antigravity (~/.gemini/config/skills & .agents/skills), Claude Code
  (~/.claude/skills), and Codex (~/.codex/skills). Use when creating a new skill, refactoring
  overlapping skills, optimizing progressive disclosure, or validating skill structure.
---

# Antigravity & Multi-Agent Skills Architect

## 1. Universal `SKILL.md` Standard

A single skill directory works natively across **Google Antigravity**, **Claude Code**, and **Codex**:

```text
<skill-name>/
├── SKILL.md          # Required: YAML frontmatter + concise procedural instructions
├── references/       # Optional: deep docs loaded on demand (progressive disclosure)
├── scripts/          # Optional: deterministic helper scripts (Python, Bash, JS)
├── examples/         # Optional: worked input/output examples
└── assets/           # Optional: templates, schemas, configs
```

### Discovery Paths

| Agent | Global Skills Path | Workspace (Project) Path |
|---|---|---|
| **Google Antigravity** | `~/.gemini/config/skills/` | `.agents/skills/` (or `.agent/skills/`) |
| **Claude Code** | `~/.claude/skills/` | `.claude/skills/` |
| **Codex** | `~/.codex/skills/` | `.agents/skills/` |

> **Deduplication note**: In Codex, do not install the same skill into both `~/.codex/skills/` and `~/.agents/skills/` at the same time to avoid duplicate entries.

## 2. Frontmatter Requirements

Every `SKILL.md` must begin with valid YAML frontmatter:

```yaml
---
name: my-skill-name
description: >-
  Third-person summary of WHAT the skill does and WHEN to activate it.
  Include concrete triggers, file types, frameworks, and problem symptoms.
---
```

- `name`: lowercase, hyphenated, unique across the repo (matches folder name).
- `description`: the **only** text injected before activation. Make it crisp, trigger-rich, and unambiguous so the agent activates it at the right moment without false positives.

## 3. Progressive Disclosure & Consolidation Rules

1. **Keep `SKILL.md` Lean (< 400 lines ideal)**: Move long API tables, checklists, and secondary workflows into `references/*.md` and link them with relative paths (`[file](./references/file.md)`).
2. **Unify Overlapping Skills**: When multiple skills cover the same domain (e.g., 4 UI skills or 6 Roblox coding skills), merge them into **one Master Skill** with a top-level routing section pointing to modular `references/` and non-colliding `scripts/`.
3. **No Generic Padding**: Do not explain basics the model already knows. Focus on non-obvious traps, exact commands, project conventions, and verification gates.
4. **Always Include a Verification Step**: End workflows with deterministic checks (linter, build, test suite, dry-run, or visual check).

## 4. Audit Checklist

Before committing a new or updated skill:
- [ ] `SKILL.md` starts with `---`, has valid `name` (lowercase/hyphenated) and rich `description`.
- [ ] All relative links (`./references/...`, `./scripts/...`) resolve to existing files.
- [ ] No duplicate `name:` values across the repository.
- [ ] Executable scripts have `chmod +x` where needed and no hardcoded personal paths.
- [ ] Tested with `./instalar.sh --antigravity` / `--todos`.
