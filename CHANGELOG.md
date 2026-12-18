# Changelog

## [1.3.0] - 2026-12-18

### 🚀 Features

- *(terraform)* Admin-only apps and 7-day Access sessions

### 📚 Documentation

- *(readme)* Document admin apps, HTTPS behind Traefik and verify's Terraform dependency

## [1.2.0] - 2026-11-12

### 🚀 Features

- *(ansible)* Install Dokploy with Docker ports blocked from the internet
- *(terraform)* Route the Dokploy panel through the tunnel behind Access
- *(terraform)* Route Dokploy apps through the tunnel with team Access and HTTPS settings
- *(ansible)* Verify Docker ports are blocked when Dokploy is installed
- *(ansible)* Verify private hostnames require Cloudflare Access

### 📚 Documentation

- *(readme)* Add the Dokploy section

## [1.1.0] - 2026-11-03

### 🚀 Features

- *(ansible)* Add update playbook that upgrades all packages except cloudflared
- *(ansible)* Verify cloudflared is not left on hold

## [1.0.0] - 2026-10-30

### 📚 Documentation

- *(readme)* Accept host key and rerun site.yml after a new install

## [0.1.0] - 2026-10-29

### 🚀 Features

- *(ansible)* Add bootstrap and verify playbooks for SSH hardening
- *(terraform)* Add Cloudflare tunnel, DNS and Access for SSH
- *(ansible)* Add cloudflared tunnel playbook
- *(ansible)* Split inventory into bootstrap and tunnel, add site.yml
- *(ansible)* Verify through the tunnel, check cloudflared, sudo and root keys
- *(ansible)* Harden cloudflared service and auto-update it, ignore Terraform local files
- *(ansible)* Set admin password once, upgrade packages, extend verify
- *(ansible)* Close SSH on the public IP once the tunnel is connected

### 🐛 Bug Fixes

- *(ansible)* Restart cloudflared in the background, expose readiness on localhost
