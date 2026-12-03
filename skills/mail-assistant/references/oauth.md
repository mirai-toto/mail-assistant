# OAuth and browser MCP recovery

## Preserve the existing integration

Himalaya accesses mail; Ortie handles OAuth and can keep tokens in the system
keyring. Inspect existing account names, backend selection, scope names, client
type, redirect URI, and secret-storage mechanism without dumping full config.
Do not print OAuth client secrets or token output. Account names need not match
addresses. Separate profiles must use separate keyring entries.

Check `ortie auth get --help` and `ortie auth resume --help` for the installed
version. A non-interactive authorization-code flow can produce a handoff instead
of waiting on a local web server. For a configured profile:

```sh
umask 077
ortie auth get -c "$CONFIG_PATH" -a "$ACCOUNT" --json > "$PRIVATE_HANDOFF_PATH"
```

Set those variables to private local paths and the intended profile first. Use
a unique file in an approved private scratch directory, not inside a repository;
verify owner-only access. The JSON includes `authorizationUri`, `state`, and
possibly `pkceCodeVerifier` and `redirectUri`. Parse it without dumping it.

## Complete consent through the shared browser

1. Use an already approved browser MCP session with the relevant provider login
   when available. Do not replace the user's working tabs unnecessarily.
2. Navigate to the handoff's authorization URI. Verify the intended identity and
   requested scopes. Ask the user to handle login/MFA or approval if required.
3. After consent, inspect the current URL through MCP. Loopback may fail because
   the browser and CLI are on different machines or no callback listener exists.
   A browser error does not by itself mean consent failed.
4. If the visible URL is an error page such as `chrome-error://chromewebdata/`,
   use the browser's evaluate tool on that same tab to inspect navigation timing:

   ```js
   () => performance.getEntriesByType("navigation").map(entry => entry.name)
   ```

   This has recovered the original localhost callback when the address shown
   by the browser was only the error page. It is a fallback, not a guarantee.
   Do not ask the user to copy the callback while it is accessible through MCP.
   Avoid screenshots or logs containing its query string. Use a private tool
   handoff where supported; never repeat the result in user-facing prose.
5. Verify the callback matches the configured loopback redirect (allowing the
   provider's documented port behavior). Check for a code or provider error.
   Preserve the original handoff so Ortie can validate state and use PKCE.
   Do not disable state validation or accept a callback from another attempt.
6. Exchange the callback with the same profile/configuration:

   ```sh
   ortie auth resume -c "$CONFIG_PATH" -a "$ACCOUNT" \
     --handoff "$PRIVATE_HANDOFF_PATH" "$CALLBACK_URL"
   ```

   Pass the callback programmatically, not as a literal in shell history or a
   saved script. The positional argument can briefly be visible to local process
   inspection; use a trusted session and avoid command tracing/debug logs.
7. Verify identity and required granted scopes without printing tokens. Remove
   this attempt's handoff and temporary callback data after success or expiry.
   Navigate only the task's OAuth tab to a neutral page if appropriate; leave
   unrelated tabs open.

Do not rely on unrestricted CDP access: browser MCP may reject new CDP sessions.
Prefer its supported URL/snapshot/evaluate tools. If callback recovery is truly
unavailable, report that specific blocker; only then request minimal user help
or choose an officially supported alternative flow. Never bypass a tool denial.

## Diagnose before rebuilding

- `invalid_grant` can mean expiration, revoked consent, password changes, or
  policy/session restrictions. It is not proof of a particular cause.
- Check configured versus granted scopes and known provider expiry behavior.
- A successful consent screen is not proof that a refresh token was stored.
- Keep old working account profiles and keyring entries intact. Do not revoke
  unrelated tokens or replace the user's app to solve a single failed grant.
- If TLS validation fails, diagnose trust/proxy configuration or report the
  blocker; do not set insecure verification options.

References: [Ortie](https://github.com/pimalaya/ortie),
[Google Desktop OAuth](https://developers.google.com/identity/protocols/oauth2/native-app),
[Microsoft authorization-code flow](https://learn.microsoft.com/en-us/entra/identity-platform/v2-oauth2-auth-code-flow).
