output "tunnel_token" {
  description = "Token cloudflared uses to run the vps1 tunnel"
  value       = data.cloudflare_zero_trust_tunnel_cloudflared_token.vps1.token
  sensitive   = true
}

output "access_hostnames" {
  description = "Hostnames that must require Cloudflare Access"
  value       = concat([var.ssh_hostname, var.dokploy_hostname], var.team_app_hostnames, var.admin_app_hostnames)
}
