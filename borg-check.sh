#!/usr/bin/env bash
# List Borg snapshots and total repo size

set -euo pipefail

BORG_REPO="$HOME/borg_repos/home"

# Ensure Borg repo exists
if [[ ! -d "$BORG_REPO" ]]; then
  echo "Borg repository not found at $BORG_REPO"
  exit 1
fi

echo "Listing snapshots for $BORG_REPO:"
echo "-----------------------------------------------"

# List all snapshots by name
borg list "$BORG_REPO"

echo
echo "Total repository size on disk:"
du -sh "$BORG_REPO"
