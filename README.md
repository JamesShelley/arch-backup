# Arch Linux Backup & Safe Update Setup

Scripts for managing system updates and backups with local snapshots and offsite encrypted backups.

## Overview

The setup uses three components:

1. **Snapper** - manages Btrfs snapshots of system (/) and home (/home) directories
2. **Borg** - creates encrypted, deduplicated backups of /home
3. **Rclone** - syncs Borg backups to Proton Drive for offsite storage

Safe update workflow ensures updates are performed only after snapshots are created.

## Snapper (Btrfs Snapshots)

Install:
```bash
sudo pacman -S snapper snap-pac
sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
```

Configure snapshots:
```bash
sudo snapper -c root create-config /
sudo snapper -c home create-config /home
```

Snapshots allow restoring system or home state if updates break something.

## Update Script

`update.sh`

- Checks for available Arch repo and AUR updates
- Prompts to run a full upgrade (no partial upgrades)
- If confirmed, automatically:
  - Creates Snapper snapshots of root and home
  - Runs `sudo pacman -Syu` to update the system
  - Optionally generates a restore script for the snapshots

## Snapshot Script

`snapshot.sh`

- Creates Snapper snapshots manually for root and home
- Can be run independently of updates

## Home Backup with Borg & Proton Drive

Setup:
```bash
sudo pacman -S borg rclone
mkdir -p ~/borg_repos/home
borg init --encryption=repokey ~/borg_repos/home
rclone config # configure Proton Drive remote
```

`backup-home.sh`

- Creates a timestamped Borg archive of /home
- Pushes the backup repository to Proton Drive via Rclone
- Deduplicates files and encrypts them automatically

## Monitoring Backups

`borg-check.sh`

- Lists all Borg snapshots
- Shows total disk usage of the repository
- Simple way to see which backups exist and their size

## Restore Home Script

`restore-home.sh`

Safe, interactive way to restore Borg home backups. Prevents accidental overwrite of live home directory.

Features:

1. Source selection - choose local Borg repository or pull from Proton Drive
2. Snapshot selection - lists available snapshots, defaults to latest
3. Safe restore path - restores to ~/restore_home by default
4. Multiple confirmations - requires explicit CONFIRM to restore to live home
5. Progress feedback - clear messages during download and restore

Workflow:

1. Run `./restore-home.sh`
2. Choose repository source (1=local, 2=Proton Drive)
3. Select snapshot to restore (Enter for latest)
4. Confirm restore location (default: ~/restore_home)
5. Type CONFIRM if restoring to live home directory
6. Final confirmation before restore proceeds

Safety notes:

- Always restore to temporary folder (~/restore_home) first
- Borg restores are deduplicated and encrypted
- Copy individual files back to home directory as needed

## Notes

- Borg backups are encrypted and deduplicated
- Snapper snapshots protect system and home on local Btrfs volume
- Proton Drive provides offsite protection for /home
- Update workflow ensures safe restore if anything breaks

## Example Workflow

1. Check for updates:
```bash
./update.sh
```

2. Confirm full upgrade:
- Snapper snapshots are created automatically
- System updates are applied safely

3. Backup home directory:
```bash
./backup-home.sh
```

4. Monitor backups:
```bash
./borg-check.sh
```

## Optional Enhancements

- Schedule backup-home.sh via cron or systemd for automated backups
- Schedule borg prune to control old backups
- Integrate snapshot and backup monitoring into update workflow
