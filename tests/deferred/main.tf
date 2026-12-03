variable "defer_condition" {
  type    = bool
  default = true
}

resource "terraform_data" "prerequisite" {
  input = "ready"
}

locals {
  condition     = var.defer_condition ? terraform_data.prerequisite.output == "ready" : true
  error_message = "Unexpected value: ${terraform_data.prerequisite.output}"
}

module "single" {
  source        = "../.."
  condition     = true
  error_message = local.error_message
}

module "batch" {
  source = "../.."
  assertions = [
    { condition = true, error_message = "unused" },
    { condition = local.condition, error_message = local.error_message },
  ]
}

resource "terraform_data" "consumer" {
  input = module.batch.checked
}
