# Changelog

## 0.5.0

- The delete list groups sessions into Active and Archived, using Claude Code's own archive list. Archived items show an archive icon, and typing "archived" filters to them.

## 0.4.0

- Delete confirmation is now a QuickPick that follows the VS Code theme, instead of a modal (which uses the OS dialog on Windows).
- `npm run package:personal` builds a local-only package with a Claude-logo icon; the published package keeps the neutral icon.

## 0.3.0

- New setting `claudeSessionDelete.resetExtensionsOnDelete`: Always (default), Ask, or Never. Ask prompts after each delete and can switch to Always. Replaces `claudeSessionDelete.restartAfterDelete`.
- Marketplace icon.
- Added PUBLISHING.md.

## 0.2.0

- After deleting, restart the extension host so Claude Code refreshes its session list (`claudeSessionDelete.restartAfterDelete`, on by default). Other sessions resume when `claudeCode.continueAfterReload` is on.
- Activate on startup so stub cleanup continues after a reload or restart.

## 0.1.1

- Fix: a deleted session that was open came back as an empty entry in the Claude list. Its CLI re-writes title/cost metadata when it exits, sometimes a minute or more later. Deleted sessions are now watched for 10 minutes and any metadata-only stub is removed.

## 0.1.0

- Initial release: delete-session button on Claude Code sidebar, sessions list and editor tabs.
