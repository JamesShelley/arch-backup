#!/usr/bin/env bash
# Check updates and run full upgrade with Snapper snapshots
# Restore scripts are placed in ./restore/

set -euo pipefail

BOLD=$(tput bold)
RESET=$(tput sgr0)

repo_count=0
aur_count=0

# Check for updates
echo "==> Checking Arch repo updates..."
if ! command -v checkupdates >/dev/null; then
  echo "Error: 'checkupdates' not installed. Install with:"
  echo "  sudo pacman -S pacman-contrib"
  exit 1
fi

repo_updates=$(checkupdates || true)
if [[ -n "$repo_updates" ]]; then
  echo "$repo_updates"
  repo_count=$(echo "$repo_updates" | wc -l)
else
  echo "No repo updates available."
fi

if command -v yay >/dev/null; then
  echo
  echo "==> Checking AUR updates (yay)..."
  aur_updates=$(yay -Qua || true)
  if [[ -n "$aur_updates" ]]; then
    echo "$aur_updates"
    aur_count=$(echo "$aur_updates" | wc -l)
  else
    echo "No AUR updates available."
  fi
fi

# Show summary
echo
echo "${BOLD}Summary:${RESET} $repo_count repo updates, $aur_count AUR updates"

# Prompt for full upgrade
if ((repo_count > 0 || aur_count > 0)); then
  echo "${BOLD}A full upgrade is available.${RESET}"

  read -rp "Do you want to run a full system upgrade now? [y/N]: " answer
  case "$answer" in
  [Yy]*)
    TIMESTAMP=$(date +'%Y-%m-%d_%H-%M')
    echo "Creating Snapper snapshots before upgrade ($TIMESTAMP)..."

    # Snapshots
    sudo snapper -c root create --description "pre-update $TIMESTAMP"
    sudo snapper -c home create --description "pre-update $TIMESTAMP"

    # Create restore directory if it doesn't exist
    RESTORE_DIR="./restore"
    mkdir -p "$RESTORE_DIR"

    # Create restore script dynamically
    RESTORE_SCRIPT="$RESTORE_DIR/restore-snapshot-$TIMESTAMP.sh"
    cat <<EOF >"$RESTORE_SCRIPT"
#!/usr/bin/env bash
# Roll back Snapper snapshots created before upgrade

set -euo pipefail

echo "Rolling back root snapshot..."
sudo snapper -c root rollback \$(sudo snapper -c root list | grep "$TIMESTAMP" | awk '{print \$1}')
echo "Rolling back home snapshot..."
sudo snapper -c home rollback \$(sudo snapper -c home list | grep "$TIMESTAMP" | awk '{print \$1}')
echo "Rollback complete. Please reboot."
EOF

    chmod +x "$RESTORE_SCRIPT"
    echo "Created restore script: $RESTORE_SCRIPT"

    # Run upgrade
    echo "Running full upgrade..."
    sudo pacman -Syu
    if ((aur_count > 0)); then
      echo "Running AUR upgrade via yay..."
      yay -Syu
    fi
    ;;
  *)
    echo "Upgrade skipped."
    ;;
  esac
else
  echo "${BOLD}System is fully up to date.${RESET}"
fi
