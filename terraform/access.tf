resource "cloudflare_zero_trust_access_policy" "admin_only" {
  account_id       = var.account_id
  name             = "Admin only"
  decision         = "allow"
  session_duration = "168h"

  include = [
    { email = { email = var.admin_email } },
  ]
}

resource "cloudflare_zero_trust_access_policy" "team" {
  count = length(var.team_emails) > 0 ? 1 : 0

  account_id       = var.account_id
  name             = "Team"
  decision         = "allow"
  session_duration = "168h"

  include = [
    for email in var.team_emails : { email = { email = email } }
  ]
}

resource "cloudflare_zero_trust_access_application" "ssh" {
  account_id       = var.account_id
  name             = "SSH vps1"
  type             = "self_hosted"
  domain           = var.ssh_hostname
  session_duration = "24h"

  destinations = [
    { type = "public", uri = var.ssh_hostname },
  ]

  policies = [
    { id = cloudflare_zero_trust_access_policy.admin_only.id, precedence = 1 },
  ]
}

# One Access app per team hostname. The admin always gets in, even if not in team_emails.
resource "cloudflare_zero_trust_access_application" "team_app" {
  for_each = toset(var.team_app_hostnames)

  account_id       = var.account_id
  name             = "Team ${each.value}"
  type             = "self_hosted"
  domain           = each.value
  session_duration = "24h"

  destinations = [
    { type = "public", uri = each.value },
  ]

  policies = concat(
    [{ id = cloudflare_zero_trust_access_policy.admin_only.id, precedence = 1 }],
    [for policy in cloudflare_zero_trust_access_policy.team : { id = policy.id, precedence = 2 }],
  )
}

resource "cloudflare_zero_trust_access_application" "admin_app" {
  for_each = toset(var.admin_app_hostnames)

  account_id       = var.account_id
  name             = "Admin ${each.value}"
  type             = "self_hosted"
  domain           = each.value
  session_duration = "24h"

  destinations = [
    { type = "public", uri = each.value },
  ]

  policies = [
    { id = cloudflare_zero_trust_access_policy.admin_only.id, precedence = 1 },
  ]
}

resource "cloudflare_zero_trust_access_application" "dokploy" {
  account_id       = var.account_id
  name             = "Dokploy vps1"
  type             = "self_hosted"
  domain           = var.dokploy_hostname
  session_duration = "24h"

  destinations = [
    { type = "public", uri = var.dokploy_hostname },
  ]

  policies = [
    { id = cloudflare_zero_trust_access_policy.admin_only.id, precedence = 1 },
  ]
}
