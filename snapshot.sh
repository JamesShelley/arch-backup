#!/usr/bin/env bash
# Create Snapper snapshots for root and home

set -euo pipefail

TIMESTAMP=$(date +'%Y-%m-%d_%H-%M')
echo "Creating Snapper snapshots at $TIMESTAMP..."

# Root snapshot
sudo snapper -c root create --description "manual $TIMESTAMP"

# Home snapshot
sudo snapper -c home create --description "manual $TIMESTAMP"

echo "Snapshots created successfully."
