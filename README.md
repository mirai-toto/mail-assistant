# Mail Assistant

A reusable agent skill for personal mail setup, OAuth recovery, mailbox review,
and server-side sorting with [Himalaya](https://github.com/pimalaya/himalaya),
[Ortie](https://github.com/pimalaya/ortie), Gmail, and Microsoft Graph.

It remembers **how to set up and recover the integration**, not just how to
organize messages. No credentials, real mailbox data, or private account setup
are shipped. This is an instruction skill, not an unattended mail service.

## Install

Clone the repository and copy or symlink `skills/mail-assistant` into your agent's
skill directory. For OpenCode on Linux/macOS:

```sh
git clone https://github.com/mirai-toto/mail-assistant.git "$HOME/.local/share/mail-assistant"
mkdir -p "$HOME/.config/opencode/skills"
ln -s "$HOME/.local/share/mail-assistant/skills/mail-assistant" "$HOME/.config/opencode/skills/mail-assistant"
```

If the destination already exists, inspect it rather than replacing it. Other
skill-capable clients can use the same `SKILL.md` directory in their supported
skill location. CLI/backend availability varies by installed version.

OpenCode also supports this HTTP catalog URL in its `skills` configuration:

```text
https://raw.githubusercontent.com/mirai-toto/mail-assistant/main/skills/
```

## What's included

- Outlook: separate Graph authentication without breaking existing IMAP access;
  delegated permissions; folder/rule discovery; safe, repeatable rule creation.
- Gmail: reuse an existing Desktop OAuth client; distinguish configured scopes
  from granted scopes; explain Testing expiry; native label/filter commands.
- Browser MCP: recover localhost OAuth callbacks directly, including failed
  loopback navigation, without making the user copy a URL the agent can access.
- Safety: sender/subject-only review by default, explicit authorization before
  writes, protected actionable mail, and no automatic forwarding or sending.
- Private continuity: a local profile template for decisions, setup history,
  verified state, pending work, and approved rules.

## Keep personal state separate

Use `skills/mail-assistant/references/private-profile.example.md` as a blank
template. Store the filled-in copy **outside this repository**, for example at
`~/.config/ai/mail-assistant.md`, with owner-only permissions. It may point to
other private local setup documents rather than duplicate them. Never store
tokens, client secrets, passwords, callback URLs, or handoffs in that profile.

Installing or publishing this skill does not authorize any mail access, OAuth
scope expansion, app publication, or mailbox changes.

## Maintenance

Read [repository instructions](AGENTS.md). When skill files change, increment the
version in `skills/index.json` so HTTP-catalog clients refresh their cached copy.
Review every published file and staged diff for private information.
