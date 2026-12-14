# Privacy Policy — supabase-multi

_Last updated: December 14, 2026_

supabase-multi is an open-source plugin for Claude Code and Codex, made by Khalil Mohsen. It is not made by, affiliated with, or endorsed by Supabase.

## What the plugin does with your data

**The plugin has no server and collects nothing.** It sends no data to the author or to anyone else.

- **Supabase sign-in.** Each slot connects to Supabase's official MCP server (`https://mcp.supabase.com/mcp`). You sign in on Supabase's own page. The sign-in tokens are created by Supabase and stored by Claude Code or Codex on your computer, the same way as for any other connector. The plugin never reads or stores them.
- **Your projects and database.** Tool calls (SQL, migrations, logs, and so on) go from Claude Code or Codex straight to Supabase. Supabase's [privacy policy](https://supabase.com/privacy) covers that data, and the AI tool's own privacy policy covers what you send to the model.
- **Files saved on your computer.** The plugin keeps a small folder at `~/.supabase-multi/`:
  - `labels.json`: each slot's organization name and ID and, only if you choose to add it, an email address you typed yourself.
  - Sign-in logs and status pages from the last sign-in attempt.

  These files never leave your computer. Delete the folder at any time to remove them; disconnecting a slot also removes its entry.

## Removing your data

- Disconnect a slot: ask the agent to disconnect it, or run `claude mcp logout plugin:supabase-multi:supabase-N` / `codex mcp logout supabase-N`.
- Remove the plugin, then delete `~/.supabase-multi/`.
- To also revoke the app's access on Supabase's side, remove the authorization in your Supabase organization settings.

## Contact

Questions or security concerns: open an issue at <https://github.com/khalilmahcene/supabase-multi/issues>.
