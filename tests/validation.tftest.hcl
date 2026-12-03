run "single_passes" {
  command = plan

  variables {
    condition     = true
    error_message = "single failure"
  }

  assert {
    condition     = output.checked && output.condition && output.error_message == "single failure" && output.assertions == null
    error_message = "A passing single assertion must expose checked and its inputs."
  }
}

run "single_fails" {
  command = plan

  variables {
    condition     = false
    error_message = "single failure"
  }

  expect_failures = [var.condition]
}

run "batch_passes" {
  command = plan

  variables {
    assertions = [
      { condition = true, error_message = "first failure" },
      { condition = true, error_message = "second failure" },
    ]
  }

  assert {
    condition     = output.checked && output.assertions == var.assertions && output.condition == null && output.error_message == null
    error_message = "A passing batch must expose checked and its inputs."
  }
}

run "batch_fails" {
  command = plan

  variables {
    assertions = [
      { condition = true, error_message = "unused" },
      { condition = false, error_message = "first batch failure" },
      { condition = false, error_message = "second batch failure" },
    ]
  }

  expect_failures = [var.assertions]
}

run "batch_only_entry_fails" {
  command = plan

  variables {
    assertions = [{ condition = false, error_message = "only batch failure" }]
  }

  expect_failures = [var.assertions]
}

run "batch_failure_before_passing_entry" {
  command = plan

  variables {
    assertions = [
      { condition = false, error_message = "first batch failure" },
      { condition = true, error_message = "unused" },
    ]
  }

  expect_failures = [var.assertions]
}

run "empty_batch_passes" {
  command = plan

  variables {
    assertions = []
  }

  assert {
    condition     = output.checked && length(output.assertions) == 0
    error_message = "An empty batch must pass without any assertions."
  }
}

run "no_assertion_mode" {
  command         = plan
  expect_failures = [var.assertions]
}

run "conflicting_assertion_modes" {
  command = plan

  variables {
    condition     = true
    error_message = "unused"
    assertions    = []
  }

  expect_failures = [var.assertions]
}

run "missing_single_message" {
  command = plan

  variables {
    condition = true
  }

  expect_failures = [var.assertions]
}

run "missing_single_condition" {
  command = plan

  variables {
    error_message = "unused"
  }

  expect_failures = [var.assertions]
}

run "null_batch_entry" {
  command = plan

  variables {
    assertions = [null]
  }

  expect_failures = [var.assertions]
}

run "null_batch_condition" {
  command = plan

  variables {
    assertions = [{ condition = null, error_message = "unused" }]
  }

  expect_failures = [var.assertions]
}

run "null_batch_message" {
  command = plan

  variables {
    assertions = [{ condition = true, error_message = null }]
  }

  expect_failures = [var.assertions]
}
