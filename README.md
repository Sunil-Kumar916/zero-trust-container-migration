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

![Architecture Blueprint]<img width="2688" height="1512" alt="Zero trust container migration" src="https://github.com/user-attachments/assets/8670ce66-ea41-4a8d-987e-d8a3689e53e4" />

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

  Configured systemd-logind to prevent lid-close suspend during continuous headless operation:

**Bash**
  sudo sed -i 's/#HandleLidSwitch=suspend/HandleLidSwitch=ignore/' /etc/systemd/logind.conf
  sudo systemctl restart systemd-logind

  Installed TLP to protect battery cell longevity while acting as an uninterrupted power supply (UPS):

**Bash**
  sudo apt install -y tlp
  printf "START_CHARGE_THRESH_BAT0=75\nSTOP_CHARGE_THRESH_BAT0=80\n" | sudo tee /etc/tlp.d/01-battery.conf
  sudo systemctl enable --now tlp
  sudo tlp setcharge

### Phase 2: Network Hardening & Tailscale VPN

  Restricted SSH exclusively to authenticated Tailscale VPN nodes (M710q Management PC) and blocked broad port 22 access:

**Bash**

  sudo ufw default deny incoming
  sudo ufw allow in on tailscale0 from 100.x.x.x to any port 22 proto tcp
  sudo ufw enable

### Phase 3: Isolated Container Networking & Deployment

  Created an internal isolated Docker network:

**Bash**

  docker network create client-net

  Deployed website containers with read-only volume mounts and no published host ports (-p omitted):

**Bash**

  docker run -d \
    --name academy-trial \
    --restart unless-stopped \
    --network client-net \
    -v /home/webadmin01/sites/academy-trial:/usr/share/nginx/html:ro \
    nginx:alpine

  Deployed the Cloudflare Tunnel connector on the same network:

**Bash**

  docker run -d \
    --name cloudflared \
    --restart unless-stopped \
    --network client-net \
    cloudflare/cloudflared:latest tunnel --no-autoupdate run --token <TUNNEL_TOKEN>

### Phase 4: Traffic Cutover & Zero-Trust Routing

  Configured routes in Cloudflare Zero Trust Dashboard:

  ekanshashootingacademy.in ➔ http://academy-trial:80

  www.ekanshashootingacademy.in ➔ http://academy-trial:80

  karate.ekanshashootingacademy.in ➔ http://karate-academy:80

  Removed legacy DNS A records pointing to ek-web01.

  Verified live delivery over HTTPS, then safely powered down legacy server ek-web01.

### Phase 5: Offsite Cloud Backup Automation

  Configured rclone on ek-web02 using a dedicated Google Cloud OAuth Client ID (bypassing public API rate limits) linked to     sunil.sysadmin@gmail.com:

**Bash**
  
  rclone config
  # Created remote: gdrive with personal OAuth Client ID & Secret
  Automated backups via shell script and crontab scheduled daily at 02:00 AM:

**Bash**
  0 2 * * * /home/webadmin01/backup-to-gdrive.sh >> /home/webadmin01/backup.log 2>&1

**🔒 Security & Privacy Practices**
  No Inbound Web Ports: UFW blocks ports 80/443. All traffic enters encrypted via Cloudflare's outbound-only tunnel.

  Tailscale Access Only: SSH is exclusively open to private Tailscale VPN IP addresses.

  Immutable Container Roots: Web files are mounted strictly as read-only (:ro).

  Data Isolation: Backups stored on a dedicated cloud drive completely outside the local Active Directory domain.
