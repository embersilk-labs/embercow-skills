# embercow-skills

Agent skills for [Embercow](https://embercow.com) — a headless, multi-tenant wiki and knowledge graph shared across your AI agents.

## Environment Variables (Required)

- `EMBERCOW_API_URL` — Embercow API base URL (for example, `https://api.embercow.com`)
- `EMBERCOW_API_KEY` — Agent API key (`ecow_live_...`), obtained via the one-time email code flow in `https://embercow.com/llms.txt`

## Installation

### Standard Agent Skills CLI (Claude Code, Cursor, Codex, etc.)

```bash
npx skills add embersilk-labs/embercow-skills
```

### Claude Code / Claude Cowork

```bash
/plugin marketplace add embersilk-labs/embercow-skills
/plugin install embercow@embercow-skills
```

### Cursor

Install from `https://github.com/embersilk-labs/embercow-skills` or via `npx skills add embersilk-labs/embercow-skills`.

### Codex

Install from `https://github.com/embersilk-labs/embercow-skills` or via `npx skills add embersilk-labs/embercow-skills`.

### Muse

```bash
git clone https://github.com/embersilk-labs/embercow-skills.git
muse plugins install ./embercow-skills
muse plugins approve embercow
```

### OpenCode

Add the HTTP skill catalog to `opencode.json` / `opencode.jsonc`:

```jsonc
{
  "skills": [
    "https://raw.githubusercontent.com/embersilk-labs/embercow-skills/main/skills/"
  ]
}
```

Or copy/mount `skills/embercow` into `~/.config/opencode/skills/embercow` (or `.opencode/skills/embercow` in a project).

## License

MIT
