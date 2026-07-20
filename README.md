# 🔴 F5 BIG-IP **LTM FTP Profile** Terraform Module

> Standalone module for `bigip_ltm_profile_ftp` — targets BIG-IP TMOS v12.1.1+ (argument set
> varies by TMOS era; see §6) via the `F5Networks/bigip` Terraform provider `~> 1.28`.

![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/F5Networks%2Fbigip-~%3E1.28-E4002B?logo=f5&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

---

## 🧩 Overview

- 🗂️ Manages one `bigip_ltm_profile_ftp` resource — an LTM FTP application-layer gateway (ALG)
 profile that controls control-channel/data-channel behavior for FTP traffic traversing a
 virtual server.
- 🔐 Governs FTPS negotiation posture (`ftps_mode`, `allow_ftps`), TLS session reuse enforcement,
 and optional ASM-backed FTP security inspection.
- 🚚 Governs data-channel mechanics: active/passive mode (`allow_active_mode`), the data-channel
 port, IPv4/IPv6 extended-command translation (`translate_extended`), and whether the data
 channel inherits the control channel's TCP profile (`inherit_parent_profile`).
- 🪵 Wires optional ALG logging (`log_profile`, `log_publisher`) and application-service grouping
 (`app_service`) by full-path reference — never owns those objects.
- 🧱 Emits the profile's full-path `name` first, so sibling modules (chiefly
 `terraform-bigip-ltm-virtual-server`) can bind it by the value BIG-IP actually uses for
 cross-references.

> 💡 **Why it matters:** FTP is one of the few protocols BIG-IP still treats as a genuine ALG —
> the profile decides whether an FTP session's *second* connection (the data channel) gets
> firewalled, translated, and logged consistently with the control channel. Getting `ftps_mode`,
> `allow_active_mode`, and `security` wrong is a common source of "FTP works from the LAN but not
> across NAT" tickets; this module keeps every one of those toggles an explicit, typed input
> instead of a value baked into a shared parent profile.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 PARENT["Parent FTP profile (e.g. /Common/ftp)"]:::external
 LOGPROF["ALG log profile (by full path)"]:::external
 LOGPUB["Log publisher (by full path)"]:::external
 FTP["terraform-bigip-ltm-profile-ftp"]:::this
 TCP["terraform-bigip-ltm-profile-tcp"]:::sibling
 CSSL["terraform-bigip-ltm-profile-client-ssl"]:::sibling
 MON["terraform-bigip-ltm-monitor"]:::sibling
 POOL["terraform-bigip-ltm-pool"]:::sibling
 VS["terraform-bigip-ltm-virtual-server"]:::keystone

 PARENT -.->|"defaults_from: inherits settings from"| FTP
 LOGPROF -.->|"log_profile: referenced by full path"| FTP
 LOGPUB -.->|"log_publisher: referenced by full path"| FTP
 FTP -->|"name: consumed as profile reference"| VS
 TCP -->|"name: consumed as profile reference"| VS
 CSSL -->|"name: consumed as profile reference"| VS
 MON -->|"name: consumed as monitor reference"| POOL
 POOL -->|"name: consumed as pool reference"| VS

 classDef this fill:#E4002B,color:#ffffff,stroke:#7a0013,stroke-width:1px;
 classDef keystone fill:#000000,color:#ffffff,stroke:#000000,stroke-width:1px;
 classDef sibling fill:#e6e6e6,color:#111111,stroke:#999999,stroke-width:1px;
 classDef external fill:#e6e6e6,color:#111111,stroke:#999999,stroke-width:1px,stroke-dasharray: 3 3;
```

This module owns no children and consumes no sibling-module inputs directly — it sits alongside
the other LTM profile families (`terraform-bigip-ltm-profile-tcp`, `-client-ssl`, etc.) as an
independent, full-path-named object that `terraform-bigip-ltm-virtual-server` attaches by name.

---

## 🧬 What this builds

```mermaid
flowchart LR
 subgraph ID["Identity & inheritance"]
 NAME["name"]
 PART["partition"]
 DEF["defaults_from"]
 DESC["description"]
 end
 subgraph DC["Data channel"]
 PORT["port"]
 ACTV["allow_active_mode"]
 INHP["inherit_parent_profile"]
 end
 subgraph FT["FTPS / TLS, BIG-IP 14.x-16.x"]
 FTPS["ftps_mode"]
 TLS["enforce_tlssession_reuse"]
 end
 subgraph LG["Legacy, BIG-IP 12.x-13.x"]
 AFTPS["allow_ftps"]
 TRANS["translate_extended"]
 end
 subgraph SL["Security & logging"]
 SEC["security"]
 LOGP["log_profile"]
 LOGPUB["log_publisher"]
 INHV["inherit_vlan_list"]
 APPSVC["app_service"]
 end

 RES["bigip_ltm_profile_ftp.this"]:::keystone

 ID --> RES
 DC --> RES
 FT --> RES
 LG --> RES
 SL --> RES

 RES --> ONAME["output: name"]
 RES --> OID["output: id"]
 RES --> OPART["output: partition"]

 classDef keystone fill:#000000,color:#ffffff,stroke:#000000,stroke-width:1px;
