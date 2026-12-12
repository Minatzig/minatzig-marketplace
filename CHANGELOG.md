# Changelog

## 0.3.3

- Claude Code shows a warning at the start of a session when a newer version of the plugin exists (a `SessionStart` hook that asks the Minatzig server). It stays silent if you are offline or the check fails, and never delays the session.
- Documents now say how to reach every screen and button they mention. Claude lists each interface element, asks you for any path or condition it is missing instead of guessing, and adds a "where is…" question to the test questions.

## 0.3.2

- The plugin sends its version to the Minatzig MCP server in the `X-Minatzig-Plugin-Version` header.
- When Minatzig reports that a newer plugin version exists, Claude tells you once per session and carries on with your request.
