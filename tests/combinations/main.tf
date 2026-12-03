// Test fixture that calls the module with any mix of plan-time known and
// unknown conditions and error messages. Routing a value through a new
// terraform_data resource keeps it unknown until that resource is applied.

variable "single" {
  description = "The single assertion to check, or null to skip the single-assertion module call. The `unknown_*` flags defer that field until apply."
  type = object({
    condition         = bool
    unknown_condition = optional(bool, false)
    unknown_message   = optional(bool, false)
  })
  default = null
}

variable "assertions" {
  description = "The batch assertions to check, or null to skip the batch module call. The `unknown_*` flags defer that field of the entry until apply."
  type = list(object({
    condition         = bool
    unknown_condition = optional(bool, false)
    unknown_message   = optional(bool, false)
  }))
  default = null
}

variable "unknown_assertions" {
  description = "Whether the whole `assertions` list, including its length, is unknown until apply."
  type        = bool
  default     = false
}

resource "terraform_data" "single" {
  count = var.single == null ? 0 : 1
  input = {
    condition     = var.single.condition
    error_message = "single assertion failed"
  }
}

resource "terraform_data" "assertions" {
  count = var.assertions == null ? 0 : length(var.assertions)
  input = {
    condition     = var.assertions[count.index].condition
    error_message = "assertion ${count.index} failed"
  }
}

locals {
  // Select the known input or its deferred copy for each field of each entry.
  assertions = var.assertions == null ? null : [
    for index, assertion in var.assertions : {
      condition     = assertion.unknown_condition ? terraform_data.assertions[index].output.condition : assertion.condition
      error_message = assertion.unknown_message ? terraform_data.assertions[index].output.error_message : "assertion ${index} failed"
    }
  ]
}

resource "terraform_data" "assertions_list" {
  count = var.unknown_assertions ? 1 : 0
  input = local.assertions
}

module "single" {
  count         = var.single == null ? 0 : 1
  source        = "../.."
  condition     = var.single.unknown_condition ? terraform_data.single[0].output.condition : var.single.condition
  error_message = var.single.unknown_message ? terraform_data.single[0].output.error_message : "single assertion failed"
}

module "batch" {
  count      = var.assertions == null ? 0 : 1
  source     = "../.."
  assertions = var.unknown_assertions ? terraform_data.assertions_list[0].output : local.assertions
}

output "single_checked" {
  description = "The `checked` output of the single-assertion module call, or null if it was skipped."
  value       = one(module.single[*].checked)
}

output "batch_checked" {
  description = "The `checked` output of the batch module call, or null if it was skipped."
  value       = one(module.batch[*].checked)
}

output "batch_assertions" {
  description = "The `assertions` output of the batch module call, or null if it was skipped."
  value       = one(module.batch[*].assertions)
}
