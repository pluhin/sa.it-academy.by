# Assignment 1 & 2: OpenTofu + Terragrunt on Proxmox

- `student_id`: 3
- `pool_id`: `student-03`
- `n = student_id * 2 - 1 = 5`, `n + 1 = 6`

## Inventory table

| Name   | VMID | IP              | Purpose                       | Future workshop |
|--------|------|-----------------|-------------------------------|-----------------|
| ws-3   | 2003 | 192.168.201.3   | Ansible workshop target (ws)  | 08 Ansible      |
| sa-5   | 3005 | 192.168.202.5   | sandbox node 1                | 08 Ansible      |
| sa-6   | 3006 | 192.168.202.6   | sandbox node 2                | 08 Ansible      |
| k3s-3  | 1303 | 192.168.203.3   | k3s cluster                   | 11 Kubernetes   |
| k8s-5  | 1805 | 192.168.208.5   | kubespray cluster node 1      | 11 Kubernetes   |
| k8s-6  | 1806 | 192.168.208.6   | kubespray cluster node 2      | 11 Kubernetes   |

Every guest uses /16 network and gateway `192.168.37.1`.

## Assignment 1 — OpenTofu apply output

```text
Plan: 6 to add, 0 to change, 0 to destroy.
...
Apply complete! Resources: 6 added, 0 changed, 0 destroyed.
```

Second `tofu apply`:

```text
Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
```

SSH checks passed for:
- `root@192.168.201.3` (ws-3)
- `root@192.168.202.5` / `root@192.168.202.6` (sa-5 / sa-6)
- `root@192.168.203.3` and `student@192.168.203.3` (k3s-3)

All six guests are visible in Proxmox UI under pool `student-03`.

## Assignment 2 — Terragrunt unit

`terragrunt init` and `terragrunt plan` output:

```text
Plan: 6 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + ansible_target = { ip = "192.168.201.3", name = "ws-3", vmid = 2003 }
  + inventory_table = <<-EOT
        | host | vmid | ip | purpose |
        | --- | --- | --- | --- |
        | ws-3 | 2003 | 192.168.201.3 | Ansible workshop target (08) |
        | sa-5 | 3005 | 192.168.202.5 | sandbox |
        | sa-6 | 3006 | 192.168.202.6 | sandbox |
        | k3s-3 | 1303 | 192.168.203.3 | k3s cluster (11) |
        | k8s-5 | 1805 | 192.168.208.5 | kubespray cluster (11) |
        | k8s-6 | 1806 | 192.168.208.6 | kubespray cluster (11) |
    EOT
```

### Why the plan is not empty

OpenTofu from Assignment 1 stored its state locally in `06.Terraform.Workshop/terraform/terraform.tfstate`. Terragrunt runs OpenTofu inside its own `.terragrunt-cache/<hash>/` directory with a separate local state, so it does not see the six guests already created by Assignment 1 and plans to create all six again.

How to avoid managing the same resources twice:
- Import the existing resources into Terragrunt state using `terragrunt import` (or `tofu import` in the cache directory) for each of the 6 guests, or
- Migrate/copy the Assignment 1 state file into Terragrunt's working state, or
- Configure a shared remote backend (e.g. S3/MinIO) and point both Assignment 1 and Terragrunt to the same state key from the beginning.

### `include` and `generate` in `root.hcl`

- `include "root"` merges the parent `root.hcl` into the unit, so common settings (provider generation, backend, etc.) are defined once and reused by every unit.
- `generate "provider"` tells Terragrunt to create `provider.tf` in the unit's working directory during `init`. This injects the `provider "proxmox"` block without duplicating it in every unit.

### Why `pool_id` lives in each student's unit and not in shared `root.hcl`

`root.hcl` is shared by all students. `pool_id` is per-student (`student-03` for me, `student-17` for another), just like `student_id`. Putting `pool_id` in the shared root would make every student target the same Proxmox pool, which would violate the per-student boundary and cause permission/conflict errors. Only common values belong in `root.hcl`; all personal inputs (`student_id`, `pool_id`) live in the unit's `inputs`.

## Assignment 3 — Explanation

