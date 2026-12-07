## 05.IasC.Terraform.and.Terragrunt/
1. README.md
2. .gitignore
3. assignment1/
*     ├── versions.tf
*     └── main.tf
4. assignment2/
*     ├── versions.tf
*     ├── variables.tf
*     ├── locals.tf
*     ├── main.tf
*     ├── outputs.tf
*     └── terraform.tfvars.example
5. assignment3/
*     ├── versions.tf
*     ├── main.tf
*     ├── outputs.tf
*     └── modules/
*         └── config-file/
*             ├── variables.tf
*             ├── main.tf
*             └── outputs.tf
6. assignment4/
*     ├── root.hcl
*     └── live/
-         ├── dev/terragrunt.hcl
-         └── prod/terragrunt.hcl
7. assignment5/
*     └── .github/workflows/tofu-ci.yml
8. assignment6/
*     ├── versions.tf
*     ├── variables.tf
*     └── main.tf

# Initial configuration and state
## create file: assignment1/versions.tf
``` bash!
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
```
## create file: assignment1/main.tf
``` bash!
resource "random_pet" "generated_name" {
  length    = 3
  separator = "-"
}

resource "local_file" "output_file" {
  filename = "${path.module}/generated_name.txt"
  content  = random_pet.generated_name.id
}
```

# running commands and explaining them
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu init

Initializing the backend...

Initializing provider plugins...
- Finding hashicorp/random versions matching "~> 3.6"...
- Finding hashicorp/local versions matching "~> 2.5"...
- Installing hashicorp/random v3.9.1...
- Installing hashicorp/local v2.9.1...
- Installed hashicorp/local v2.9.1 (signed, key ID 0C0AF313E5FD9F80)
- Installed hashicorp/random v3.9.1 (signed, key ID 0C0AF313E5FD9F80)

Providers are signed by their developers.
If you'd like to know more about provider signing, you can read about it here:
https://opentofu.org/docs/cli/plugins/signing/

OpenTofu has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that OpenTofu can guarantee to make the same selections by default when
you run "tofu init" in the future.

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu fmt
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu validate
Success! The configuration is valid.
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu plan

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following
symbols:
  + create

OpenTofu will perform the following actions:

  # local_file.output_file will be created
  + resource "local_file" "output_file" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = "./generated_name.txt"
      + id                   = (known after apply)
    }

  # random_pet.generated_name will be created
  + resource "random_pet" "generated_name" {
      + id        = (known after apply)
      + length    = 3
      + separator = "-"
    }

Plan: 2 to add, 0 to change, 0 to destroy.

─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

Note: You didn't use the -out option to save this plan, so OpenTofu can't guarantee to take exactly these actions if you run "tofu
apply" now.
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu apply

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following
symbols:
  + create

