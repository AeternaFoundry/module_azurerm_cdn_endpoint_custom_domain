variable "cdn_endpoint_custom_domains" {
  description = <<EOT
Map of cdn_endpoint_custom_domains, attributes below
Required:
    - cdn_endpoint_id
    - host_name
    - name
Optional:
    - cdn_managed_https (block):
        - certificate_type (required)
        - protocol_type (required)
        - tls_version (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - user_managed_https (block):
        - key_vault_secret_id (required)
        - tls_version (optional)
EOT

  type = map(object({
    cdn_endpoint_id = string
    host_name       = string
    name            = string
    cdn_managed_https = optional(object({
      certificate_type = string
      protocol_type    = string
      tls_version      = optional(string)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    user_managed_https = optional(object({
      key_vault_secret_id = string
      tls_version         = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cdn_endpoint_custom_domains : (
        can(regex("^[a-zA-Z0-9]+(-*[a-zA-Z0-9])*$", v.name))
      )
    ])
    error_message = "must match ^[a-zA-Z0-9]+(-*[a-zA-Z0-9])*$"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_endpoint_custom_domains : (
        length(v.host_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_endpoint_custom_domains : (
        v.cdn_managed_https == null || (contains(["Dedicated", "Shared"], v.cdn_managed_https.certificate_type))
      )
    ])
    error_message = "must be one of: \"Dedicated\", \"Shared\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_endpoint_custom_domains : (
        v.cdn_managed_https == null || (contains(["IPBased", "ServerNameIndication"], v.cdn_managed_https.protocol_type))
      )
    ])
    error_message = "must be one of: \"IPBased\", \"ServerNameIndication\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_endpoint_custom_domains : (
        v.cdn_managed_https == null || (v.cdn_managed_https.tls_version == null || (contains(["TLS12"], v.cdn_managed_https.tls_version)))
      )
    ])
    error_message = "must be one of: \"TLS12\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_endpoint_custom_domains : (
        v.user_managed_https == null || (v.user_managed_https.tls_version == null || (contains(["TLS12"], v.user_managed_https.tls_version)))
      )
    ])
    error_message = "must be one of: \"TLS12\""
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