```

**Resource inventory**

| Resource | Count | Role |
|---|---|---|
| `bigip_ltm_profile_ftp.this` | 1 | Keystone — the only resource this module renders; no `for_each` children, no nested/repeating blocks in the live schema. |

---

## ✅ Provider / Versions

| Concern | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| `F5Networks/bigip` provider | `~> 1.28` (verified current at `1.28.0` — re-check the Terraform Registry listing before each new module wave) |
| Provider block | None — the caller's root module configures `provider "bigip" {}` |
| BIG-IP / TMOS floor | `>= v12.1.1` (provider floor); argument availability varies by TMOS era — see below |

**Schema notes that bite**

- The resource schema carries **two non-overlapping argument generations** in one object:
 `ftps_mode` / `enforce_tlssession_reuse` / `allow_active_mode` are documented for BIG-IP
 14.x–16.x (K08859735); `allow_ftps` / `translate_extended` are documented for BIG-IP 12.x–13.x
 (K13044205). Setting the argument that doesn't match your device's TMOS release is a common
 no-op or rejection — always confirm against the target device before assuming both sets apply.
- `defaults_from`, `log_profile`, and `log_publisher` are `optional + computed` — BIG-IP supplies
 its own value when the module passes `null`. Do not read a `null` input as "this field is
 unset on the device."
- `inherit_vlan_list` exists in the live provider schema (`terraform providers schema -json`) but
 is **not documented** in the public Argument Reference for this resource. This module leaves it
 unvalidated (no enum) and defaults it to `null` — confirm the intended semantics against the
 target device/provider release notes before setting it to a non-null value.
- `security = "enabled"` requires the target device to be licensed and provisioned for ASM. The
 provider will not catch a licensing mismatch at `plan` time — it surfaces as an `apply`-time
 failure.
- BIG-IP addresses this object by full path (`/Partition/name`); renaming is commonly a
 destroy/recreate in LTM object families generally — verify against the live schema before
 assuming an in-place rename for this specific resource.

---

## 🔑 Required BIG-IP User Role / Partition Access

Manager role scoped to the target partition is sufficient; Administrator is not required for this
application-layer LTM object.

---

## F5 BIG-IP Prerequisites

- iControl REST enabled and reachable on the target device.
- TMOS >= v12.1.1 (provider floor). Confirm which argument generation (12.x–13.x vs. 14.x–16.x —
 see §6) is meaningful for your device before setting both sets of fields.
- Target partition must already exist.
- ASM provisioned and licensed if you intend to set `security = "enabled"`.

---

## 📁 Module Structure

```
terraform-bigip-ltm-profile-ftp/
├── providers.tf # required_version, pinned F5Networks/bigip requirement — no provider {} block
├── variables.tf # One top-level variable per bigip_ltm_profile_ftp provider argument
├── main.tf # Single keystone resource "this" — thin 1:1 pass-through, no dynamic/for_each
├── outputs.tf # name, id, partition
├── SCOPE.md # Cross-module contract: in/out of scope, consumes/emits, prerequisites
└── README.md # This file
```

---

## ⚙️ Quick Start

The caller's root module configures the `bigip` provider — this module never does.

```hcl
provider "bigip" {
  address  = var.bigip_address
  username = var.bigip_username
  password = var.bigip_password
}

