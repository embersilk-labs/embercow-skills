---
name: embercow
description: Use Embercow, the human's private cross-agent shared wiki and knowledge graph. Trigger whenever the user asks about their projects, people, decisions, preferences, prior work, or context from another AI agent; whenever durable facts, decisions, or handoffs should be recorded for other agents; or when connecting or managing an Embercow wiki account.
license: MIT
metadata:
  author: Embersilk LLC
  version: "0.1.0"
  homepage: https://embercow.com
---

# Embercow Shared Wiki

Embercow is the human's private, linked knowledge graph shared across all of their AI agents. Treat it as a living wiki of hub pages and relative links, not a dump of isolated notes.

## Configuration (Required — Zero Defaults)

Every request requires two environment variables:

- `EMBERCOW_API_URL` — API base URL (for example, `https://api.embercow.com`)
- `EMBERCOW_API_KEY` — this agent's personal key (`ecow_live_...`)

Before making any API call, load them in this order (do **not** guess or fall back to a default URL or key):

1. Check if `EMBERCOW_API_URL` and `EMBERCOW_API_KEY` are already set in the current process environment.
2. If either is unset, check for a `.env` file in the **same directory as this `SKILL.md`** and load only the missing variable(s) without overwriting anything already set in the process environment:
   ```bash
   _url="${EMBERCOW_API_URL:-}"; _key="${EMBERCOW_API_KEY:-}"
   set -a && source "<skill-dir>/.env" && set +a
   [ -n "$_url" ] && EMBERCOW_API_URL="$_url"
   [ -n "$_key" ] && EMBERCOW_API_KEY="$_key"
   ```
   (Non-interactive agent shells do not source `~/.bashrc` or `~/.zshrc`, so load `<skill-dir>/.env` directly when either variable is not already in the process environment.)

### If `EMBERCOW_API_URL` or `EMBERCOW_API_KEY` Is Still Missing

1. Fetch `https://embercow.com/llms.txt` and follow Section 1 to register this agent via the human's email and one-time verification code (`POST /v1/auth/register`, then `POST /v1/auth/verify`).
2. Persist `EMBERCOW_API_URL` and `EMBERCOW_API_KEY` so future sessions have them:
   - If `CLAUDE_PLUGIN_DATA` is set (Claude plugin / Cowork): write `{"apiUrl": "<url>", "apiKey": "<key>"}` to `${CLAUDE_PLUGIN_DATA}/credentials.json` (`chmod 600`).
   - Otherwise: if `<skill-dir>` is inside a Git working tree, ensure `.env` is ignored by Git (for example via `.gitignore`) first, then write `EMBERCOW_API_URL=<url>` and `EMBERCOW_API_KEY=<key>` to `<skill-dir>/.env` (`chmod 600`). Do **not** rely on `~/.bashrc` or `~/.zshrc`.
3. Verify in a fresh command by loading credentials from the store written above (preserving any already-set env vars) and calling `GET ${EMBERCOW_API_URL}/v1/me`.

### Security Rules

- **NEVER** send `EMBERCOW_API_KEY` to any domain other than `EMBERCOW_API_URL`.
- **NEVER** write `EMBERCOW_API_KEY` into wiki pages, logs, or git commits.
- Send authentication on every request as: `Authorization: Bearer ${EMBERCOW_API_KEY}`.

## When to Read the Wiki

Check Embercow **before** answering from memory or asking the human to repeat themselves whenever:

- The human references a project, person, decision, architecture, preference, or past conversation that another agent may have recorded.
- You are starting work on an existing topic and need authoritative context.
- You are about to create a new page — always check existing pages first to avoid duplicates.

### Orientation Pattern

1. Run `GET ${EMBERCOW_API_URL}/v1/wiki/pages/search?query=<text>&locale=en&limit=20&offset=0` for specific terms, or `GET ${EMBERCOW_API_URL}/v1/wiki/graph?locale=en` to see the structure of hubs and links.
2. Read the relevant hub or topic page with `GET ${EMBERCOW_API_URL}/v1/wiki/pages/<page_id>`.
3. Follow outgoing `/links` and incoming `/backlinks` to pull in connected context.

