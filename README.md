<p align="center">
  <img src="docs/icon.png" width="128" height="128" alt="">
</p>

<h1 align="center">Google Tasks Client</h1>

<p align="center">
  <strong>Google Tasks in your Mac's menu bar.</strong><br>
  See how many tasks are due today, and add, edit and complete them without opening a browser.
</p>

<p align="center">
  <a href="https://github.com/tachibanayu24/google-tasks-client/actions/workflows/build.yml"><img src="https://github.com/tachibanayu24/google-tasks-client/actions/workflows/build.yml/badge.svg" alt="Build"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/macOS-26%2B-black" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Swift-6.2-F05138" alt="Swift 6.2">
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/hero-dark.jpg">
    <img src="docs/hero-light.jpg" width="820" alt="The Today view under the menu bar: two overdue tasks, two due today and one done, with a progress ring">
  </picture>
</p>

## Features

- **Today's count in the menu bar.** The number of tasks due today or overdue, across all your lists, next to a ring that fills as you complete them. It becomes a check mark when nothing is due, and a party popper when you've finished everything that was.
- **One view for today.** Overdue tasks, tasks due today and the ones you've already done, from every list. Right-click a task to postpone it to tomorrow.
- **All your lists.** Each list is a tab, sorted by due date. Add subtasks, notes and dates, move tasks between lists, and create or rename lists.
- **No waiting on the network.** Edits show up immediately and are sent to Google in the background, in the order you made them.
- **Keyboard shortcuts.** Add tasks, switch tabs and refresh from the keyboard, and set a global shortcut to open the panel from any app.
- **Liquid Glass.** Light and dark, with adjustable opacity and text size.
- **Straight to Google.** The app signs in with an OAuth client you create yourself. There is no server in between and no telemetry.

<p align="center"><img src="docs/menubar.png" width="360" alt="The menu bar item in dark and light: a progress ring with the number 4, a check mark, and a party popper"></p>

<table>
  <tr>
    <td width="50%" valign="top"><img src="docs/list.jpg" alt="The My Tasks list, with subtasks, notes and due dates"></td>
    <td width="50%" valign="top"><img src="docs/all-done.jpg" alt="The Today view with every task done and confetti falling"></td>
  </tr>
  <tr>
    <td valign="top"><strong>A list</strong>: soonest due first, with subtasks under their parent.</td>
    <td valign="top"><strong>All done</strong>: confetti when you complete the last task due today.</td>
  </tr>
</table>

## Install

Requires an Apple silicon Mac with macOS 26 or later, and Xcode 26 (Swift 6.2) to build.

```sh
git clone https://github.com/tachibanayu24/google-tasks-client.git
cd google-tasks-client
./scripts/build-app.sh --install   # builds, copies to /Applications and launches
```

The app lives in the menu bar (no Dock icon). It is ad-hoc signed, so build it on the Mac that runs it.

## Connect your Google account

The app ships without Google credentials, so you create an OAuth client of your own once. The panel shows a short version of these steps the first time it opens.