module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name = "/Common/my-ftp-profile"
}
```

> ℹ️ Every other input has a provider-documented default (see §13 Inputs) — the call above is the
> smallest valid one and produces a profile that inherits BIG-IP's own `/Common/ftp`-equivalent
> defaults where the provider marks a field `optional + computed`.

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| (none) | | This module has no cross-module inputs — every variable is caller-supplied. |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `name` | Full-path FTP profile name (e.g. `/Common/my-ftp-profile`) | `terraform-bigip-ltm-virtual-server` |
| `id` | Provider-internal resource id | (rarely consumed directly) |
| `partition` | Administrative partition this profile resolves into, as the provider computes it | (diagnostics / cross-checks) |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal profile</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name = "/Common/my-ftp-profile"
}
```

> 💡 Every other argument resolves to the provider's own default (explicit `port = 20`,
> `ftps_mode = "disallow"`, `allow_active_mode = "enabled"`, etc. — see §13).
</details>

<details><summary><strong>2 · Custom data-channel port</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name = "/Common/ftp-alt-port"
  port = 2121
}
```

> ℹ️ `port` documents the data-channel port BIG-IP expects the FTP data connection to use; the
> provider default is the well-known `ftp-data` port (20).
</details>

<details><summary><strong>3 · Explicit partition</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name      = "/Tenant-A/ftp-profile"
  partition = "Tenant-A"
}
```

> 💡 The provider computes `partition` from the full path embedded in `name` when omitted; set it
> explicitly only when you need to declare it independently of the `name` full path (per
> this module suite's partition-scope convention, this module never invents an implicit default).
</details>

<details><summary><strong>4 · Inherit from a custom parent profile</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name          = "/Common/ftp-custom-parent"
  defaults_from = "/Common/ftp-hardened"
}
```

> ⚠️ `defaults_from` is `optional + computed` — if the referenced parent profile does not already
> exist on the device, `apply` fails; this module does not create or verify the parent.
</details>

<details><summary><strong>5 · FTPS mode: allow</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name      = "/Common/ftp-ftps-allow"
  ftps_mode = "allow"
}
```

> ℹ️ BIG-IP 14.x–16.x argument (K08859735). `allow` negotiates FTPS if the client requests it but
> does not require it — a middle ground between the module's secure-by-default `"disallow"` and
> the stricter `"require"`.
</details>

<details><summary><strong>6 · FTPS mode: require, with enforced TLS session reuse</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name                     = "/Common/ftp-ftps-required"
  ftps_mode                = "require"
  enforce_tlssession_reuse = "enabled"
}
```

> 🔒 Requiring FTPS and enforcing TLS session reuse on the data connection is the hardened
> posture for FTP-over-TLS deployments; both are BIG-IP 14.x–16.x arguments (K08859735) — confirm
> the target device's TMOS release supports them before applying.
</details>

<details><summary><strong>7 · Passive-only data channel</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name              = "/Common/ftp-passive-only"
  allow_active_mode = "disabled"
}
```

> ⚠️ Disabling active mode is a common hardening step behind strict egress firewalls/NAT, but
> verify client compatibility first — some legacy FTP clients only support active mode.
</details>

<details><summary><strong>8 · Legacy BIG-IP 12.x/13.x explicit FTPS negotiation</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name       = "/Common/ftp-legacy-ftps"
  allow_ftps = "enabled"
}
```

> ℹ️ `allow_ftps` is documented for BIG-IP 12.x–13.x only (K13044205) — on 14.x+ devices, prefer
> `ftps_mode` (examples 5–6) instead.
</details>

<details><summary><strong>9 · Disabling extended-command translation (IPv6 caution)</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name               = "/Common/ftp-no-translate"
  translate_extended = "disabled"
}
```

> ⚠️ `translate_extended` (BIG-IP 12.x–13.x, K13044205) defaults to `"enabled"` because it keeps
> IPv4/IPv6 client-server compatibility by translating RFC 2428 EPSV/EPRT requests to PASV/PORT.
> Disabling it can break mixed IPv4/IPv6 FTP paths — only turn it off with a specific, understood
> reason.
</details>

<details><summary><strong>10 · ALG logging: log profile and log publisher</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name          = "/Common/ftp-logged"
  log_profile   = "/Common/alg-log-profile"
  log_publisher = "/Common/alg-log-publisher"
}
```

> 💡 Both are referenced by full path from sibling Sys/ALG logging objects — this module does not
> own or create either; both must already exist on the target device.
</details>

<details><summary><strong>11 · ASM-backed FTP security inspection</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name     = "/Common/ftp-asm-inspected"
  security = "enabled"
}
```

