## Preparation

> Install OpenTofu and Terragrunt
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
```

> Solve problems with zip-files, installing tofu and terra grunt on arm64
```bash
sudo apt install unzip

H="github.com"; P="gruntwork-io/terragrunt/releases/latest/download/terragrunt_linux_arm64"
curl -fsSL -o ~/bin/terragrunt "https://$H/$P" && chmod +x ~/bin/terragrunt && terragrunt --version

GH=$(printf 'git%s.com' 'hub')
TOFU_URL=$(curl -fsSL "https://api.$GH/repos/opentofu/opentofu/releases/latest" | grep -o 'https://[^"]*tofu_[^"]*linux_arm64\.zip' | head -1)
curl -fsSL -o /tmp/tofu.zip "$TOFU_URL" && unzip -oq /tmp/tofu.zip -d /tmp/tofu_x && install -m755 /tmp/tofu_x/tofu ~/bin/tofu && rm -rf /tmp/tofu.zip /tmp/tofu_x && tofu version
```
## Task1
```bash
cd /home/user
```

> Create folder tofu-hw1 and file version.tf
```bash
mkdir -p ~/tofu-hw1 && cd ~/tofu-hw1

cat << 'EOF' > versions.tf
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.5.2"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.6.3"
    }
  }
}
EOF
```

> Created fle main.tf which generate random name (random_pet) and write it in file local_file
```bash
cat << 'EOF' > main.tf
resource "random_pet" "pet" {
  length    = 2
  separator = "-"
}

resource "local_file" "output" {
  content  = "Generated pet name: ${random_pet.pet.id}\n"
  filename = "${path.module}/pet.txt"
}
EOF
```

> Run commands
```bash
tofu init
tofu fmt
tofu validate
tofu plan
tofu apply
```
> tofu init - OpenTofu has been successfully initialized!
> tofu fmt - standardise all config-files to single style of design
> tofu validate - The configuration is valid
> tofu plan - description of execution plan (File will be created, any pet will be written in this file)
> tofu apply - accept of execution plan (Enter a value: yes) Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
> check result
```bash
ls
cat pet.txt
```
> Run command *tofu apply* again
```bash
tofu apply
```
> As a result we have messages 
> "No changes. Your infrastructure matches the configuration."
> "Apply complete! Resources: 0 added, 0 changed, 0 destroyed."
> Command *tofu apply* showed us how Idempotency works.
> We did no changes in file "main.tf"
> We can write command *tofu apply* multiple times
> but we will not fill in hardware space will with new copies of file pet.txt

> Run commands
```bash
tofu state list
tofu state show random_pet.pet
tofu state show local_file.output
cat terraform.tfstate
```
> *tofu state list* - show us list of tracked files
> *tofu state show random_pet.pet* - show us info about random.pet.pet (almost like *cat main.tf*)
> *tofu state show local_file.output* - show us info about local_file.output
> *cat terraform.tfstate* - show us config info (including info about random_pet.pet and local_file.output)

> Run command
```bash
tofu destroy
```
> # local_file.output will be destroyed
> # random_pet.pet will be destroyed
> Plan: 0 to add, 0 to change, 2 to destroy.
> Do you really want to destroy all resources? (Enter a value: yes)
> Destroy complete! Resources: 2 destroyed.
> 
> Add  a .gitignore that excludes .terraform/, terraform.tfstate* and .terragrunt-cache/
```bash
cd /home/user/sa.it-academy.by
git checkout md-sa2-37-26
cat .gitignore
```
> We have yet .terraform* , .terragrunt* , terraform.tfstate* in file .gitignore
> There is no sense to add .terraform/, terraform.tfstate* and .terragrunt-cache/ again
> In other case we could write in additional code
```bash
cat << 'EOF' > .gitignore
.terraform/
.terraform.tfstate*
.terragrunt-cache/
EOF
```
## Task 2
> Recreate file versions.tf (like in Task1)

```bash
cd /home/user
mkdir -p ~/tofu-hw2 && cd ~/tofu-hw2

cat << 'EOF' > versions.tf
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.5.2"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.6.3"
    }
  }
}
EOF
```

> Created file variables.tf with error-message and secret token
```bash
cat << 'EOF' > variables.tf
variable "pet_length" {
  description = "Number of words in the generated pet name"
  type        = number
  default     = 2
}

variable "pet_separator" {
  description = "Separator between words in pet name"
  type        = string
  default     = "-"
}

