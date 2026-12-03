run "passing_assertions_with_unknown_messages" {
  command = plan

  module {
    source = "./tests/deferred"
  }

  variables {
    defer_condition = false
  }

  assert {
    condition     = module.single.checked && module.batch.checked
    error_message = "Passing conditions must not wait for their error messages."
  }
}

run "targeted_consumer_waits_for_batch" {
  command = apply

  module {
    source = "./tests/deferred"
  }

  plan_options {
    target = [terraform_data.consumer]
  }

  assert {
    condition     = terraform_data.consumer.output == true
    error_message = "The consumer must receive the passing batch's checked output."
  }
}

run "batch_prerequisite_was_applied" {
  command = plan

  module {
    source = "./tests/deferred"
  }

  // Inspect the prerequisite in a separate run so the test itself does not
  // pull it into the targeted apply.
  assert {
    condition     = terraform_data.prerequisite.output == "ready"
    error_message = "The targeted consumer apply must also create the batch assertion's prerequisite."
  }
}
