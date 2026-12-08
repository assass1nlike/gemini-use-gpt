#!/usr/bin/env bash
set -euo pipefail

ENABLE=false
if [[ "${1:-}" == "--enable" ]]; then
  ENABLE=true
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_PLUGIN="$SCRIPT_DIR/plugin/codex-orchestrator"
TARGET_ROOT="$HOME/.gemini/config/plugins"
TARGET_PLUGIN="$TARGET_ROOT/codex-orchestrator"

if [[ ! -d "$SOURCE_PLUGIN" ]]; then
  echo "Error: Source plugin directory not found: $SOURCE_PLUGIN" >&2
  exit 1
fi

if ! command -v codex >/dev/null 2>&1; then
  echo "Warning: 'codex' CLI not found in PATH. Install it first: npm install -g @openai/codex" >&2
fi

if [[ ! -f "$HOME/.codex/auth.json" && -z "${OPENAI_API_KEY:-}" ]]; then
  echo "Warning: Neither ~/.codex/auth.json nor OPENAI_API_KEY detected. Run 'codex login' before enabling." >&2
fi

mkdir -p "$TARGET_ROOT"
rm -rf "$TARGET_PLUGIN"
cp -R "$SOURCE_PLUGIN" "$TARGET_PLUGIN"

if [[ "$ENABLE" == "true" ]]; then
  cat > "$TARGET_PLUGIN/plugin.json" <<'EOF'
{
  "name": "codex-orchestrator",
  "disabled": false
}
EOF
  echo "Installed codex-orchestrator plugin to: $TARGET_PLUGIN"
  echo "Status: ENABLED (restart Antigravity session to load MCP & Skill)."
else
  echo "Installed codex-orchestrator plugin to: $TARGET_PLUGIN"
  echo "Status: DISABLED by default."
  echo "To enable, set \"disabled\": false in $TARGET_PLUGIN/plugin.json"
fi
