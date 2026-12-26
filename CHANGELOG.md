# Changelog

All notable changes to Container Dashboard Status are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), with versions in the form
v<major>.<minor> (two-digit minor) to match the Git tags and Docker image tags.

## [Unreleased]

## [1.03] - 2026-12-26

### Fixed
- The slim scrollbars are now easy to see in the light look (they were very faint). The dark look is
  unchanged.

## [1.02] - 2026-12-26

### Changed
- Slim scrollbars, in the app's own colours, in both the light and dark looks, to match the other
  Home web apps.

## [1.01] - 2026-12-26

### Changed
- Runs on Node.js 24 (the current long-term version) instead of Node.js 22.
- The app no longer runs as root inside its container. It starts as the ordinary user `node`
  (uid 1000) and first makes its data folder belong to that user, so machines and the SSH key
  saved by 1.00 carry on working. If this machine's Docker socket is mounted, the user is given
  the socket's group so it can still read it (the app only ever reads).
- New optional `PUID` and `PGID` settings run it as a different user, such as your NAS user. If
  the user can't write to the data folder or use the Docker socket, the app runs as root as
  before and its log says why.

## [1.00] - 2026-11-24

### Added
- First release: a read-only web page with a card per machine showing each Docker container's
  state, memory in use, image, when the image was built (and pulled) and when the container was
  last updated, with totals across all machines.
- Settings on the page: add, test and remove machines, and make an SSH key in the app (or paste
  your own). It shows the line to add to each machine's `authorized_keys`, which limits the key
  to reading Docker. The key is stored encrypted in the data folder and never shown again.
- Machines through the local Docker socket (mounted read-only), over SSH with a key (running
  `docker system dial-stdio`, with an optional docker path for Synology), or through a read-only
  Docker socket proxy. Only GET requests are ever sent. `HOSTS` in `.env` gives the first list.
- Optional SSH host key pinning (`SSH_FINGERPRINTS`).
- Search, Running / Stopped / Problems filter, sortable columns and foldable machine cards.
- Refreshes itself every `REFRESH_SECONDS` (default 30); each machine is read once per refresh
  however many browsers are open.
- Sign-in with one username and password and a lockout after 10 wrong passwords in 15 minutes.
- Light and dark looks, Help, About and `GET /healthz`.
