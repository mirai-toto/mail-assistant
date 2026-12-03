# Private mail profile template

Copy this blank template outside the repository, for example to
`~/.config/ai/mail-assistant.md`, and restrict access to its owner. Do not commit
the filled-in copy here. It is a private continuity record, not a secret store.

## Existing records

- Private setup documentation paths:
- Last verified date:
- Installed tool versions:

## Accounts and integration

For each account, record:

- Local mail account name and expected mailbox identity:
- Provider/backend:
- Private mail and OAuth configuration paths:
- OAuth profile name; separate Graph profile/keyring entry if applicable:
- Existing app/project reference and client type (not client secret):
- Registered redirect URI without any authorization code or state:
- Configured, requested, and granted scope names:
- Keyring storage mechanism/reference (never token values):
- App audience/status and the user's reason for that choice:
- Authentication/refresh last verified:
- Working original integration that must be preserved:

## Authorization and sorting preferences

- Metadata/body access limits:
- Task-specific authorization and its scope:
- Approved destinations and rule definitions, or a private file path:
- Actionable-mail exclusions:
- Whether future sorting may skip the inbox:
- Whether existing-message filing is approved:
- Other expressly approved changes:

## Setup and recovery history

Use dated entries. Distinguish facts from hypotheses.

- User decision and rationale:
- Change performed and affected account/profile:
- Verification performed and result:
- Whether granted scopes and refresh storage were verified:
- Whether original mail access still works:
- Whether live delivery was tested or only rule configuration:
- Safe recovery commands using variables/placeholders:
- Remaining blocker or pending authorization:

Never store passwords, client secrets, tokens, OAuth handoffs, callback URLs,
message bodies, or copied session transcripts in this profile.
