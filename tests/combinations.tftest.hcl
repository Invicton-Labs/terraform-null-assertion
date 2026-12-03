// Covers each combination of passing or failing conditions with plan-time
// known or unknown conditions and error messages. Values known throughout the
// run are also tested at the root in validation.tftest.hcl, where failures can
// be matched with expect_failures.
//
// Terraform tests can only expect failures from objects in the root module
// under test, and a test run cannot pass unknown values into the root. A
// failure involving an unknown value is therefore raised inside this fixture's
// child module, where a native test cannot expect it. Such cases are covered
// here up to the point where the module must fail:
//   - A false condition that is unknown during planning must not fail the
//     plan. These runs use command = plan; the module fails during apply.
//   - A known false condition with an unknown message, or a batch with a known
//     false entry and any unknown value, fails during planning and has no
//     native test.

//==================================================
//     Single assertion
//==================================================
run "single_true_known_condition_known_message" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    single = { condition = true }
  }

  assert {
    condition     = output.single_checked == true
    error_message = "A known passing condition must be checked during planning."
  }
}

run "single_true_known_condition_unknown_message" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    single = { condition = true, unknown_message = true }
  }

  assert {
    condition     = output.single_checked == true
    error_message = "A known passing condition must not wait for an unknown error message."
  }
}

run "single_true_unknown_condition_known_message" {
  command = apply

  module {
    source = "./tests/combinations"
  }

  variables {
    single = { condition = true, unknown_condition = true }
  }

  assert {
    condition     = output.single_checked == true
    error_message = "A deferred passing condition must be checked after apply."
  }
}

run "single_true_unknown_condition_unknown_message" {
  command = apply

  module {
    source = "./tests/combinations"
  }

  variables {
    single = { condition = true, unknown_condition = true, unknown_message = true }
  }

  assert {
    condition     = output.single_checked == true
    error_message = "A deferred passing condition with a deferred message must be checked after apply."
  }
}

run "single_false_unknown_condition_known_message_defers" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    single = { condition = false, unknown_condition = true }
  }
}

run "single_false_unknown_condition_unknown_message_defers" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    single = { condition = false, unknown_condition = true, unknown_message = true }
  }
}

//==================================================
//     Batch with one entry
//==================================================
run "batch_true_known_condition_known_message" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [{ condition = true }]
  }

  assert {
    condition     = output.batch_checked == true
    error_message = "A known passing entry must be checked during planning."
  }
}

run "batch_true_known_condition_unknown_message" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [{ condition = true, unknown_message = true }]
  }

  assert {
    condition     = output.batch_checked == true
    error_message = "A known passing entry must not wait for an unknown error message."
  }
}

run "batch_true_unknown_condition_known_message" {
  command = apply

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [{ condition = true, unknown_condition = true }]
  }

  assert {
    condition     = output.batch_checked == true
    error_message = "A deferred passing entry must be checked after apply."
  }
}

run "batch_true_unknown_condition_unknown_message" {
  command = apply

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [{ condition = true, unknown_condition = true, unknown_message = true }]
  }

  assert {
    condition     = output.batch_checked == true
    error_message = "A deferred passing entry with a deferred message must be checked after apply."
  }
}

run "batch_false_unknown_condition_known_message_defers" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [{ condition = false, unknown_condition = true }]
  }
}

run "batch_false_unknown_condition_unknown_message_defers" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [{ condition = false, unknown_condition = true, unknown_message = true }]
  }
}

//==================================================
//     Batch with mixed entries
//==================================================
run "batch_known_conditions_with_mixed_messages" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [
      { condition = true, unknown_message = true },
      { condition = true },
      { condition = true, unknown_message = true },
    ]
  }

  assert {
    condition     = output.batch_checked == true
    error_message = "Known passing entries must be checked during planning regardless of their messages."
  }
}

run "batch_all_passing_kinds" {
  command = apply

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [
      { condition = true },
      { condition = true, unknown_message = true },
      { condition = true, unknown_condition = true },
      { condition = true, unknown_condition = true, unknown_message = true },
    ]
  }

  assert {
    condition     = output.batch_checked == true
    error_message = "A batch mixing every kind of passing entry must be checked after apply."
  }

  assert {
    condition = jsonencode(output.batch_assertions) == jsonencode([
      { condition = true, error_message = "assertion 0 failed" },
      { condition = true, error_message = "assertion 1 failed" },
      { condition = true, error_message = "assertion 2 failed" },
      { condition = true, error_message = "assertion 3 failed" },
    ])
    error_message = "The assertions output must contain the resolved entries."
  }
}

run "batch_all_passing_kinds_reversed" {
  command = apply

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [
      { condition = true, unknown_condition = true, unknown_message = true },
      { condition = true, unknown_condition = true },
      { condition = true, unknown_message = true },
      { condition = true },
    ]
  }

  assert {
    condition     = output.batch_checked == true
    error_message = "Entry order must not affect a passing batch."
  }
}

run "batch_deferred_failure_after_passing_entries_defers" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [
      { condition = true },
      { condition = true, unknown_message = true },
      { condition = true, unknown_condition = true },
      { condition = true, unknown_condition = true, unknown_message = true },
      { condition = false, unknown_condition = true },
    ]
  }
}

run "batch_deferred_failure_before_passing_entries_defers" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [
      { condition = false, unknown_condition = true, unknown_message = true },
      { condition = true, unknown_condition = true, unknown_message = true },
      { condition = true, unknown_condition = true },
      { condition = true, unknown_message = true },
      { condition = true },
    ]
  }
}

run "batch_multiple_deferred_failures_defer" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [
      { condition = false, unknown_condition = true },
      { condition = false, unknown_condition = true, unknown_message = true },
    ]
  }
}

//==================================================
//     Batch list unknown during planning
//==================================================
run "unknown_empty_batch" {
  command = apply

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions         = []
    unknown_assertions = true
  }

  assert {
    condition     = output.batch_checked == true && length(output.batch_assertions) == 0
    error_message = "An empty batch that is unknown during planning must pass after apply."
  }
}

run "unknown_passing_batch" {
  command = apply

  module {
    source = "./tests/combinations"
  }

  variables {
    assertions = [
      { condition = true },
      { condition = true, unknown_condition = true, unknown_message = true },
    ]
    unknown_assertions = true
  }

  assert {
    condition     = output.batch_checked == true
    error_message = "A passing batch that is unknown during planning must be checked after apply."
  }
}

run "unknown_batch_with_known_failure_defers" {
  command = plan

  module {
    source = "./tests/combinations"
  }

  // The entry is known in the fixture, but the list as a whole is unknown.
  variables {
    assertions         = [{ condition = true }, { condition = false }]
    unknown_assertions = true
  }
}
