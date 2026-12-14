# supabase-multi

Use up to three Supabase accounts from Claude Code or Codex at the same time. Each account signs in once in the browser on Supabase's own page (OAuth, no tokens). The agent then finds which account owns the project you mention and runs every SQL query, migration, log or edge-function call through that account only.

Install in Claude Code:

```text
/plugin install supabase-multi --marketplace khalilmahcene/supabase-multi
```

- `add-account`: connect an account in the first free slot; accounts that are already connected are refused.
- `accounts`: show every slot with its organization, optional email label and projects.
- `disconnect`: sign a slot out by slot, organization or email. Nothing in Supabase is deleted.

On Windows the browser opens by itself and no terminal window appears. On macOS and Linux, sign in from `/mcp` (Claude Code) or `codex mcp login` (Codex).

Not affiliated with Supabase. Full guide, screenshots and FAQ: <https://github.com/khalilmahcene/supabase-multi> · Privacy: [PRIVACY.md](https://github.com/khalilmahcene/supabase-multi/blob/main/PRIVACY.md)
