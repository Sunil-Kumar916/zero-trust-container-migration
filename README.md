# zero-trust-container-migration
Production website migration from bare-metal to an isolated Docker container on a hardened Linux node (ek-web02) with Zero-Trust Cloudflare Tunnel ingress, TLP UPS battery management, and automated rclone cloud backups.


# Run automated Google Drive backup script every night at 2:00 AM
0 2 * * * /home/webadmin01/backup-to-gdrive.sh >> /home/webadmin01/backup.log 2>&1
