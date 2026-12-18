resource "cloudflare_zero_trust_tunnel_cloudflared" "vps1" {
  account_id = var.account_id
  name       = "vps1"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "vps1" {
  account_id = var.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.vps1.id

  # Rules are matched top to bottom; the catch-all 404 must stay last.
  config = {
    ingress = concat(
      [
        {
          hostname = var.ssh_hostname
          service  = "ssh://localhost:22"
        },
        {
          hostname = var.dokploy_hostname
          service  = "http://localhost:3000"
        },
      ],
      # Dokploy apps go to Traefik, which picks the app by hostname.
      [
        for hostname in concat(var.public_app_hostnames, var.team_app_hostnames, var.admin_app_hostnames) : {
          hostname = hostname
          service  = "http://localhost:80"
        }
      ],
      [
        {
          service = "http_status:404"
        },
      ],
    )
  }
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "vps1" {
  account_id = var.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.vps1.id
}