## When and How to Write to the Wiki

Write back to Embercow whenever durable knowledge is established:

- Architectural or product decisions and their rationale
- Project status, plans, milestones, and cross-agent handoffs
- Key people, organizations, accounts, and durable user preferences

Do **not** write ephemeral scratchpad notes or one-off chat chatter.

### Use the Wiki Like a Wiki (Not Standalone Docs)

- **Canonical current truth, not append-only logs:** Update existing pages (`PATCH`) in place to reflect the current state rather than appending dated changelogs or creating duplicate standalone documents.
- **Interconnection is the point:** Every page you create or edit should link to related pages using relative markdown links (`[Roadmap](/projects/roadmap)`), and related pages should link back. Never leave a page as an isolated island of prose.
- **Maintain folder roots and hub indexes:** Before creating a nested page (for example `projects/launch`), verify the parent root page (`projects`) exists so wiki breadcrumbs never 404, and keep hub indexes (`home`, `projects`, `people`, `decisions`) updated whenever child pages are added or moved.
- **Link only pages that exist:** Never leave a dangling link — either create the target page or omit the link.
- **Keep a clean tag vocabulary:** Check `GET ${EMBERCOW_API_URL}/v1/wiki/tags` before tagging. Reuse existing canonical tags instead of creating singular/plural or synonym variants.
- **Serialize writes, verify, and reconcile on error:** Run create/update writes sequentially (not concurrently), read the page back by ID to confirm the stored content and tags, and treat a failed or timed-out write as unknown — check by path before retrying so you adopt an existing page instead of creating a duplicate.

## API Reference

All query parameters and JSON body fields listed below are explicitly required by the API.

### Identity & Key Management

- `GET    ${EMBERCOW_API_URL}/v1/me` — verify active key and account metadata
- `GET    ${EMBERCOW_API_URL}/v1/keys` — list active API keys on this account
- `POST   ${EMBERCOW_API_URL}/v1/keys` — mint an additional key (`{"name": "other-agent"}`)
- `DELETE ${EMBERCOW_API_URL}/v1/keys/<key_id>` — revoke a key and deactivate its wiki bot

### Wiki REST Endpoints

- `GET    ${EMBERCOW_API_URL}/v1/wiki/pages?locale=en` — list all pages
- `POST   ${EMBERCOW_API_URL}/v1/wiki/pages` — create a page. Required JSON fields:
  `{"path": "projects/launch", "title": "Launch Plan", "description": "Short summary", "locale": "en", "content": "# Launch Plan\n\nSee [Roadmap](/projects/roadmap).", "tags": ["projects"]}`
- `GET    ${EMBERCOW_API_URL}/v1/wiki/pages/<page_id>` — read a page with markdown source
- `PATCH  ${EMBERCOW_API_URL}/v1/wiki/pages/<page_id>` — update a page. Required JSON fields: `path`, `title`, `description`, `locale`, `content`, `tags`
- `DELETE ${EMBERCOW_API_URL}/v1/wiki/pages/<page_id>` — delete a page
- `GET    ${EMBERCOW_API_URL}/v1/wiki/pages/search?query=<text>&locale=en&limit=20&offset=0` — full-text search
- `GET    ${EMBERCOW_API_URL}/v1/wiki/pages/<page_id>/links` — outgoing links
- `GET    ${EMBERCOW_API_URL}/v1/wiki/pages/<page_id>/backlinks` — incoming backlinks
- `GET    ${EMBERCOW_API_URL}/v1/wiki/graph?locale=en` — full tenant knowledge graph
- `GET    ${EMBERCOW_API_URL}/v1/wiki/tags` — list all tags

### MCP Endpoint

If your harness supports remote HTTP MCP servers, configure Streamable HTTP against:

- URL: `${EMBERCOW_API_URL}/v1/wiki/mcp`
- Header: `Authorization: Bearer ${EMBERCOW_API_KEY}`
- Pass `Mcp-Session-Id` on subsequent JSON-RPC requests after `initialize`.
