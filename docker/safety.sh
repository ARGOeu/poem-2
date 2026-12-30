#!/bin/bash

set -euo pipefail

if [[ -n "${1:-}" ]]; then
    project_dir="$1"
else
    script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
    project_dir="$(dirname -- "$script_dir")"
    if [[ ! -r "$project_dir/poetry.lock" ]]; then
        # Docker Compose mounts the script beside the POEM checkout.
        project_dir="$script_dir/poem-source"
    fi
fi
lockfile="$project_dir/poetry.lock"

if [[ ! -r "$lockfile" ]]; then
    printf 'Cannot read %s\nUsage: %s [project-directory]\n' "$lockfile" "$0" >&2
    exit 2
fi

if command -v osv-scanner >/dev/null; then
    exec osv-scanner scan source --lockfile="$lockfile"
fi

scanner="$HOME/.local/bin/osv-scanner"
if [[ ! -x "$scanner" ]]; then
    mkdir -p -- "${scanner%/*}"
    download="$(mktemp "${scanner}.XXXXXX")"
    trap 'rm -f -- "$download"' EXIT

    printf 'Downloading the latest OSV-Scanner release from GitHub to install at %s...\n' "$scanner" >&2
    if ! wget --timeout=30 --tries=2 -q -O "$download" \
        https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_linux_amd64; then
        printf 'Could not download the latest OSV-Scanner release from GitHub.\n' >&2
        exit 2
    fi
    chmod 0700 "$download"
    mv -fT -- "$download" "$scanner"
fi

exec "$scanner" scan source --lockfile="$lockfile"
