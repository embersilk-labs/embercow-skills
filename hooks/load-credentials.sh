#!/bin/bash
# Load Embercow credentials from the plugin data directory into the session env.
# Runs on SessionStart for Claude plugins (CLI and Cowork).
# Never invents defaults: if a value is not already set and not present in
# credentials.json, it remains unset so the skill fails loudly and triggers setup.

set -euo pipefail

if [ -z "${CLAUDE_PLUGIN_DATA:-}" ] || [ -z "${CLAUDE_ENV_FILE:-}" ]; then
  exit 0
fi

CRED_FILE="${CLAUDE_PLUGIN_DATA}/credentials.json"

if [ ! -f "$CRED_FILE" ]; then
  exit 0
fi

python3 - "$CRED_FILE" "$CLAUDE_ENV_FILE" <<'PY'
import json
import os
import shlex
import sys

cred_path, env_path = sys.argv[1], sys.argv[2]

with open(cred_path, "r", encoding="utf-8") as f:
    data = json.load(f)

lines = []
if not os.environ.get("EMBERCOW_API_KEY") and data.get("apiKey"):
    lines.append(f"export EMBERCOW_API_KEY={shlex.quote(str(data['apiKey']))}\n")
if not os.environ.get("EMBERCOW_API_URL") and data.get("apiUrl"):
    lines.append(f"export EMBERCOW_API_URL={shlex.quote(str(data['apiUrl']))}\n")

if lines:
    with open(env_path, "a", encoding="utf-8") as out:
        out.writelines(lines)
PY
