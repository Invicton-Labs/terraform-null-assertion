//==================================================
//     Outputs that match the input variables
//==================================================
output "error_message" {
  description = "The value of the `error_message` input variable."
  value       = var.error_message
}

output "condition" {
  description = "The value of the `condition` input variable."
  value       = var.condition
}

output "assertions" {
  description = "The value of the `assertions` input variable."
  value       = var.assertions
}

locals {
  // Unlike alltrue, anytrue can find a known failure after an unknown condition.
  passed = var.assertions == null ? var.condition == true : !anytrue([
    for assertion in var.assertions :
    assertion == null ? false : assertion.condition == false
  ])
}

output "checked" {
  description = "True after all assertions pass. Reference this output to gate downstream operations."
  value       = nonsensitive(local.passed)

  // Input validation reports custom messages first when it can render them.
  precondition {
    condition     = local.passed
    error_message = "ASSERTION FAILURE: At least one condition is false. The full custom diagnostic is unavailable during this phase."
  }
}