OpenTofu will perform the following actions:

  # local_file.output_file will be created
  + resource "local_file" "output_file" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = "./generated_name.txt"
      + id                   = (known after apply)
    }

  # random_pet.generated_name will be created
  + resource "random_pet" "generated_name" {
      + id        = (known after apply)
      + length    = 3
      + separator = "-"
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Do you want to perform these actions?
  OpenTofu will perform the actions described above.
  Only 'yes' will be accepted to approve.
  Enter a value: yes

random_pet.generated_name: Creating...
random_pet.generated_name: Creation complete after 0s [id=duly-distinct-phoenix]
local_file.output_file: Creating...
local_file.output_file: Creation complete after 0s [id=53add300ce786d6fec673cadf638ba8a1c175f78]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu apply
random_pet.generated_name: Refreshing state... [id=duly-distinct-phoenix]
local_file.output_file: Refreshing state... [id=53add300ce786d6fec673cadf638ba8a1c175f78]

No changes. Your infrastructure matches the configuration.

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
```
# Evidence for the report: files plan.txt and apply.txt they will be attached

# идемпотентность
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu apply
random_pet.generated_name: Refreshing state... [id=duly-distinct-phoenix]
local_file.output_file: Refreshing state... [id=53add300ce786d6fec673cadf638ba8a1c175f78]

No changes. Your infrastructure matches the configuration.

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
```
# state inspection
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu state list
local_file.output_file
random_pet.generated_name
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu state show random_pet.generated_name
# random_pet.generated_name:
resource "random_pet" "generated_name" {
    id        = "duly-distinct-phoenix"
    length    = 3
    separator = "-"
}
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu state show local_file.output_file
# local_file.output_file:
resource "local_file" "output_file" {
    content              = "duly-distinct-phoenix"
    content_base64sha256 = "hdHRUkGZ6mJnjJcUn7bEkmaxO57WrNvrNU+I9xHa+ok="
    content_base64sha512 = "KZpFVST0fbTHz8CGKbREXBQEgCYKaF4CoZ+Q3B5iq475tlBV4Y/kF0O1HE5QhBDvXF/JybGNnxMbd87nUNSqHw=="
    content_md5          = "650f10edc0faf5e7f9e8b3194cc4c428"
    content_sha1         = "53add300ce786d6fec673cadf638ba8a1c175f78"
    content_sha256       = "85d1d1524199ea62678c97149fb6c49266b13b9ed6acdbeb354f88f711dafa89"
    content_sha512       = "299a455524f47db4c7cfc08629b4445c140480260a685e02a19f90dc1e62ab8ef9b65055e18fe41743b51c4e508410ef5c5fc9c9b18d9f131b77cee750d4aa1f"
    directory_permission = "0777"
    file_permission      = "0777"
    filename             = "./generated_name.txt"
    id                   = "53add300ce786d6fec673cadf638ba8a1c175f78"
}
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ cat terraform.tfstate
{
  "version": 4,
  "terraform_version": "1.13.11",
  "serial": 1,
  "lineage": "35808e52-ab83-249b-2046-988013fcde01",
  "outputs": {},
  "resources": [
    {
      "mode": "managed",
      "type": "local_file",
      "name": "output_file",
      "provider": "provider[\"registry.opentofu.org/hashicorp/local\"]",
      "instances": [
        {
          "schema_version": 0,
          "attributes": {
            "content": "duly-distinct-phoenix",
            "content_base64": null,
            "content_base64sha256": "hdHRUkGZ6mJnjJcUn7bEkmaxO57WrNvrNU+I9xHa+ok=",
            "content_base64sha512": "KZpFVST0fbTHz8CGKbREXBQEgCYKaF4CoZ+Q3B5iq475tlBV4Y/kF0O1HE5QhBDvXF/JybGNnxMbd87nUNSqHw==",
            "content_md5": "650f10edc0faf5e7f9e8b3194cc4c428",
            "content_sha1": "53add300ce786d6fec673cadf638ba8a1c175f78",
            "content_sha256": "85d1d1524199ea62678c97149fb6c49266b13b9ed6acdbeb354f88f711dafa89",
            "content_sha512": "299a455524f47db4c7cfc08629b4445c140480260a685e02a19f90dc1e62ab8ef9b65055e18fe41743b51c4e508410ef5c5fc9c9b18d9f131b77cee750d4aa1f",
            "directory_permission": "0777",
            "file_permission": "0777",
            "filename": "./generated_name.txt",
            "id": "53add300ce786d6fec673cadf638ba8a1c175f78",
            "sensitive_content": null,
            "source": null
          },
          "sensitive_attributes": [
            [
              {
                "type": "get_attr",
                "value": "sensitive_content"
              }
            ]
          ],
          "dependencies": [
            "random_pet.generated_name"
          ]
        }
      ]
    },
    {
      "mode": "managed",
      "type": "random_pet",
      "name": "generated_name",
      "provider": "provider[\"registry.opentofu.org/hashicorp/random\"]",
      "instances": [
        {
          "schema_version": 0,
          "attributes": {
            "id": "duly-distinct-phoenix",
            "keepers": null,
            "length": 3,
            "prefix": null,
            "separator": "-"
          },
          "sensitive_attributes": []
        }
      ]
    }
  ],
  "check_results": null
}
```
# destroy
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ tofu destroy
random_pet.generated_name: Refreshing state... [id=duly-distinct-phoenix]
local_file.output_file: Refreshing state... [id=53add300ce786d6fec673cadf638ba8a1c175f78]

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following
symbols:
  - destroy

OpenTofu will perform the following actions:

  # local_file.output_file will be destroyed
  - resource "local_file" "output_file" {
      - content              = "duly-distinct-phoenix" -> null
      - content_base64sha256 = "hdHRUkGZ6mJnjJcUn7bEkmaxO57WrNvrNU+I9xHa+ok=" -> null
      - content_base64sha512 = "KZpFVST0fbTHz8CGKbREXBQEgCYKaF4CoZ+Q3B5iq475tlBV4Y/kF0O1HE5QhBDvXF/JybGNnxMbd87nUNSqHw==" -> null
      - content_md5          = "650f10edc0faf5e7f9e8b3194cc4c428" -> null
      - content_sha1         = "53add300ce786d6fec673cadf638ba8a1c175f78" -> null
      - content_sha256       = "85d1d1524199ea62678c97149fb6c49266b13b9ed6acdbeb354f88f711dafa89" -> null
      - content_sha512       = "299a455524f47db4c7cfc08629b4445c140480260a685e02a19f90dc1e62ab8ef9b65055e18fe41743b51c4e508410ef5c5fc9c9b18d9f131b77cee750d4aa1f" -> null
      - directory_permission = "0777" -> null
      - file_permission      = "0777" -> null
      - filename             = "./generated_name.txt" -> null
      - id                   = "53add300ce786d6fec673cadf638ba8a1c175f78" -> null
    }

  # random_pet.generated_name will be destroyed
  - resource "random_pet" "generated_name" {
      - id        = "duly-distinct-phoenix" -> null
      - length    = 3 -> null
      - separator = "-" -> null
    }

Plan: 0 to add, 0 to change, 2 to destroy.

Do you really want to destroy all resources?
  OpenTofu will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: yes

local_file.output_file: Destroying... [id=53add300ce786d6fec673cadf638ba8a1c175f78]
local_file.output_file: Destruction complete after 0s
random_pet.generated_name: Destroying... [id=duly-distinct-phoenix]
random_pet.generated_name: Destruction complete after 0s

Destroy complete! Resources: 2 destroyed.
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment1$ ls generated_name.txt
ls: cannot access 'generated_name.txt': No such file or directory
```
# .gitignore and structure
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt$ nano .gitignore
```
``` bash!
.terraform/
*.tfstate
*.tfstate.*
.terraform.lock.hcl.bak
.terragrunt-cache/
generated_name.txt
*.tfplan
plan.txt
apply.txt
*.tfvars
!*.tfvars.example
.env
```
# Task 2 — Variables, outputs, locals
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt$ cd assignment2
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ ls
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ nano versions.tf
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ nano variables.tf
```
## assignment2/versions.tf
``` bash!
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
```
## assignment2/variables.tf
``` bash!
variable "file_name" {
  description = "Name of the generated output file"
  type        = string
  default     = "generated_name.txt"

  validation {
    condition     = can(regex("^[a-z0-9_-]+\\.txt$", var.file_name))
    error_message = "file_name must end in .txt and contain only lowercase letters, digits, underscores, or hyphens."
  }
}

variable "pet_length" {
  description = "Number of words in the generated pet name"
  type        = number
  default     = 3

  validation {
    condition     = var.pet_length >= 2 && var.pet_length <= 5
    error_message = "pet_length must be between 2 and 5."
  }
}

variable "secret_token" {
  description = "Example sensitive value"
  type        = string
  sensitive   = true
  default     = "change-me-in-real-life"
}

variable "environment" {
  description = "Deployment environment label"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be one of: dev, stage, prod."
  }
}
```
## demonstration of a validation error
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu plan -var="environment=qa"
╷
│ Error: Inconsistent dependency lock file
│ 
│ The following dependency selections recorded in the lock file are inconsistent with the current configuration:
│   - provider registry.opentofu.org/hashicorp/local: required by this configuration but no version is selected
│   - provider registry.opentofu.org/hashicorp/random: required by this configuration but no version is selected
│ 
│ To make the initial dependency selections that will initialize the dependency lock file, run:
│   tofu init
╵
```
## sensitive
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu plan
╷
│ Error: Inconsistent dependency lock file
│ 
│ The following dependency selections recorded in the lock file are inconsistent with the current configuration:
│   - provider registry.opentofu.org/hashicorp/local: required by this configuration but no version is selected
│   - provider registry.opentofu.org/hashicorp/random: required by this configuration but no version is selected
│ 
│ To make the initial dependency selections that will initialize the dependency lock file, run:
│   tofu init
╵
```
## assignment2/locals.tf
### output_name — a value calculated from two variables. Note that local_file does not create parent directories; therefore, including a subdirectory like dev/ in the path would result in a "no such file or directory" error. For this reason, the environment is incorporated into the filename rather than the path.
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ nano locals.tf
locals {
  output_name       = "${var.environment}-${var.file_name}"
  content_preview   = "pet-length=${var.pet_length}; env=${var.environment}"
  safe_display_name = upper(replace(var.file_name, ".txt", ""))
}
```
## assignment2/main.tf
``` bash!
resource "random_pet" "generated_name" {
  length    = var.pet_length
  separator = "-"
}

resource "local_file" "output_file" {
  filename = "${path.module}/${local.output_name}"
  content  = <<-EOT
    pet=${random_pet.generated_name.id}
    env=${var.environment}
    preview=${local.content_preview}
  EOT
}
```
## assignment2/outputs.tf
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ nano outputs.tf
output "pet_name" {
  description = "The generated random pet name"
  value       = random_pet.generated_name.id
}

output "file_path" {
  description = "Absolute path of the written file"
  value       = local_file.output_file.filename
}

output "file_content" {
  description = "Content written into the file"
  value       = local_file.output_file.content
}

output "environment_label" {
  description = "Environment used for this run"
  value       = var.environment
}

output "secret_token" {
  description = "Sensitive example; redacted in CLI output"
  value       = var.secret_token
  sensitive   = true
}
```
## conclusion
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu apply
random_pet.generated_name: Refreshing state... [id=blindly-premium-gobbler]
local_file.output_file: Refreshing state... [id=aa593436c28abc1db751955b855a7d6857672f01]

No changes. Your infrastructure matches the configuration.

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

Outputs:

environment_label = "dev"
file_content = <<EOT
pet=blindly-premium-gobbler
env=dev
preview=pet-length=3; env=dev

EOT
file_path = "./dev-generated_name.txt"
pet_name = "blindly-premium-gobbler"
secret_token = <sensitive>

mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu apply
random_pet.generated_name: Refreshing state... [id=blindly-premium-gobbler]
local_file.output_file: Refreshing state... [id=aa593436c28abc1db751955b855a7d6857672f01]

No changes. Your infrastructure matches the configuration.

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

Outputs:

environment_label = "dev"
file_content = <<EOT
pet=blindly-premium-gobbler
env=dev
preview=pet-length=3; env=dev

EOT
file_path = "./dev-generated_name.txt"
pet_name = "blindly-premium-gobbler"
secret_token = <sensitive>
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu output
environment_label = "dev"
file_content = <<EOT
pet=blindly-premium-gobbler
env=dev
preview=pet-length=3; env=dev

EOT
file_path = "./dev-generated_name.txt"
pet_name = "blindly-premium-gobbler"
secret_token = <sensitive>
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu output pet_name
"blindly-premium-gobbler"
```
## assignment2/terraform.tfvars.example
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ nano terraform.tfvars.example
file_name   = "generated_name.txt"
pet_length  = 4
environment = "dev"
# secret_token = "set-me-via-TF_VAR_secret_token-or--var"
```
## three transmission methods and order of priority
# 1) -var
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu plan -var="environment=stage" -var="pet_length=2"
random_pet.generated_name: Refreshing state... [id=blindly-premium-gobbler]
local_file.output_file: Refreshing state... [id=aa593436c28abc1db751955b855a7d6857672f01]

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following
symbols:
-/+ destroy and then create replacement

OpenTofu will perform the following actions:

  # local_file.output_file must be replaced
-/+ resource "local_file" "output_file" {
      ~ content              = <<-EOT # forces replacement
            pet=blindly-premium-gobbler
            env=dev
            preview=pet-length=3; env=dev
        EOT -> (known after apply) # forces replacement
      ~ content_base64sha256 = "Hm+Pkhqdlcoca7C0NytBXkupP3rSreNRcyvwPEXXrC4=" -> (known after apply)
      ~ content_base64sha512 = "f/iB4pc9UTTVkUvUzXX4MhBs6ffsgYhQwVJ57oLSsRaidOW1k8nBrPFXbd2fQ+lc4gYyDZJDvz2b8OvrYnBtSw==" -> (known after apply)
      ~ content_md5          = "3aa3e4aa10dc87ecf26b885c49ed4a44" -> (known after apply)
      ~ content_sha1         = "aa593436c28abc1db751955b855a7d6857672f01" -> (known after apply)
      ~ content_sha256       = "1e6f8f921a9d95ca1c6bb0b4372b415e4ba93f7ad2ade351732bf03c45d7ac2e" -> (known after apply)
      ~ content_sha512       = "7ff881e2973d5134d5914bd4cd75f832106ce9f7ec818850c15279ee82d2b116a274e5b593c9c1acf1576ddd9f43e95ce206320d9243bf3d9bf0ebeb62706d4b" -> (known after apply)
      ~ filename             = "./dev-generated_name.txt" -> "./stage-generated_name.txt" # forces replacement
      ~ id                   = "aa593436c28abc1db751955b855a7d6857672f01" -> (known after apply)
        # (2 unchanged attributes hidden)
    }

  # random_pet.generated_name must be replaced
-/+ resource "random_pet" "generated_name" {
      ~ id        = "blindly-premium-gobbler" -> (known after apply)
      ~ length    = 3 -> 2 # forces replacement
        # (1 unchanged attribute hidden)
    }

Plan: 2 to add, 0 to change, 2 to destroy.

Changes to Outputs:
  ~ environment_label = "dev" -> "stage"
  ~ file_content      = <<-EOT
        pet=blindly-premium-gobbler
        env=dev
        preview=pet-length=3; env=dev
    EOT -> (known after apply)
  ~ file_path         = "./dev-generated_name.txt" -> "./stage-generated_name.txt"
  ~ pet_name          = "blindly-premium-gobbler" -> (known after apply)

─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

Note: You didn't use the -out option to save this plan, so OpenTofu can't guarantee to take exactly these actions if you run "tofu
apply" now.
```
# 2) файл tfvars
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ cp terraform.tfvars.example terraform.tfvars
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu plan -var-file="terraform.tfvars"
random_pet.generated_name: Refreshing state... [id=blindly-premium-gobbler]
local_file.output_file: Refreshing state... [id=aa593436c28abc1db751955b855a7d6857672f01]

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following
symbols:
-/+ destroy and then create replacement

OpenTofu will perform the following actions:

  # local_file.output_file must be replaced
-/+ resource "local_file" "output_file" {
      ~ content              = <<-EOT # forces replacement
            pet=blindly-premium-gobbler
            env=dev
            preview=pet-length=3; env=dev
        EOT -> (known after apply) # forces replacement
      ~ content_base64sha256 = "Hm+Pkhqdlcoca7C0NytBXkupP3rSreNRcyvwPEXXrC4=" -> (known after apply)
      ~ content_base64sha512 = "f/iB4pc9UTTVkUvUzXX4MhBs6ffsgYhQwVJ57oLSsRaidOW1k8nBrPFXbd2fQ+lc4gYyDZJDvz2b8OvrYnBtSw==" -> (known after apply)
      ~ content_md5          = "3aa3e4aa10dc87ecf26b885c49ed4a44" -> (known after apply)
      ~ content_sha1         = "aa593436c28abc1db751955b855a7d6857672f01" -> (known after apply)
      ~ content_sha256       = "1e6f8f921a9d95ca1c6bb0b4372b415e4ba93f7ad2ade351732bf03c45d7ac2e" -> (known after apply)
      ~ content_sha512       = "7ff881e2973d5134d5914bd4cd75f832106ce9f7ec818850c15279ee82d2b116a274e5b593c9c1acf1576ddd9f43e95ce206320d9243bf3d9bf0ebeb62706d4b" -> (known after apply)
      ~ id                   = "aa593436c28abc1db751955b855a7d6857672f01" -> (known after apply)
        # (3 unchanged attributes hidden)
    }

  # random_pet.generated_name must be replaced
-/+ resource "random_pet" "generated_name" {
      ~ id        = "blindly-premium-gobbler" -> (known after apply)
      ~ length    = 3 -> 4 # forces replacement
        # (1 unchanged attribute hidden)
    }

Plan: 2 to add, 0 to change, 2 to destroy.

Changes to Outputs:
  ~ file_content      = <<-EOT
        pet=blindly-premium-gobbler
        env=dev
        preview=pet-length=3; env=dev
    EOT -> (known after apply)
  ~ pet_name          = "blindly-premium-gobbler" -> (known after apply)

─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

Note: You didn't use the -out option to save this plan, so OpenTofu can't guarantee to take exactly these actions if you run "tofu
apply" now.
```
# 3) переменные окружения
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ export TF_VAR_environment="prod"
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ export TF_VAR_pet_length="5"
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment2$ tofu plan
random_pet.generated_name: Refreshing state... [id=blindly-premium-gobbler]
local_file.output_file: Refreshing state... [id=aa593436c28abc1db751955b855a7d6857672f01]

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following
symbols:
-/+ destroy and then create replacement

OpenTofu will perform the following actions:

  # local_file.output_file must be replaced
-/+ resource "local_file" "output_file" {
      ~ content              = <<-EOT # forces replacement
            pet=blindly-premium-gobbler
            env=dev
            preview=pet-length=3; env=dev
        EOT -> (known after apply) # forces replacement
      ~ content_base64sha256 = "Hm+Pkhqdlcoca7C0NytBXkupP3rSreNRcyvwPEXXrC4=" -> (known after apply)
      ~ content_base64sha512 = "f/iB4pc9UTTVkUvUzXX4MhBs6ffsgYhQwVJ57oLSsRaidOW1k8nBrPFXbd2fQ+lc4gYyDZJDvz2b8OvrYnBtSw==" -> (known after apply)
      ~ content_md5          = "3aa3e4aa10dc87ecf26b885c49ed4a44" -> (known after apply)
      ~ content_sha1         = "aa593436c28abc1db751955b855a7d6857672f01" -> (known after apply)
      ~ content_sha256       = "1e6f8f921a9d95ca1c6bb0b4372b415e4ba93f7ad2ade351732bf03c45d7ac2e" -> (known after apply)
      ~ content_sha512       = "7ff881e2973d5134d5914bd4cd75f832106ce9f7ec818850c15279ee82d2b116a274e5b593c9c1acf1576ddd9f43e95ce206320d9243bf3d9bf0ebeb62706d4b" -> (known after apply)
      ~ id                   = "aa593436c28abc1db751955b855a7d6857672f01" -> (known after apply)
        # (3 unchanged attributes hidden)
    }

  # random_pet.generated_name must be replaced
-/+ resource "random_pet" "generated_name" {
      ~ id        = "blindly-premium-gobbler" -> (known after apply)
      ~ length    = 3 -> 4 # forces replacement
        # (1 unchanged attribute hidden)
    }

Plan: 2 to add, 0 to change, 2 to destroy.

Changes to Outputs:
  ~ file_content      = <<-EOT
        pet=blindly-premium-gobbler
        env=dev
        preview=pet-length=3; env=dev
    EOT -> (known after apply)
  ~ pet_name          = "blindly-premium-gobbler" -> (known after apply)

─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

Note: You didn't use the -out option to save this plan, so OpenTofu can't guarantee to take exactly these actions if you run "tofu
apply" now.
```
# Task 3 - Modules
## assignment3/modules/config-file/variables.tf
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt$ mkdir assignment3
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt$ ls
assignment1  assignment2  assignment3
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt$ cd assignment3
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ mkdir modules
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ ls
modules
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ cd modules
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules$ mkdir config-file
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules$ ls
config-file
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules$ cd config-file
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules/config-file$ ls
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules/config-file$ nano variables.tf

variable "environment" {
  type        = string
  description = "Environment name (dev, stage, prod)"
}

variable "file_name" {
  type        = string
  description = "Output file name"
  default     = "generated_name.txt"

  validation {
    condition     = can(regex("^[a-z0-9_-]+\\.txt$", var.file_name))
    error_message = "file_name must end in .txt."
  }
}

variable "pet_length" {
  type    = number
  default = 3
}

variable "include_header" {
  type    = bool
  default = true
}
```
## assignment3/modules/config-file/main.tf
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules/config-file$ nano main.tf
resource "random_pet" "name" {
  length = var.pet_length
}

resource "local_file" "file" {
  filename = "${path.root}/${var.environment}-${var.file_name}"
  content = var.include_header ? <<-EOT
    env=${var.environment}
    pet=${random_pet.name.id}
  EOT
  : random_pet.name.id
}
```
## assignment3/modules/config-file/outputs.tf
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules/config-file$ nano outputs.tf
output "file_path" {
  value = local_file.file.filename
}

output "pet_name" {
  value = random_pet.name.id
}
```
## assignment3/versions.tf
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules/config-file$ cd ../../
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ nano versions.tf
terraform {
  required_version = ">= 1.6.0"
  required_providers {
    local  = { source = "hashicorp/local",  version = "~> 2.5" }
    random = { source = "hashicorp/random", version = "~> 3.6" }
  }
}
```
## assignment3/main.tf — three invocations via for_each
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3/modules/config-file$ cd ../../
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ nano versions.tf
locals {
  environments = {
    dev = {
      file_name      = "generated_name.txt"
      pet_length     = 2
      include_header = true
    }
    stage = {
      file_name      = "generated_name.txt"
      pet_length     = 3
      include_header = true
    }
    prod = {
      file_name      = "generated_name.txt"
      pet_length     = 5
      include_header = false
    }
  }
}

module "config_file" {
  source   = "./modules/config-file"
  for_each = local.environments

  environment    = each.key
  file_name      = each.value.file_name
  pet_length     = each.value.pet_length
  include_header = each.value.include_header
}
```
## assignment3/outputs.tf
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ nano outputs.tf
output "file_paths" {
  description = "Map of environment to file path"
  value = {
    for env, mod in module.config_file : env => mod.file_path
  }
}

output "pet_names" {
  description = "Map of environment to generated pet name"
  value = {
    for env, mod in module.config_file : env => mod.pet_name
  }
}
```

## assignment3/main.tf — three invocations via for_each
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ nano main.tf
locals {
  environments = {
    dev = {
      file_name      = "generated_name.txt"
      pet_length     = 2
      include_header = true
    }
    stage = {
      file_name      = "generated_name.txt"
      pet_length     = 3
      include_header = true
    }
    prod = {
      file_name      = "generated_name.txt"
      pet_length     = 5
      include_header = false
    }
  }
}

module "config_file" {
  source   = "./modules/config-file"
  for_each = local.environments

  environment    = each.key
  file_name      = each.value.file_name
  pet_length     = each.value.pet_length
  include_header = each.value.include_header
}
```
## tofu init
## tofu plan
## tofu apply
## tofu output
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ tofu init

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Finding hashicorp/local versions matching "~> 2.5"...
- Finding hashicorp/random versions matching "~> 3.6"...
- Installing hashicorp/random v3.9.1...
- Installing hashicorp/local v2.9.1...
- Installed hashicorp/random v3.9.1 (signed, key ID 0C0AF313E5FD9F80)
- Installed hashicorp/local v2.9.1 (signed, key ID 0C0AF313E5FD9F80)

Providers are signed by their developers.
If you'd like to know more about provider signing, you can read about it here:
https://opentofu.org/docs/cli/plugins/signing/

OpenTofu has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that OpenTofu can guarantee to make the same selections by default when
you run "tofu init" in the future.

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ tofu plan

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following
symbols:
  + create

OpenTofu will perform the following actions:

  # module.config_file["dev"].local_file.file will be created
  + resource "local_file" "file" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = "./dev-generated_name.txt"
      + id                   = (known after apply)
    }

  # module.config_file["dev"].random_pet.name will be created
  + resource "random_pet" "name" {
      + id        = (known after apply)
      + length    = 2
      + separator = "-"
    }

  # module.config_file["prod"].local_file.file will be created
  + resource "local_file" "file" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = "./prod-generated_name.txt"
      + id                   = (known after apply)
    }

  # module.config_file["prod"].random_pet.name will be created
  + resource "random_pet" "name" {
      + id        = (known after apply)
      + length    = 5
      + separator = "-"
    }

  # module.config_file["stage"].local_file.file will be created
  + resource "local_file" "file" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = "./stage-generated_name.txt"
      + id                   = (known after apply)
    }

  # module.config_file["stage"].random_pet.name will be created
  + resource "random_pet" "name" {
      + id        = (known after apply)
      + length    = 3
      + separator = "-"
    }