1. **Create a project** in the [Google Cloud console](https://console.cloud.google.com/projectcreate).
2. **Enable the API.** Open the [Google Tasks API](https://console.cloud.google.com/apis/library/tasks.googleapis.com) page and enable it for that project.
3. **Set up the consent screen** under [Branding](https://console.cloud.google.com/auth/branding). Choose **External** as the audience, and an app name without "Google" in it, such as *My Tasks*.
4. **Publish it.** Open [Audience](https://console.cloud.google.com/auth/audience) and press **Publish app**. If you leave the project in *Testing*, Google signs you out [after 7 days](https://support.google.com/cloud/answer/15549945).
5. **Create the client** under [Clients](https://console.cloud.google.com/auth/clients), with **Desktop app** as the application type. Copy its client ID and client secret.
6. **Sign in.** Click the menu bar item, paste both values and press **Sign in with Google**. Your browser opens. When Google warns that the app isn't verified, that is the client you just made: choose *Advanced* and continue.

## Usage

### Panel

| | |
|---|---|
| Click the menu bar item | Open or close the panel |
| `Esc`, `⌘W`, `⌘H`, a click elsewhere, or switching apps | Close the panel |
| Right-click the menu bar item | Refresh, Open Google Tasks, Settings, Quit |
| `⌘N` | New task |
| `⌘⌥0` | Today |
| `⌘1`…`⌘8`, `⌘9` | Go to a list, `⌘9` = last |
| `⌃Tab` / `⌃⇧Tab`, `⌘⇧]` / `⌘⇧[` | Next / previous tab |
| `⌘R` | Refresh |
| `⌘+` `⌘-` `⌘0` | Text size |
| `⌘,` | Settings |
| `⌘Q` twice | Quit (a single press only shows a hint) |

While a text field is being edited, the first `Esc` leaves the field. If the menu bar item is hidden, open the app again from `/Applications` to show the panel.

### Tasks

| | |
|---|---|
| Type in *Add a task* and press `Return` | Add it to the list. From Today, it goes to your first list, due today |
| Click the circle | Complete the task and its open subtasks; click again to reopen the task |
| Click the title | Rename |
| Click the row | Show notes, the date and buttons to add a subtask, open in Google Tasks or delete |
| Click the date | Change or remove it |
| Right-click, in a list | Add Subtask, Make Subtask, Move Out of Subtask, Move to another list, Open in Google Tasks, Copy Title, Delete |
| Right-click, in Today | Postpone to Tomorrow, Open in Google Tasks, Copy Title, Delete |

*Make Subtask* nests a task under the one above it. *Delete* also deletes the subtasks, and it doesn't ask first.

### Lists

| | |
|---|---|
| `+` next to the tabs | New list |
| Right-click a tab | Rename |
| *Completed*, at the bottom of a list | Show or hide completed tasks |

### Settings (`⌘,`)

Google account, global shortcut (none by default), theme, opacity, text size, launch at login.

## Privacy

- **Network.** The app connects to `accounts.google.com` (in your browser) and `oauth2.googleapis.com` to sign in, and to `tasks.googleapis.com` for your tasks.
- **Permission.** It asks for one scope, `https://www.googleapis.com/auth/tasks`, which lets it read and edit your tasks.
- **Credentials.** Your OAuth client and refresh token are stored in your login keychain.
- **Cache.** A copy of your lists is kept in `~/Library/Application Support/com.tachibanayu24.GoogleTasksClient/cache.json`, readable only by your macOS user. Network requests and responses aren't cached on disk, and a cache left by an earlier version is deleted at launch.
- **Signing out.** *Sign Out* in Settings revokes the token at Google and deletes the cache. If Google can't be reached, Settings tells you so and links to your Google Account, where you can remove the access. The OAuth client stays in the keychain so you can sign in again; *Forget OAuth Client…* removes it.

## How it works

| | |
|---|---|
| [`GoogleAuth`](Sources/GoogleTasksClient/GoogleAuth.swift) | OAuth for installed apps, with PKCE. A server on `127.0.0.1` runs during sign-in to receive the redirect |
| [`TasksAPI`](Sources/GoogleTasksClient/TasksAPI.swift) | A small async client for the Google Tasks API |
| [`TaskStore`](Sources/GoogleTasksClient/TaskStore.swift) | The local copy of all lists: edits, the write queue, syncing, the cache |
| [`PanelController`](Sources/GoogleTasksClient/PanelController.swift) | The menu bar item and the panel, which takes the keyboard without activating the app |
| [`TodayView`](Sources/GoogleTasksClient/TodayView.swift), [`TaskListView`](Sources/GoogleTasksClient/TaskListView.swift), [`ListTabBar`](Sources/GoogleTasksClient/ListTabBar.swift) | The SwiftUI views |

An edit changes the local copy first, then goes to Google through a serial queue. When the queue is empty, the lists it touched are read again and Google's version replaces the local one. A read that overlaps an edit is discarded, so it can't undo what you just did.

All lists are read again every 30 seconds while the panel is open and every 5 minutes while it's closed, as well as at launch, when the panel opens, after waking from sleep and at midnight.

`Vendor/` holds [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts), patched to compile its English strings in so that the app needs no SwiftPM resource bundle.

## Limitations

- **Only what the API offers.** The [Google Tasks API](https://developers.google.com/workspace/tasks/reference/rest) handles dates but not times, and has no fields for repeats or stars. Use Google Tasks for those.
- **No deadlines.** The date shown and edited here is a task's scheduled date. The separate *deadline* field isn't displayed.
- **No manual ordering.** Tasks are sorted by date, and lists keep Google's order.
- **Lists can't be deleted**, and completed tasks can't be cleared in bulk. Do that in Google Tasks.
- **Editing needs a connection.** An edit that can't be sent isn't retried. The app shows a message, and the next successful sync restores Google's version.
- **One Google account at a time.**
- **Private AppKit hooks** keep the glass looking the same with and without focus. A future macOS update could break that.

## Development

```sh
swift build                        # compile
swift test                         # store, sync and sign-in tests; no Google account needed
./scripts/build-app.sh             # build/Google Tasks Client.app
./scripts/build-app.sh --dev       # "Google Tasks Client Dev.app": its own bundle id, settings and account
./scripts/docs/capture.sh          # regenerate the images in docs/ from sample data (takes over the screen)
swift scripts/make-icon.swift      # regenerate the icon
```

The dev app takes the keyboard only when asked to, and responds to these distributed notifications:

| Notification | Effect |
|---|---|
| `GoogleTasksClientDev.demo` | Load sample lists and tasks; edits stay local |
| `GoogleTasksClientDev.preview` | Open the panel without taking the keyboard |
| `GoogleTasksClientDev.toggle` | Open or close the panel, with the keyboard |
| `GoogleTasksClientDev.next` | Next tab |
| `GoogleTasksClientDev.finish` | Complete everything due today |
| `GoogleTasksClientDev.settings` | Open Settings |
| `GoogleTasksClientDev.zoom` | Prepare the panel for `capture.sh` |

See [CONTRIBUTING.md](CONTRIBUTING.md), and [SECURITY.md](SECURITY.md) for reporting vulnerabilities.

## Related

[google-tasks-mcp](https://github.com/tachibanayu24/google-tasks-mcp), by the same author, is a separate MCP server that lets Claude work with Google Tasks.

## License

[MIT](LICENSE). The vendored [KeyboardShortcuts](Vendor/KeyboardShortcuts/license) (MIT) keeps its own license.
