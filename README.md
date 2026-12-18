# vps-bootstrap

VPS setup with a Cloudflare Tunnel.

Ansible hardens a fresh Ubuntu 24.04 server and Terraform creates the tunnel, so SSH works only through Cloudflare: admin user with a hardware SSH key, no root or password login, no open inbound ports. No secrets in the repo; real values live in git-ignored `*.local` files.

## Prerequisites

- Ansible with `passlib` (Homebrew's `ansible` includes it), OpenSSH 8.2+
- Terraform, `cloudflared`
- FIDO2 hardware key (e.g. YubiKey)
- Fresh Ubuntu 24.04 VPS with root password login
- Domain on Cloudflare with Zero Trust enabled

## New VPS

### 1. Local files (once)

From the repo root:

```bash
ansible-galaxy collection install -r ansible/requirements.yml
ssh-keygen -t ed25519-sk -f ~/.ssh/id_ed25519_sk_vps    # hardware-backed key
cp authorized_keys.local.example authorized_keys.local  # add your .pub keys
cp ansible/inventory/bootstrap.local.yml.example ansible/inventory/bootstrap.local.yml  # server IP, as root
cp ansible/inventory/hosts.local.yml.example ansible/inventory/hosts.local.yml          # tunnel hostname, as admin
```

### 2. Cloudflare (once per server)

API token permissions: Account → Cloudflare Tunnel Edit, Account → Access: Apps and Policies Edit, Zone → DNS Edit, Zone → Zone Settings Edit.

From `terraform/`:

```bash
cp terraform.tfvars.example terraform.tfvars    # fill in
touch cloudflare.local.env && chmod 600 cloudflare.local.env
# add one line with an editor: CLOUDFLARE_API_TOKEN=<token>
set -a; source cloudflare.local.env; set +a
terraform init && terraform apply               # tunnel, DNS records, Access apps
```

`terraform destroy` leaves the zone settings (Always Use HTTPS, minimum TLS 1.2) as they are; change them in the dashboard.

### 3. Server

From `ansible/`:

```bash
ssh-copy-id -i ~/.ssh/id_ed25519_sk_vps.pub root@<ip>                 # last use of the root password
ansible -i inventory/bootstrap.local.yml all -m ping
ansible-playbook -i inventory/bootstrap.local.yml playbooks/site.yml  # asks the admin password twice
ssh -o ProxyCommand="cloudflared access ssh --hostname %h" \
    -i ~/.ssh/id_ed25519_sk_vps -o IdentitiesOnly=yes <admin>@<ssh_hostname>  # accept host key, then exit
ansible-playbook playbooks/site.yml -K                                # through the tunnel, expect changed=0
```

`site.yml` installs the tunnel, upgrades packages (can take minutes with no output), hardens SSH, then closes SSH on the IP. After this, SSH works only through the tunnel. Ansible cannot accept a new host key, so the manual `ssh` above does it once.

### 4. Verify

From `ansible/`:

```bash
ansible-playbook playbooks/verify.yml -K
```

If it warns that a reboot is required: `sudo reboot` through the tunnel, then run it again. It reads the hostnames to check from `terraform output`, so run it where the Terraform state is, like `site.yml`.

## Later runs

From `ansible/`, through the tunnel:

```bash
ansible-playbook playbooks/site.yml -K
ansible-playbook playbooks/update.yml -K
ansible-playbook playbooks/verify.yml -K
```

Touch the security key when it blinks. unattended-upgrades installs security and cloudflared updates.

## Dokploy (optional)

Adds the Dokploy panel on `dokploy_hostname`, behind Access for the admin only. Apps go through the tunnel to Traefik on `localhost:80`. Docker ports (80, 443, 3000) are blocked from the internet.

### Cloudflare

Set `dokploy_hostname`, `public_app_hostnames`, `team_app_hostnames`, `admin_app_hostnames` and `team_emails` in `terraform.tfvars`, then from `terraform/`:

```bash
set -a; source cloudflare.local.env; set +a
terraform apply
```

Team apps allow the admin and `team_emails`; admin apps allow only the admin. Each new app hostname needs another apply.

### Server

From `ansible/`, through the tunnel:

```bash
ansible-playbook playbooks/dokploy.yml -K  # takes a few minutes
ansible-playbook playbooks/verify.yml -K   # now also checks Docker ports
```

### Apps

In Dokploy, set each app's domain to the same hostname as in `terraform.tfvars`, the container port to the one the app listens on, and HTTPS off (Cloudflare handles HTTPS).

- Do not use "External Port" for databases; reach them from the Dokploy terminal or from app containers.
- The install script resets Swarm if run again, so the playbook runs it only once.
- Error 1043 for a few minutes after creating an Access app is normal.
- Apps see `http`, not `https` (Traefik replaces `X-Forwarded-Proto`). If an app warns or builds `http` links, set its public URL explicitly (e.g. `PMA_ABSOLUTE_URI` for phpMyAdmin).
- `update.yml` can upgrade `containerd.io`, which restarts all containers. Run it at a quiet time.

## Reinstall

Terraform is not needed. Forget the old host keys, then repeat steps 3 and 4:

```bash
ssh-keygen -R <ip>
ssh-keygen -R <ssh_hostname>
```

## Locked out

Log in through the provider's rescue console as root and run `ufw allow OpenSSH`.
