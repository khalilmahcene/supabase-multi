---
name: accounts
description: Show which supabase-multi slots are in use, with each slot's organization, optional email and projects. Use when the user asks which Supabase accounts or organizations are connected, how many slots are used or free, or before adding or disconnecting an account.
---

# Show connected Supabase accounts

Reply in the user's language. Helper script and slot names: see the `add-account` skill (`${CLAUDE_PLUGIN_ROOT}/scripts/slots.ps1` in Claude Code).

1. Run `claude mcp list` (Claude Code) or `codex mcp list` (Codex): each slot is **connected** or **free** (needs authentication / not logged in). If that list can't run here, a slot whose tools are loaded in this session is connected and any other slot is **free**. Show only "Connected" or "Free" as the status, never "unknown".
2. Run the helper with `-Action labels -Client <claude|codex>` (this program). It returns only this program's slots, keyed like `codex/supabase-2`, with the slot's `organization`, `orgId` and, if the user chose to save it, `email`. Claude Code and Codex keep separate sign-ins: never mention, count or compare accounts from the other program. A slot that is not signed in here is simply **free**.
3. For each connected slot: call `list_organizations` and `list_projects` on it if its tools are loaded in this session. Otherwise use the saved organization, or (Claude Code) the helper's `-Action orgs`, and say the projects appear after `/mcp reconnect plugin:supabase-multi:supabase-N`.
4. Show one table. The email is optional: show it if saved, otherwise "—".

| Slot | Status | Organization | Email | Projects (active / total) |
|---|---|---|---|---|

5. Under it, one line: `X of 3 slots used`. If a slot is free, say `add-account` connects another account. If two slots show the same organization, flag it and offer the `disconnect` skill for the extra one. Don't push the user to add emails; you may mention once that they can.
