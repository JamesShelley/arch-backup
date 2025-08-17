#!/usr/bin/env bash
# Safely restore Borg home backups

set -euo pipefail

LOCAL_REPO="$HOME/borg_repos/home"
RESTORE_DIR_DEFAULT="$HOME/restore_home"

echo "==== Borg Home Restore ===="
echo "Choose repository source:"
echo "1) Local Borg repo ($LOCAL_REPO)"
echo "2) Pull from Proton Drive"
read -rp "Enter choice [1/2]: " REPO_CHOICE

if [[ "$REPO_CHOICE" == "2" ]]; then
  read -rp "Enter Proton Drive remote path (e.g., protondrive:/borg_backups/home): " REMOTE_PATH
  echo "Syncing Borg repository from Proton Drive..."
  mkdir -p "$LOCAL_REPO"
  rclone copy -P "$REMOTE_PATH" "$LOCAL_REPO"
  echo "Sync complete."
fi

# List snapshots
echo "Available snapshots:"
borg list "$LOCAL_REPO"

# Ask which snapshot to restore
read -rp "Enter snapshot name to restore (leave blank for latest): " SNAP_NAME
if [[ -z "$SNAP_NAME" ]]; then
  SNAP_NAME=$(borg list --short "$LOCAL_REPO" | tail -n1)
  echo "Using latest snapshot: $SNAP_NAME"
fi

# Ask where to restore
echo "Default restore location: $RESTORE_DIR_DEFAULT"
read -rp "Restore to default location? [Y/n]: " USE_DEFAULT
if [[ "$USE_DEFAULT" =~ ^[Nn]$ ]]; then
  read -rp "Enter full path to restore location: " RESTORE_DIR
else
  RESTORE_DIR="$RESTORE_DIR_DEFAULT"
fi

# Safety check if restoring to real home
if [[ "$RESTORE_DIR" == "$HOME" ]]; then
  echo "WARNING: You are about to restore directly to your home directory!"
  read -rp "Type 'CONFIRM' to continue: " CONFIRM
  if [[ "$CONFIRM" != "CONFIRM" ]]; then
    echo "Aborted restore."
    exit 1
  fi
fi

# Make sure restore folder exists
mkdir -p "$RESTORE_DIR"

# Confirm before proceeding
echo "Ready to restore snapshot '$SNAP_NAME' to '$RESTORE_DIR'."
read -rp "Proceed? [y/N]: " FINAL_CONFIRM
if [[ ! "$FINAL_CONFIRM" =~ ^[Yy]$ ]]; then
  echo "Restore cancelled."
  exit 0
fi

# Run the restore
echo "Restoring snapshot..."
borg extract --destination "$RESTORE_DIR" "$LOCAL_REPO::$SNAP_NAME"

echo "Restore complete. Files are in $RESTORE_DIR."
