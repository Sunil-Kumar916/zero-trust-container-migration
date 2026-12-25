#!/bin/bash
# ==============================================================================
# Automated Google Drive Backup Script
# Purpose: Sync production sites and system configs to remote cloud storage
# Run schedule: Daily via cron at 02:00 AM
# ==============================================================================
set -euo pipefail

# Configurations
BACKUP_REMOTE="gdrive:ek-web02-backups"
LOG_FILE="$HOME/backup.log"
DATE_STAMP=$(date '+%Y-%m-%d %H:%M:%S')

echo "=== Backup Started: $DATE_STAMP ===" >> "$LOG_FILE"

# Backup Website Directories
if [ -d "$HOME/sites" ]; then
    echo "[+] Syncing website assets..." >> "$LOG_FILE"
    rclone sync "$HOME/sites" "$BACKUP_REMOTE/sites" --fast-list --transfers 4
else
    echo "[!] Warning: $HOME/sites directory not found." >> "$LOG_FILE"
fi

# Backup Configuration Files
echo "[+] Copying critical system configurations..." >> "$LOG_FILE"
if [ -f "/etc/tlp.d/01-battery.conf" ]; then
    rclone copy /etc/tlp.d/01-battery.conf "$BACKUP_REMOTE/configs/"
fi
if [ -f "/etc/docker/daemon.json" ]; then
    rclone copy /etc/docker/daemon.json "$BACKUP_REMOTE/configs/"
fi

echo "=== Backup Finished: $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$LOG_FILE"
echo "----------------------------------------" >> "$LOG_FILE"