variable "file_prefix" {
  description = "Prefix for generated file names"
  type        = string
  default     = "server"
}

variable "file_count" {
  description = "Number of files to generate (must be between 1 and 5)"
  type        = number
  default     = 2

  validation {
    condition     = var.file_count >= 1 && var.file_count <= 5
    error_message = "The file_count value must be between 1 and 5."
  }
}

variable "secret_token" {
  description = "Sensitive token written into the configuration files"
  type        = string
  sensitive   = true
  default     = "super-secret-default-token"
}
EOF
```

> Add code-block *locals* in new file main.tf with one computed value
```bash
cat << 'EOF' > main.tf
locals {
  # COMPUTED VALUE: UNITE PREFIX AND PET NAME
  base_identifier = "${var.file_prefix}-${random_pet.pet.id}"
  file_header     = "=== Config for ${upper(local.base_identifier)} ==="
}

resource "random_pet" "pet" {
  length    = var.pet_length
  separator = var.pet_separator
}

resource "local_file" "config_files" {
  count    = var.file_count
  filename = "${path.module}/output/${local.base_identifier}-${count.index + 1}.txt"
  content  = <<-EOT
    ${local.file_header}
    Instance index: ${count.index + 1} of ${var.file_count}
    Secret token: ${var.secret_token}
  EOT
}
EOF
```

> Create outputs.tf
```bash
cat << 'EOF' > outputs.tf
output "generated_pet_name" {
  description = "The generated random pet name"
  value       = random_pet.pet.id
}

output "computed_identifier" {
  description = "Computed base identifier from locals"
  value       = local.base_identifier
}

output "created_files" {
  description = "List of paths to the created files"
  value       = local_file.config_files[*].filename
}

output "masked_secret" {
  description = "Sensitive variable output (will be hidden in CLI)"
  value       = var.secret_token
  sensitive   = true
}
EOF
```

> Create terraform.tfvars.example with secret-token
```bash
cat << 'EOF' > terraform.tfvars.example
pet_length    = 3
pet_separator = "_"
file_prefix   = "app"
file_count    = 2
secret_token  = "THIS-IS-VALUE-OF-SECRET-TOKEN"
EOF
```

> init ToFu
```bash
tofu init
```
> OpenTofu has been successfully initialized!


> check block "Validation" (where file_count=10 and out of range 1..5)
```bash
tofu plan -var="file_count=10"
```
> Got error message (as planned) "Error: Invalid value for variable"


> 3 ways to tranfer value
```bash
cp terraform.tfvars.example terraform.tfvars

# Way 1: through terraform.tfvars - read from file (low priority)
tofu plan

# Way 2: through value  TF_VAR_ (will redefine value from .tfvars) - override through environment value(s) (middle priority)
export TF_VAR_file_prefix="env-prefix"
tofu plan

# Way 3: through flag -var (has high priority and will redefine .tfvars, and TF_VAR_) - through command line arguments (high priority)
tofu apply -var="file_prefix=cli-prefix" -var="secret_token=my-top-secret-123"
```
> Way 1 - Plan: 3 to add, 0 to change, 0 to destroy.
> Way 2 - short results
> OpenTofu will perform the following actions: 
> # local_file.config_files[0] must be replaced,  
> # local_file.config_files[1] must be replaced
> Way 3 - Enter a value: yes Apply complete! Resources: 3 added, 0 changed, 0 destroyed.



>View results
```bash
tofu output
```
>computed_identifier = "cli-prefix-safely_eminent_gazelle"
>created_files = [
>  "./output/cli-prefix-safely_eminent_gazelle-1.txt",
>  "./output/cli-prefix-safely_eminent_gazelle-2.txt",
>]
>generated_pet_name = "safely_eminent_gazelle"
>masked_secret = <sensitive>




> Plan diff - update in place
```bash
tofu plan -var="file_prefix=cli-prefix" -var="file_count=3"
```
> Plan: 3 to add, 0 to change, 2 to destroy.



> Plan diff - replace
```bash
tofu plan -var="file_prefix=new-prefix"
```
> Plan: 2 to add, 0 to change, 2 to destroy.

## Task 3
> Create folders 
```bash
mkdir -p ~/tofu-hw3/modules/config-file && cd ~/tofu-hw3
```

> Create file modules/config-file/versions.tf
> This file describe minimal versions of providers *local* and *random*
```bash
cat << 'EOF' > modules/config-file/versions.tf
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = ">= 2.5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.6.0"
    }
  }
}
EOF
```

> Create file modules/config-file/variables.tf
> This file describe environments (dev, prod, stage), quantity of creating replicas, length of *pet_length* value
```bash
cat << 'EOF' > modules/config-file/variables.tf
variable "environment" {
  description = "Environment name (e.g. dev, stage, prod)"
  type        = string
}

