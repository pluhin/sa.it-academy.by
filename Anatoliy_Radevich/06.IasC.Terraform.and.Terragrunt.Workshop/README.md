# #Preparation
> my id is 1
> my n is 1*2-1=1

| Resource      | Name  | VMID     | IP              |
|---------------|-------|----------|-----------------|
| LXC container | ws-1  | 2001     | 192.168.201.1   |
| LXC container | sa-1  | 3001     | 192.168.202.1   |
| LXC container | sa-2  | 3002     | 192.168.202.2   |
| VM            | k3s-1 | 1301     | 192.168.203.1   |
| VM            | k8s-1 | 1801     | 192.168.208.1   |
| VM            | k8s-2 | 1802     | 192.168.208.2   |

## Task1

> I have arm64 architecture that's why I need use another code to prepare VM
```bash
mkdir -p ~/bin && export PATH="$HOME/bin:$PATH"
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc

TOFU_URL=$(curl -fsSL https://api.github.com/repos/opentofu/opentofu/releases/latest \
  | grep -o 'https://[^"]*tofu_[^"]*linux_amd64\.zip' | head -1)
curl -fsSL -o /tmp/tofu.zip "$TOFU_URL" && unzip -oq /tmp/tofu.zip -d /tmp/tofu_x
install -m755 /tmp/tofu_x/tofu ~/bin/tofu && rm -rf /tmp/tofu.zip /tmp/tofu_x
tofu version

curl -fsSL -o ~/bin/terragrunt \
  https://github.com/gruntwork-io/terragrunt/releases/latest/download/terragrunt_linux_amd64
chmod +x ~/bin/terragrunt && terragrunt --version

sudo apt install unzip

H="github.com"; P="gruntwork-io/terragrunt/releases/latest/download/terragrunt_linux_arm64"
curl -fsSL -o ~/bin/terragrunt "https://$H/$P" && chmod +x ~/bin/terragrunt && terragrunt --version

GH=$(printf 'git%s.com' 'hub')
TOFU_URL=$(curl -fsSL "https://api.$GH/repos/opentofu/opentofu/releases/latest" | grep -o 'https://[^"]*tofu_[^"]*linux_arm64\.zip' | head -1)
curl -fsSL -o /tmp/tofu.zip "$TOFU_URL" && unzip -oq /tmp/tofu.zip -d /tmp/tofu_x && install -m755 /tmp/tofu_x/tofu ~/bin/tofu && rm -rf /tmp/tofu.zip /tmp/tofu_x && tofu version
```


> Зашел в папку, созданную на занятии
> ~/sa.it-academy.by/Anatoliy_Radevich/06.IasC.Terraform.and.Terragrunt.Workshop/terraform
>
```bash
export PROXMOX_VE_ENDPOINT='https://178.124.206.48:8006/'
export PROXMOX_VE_API_TOKEN='student1@pve!tf=MY-SECRET-TOKEN'                             
export PROXMOX_VE_INSECURE=true
export TG_TF_PATH=tofu

tofu init
tofu plan
# Enter a value: student-01
# Enter a value: 1
tofu apply
# Enter a value: student-01
# Enter a value: 1
tofu output
#got similar result
```
>ansible_target = {
>  "ip" = "192.168.201.1"
>  "name" = "ws-1"
>  "vmid" = 2001
>}
>inventory_table = <<EOT
>| host | vmid | ip | purpose |
>| --- | --- | --- | --- |
>| ws-1 | 2001 | 192.168.201.1 | Ansible workshop target (08) |
>| sa-1 | 3001 | 192.168.202.1 | sandbox |
>| sa-2 | 3002 | 192.168.202.2 | sandbox |
>| k3s-1 | 1301 | 192.168.203.1 | k3s cluster (11) |
>| k8s-1 | 1801 | 192.168.208.1 | kubespray cluster (11) |
>| k8s-2 | 1802 | 192.168.208.2 | kubespray cluster (11) |
>EOT
>k3s_nodes = [
>  {
>    "ip" = "192.168.203.1"
>    "name" = "k3s-1"
>    "vmid" = 1301
>  },
>]
>k8s_nodes = [
>  {
>    "ip" = "192.168.208.1"
>    "name" = "k8s-1"
>    "vmid" = 1801
>  },
>  {
>    "ip" = "192.168.208.2"
>    "name" = "k8s-2"
>    "vmid" = 1802
>  },
>]
>sandboxes = [
>  {
>    "ip" = "192.168.202.1"
>    "name" = "sa-1"
>    "vmid" = 3001
>  },
>  {
>    "ip" = "192.168.202.2"
>    "name" = "sa-2"
>    "vmid" = 3002
>  },
>]