Plan: 6 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + file_paths = {
      + dev   = "./dev-generated_name.txt"
      + prod  = "./prod-generated_name.txt"
      + stage = "./stage-generated_name.txt"
    }
  + pet_names  = {
      + dev   = (known after apply)
      + prod  = (known after apply)
      + stage = (known after apply)
    }

─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

Note: You didn't use the -out option to save this plan, so OpenTofu can't guarantee to take exactly these actions if you run "tofu
apply" now.
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ tofu apply

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following
symbols:
  + create

OpenTofu will perform the following actions:

  # module.config_file["dev"].local_file.file will be created
  + resource "local_file" "file" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = "./dev-generated_name.txt"
      + id                   = (known after apply)
    }

  # module.config_file["dev"].random_pet.name will be created
  + resource "random_pet" "name" {
      + id        = (known after apply)
      + length    = 2
      + separator = "-"
    }

  # module.config_file["prod"].local_file.file will be created
  + resource "local_file" "file" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = "./prod-generated_name.txt"
      + id                   = (known after apply)
    }

  # module.config_file["prod"].random_pet.name will be created
  + resource "random_pet" "name" {
      + id        = (known after apply)
      + length    = 5
      + separator = "-"
    }

  # module.config_file["stage"].local_file.file will be created
  + resource "local_file" "file" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = "./stage-generated_name.txt"
      + id                   = (known after apply)
    }

  # module.config_file["stage"].random_pet.name will be created
  + resource "random_pet" "name" {
      + id        = (known after apply)
      + length    = 3
      + separator = "-"
    }