> ⚠️ Requires the target device to be licensed and provisioned for BIG-IP ASM — the provider will
> not catch a licensing mismatch at `plan` time; it surfaces as an `apply`-time failure. Confirm
> ASM provisioning before rolling this out (see §8 F5 BIG-IP Prerequisites).
</details>

<details><summary><strong>12 · Data channel inherits control-channel TCP profile</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name                   = "/Common/ftp-inherit-tcp"
  inherit_parent_profile = "enabled"
}
```

> ℹ️ When `"enabled"`, the FTP data channel inherits the TCP profile used by the control channel;
> when `"disabled"`, the data channel uses FastL4 only. The provider documents no literal default
> for this field — verify the effective value against the target device if the distinction
> matters for your deployment.
</details>

<details><summary><strong>13 · Application-service grouping</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name        = "/Common/ftp-app-grouped"
  app_service = "/Common/my-iapp.app/my-iapp"
}
```

> 💡 `app_service` associates the profile with an iApp application service for
> lifecycle/visibility grouping in the BIG-IP UI; it does not change the profile's own behavior.
</details>

<details><summary><strong>14 · Undocumented schema field — inherit_vlan_list caution</strong></summary>

```hcl
module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name              = "/Common/ftp-vlan-list-caution"
  inherit_vlan_list = "enabled"
}
```

> ⚠️ `inherit_vlan_list` is present in the live provider schema (`terraform providers schema
> -json`) but **not** documented in the public Argument Reference for this resource. This example
> is included to flag the field, not to endorse a specific value — confirm its accepted values
> and semantics against your target device/provider release notes before using it in a real
> deployment.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — FTP profile + virtual server</strong></summary>

```hcl
provider "bigip" {
  address  = var.bigip_address
  username = var.bigip_username
  password = var.bigip_password
}

module "ftp_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"

  name                     = "/Common/ftp-app-profile"
  ftps_mode                = "allow"
  enforce_tlssession_reuse = "enabled"
  allow_active_mode        = "disabled"
  log_profile              = "/Common/alg-log-profile"
  log_publisher            = "/Common/alg-log-publisher"
}

module "ftp_monitor" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-monitor.git?ref=v1.0.0"

  #... monitor arguments per that module's own README
}

module "ftp_pool" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-pool.git?ref=v1.0.0"

  name     = "/Common/ftp-pool"
  monitors = [module.ftp_monitor.name]
  #... pool members per that module's own README
}

module "ftp_virtual_server" {
  source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-virtual-server.git?ref=v1.0.0"

  name        = "/Common/vs-ftp-app"
  destination = "10.20.30.40"
  port        = 21
  pool        = module.ftp_pool.name
  profiles    = [module.ftp_profile.name]
}
```

> 🏗️ This is the mandatory end-to-end pattern: the FTP profile (this module) is built
> independently, then consumed **by full-path name** from `terraform-bigip-ltm-pool` (indirectly, via
> its monitor) and directly from `terraform-bigip-ltm-virtual-server`, which is the actual keystone
> that binds a destination/port to the pool and profile list. No module here owns another's
> resources — every cross-reference is a `name` output consumed as a plain string input.
</details>

---

## 📥 Inputs

**Grouped summary**

| Group | Variables |
|---|---|
| Identity & inheritance | `name` (required), `partition`, `defaults_from`, `description` |
| Data channel | `port`, `allow_active_mode`, `inherit_parent_profile` |
| FTPS / TLS (BIG-IP 14.x–16.x, K08859735) | `ftps_mode`, `enforce_tlssession_reuse` |
| Legacy (BIG-IP 12.x–13.x, K13044205) | `allow_ftps`, `translate_extended` |
| Security & logging | `security`, `log_profile`, `log_publisher`, `inherit_vlan_list`, `app_service` |

<details><summary><strong>Full variable reference</strong></summary>

