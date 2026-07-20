### bigip_ltm_profile_ftp — 1:1 mapped to the live F5Networks/bigip v1.28.0 provider schema
### (cross-checked against the live provider schema via `terraform providers schema -json`).
### This resource has no nested/repeating blocks, so each provider argument is a discrete
### top-level variable rather than a wrapping object() — there is nothing to nest.

variable "name" {
 type = string
 nullable = false
 description = <<-DESC
 (Required) Full path name of the FTP profile, e.g. "/Common/my-ftp-profile". BIG-IP LTM
 objects are identified by full path (partition + name) — this is the practical primary key
 that sibling modules (e.g. terraform-bigip-ltm-virtual-server) reference by full path, not a
 numeric id.
 DESC
}

variable "partition" {
 type = string
 default = null
 description = <<-DESC
 (Optional) Administrative partition this profile resides in. The provider computes this from
 the full path embedded in `name` when omitted — do not set an implicit default here (per
 this module suite's partition-scope convention, a module must never invent a hidden default partition);
 set this explicitly only when you need to declare it independently of the `name` full path.
 DESC
}

variable "defaults_from" {
 type = string
 default = null
 description = <<-DESC
 (Optional) Full-path name of the parent FTP profile to inherit settings/values from (commonly
 "/Common/ftp"). Optional and provider-computed when omitted — the live schema marks this
 `optional + computed`, so BIG-IP itself supplies a value if none is given; no literal default
 is documented, so this module does not force one.
 DESC
}

variable "description" {
 type = string
 default = null
 description = "(Optional) User-defined description for the FTP profile. No provider default."
}

variable "port" {
 type = number
 nullable = false
 default = 20
 description = <<-DESC
 (Optional) Data-channel port used for this FTP profile. Documented provider default is the
 "ftp-data" well-known service (port 20); this module keeps that provider default explicit
 rather than leaving it to the API.
 DESC
}

variable "ftps_mode" {
 type = string
 nullable = false
 default = "disallow"
 description = <<-DESC
 (Optional, BIG-IP 14.x-16.x) Whether to Disallow, Allow, or Require FTPS mode. Closed set per
 the provider's own documented enum (K08859735). Documented default is "disallow" — this
 module keeps the provider's secure-by-default choice (FTPS not required/negotiated unless the
 caller opts in).
 DESC

 validation {
 condition = contains(["disallow", "allow", "require"], var.ftps_mode)
 error_message = "ftps_mode must be one of: \"disallow\", \"allow\", \"require\"."
 }
}

variable "enforce_tlssession_reuse" {
 type = string
 nullable = false
 default = "disabled"
 description = <<-DESC
 (Optional, BIG-IP 14.x-16.x) When "enabled", the system enforces the data connection to reuse
 a TLS session. Documented default is "disabled" (unchecked); this module keeps the provider
 default.
 DESC

 validation {
 condition = contains(["enabled", "disabled"], var.enforce_tlssession_reuse)
 error_message = "enforce_tlssession_reuse must be either \"enabled\" or \"disabled\"."
 }
}

variable "allow_active_mode" {
 type = string
 nullable = false
 default = "enabled"
 description = <<-DESC
 (Optional, BIG-IP 14.x-16.x) When "enabled", the system allows FTP Active Transfer mode.
 Documented default is "enabled"; this module keeps the provider default.
 DESC

 validation {
 condition = contains(["enabled", "disabled"], var.allow_active_mode)
 error_message = "allow_active_mode must be either \"enabled\" or \"disabled\"."
 }
}

variable "allow_ftps" {
 type = string
 nullable = false
 default = "disabled"
 description = <<-DESC
 (Optional, BIG-IP 12.x-13.x) Allow explicit FTPS negotiation for SSL/TLS. Documented default
 is "disabled" (K13044205); this module keeps the provider's secure-by-default choice.
 DESC

 validation {
 condition = contains(["enabled", "disabled"], var.allow_ftps)
 error_message = "allow_ftps must be either \"enabled\" or \"disabled\"."
 }
}

variable "translate_extended" {
 type = string
 nullable = false
 default = "enabled"
 description = <<-DESC
 (Optional, BIG-IP 12.x-13.x) Ensures IPv4/IPv6 client-server compatibility for FTP by
 translating RFC 2428 extended requests (EPSV/EPRT) to PASV/PORT. Documented default is
 "enabled" (K13044205); this module keeps the provider default.
 DESC

 validation {
 condition = contains(["enabled", "disabled"], var.translate_extended)
 error_message = "translate_extended must be either \"enabled\" or \"disabled\"."
 }
}

variable "security" {
 type = string
 nullable = false
 default = "disabled"
 description = <<-DESC
 (Optional) When "enabled", the system inspects FTP traffic for security vulnerabilities using
 an FTP security profile. Only available on systems licensed for BIG-IP ASM. Documented default
 is "disabled" — this module keeps the provider default rather than assuming ASM licensing is
 present on the target device.
 DESC

 validation {
 condition = contains(["enabled", "disabled"], var.security)
 error_message = "security must be either \"enabled\" or \"disabled\"."
 }
}

variable "log_profile" {
 type = string
 default = null
 description = <<-DESC
 (Optional) Full-path name of the ALG log profile that controls logging for this FTP profile.
 Live schema marks this `optional + computed`; no literal default documented, so this module
 leaves it null and lets BIG-IP supply its own default when omitted.
 DESC
}

variable "log_publisher" {
 type = string
 default = null
 description = <<-DESC
 (Optional) Full-path name of the log publisher that handles event logging for this profile.
 Live schema marks this `optional + computed`; no literal default documented, so this module
 leaves it null and lets BIG-IP supply its own default when omitted.
 DESC
}

variable "inherit_parent_profile" {
 type = string
 default = null
 description = <<-DESC
 (Optional) When "enabled", the FTP data channel inherits the TCP profile used by the control
 channel; when "disabled", the data channel uses FastL4 only. The provider docs do not state a
 literal default for this field (unlike allow_active_mode/ftps_mode/etc.) — left null here so
 BIG-IP's own TMOS default applies; verify the effective value against the target device if the
 distinction matters for your deployment.
 DESC

 validation {
 condition = var.inherit_parent_profile == null || contains(["enabled", "disabled"], var.inherit_parent_profile)
 error_message = "inherit_parent_profile must be either \"enabled\" or \"disabled\" when set."
 }
}

variable "inherit_vlan_list" {
 type = string
 default = null
 description = <<-DESC
 (Optional) Present in the live provider schema ("inherent vlan list") but not documented in
 the public Argument Reference for this resource — cross-checked only via
 `terraform providers schema -json`, not the provider's rendered docs. Left null (no forced
 default and no enum validation) because its accepted value set is not verifiable from
 available sources; confirm the intended semantics against the target BIG-IP/provider release
 notes before relying on a non-null value here.
 DESC
}

variable "app_service" {
 type = string
 default = null
 description = "(Optional) Full-path name of the application service this profile belongs to. No documented provider default."
}