Plan: 6 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + file_paths = {
      + dev   = "./dev-generated_name.txt"
      + prod  = "./prod-generated_name.txt"
      + stage = "./stage-generated_name.txt"
    }
  + pet_names  = {
      + dev   = (known after apply)
      + prod  = (known after apply)
      + stage = (known after apply)
    }

Do you want to perform these actions?
  OpenTofu will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

module.config_file["stage"].random_pet.name: Creating...
module.config_file["dev"].random_pet.name: Creating...
module.config_file["prod"].random_pet.name: Creating...
module.config_file["stage"].random_pet.name: Creation complete after 0s [id=lovely-teaching-werewolf]
module.config_file["dev"].random_pet.name: Creation complete after 0s [id=bright-bird]
module.config_file["prod"].random_pet.name: Creation complete after 0s [id=virtually-terribly-vaguely-driven-panther]
module.config_file["prod"].local_file.file: Creating...
module.config_file["dev"].local_file.file: Creating...
module.config_file["stage"].local_file.file: Creating...
module.config_file["dev"].local_file.file: Creation complete after 0s [id=b5ce08e27d6863ef6c6f9acc64744cee2e5927a2]
module.config_file["stage"].local_file.file: Creation complete after 0s [id=d84572ab3565e7e7db1ddc52193b64f336729613]
module.config_file["prod"].local_file.file: Creation complete after 0s [id=2f57157d452c5d09f442eb3318609120ccee940e]