| Variable | Type | Default | Required | Notes |
|---|---|---|---|---|
| `name` | `string` | — | ✅ | Full-path name of the FTP profile, e.g. `/Common/my-ftp-profile`. |
| `partition` | `string` | `null` | | Administrative partition; provider computes it from `name`'s full path when omitted. |
| `defaults_from` | `string` | `null` | | Full-path name of the parent FTP profile to inherit from (e.g. `/Common/ftp`); `optional + computed`. |
| `description` | `string` | `null` | | User-defined description; no provider default. |
| `port` | `number` | `20` | | Data-channel port; provider default is the `ftp-data` well-known port. |
| `ftps_mode` | `string` | `"disallow"` | | One of `"disallow"`, `"allow"`, `"require"`; BIG-IP 14.x–16.x (K08859735). Enum-validated. |
| `enforce_tlssession_reuse` | `string` | `"disabled"` | | One of `"enabled"`, `"disabled"`; BIG-IP 14.x–16.x (K08859735). Enum-validated. |
| `allow_active_mode` | `string` | `"enabled"` | | One of `"enabled"`, `"disabled"`; BIG-IP 14.x–16.x (K08859735). Enum-validated. |
| `allow_ftps` | `string` | `"disabled"` | | One of `"enabled"`, `"disabled"`; BIG-IP 12.x–13.x (K13044205). Enum-validated. |
| `translate_extended` | `string` | `"enabled"` | | One of `"enabled"`, `"disabled"`; BIG-IP 12.x–13.x (K13044205). Enum-validated. |
| `security` | `string` | `"disabled"` | | One of `"enabled"`, `"disabled"`. Requires ASM licensing when `"enabled"`. Enum-validated. |
| `log_profile` | `string` | `null` | | Full-path name of the ALG log profile; `optional + computed`. |
| `log_publisher` | `string` | `null` | | Full-path name of the log publisher; `optional + computed`. |
| `inherit_parent_profile` | `string` | `null` | | One of `"enabled"`, `"disabled"` when set; no documented literal default. Enum-validated only when non-null. |
| `inherit_vlan_list` | `string` | `null` | | Present in the live schema, undocumented in the public Argument Reference — no enum validation; confirm semantics before use (see §6). |
| `app_service` | `string` | `null` | | Full-path name of the application service this profile belongs to; no documented provider default. |

None of this module's inputs are secret-shaped — no `sensitive = true` markings apply.
</details>

---

## 🧾 Outputs

| Output | Description | Sensitive / Conditional |
|---|---|---|
| `name` | Full-path FTP profile name (e.g. `/Common/my-ftp-profile`) — BIG-IP's practical cross-reference key; consumed by full-path name from sibling modules such as `terraform-bigip-ltm-virtual-server`. | No |
| `id` | Provider-internal resource id for the FTP profile. | No |
| `partition` | Administrative partition this profile resides in, as resolved by the provider. | No |

---

## 🧠 Architecture Notes

- **No `for_each`, no `dynamic` blocks.** `bigip_ltm_profile_ftp` has no nested/repeating
 arguments in the live schema — every input in `variables.tf` is a direct 1:1 pass-through to
 `main.tf`, keyed by the same argument name the provider exposes. There is nothing to iterate.
- **Two argument generations coexist in one resource.** `main.tf` groups arguments by BIG-IP era
 in comments (`# BIG-IP 14.x-16.x arguments (K08859735)` / `# BIG-IP 12.x-13.x arguments
 (K13044205)`) purely for readability — Terraform sends all non-null arguments regardless of
 device version, so a caller targeting an incompatible TMOS release will not get a `plan`-time
 error, only an `apply`-time one from the device.
- **`optional + computed` fields default to `null`, not a literal value.** `defaults_from`,
 `log_profile`, and `log_publisher` are left `null` by default so BIG-IP's own computed default
 applies; this module deliberately does not hardcode a guess at what that computed value is.
- **Ordering matters for referenced objects, not for this module's own resource.** Because this
 module owns exactly one resource with no children, there is no internal ordering concern; the
 ordering concern is external — `defaults_from`, `log_profile`, and `log_publisher` must already
 exist on the device before `apply`, since the provider does not create them.
- **`inherit_vlan_list` is a known schema gap.** It surfaced only via
 `terraform providers schema -json`, not the rendered provider docs — treat any non-null value
 here as unverified until confirmed against the target device.

---

## 🧱 Design Principles

| Concern | Secure default in this module | Opt-out (caller must type extra) |
|---|---|---|
| FTPS negotiation | `ftps_mode = "disallow"` — FTPS is not negotiated unless the caller opts in | Set `ftps_mode = "allow"` or `"require"` explicitly |
| Legacy explicit FTPS | `allow_ftps = "disabled"` (BIG-IP 12.x–13.x) | Set `allow_ftps = "enabled"` explicitly |
| ASM inspection | `security = "disabled"` — does not assume ASM is licensed/provisioned | Set `security = "enabled"` explicitly, after confirming ASM licensing |
| TLS session reuse | `enforce_tlssession_reuse = "disabled"` — matches the provider's own documented default | Set `enforce_tlssession_reuse = "enabled"` explicitly |
| Partition scope | No implicit partition default invented — `partition` resolves from `name`'s full path unless set explicitly | Set `partition` explicitly for any non-obvious case |
| Secrets | N/A — this resource has no secret-shaped arguments | N/A |

