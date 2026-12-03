# Mail Assistant

A reusable agent skill for personal mail setup, OAuth recovery, mailbox review,
and server-side sorting with community [gws](https://github.com/googleworkspace/cli),
[Himalaya](https://github.com/pimalaya/himalaya),
[Ortie](https://github.com/pimalaya/ortie), Gmail, and Microsoft Graph.

It remembers **how to set up and recover the integration**, not just how to
organize messages. No credentials, real mailbox data, or private account setup
are shipped. This is an instruction skill, not an unattended mail service.

## Install

Clone the repository and run the installer on Linux/macOS:

```sh
git clone https://github.com/mirai-toto/mail-assistant.git "$HOME/.local/share/mail-assistant"
cd "$HOME/.local/share/mail-assistant"
./install.sh
```

Choose Claude Code, OpenCode, or both from the menu. For non-interactive use:

```sh
./install.sh claude
./install.sh opencode
./install.sh all
```

The installer symlinks the skill into `~/.claude/skills` and/or
`${XDG_CONFIG_HOME:-~/.config}/opencode/skills`. Re-running it is safe; existing
files or different links are left untouched and reported as conflicts. It does
not install mail tools, change authentication, or create a private profile.
Keep the checkout in place; updating it updates the linked skill. In OpenCode,
run `/reload` if needed, then invoke `@mail-assistant`.

Other skill-capable clients can copy or symlink `skills/mail-assistant` into their
supported skill location. CLI/backend availability varies by installed version.

OpenCode also supports this HTTP catalog URL in its `skills` configuration:

```text
https://raw.githubusercontent.com/mirai-toto/mail-assistant/main/skills/
```

## What's included

- Outlook: separate Graph authentication without breaking existing IMAP access;
  delegated permissions; folder/rule discovery; safe, repeatable rule creation.
- Gmail: community gws and Himalaya workflows; Personal-mode OAuth setup without
  seven-day Testing expiry; granted-scope checks; metadata-only JSON requests;
  label/filter permissions. Existing working integrations are preserved.
- Browser MCP: recover localhost OAuth callbacks directly, including failed
  loopback navigation, without making the user copy a URL the agent can access.
- Safety: sender/subject-only review by default, explicit authorization before
  writes, protected actionable mail, and no automatic forwarding or sending.
- Organization: agree on groups, map them to Gmail labels/filters or Outlook
  folders/inbox rules, and separate future sorting from filing existing mail.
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

Run the isolated installer tests (no real client configuration or mail touched):

```sh
bash tests/install.sh
```
