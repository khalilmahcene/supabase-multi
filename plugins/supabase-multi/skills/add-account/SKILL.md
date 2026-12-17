---
name: add-account
description: Connect a Supabase account to supabase-multi with a browser sign-in, refusing accounts that are already connected. Use when the user asks to add, connect or link a Supabase account, right after the plugin is installed, or when a Supabase project they mention is in no connected account.
---

# Connect a Supabase account

supabase-multi has three slots, one Supabase account (organization) each. Reply in the user's language. Never ask for tokens or passwords, and never open a terminal window for the user.

**Helper script** (Windows): `scripts/slots.ps1` at the plugin root — in Claude Code `${CLAUDE_PLUGIN_ROOT}/scripts/slots.ps1`; in Codex, two folders up from this skill's folder. Run it as
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<slots.ps1>" -Action <action> -Server <slot> -Client <claude|codex>`.

**Slot names:** Claude Code `plugin:supabase-multi:supabase-N`; Codex `supabase-N`.

## 1. Find a free slot

Run `claude mcp list` (Claude Code) or `codex mcp list` (Codex). If all three slots are connected, show the `accounts` table, say 3 accounts is the recommended maximum, and stop.

## 2. Before signing in

Tell the user in two short lines: the browser opens on the Supabase page by itself; sign in, choose the organization, approve. Then a small page in the browser shows whether the account was added. If any slot is already connected in this same program, add: if the browser is still signed in to supabase.com with an account that is already connected, it will be refused, so sign out there first to add a different one. Claude Code and Codex keep separate sign-ins: accounts connected in the other program do not count here and are never mentioned. Get labels with `-Action labels -Client <this program>`.

## 3. Sign in (no window opens)

**Windows:** run the helper with `-Action connect -Server <first free slot>`. It opens the browser, waits for approval, checks for duplicates, and shows the result in the browser. Give the shell command a timeout of at least 420 seconds. The helper writes to `~/.supabase-multi/` and opens the browser, so in a sandboxed agent such as Codex, run it with the permission to write outside the workspace from the start instead of letting the first attempt fail. Read its last line:

- `CONNECTED: <slot> = <organization>` → added. Go to step 4.
- `DUPLICATE: ...` → the script already signed the slot out and told the user in the browser. Repeat it in the chat in plain words. If it says the account has more than one organization, offer to try again and pick an organization that is not connected yet. Otherwise say this account has nothing else to add and a different email is needed (sign out of supabase.com in the browser first).
- `CONNECTED-UNVERIFIED` → signed in, but the duplicate check could not run here. In Codex, start a new thread, call `list_organizations` on every connected slot, and if two slots share an organization `id`, run `-Action disconnect` on the newer one and tell the user.
- `TIMEOUT` → nothing changed; offer to try again.
- `FAILED` → explain the reason in plain words and offer to try again.

**macOS / Linux:** Claude Code: ask the user to run `/mcp`, pick the slot, choose Authenticate. Codex: `codex mcp login supabase-N` in a terminal. Then check for duplicates as in `CONNECTED-UNVERIFIED`.

## 4. Optional email

Supabase shares the organization with the plugin, not the email. Offer once, as optional: "Want to save the email of this account so it shows in the accounts table? You can skip this." If the user gives one, save it with `-Action label -Server <slot> -Email <email>`. If they skip or don't answer, move on and don't ask again for this slot.

## 5. Ready to use

- Claude Code: a new session sees the account right away. In the current session the user types `/mcp reconnect plugin:supabase-multi:supabase-N` once.
- Codex: start a new thread.

Finish with the table from the `accounts` skill.
