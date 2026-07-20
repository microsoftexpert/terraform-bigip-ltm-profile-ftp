### terraform-bigip-ltm-profile-ftp — standalone module, single keystone resource "this".
### bigip_ltm_profile_ftp has no nested/repeating blocks and no child collections, so this
### renderer needs no for_each/dynamic — every argument is a direct 1:1 pass-through of a
### top-level variable of the same name.

resource "bigip_ltm_profile_ftp" "this" {
 name = var.name
 partition = var.partition
 defaults_from = var.defaults_from
 description = var.description
 port = var.port

 # BIG-IP 14.x-16.x arguments (K08859735)
 ftps_mode = var.ftps_mode
 enforce_tlssession_reuse = var.enforce_tlssession_reuse
 allow_active_mode = var.allow_active_mode

 # BIG-IP 12.x-13.x arguments (K13044205)
 allow_ftps = var.allow_ftps
 translate_extended = var.translate_extended

 # Common arguments across all supported versions
 security = var.security
 log_profile = var.log_profile
 log_publisher = var.log_publisher
 inherit_parent_profile = var.inherit_parent_profile
 inherit_vlan_list = var.inherit_vlan_list
 app_service = var.app_service
}
