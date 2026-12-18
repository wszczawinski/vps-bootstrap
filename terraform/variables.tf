variable "account_id" {
  description = "Cloudflare account ID"
  type        = string
}

variable "zone_id" {
  description = "Zone ID of the domain"
  type        = string
}

variable "ssh_hostname" {
  description = "Public hostname for SSH, one level deep, e.g. ssh-vps1.example.com"
  type        = string
}

variable "dokploy_hostname" {
  description = "Public hostname for the Dokploy panel, one level deep, e.g. dokploy.example.com"
  type        = string
}

variable "public_app_hostnames" {
  description = "Dokploy app hostnames open to everyone, e.g. [\"example.com\", \"api.example.com\"]"
  type        = list(string)
  default     = []
}

variable "team_app_hostnames" {
  description = "Dokploy app hostnames behind Access for the admin and team_emails"
  type        = list(string)
  default     = []
}

variable "admin_app_hostnames" {
  description = "Dokploy app hostnames behind Access for the admin only, e.g. [\"db.example.com\"]"
  type        = list(string)
  default     = []
}

variable "team_emails" {
  description = "Emails allowed through Access to the team apps"
  type        = list(string)
  default     = []
}

variable "admin_email" {
  description = "Admin email allowed through Cloudflare Access to everything"
  type        = string
}
