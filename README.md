version: '3.8'

networks:
  client-net:
    external: true

services:
  # Main Production Website Container
  academy-trial:
    image: nginx:alpine
    container_name: academy-trial
    restart: unless-stopped
    networks:
      - client-net
    volumes:
      - ./sites/academy-trial:/usr/share/nginx/html:ro
    # No exposed host ports (-p) - ingress exclusively handled via cloudflared

  # Client Demo Container
  karate-academy:
    image: nginx:alpine
    container_name: karate-academy
    restart: unless-stopped
    networks:
      - client-net
    volumes:
      - ./sites/karate-academy:/usr/share/nginx/html:ro

  # Cloudflare Zero Trust Tunnel Connector
  cloudflared:
    image: cloudflare/cloudflared:latest
    container_name: cloudflared
    restart: unless-stopped
    networks:
      - client-net
    command: tunnel --no-autoupdate run --token ${TUNNEL_TOKEN}
    environment:
      - TUNNEL_TOKEN=${CLOUDFLARE_TUNNEL_TOKEN}
