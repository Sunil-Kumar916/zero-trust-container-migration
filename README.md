# zero-trust-container-migration
Production website migration from bare-metal to an isolated Docker container on a hardened Linux node (ek-web02) with Zero-Trust Cloudflare Tunnel ingress, TLP UPS battery management, and automated rclone cloud backups.

# Hardware charge thresholds to prevent battery swelling during 24/7 AC operation
# acting as a built-in UPS on Lenovo ThinkPad hardware
START_CHARGE_THRESH_BAT0=75
STOP_CHARGE_THRESH_BAT0=80
