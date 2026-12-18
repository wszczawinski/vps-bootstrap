resource "cloudflare_dns_record" "ssh" {
  zone_id = var.zone_id
  name    = var.ssh_hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.vps1.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

resource "cloudflare_dns_record" "dokploy" {
  zone_id = var.zone_id
  name    = var.dokploy_hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.vps1.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

# One record per app; the root domain works too (Cloudflare flattens a CNAME at the root).
resource "cloudflare_dns_record" "app" {
  for_each = toset(concat(var.public_app_hostnames, var.team_app_hostnames, var.admin_app_hostnames))

  # A private app must never go live without its Access app.
  depends_on = [
    cloudflare_zero_trust_access_application.team_app,
    cloudflare_zero_trust_access_application.admin_app,
  ]

  zone_id = var.zone_id
  name    = each.value
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.vps1.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}
