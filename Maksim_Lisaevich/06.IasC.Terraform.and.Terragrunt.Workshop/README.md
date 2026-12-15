## Homework Assignment 1: Provision your hosts

### Put tofu output and an inventory table into your README: name, VMID, IP, purpose, which future workshop uses it.

| host | vmid | ip | purpose |
| --- | --- | --- | --- |
| ws-2 | 2002 | 192.168.201.2 | Ansible workshop target (08) |
| sa-3 | 3003 | 192.168.202.3 | sandbox |
| sa-4 | 3004 | 192.168.202.4 | sandbox |
| k3s-2 | 1302 | 192.168.203.2 | k3s cluster (11) |
| k8s-3 | 1803 | 192.168.208.3 | kubespray cluster (11) |
| k8s-4 | 1804 | 192.168.208.4 | kubespray cluster (11) |

## Homework Assignment 2: The same set through Terragrunt

### 2. Run terragrunt init and terragrunt plan. Your resources already exist from Assignment 1 — explain in your README why the plan is not empty and how you would avoid managing the same resources twice.

The plan is not empty because terragrunt creates and stores its own state file. To avoid managing the resources twice do not use tofu directly, use terragrunt only. 

## Homework Assignment 3: Explain what you built

### 1. Why are the sandbox and k8s hosts numbered in pairs (n, n+1) while ws and k3s use the plain student_id

Because each student has two sandboxes and two k8s hosts. Their VMIDs and ip addresses must be calculated based on student_id

### 2. Why does each student need a separate VMID block and a separate pool — and which of the two is the hard limit?

Separate VMID block is needed prevent collision between studens and to limit number of machines that each student can create, I guess.  
It was not explained during workshop/demo.  
As for separate pool - no idea.  
VMID block seems to be the hard limit because Proxmox pools does not have any quotas for resources and can not be used to set limits for students.

### 3. Why does `apply` fail if you leave out pool_id?

Because `pool_id` variable has validation and no default value. Empty value fails validation.

### 4. root login with a password works even though neither the LXC template nor the Debian cloud image allows it by default. Name the two files involved.

`/etc/ssh/sshd_config`  
`/etc/ssh/sshd_config.d/99-lab-root-login.conf`

### 5. The VMs get their addresses from cloud-init, declared in the code — not from DHCP. Show it in the Proxmox UI (the Cloud-Init tab of a clone) and compare the IPs OpenTofu reports with the ones you declared.

Have no credentials to login in Proxmox UI!!!

