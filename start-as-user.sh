#!/bin/sh
# Starts Container Dashboard Status as the ordinary user "node" (uid 1000) instead of root.
#
# The container starts as root only to make the data folder (DATA_DIR) belong to that user, as
# version 1.00 ran as root and the files it wrote belong to root. Only the data folder is changed.
# If this machine's Docker socket is mounted, the user is also given the socket's group, so it can
# read it (the app only ever reads). Then it drops to the user and starts the app.
#
# PUID and PGID (in .env) run it as a different user and group instead, such as your NAS user.
# If that user can't write to the data folder or use the Docker socket, the app runs as root as
# it did before, and the log says why.
set -e

# Started as a user already (docker run --user, or user: in docker-compose.yml): just start.
if [ "$(id -u)" != "0" ]; then exec "$@"; fi

uid="${PUID:-1000}"
gid="${PGID:-1000}"
data="${DATA_DIR:-/data}"
sock=/var/run/docker.sock

# The socket's group, if it is mounted (on Docker Desktop that is group 0, root's group).
groups="--clear-groups"
if [ -S "$sock" ]; then groups="--groups=$(stat -c %g "$sock")"; fi

as_user() { setpriv --reuid="$uid" --regid="$gid" $groups "$@"; }
why_root() { echo "Running as root: user $uid $1. Set PUID and PGID to a user that can, to run as a normal user." >&2; }

mkdir -p "$data"
find "$data" \( ! -user "$uid" -o ! -group "$gid" \) -exec chown -h "$uid:$gid" {} + 2>/dev/null || true

if ! as_user sh -c ': > "$1/.write-test" && rm -f "$1/.write-test"' sh "$data" 2>/dev/null; then
  why_root "can't write to $data"
  exec "$@"
fi
if [ -S "$sock" ] && ! as_user test -r "$sock" -a -w "$sock"; then
  why_root "can't use $sock"
  exec "$@"
fi

if [ "$uid" = "1000" ]; then HOME=/home/node; else HOME=/tmp; fi
export HOME
exec setpriv --reuid="$uid" --regid="$gid" $groups "$@"