Apply complete! Resources: 6 added, 0 changed, 0 destroyed.

Outputs:

file_paths = {
  "dev" = "./dev-generated_name.txt"
  "prod" = "./prod-generated_name.txt"
  "stage" = "./stage-generated_name.txt"
}
pet_names = {
  "dev" = "bright-bird"
  "prod" = "virtually-terribly-vaguely-driven-panther"
  "stage" = "lovely-teaching-werewolf"
}
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment3$ tofu output
file_paths = {
  "dev" = "./dev-generated_name.txt"
  "prod" = "./prod-generated_name.txt"
  "stage" = "./stage-generated_name.txt"
}
pet_names = {
  "dev" = "bright-bird"
  "prod" = "virtually-terribly-vaguely-driven-panther"
  "stage" = "lovely-teaching-werewolf"
}
```
# Task 4 — Terragrunt
## Terragrunt is an orchestrator for OpenTofu: it eliminates boilerplate across environments and allows you to run multiple units with a single command.
## assignment4/root.hcl
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4$ nano root.hcl
locals {
  common_inputs = {
    pet_length     = 3
    include_header = true
  }
}

generate "provider" {
  path      = "providers.tf"
  if_exists = "overwrite_terragrunt"

  contents = <<-EOF
    terraform {
      required_providers {
        local  = { source = "hashicorp/local",  version = "~> 2.5" }
        random = { source = "hashicorp/random", version = "~> 3.6" }
      }
    }
  EOF
}

inputs = local.common_inputs
```
## assignment4/live/dev/terragrunt.hcl
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4$ mkdir live
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4$ cd live
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ mkdir dev
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ ls
dev
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ cd dev
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live/dev$ ls
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live/dev$ nano terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../assignment3/modules/config-file"
}

inputs = {
  environment = "dev"
  file_name   = "generated_name.txt"
  pet_length  = 2
}
```
## assignment4/live/prod/terragrunt.hcl
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ mkdir prod
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ cd prod
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live/prod$ nano terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../assignment3/modules/config-file"
}

inputs = {
  environment    = "prod"
  file_name      = "generated_name.txt"
  pet_length     = 5
  include_header = false
}
```
## launch
## `run --all` finds all `terragrunt.hcl` files below the current directory and executes the command in each unit in the correct order. One command — both environments.

