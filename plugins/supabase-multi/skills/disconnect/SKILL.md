---
name: disconnect
description: Disconnect a Supabase account from supabase-multi, chosen by slot, email or organization name. Use when the user asks to disconnect, remove, unlink or sign out a Supabase account or organization.
---

# Disconnect a Supabase account

Reply in the user's language. Helper script and slot names: see the `add-account` skill (`${CLAUDE_PLUGIN_ROOT}/scripts/slots.ps1` in Claude Code).

1. Build the current table exactly as the `accounts` skill does.
2. Match what the user named (a slot, an email, or an organization name) to the slot(s) that hold it. If nothing matches, show the table and ask which one. If an email matches several slots, list them and ask whether to disconnect all of them or one.
3. Confirm in one line: "Disconnect <email or organization> from slot N?" Wait for a yes.
4. Run the helper with `-Action disconnect -Server <slot>` for each chosen slot. This signs the slot out on this computer and deletes its saved email. It does not delete anything in Supabase: projects and data stay as they are.
5. Say the slot is free again. Claude Code: its tools disappear after `/mcp reconnect plugin:supabase-multi:supabase-N` or a new session. Codex: in a new thread.
