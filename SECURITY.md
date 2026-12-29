# Security

Please report vulnerabilities privately through [GitHub's security advisories](https://github.com/tachibanayu24/google-tasks-client/security/advisories/new), not in public issues.

## What the app handles

- Your OAuth client and refresh token, stored in the login keychain.
- A cache of your task lists, in `~/Library/Application Support/com.tachibanayu24.GoogleTasksClient/cache.json`. It is readable only by your user and removed when you sign out. Network requests and responses are not cached on disk; a cache left by an earlier version is deleted at launch and at sign-out.
- A local server on `127.0.0.1` during sign-in only. It accepts just the one redirect that carries the expected `state`, and it exchanges the code using PKCE.

Signing out revokes the token at Google. If that fails, Settings says so and links to your Google Account, where you can remove the access. Links attached to tasks open only if they are `https` or `http`. The app is ad-hoc signed with the hardened runtime.

The only network traffic is to Google: `accounts.google.com`, `oauth2.googleapis.com` and `tasks.googleapis.com`.
