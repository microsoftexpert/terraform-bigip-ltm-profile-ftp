# SCOPE.md — terraform-bigip-ltm-profile-ftp

## Design intent
Standalone LTM profile module wrapping `bigip_ltm_profile_ftp` as a single keystone resource
`this`. The FTP profile has no nested/repeating blocks and no companion child resource in the
live provider schema (unlike, e.g., `bigip_ltm_profile_rewrite`'s `uri_rules`), so the module is
a thin, total 1:1 pass-through of the resource's own arguments — one variable per provider
argument, no wrapping `object()`. It is consumed by full-path name from
`terraform-bigip-ltm-virtual-server` (and any composite FTP-application pattern) wherever a virtual
server needs to bind an FTP ALG/control-channel/data-channel profile.

## In scope
- `bigip_ltm_profile_ftp` (single `this`)

## Out of scope / consumed by name
- Parent/default profile referenced via `defaults_from` (e.g. `/Common/ftp`) — not owned here,
  referenced by full path only.
- ALG log profile referenced via `log_profile` — owned by a sibling Sys/ALG logging module,
  referenced by full path.
- Log publisher referenced via `log_publisher` — owned by a sibling Sys logging module,
  referenced by full path.
- Virtual servers that attach this profile — owned by `terraform-bigip-ltm-virtual-server`, which
  references this profile by name.
- Application service grouping referenced via `app_service` — not owned here.

## Consumes
| Input | Type | Source module |
|---|---|---|
| (none) | | |

## 🔑 Required BIG-IP User Role / Partition Access
Manager role scoped to the target partition is sufficient; Administrator is not required for this
application-layer LTM object.

## F5 BIG-IP Prerequisites
- iControl REST enabled and reachable on the target device.
- TMOS >= v12.1.1 (provider floor). `allow_ftps` / `translate_extended` are documented against
  BIG-IP 12.x–13.x (K13044205); `ftps_mode` / `enforce_tlssession_reuse` / `allow_active_mode` are
  documented against BIG-IP 14.x–16.x (K08859735) — confirm which argument set is meaningful for
  the target device's TMOS release before applying.
- Target partition must already exist.
- ASM provisioned and licensed if `security = "enabled"` is set — not required for the module's
  default `"disabled"` posture.

## Emits
| Output | Description | Consumed by |
|---|---|---|
| `name` | Full-path FTP profile name (e.g. `/Common/my-ftp-profile`) | `terraform-bigip-ltm-virtual-server` |
| `id` | Provider-internal resource id | (rarely consumed directly) |
| `partition` | Administrative partition this profile resolves into, as the provider computes it | (diagnostics / cross-checks) |

## Provider gotchas
- `ftps_mode`, `enforce_tlssession_reuse`, and `allow_active_mode` are documented against BIG-IP
  14.x–16.x (K08859735); `allow_ftps` and `translate_extended` are documented against BIG-IP
  12.x–13.x (K13044205). Both argument sets live in the same resource schema, but only the set
  matching the target device's TMOS release is meaningful — setting the wrong-era argument may be
  silently ignored or rejected depending on provider/device version.
- `defaults_from`, `log_profile`, and `log_publisher` are `optional + computed` in the live
  schema — BIG-IP supplies its own value when the module passes `null`; do not assume `null`
  renders as "no value" on the device.
- `inherit_vlan_list` is present in the live provider schema ("inherent vlan list") but is not
  documented in the public Argument Reference for this resource. Its accepted value set could not
  be verified from available sources — confirm semantics against the target device/provider
  release notes before relying on a non-null value.
- `security = "enabled"` requires ASM licensing on the target device; the module does not
  validate licensing state — a plan will succeed, apply will fail on an unlicensed device.
- Full-path identity (partition + name) is the practical primary key for this object; renaming a
  profile is commonly a destroy/recreate in BIG-IP LTM object families — verify against the live
  schema before assuming an in-place rename.

## Design decisions
`bigip_ltm_profile_ftp` has no nested/repeating blocks and no companion child resource in the
live schema, so this module has no `for_each` collections — every argument is a discrete
top-level variable, 1:1 mapped to the provider resource, with no wrapping `object()`. This mirrors
the "no nesting to model" case captured by this module suite's Code Standard convention, distinct from composite
profile modules like `terraform-bigip-ltm-profile-rewrite` that do own a child collection.