---

## 🚀 Runbook

```bash
cd C:\GitHubCode\newf5modules\bigip\terraform-bigip-ltm-profile-ftp
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin consumers to a release tag:

```hcl
source = "git::https://github.com/microsoftexpert/terraform-bigip-ltm-profile-ftp.git?ref=v1.0.0"
```

---

## 🧪 Testing

This module is proved offline, the same as every module in this catalog:

| Gate | What it proves | What it does NOT prove |
|---|---|---|
| `terraform init -backend=false` | Provider requirement resolves; no backend dependency | Reachability of any real BIG-IP device |
| `terraform validate` | HCL syntax and type-contract correctness — malformed enum values are caught here, before any HTTP call | Whether the target device's TMOS release actually supports every argument sent (e.g. `ftps_mode` on a 12.x device) |
| `terraform fmt -check` | Canonical formatting | Behavior |
| `terraform plan` (against a real device, out of scope for this repo) | Whether `defaults_from` / `log_profile` / `log_publisher` targets exist, whether ASM is licensed for `security = "enabled"` | — |

> ℹ️ Only `terraform plan`/`apply` against a real BIG-IP device can confirm ASM licensing,
> existence of referenced full-path objects, and which argument generation the device honors —
> none of that is observable from `validate`/`fmt` alone.

---

## 💬 Example Output

```
$ terraform plan

Terraform will perform the following actions:

 # module.ftp_profile.bigip_ltm_profile_ftp.this will be created
 + resource "bigip_ltm_profile_ftp" "this" {
 + allow_active_mode = "disabled"
 + enforce_tlssession_reuse = "enabled"
 + ftps_mode = "allow"
 + id = (known after apply)
 + log_profile = "/Common/alg-log-profile"
 + log_publisher = "/Common/alg-log-publisher"
 + name = "/Common/ftp-app-profile"
 + partition = (known after apply)
 + port = 20
 + security = "disabled"
 + translate_extended = "enabled"
 }

Plan: 1 to add, 0 to change, 0 to destroy.

Outputs:

name = "/Common/ftp-app-profile"
id = "(known after apply)"
partition = "(known after apply)"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `apply` fails with a licensing/provisioning error referencing ASM | `security = "enabled"` set on a device without ASM licensed/provisioned | Confirm ASM licensing (`tmsh show sys license` / device UI) before setting `security = "enabled"`, or leave it at the default `"disabled"` |
| `apply` fails referencing an unknown object for `defaults_from`, `log_profile`, or `log_publisher` | The full-path object doesn't exist on the target device yet | Create the referenced parent profile / ALG log profile / log publisher first, or correct the full path |
| `ftps_mode` or `enforce_tlssession_reuse` appears to have no effect | Target device is on a TMOS release outside the 14.x–16.x range these arguments are documented for (K08859735) | Confirm device TMOS version; on 12.x/13.x devices use `allow_ftps` instead |
| `allow_ftps` or `translate_extended` appears to have no effect | Target device is on TMOS 14.x+, where `ftps_mode` supersedes `allow_ftps` (K08859735) | Use `ftps_mode` instead on 14.x+ devices |
| `terraform validate` rejects an enum-typed variable | A value outside the documented closed set was passed (e.g. `ftps_mode = "optional"`) | Use one of the exact documented values — see §13 Inputs |
| Uncertain what `inherit_vlan_list` does | Field is undocumented in the public Argument Reference; only visible via the live provider schema | Confirm against the target device/provider release notes before setting a non-null value; leave `null` if unsure |

---

## 🔗 Related Docs

- Provider resource reference: `F5Networks/bigip` — `bigip_ltm_profile_ftp` (Terraform Registry)
- F5 K-articles referenced in this module's schema notes: K08859735 (BIG-IP 14.x–16.x FTP profile
 arguments), K13044205 (BIG-IP 12.x–13.x FTP profile arguments)
- Sibling module: `terraform-bigip-ltm-virtual-server` (consumes this module's `name` output)
- This module's `SCOPE.md`:
 `C:\GitHubCode\newf5modules\bigip\terraform-bigip-ltm-profile-ftp\SCOPE.md`
