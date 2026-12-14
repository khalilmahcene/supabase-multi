---
name: supabase-accounts
description: Use whenever a task touches a Supabase project or database (SQL, tables, migrations, edge functions, logs, pausing or restoring) while the supabase-multi plugin is installed. Finds which connected Supabase account (supabase-1, -2 or -3) owns the project and works only through that one.
---

# Working across several Supabase accounts

The supabase-multi plugin connects up to three Supabase accounts as separate MCP servers named `supabase-1`, `supabase-2`, `supabase-3` (in Claude Code their full names start with `plugin:supabase-multi:`). Each one only sees the projects of its own account.

1. **Find the owner first.** Before any project-level call, call `list_projects` on every connected slot (skip slots that need authentication). Match the project the user means by name or ref.
2. **Use only that slot** for every call about that project: `execute_sql`, `apply_migration`, `list_tables`, `get_logs`, `deploy_edge_function`, `pause_project`, `restore_project`, and so on. A call through another slot fails or, worse, hits a different project with a similar name.
3. **Say which account you are using** the first time, in one short line (for example "project X is in supabase-2").
4. **Same name in two accounts:** ask the user which one before changing anything.
5. **Not found anywhere, or no slot connected:** say so and use the `add-account` skill to connect the account that holds it.
6. **Free-plan limit:** each account runs at most two active free projects. If one must be restored, check that account's active count first and say which project would need pausing.