## For newer versions of Terragrunt, use `terragrunt run --all ...`; for older versions (< 0.70), use `terragrunt run-all ...`.
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ terragrunt run --all plan
00:42:35.497 INFO   The following units will be run, starting with dependencies and then their dependents:
.
├── dev
╰── prod
00:42:35.498 INFO   [prod] Downloading OpenTofu/Terraform configurations from ../../assignment3/modules/config-file into ./prod/.terragrunt-cache/hRnHYQOgSKDIdFOGCdNs4Soctlw/PZI38eIuZuMs7L77MQRQXxahMfs
00:42:35.498 INFO   [dev] Downloading OpenTofu/Terraform configurations from ../../assignment3/modules/config-file into ./dev/.terragrunt-cache/Gi7uRMMtJv-FrY4GiXHYOPksyTQ/PZI38eIuZuMs7L77MQRQXxahMfs
00:42:35.514 INFO   [prod] tofu: Initializing the backend...
00:42:35.514 INFO   [prod] tofu: Initializing provider plugins...
00:42:35.514 INFO   [prod] tofu: - Finding hashicorp/random versions matching "~> 3.6"...
00:42:35.514 INFO   [prod] tofu: - Finding hashicorp/local versions matching "~> 2.5"...
00:42:35.515 INFO   [dev] tofu: Initializing the backend...
00:42:35.516 INFO   [dev] tofu: Initializing provider plugins...
00:42:35.516 INFO   [dev] tofu: - Finding hashicorp/local versions matching "~> 2.5"...
00:42:35.516 INFO   [dev] tofu: - Finding hashicorp/random versions matching "~> 3.6"...
00:42:36.752 INFO   [dev] tofu: - Installing hashicorp/random v3.9.1 to the shared cache directory...
00:42:36.779 INFO   [prod] tofu: - Installing hashicorp/random v3.9.1 to the shared cache directory...
00:42:37.081 INFO   [dev] tofu: - Installing hashicorp/local v2.9.1 to the shared cache directory...
00:42:37.081 INFO   [prod] tofu: - Installing hashicorp/local v2.9.1 to the shared cache directory...
00:42:38.352 INFO   [dev] tofu: - Installed hashicorp/random v3.9.1 (signed, key ID 0C0AF313E5FD9F80)
00:42:38.353 INFO   [dev] tofu: - Using hashicorp/random v3.9.1 from the shared cache directory
00:42:40.446 INFO   [prod] tofu: - Installed hashicorp/random v3.9.1 (signed, key ID 0C0AF313E5FD9F80)
00:42:40.446 INFO   [prod] tofu: - Using hashicorp/random v3.9.1 from the shared cache directory
00:42:41.380 INFO   [dev] tofu: - Installed hashicorp/local v2.9.1 (signed, key ID 0C0AF313E5FD9F80)
00:42:41.380 INFO   [dev] tofu: - Using hashicorp/local v2.9.1 from the shared cache directory
00:42:41.380 INFO   [dev] tofu: Providers are signed by their developers.
00:42:41.380 INFO   [dev] tofu: If you'd like to know more about provider signing, you can read about it here:
00:42:41.380 INFO   [dev] tofu: https://opentofu.org/docs/cli/plugins/signing/
00:42:41.380 INFO   [dev] tofu: OpenTofu has created a lock file .terraform.lock.hcl to record the provider
00:42:41.380 INFO   [dev] tofu: selections it made above. Include this file in your version control repository
00:42:41.380 INFO   [dev] tofu: so that OpenTofu can guarantee to make the same selections by default when
00:42:41.380 INFO   [dev] tofu: you run "tofu init" in the future.
00:42:41.380 INFO   [dev] tofu: OpenTofu has been successfully initialized!
00:42:41.380 INFO   [dev] tofu: 
00:42:41.380 INFO   [dev] tofu: You may now begin working with OpenTofu. Try running "tofu plan" to see
00:42:41.380 INFO   [dev] tofu: any changes that are required for your infrastructure. All OpenTofu commands
00:42:41.380 INFO   [dev] tofu: should now work.
00:42:41.380 INFO   [dev] tofu: If you ever set or change modules or backend configuration for OpenTofu,
00:42:41.380 INFO   [dev] tofu: rerun this command to reinitialize your working directory. If you forget, other
00:42:41.380 INFO   [dev] tofu: commands will detect it and remind you to do so if necessary.
00:42:41.501 STDOUT [dev] tofu: OpenTofu used the selected providers to generate the following execution
00:42:41.501 STDOUT [dev] tofu: plan. Resource actions are indicated with the following symbols:
00:42:41.501 STDOUT [dev] tofu:   + create
00:42:41.501 STDOUT [dev] tofu: OpenTofu will perform the following actions:
00:42:41.501 STDOUT [dev] tofu:   # local_file.file will be created
00:42:41.501 STDOUT [dev] tofu:   + resource "local_file" "file" {
00:42:41.501 STDOUT [dev] tofu:       + content              = (known after apply)
00:42:41.501 STDOUT [dev] tofu:       + content_base64sha256 = (known after apply)
00:42:41.501 STDOUT [dev] tofu:       + content_base64sha512 = (known after apply)
00:42:41.501 STDOUT [dev] tofu:       + content_md5          = (known after apply)
00:42:41.501 STDOUT [dev] tofu:       + content_sha1         = (known after apply)
00:42:41.501 STDOUT [dev] tofu:       + content_sha256       = (known after apply)
00:42:41.501 STDOUT [dev] tofu:       + content_sha512       = (known after apply)
00:42:41.501 STDOUT [dev] tofu:       + directory_permission = "0777"
00:42:41.501 STDOUT [dev] tofu:       + file_permission      = "0777"
00:42:41.501 STDOUT [dev] tofu:       + filename             = "./prod-generated_name.txt"
00:42:41.501 STDOUT [dev] tofu:       + id                   = (known after apply)
00:42:41.501 STDOUT [dev] tofu:     }
00:42:41.501 STDOUT [dev] tofu:   # random_pet.name will be created
00:42:41.501 STDOUT [dev] tofu:   + resource "random_pet" "name" {
00:42:41.501 STDOUT [dev] tofu:       + id        = (known after apply)
00:42:41.501 STDOUT [dev] tofu:       + length    = 5
00:42:41.501 STDOUT [dev] tofu:       + separator = "-"
00:42:41.501 STDOUT [dev] tofu:     }
00:42:41.501 STDOUT [dev] tofu: Plan: 2 to add, 0 to change, 0 to destroy.
00:42:41.501 STDOUT [dev] tofu: 
00:42:41.501 STDOUT [dev] tofu: Changes to Outputs:
00:42:41.501 STDOUT [dev] tofu:   + file_path = "./prod-generated_name.txt"
00:42:41.501 STDOUT [dev] tofu:   + pet_name  = (known after apply)
00:42:41.501 STDOUT [dev] tofu: 
00:42:41.501 STDOUT [dev] tofu: ─────────────────────────────────────────────────────────────────────────────
00:42:41.501 STDOUT [dev] tofu: Note: You didn't use the -out option to save this plan, so OpenTofu can't
00:42:41.501 STDOUT [dev] tofu: guarantee to take exactly these actions if you run "tofu apply" now.
00:42:43.446 INFO   [prod] tofu: - Installed hashicorp/local v2.9.1 (signed, key ID 0C0AF313E5FD9F80)
00:42:43.446 INFO   [prod] tofu: - Using hashicorp/local v2.9.1 from the shared cache directory
00:42:43.446 INFO   [prod] tofu: Providers are signed by their developers.
00:42:43.446 INFO   [prod] tofu: If you'd like to know more about provider signing, you can read about it here:
00:42:43.446 INFO   [prod] tofu: https://opentofu.org/docs/cli/plugins/signing/
00:42:43.446 INFO   [prod] tofu: OpenTofu has created a lock file .terraform.lock.hcl to record the provider
00:42:43.446 INFO   [prod] tofu: selections it made above. Include this file in your version control repository
00:42:43.446 INFO   [prod] tofu: so that OpenTofu can guarantee to make the same selections by default when
00:42:43.446 INFO   [prod] tofu: you run "tofu init" in the future.
00:42:43.446 INFO   [prod] tofu: OpenTofu has been successfully initialized!
00:42:43.446 INFO   [prod] tofu: 
00:42:43.446 INFO   [prod] tofu: You may now begin working with OpenTofu. Try running "tofu plan" to see
00:42:43.446 INFO   [prod] tofu: any changes that are required for your infrastructure. All OpenTofu commands
00:42:43.446 INFO   [prod] tofu: should now work.
00:42:43.446 INFO   [prod] tofu: If you ever set or change modules or backend configuration for OpenTofu,
00:42:43.446 INFO   [prod] tofu: rerun this command to reinitialize your working directory. If you forget, other
00:42:43.446 INFO   [prod] tofu: commands will detect it and remind you to do so if necessary.
00:42:43.552 STDOUT [prod] tofu: OpenTofu used the selected providers to generate the following execution
00:42:43.552 STDOUT [prod] tofu: plan. Resource actions are indicated with the following symbols:
00:42:43.552 STDOUT [prod] tofu:   + create
00:42:43.552 STDOUT [prod] tofu: OpenTofu will perform the following actions:
00:42:43.552 STDOUT [prod] tofu:   # local_file.file will be created
00:42:43.552 STDOUT [prod] tofu:   + resource "local_file" "file" {
00:42:43.552 STDOUT [prod] tofu:       + content              = (known after apply)
00:42:43.552 STDOUT [prod] tofu:       + content_base64sha256 = (known after apply)
00:42:43.552 STDOUT [prod] tofu:       + content_base64sha512 = (known after apply)
00:42:43.552 STDOUT [prod] tofu:       + content_md5          = (known after apply)
00:42:43.552 STDOUT [prod] tofu:       + content_sha1         = (known after apply)
00:42:43.552 STDOUT [prod] tofu:       + content_sha256       = (known after apply)
00:42:43.552 STDOUT [prod] tofu:       + content_sha512       = (known after apply)
00:42:43.552 STDOUT [prod] tofu:       + directory_permission = "0777"
00:42:43.552 STDOUT [prod] tofu:       + file_permission      = "0777"
00:42:43.552 STDOUT [prod] tofu:       + filename             = "./prod-generated_name.txt"
00:42:43.552 STDOUT [prod] tofu:       + id                   = (known after apply)
00:42:43.552 STDOUT [prod] tofu:     }
00:42:43.552 STDOUT [prod] tofu:   # random_pet.name will be created
00:42:43.552 STDOUT [prod] tofu:   + resource "random_pet" "name" {
00:42:43.552 STDOUT [prod] tofu:       + id        = (known after apply)
00:42:43.552 STDOUT [prod] tofu:       + length    = 5
00:42:43.552 STDOUT [prod] tofu:       + separator = "-"
00:42:43.552 STDOUT [prod] tofu:     }
00:42:43.552 STDOUT [prod] tofu: Plan: 2 to add, 0 to change, 0 to destroy.
00:42:43.552 STDOUT [prod] tofu: 
00:42:43.552 STDOUT [prod] tofu: Changes to Outputs:
00:42:43.552 STDOUT [prod] tofu:   + file_path = "./prod-generated_name.txt"
00:42:43.552 STDOUT [prod] tofu:   + pet_name  = (known after apply)
00:42:43.552 STDOUT [prod] tofu: 
00:42:43.552 STDOUT [prod] tofu: ─────────────────────────────────────────────────────────────────────────────
00:42:43.552 STDOUT [prod] tofu: Note: You didn't use the -out option to save this plan, so OpenTofu can't
00:42:43.552 STDOUT [prod] tofu: guarantee to take exactly these actions if you run "tofu apply" now.

❯❯ Run Summary  2 units  8s
   ────────────────────────────
   Succeeded    2

mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ export TG_TF_PATH=tofu
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ terragrunt run --all apply
00:43:07.242 INFO   The following units will be run, starting with dependencies and then their dependents:
.
├── dev
╰── prod
Are you sure you want to run 'terragrunt apply' in each unit of the run queue displayed above? (y/n) y
00:43:10.408 STDOUT [dev] tofu: OpenTofu used the selected providers to generate the following execution
00:43:10.408 STDOUT [dev] tofu: plan. Resource actions are indicated with the following symbols:
00:43:10.408 STDOUT [dev] tofu:   + create
00:43:10.408 STDOUT [dev] tofu: OpenTofu will perform the following actions:
00:43:10.408 STDOUT [dev] tofu:   # local_file.file will be created
00:43:10.408 STDOUT [dev] tofu:   + resource "local_file" "file" {
00:43:10.408 STDOUT [dev] tofu:       + content              = (known after apply)
00:43:10.408 STDOUT [dev] tofu:       + content_base64sha256 = (known after apply)
00:43:10.408 STDOUT [dev] tofu:       + content_base64sha512 = (known after apply)
00:43:10.408 STDOUT [dev] tofu:       + content_md5          = (known after apply)
00:43:10.408 STDOUT [dev] tofu:       + content_sha1         = (known after apply)
00:43:10.408 STDOUT [dev] tofu:       + content_sha256       = (known after apply)
00:43:10.408 STDOUT [dev] tofu:       + content_sha512       = (known after apply)
00:43:10.408 STDOUT [dev] tofu:       + directory_permission = "0777"
00:43:10.408 STDOUT [dev] tofu:       + file_permission      = "0777"
00:43:10.408 STDOUT [dev] tofu:       + filename             = "./prod-generated_name.txt"
00:43:10.408 STDOUT [dev] tofu:       + id                   = (known after apply)
00:43:10.408 STDOUT [dev] tofu:     }
00:43:10.408 STDOUT [dev] tofu:   # random_pet.name will be created
00:43:10.408 STDOUT [dev] tofu:   + resource "random_pet" "name" {
00:43:10.408 STDOUT [dev] tofu:       + id        = (known after apply)
00:43:10.408 STDOUT [dev] tofu:       + length    = 5
00:43:10.408 STDOUT [dev] tofu:       + separator = "-"
00:43:10.408 STDOUT [dev] tofu:     }
00:43:10.408 STDOUT [dev] tofu: Plan: 2 to add, 0 to change, 0 to destroy.
00:43:10.408 STDOUT [dev] tofu: 
00:43:10.408 STDOUT [dev] tofu: Changes to Outputs:
00:43:10.408 STDOUT [dev] tofu:   + file_path = "./prod-generated_name.txt"
00:43:10.408 STDOUT [dev] tofu:   + pet_name  = (known after apply)
00:43:10.410 STDOUT [prod] tofu: OpenTofu used the selected providers to generate the following execution
00:43:10.410 STDOUT [prod] tofu: plan. Resource actions are indicated with the following symbols:
00:43:10.410 STDOUT [prod] tofu:   + create
00:43:10.410 STDOUT [prod] tofu: OpenTofu will perform the following actions:
00:43:10.410 STDOUT [prod] tofu:   # local_file.file will be created
00:43:10.410 STDOUT [prod] tofu:   + resource "local_file" "file" {
00:43:10.410 STDOUT [prod] tofu:       + content              = (known after apply)
00:43:10.410 STDOUT [prod] tofu:       + content_base64sha256 = (known after apply)
00:43:10.410 STDOUT [prod] tofu:       + content_base64sha512 = (known after apply)
00:43:10.410 STDOUT [prod] tofu:       + content_md5          = (known after apply)
00:43:10.410 STDOUT [prod] tofu:       + content_sha1         = (known after apply)
00:43:10.410 STDOUT [prod] tofu:       + content_sha256       = (known after apply)
00:43:10.410 STDOUT [prod] tofu:       + content_sha512       = (known after apply)
00:43:10.410 STDOUT [prod] tofu:       + directory_permission = "0777"
00:43:10.410 STDOUT [prod] tofu:       + file_permission      = "0777"
00:43:10.410 STDOUT [prod] tofu:       + filename             = "./prod-generated_name.txt"
00:43:10.410 STDOUT [prod] tofu:       + id                   = (known after apply)
00:43:10.410 STDOUT [prod] tofu:     }
00:43:10.410 STDOUT [prod] tofu:   # random_pet.name will be created
00:43:10.410 STDOUT [prod] tofu:   + resource "random_pet" "name" {
00:43:10.410 STDOUT [prod] tofu:       + id        = (known after apply)
00:43:10.410 STDOUT [prod] tofu:       + length    = 5
00:43:10.410 STDOUT [prod] tofu:       + separator = "-"
00:43:10.410 STDOUT [prod] tofu:     }
00:43:10.410 STDOUT [prod] tofu: Plan: 2 to add, 0 to change, 0 to destroy.
00:43:10.410 STDOUT [prod] tofu: 
00:43:10.410 STDOUT [prod] tofu: Changes to Outputs:
00:43:10.410 STDOUT [prod] tofu:   + file_path = "./prod-generated_name.txt"
00:43:10.410 STDOUT [prod] tofu:   + pet_name  = (known after apply)
00:43:10.434 STDOUT [dev] tofu: random_pet.name: Creating...
00:43:10.436 STDOUT [prod] tofu: random_pet.name: Creating...
00:43:10.436 STDOUT [dev] tofu: random_pet.name: Creation complete after 0s [id=extremely-briefly-weekly-rare-gull]
00:43:10.437 STDOUT [prod] tofu: random_pet.name: Creation complete after 0s [id=shortly-initially-secondly-fluent-baboon]
00:43:10.440 STDOUT [prod] tofu: local_file.file: Creating...
00:43:10.440 STDOUT [dev] tofu: local_file.file: Creating...
00:43:10.441 STDOUT [prod] tofu: local_file.file: Creation complete after 0s [id=4393ebb60859912477491f95f0409f67861bb418]
00:43:10.441 STDOUT [dev] tofu: local_file.file: Creation complete after 0s [id=52d23167d7d8f760cd29080e2e88c5e5255b5dbc]
00:43:10.444 STDOUT [dev] tofu: 
00:43:10.444 STDOUT [prod] tofu: 
00:43:10.444 STDOUT [dev] tofu: Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
00:43:10.444 STDOUT [prod] tofu: Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
00:43:10.444 STDOUT [dev] tofu: 
00:43:10.444 STDOUT [dev] tofu: Outputs:
00:43:10.444 STDOUT [prod] tofu: 
00:43:10.444 STDOUT [dev] tofu: file_path = "./prod-generated_name.txt"
00:43:10.444 STDOUT [prod] tofu: Outputs:
00:43:10.444 STDOUT [prod] tofu: file_path = "./prod-generated_name.txt"
00:43:10.444 STDOUT [prod] tofu: pet_name = "shortly-initially-secondly-fluent-baboon"
00:43:10.444 STDOUT [dev] tofu: pet_name = "extremely-briefly-weekly-rare-gull"

❯❯ Run Summary  2 units  188ms
   ────────────────────────────
   Succeeded    2
