#!/usr/bin/env bash
# Borg backup of /home and push to Proton Drive

set -euo pipefail

# Configuration
HOME_DIR="$HOME"                        # directory to backup
BORG_REPO="$HOME/borg_repos/home"       # local Borg repository
REMOTE="protondrive:/borg_backups/home" # Proton Drive remote via Rclone

TIMESTAMP=$(date +'%Y-%m-%d_%H-%M')
ARCHIVE_NAME="{hostname}-$TIMESTAMP"

# Create Borg backup
echo "Creating Borg backup: $ARCHIVE_NAME..."
borg create --verbose --progress "$BORG_REPO::$ARCHIVE_NAME" "$HOME_DIR"

# Push backup to Proton Drive
echo "Syncing Borg repo to Proton Drive..."
rclone copy "$BORG_REPO" "$REMOTE" --progress

echo "Backup complete!"
