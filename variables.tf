variable "error_message" {
  description = "The custom error message for a failed single assertion. Provide it together with `condition`."
  type        = string
  nullable    = true
  default     = null
}

variable "condition" {
  description = "The single assertion that must evaluate to `true`. Use `assertions` for a list of conditions."
  type        = bool
  nullable    = true
  default     = null
  validation {
    // Let the checked output report the failure if custom text is still unknown.
    condition = var.condition == false ? (
      var.error_message == null ? true : !can(var.error_message)
    ) : true
    error_message = var.error_message == null ? "" : "ASSERTION FAILURE: ${var.error_message}"
  }
}

variable "assertions" {
  description = "Conditions and custom error messages to check instead of the single assertion inputs. Entries and their fields must be non-null; an empty list passes."
  type = list(object({
    condition     = bool
    error_message = string
  }))
  default  = null
  nullable = true

  // Verify that either the single assertion variables are used, or this variable is used. Not both.
  validation {
    // Ternaries allow lazy evaluation, which reduces the chance that a value
    // not known at plan time will force this validation to wait for apply time.
    condition = (
      var.condition == null ? (
        var.error_message == null ? var.assertions != null : false
      ) : false
      ) ? true : (
      var.condition != null ? (
        var.error_message != null ? var.assertions == null : false
      ) : false
    )
    error_message = "Either the `condition` and `error_message` variables must be provided and the `assertions` variable must be `null`, or the `assertions` variable must be provided and the `condition` and `error_message` variables must be `null`. To check a single assertion, use `condition` and `error_message`; to check multiple assertions, use `assertions`."
  }

  validation {
    condition = var.assertions == null ? true : !anytrue([
      for assertion in var.assertions :
      assertion == null ? true : anytrue([assertion.condition == null, assertion.error_message == null])
    ])
    error_message = "Each entry in `assertions` must be a non-null object with a non-null `condition` and `error_message`."
  }

  validation {
    // Test the rendered text, not the number of failures. The output checks
    // for known failures even when the full diagnostic cannot be assembled.
    condition = var.assertions == null ? true : var.condition != null ? true : var.error_message != null ? true : (
      join("\n\n", [
        for assertion in var.assertions :
        "ASSERTION FAILURE: ${assertion.error_message}"
        if assertion == null ? false : assertion.condition == false ? assertion.error_message != null : false
      ]) == ""
    )
    error_message = var.assertions == null ? "" : join("\n\n", [
      for assertion in var.assertions :
      "ASSERTION FAILURE: ${assertion.error_message}"
      if assertion == null ? false : assertion.condition == false ? assertion.error_message != null : false
    ])
  }
}