```
## Cleaning
``` bash!
mac@dev:~/devOps/sa.it-academy.by/Kolyada_Igor/05.IasC.Terraform.and.Terragrunt/assignment4/live$ terragrunt run --all destroy
00:47:22.942 INFO   The following units will be run, starting with dependents and then their dependencies:
.
├── dev
╰── prod
WARNING: Are you sure you want to run `terragrunt destroy` in each unit of the run queue displayed above? There is no undo! (y/n) y
00:47:28.326 STDOUT [dev] tofu: random_pet.name: Refreshing state... [id=extremely-briefly-weekly-rare-gull]
00:47:28.327 STDOUT [prod] tofu: random_pet.name: Refreshing state... [id=shortly-initially-secondly-fluent-baboon]
00:47:28.337 STDOUT [dev] tofu: local_file.file: Refreshing state... [id=52d23167d7d8f760cd29080e2e88c5e5255b5dbc]
00:47:28.339 STDOUT [prod] tofu: local_file.file: Refreshing state... [id=4393ebb60859912477491f95f0409f67861bb418]
00:47:28.371 STDOUT [dev] tofu: OpenTofu used the selected providers to generate the following execution
00:47:28.371 STDOUT [dev] tofu: plan. Resource actions are indicated with the following symbols:
00:47:28.371 STDOUT [dev] tofu:   - destroy
00:47:28.371 STDOUT [dev] tofu: OpenTofu will perform the following actions:
00:47:28.371 STDOUT [dev] tofu:   # local_file.file will be destroyed
00:47:28.371 STDOUT [dev] tofu:   - resource "local_file" "file" {
00:47:28.371 STDOUT [dev] tofu:       - content              = <<-EOT
00:47:28.371 STDOUT [dev] tofu:             env=prod
00:47:28.371 STDOUT [dev] tofu:             pet=extremely-briefly-weekly-rare-gull
00:47:28.371 STDOUT [dev] tofu:         EOT -> null
00:47:28.371 STDOUT [dev] tofu:       - content_base64sha256 = "XabA+ROneE8KsiGPS1Xmk+aSuV3GmCYDaXCj6Up/jlM=" -> null
00:47:28.371 STDOUT [dev] tofu:       - content_base64sha512 = "/EnIzCHfNER9/lR6hXcCTmuwzwBrHfQGLlvspSsAN8HP3/U+aQDzqh/7z+jYDgNCsIwtjAvjoXkb+B4lEPrKlA==" -> null
00:47:28.371 STDOUT [dev] tofu:       - content_md5          = "0684aaad061073b6c1a1cba27f297cc4" -> null
00:47:28.371 STDOUT [dev] tofu:       - content_sha1         = "52d23167d7d8f760cd29080e2e88c5e5255b5dbc" -> null
00:47:28.371 STDOUT [dev] tofu:       - content_sha256       = "5da6c0f913a7784f0ab2218f4b55e693e692b95dc69826036970a3e94a7f8e53" -> null
00:47:28.371 STDOUT [dev] tofu:       - content_sha512       = "fc49c8cc21df34447dfe547a8577024e6bb0cf006b1df4062e5beca52b0037c1cfdff53e6900f3aa1ffbcfe8d80e0342b08c2d8c0be3a1791bf81e2510faca94" -> null
00:47:28.371 STDOUT [dev] tofu:       - directory_permission = "0777" -> null
00:47:28.371 STDOUT [dev] tofu:       - file_permission      = "0777" -> null
00:47:28.371 STDOUT [dev] tofu:       - filename             = "./prod-generated_name.txt" -> null
00:47:28.371 STDOUT [dev] tofu:       - id                   = "52d23167d7d8f760cd29080e2e88c5e5255b5dbc" -> null
00:47:28.371 STDOUT [dev] tofu:     }
00:47:28.371 STDOUT [dev] tofu:   # random_pet.name will be destroyed
00:47:28.371 STDOUT [dev] tofu:   - resource "random_pet" "name" {
00:47:28.371 STDOUT [dev] tofu:       - id        = "extremely-briefly-weekly-rare-gull" -> null
00:47:28.371 STDOUT [dev] tofu:       - length    = 5 -> null
00:47:28.371 STDOUT [dev] tofu:       - separator = "-" -> null
00:47:28.371 STDOUT [dev] tofu:     }
00:47:28.371 STDOUT [dev] tofu: Plan: 0 to add, 0 to change, 2 to destroy.
00:47:28.371 STDOUT [dev] tofu: 
00:47:28.371 STDOUT [dev] tofu: Changes to Outputs:
00:47:28.371 STDOUT [dev] tofu:   - file_path = "./prod-generated_name.txt" -> null
00:47:28.371 STDOUT [dev] tofu:   - pet_name  = "extremely-briefly-weekly-rare-gull" -> null
00:47:28.371 STDOUT [prod] tofu: OpenTofu used the selected providers to generate the following execution
00:47:28.371 STDOUT [prod] tofu: plan. Resource actions are indicated with the following symbols:
00:47:28.371 STDOUT [prod] tofu:   - destroy
00:47:28.371 STDOUT [prod] tofu: OpenTofu will perform the following actions:
00:47:28.371 STDOUT [prod] tofu:   # local_file.file will be destroyed
00:47:28.371 STDOUT [prod] tofu:   - resource "local_file" "file" {
00:47:28.371 STDOUT [prod] tofu:       - content              = "shortly-initially-secondly-fluent-baboon" -> null
00:47:28.371 STDOUT [prod] tofu:       - content_base64sha256 = "elwuZYiZHc8Yf+C6QNy2bgV2EMdPFnDJoQQmEqW61i0=" -> null
00:47:28.371 STDOUT [prod] tofu:       - content_base64sha512 = "6ZenNLuEjLdnWBhQHlzXEImqJDSBLTAqLXONhI+reCF7W/b455jMC5eRhXHexat1TaO0UsKY4TAdbTvWk6AFvA==" -> null
00:47:28.371 STDOUT [prod] tofu:       - content_md5          = "69035dd90f88d3de3db6713950940644" -> null
00:47:28.371 STDOUT [prod] tofu:       - content_sha1         = "4393ebb60859912477491f95f0409f67861bb418" -> null
00:47:28.371 STDOUT [prod] tofu:       - content_sha256       = "7a5c2e6588991dcf187fe0ba40dcb66e057610c74f1670c9a1042612a5bad62d" -> null
00:47:28.371 STDOUT [prod] tofu:       - content_sha512       = "e997a734bb848cb7675818501e5cd71089aa2434812d302a2d738d848fab78217b5bf6f8e798cc0b97918571dec5ab754da3b452c298e1301d6d3bd693a005bc" -> null
00:47:28.371 STDOUT [prod] tofu:       - directory_permission = "0777" -> null
00:47:28.371 STDOUT [prod] tofu:       - file_permission      = "0777" -> null
00:47:28.371 STDOUT [prod] tofu:       - filename             = "./prod-generated_name.txt" -> null
00:47:28.371 STDOUT [prod] tofu:       - id                   = "4393ebb60859912477491f95f0409f67861bb418" -> null
00:47:28.371 STDOUT [prod] tofu:     }
00:47:28.371 STDOUT [prod] tofu:   # random_pet.name will be destroyed
00:47:28.371 STDOUT [prod] tofu:   - resource "random_pet" "name" {
00:47:28.371 STDOUT [prod] tofu:       - id        = "shortly-initially-secondly-fluent-baboon" -> null
00:47:28.371 STDOUT [prod] tofu:       - length    = 5 -> null
00:47:28.371 STDOUT [prod] tofu:       - separator = "-" -> null
00:47:28.371 STDOUT [prod] tofu:     }
00:47:28.371 STDOUT [prod] tofu: Plan: 0 to add, 0 to change, 2 to destroy.
00:47:28.371 STDOUT [prod] tofu: 
00:47:28.371 STDOUT [prod] tofu: Changes to Outputs:
00:47:28.371 STDOUT [prod] tofu:   - file_path = "./prod-generated_name.txt" -> null
00:47:28.371 STDOUT [prod] tofu:   - pet_name  = "shortly-initially-secondly-fluent-baboon" -> null
00:47:28.383 STDOUT [dev] tofu: local_file.file: Destroying... [id=52d23167d7d8f760cd29080e2e88c5e5255b5dbc]
00:47:28.384 STDOUT [dev] tofu: local_file.file: Destruction complete after 0s
00:47:28.394 STDOUT [dev] tofu: random_pet.name: Destroying... [id=extremely-briefly-weekly-rare-gull]
00:47:28.394 STDOUT [dev] tofu: random_pet.name: Destruction complete after 0s
00:47:28.395 STDOUT [prod] tofu: local_file.file: Destroying... [id=4393ebb60859912477491f95f0409f67861bb418]
00:47:28.396 STDOUT [prod] tofu: local_file.file: Destruction complete after 0s
00:47:28.397 STDOUT [prod] tofu: random_pet.name: Destroying... [id=shortly-initially-secondly-fluent-baboon]
00:47:28.398 STDOUT [dev] tofu: 
00:47:28.398 STDOUT [dev] tofu: Destroy complete! Resources: 2 destroyed.
00:47:28.398 STDOUT [dev] tofu: 
00:47:28.398 STDOUT [prod] tofu: random_pet.name: Destruction complete after 0s
00:47:28.400 STDOUT [prod] tofu: 
00:47:28.400 STDOUT [prod] tofu: Destroy complete! Resources: 2 destroyed.
00:47:28.400 STDOUT [prod] tofu: 

❯❯ Run Summary  2 units  198ms
   ────────────────────────────
   Succeeded    2
```
