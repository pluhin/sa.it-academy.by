module "pet" {
    source = "./modules/config-file"
    for_each = toset(["dev", "stage", "prod"])
    name_length = var.name_length
    filename = "${each.key}_out.txt"
}

output "results" {
    value = [
        for k, i in module.pet : {
            env = k
            filename = i.filename
            pet_name = i.pet_name
            obj = i
        }
    ]
}

output "results2" {
    value = module.pet
}
