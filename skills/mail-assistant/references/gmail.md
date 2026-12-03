# Gmail setup, reconnection, labels, and filters

## Reuse the existing application

Inspect the private profile and relevant gws/Ortie/Himalaya settings first. A
Desktop/installed Google OAuth client can already be configured, with its client
JSON stored privately and tokens in the system keyring. Reuse it rather than
creating another Cloud project or overwriting unrelated accounts. An authorized
move from External to Personal mode is an exception: those apps cannot be
converted, so a separate project is needed. Keep the old integration intact
until the replacement works; deletion requires explicit authorization.

If no setup exists, obtain authorization to create/configure a Google Cloud
project, enable the Gmail API, choose the audience, and create a Desktop OAuth
client. External/Testing also requires an allowed test user. Store client
configuration privately. Use supported Desktop loopback redirects and the chosen
tool's documented storage mechanism; inspect installed help before writing config.
Request offline access so a refresh token can be stored. Fresh consent may be
needed when an earlier grant did not return a usable refresh token.

## Testing is a decision, not necessarily a mistake

An External app in **Testing** can be intentional for personal use. With Gmail
scopes, Google issues refresh tokens that expire after seven days. An
`invalid_grant` refresh failure is consistent with this, but does not prove it;
revocation and other causes exist.

Explain all three choices:

- Retain External/Testing and reconnect when necessary.
- For creator-only use, create a **Personal-mode** app through Google's
  [Personal-mode onboarding](https://console.cloud.google.com/auth/overview/personal).
  Only its creator can authorize it. No verification, Production publishing,
  website, or seven-day Testing expiry is required. Personal mode is a one-time
  choice: existing External/Internal apps cannot be converted, and Personal apps
  cannot later become External/Internal. Tokens may still expire or be revoked
  for other reasons. Workspace organization restrictions may still apply.
- Investigate External/Production with the user's approval.

Production status is not a public store listing and does not guarantee tokens
can never expire. Verification requirements
depend on use and scopes. Do not promise verification is always required or
always unnecessary.

If Publish app is disabled, inspect Branding and the actual validation message.
Google may require homepage/privacy links even when the existing app name and
contact fields are saved. Do not fabricate URLs, borrow an unrelated site's
privacy policy, or publish a website/app without authorization. Record the
blocker instead of treating a temporary reconnect as a durable fix.

## Permissions are three separate states

1. Scopes configured on Google's Data Access page.
2. Scopes requested by the local CLI/OAuth profile.
3. Scopes actually granted to the stored token after consent.

Adding scopes in Cloud alone does not update local settings or grant access.
After an authorized local scope change, complete fresh consent using `oauth.md`
or the tool-specific flow in `gws.md`.
Verify the granted scope names without displaying token values.

| Capability | Scope |
| --- | --- |
| Read existing messages/settings | `https://www.googleapis.com/auth/gmail.readonly` |
| Create/manage filters | `https://www.googleapis.com/auth/gmail.settings.basic` |
| Create/manage labels | `https://www.googleapis.com/auth/gmail.labels` |
| Relabel/archive existing messages | `https://www.googleapis.com/auth/gmail.modify` |

Request only what the task needs. `gmail.readonly` can technically read bodies;
metadata-only agent behavior must still be enforced. `gmail.labels` does not
authorize changing labels on existing messages. Filter creation can affect
future incoming mail without a general message-modification grant. Do not add
send-mail access or a broader full-mail scope for sorting.

## Native Himalaya commands

For community gws commands and authentication, use [gws.md](gws.md).

Check availability first; not every release exposes the same backend commands:

```sh
himalaya gmail --help
himalaya gmail settings filters --help
himalaya gmail settings filters create --help
himalaya gmail labels --help
```

For a configured account named by `$ACCOUNT`, these are read-only checks:

```sh
himalaya gmail profile get -a "$ACCOUNT" --json
himalaya gmail labels list -a "$ACCOUNT" --json
himalaya gmail settings filters list -a "$ACCOUNT" --json
```

Verify identity and existing state before writing. Review sender/subject metadata
through envelope commands or Gmail requests restricted to the necessary fields;
do not fetch full/raw messages or attachments for a metadata-only review.

With explicit approval and an already resolved destination label ID, this
illustrates a filter for future messages:

```sh
himalaya gmail settings filters create -a "$ACCOUNT" \
  --from newsletter@example.com \
  --negated-query 'subject:"payment failed" OR subject:"action required"' \
  --add-label "$LABEL_ID" \
  --remove-label INBOX
```

The example is not an approved rule. `--remove-label INBOX` skips the inbox;
omit it when the user wants labeling without archiving. Do not remove `UNREAD`
unless marking mail read is authorized. Use label IDs rather than assuming a
display name is an ID. Preview query semantics and exclusions; Gmail search can
match more than an exact address depending on criteria. Avoid forwarding actions.

Normalize and compare existing filter criteria/actions to avoid duplicates.
Report conflicts rather than replacing filters. Re-list after writes and verify
the criteria and actions. Creating filters does not retroactively organize
existing mail. Any batch modification is a separate permission/approval decision.

References:
[App audience and Personal mode](https://support.google.com/cloud/answer/15549945?hl=en),
[Refresh-token expiry](https://developers.google.com/identity/protocols/oauth2#expiration),
[Create filters](https://developers.google.com/workspace/gmail/api/reference/rest/v1/users.settings.filters/create),
[Create labels](https://developers.google.com/workspace/gmail/api/reference/rest/v1/users.labels/create),
[Modify messages](https://developers.google.com/workspace/gmail/api/reference/rest/v1/users.messages/modify).
