# Outlook server-side rules through Microsoft Graph

## Why a separate Graph profile

Working IMAP authentication does not necessarily include permission to manage
Outlook rules. Preserve the existing Himalaya/Ortie IMAP profiles, their scopes,
and keyring entries. Add a separately named Graph profile, for example
`outlook-rules`, in a private config such as `~/.config/ortie/graph.toml`.
Multiple mailboxes need separate profiles and keyring entries.

Reuse a suitable existing Microsoft app only if it supports the intended account
type, delegated Graph permissions, and registered redirect. If a new registration
is needed, obtain authorization first. Never use a borrowed application ID or
copy a credential from another integration. Personal accounts and managed
accounts can have different registration/consent restrictions.

## Configuration checklist

Use installed Ortie configuration documentation/schema for exact TOML syntax;
do not invent storage-command keys. Record these values in private setup notes:

| Setting | Choice |
| --- | --- |
| Grant | `authorization-code` |
| Client | Authorized existing app/client ID, stored only in private config |
| Authorization endpoint | `https://login.microsoftonline.com/common/oauth2/v2.0/authorize` for a compatible account/app; use the appropriate tenant endpoint when required |
| Token endpoint | `https://login.microsoftonline.com/common/oauth2/v2.0/token` with the same authority choice |
| Redirect | Exactly the supported registered URI used by this integration |
| Storage | System keyring read/write commands with a unique Graph profile key |
| Refresh | Enable automatic refresh and request `offline_access` |
| Consent selection | `prompt=select_account`; an optional private `login_hint` is not identity verification |

A configured `https://localhost/` redirect has worked with manual handoff and
browser-MCP callback recovery. That does not mean every app type accepts that
URI: preserve the existing registered redirect or use Microsoft's documented
redirect for the chosen app type. Do not silently switch protocols or listeners.
Finish consent with `oauth.md`, using the Graph config/profile for both commands.

For Ortie versions using `accounts` tables and command-based storage, this is a
generic private-config skeleton. Replace the client placeholder and confirm the
redirect against the app registration before using it. `secret-tool` requires a
working Secret Service/keyring; do not fall back to plaintext token files.

```toml
[accounts.outlook-rules]
client-id = "REPLACE_WITH_YOUR_AUTHORIZED_CLIENT_ID"
grant = "authorization-code"
auto-refresh = true
scopes = [
  "https://graph.microsoft.com/MailboxSettings.ReadWrite",
  "https://graph.microsoft.com/Mail.ReadBasic",
  "offline_access",
]

[accounts.outlook-rules.extras]
prompt = "select_account"

[accounts.outlook-rules.endpoints]
authorization = "https://login.microsoftonline.com/common/oauth2/v2.0/authorize"
token = "https://login.microsoftonline.com/common/oauth2/v2.0/token"
redirection = "https://localhost/"

[accounts.outlook-rules.storage.read]
command = ["secret-tool", "lookup", "account", "outlook-rules"]

[accounts.outlook-rules.storage.write]
command = "secret-tool store --label outlook-rules account outlook-rules"
```

Create the private config with owner-only permissions. For another mailbox,
choose a different profile name and replace **both** storage references too.
Do not overwrite the existing main Ortie config with this skeleton.

### Least-privileged delegated scopes

- `https://graph.microsoft.com/MailboxSettings.ReadWrite`: manage inbox rules.
- `https://graph.microsoft.com/Mail.ReadBasic`: discover folders and selected
  message metadata without requesting body access.
- `offline_access`: refresh access without a new interactive login each hour.

These permissions do **not** authorize arbitrary mail movement or folder
creation. If destinations do not already exist, creating them through Graph
requires `Mail.ReadWrite`; so does moving existing messages. Request that only
with explicit authorization, or use a separately authorized existing IMAP
integration for the approved operations. Do not expand Graph access just to
list or manage rules. No send-mail permission is needed.

## Discover and verify

With the token kept in process memory (never logged), use Graph v1.0:

An API helper can capture `ortie token show -c "$CONFIG_PATH" -a "$ACCOUNT"`
directly through a subprocess pipe, then place its stripped output into an
`Authorization: Bearer ...` header in memory. Never run that command standalone
in a tool that displays stdout, print the header, or include it in exception logs.
Handle subprocess failures without dumping captured token output.

```text
GET /me/mailFolders/inbox?$select=id,displayName
GET /me/mailFolders?$select=id,displayName,parentFolderId&$top=100
GET /me/mailFolders/{folder-id}/childFolders?$select=id,displayName,parentFolderId
GET /me/mailFolders/inbox/messageRules
```

Verify mailbox identity using minimal authorized metadata from the existing mail
integration, or another endpoint whose permission has been verified. Do not assume
`GET /me` is permitted by mail scopes: that endpoint normally needs `User.Read`.
Do not add a scope just for convenience. Follow `@odata.nextLink` on paginated
results, restrict requests to the trusted Graph API origin, and include hidden
folders only if needed. IDs are mailbox-specific; resolve names to IDs locally.

## Create only approved rules

List existing rules first. Compare conditions, exceptions, actions, and ordering,
not only display names. If a same-name rule differs, report a conflict rather
than replacing it. On timeout, re-list before retrying to prevent duplicates.
Do not renumber or disable unrelated rules without authorization.

Example request body for `POST /me/mailFolders/inbox/messageRules`:

```json
{
  "displayName": "Example newsletter",
  "sequence": 10,
  "isEnabled": true,
  "conditions": {
    "fromAddresses": [
      {"emailAddress": {"address": "newsletter@example.com"}}
    ]
  },
  "exceptions": {
    "subjectContains": ["payment failed", "action required"]
  },
  "actions": {
    "moveToFolder": "RESOLVED_DESTINATION_FOLDER_ID",
    "stopProcessingRules": true
  }
}
```

This is illustrative, not an approved rule. Resolve the destination ID and
sequence against the actual mailbox. Prefer exact addresses when appropriate;
`senderContains` is substring matching, not an exact sender allowlist. Check
provider semantics for multiple predicates/values; do not assume arbitrary
boolean expressions are supported. Put narrow rules before broad ones and
review the consequences of `stopProcessingRules`.

Re-read created rules and verify `isEnabled`, `hasError`, sequence, destination,
conditions, exceptions, and actions. Preserve unread state by omitting mark-read
actions unless requested. Re-running should create nothing when approved rules
already exist. Rules apply to future incoming messages server-side, with no
local scheduler. Existing-message filing is a separate task requiring approval.
After setup, test the original IMAP access still works and record whether real
delivery was tested or only provider configuration was verified.

References:
[Create rules and required permissions](https://learn.microsoft.com/en-us/graph/api/mailfolder-post-messagerules?view=graph-rest-1.0),
[Predicates](https://learn.microsoft.com/en-us/graph/api/resources/messagerulepredicates?view=graph-rest-1.0),
[Create folders](https://learn.microsoft.com/en-us/graph/api/user-post-mailfolders?view=graph-rest-1.0).
