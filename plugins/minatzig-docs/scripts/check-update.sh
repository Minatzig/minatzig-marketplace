#!/bin/sh
# Minatzig plugin update check, run by the SessionStart hook (hooks/hooks.json).
#
# Asks the Minatzig server whether a newer plugin version exists and, if so,
# prints {"systemMessage": "<message>"} so Claude Code shows it as a warning.
# In every other case (up to date, offline, timeout, non-200, bad JSON, no
# curl) it prints nothing and exits 0. It never writes to stderr or to files,
# makes no other network call and sends nothing but the plugin version.
#
# The host below must match the host in .mcp.json.
#
# Tests only: MINATZIG_UPDATE_CHECK_URL replaces the base URL (without
# "?current=..."), e.g. http://127.0.0.1:8765/update-check
# Not meant for normal use.

exec 2>/dev/null

BASE_URL="${MINATZIG_UPDATE_CHECK_URL:-https://api-preview.minatzig.com/mcp/plugin/update-check}"

command -v curl >/dev/null 2>&1 || exit 0

ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." 2>/dev/null && pwd)}"
[ -r "$ROOT/.claude-plugin/plugin.json" ] || exit 0

version=$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$ROOT/.claude-plugin/plugin.json" | head -n 1)
[ -n "$version" ] || exit 0

# URL-encode the version.
encoded=""
rest=$version
while [ -n "$rest" ]; do
  c=${rest%"${rest#?}"}
  rest=${rest#?}
  case $c in
    [A-Za-z0-9._~-]) encoded="$encoded$c" ;;
    *) encoded="$encoded$(printf '%%%02X' "'$c")" ;;
  esac
done

response=$(curl -sS --max-time 2 -w '\n%{http_code}' "$BASE_URL?current=$encoded") || exit 0

code=$(printf '%s' "$response" | tail -n 1)
[ "$code" = "200" ] || exit 0

# Single line, body only.
body=$(printf '%s\n' "$response" | sed '$d' | tr -d '\r\n')

printf '%s' "$body" | grep -q '"updateAvailable"[[:space:]]*:[[:space:]]*true' || exit 0

# The message is already a JSON string literal in the response: take its
# contents as they are (escapes included) so the output stays valid JSON.
message=$(printf '%s' "$body" | sed -n 's/.*"message"[[:space:]]*:[[:space:]]*"\([^"\\]*\(\\.[^"\\]*\)*\)".*/\1/p')
[ -n "$message" ] || exit 0

printf '{"systemMessage": "%s"}\n' "$message"
exit 0
