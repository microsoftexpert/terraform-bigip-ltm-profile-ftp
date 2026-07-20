output "name" {
 value = bigip_ltm_profile_ftp.this.name
 description = <<-DESC
 Full-path name of the FTP profile (e.g. "/Common/my-ftp-profile") — BIG-IP's practical
 cross-reference key. Consumed by full-path name from sibling modules such as
 terraform-bigip-ltm-virtual-server.
 DESC
}

output "id" {
 value = bigip_ltm_profile_ftp.this.id
 description = "Provider-internal resource id for the FTP profile."
}

output "partition" {
 value = bigip_ltm_profile_ftp.this.partition
 description = "Administrative partition this profile resides in, as resolved by the provider."
}
