<p align="center">
  <img src="docs/images/icon.png" width="120" alt="supabase-multi icon">
</p>

<h1 align="center">supabase-multi</h1>

<p align="center">
  <b>Use several Supabase accounts from Claude Code and Codex — at the same time.</b><br>
  Sign in with your browser. The agent works on each project in the account that owns it.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-2dd4bf" alt="MIT license"></a>
  <img src="https://img.shields.io/badge/Claude%20Code-plugin-38bdf8" alt="Claude Code plugin">
  <img src="https://img.shields.io/badge/Codex-plugin-38bdf8" alt="Codex plugin">
  <img src="https://img.shields.io/badge/sign--in-OAuth%2C%20no%20tokens-a7f3d0" alt="OAuth sign-in, no tokens">
</p>

<p align="center">
  <b>English</b> · <a href="README.ar.md">العربية</a>
</p>

<p align="center">
  <img src="docs/images/demo.gif" width="820" alt="Demo: adding a Supabase account to Claude Code in five steps">
</p>

> **Not affiliated with Supabase.** supabase-multi is an independent, open-source plugin. It connects to Supabase's official MCP server (`mcp.supabase.com`) and does not run any server of its own.

---

## Why

The official Supabase connector signs in to **one** Supabase account. If your projects live in different accounts — yours, your team's, a client's — you keep signing out and in again.

supabase-multi gives the agent **three account slots**. Connect each account once, then just say what you want:

> *"Add a `status` column to the `orders` table in my-shop."*

The agent finds which account owns *my-shop*, works only through that account, and tells you which one it used.

## Features

| | |
|---|---|
| 🔐 **Browser sign-in, no tokens** | Each account signs in on Supabase's own page (OAuth). Nothing to copy or paste. |
| 🪟 **No terminal windows** | On Windows the browser opens by itself and everything else runs in the background. |
| 🧭 **Automatic routing** | Every SQL query, migration, log or edge-function call goes to the account that owns the project. |
| 🚫 **Duplicate protection** | Connecting an account that is already connected is refused, and a page in the browser says why. |
| 📋 **One accounts table** | See every slot, its organization, an optional email label, and its projects. |
| ✂️ **Disconnect any time** | By slot, organization or email. Your Supabase projects are never touched. |
| 🤝 **Claude Code and Codex** | The same plugin installs in both. |

## How it works

<p align="center">
  <img src="docs/images/how-it-works.png" width="900" alt="Claude Code sends a request to supabase-multi, which routes it to the slot whose Supabase account owns the project">
</p>

- The plugin adds three MCP servers, `supabase-1`, `supabase-2` and `supabase-3`. Each one is Supabase's official server, signed in to a different account.
- A bundled skill tells the agent to look up the project in every connected slot first, then use only the slot that owns it.
- Three slots is the recommended maximum. Each slot is a separate connection, and fewer accounts keep things clear.

## Requirements

- **Claude Code** or **Codex** (desktop app or CLI).
- A Supabase account for each slot you want to use.
- **Windows** for the fully automatic, window-free sign-in. On macOS and Linux everything else works the same; you sign in from `/mcp` (Claude Code) or `codex mcp login` (Codex).

## Install

### Claude Code

```text
/plugin install supabase-multi --marketplace khalilmahcene/supabase-multi
```

On Claude Code older than 2.1.275, use two steps instead:

```text
/plugin marketplace add khalilmahcene/supabase-multi
/plugin install supabase-multi@khalilmahcene
```

Restart Claude Code. If you already use the regular Supabase connector, you can turn it off in Claude Code so the same tools don't appear twice.

### Codex

```text
codex plugin marketplace add https://github.com/khalilmahcene/supabase-multi
codex plugin add supabase-multi@khalilmahcene
```

Codex keeps its own sign-ins, so connect your accounts in Codex too.

## Connect your first account

In Claude Code, run:

```text
/supabase-multi:add-account
```

or just say *"connect my Supabase account"*. Then:

1. Your browser opens on Supabase's page. **Sign in, choose the organization, approve.**
2. A page from the plugin checks the account (about 20 seconds) and opens the result in a new tab:

