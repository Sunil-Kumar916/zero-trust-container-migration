No Inbound Web Ports: UFW blocks ports 80/443. All traffic enters encrypted via Cloudflare's outbound-only tunnel.

Tailscale Access Only: SSH is exclusively open to private Tailscale VPN IP addresses.

Immutable Container Roots: Web files are mounted strictly as read-only (:ro).

Data Isolation: Backups stored on a dedicated cloud drive completely outside the local Active Directory domain.




<img width="2688" height="1512" alt="Zero trust container migration" src="https://github.com/user-attachments/assets/9d26339d-d08e-4d2d-aed0-52ede3d49235" />