variable "pet_length" {
  description = "Number of words in the generated pet name"
  type        = number
  default     = 2
}

variable "output_dir" {
  description = "Directory where the generated config file will be saved"
  type        = string
}

variable "replicas" {
  description = "Number of replica entries in the config"
  type        = number
  default     = 1
}
EOF
```

> Create file modules/config-file/main.tf
> This file is like a program. It creates resources "random_pet" and "local_file" and writes them to memory
```bash
cat << 'EOF' > modules/config-file/main.tf
resource "random_pet" "this" {
  length    = var.pet_length
  separator = "-"
}

resource "local_file" "config" {
  filename = "${var.output_dir}/${var.environment}-${random_pet.this.id}.conf"
  content  = <<-EOT
    environment = "${var.environment}"
    instance_id = "${random_pet.this.id}"
    replicas    = ${var.replicas}
  EOT
}
EOF
```

> Create file modules/config-file/outputs.tf
> This file shows result of work 
```bash
cat << 'EOF' > modules/config-file/outputs.tf
output "file_path" {
  description = "Path to the generated configuration file"
  value       = local_file.config.filename
}

output "pet_id" {
  description = "Generated random pet ID for this environment"
  value       = random_pet.this.id
}
EOF
```

> Create file versions.tf for further work with ToFu in parent-folder ~/tofu-hw3/
> This file download plugins of provides in .terraform/ (it happens when command *tofu init* executed)
```bash
cd ~/tofu-hw3/
cat << 'EOF' > versions.tf
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.5.2"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.6.3"
    }
  }
}
EOF
```
> Create variables.tf for further work with ToFu in parent-folder ~/tofu-hw3/
> Describe work in **dev**, **stage** and **prod** environments
```bash
cd ~/tofu-hw3/
cat << 'EOF' > variables.tf
variable "environments" {
  description = "Map of environments with their specific configurations"
  type = map(object({
    pet_length = number
    replicas   = number
  }))
  default = {
    dev = {
      pet_length = 2
      replicas   = 1
    }
    stage = {
      pet_length = 2
      replicas   = 2
    }
    prod = {
      pet_length = 3
      replicas   = 5
    }
  }
}
EOF
```

> Create main.tf for further work with ToFu in parent-folder ~/tofu-hw3/
> Executive file (link to for_each to execute code for each environment (dev, prod, stage) in file variables.tf). 
```bash
cd ~/tofu-hw3/
cat << 'EOF' > main.tf
module "env_config" {
  for_each = var.environments
  source   = "./modules/config-file"

  environment = each.key
  pet_length  = each.value.pet_length
  replicas    = each.value.replicas
  output_dir  = "${path.module}/output"
}
EOF
```

> Create outputs.tf for further work with ToFu in parent-folder ~/tofu-hw3/
> File shows on colsole info (it happens when command *tofu output* executed)
```bash
cat << 'EOF' > outputs.tf
output "generated_files" {
  description = "Map of environment names to their generated file paths"
  value       = { for env, mod in module.env_config : env => mod.file_path }
}

output "generated_pet_ids" {
  description = "Map of environment names to their generated pet IDs"
  value       = { for env, mod in module.env_config : env => mod.pet_id }
}
EOF
```

> Create main.tf for further work with ToFu in folder ~/tofu-hw3/modules/config-file/
> (It was work on mistake)
```bash
cat << 'EOF' > modules/config-file/main.tf
resource "random_pet" "this" {
  length    = var.pet_length
  separator = "-"
}

resource "local_file" "config" {
  filename = "${var.output_dir}/${var.environment}-${random_pet.this.id}.conf"
  content  = <<-EOT
    environment = "${var.environment}"
    instance_id = "${random_pet.this.id}"
    replicas    = ${var.replicas}
  EOT
}
EOF
```

>Run commands
```bash
tofu init
tofu fmt -recursive
tofu validate
tofu apply
```
>Check in created files
```bash
tofu output
ls -la output/
```

> *When using modules is good idea*
> 1) I don't repeat code for each environment (dev, stage, prod)
> 2) Hide secret-tokens
> 3) All options for environment are created according single template

> *When using modules is bad idea*
> 1) I use one environment (not 2, 3 or more)