| Checking | Connected | Refused (duplicate) |
|---|---|---|
| <img src="docs/images/page-checking.png" alt="Checking this account page"> | <img src="docs/images/page-connected.png" alt="Connected page"> | <img src="docs/images/page-refused.png" alt="Not connected page, account already connected"> |

3. Optionally, save the email you signed in with, so it shows in the accounts table. Supabase shares only the organization with the plugin, so this label is yours to type — or skip.
4. Start a new session, or run `/mcp reconnect plugin:supabase-multi:supabase-1` once in the current one.

**Adding a second account?** First **sign out of supabase.com in your browser**. Otherwise the browser signs in to the account that is already connected, and the plugin refuses it as a duplicate.

## Commands

| Command | What it does |
|---|---|
| `/supabase-multi:add-account` | Connect an account in the first free slot. |
| `/supabase-multi:accounts` | Show all slots: status, organization, email label, projects. |
| `/supabase-multi:disconnect` | Disconnect a slot by slot, organization or email. Asks before it acts. |

In Codex, ask for the same things in plain words — the skills are the same.

<p align="center">
  <img src="docs/images/accounts-table.png" width="760" alt="Example accounts table with two connected slots and one free slot">
</p>

## Examples

- *"Which Supabase accounts are connected?"*
- *"List the tables in the TaskFlow project."*
- *"Create a migration that adds a `deleted_at` column to `users` in my-shop."*
- *"Show the last API errors in blog-api."*
- *"Restore the old-demo project."* — on the free plan the agent first checks that account's two-active-projects limit and tells you which project would need pausing.
- *"Disconnect My Agency."*

## Privacy and security

- **No server, no tracking.** The plugin collects nothing and sends nothing to its author.
- **Sign-in happens on Supabase's page.** Tokens are created by Supabase and stored by Claude Code or Codex, like any other connector. The plugin never reads them.
- **Local files only.** Organization names, optional email labels and the last sign-in log are kept in `~/.supabase-multi/` on your computer.

Full details: [PRIVACY.md](PRIVACY.md).

## FAQ

<details>
<summary><b>Why only three accounts?</b></summary>

Each slot is a separate signed-in connection that the agent has to search. Three keeps it fast and easy to follow. You can add more slots by editing `.mcp.json` in the plugin, but it isn't recommended.
</details>

<details>
<summary><b>Can I use this to get more free projects?</b></summary>

Use it for accounts that genuinely exist on their own — yours, a teammate's, a client's. Supabase's Acceptable Use Policy forbids one person keeping an excessive number of accounts, so creating extra accounts only to get more free projects can get them suspended.
</details>

<details>
<summary><b>Why does it ask me to sign out of supabase.com?</b></summary>

Supabase signs you in with whatever account your browser is already using. To connect a different account, sign out first.
</details>

<details>
<summary><b>Why doesn't it show my email automatically?</b></summary>

Supabase tells the plugin the organization, not the email. You can add the email yourself as an optional label.
</details>

<details>
<summary><b>Does disconnecting delete anything?</b></summary>

No. It only signs the slot out on your computer. Your projects and data in Supabase stay exactly as they are.
</details>

## Troubleshooting

| Problem | Fix |
|---|---|
| The browser didn't open | Run `/mcp`, pick the slot and choose **Authenticate**, or ask the agent to try again. |
| "Not connected — already connected in supabase-N" | Sign out of supabase.com in your browser and add the account again with a different email. |
| The new account's tools don't appear | Start a new session, or run `/mcp reconnect plugin:supabase-multi:supabase-N`. |
| Sign-in timed out | Nothing was changed. Ask the agent to add the account again. |

## Uninstall

```text
/plugin uninstall supabase-multi@khalilmahcene
```

Then delete the `~/.supabase-multi/` folder.

## Contributing

Issues and pull requests are welcome: <https://github.com/khalilmahcene/supabase-multi/issues>.

## License

[MIT](LICENSE) © 2026 Khalil Mohsen