### 1. Why sandbox and k8s hosts are numbered in pairs (n, n+1) while ws and k3s use student_id

- `ws` and `k3s` are single-host roles per student: one Ansible workstation/control target and one single-node k3s VM. A single index (`student_id`) is enough.
- `sa` and `k8s` require two hosts per student: two Ansible sandbox/managed nodes for workshop 08, and a two-node kubespray cluster (control-plane + worker) for workshop 11. Using `n = student_id * 2 - 1` and `n + 1` gives each student a non-overlapping pair of consecutive indices, so students with adjacent IDs never collide in VMID or IP space.

### 2. Why each student needs a separate VMID block and a separate pool — which is the hard limit?

- **VMID block is the hard limit.** Proxmox requires every VMID in a cluster to be globally unique. Creating a guest with a VMID outside your assigned block will either conflict with an existing guest (`VMID already exists`) or be rejected by the API token's permission boundary. This limit is enforced by Proxmox itself.
- **Pool is the administrative/permission boundary.** A Proxmox pool groups resources and is the path (`/pool/student-NN`) to which the student's API token ACL is granted. Without the correct pool, the token cannot manage the resources (403), but the pool itself is not what prevents VMID collisions — VMID uniqueness is. Pool is a soft/organizational boundary; the VMID block is the hard technical limit.

### 3. Why does apply fail if you leave out `pool_id`?

`pool_id` is a required input of the shared module (no default in `variables.tf`, plus validation matching `student-%02d`). Without it, `tofu plan/apply` fails immediately with a missing required argument error. Even if it were optional, omitting it would try to create resources without assigning them to your pool, and the restricted API token would fail with `403 Permission check failed` because its ACL is bound to `/pool/student-03`.

### 4. Root login with a password works even though neither the LXC template nor the Debian cloud image allows it by default. Name the two files involved.

The two files involved in enabling root password login are:

1. `/etc/ssh/sshd_config` — controls SSH daemon policy (`PermitRootLogin yes` and `PasswordAuthentication yes`). Cloud-init/the module overrides the default `prohibit-password`/`no`.
2. `/etc/cloud/cloud.cfg` — cloud-init configuration that controls `disable_root` and `ssh_pwauth` for the Debian cloud image (for LXC, the equivalent password hash is written into `/etc/shadow` via the container initialization/user account settings).

In short: `/etc/ssh/sshd_config` and `/etc/cloud/cloud.cfg` (cloud-init), with `/etc/shadow` holding the actual password hash for both LXC and VM users.

### 5. VMs get their addresses from cloud-init, declared in code — not DHCP

In the plan/output, the declared cloud-init IP configuration is visible in the resource attributes:

```text
initialization {
  ip_config {
    ipv4 {
      address = "192.168.203.3/16"
      gateway = "192.168.37.1"
    }
  }
}
```

In the Proxmox UI: Datacenter -> pve -> VM (`k3s-3`, `k8s-5`, `k8s-6`) -> **Cloud-Init** tab. The `IP Config` field shows exactly the declared address and gateway (e.g. `192.168.203.3/16`, gateway `192.168.37.1`). Comparing with the `tofu output` / `terragrunt plan` output (`192.168.203.3`, `192.168.208.5`, `192.168.208.6`) confirms they match the declared values and are not obtained from DHCP.

## Assignment 4 (optional) notes

- Changing container memory/cores updates the resource **in place** (plan shows `~ update in-place`).
- Changing the VM disk coming from the template can force replacement unless `lifecycle { ignore_changes = [disk] }` is set; this lifecycle rule tells OpenTofu not to track/touch the disk after creation so that template disk differences do not trigger destroy/recreate of the VM.
- Creating a machine outside your VMID block (e.g. `-var student_id=4`) is stopped by Proxmox VMID uniqueness and/or the API token's pool permissions (`403 Permission check failed`), confirming the VMID block is the hard boundary.
<img width="954" height="364" alt="Снимок экрана — 2026-12-16 в 15 19 35" src="https://github.com/user-attachments/assets/8a7a1d7c-3904-4009-a852-743ea16eb99d" />
