# zero-trust-container-migration
Production website migration from bare-metal to an isolated Docker container on a hardened Linux node (ek-web02) with Zero-Trust Cloudflare Tunnel ingress, TLP UPS battery management, and automated rclone cloud backups.


# Zero-Trust Container Migration & Automated Cloud Backup Architecture

[![Linux](https://img.shields.io/badge/OS-Ubuntu%20Server%2024.04-orange?logo=ubuntu)](https://ubuntu.com)
[![Docker](https://img.shields.io/badge/Container-Docker-blue?logo=docker)](https://www.docker.com)
[![Cloudflare](https://img.shields.io/badge/Security-Cloudflare%20Zero%20Trust-f38020?logo=cloudflare)](https://www.cloudflare.com)
[![Tailscale](https://img.shields.io/badge/VPN-Tailscale-9933FF?logo=tailscale)](https://tailscale.com)
[![rclone](https://img.shields.io/badge/Backup-rclone%20%26%20GDrive-4285F4?logo=googledrive)](https://rclone.org)

An end-to-end infrastructure project documenting the migration of live production web services from a legacy host-level server (`ek-web01`) to a security-hardened, containerized production server (`ek-web02`).

The deployment eliminates inbound public exposure using Cloudflare Zero Trust, isolates websites into NGINX containers inside an internal Docker network, uses custom hardware power management (TLP) as an internal UPS, and automates offsite cloud backups to Google Drive.

---

## 🏗️ System Architecture

![Architecture Blueprint](<img width="2688" height="1512" alt="Zero trust container migration" src="https://github.com/user-attachments/assets/8670ce66-ea41-4a8d-987e-d8a3689e53e4" />)

---

## 🎯 Project Objectives
1. **Seamless Migration**: Move production domains from legacy server (`ek-web01`) to `ek-web02` with zero downtime.
2. **Zero-Trust Network Ingress**: Close all inbound public ports (80/443). Rely strictly on Cloudflare Tunnel (`cloudflared`) to route traffic via outbound-only connections.
3. **Containerized Isolation**: Deploy lightweight `nginx:alpine` containers inside an isolated Docker bridge network (`client-net`) with read-only volume mounts.
4. **Hardware Hardening & UPS Longevity**: Configure Lenovo ThinkPad L440 laptop server with TLP battery thresholds (75%-80%) for 24/7 continuous AC operation acting as a built-in hardware UPS.
5. **Security Isolation**: Restrict SSH purely to a trusted management PC (`M710q`) over an encrypted Tailscale VPN mesh. Block physical Wi-Fi radios (`rfkill`).
6. **Offsite Cloud Backup**: Establish automatic, daily 02:00 AM backups of all site directories and server configurations to Google Drive using `rclone`.
7. **External Health Monitoring**: Monitor live HTTPS availability using UptimeRobot with Telegram alerting.

---

## 🛠️ Tech Stack & Tools
- **Host OS**: Ubuntu Server 24.04 LTS (Kernel 7.x / 6.x)
- **Containerization**: Docker Engine (Isolated `client-net` bridge network)
- **Web Server**: NGINX (`nginx:alpine`)
- **Ingress & Security**: Cloudflare Zero Trust Tunnels, UFW (Uncomplicated Firewall), Tailscale VPN
- **Hardware Management**: TLP (ThinkPad ACPI charge threshold manager)
- **Backup Automation**: `rclone` (Remote Google Drive sync), `cron`
- **Observability**: UptimeRobot (External HTTP probes & alerts)

---

## 📋 Step-by-Step Implementation

### Phase 1: OS Hardening & Power Configuration
- Installed Ubuntu Server 24.04 LTS on wired Ethernet (`enp0s25`).
- Disabled physical Wi-Fi radio via `rfkill` to eliminate wireless attack vectors:
  ```bash
  sudo rfkill block wifi
  sudo netplan set wifis=null
  sudo netplan apply
