# 05. IasC. Terraform and Terragrunt Homework  
## Homework Assignment 1: First configuration and state  
> 3. Run tofu init, tofu fmt, tofu validate, tofu plan and tofu apply. Explain in your README what each command did.

_tofu init_:

- initializes a working directory containing Terraform configuration files
- initializes backend
- installs child modules
- installs plugins (providers)

_tofu fmt_ rewrites configuration files to a canonical format and style

_tofu validate_ validates the configuration files in a directory

_tofu plan_ creates an execution plan, which lets you preview the changes that OpenTofu plans to make

_tofu apply_ executes the actions proposed in a plan

> 4. Run tofu apply a second time without changing the code, and show that the result is 0 added, 0 changed, 0 destroyed — explain what idempotency means here.

It means tofu will not do anything with infrastructure if nothing had been changed in configuration.

> 5. Inspect the state: tofu state list and tofu state show <resource>. Find the generated value inside terraform.tfstate and explain why state must be protected and must not be committed to git.

State must be protected because it may contain sensible information related to infrustructure and this information may be exposed via git.

## Homework Assignment 2: Variables, outputs and locals
>2. Add a validation block to at least one variable and show the error message when an invalid value is passed.
```
max@us26s:~/05.iasc$ tofu plan
var.name_lenght
  pet name length

  Enter a value: 0


Planning failed. OpenTofu encountered an error while generating this plan.

╷
│ Error: Invalid value for variable
│
│   on variables.tf line 8:
│    8: variable "name_lenght" {
│     ├────────────────
│     │ var.name_lenght is 0
│
│ length must be >=1
│
│ This was checked by the validation rule at variables.tf:12,5-15.
╵
```

>3. Mark at least one variable as sensitive and show how its value is hidden in the output.
```
max@us26s:~/05.iasc$ tofu plan -var="filename=out2.txt" -var="name_length=1"

OpenTofu used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

OpenTofu will perform the following actions:

  # local_file.output will be created
  + resource "local_file" "output" {
      + content              = (known after apply)
      + content_base64sha256 = (known after apply)
      + content_base64sha512 = (known after apply)
      + content_md5          = (known after apply)
      + content_sha1         = (known after apply)
      + content_sha256       = (known after apply)
      + content_sha512       = (known after apply)
      + directory_permission = "0777"
      + file_permission      = "0777"
      + filename             = (sensitive value)
      + id                   = (known after apply)
    }

  # random_pet.my_pet will be created
  + resource "random_pet" "my_pet" {
      + id        = (known after apply)
      + length    = 1
      + separator = "-"
    }

Plan: 2 to add, 0 to change, 0 to destroy.
```
` + filename             = (sensitive value) `

>6. Create terraform.tfvars.example, pass values in three different ways (-var, a *.tfvars file, and the TF_VAR_ environment variable) and describe the precedence order in your README.

The precedence order:
1. Any -var and -var-file options on the command line in the order provided and variables from HCP Terraform
2. Any *.auto.tfvars or *.auto.tfvars.json files in lexical order
3. The terraform.tfvars.json file
4. The terraform.tfvars file
5. Environment variables
6. The default argument of the variable block
