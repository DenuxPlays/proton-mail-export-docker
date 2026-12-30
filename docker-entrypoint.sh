#!/bin/sh
set -eu

case "$UID" in
    ""|*[!0-9]*)
        echo "UID must be a non-zero integer" >&2
        exit 1
        ;;
esac

case "$GID" in
    ""|*[!0-9]*)
        echo "GID must be a non-zero integer" >&2
        exit 1
        ;;
esac

if [ "$UID" -eq 0 ] || [ "$GID" -eq 0 ]; then
    echo "UID and GID must be non-zero" >&2
    exit 1
fi

mkdir -p /data "$HOME" /usr/local/bin/logs
chown "$UID:$GID" /data "$HOME" /usr/local/bin/logs

case "${1:-}" in
    ""|-*)
        set -- /usr/local/bin/proton-mail-export-cli "$@"
        ;;
esac

exec gosu "$UID:$GID" "$@"