```bash
ssh -J jump_sa@178.124.206.53:32511 student@192.168.203.1
hostname -I #192.168.203.1
#This is student@k3s-1
exit
#restart console, otherwise lags of console


ssh -J jump_sa@178.124.206.53:32511 student@192.168.208.1
hostname -I #192.168.208.1
#This is student@k8s-1
exit
#restart console, otherwise lags of console


ssh -J jump_sa@178.124.206.53:32511 student@192.168.208.2
hostname -I #192.168.208.2
#This is student@k8s-2
exit
#restart console, otherwise lags of console

ssh -J jump_sa@178.124.206.53:32511 root@192.168.202.1
hostname -I #192.168.202.1
# This is root@sa-1
exit
#restart console, otherwise lags of console

ssh -J jump_sa@178.124.206.53:32511 root@192.168.202.2
hostname -I #192.168.202.2
# This is root@sa-2
exit
#restart console, otherwise lags of console

ssh -J jump_sa@178.124.206.53:32511 root@192.168.201.1
hostname -I #192.168.201.1
#This is root@ws-1
exit
```
>repeat command (this possible while you don't restart work of console)
```bash
tofu apply 
# Enter a value: student-01
# Enter a value: 1
```
> Nothing new happens

```bash
tofu output
```
> Nothing new happens


## Task2

```bash
cd ~/06.Terraform/sa.it-academy.by/demo/06.Terraform.Workshop/live
mkdir student-01
touch terragrunt.hcl
nano terragrunt.hcl
```
>type text
```
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../modules//proxmox-hosts"
}

inputs = {
  student_id = 1
  pool_id    = "student-01"
}
```
>export
```bash
export PROXMOX_VE_ENDPOINT='https://178.124.206.48:8006/'
export PROXMOX_VE_API_TOKEN='student1@pve!tf=MY-SECRET-TOKEN'                             
export PROXMOX_VE_INSECURE=true
export TG_TF_PATH=tofu
```
> init+plan (like OpenTofu)
```bash
terragrunt init
terragrunt plan
```
>As a result  **Plan:** 6 to add, 0 to change, 0 to destroy.
> Changes to Outputs:
>   + ansible_target  = {
>       + ip   = "192.168.201.1"
>       + name = "ws-1"
>       + vmid = 2001
>     }
>   + inventory_table = <<-EOT
>         | host | vmid | ip | purpose |
>         | --- | --- | --- | --- |
>         | ws-1 | 2001 | 192.168.201.1 | Ansible workshop target (08) |
>         | sa-1 | 3001 | 192.168.202.1 | sandbox |
>         | sa-2 | 3002 | 192.168.202.2 | sandbox |
>         | k3s-1 | 1301 | 192.168.203.1 | k3s cluster (11) |
>         | k8s-1 | 1801 | 192.168.208.1 | kubespray cluster (11) |
>         | k8s-2 | 1802 | 192.168.208.2 | kubespray cluster (11) |
>     EOT
>   + k3s_nodes       = [
>       + {
>           + ip   = "192.168.203.1"
>           + name = "k3s-1"
>           + vmid = 1301
>         },
>     ]
>   + k8s_nodes       = [
>       + {
>           + ip   = "192.168.208.1"
>           + name = "k8s-1"
>           + vmid = 1801
>         },
>       + {
>           + ip   = "192.168.208.2"
>           + name = "k8s-2"
>           + vmid = 1802
>         },
>     ]
>   + sandboxes       = [
>       + {
>           + ip   = "192.168.202.1"
>           + name = "sa-1"
>           + vmid = 3001
>         },
>       + {
>           + ip   = "192.168.202.2"
>           + name = "sa-2"
>           + vmid = 3002
>         },
>     ]


> Check that in Task 1 I did everything correct 
>(I'll see message or error message that all was created before (or smth like this))
```bash
terragrunt apply
```
> Message "file already exists". Check is completed successfully

> Question1: *Why **plan** (command terragrunt plan) is not empty?*
> Answer: We have 2 folder. Each folder is any surrounding.
> Each surrounding knows nothing about another surrounding.
> Folder1: ~/06.Terraform/sa.it-academy.by/demo/06.Terraform.Workshop/terraform
> Folder2: ~/06.Terraform/sa.it-academy.by/demo/06.Terraform.Workshop/live/student-01 
> Folder1 contains file *terraform.tfstate* Here is info that we created (We created 6 VM)
> Folder2 doesn't contain this file
> That's why console showed us similar plan in Task 1 after typing command *tofu plan*
> and in Task 2 after typing command *terragrunt plan*

> Question2: How to avoid situation which was described in Question1?
> Answer: 
> Way1 - use command *tofu destroy* in Folder1
> Way2 - use block of commands
> cd ~/06.Terraform/sa.it-academy.by/demo/06.Terraform.Workshop/live/student-01
> terragrunt plan | grep "will be created"
> output:
> # proxmox_virtual_environment_container.aws will be created
> # proxmox_virtual_environment_container.env[0] will be created
> # proxmox_virtual_environment_container.env[1] will be created
> # proxmox_virtual_environment_vm.k3s[0] will be created
> # proxmox_virtual_environment_vm.k8s[0] will be created
> # proxmox_virtual_environment_vm.k8s[1] will be created
> type commands
> terragrunt import 'proxmox_virtual_environment_container.aws' pve/2001
> terragrunt import 'proxmox_virtual_environment_container.env[0]' pve/3001
> terragrunt import 'proxmox_virtual_environment_container.env[1]' pve/3002
> terragrunt import 'proxmox_virtual_environment_vm.k3s[0]' pve/1301
> terragrunt import 'proxmox_virtual_environment_vm.k8s[0]' pve/1801
> terragrunt import 'proxmox_virtual_environment_vm.k8s[1]' pve/1802

> Question3: What gives you block *generate* in file *root.hcl*? 
> Answer: Block *generate* is used to (re)create file *provider.tf* according code
> generate "provider" {
>  path      = "provider.tf"
>  if_exists = "overwrite_terragrunt"
>  contents  = <<EOF
> provider "proxmox" {}
> EOF

> Question4: What gives you block *include* in file *terragrunt.hcl*
> Block *include* is used to find file *root.hcl* in parent folder according code
> include "root" {
>   path = find_in_parent_folders("root.hcl")
> }

> Question5: why *pool_id* is written in folder of each student and not written in file *root.hcl*
> Answer: File *root.hcl* in root-folder has setting for each student.
> That's why block of code *pool_id* is written in folder of each student

## Task3

>Question1: Why are the *sandbox* and *k8s* hosts numbered in pairs (n, n+1) while *ws* and *k3s* use the plain *student_id*?
>Answer: 
>**ws** == work station (or workshop) Ansible
>**k3s** == Kubernetes (light version)
>**k8s** == Kubernetes
>Sandbox, k8s demand 2 virtual machines (for each program) while ws and k3s demand just 1 virtual machine (for each program)

>Question2: Why does each student need a separate **VMID** block and a separate **pool** — and which of the two is the hard limit?
>Answer:
>**VMID** == virtual machine ID
>A **pool** is used for organisation in the Proxmox web interface (to keep students' machines from mixing into a single list) and to manage >access permissions. A separate **VMID** range prevents ID conflicts between different students machines.
>Hard limit is VMID because 2 virtual machines cannot exist in the same VMID.

>Question3: Why does *apply* fail if you leave out *pool_id*?
>Answer:
>1)**At the OpenTofu code level:** The pool_id variable is declared in *variables.tf* as a required variable (without a default value), so the >code will not run without it.
>2)**At the Proxmox permissions level:** student account (student1@pve) only has permissions to create and modify virtual machines inside >assigned pool (student-01). If you try to provision a machine without a pool (in the cluster root) or inside another pool, Proxmox will >reject the operation with a permission error (Permission check failed).

>Question4: **root** login with a password works even though neither the LXC template nor the Debian cloud image allows it by default. Name >the two files involved.
>Answer: By default, Debian/Ubuntu images disable SSH root login via password for security reasons (PermitRootLogin prohibit-password). To >enable it automatically during provisioning, the module uses initialization scripts/configurations 

>Question5: The VMs get their addresses from cloud-init, declared in the code — not from DHCP. Show it in the Proxmox UI 
>(the Cloud-Init tab of a clone) and compare the IPs OpenTofu reports with the ones you declared.
>Answer: I couldn't open ProxmoxUI bit potentially I could see similar info like in command *tofu output*
